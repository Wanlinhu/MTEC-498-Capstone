const SAMPLE_RATE = 48000;
const PCM_BYTES_PER_FRAME = 4;
const PCM_WORKLET_NAME = "lyria-pcm-player";
const RING_BUFFER_SECONDS = 4; // total ring capacity per track
const START_FILL_SECONDS = 0.5; // audio buffered before a track starts producing sound
const OSC_WS_PATH = "/api/osc-control";
const OSC_CONFIG_MIN_INTERVAL_MS = 250; // max 4 updates/s per track
const OSC_CONFIG_EPSILON = 0.02; // only send density/brightness when change is meaningful
const FIGURE_MISSING_GRACE_MS = 1000; // wait before considering a figure gone
const FIGURE_FADE_DELAY_MS = 1000; // extra delay before fading out
const FIGURE_FADE_DURATION_MS = 900;
const FIGURE_FADE_IN_DURATION_MS = 180;
const OSC_RECONNECT_MS = 1000;

// Figure-to-track map (1-based "Track N" labels shown in UI).
// Track 1 is the background layer and is intentionally excluded.
const OSC_FIGURE_TRACK_MAP = {
  tree: 2,
  house: 3,
  person: 4,
};

// --- Sandplay: "person" figures -------------------------------------------
// Each person placed on the tray gets a slot (1..4) from opencv.py:
//   /person/on  <slot> <x> <y>   -> that slot's track fades in
//   /person/off <slot>           -> it fades out, then gets a NEW random prompt
// The new prompt is sent while the track is silent, so by the time the next
// person is placed the track is already playing something different.
// Slot N plays on Track PERSON_SLOT_TRACKS[N-1]. Track 1 stays the background.
const PERSON_SLOT_TRACKS = [2, 3, 4, 5];
const PERSON_VOLUME = 0.9;
const PERSON_FADE_IN_MS = 1500;
const PERSON_FADE_OUT_MS = 2500;
// Instruments / timbres only — the style comes from Track 1 (and Sync key/tempo).
const PERSON_PROMPTS = [
  "solo cello, warm, slow legato, no drums",
  "music box melody, delicate, sparse, no drums",
  "soft flute, breathy, gentle phrases, no drums",
  "kalimba, gentle plucks, intimate, no drums",
  "felt piano, sparse notes, close and quiet, no drums",
  "harp arpeggios, airy, slow, no drums",
  "vibraphone, soft mallets, long sustain, no drums",
  "clarinet, mellow, lyrical, no drums",
  "nylon string guitar, fingerpicked, calm, no drums",
  "glass harmonica, shimmering, slow, no drums",
  "marimba, soft and round, simple pattern, no drums",
  "bowed strings pad, warm, slow swells, no drums",
];
const personSlots = new Map(); // slot -> { active, prompt, swapTimer }
let personPrimePromise = null;

const statusEl = document.getElementById("status");
const layersEl = document.getElementById("layers");
const addTrackBtn = document.getElementById("addTrack");
const stopAllBtn = document.getElementById("stopAll");
const startRecordingBtn = document.getElementById("startRecording");
const stopRecordingBtn = document.getElementById("stopRecording");
const downloadRecordingEl = document.getElementById("downloadRecording");
const genVisualEl = document.getElementById("genVisual");
const syncTempoEl = document.getElementById("syncTempo");
const syncKeyEl = document.getElementById("syncKey");

let audioCtx = null;
let recordDestination = null;
let mediaRecorder = null;
let recordingMimeType = "";
let recordingChunks = [];
let recordingUrl = "";
let trackIdSeq = 1;
let genVisualRef = 0;
const tracks = [];
let oscWs = null;
let oscReconnectTimer = null;
let oscStatusEl = null;
let oscStatusConnected = false;
const oscRecentMessages = [];
const figureRuntime = new Map();
let oscPrimePromise = null;
const SCALE_OPTIONS = [
  { value: "", label: "Auto key" },
  { value: "C_MAJOR_A_MINOR", label: "C major / A minor" },
  { value: "D_FLAT_MAJOR_B_FLAT_MINOR", label: "Db major / Bb minor" },
  { value: "D_MAJOR_B_MINOR", label: "D major / B minor" },
  { value: "E_FLAT_MAJOR_C_MINOR", label: "Eb major / C minor" },
  { value: "E_MAJOR_D_FLAT_MINOR", label: "E major / Db minor" },
  { value: "F_MAJOR_D_MINOR", label: "F major / D minor" },
  { value: "G_FLAT_MAJOR_E_FLAT_MINOR", label: "Gb major / Eb minor" },
  { value: "G_MAJOR_E_MINOR", label: "G major / E minor" },
  { value: "A_FLAT_MAJOR_F_MINOR", label: "Ab major / F minor" },
  { value: "A_MAJOR_G_FLAT_MINOR", label: "A major / Gb minor" },
  { value: "B_FLAT_MAJOR_G_MINOR", label: "Bb major / G minor" },
  { value: "B_MAJOR_A_FLAT_MINOR", label: "B major / Ab minor" },
];

