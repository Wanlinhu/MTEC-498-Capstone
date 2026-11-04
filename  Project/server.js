import dotenv from "dotenv";
import express from "express";
import fs from "fs";
import http from "http";
import dns from "dns";
import path from "path";
import { fileURLToPath } from "url";
import { WebSocketServer } from "ws";
import { GoogleGenAI } from "@google/genai";
import osc from "osc";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ENV_PATH = path.join(__dirname, ".env");

/** Parse GEMINI_API_KEY from a .env file (handles BOM, quotes). */
function readGeminiKeyFromFile(filePath) {
  try {
    const raw = fs.readFileSync(filePath, "utf8").replace(/^\uFEFF/, "");
    for (const line of raw.split(/\r?\n/)) {
      const t = line.trim();
      if (!t || t.startsWith("#")) continue;
      const m = t.match(/^GEMINI_API_KEY\s*=\s*(.*)$/);
      if (!m) continue;
      let v = m[1].trim();
      if (
        (v.startsWith('"') && v.endsWith('"')) ||
        (v.startsWith("'") && v.endsWith("'"))
      ) {
        v = v.slice(1, -1);
      }
      v = v.trim();
      if (v) return v;
    }
  } catch (e) {
    if (e.code !== "ENOENT") console.warn("[env] read:", filePath, e.message);
  }
  return "";
}

function resolveGeminiApiKey() {
  const r = dotenv.config({ path: ENV_PATH, override: true });
  if (r.error && r.error.code !== "ENOENT") {
    console.warn("[env] dotenv:", r.error.message);
  }
  let key = process.env.GEMINI_API_KEY?.trim() || "";
  if (!key) key = readGeminiKeyFromFile(ENV_PATH);
  if (!key) key = readGeminiKeyFromFile(path.join(process.cwd(), ".env"));
  return key;
}

const GEMINI_API_KEY = resolveGeminiApiKey();
const LYRIA_RT_MODEL = "models/lyria-realtime-exp";

// In some networks Node may intermittently fail IPv6/dual-stack resolution for Google hosts.
// Prefer IPv4 ordering to reduce transient ENOTFOUND on live WebSocket connect.
dns.setDefaultResultOrder("ipv4first");

const app = express();
const PORT = process.env.PORT || 3000;
const OSC_UDP_PORT = Number(process.env.OSC_UDP_PORT || 7400);

const oscControlClients = new Set();

console.log("[env] server file:", path.join(__dirname, "server.js"));
console.log("[env] primary .env:", ENV_PATH, fs.existsSync(ENV_PATH) ? "(exists)" : "(missing)");
console.log(
  "[env] GEMINI_API_KEY:",
  GEMINI_API_KEY ? `loaded (${GEMINI_API_KEY.length} chars)` : "MISSING — add GEMINI_API_KEY to .env next to server.js",
);
console.log("[env] GEMINI_API_KEY prefix:", GEMINI_API_KEY ? GEMINI_API_KEY.slice(0, 8) : "(empty)");

app.use(express.json({ limit: "512kb" }));

app.get("/api/health", (_req, res) => {
  res.json({
    ok: true,
    geminiKeyLoaded: Boolean(GEMINI_API_KEY),
    envFilePath: ENV_PATH,
    lyriaRealtimeProxy: true,
    oscUdpPort: OSC_UDP_PORT,
  });
});

app.use(express.static(path.join(__dirname, "public")));

/** Fields allowed on LiveMusicGenerationConfig (see @google/genai types). */
const ALLOWED_MUSIC_CONFIG_KEYS = new Set([
  "temperature",
  "topK",
  "seed",
  "guidance",
  "bpm",
  "density",
  "brightness",
  "scale",
  "muteBass",
  "muteDrums",
  "onlyBassAndDrums",
  "musicGenerationMode",
]);

