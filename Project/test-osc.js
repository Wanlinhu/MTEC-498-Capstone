import osc from "osc";

const HOST = process.env.OSC_HOST || "127.0.0.1";
const PORT = Number(process.env.OSC_PORT || 7400);
const REPEAT_MS = 100;
const DEFAULT_STEP_SECONDS = 20;

const udp = new osc.UDPPort({
  localAddress: "0.0.0.0",
  localPort: 0,
  remoteAddress: HOST,
  remotePort: PORT,
  metadata: false,
});

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function send(address, args = []) {
  udp.send({ address, args });
  console.log(`[osc] -> ${address} ${args.join(" ")}`.trim());
}

function parseArgs(argv) {
  const out = {
    stepSeconds: DEFAULT_STEP_SECONDS,
    loop: false,
    manual: false,
  };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === "--loop") out.loop = true;
    if (a === "--manual") out.manual = true;
    if (a === "--step") {
      const v = Number(argv[i + 1]);
      if (Number.isFinite(v) && v > 0) out.stepSeconds = v;
      i += 1;
    }
  }
  return out;
}

function clamp01(v) {
  const n = Number(v);
  if (!Number.isFinite(n)) return 0;
  return Math.max(0, Math.min(1, n));
}

function printState(state) {
  console.log(
    `[state] tree=${state.figures.tree.toFixed(2)} house=${state.figures.house.toFixed(2)} person=${state.figures.person.toFixed(2)} motion=${state.motion.toFixed(2)} exposed=${state.exposed.toFixed(2)} idle=${state.idle}`,
  );
}

function sendState(state, verbose = false) {
  const emit = verbose ? send : (address, args = []) => udp.send({ address, args });
  emit("/idle", [state.idle]);
  emit("/sand/motion", [state.motion]);
  emit("/sand/exposed", [state.exposed]);
  emit("/figure", ["tree", state.figures.tree]);
  emit("/figure", ["house", state.figures.house]);
  emit("/figure", ["person", state.figures.person]);
}

async function rampStateValue(state, path, from, to, durationMs) {
  const steps = 10;
  for (let i = 0; i <= steps; i += 1) {
    const t = i / steps;
    const v = from + (to - from) * t;
    if (path[0] === "figures") state.figures[path[1]] = clamp01(v);
    if (path[0] === "motion") state.motion = clamp01(v);
    if (path[0] === "exposed") state.exposed = clamp01(v);
    await sleep(durationMs / steps);
  }
}

async function runScenario(stepMs) {
  const state = {
    idle: 0,
    motion: 0.2,
    exposed: 0.2,
    figures: { tree: 0, house: 0, person: 0 },
  };
  const repeater = setInterval(() => {
    // Keep re-sending full state so receivers behave like continuous Max output.
    sendState(state, false);
  }, REPEAT_MS);

  console.log("[step] 空盘");
  sendState(state, true);
  printState(state);
  try {
    await sleep(stepMs);

    console.log("[step] 放树");
    await rampStateValue(state, ["figures", "tree"], state.figures.tree, 1, stepMs);
    printState(state);
    sendState(state, true);
    await sleep(stepMs);

    console.log("[step] 推沙");
    await rampStateValue(state, ["motion"], state.motion, 0.8, stepMs);
    printState(state);
    sendState(state, true);
    await sleep(stepMs);

    console.log("[step] 露出玻璃");
    await rampStateValue(state, ["exposed"], state.exposed, 0.85, stepMs);
    printState(state);
    sendState(state, true);
    await sleep(stepMs);

    console.log("[step] 放房子");
    await rampStateValue(state, ["figures", "house"], state.figures.house, 1, stepMs);
    printState(state);
    sendState(state, true);
    await sleep(stepMs);

    console.log("[step] 拿走树");
    state.figures.tree = 0;
    printState(state);
    sendState(state, true);
    await sleep(stepMs);

    console.log("[step] 静止 idle=1");
    state.idle = 1;
    printState(state);
    sendState(state, true);
    await sleep(stepMs);

    console.log("[step] 结束");
  } finally {
    clearInterval(repeater);
  }
}

function runManualMode() {
  const state = {
    figures: { tree: 0, house: 0, person: 0 },
    motion: 0.5,
    exposed: 0.5,
    idle: 0,
  };
  let timer = null;

  const stop = () => {
    if (timer) {
      clearInterval(timer);
      timer = null;
    }
    process.stdin.setRawMode(false);
    process.stdin.pause();
    udp.close();
    process.exit(0);
  };

  const toggleFigure = (key) => {
    const next = state.figures[key] > 0 ? 0 : 1;
    state.figures[key] = next;
  };

  console.log("[manual] 1/2/3 toggle tree/house/person, arrows adjust motion/exposed, i toggle idle, q quit");
  printState(state);
  sendState(state, true);

  timer = setInterval(() => {
    sendState(state, false);
  }, REPEAT_MS);

  process.stdin.setRawMode(true);
  process.stdin.resume();
  process.stdin.on("data", (buf) => {
    const key = buf.toString("utf8");
    if (key === "q" || key === "\u0003") {
      console.log("[manual] exit");
      stop();
      return;
    }
    if (key === "1") toggleFigure("tree");
    if (key === "2") toggleFigure("house");
    if (key === "3") toggleFigure("person");
    if (key === "i" || key === "I") state.idle = state.idle ? 0 : 1;
    if (key === "\u001b[A") state.motion = clamp01(state.motion + 0.1); // up
    if (key === "\u001b[B") state.motion = clamp01(state.motion - 0.1); // down
    if (key === "\u001b[C") state.exposed = clamp01(state.exposed + 0.1); // right
    if (key === "\u001b[D") state.exposed = clamp01(state.exposed - 0.1); // left
    printState(state);
    sendState(state, true);
  });
}

udp.on("ready", async () => {
  const opts = parseArgs(process.argv.slice(2));
  console.log(`[osc] sender ready -> ${HOST}:${PORT}`);
  if (opts.manual) {
    runManualMode();
    return;
  }
  const stepMs = Math.round(opts.stepSeconds * 1000);
  console.log(`[osc] step=${opts.stepSeconds}s loop=${opts.loop ? "on" : "off"}`);
  try {
    do {
      await runScenario(stepMs);
    } while (opts.loop);
  } finally {
    udp.close();
    process.exit(0);
  }
});

udp.on("error", (err) => {
  console.error("[osc] sender error:", err?.message || err);
  process.exit(1);
});

udp.open();