// --- AudioWorklet-based PCM player ---------------------------------------
// Runs entirely on the audio render thread, decoupled from main-thread
// timing. Incoming PCM chunks are pushed into a ring buffer via
// port.postMessage(); process() just drains the ring buffer sample by
// sample every render quantum. This removes every source of glitch that
// came from scheduling discrete AudioBufferSourceNodes from the main
// thread (timer drift, GC pauses, DOM work blocking the event loop,
// buffer-boundary clicks) — the only thing that can still cause an
// audible gap is a genuine underrun where no data has arrived at all.
const pcmWorkletCode = `
class PcmPlayer extends AudioWorkletProcessor {
  constructor() {
    super();
    this.capacityFrames = Math.ceil(sampleRate * ${RING_BUFFER_SECONDS});
    this.left = new Float32Array(this.capacityFrames);
    this.right = new Float32Array(this.capacityFrames);
    this.writeIndex = 0;
    this.readIndex = 0;
    this.framesAvailable = 0;
    this.started = false;
    this.startFillFrames = Math.ceil(sampleRate * ${START_FILL_SECONDS});
    this.port.onmessage = (ev) => {
      const { left, right } = ev.data;
      this._push(left, right);
    };
  }

  _push(left, right) {
    const n = left.length;
    for (let i = 0; i < n; i++) {
      this.left[this.writeIndex] = left[i];
      this.right[this.writeIndex] = right[i];
      this.writeIndex = (this.writeIndex + 1) % this.capacityFrames;
    }
    this.framesAvailable = Math.min(this.capacityFrames, this.framesAvailable + n);
    if (this.framesAvailable >= this.capacityFrames) {
      // Producer badly outran the consumer (shouldn't happen under normal
      // jitter given the buffer size) — drop the oldest samples rather
      // than corrupt the ring.
      this.readIndex = this.writeIndex;
    }
  }

  process(inputs, outputs) {
    const output = outputs[0];
    const outL = output[0];
    const outR = output[1] || output[0];
    const n = outL.length;

    if (!this.started) {
      if (this.framesAvailable >= this.startFillFrames) {
        this.started = true;
      } else {
        outL.fill(0);
        outR.fill(0);
        return true;
      }
    }

    for (let i = 0; i < n; i++) {
      if (this.framesAvailable > 0) {
        outL[i] = this.left[this.readIndex];
        outR[i] = this.right[this.readIndex];
        this.readIndex = (this.readIndex + 1) % this.capacityFrames;
        this.framesAvailable--;
      } else {
        outL[i] = 0;
        outR[i] = 0;
        this.started = false; // require a fresh fill before resuming
      }
    }
    return true;
  }
}
registerProcessor("${PCM_WORKLET_NAME}", PcmPlayer);
`;

let pcmWorkletModulePromise = null;
function ensurePcmWorkletModule(ctx) {
  if (!pcmWorkletModulePromise) {
    const blob = new Blob([pcmWorkletCode], { type: "application/javascript" });
    const url = URL.createObjectURL(blob);
    pcmWorkletModulePromise = ctx.audioWorklet.addModule(url).finally(() => URL.revokeObjectURL(url));
  }
  return pcmWorkletModulePromise;
}