function sanitizeMusicGenerationConfigForApi(cfg) {
  const out = {};
  if (!cfg || typeof cfg !== "object") return out;
  const dropped = [];
  for (const k of Object.keys(cfg)) {
    if (ALLOWED_MUSIC_CONFIG_KEYS.has(k)) {
      out[k] = cfg[k];
    } else {
      dropped.push(k);
    }
  }
  if (dropped.length) {
    console.warn(
      "[lyria-ws] dropping unknown musicGenerationConfig keys (not in LiveMusicGenerationConfig):",
      dropped,
    );
  }
  return out;
}

function defaultMusicGenerationState() {
  return {
    bpm: 120,
    density: 0.5,
    brightness: 0.5,
    muteDrums: false,
    onlyBassAndDrums: false,
    temperature: 1.1,
  };
}

function reconcileStemFlags(cfg) {
  const out = { ...cfg };
  if (out.onlyBassAndDrums && out.muteDrums) {
    delete out.muteDrums;
  }
  return out;
}

function clampBpm(n) {
  const v = Math.trunc(Number(n));
  if (!Number.isFinite(v)) return 120;
  return Math.min(200, Math.max(60, v));
}

function clamp01(n, fallback) {
  const v = Number(n);
  if (!Number.isFinite(v)) return fallback;
  return Math.min(1, Math.max(0, v));
}

function redactSecrets(text) {
  if (text == null) return "";
  return String(text)
    .replace(/([?&]key=)[^&\s]+/gi, "$1<redacted>")
    .replace(/(api[_-]?key[=:]\s*)[^\s]+/gi, "$1<redacted>");
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function isRetryableConnectError(err) {
  const code = String(err?.code || "");
  const msg = String(err?.message || err || "").toUpperCase();
  return (
    code === "ENOTFOUND" ||
    code === "EAI_AGAIN" ||
    code === "ETIMEDOUT" ||
    code === "ECONNRESET" ||
    msg.includes("CODE=1006") ||
    msg.includes("ENOTFOUND") ||
    msg.includes("EAI_AGAIN") ||
    msg.includes("ETIMEDOUT") ||
    msg.includes("ECONNRESET") ||
    msg.includes("LYRIA CONNECT TIMEOUT") ||
    msg.includes("CODE=1011") ||
    msg.includes("SERVICE IS CURRENTLY UNAVAILABLE")
  );
}

/** Notify browser + log; use for any Lyria proxy failure (sync path or callbacks). */
function reportLyriaSessionError(clientWs, err, label) {
  const msg = redactSecrets(err?.message ?? String(err));
  const stack = redactSecrets(err?.stack);
  console.error(`Lyria session error${label ? ` [${label}]` : ""}:`, msg);
  if (stack) console.error(stack);
  try {
    if (clientWs.readyState === 1) {
      clientWs.send(
        JSON.stringify({
          type: "error",
          message: label ? `${label}: ${msg}` : msg,
        }),
      );
    }
  } catch (sendErr) {
    console.error("[lyria-ws] reportLyriaSessionError: send failed:", sendErr?.message);
  }
}

/**
 * One browser WebSocket → one Lyria RealTime session (SDK handles Google WS).
 */
async function attachLyriaSession(clientWs) {
  if (!GEMINI_API_KEY) {
    clientWs.send(JSON.stringify({ type: "error", message: "Missing GEMINI_API_KEY on server." }));
    clientWs.close();
    return;
  }

  await runLyriaSessionForClient(clientWs);
}

/**
 * Lyria RealTime proxy: one browser socket ↔ one SDK session.
 *
 * After `sendJson({ type: "ready" })` (in handleClientJson init), nothing else runs in that init
 * handler except logging. Streaming starts asynchronously in Gemini `callbacks.onmessage` when
 * `msg.serverContent.audioChunks` arrive (see the for-loop that decodes base64 and `sendBinary`).
 */
async function runLyriaSessionForClient(clientWs) {
  let clearSetupTimer = () => {};
  let session = null;
  try {
  const ai = new GoogleGenAI({
    apiKey: GEMINI_API_KEY,
    apiVersion: "v1alpha",
  });

  let musicGenerationConfig = defaultMusicGenerationState();
  let lastBpm = musicGenerationConfig.bpm;
  let started = false;
  let geminiReady = false;

  const sendJson = (obj) => {
    try {
      if (clientWs.readyState === 1) {
        clientWs.send(JSON.stringify(obj));
      }
    } catch (e) {
      console.error("[lyria-ws] sendJson failed:", e?.message, e?.stack);
    }
  };

  const sendBinary = (buf) => {
    try {
      if (clientWs.readyState === 1) {
        clientWs.send(buf);
      }
    } catch (e) {
      console.error("[lyria-ws] sendBinary failed:", e?.message, e?.stack);
    }
  };

  const MAX_CONNECT_RETRIES = 3;
  const RETRY_DELAYS_MS = [1500, 3000];
  let resolveSetup;
  let rejectSetup;
  let setupTimer;
  clearSetupTimer = () => {
    if (setupTimer) {
      clearTimeout(setupTimer);
      setupTimer = null;
    }
  };
  const createSetupPromise = () =>
    new Promise((resolve, reject) => {
      resolveSetup = () => {
        clearSetupTimer();
        resolve();
      };
      rejectSetup = (err) => {
        clearSetupTimer();
        reject(err instanceof Error ? err : new Error(String(err)));
      };
      setupTimer = setTimeout(() => rejectSetup(new Error("Lyria setupComplete timeout")), 20000);
    });

  const clientInbound = [];
  let drainRunning = false;

  async function handleClientJson(msg) {
    if (!session) return;
    if (msg.type === "init") {
      if (started) {
        sendJson({ type: "error", message: "Already started" });
        return;
      }
      const text =
        typeof msg.prompt === "string" && msg.prompt.trim()
          ? msg.prompt.trim()
          : "Calm instrumental electronic bed; no vocals.";
      const patch =
        msg.musicGenerationConfig && typeof msg.musicGenerationConfig === "object"
          ? msg.musicGenerationConfig
          : {};
      musicGenerationConfig = reconcileStemFlags({
        ...defaultMusicGenerationState(),
        ...musicGenerationConfig,
        ...patch,
        bpm: clampBpm(patch.bpm ?? musicGenerationConfig.bpm),
        density: clamp01(patch.density, musicGenerationConfig.density),
        brightness: clamp01(patch.brightness, musicGenerationConfig.brightness),
      });
      lastBpm = musicGenerationConfig.bpm;

      try {
        console.log("[lyria-ws] init step: setMusicGenerationConfig", {
          keys: Object.keys(musicGenerationConfig),
          musicGenerationConfig,
        });
        const apiConfig = sanitizeMusicGenerationConfigForApi(musicGenerationConfig);
        await session.setMusicGenerationConfig({
          musicGenerationConfig: apiConfig,
        });
        console.log("[lyria-ws] init step: setMusicGenerationConfig OK");

        console.log("[lyria-ws] init step: setWeightedPrompts", { textLen: text.length });
        await session.setWeightedPrompts({
          weightedPrompts: [{ text, weight: 1 }],
        });
        console.log("[lyria-ws] init step: setWeightedPrompts OK");

        console.log("[lyria-ws] init step: play()");
        session.play();
        console.log("[lyria-ws] init step: play() returned");

        started = true;
        sendJson({ type: "ready" });
        // Next: Gemini pushes audio asynchronously via callbacks.onmessage (audioChunks) — not here.
        console.log("[lyria-ws] init step: sent {type:ready} to client");
      } catch (e) {
        console.error(
          "[lyria-ws] init FAILED after/between Lyria setup steps:",
          redactSecrets(e?.message || String(e)),
        );
        console.error("[lyria-ws] init stack:", redactSecrets(e?.stack));
        started = false;
        sendJson({
          type: "error",
          message: redactSecrets(e?.message || String(e)),
        });
      }
      return;
    }

    if (!started) {
      sendJson({ type: "error", message: "Send {type:\"init\",...} first." });
      return;
    }

    if (msg.type === "config") {
      const patch =
        msg.musicGenerationConfig && typeof msg.musicGenerationConfig === "object"
          ? msg.musicGenerationConfig
          : {};
      const prevBpm = lastBpm;
      const next = reconcileStemFlags({
        ...musicGenerationConfig,
        ...patch,
      });
      if (patch.bpm !== undefined) next.bpm = clampBpm(patch.bpm);
      if (patch.density !== undefined) next.density = clamp01(patch.density, musicGenerationConfig.density);
      if (patch.brightness !== undefined) next.brightness = clamp01(patch.brightness, musicGenerationConfig.brightness);
      if (patch.muteDrums === true) next.muteDrums = true;
      if (patch.muteDrums === false) next.muteDrums = false;
      if (patch.onlyBassAndDrums === true) next.onlyBassAndDrums = true;
      if (patch.onlyBassAndDrums === false) next.onlyBassAndDrums = false;

      musicGenerationConfig = next;
      lastBpm = musicGenerationConfig.bpm;
      await session.setMusicGenerationConfig({
        musicGenerationConfig: sanitizeMusicGenerationConfigForApi(musicGenerationConfig),
      });
      if (patch.bpm !== undefined && musicGenerationConfig.bpm !== prevBpm) {
        session.resetContext();
      }
      sendJson({ type: "configOk" });
      return;
    }

    if (msg.type === "prompt") {
      const text = typeof msg.text === "string" ? msg.text.trim() : "";
      if (!text) {
        sendJson({ type: "error", message: "prompt text required" });
        return;
      }
      await session.setWeightedPrompts({
        weightedPrompts: [{ text, weight: 1 }],
      });
      sendJson({ type: "promptOk" });
      return;
    }

    sendJson({ type: "error", message: `Unknown message type: ${msg.type}` });
  }

  async function drainClientInbound() {
    if (drainRunning || !geminiReady) return;
    drainRunning = true;
    try {
      while (clientInbound.length && session) {
        const raw = clientInbound.shift();
        let msg;
        try {
          msg = JSON.parse(raw.toString("utf8"));
        } catch {
          sendJson({ type: "error", message: "Invalid JSON" });
          continue;
        }
        try {
          await handleClientJson(msg);
        } catch (e) {
          console.error("[lyria-ws] handler:", e);
          sendJson({ type: "error", message: e.message || "Lyria command failed" });
        }
      }
    } finally {
      drainRunning = false;
    }
  }

  clientWs.on("message", (raw) => {
    clientInbound.push(raw);
    void drainClientInbound().catch((drainErr) => {
      reportLyriaSessionError(clientWs, drainErr, "drainClientInbound");
    });
  });

  clientWs.on("close", () => {
    try {
      session?.close();
    } catch (_) {
      /* ignore */
    }
    session = null;
  });

    let connectError = null;
    for (let attempt = 1; attempt <= MAX_CONNECT_RETRIES; attempt += 1) {
      const setupPromise = createSetupPromise();
      // Node 25 may treat early reject as unhandled before we reach `await setupPromise`.
      setupPromise.catch(() => {});
      try {
        const connectPromise = ai.live.music.connect({
          model: LYRIA_RT_MODEL,
          callbacks: {
            onmessage: (msg) => {
              try {
                if (msg.setupComplete) {
                  console.log("[lyria-ws] Gemini: setupComplete");
                  resolveSetup?.();
                  resolveSetup = null;
                  return;
                }
                const chunks = msg.serverContent?.audioChunks;
                if (!chunks?.length) {
                  if (msg.filteredPrompt) {
                    console.warn("[lyria-ws] Gemini filteredPrompt:", msg.filteredPrompt);
                  }
                  return;
                }
                for (const chunk of chunks) {
                  const b64 = chunk.data;
                  if (typeof b64 === "string" && b64.length) {
                    try {
                      const buf = Buffer.from(b64, "base64");
                      sendBinary(buf);
                    } catch (e) {
                      console.error("[lyria-ws] chunk decode/send:", e?.message, e?.stack);
                    }
                  }
                }
              } catch (e) {
                reportLyriaSessionError(clientWs, e, "Gemini.onmessage");
              }
            },
            onerror: (e) => {
              const err = e?.error ?? e?.message ?? e;
              const normalizedErr = err instanceof Error ? err : new Error(String(err));
              if (!geminiReady && isRetryableConnectError(normalizedErr)) {
                console.warn(
                  `[lyria-ws] Gemini connect transient error (attempt ${attempt}/${MAX_CONNECT_RETRIES}):`,
                  redactSecrets(normalizedErr.message),
                );
                rejectSetup?.(normalizedErr);
                return;
              }
              console.error("[lyria-ws] Gemini music onerror:", redactSecrets(normalizedErr.message));
              reportLyriaSessionError(clientWs, normalizedErr, "Gemini.onerror");
            },
            onclose: (ev) => {
              const code = ev?.code;
              const reason = ev?.reason ?? "";
              const reasonUpper = String(reason).toUpperCase();
              const wasClean = ev?.wasClean === true;
              console.error("[lyria-ws] Gemini upstream WebSocket closed", {
                code,
                reason,
                wasClean: ev?.wasClean,
                type: ev?.type,
              });
              const unavailableDuringConnect =
                !geminiReady &&
                code === 1011 &&
                reasonUpper.includes("SERVICE IS CURRENTLY UNAVAILABLE");
              if (!geminiReady && (code === 1006 || unavailableDuringConnect)) {
                rejectSetup?.(
                  new Error(`Lyria upstream WebSocket closed (code=${code ?? "?"}, reason=${reason || "(empty)"})`),
                );
                return;
              }
              try {
                if (clientWs.readyState !== 1) return;
                if (code === 1000 && wasClean) {
                  console.log("[lyria-ws] Gemini upstream normal end (1000); notifying client");
                  clientWs.send(
                    JSON.stringify({
                      type: "ended",
                      message: "Lyria upstream closed normally (session finished).",
                    }),
                  );
                  clientWs.close(1000, "Lyria stream ended");
                  return;
                }
                const synthetic = new Error(
                  `Lyria upstream WebSocket closed (code=${code ?? "?"}, reason=${reason || "(empty)"})`,
                );
                reportLyriaSessionError(clientWs, synthetic, "Gemini.onclose");
                clientWs.close(1001, "Lyria upstream closed");
              } catch (closeErr) {
                console.error("[lyria-ws] client notify/close failed:", closeErr?.message, closeErr?.stack);
              }
            },
          },
        });
        // In some failure modes (e.g. DNS), SDK connect can hang instead of rejecting.
        // Bound the attempt so retry logic can proceed.
        const connectTimeoutMs = 20000;
        const connectTimeoutPromise = new Promise((_, reject) => {
          setTimeout(() => reject(new Error(`Lyria connect timeout after ${connectTimeoutMs}ms`)), connectTimeoutMs);
        });
        session = await Promise.race([connectPromise, connectTimeoutPromise]);

        await setupPromise;
        connectError = null;
        break;
      } catch (err) {
        connectError = err;
        console.warn(
          `[lyria-ws] connect attempt ${attempt}/${MAX_CONNECT_RETRIES} failed:`,
          redactSecrets(err?.message || String(err)),
        );
        clearSetupTimer();
        try {
          session?.close();
        } catch (_) {
          /* ignore */
        }
        session = null;
        if (attempt < MAX_CONNECT_RETRIES && isRetryableConnectError(err)) {
          const delay = RETRY_DELAYS_MS[Math.min(attempt - 1, RETRY_DELAYS_MS.length - 1)];
          console.warn(
            `[lyria-ws] retrying Gemini connect in ${delay}ms (attempt ${attempt + 1}/${MAX_CONNECT_RETRIES})`,
          );
          await sleep(delay);
          continue;
        }
        throw err;
      }
    }

    if (connectError) {
      throw connectError;
    }

    geminiReady = true;
    void drainClientInbound().catch((drainErr) => {
      reportLyriaSessionError(clientWs, drainErr, "drainClientInbound(afterSetup)");
    });
  } catch (err) {
    clearSetupTimer();
    try {
      session?.close();
    } catch (_) {
      /* ignore */
    }
    session = null;
    reportLyriaSessionError(clientWs, err, "runLyriaSessionForClient");
    try {
      clientWs.close(1011, "Lyria session error");
    } catch (_) {
      /* ignore */
    }
  }
}

const server = http.createServer(app);
const wss = new WebSocketServer({ noServer: true });
const oscControlWss = new WebSocketServer({ noServer: true });

function normalizeOscArg(v) {
  if (v && typeof v === "object" && "value" in v) return v.value;
  return v;
}

function broadcastOscToUi(msg) {
  const encoded = JSON.stringify(msg);
  for (const ws of oscControlClients) {
    if (ws.readyState !== 1) continue;
    try {
      ws.send(encoded);
    } catch (e) {
      console.warn("[osc] ui send failed:", e?.message || e);
    }
  }
}

const oscUdp = new osc.UDPPort({
  localAddress: "0.0.0.0",
  localPort: OSC_UDP_PORT,
  metadata: false,
});

oscUdp.on("ready", () => {
  console.log(`[osc] UDP listening on 0.0.0.0:${OSC_UDP_PORT}`);
});

oscUdp.on("error", (err) => {
  console.error("[osc] UDP error:", err?.message || err);
});

oscUdp.on("message", (oscMsg, _timeTag, info) => {
  try {
    const args = Array.isArray(oscMsg?.args) ? oscMsg.args.map(normalizeOscArg) : [];
    broadcastOscToUi({
      type: "osc",
      address: String(oscMsg?.address || ""),
      args,
      from: info?.address ? `${info.address}:${info?.port ?? ""}` : "",
      at: Date.now(),
    });
  } catch (e) {
    console.warn("[osc] message handling failed:", e?.message || e);
  }
});

oscUdp.open();

oscControlWss.on("connection", (ws) => {
  oscControlClients.add(ws);
  try {
    ws.send(JSON.stringify({ type: "osc-status", connected: true, at: Date.now() }));
  } catch (_) {
    /* ignore */
  }
  ws.on("close", () => {
    oscControlClients.delete(ws);
  });
  ws.on("error", () => {
    oscControlClients.delete(ws);
  });
});

server.on("upgrade", (req, socket, head) => {
  try {
    const host = req.headers.host || "localhost";
    const pathname = new URL(req.url || "", `http://${host}`).pathname;
    if (pathname === "/api/osc-control") {
      oscControlWss.handleUpgrade(req, socket, head, (ws) => {
        oscControlWss.emit("connection", ws, req);
      });
      return;
    }
    if (pathname === "/api/lyria-stream") {
      wss.handleUpgrade(req, socket, head, (ws) => {
        void attachLyriaSession(ws);
      });
      return;
    }
  } catch (e) {
    console.warn("[upgrade]", e.message);
  }
  socket.destroy();
});

const HOST = process.env.HOST ?? "0.0.0.0";

server.listen(PORT, HOST, () => {
  console.log(`Lyria RealTime proxy: http://127.0.0.1:${PORT}  (WS path /api/lyria-stream)`);
  if (!GEMINI_API_KEY) {
    console.warn("GEMINI_API_KEY is not set — WebSocket sessions will fail until .env is configured.");
  }
});

server.on("error", (err) => {
  if (err.code === "EADDRINUSE") {
    console.error(`Port ${PORT} is already in use. Try: PORT=3001 npm start`);
  } else {
    console.error(err);
  }
  process.exit(1);
});