function startTrack(trackId) {
  const track = tracks.find((t) => t.id === trackId);
  if (!track) {
    console.warn("startTrack: no track for id", trackId);
    return;
  }
  void track.start().catch((err) => {
    console.error("startTrack: track.start() rejected", err);
  });
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function getTrackByDisplayIndex(index1Based) {
  return tracks[index1Based - 1] ?? null;
}

function ensureTrackCount(minCount) {
  while (tracks.length < minCount) addTrack();
}

function pushOscMessageLog(line) {
  oscRecentMessages.unshift(line);
  if (oscRecentMessages.length > 5) oscRecentMessages.length = 5;
  renderOscHud();
}

function renderOscHud() {
  if (!oscStatusEl) return;
  const conn = oscStatusConnected ? "connected" : "disconnected";
  const lines = oscRecentMessages.length ? oscRecentMessages : ["(no OSC yet)"];
  const figureLine = Object.entries(OSC_FIGURE_TRACK_MAP)
    .map(([name, idx]) => {
      const state = figureRuntime.get(name);
      const target = Number(state?.targetVolume ?? 0);
      const track = getTrackByDisplayIndex(idx);
      const actual = track ? Number.parseFloat(track.el.volume?.value ?? "0") : NaN;
      const actualText = Number.isFinite(actual) ? actual.toFixed(2) : "n/a";
      return `${name}(T${idx}) target=${target.toFixed(2)} actual=${actualText}`;
    })
    .join(" | ");
  oscStatusEl.innerHTML = `
    <div style="font-weight:600;margin-bottom:4px;">OSC: ${conn}</div>
    <div style="opacity:.95;margin-bottom:4px;">${figureLine}</div>
    <div style="opacity:.9">${lines.map((s) => `<div>${s}</div>`).join("")}</div>
  `;
}

function ensureOscHud() {
  if (oscStatusEl) return;
  const el = document.createElement("div");
  el.style.position = "fixed";
  el.style.right = "12px";
  el.style.bottom = "12px";
  el.style.zIndex = "9999";
  el.style.maxWidth = "360px";
  el.style.padding = "8px 10px";
  el.style.borderRadius = "8px";
  el.style.fontSize = "12px";
  el.style.lineHeight = "1.35";
  el.style.background = "rgba(5,12,18,.82)";
  el.style.border = "1px solid rgba(110,170,190,.45)";
  el.style.color = "#d9eef4";
  el.style.fontFamily = "ui-monospace, SFMono-Regular, Menlo, monospace";
  el.style.pointerEvents = "none";
  document.body.appendChild(el);
  oscStatusEl = el;
  renderOscHud();
}

function clamp01(v) {
  const n = Number(v);
  if (!Number.isFinite(n)) return 0;
  return Math.max(0, Math.min(1, n));
}

function rampTrackVolume(track, target, durationMs) {
  if (!track) return;
  const to = clamp01(target);
  track._oscVolumeTarget = to;
  if (track._oscVolumeRaf) {
    // restart from the current level so a new fade gets its own full duration
    cancelAnimationFrame(track._oscVolumeRaf);
    track._oscVolumeRaf = null;
  }
  const from = Number.parseFloat(track.el.volume.value) || 0;
  const start = performance.now();
  const duration = Math.max(20, Number(durationMs) || 120);
  track._oscVolumeFrom = from;
  const tick = (now) => {
    const t = Math.min(1, (now - start) / duration);
    const eased = 1 - Math.pow(1 - t, 3);
    const value = track._oscVolumeFrom + (track._oscVolumeTarget - track._oscVolumeFrom) * eased;
    track.el.volume.value = String(value);
    track.volume = value;
    track.applyGain();
    track.el.volume.dispatchEvent(new Event("input", { bubbles: true }));
    renderOscHud();
    if (t < 1) {
      track._oscVolumeRaf = requestAnimationFrame(tick);
    } else {
      track._oscVolumeRaf = null;
    }
  };
  track._oscVolumeRaf = requestAnimationFrame(tick);
}

function cancelPendingFigureFade(figureName) {
  const state = figureRuntime.get(figureName);
  if (!state?.fadeTimer) return;
  clearTimeout(state.fadeTimer);
  state.fadeTimer = null;
}

function scheduleFigureFade(figureName, delayMs = FIGURE_FADE_DELAY_MS) {
  const state = figureRuntime.get(figureName);
  if (!state || state.fadeTimer) return;
  state.targetVolume = 0;
  renderOscHud();
  state.fadeTimer = setTimeout(() => {
    state.fadeTimer = null;
    const track = getTrackByDisplayIndex(state.trackIndex);
    if (!track) return;
    rampTrackVolume(track, 0, FIGURE_FADE_DURATION_MS);
  }, Math.max(0, delayMs));
}

async function primeFigureTracksOnce() {
  if (oscPrimePromise) {
    await oscPrimePromise;
    return;
  }
  oscPrimePromise = (async () => {
    const maxTrack = Math.max(...Object.values(OSC_FIGURE_TRACK_MAP), 1);
    ensureTrackCount(maxTrack);
    await ensureAudioContext();
    const figureTrackIds = [...new Set(Object.values(OSC_FIGURE_TRACK_MAP))];
    for (const idx of figureTrackIds) {
      const t = getTrackByDisplayIndex(idx);
      if (!t) continue;
      t.el.volume.value = "0";
      t.volume = 0;
      t.applyGain();
      await t.start();
      await sleep(80);
    }
  })();
  await oscPrimePromise;
}

function pickPersonPrompt(avoid) {
  const inUse = new Set([...personSlots.values()].map((s) => s.prompt));
  let pool = PERSON_PROMPTS.filter((p) => !inUse.has(p) && p !== avoid);
  if (!pool.length) pool = PERSON_PROMPTS.filter((p) => p !== avoid);
  return pool[Math.floor(Math.random() * pool.length)];
}

function getPersonSlot(slot) {
  let state = personSlots.get(slot);
  if (!state) {
    state = { active: false, prompt: "", swapTimer: null };
    personSlots.set(slot, state);
  }
  return state;
}

function setPersonPrompt(slot, track) {
  const state = getPersonSlot(slot);
  state.prompt = pickPersonPrompt(state.prompt);
  track.el.prompt.value = state.prompt;
  track.sendPromptDebounced(); // no-op if the track is not streaming yet; start() uses the textarea
}

/** Create the person tracks, give each a random prompt, start them silent. */
async function primePersonTracksOnce() {
  if (personPrimePromise) {
    await personPrimePromise;
    return;
  }
  personPrimePromise = (async () => {
    ensureTrackCount(Math.max(...PERSON_SLOT_TRACKS));
    await ensureAudioContext();
    for (let i = 0; i < PERSON_SLOT_TRACKS.length; i += 1) {
      const track = getTrackByDisplayIndex(PERSON_SLOT_TRACKS[i]);
      if (!track) continue;
      track.el.volume.value = "0";
      track.volume = 0;
      track.applyGain();
      setPersonPrompt(i + 1, track);
      await track.start();
      await sleep(80);
    }
  })();
  await personPrimePromise;
}

async function handlePersonOsc(action, slotRaw) {
  const slot = Math.trunc(Number(slotRaw));
  if (!(slot >= 1 && slot <= PERSON_SLOT_TRACKS.length)) return;
  await primePersonTracksOnce();
  const track = getTrackByDisplayIndex(PERSON_SLOT_TRACKS[slot - 1]);
  if (!track) return;
  const state = getPersonSlot(slot);
  clearTimeout(state.swapTimer);
  state.swapTimer = null;
  if (action === "on") {
    state.active = true;
    if (!track.ws) await track.start(); // session dropped: reconnect
    rampTrackVolume(track, PERSON_VOLUME, PERSON_FADE_IN_MS);
    return;
  }
  state.active = false;
  rampTrackVolume(track, 0, PERSON_FADE_OUT_MS);
  state.swapTimer = setTimeout(() => {
    state.swapTimer = null;
    if (!state.active) setPersonPrompt(slot, track);
  }, PERSON_FADE_OUT_MS + 300);
}

function addSandplayPrepareButton() {
  const btn = document.createElement("button");
  btn.type = "button";
  btn.className = "btn secondary";
  btn.textContent = "Prepare sandplay tracks";
  btn.style.position = "fixed";
  btn.style.left = "12px";
  btn.style.bottom = "12px";
  btn.style.zIndex = "9999";
  btn.addEventListener("click", async () => {
    btn.disabled = true;
    try {
      await primePersonTracksOnce();
      btn.textContent = "Sandplay tracks ready";
      setStatus("Person tracks are streaming silently. Start Track 1 as the background.");
    } catch (err) {
      console.error("prime person tracks failed", err);
      personPrimePromise = null;
      btn.disabled = false;
      setStatus("Could not start the person tracks.", true);
    }
  });
  document.body.appendChild(btn);
}

function setStatus(msg, isError = false) {
  statusEl.textContent = msg;
  statusEl.classList.toggle("error", isError);
}

function syncGeneratingVisual() {
  const active = genVisualRef > 0;
  document.body.classList.toggle("lyria-generating", active);
  genVisualEl?.classList.toggle("gen-visual--on", active);
  if (genVisualEl) genVisualEl.setAttribute("aria-hidden", active ? "false" : "true");
}

function pushGeneratingVisual() {
  genVisualRef += 1;
  syncGeneratingVisual();
}

function popGeneratingVisual() {
  genVisualRef = Math.max(0, genVisualRef - 1);
  syncGeneratingVisual();
}

function updateStopAll() {
  stopAllBtn.disabled = tracks.length === 0;
}

function syncTempoFromTrack(sourceTrack) {
  if (!syncTempoEl?.checked) return;
  const bpm = String(sourceTrack?.el?.bpm?.value ?? "");
  if (!bpm) return;
  for (const t of tracks) {
    if (t === sourceTrack || t.closed) continue;
    if (String(t.el.bpm.value) === bpm) continue;
    t.el.bpm.value = bpm;
    t.sendConfigDebounced();
  }
}

function syncScaleFromTrack(sourceTrack) {
  if (!syncKeyEl?.checked) return;
  const scale = String(sourceTrack?.el?.scale?.value ?? "");
  for (const t of tracks) {
    if (t === sourceTrack || t.closed) continue;
    if (String(t.el.scale.value) === scale) continue;
    t.el.scale.value = scale;
    t.sendConfigDebounced();
  }
}

function lyriaWsUrl() {
  const proto = location.protocol === "https:" ? "wss:" : "ws:";
  return `${proto}//${location.host}/api/lyria-stream`;
}

function pickRecordingMimeType() {
  if (typeof MediaRecorder === "undefined" || typeof MediaRecorder.isTypeSupported !== "function") {
    return "";
  }
  const candidates = [
    "audio/webm;codecs=opus",
    "audio/ogg;codecs=opus",
    "audio/webm",
  ];
  for (const mimeType of candidates) {
    if (MediaRecorder.isTypeSupported(mimeType)) return mimeType;
  }
  return "";
}

function extensionFromMimeType(mimeType) {
  if (mimeType.includes("ogg")) return "ogg";
  if (mimeType.includes("webm")) return "webm";
  return "webm";
}

function clearRecordingUrl() {
  if (!recordingUrl) return;
  URL.revokeObjectURL(recordingUrl);
  recordingUrl = "";
}

function ensureRecordingGraph() {
  if (!audioCtx) return null;
  if (recordDestination) return recordDestination;
  recordDestination = audioCtx.createMediaStreamDestination();
  return recordDestination;
}

function isRecordingActive() {
  return Boolean(mediaRecorder && mediaRecorder.state === "recording");
}

function updateRecordingButtons() {
  const recording = isRecordingActive();
  if (startRecordingBtn) {
    startRecordingBtn.disabled = recording || typeof MediaRecorder === "undefined";
  }
  if (stopRecordingBtn) {
    stopRecordingBtn.disabled = !recording;
  }
}

function updateDownloadLink() {
  if (!downloadRecordingEl) return;
  if (!recordingUrl) {
    downloadRecordingEl.classList.add("hidden");
    downloadRecordingEl.setAttribute("aria-hidden", "true");
    downloadRecordingEl.href = "#";
    return;
  }
  downloadRecordingEl.classList.remove("hidden");
  downloadRecordingEl.setAttribute("aria-hidden", "false");
  downloadRecordingEl.href = recordingUrl;
}

async function startRecordingMix() {
  if (typeof MediaRecorder === "undefined") {
    setStatus("This browser does not support recording (MediaRecorder unavailable).", true);
    return;
  }
  if (isRecordingActive()) return;
  await ensureAudioContext();
  ensureRecordingGraph();
  for (const t of tracks) t.connectRecordTap();

  clearRecordingUrl();
  recordingChunks = [];
  recordingMimeType = pickRecordingMimeType();
  const options = recordingMimeType ? { mimeType: recordingMimeType } : undefined;
  mediaRecorder = new MediaRecorder(recordDestination.stream, options);
  mediaRecorder.ondataavailable = (ev) => {
    if (ev.data && ev.data.size > 0) recordingChunks.push(ev.data);
  };
  mediaRecorder.onstop = () => {
    const mimeType = recordingMimeType || mediaRecorder?.mimeType || "audio/webm";
    const blob = new Blob(recordingChunks, { type: mimeType });
    recordingChunks = [];
    clearRecordingUrl();
    recordingUrl = URL.createObjectURL(blob);
    const ext = extensionFromMimeType(mimeType);
    if (downloadRecordingEl) {
      downloadRecordingEl.download = `lyria-mix-${Date.now()}.${ext}`;
    }
    updateDownloadLink();
    updateRecordingButtons();
    setStatus("Recording stopped. You can now download the file.");
  };
  mediaRecorder.onerror = () => {
    setStatus("Recording failed.", true);
    updateRecordingButtons();
  };
  mediaRecorder.start(1000);
  updateRecordingButtons();
  setStatus("Recording started.");
}

function stopRecordingMix() {
  if (!mediaRecorder || mediaRecorder.state !== "recording") return;
  mediaRecorder.stop();
}

function dispatchControlEvents(el, value, type = "range") {
  if (!el) return;
  if (type === "checkbox") {
    el.checked = Boolean(value);
    el.dispatchEvent(new Event("change", { bubbles: true }));
    return;
  }
  el.value = String(value);
  el.dispatchEvent(new Event("input", { bubbles: true }));
  el.dispatchEvent(new Event("change", { bubbles: true }));
}

function applyGlobalDensityFromOsc(value) {
  const v = clamp01(value);
  for (const t of tracks) {
    if (t.closed) continue;
    t._suppressConfigEvents = true;
    dispatchControlEvents(t.el.density, v, "range");
    t._suppressConfigEvents = false;
    t.sendConfigFromOscLimited();
  }
}

function applyGlobalBrightnessFromOsc(value) {
  const v = clamp01(value);
  for (const t of tracks) {
    if (t.closed) continue;
    t._suppressConfigEvents = true;
    dispatchControlEvents(t.el.brightness, v, "range");
    t._suppressConfigEvents = false;
    t.sendConfigFromOscLimited();
  }
}

function applyGlobalIdleFromOsc(idleFlag) {
  const mute = Number(idleFlag) >= 1;
  for (const t of tracks) {
    if (t.closed) continue;
    t._suppressConfigEvents = true;
    dispatchControlEvents(t.el.muteDrums, mute, "checkbox");
    t._suppressConfigEvents = false;
    t.sendConfigFromOscLimited();
  }
}

async function handleFigureOsc(nameRaw, valueRaw) {
  const name = String(nameRaw || "").trim().toLowerCase();
  const mappedTrack = OSC_FIGURE_TRACK_MAP[name];
  if (!mappedTrack) return;
  await primeFigureTracksOnce();
  const track = getTrackByDisplayIndex(mappedTrack);
  if (!track) return;
  const value = clamp01(valueRaw);
  const now = Date.now();
  let state = figureRuntime.get(name);
  if (!state) {
    state = { trackIndex: mappedTrack, lastSeenAt: now, fadeTimer: null, targetVolume: 0 };
    figureRuntime.set(name, state);
  }
  state.lastSeenAt = now;
  state.targetVolume = value;
  renderOscHud();
  cancelPendingFigureFade(name);
  if (value <= 0) {
    scheduleFigureFade(name, FIGURE_FADE_DELAY_MS);
  } else {
    rampTrackVolume(track, value, FIGURE_FADE_IN_DURATION_MS);
  }
}

async function handleOscMessage(msg) {
  const address = String(msg?.address || "");
  const args = Array.isArray(msg?.args) ? msg.args : [];
  pushOscMessageLog(`${address} ${args.join(" ")}`.trim());
  if (address === "/figure") {
    const [name, value] = args;
    await handleFigureOsc(name, value);
    return;
  }
  if (address === "/person/on" || address === "/person/off") {
    await handlePersonOsc(address.endsWith("/on") ? "on" : "off", args[0]);
    return;
  }
  if (address === "/sand/motion") {
    applyGlobalDensityFromOsc(args[0]);
    return;
  }
  if (address === "/sand/exposed") {
    applyGlobalBrightnessFromOsc(args[0]);
    return;
  }
  if (address === "/idle") {
    applyGlobalIdleFromOsc(args[0]);
  }
}

function startFigureStaleWatchdog() {
  setInterval(() => {
    const now = Date.now();
    for (const [name, state] of figureRuntime.entries()) {
      if (!state || !state.lastSeenAt) continue;
      if (state.fadeTimer) continue;
      if (now - state.lastSeenAt >= FIGURE_MISSING_GRACE_MS) {
        // Grace period already elapsed, so fade immediately.
        scheduleFigureFade(name, 0);
      }
    }
  }, 200);
}

function connectOscControlWs() {
  if (oscWs && (oscWs.readyState === WebSocket.OPEN || oscWs.readyState === WebSocket.CONNECTING)) return;
  const proto = location.protocol === "https:" ? "wss:" : "ws:";
  oscWs = new WebSocket(`${proto}//${location.host}${OSC_WS_PATH}`);
  oscWs.onopen = () => {
    oscStatusConnected = true;
    renderOscHud();
  };
  oscWs.onmessage = (ev) => {
    try {
      const msg = JSON.parse(String(ev.data || "{}"));
      if (msg.type === "osc-status") return;
      if (msg.type === "osc") {
        void handleOscMessage(msg);
      }
    } catch (_) {
      /* ignore malformed control packets */
    }
  };
  oscWs.onclose = () => {
    oscStatusConnected = false;
    renderOscHud();
    oscWs = null;
    clearTimeout(oscReconnectTimer);
    oscReconnectTimer = setTimeout(connectOscControlWs, OSC_RECONNECT_MS);
  };
  oscWs.onerror = () => {
    oscStatusConnected = false;
    renderOscHud();
  };
}

async function ensureAudioContext() {
  if (!audioCtx) {
    audioCtx = new AudioContext({ sampleRate: SAMPLE_RATE });
  }
  if (audioCtx.state === "suspended") {
    await audioCtx.resume();
  }
  return audioCtx;
}

/** Int16 LE interleaved stereo -> two Float32 planar arrays for the worklet. */
function pcmBytesToPlanarFloat32(pcmBytes) {
  const u8 = pcmBytes instanceof Uint8Array ? pcmBytes : new Uint8Array(pcmBytes);
  const frames = Math.floor(u8.byteLength / PCM_BYTES_PER_FRAME);
  if (frames <= 0) return null;
  const dv = new DataView(u8.buffer, u8.byteOffset, frames * PCM_BYTES_PER_FRAME);
  const left = new Float32Array(frames);
  const right = new Float32Array(frames);
  for (let i = 0; i < frames; i += 1) {
    const o = i * 4;
    left[i] = dv.getInt16(o, true) / 32768;
    right[i] = dv.getInt16(o + 2, true) / 32768;
  }
  return { left, right };
}

class RealtimeTrack {
  constructor() {
    this.id = trackIdSeq++;
    this.ws = null;
    this.ctx = null;
    this.gainNode = null;
    this.workletNode = null;
    this.ready = false;
    this.closed = false;
    this.rowEl = null;
    this.debounceTimer = null;
    this.muted = false;
    this.volume = 1;
    this.recordTapConnected = false;
    this._vizActive = false;
    this._suppressConfigEvents = false;
    this._oscConfigTimer = null;
    this._oscConfigLastSentAt = 0;
    this._oscLastSentConfig = null;

    this.el = {};
    this.buildDom();
    this.syncStartButton();
  }

  endViz() {
    if (this._vizActive) {
      this._vizActive = false;
      popGeneratingVisual();
    }
  }

  buildDom() {
    const card = document.createElement("div");
    card.className = "track-card";
    card.dataset.trackId = String(this.id);

    const title = document.createElement("div");
    title.className = "track-card-title";
    title.textContent = `Track ${this.id}`;

    const promptLab = document.createElement("label");
    promptLab.className = "track-label";
    promptLab.textContent = "Prompt";
    const prompt = document.createElement("textarea");
    prompt.className = "track-prompt";
    prompt.rows = 3;
    prompt.placeholder = "e.g. minimal techno with deep bass...";
    prompt.value = "";
    this.el.prompt = prompt;

    const startRow = document.createElement("div");
    startRow.className = "track-controls-row track-start-row";
    const startBtn = document.createElement("button");
    startBtn.type = "button";
    startBtn.className = "btn primary track-start";
    startBtn.textContent = "Start";
    this.el.startBtn = startBtn;
    const boundTrackId = this.id;
    startBtn.dataset.trackId = String(boundTrackId);
    startBtn.onclick = (e) => {
      e.preventDefault();
      startTrack(boundTrackId);
    };

    const stopBtn = document.createElement("button");
    stopBtn.type = "button";
    stopBtn.className = "btn secondary track-stop";
    stopBtn.textContent = "Stop";
    this.el.stopBtn = stopBtn;
    stopBtn.onclick = (e) => {
      e.preventDefault();
      this.stopStreaming();
    };

    startRow.append(startBtn, stopBtn);

    const row1 = document.createElement("div");
    row1.className = "track-controls-row";

    const bpmWrap = document.createElement("div");
    bpmWrap.className = "track-field";
    const bpmLab = document.createElement("label");
    bpmLab.textContent = "BPM";
    bpmLab.className = "track-label track-label--inline";
    const bpm = document.createElement("input");
    bpm.type = "number";
    bpm.className = "track-bpm";
    bpm.min = "60";
    bpm.max = "200";
    bpm.value = "120";
    this.el.bpm = bpm;
    bpmWrap.append(bpmLab, bpm);

    const densWrap = document.createElement("div");
    densWrap.className = "track-field track-field--grow";
    const densLab = document.createElement("label");
    densLab.className = "track-label";
    densLab.innerHTML = `Density <span class="track-val" data-density-val>0.50</span>`;
    const density = document.createElement("input");
    density.type = "range";
    density.min = "0";
    density.max = "1";
    density.step = "0.01";
    density.value = "0.5";
    this.el.density = density;
    this.el.densityVal = densLab.querySelector("[data-density-val]");
    densWrap.append(densLab, density);

    const brightWrap = document.createElement("div");
    brightWrap.className = "track-field track-field--grow";
    const brightLab = document.createElement("label");
    brightLab.className = "track-label";
    brightLab.innerHTML = `Brightness <span class="track-val" data-bright-val>0.50</span>`;
    const brightness = document.createElement("input");
    brightness.type = "range";
    brightness.min = "0";
    brightness.max = "1";
    brightness.step = "0.01";
    brightness.value = "0.5";
    this.el.brightness = brightness;
    this.el.brightnessVal = brightLab.querySelector("[data-bright-val]");
    brightWrap.append(brightLab, brightness);

    const tempWrap = document.createElement("div");
    tempWrap.className = "track-field track-field--grow";
    const tempLab = document.createElement("label");
    tempLab.className = "track-label";
    tempLab.innerHTML = `Temperature <span class="track-val" data-temp-val>1.10</span>`;
    const temperature = document.createElement("input");
    temperature.type = "range";
    temperature.min = "0";
    temperature.max = "3";
    temperature.step = "0.05";
    temperature.value = "1.1";
    this.el.temperature = temperature;
    this.el.temperatureVal = tempLab.querySelector("[data-temp-val]");
    tempWrap.append(tempLab, temperature);

    const keyWrap = document.createElement("div");
    keyWrap.className = "track-field";
    const keyLab = document.createElement("label");
    keyLab.className = "track-label track-label--inline";
    keyLab.textContent = "Key";
    const scale = document.createElement("select");
    scale.className = "track-scale";
    for (const opt of SCALE_OPTIONS) {
      const el = document.createElement("option");
      el.value = opt.value;
      el.textContent = opt.label;
      scale.appendChild(el);
    }
    this.el.scale = scale;
    keyWrap.append(keyLab, scale);

    row1.append(bpmWrap, densWrap, brightWrap, tempWrap, keyWrap);

    const row2 = document.createElement("div");
    row2.className = "track-controls-row track-check-row";

    const onlyLab = document.createElement("label");
    onlyLab.className = "checkbox";
    const onlyCb = document.createElement("input");
    onlyCb.type = "checkbox";
    this.el.onlyBassAndDrums = onlyCb;
    onlyLab.append(onlyCb, document.createTextNode(" Drums only (onlyBassAndDrums)"));

    const muteLab = document.createElement("label");
    muteLab.className = "checkbox";
    const muteCb = document.createElement("input");
    muteCb.type = "checkbox";
    this.el.muteDrums = muteCb;
    muteLab.append(muteCb, document.createTextNode(" Mute drums"));

    onlyCb.addEventListener("change", () => {
      if (onlyCb.checked) muteCb.checked = false;
    });
    muteCb.addEventListener("change", () => {
      if (muteCb.checked) onlyCb.checked = false;
    });

    row2.append(onlyLab, muteLab);

    const row3 = document.createElement("div");
    row3.className = "track-controls-row track-row-mix";

    const muteOutLab = document.createElement("label");
    muteOutLab.className = "checkbox";
    const muteOut = document.createElement("input");
    muteOut.type = "checkbox";
    this.el.muteOut = muteOut;
    muteOutLab.append(muteOut, document.createTextNode(" Mute output"));

    const volLab = document.createElement("label");
    volLab.className = "track-label track-label--inline";
    volLab.textContent = "Volume";
    const vol = document.createElement("input");
    vol.type = "range";
    vol.min = "0";
    vol.max = "1";
    vol.step = "0.01";
    vol.value = "1";
    vol.className = "track-volume";
    this.el.volume = vol;

    const tail = document.createElement("div");
    tail.className = "track-actions-tail";
    const del = document.createElement("button");
    del.type = "button";
    del.className = "btn ghost track-delete";
    del.textContent = "Delete";
    del.addEventListener("click", () => this.destroy());
    tail.append(del);

    row3.append(muteOutLab, volLab, vol, tail);

    const status = document.createElement("p");
    status.className = "track-status blend-hint";
    status.textContent = "Stopped";
    this.el.status = status;
    card.append(title, promptLab, prompt, startRow, row1, row2, row3, status);
    layersEl.appendChild(card);
    this.rowEl = card;

    density.addEventListener("input", () => {
      if (this.el.densityVal) this.el.densityVal.textContent = Number(density.value).toFixed(2);
    });
    this.el.densityVal.textContent = "0.50";
    brightness.addEventListener("input", () => {
      if (this.el.brightnessVal) this.el.brightnessVal.textContent = Number(brightness.value).toFixed(2);
    });
    this.el.brightnessVal.textContent = "0.50";
    temperature.addEventListener("input", () => {
      if (this.el.temperatureVal) this.el.temperatureVal.textContent = Number(temperature.value).toFixed(2);
    });
    this.el.temperatureVal.textContent = "1.10";

    muteOut.addEventListener("change", () => {
      this.muted = muteOut.checked;
      this.applyGain();
    });
    vol.addEventListener("input", () => {
      this.volume = Number.parseFloat(vol.value) || 0;
      this.applyGain();
    });

    this.volume = Number.parseFloat(vol.value) || 0;

    bpm.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
      syncTempoFromTrack(this);
    });
    density.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
    });
    brightness.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
    });
    temperature.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
    });
    scale.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
      syncScaleFromTrack(this);
    });
    onlyCb.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
    });
    muteCb.addEventListener("change", () => {
      if (this._suppressConfigEvents) return;
      this.sendConfigDebounced();
    });
    prompt.addEventListener("change", () => this.sendPromptDebounced());
  }

  syncStartButton() {
    const btn = this.el.startBtn;
    if (!btn || this.closed) return;
    const ws = this.ws;
    const busy =
      ws &&
      (ws.readyState === WebSocket.CONNECTING || ws.readyState === WebSocket.OPEN);
    btn.disabled = Boolean(busy);
    this.syncStopButton();
  }

  /** Stop enabled while the track WebSocket is connecting or open. */
  syncStopButton() {
    const btn = this.el.stopBtn;
    if (!btn || this.closed) return;
    const ws = this.ws;
    const live =
      ws &&
      (ws.readyState === WebSocket.CONNECTING || ws.readyState === WebSocket.OPEN);
    btn.disabled = !live;
  }

  applyGain() {
    if (!this.gainNode || !audioCtx) return;
    const g = this.muted ? 0 : Math.max(0, Math.min(1, this.volume));
    const t = audioCtx.currentTime;
    const param = this.gainNode.gain;
    param.cancelScheduledValues(t);
    param.setValueAtTime(g, t);
  }

  connectRecordTap() {
    if (!this.gainNode || !recordDestination || this.recordTapConnected) return;
    this.gainNode.connect(recordDestination);
    this.recordTapConnected = true;
  }

  disconnectRecordTap() {
    if (!this.gainNode || !recordDestination || !this.recordTapConnected) return;
    try {
      this.gainNode.disconnect(recordDestination);
    } catch (_) {
      /* ignore */
    }
    this.recordTapConnected = false;
  }

  /** Close this track's WebSocket and reset streaming state; keep the card. */
  stopStreaming() {
    if (this.closed) return;
    this.endViz();
    clearTimeout(this._oscConfigTimer);
    this._oscConfigTimer = null;
    try {
      if (
        this.ws &&
        (this.ws.readyState === WebSocket.CONNECTING || this.ws.readyState === WebSocket.OPEN)
      ) {
        this.ws.close(1000, "user stop");
      }
    } catch (_) {
      /* ignore */
    }
    this.ws = null;
    this.ready = false;
    try {
      this.workletNode?.disconnect();
    } catch (_) {
      /* ignore */
    }
    this.workletNode = null;
    if (this.el.status) this.el.status.textContent = "Stopped";
    this.syncStartButton();
  }

  getMusicGenerationConfig() {
    const bpm = Math.min(200, Math.max(60, Math.trunc(Number(this.el.bpm.value) || 120)));
    const density = Math.min(1, Math.max(0, Number.parseFloat(this.el.density.value)));
    const brightness = Math.min(1, Math.max(0, Number.parseFloat(this.el.brightness.value)));
    const temperature = Math.min(3, Math.max(0, Number.parseFloat(this.el.temperature.value)));
    const scale = String(this.el.scale?.value ?? "").trim();
    let muteDrums = this.el.muteDrums.checked === true;
    let onlyBassAndDrums = this.el.onlyBassAndDrums.checked === true;
    if (onlyBassAndDrums && muteDrums) muteDrums = false;
    return {
      bpm,
      density,
      brightness,
      muteDrums,
      onlyBassAndDrums,
      temperature,
      ...(scale ? { scale } : {}),
    };
  }

  sendConfigDebounced() {
    if (!this.ready || !this.ws || this.ws.readyState !== WebSocket.OPEN) return;
    clearTimeout(this.debounceTimer);
    this.debounceTimer = setTimeout(() => {
      this.debounceTimer = null;
      try {
        this.ws.send(
          JSON.stringify({
            type: "config",
            musicGenerationConfig: this.getMusicGenerationConfig(),
          }),
        );
      } catch (_) {
        /* ignore */
      }
    }, 160);
  }

  shouldSendOscConfig(nextConfig) {
    if (!this._oscLastSentConfig) return true;
    const prev = this._oscLastSentConfig;
    const densityChanged = Math.abs((nextConfig.density ?? 0) - (prev.density ?? 0)) > OSC_CONFIG_EPSILON;
    const brightnessChanged = Math.abs((nextConfig.brightness ?? 0) - (prev.brightness ?? 0)) > OSC_CONFIG_EPSILON;
    const muteChanged = Boolean(nextConfig.muteDrums) !== Boolean(prev.muteDrums);
    const onlyChanged = Boolean(nextConfig.onlyBassAndDrums) !== Boolean(prev.onlyBassAndDrums);
    const tempChanged = Math.abs((nextConfig.temperature ?? 0) - (prev.temperature ?? 0)) > OSC_CONFIG_EPSILON;
    return densityChanged || brightnessChanged || muteChanged || onlyChanged || tempChanged;
  }

  sendConfigFromOscLimited() {
    if (!this.ready || !this.ws || this.ws.readyState !== WebSocket.OPEN) return;
    const cfg = this.getMusicGenerationConfig();
    if (!this.shouldSendOscConfig(cfg)) return;
    const now = Date.now();
    const elapsed = now - this._oscConfigLastSentAt;
    const sendNow = () => {
      if (!this.ws || this.ws.readyState !== WebSocket.OPEN) return;
      const next = this.getMusicGenerationConfig();
      if (!this.shouldSendOscConfig(next)) return;
      try {
        this.ws.send(JSON.stringify({ type: "config", musicGenerationConfig: next }));
        this._oscConfigLastSentAt = Date.now();
        this._oscLastSentConfig = { ...next };
      } catch (_) {
        /* ignore */
      }
    };
    if (elapsed >= OSC_CONFIG_MIN_INTERVAL_MS) {
      clearTimeout(this._oscConfigTimer);
      this._oscConfigTimer = null;
      sendNow();
      return;
    }
    clearTimeout(this._oscConfigTimer);
    const wait = OSC_CONFIG_MIN_INTERVAL_MS - elapsed;
    this._oscConfigTimer = setTimeout(() => {
      this._oscConfigTimer = null;
      sendNow();
    }, wait);
  }

  sendPromptDebounced() {
    if (!this.ready || !this.ws || this.ws.readyState !== WebSocket.OPEN) return;
    clearTimeout(this.debounceTimer);
    this.debounceTimer = setTimeout(() => {
      this.debounceTimer = null;
      const text = String(this.el.prompt.value ?? "").trim();
      if (!text) return;
      try {
        this.ws.send(JSON.stringify({ type: "prompt", text }));
      } catch (_) {
        /* ignore */
      }
    }, 220);
  }

  /** Decode an incoming PCM chunk and hand it to the audio-thread ring buffer. */
  pushPcmChunk(pcmBytes) {
    if (!this.workletNode || this.closed) return;
    const planar = pcmBytesToPlanarFloat32(pcmBytes);
    if (!planar) return;
    this.workletNode.port.postMessage(
      { left: planar.left, right: planar.right },
      [planar.left.buffer, planar.right.buffer],
    );
  }

  async start() {
    if (this.closed) {
      return;
    }
    if (this.ws && (this.ws.readyState === WebSocket.CONNECTING || this.ws.readyState === WebSocket.OPEN)) {
      return;
    }

    this.ws = null;
    this.ready = false;

    await ensureAudioContext();
    await ensurePcmWorkletModule(audioCtx);
    this.ctx = audioCtx;

    this.disconnectRecordTap();
    try {
      this.workletNode?.disconnect();
    } catch (_) {
      /* ignore */
    }
    try {
      this.gainNode?.disconnect();
    } catch (_) {
      /* ignore */
    }

    this.gainNode = audioCtx.createGain();
    this.applyGain();
    this.gainNode.connect(audioCtx.destination);

    this.workletNode = new AudioWorkletNode(audioCtx, PCM_WORKLET_NAME, {
      numberOfInputs: 0,
      numberOfOutputs: 1,
      outputChannelCount: [2],
    });
    this.workletNode.onprocessorerror = (e) => {
      console.error("[track", this.id, "] worklet processor error", e);
    };
    this.workletNode.connect(this.gainNode);
    this.connectRecordTap();

    this.el.status.textContent = "Connecting...";
    this.syncStartButton();
    pushGeneratingVisual();
    this._vizActive = true;

    const url = lyriaWsUrl();
    const ws = new WebSocket(url);
    ws.binaryType = "arraybuffer";
    this.ws = ws;

    ws.onopen = () => {
      this.syncStartButton();
      this.syncStopButton();
      const promptText = String(this.el.prompt.value ?? "").trim() || "Calm instrumental electronic bed; no vocals.";
      const initPayload = {
        type: "init",
        prompt: promptText,
        musicGenerationConfig: this.getMusicGenerationConfig(),
      };
      ws.send(JSON.stringify(initPayload));
    };

    ws.onmessage = (ev) => {
      if (typeof ev.data === "string") {
        try {
          const msg = JSON.parse(ev.data);
          if (msg.type === "ready") {
            this.ready = true;
            this.el.status.textContent = "Streaming";
            this.endViz();
            this.syncStartButton();
            this.syncStopButton();
          } else if (msg.type === "ended") {
            this.ready = false;
            this.el.status.textContent = "Stopped";
            this.endViz();
            this.syncStartButton();
          } else if (msg.type === "error") {
            console.error("[track", this.id, "] server error JSON", msg);
            this.el.status.textContent = msg.message || "Error";
            setStatus(msg.message || "Track error", true);
            this.endViz();
            this.syncStartButton();
          }
        } catch (_) {}
        return;
      }
      if (ev.data instanceof ArrayBuffer) {
        this.pushPcmChunk(new Uint8Array(ev.data));
      }
    };

    ws.onerror = (e) => {
      console.error("WS error", e);
      this.el.status.textContent = "WebSocket error";
      setStatus("WebSocket error on a track.", true);
      this.endViz();
      this.ws = null;
      this.ready = false;
      this.syncStartButton();
    };

    ws.onclose = (_e) => {
      this.ws = null;
      if (!this.closed) {
        this.el.status.textContent = "Stopped";
      }
      this.ready = false;
      this.endViz();
      this.syncStartButton();
    };
  }

  destroy() {
    this.closed = true;
    clearTimeout(this.debounceTimer);
    clearTimeout(this._oscConfigTimer);
    this._oscConfigTimer = null;
    if (this._oscVolumeRaf) {
      cancelAnimationFrame(this._oscVolumeRaf);
      this._oscVolumeRaf = null;
    }
    try {
      this.ws?.close();
    } catch (_) {
      /* ignore */
    }
    this.ws = null;
    this.disconnectRecordTap();
    try {
      this.workletNode?.disconnect();
    } catch (_) {
      /* ignore */
    }
    this.workletNode = null;
    try {
      this.gainNode?.disconnect();
    } catch (_) {
      /* ignore */
    }
    this.gainNode = null;
    this.rowEl?.remove();
    const i = tracks.indexOf(this);
    if (i !== -1) tracks.splice(i, 1);
    updateStopAll();
  }
}

function addTrack() {
  const master = tracks[0] ?? null;
  const t = new RealtimeTrack();
  if (master) {
    if (syncTempoEl?.checked) t.el.bpm.value = String(master.el.bpm.value);
    if (syncKeyEl?.checked) t.el.scale.value = String(master.el.scale.value);
  }
  tracks.push(t);
  updateStopAll();
}

function stopAllTracks() {
  for (const t of [...tracks]) {
    t.destroy();
  }
  setStatus("All tracks stopped.");
}

addTrackBtn.addEventListener("click", async () => {
  addTrackBtn.disabled = true;
  try {
    await ensureAudioContext();
    addTrack();
    setStatus("Track added — set prompt / BPM / density, then press Start.");
  } finally {
    addTrackBtn.disabled = false;
  }
});

stopAllBtn.addEventListener("click", () => {
  stopAllTracks();
});

startRecordingBtn?.addEventListener("click", () => {
  void startRecordingMix();
});

stopRecordingBtn?.addEventListener("click", () => {
  stopRecordingMix();
});

syncTempoEl?.addEventListener("change", () => {
  if (!syncTempoEl.checked || tracks.length < 2) return;
  syncTempoFromTrack(tracks[0]);
});

syncKeyEl?.addEventListener("change", () => {
  if (!syncKeyEl.checked || tracks.length < 2) return;
  syncScaleFromTrack(tracks[0]);
});

fetch("/api/health")
  .then((r) => r.json())
  .then((d) => {
    if (d.geminiKeyLoaded === false) {
      setStatus(
        "Server has no GEMINI_API_KEY. Put GEMINI_API_KEY=... in .env next to server.js, save, then restart npm start.",
        true,
      );
    }
  })
  .catch(() => {});

ensureOscHud();
addSandplayPrepareButton();
connectOscControlWs();
startFigureStaleWatchdog();

updateStopAll();
updateRecordingButtons();
updateDownloadLink();