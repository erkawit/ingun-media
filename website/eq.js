// The equalizer demo: ten Web Audio filters, a sample loop made in code, or a file the visitor picks (it never leaves the browser).
{
const $ = id => document.getElementById(id), L = (th, en) => document.documentElement.lang === "th" ? th : en;
const FREQ = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000], MAX = 12;
const name = f => f < 1000 ? String(f) : f / 1000 + "k";
const PRESETS = [
  ["ปกติ", "Flat", [0,0,0,0,0,0,0,0,0,0]],
  ["เบสแน่น", "Bass", [7,6,4,1,-1,-1,0,0,1,1]],
  ["เสียงร้องชัด", "Vocal", [-4,-3,-1,1,3,5,5,3,1,0]],
  ["ใสขึ้น", "Bright", [0,0,0,-1,-1,0,2,4,6,7]],
  ["ฟังตอนดึก", "Late night", [-8,-6,-3,0,2,2,1,-1,-3,-5]],
  ["วิทยุเก่า", "Old radio", [-12,-12,-9,-2,5,8,5,-4,-12,-12]]
];
let gains = [...PRESETS[0][2]], on = true, playing = false, file = "", failed = false;

const filters = ctx => FREQ.map((f, i) => {
  const b = ctx.createBiquadFilter(); b.type = !i ? "lowshelf" : i === FREQ.length - 1 ? "highshelf" : "peaking"; b.frequency.value = f; b.Q.value = 1.1; return b;
});
// A silent copy of the filters gives the exact curve before any sound starts.
const model = filters(new OfflineAudioContext(1, 1, 44100));
const N = 240, hz = Float32Array.from({ length: N }, (_, i) => 20 * 1000 ** (i / (N - 1))), mag = new Float32Array(N), phase = new Float32Array(N);
const curve = () => {
  const db = new Float32Array(N);
  if (on) model.forEach((b, i) => { b.gain.value = gains[i]; b.getFrequencyResponse(hz, mag, phase); for (let n = 0; n < N; n++) db[n] += 20 * Math.log10(mag[n]) });
  return db;
};

let ctx, chain, pre, scope, bins, loop, media, mediaNode, url;
const sample = () => { // 4 bars at 96 bpm: kick, hat, bass and a soft chord, so every band has something to change
  const sr = ctx.sampleRate, beat = 60 / 96, len = Math.round(16 * beat * sr), buf = ctx.createBuffer(1, len, sr), d = buf.getChannelData(0), T = 2 * Math.PI;
  const add = (at, dur, fn) => { const s = Math.round(at * sr); for (let i = 0; i < dur * sr; i++) d[(s + i) % len] += fn(i / sr) };
  const midi = n => 440 * 2 ** ((n - 69) / 12), tune = [76, 79, 81, 79, 76, 74, 72, 74];
  [[45, [57, 60, 64, 67]], [41, [57, 60, 65, 69]], [48, [55, 60, 64, 67]], [43, [55, 59, 62, 69]]].forEach(([root, chord], bar) => {
    const t = bar * 4 * beat;
    chord.forEach(n => { const f = midi(n); add(t, 4 * beat, x => .035 * Math.min(1, x * 6) * Math.exp(-x * .7) * (Math.sin(T * f * x) + .4 * Math.sin(T * 2 * f * x) + .2 * Math.sin(T * 3.01 * f * x))) });
    [0, 1.5, 2.5].forEach(b => { const f = midi(root - 12); add(t + b * beat, beat * .9, x => .22 * Math.exp(-x * 4) * (Math.sin(T * f * x) + .5 * Math.sin(T * 2 * f * x))) });
    [0, 2].forEach(b => add(t + b * beat, .3, x => .5 * Math.exp(-x * 13) * Math.sin(T * (46 * x + 5 * (1 - Math.exp(-x * 30))))));
    [1, 3].forEach(b => add(t + b * beat, .18, x => Math.exp(-x * 26) * (.24 * (Math.random() * 2 - 1) + .1 * Math.sin(T * 190 * x))));
    for (let b = 0; b < 8; b++) { let last = 0; add(t + b * beat / 2, .07, x => { const w = Math.random() * 2 - 1, y = w - last; last = w; return .16 * Math.exp(-x * 45) * y }) }
    [0, 1.5, 3].forEach((b, k) => { const f = midi(tune[(bar * 2 + k) % 8]); add(t + b * beat, 1.2, x => .09 * Math.min(1, x * 200) * Math.exp(-x * 4) * (Math.sin(T * f * x) + .3 * Math.sin(T * 4 * f * x) * Math.exp(-x * 9))) });
  });
  return buf;
};
const setup = () => {
  ctx = new AudioContext(); chain = filters(ctx); pre = ctx.createGain(); scope = ctx.createAnalyser(); scope.fftSize = 4096; scope.smoothingTimeConstant = .82; bins = new Uint8Array(scope.frequencyBinCount);
  const limit = ctx.createDynamicsCompressor(); limit.threshold.value = -3; limit.ratio.value = 20; limit.knee.value = 0; limit.attack.value = .002;
  [pre, ...chain, limit, scope, ctx.destination].reduce((a, b) => (a.connect(b), b));
  apply();
};
const apply = () => {
  if (!ctx) return;
  const t = ctx.currentTime, peak = Math.max(0, ...curve());
  chain.forEach((b, i) => b.gain.setTargetAtTime(on ? gains[i] : 0, t, .02));
  pre.gain.setTargetAtTime(10 ** (-peak * .6 / 20), t, .02); // leave room for boosted bands
};
const stop = () => { loop?.stop(); loop = null; media?.pause(); playing = false };
const start = async () => {
  if (!ctx) setup();
  failed = false; playing = true; label(); await ctx.resume();
  if (!playing) return;
  if (url) {
    if (!media) { media = new Audio(); media.loop = true; mediaNode = ctx.createMediaElementSource(media); mediaNode.connect(pre) }
    if (media.src !== url) media.src = url;
    try { await media.play() } catch (e) { if (e.name !== "AbortError") { stop(); failed = true; label() } return }
  } else if (!loop) { loop = ctx.createBufferSource(); loop.buffer = start.buf ??= sample(); loop.loop = true; loop.connect(pre); loop.start() }
  requestAnimationFrame(tick);
};
$("play").onclick = () => { if (playing) { stop(); label(); draw() } else start() };
$("pickfile").onchange = e => { const f = e.target.files[0]; if (!f) return; stop(); const old = url; url = URL.createObjectURL(f); if (old) URL.revokeObjectURL(old); file = f.name; start() };
$("power").onclick = () => { on = !on; label(); apply(); draw() };

const cv = $("curve"), g = cv.getContext("2d");
const draw = () => {
  const r = Math.min(2, devicePixelRatio), w = cv.clientWidth, h = cv.clientHeight; if (!w) return;
  if (cv.width !== Math.round(w * r) || cv.height !== Math.round(h * r)) { cv.width = Math.round(w * r); cv.height = Math.round(h * r) }
  g.setTransform(r, 0, 0, r, 0, 0); g.clearRect(0, 0, w, h);
  const s = getComputedStyle(cv), ac = s.color, line = s.borderTopColor, x = f => Math.log(f / 20) / Math.log(1000) * w, y = d => h / 2 - d / 16 * (h / 2);
  if (playing && scope) {
    scope.getByteFrequencyData(bins); g.fillStyle = ac; g.globalAlpha = .22; const n = Math.max(24, Math.min(72, w / 14 | 0)), res = ctx.sampleRate / scope.fftSize;
    for (let i = 0; i < n; i++) { const a = 20 * 1000 ** (i / n), b = 20 * 1000 ** ((i + 1) / n); let m = 0; for (let k = Math.round(a / res); k <= Math.max(Math.round(a / res), b / res) && k < bins.length; k++) m = Math.max(m, bins[k]); const v = m / 255 * h * .92; g.fillRect(x(a) + 1, h - v, w / n - 2, v) }
    g.globalAlpha = 1;
  }
  g.strokeStyle = line; g.lineWidth = 1; g.beginPath(); [-12, -6, 0, 6, 12].forEach(d => { g.moveTo(0, y(d)); g.lineTo(w, y(d)) }); FREQ.forEach(f => { g.moveTo(x(f), 0); g.lineTo(x(f), h) }); g.stroke();
  const db = curve(); g.beginPath(); db.forEach((d, i) => g.lineTo(i / (N - 1) * w, Math.max(2, Math.min(h - 2, y(d))))); g.strokeStyle = ac; g.lineWidth = 3; g.lineJoin = "round"; g.stroke();
};
let ticking = false;
const tick = () => { if (ticking) return; ticking = true; const f = () => { draw(); if (playing) requestAnimationFrame(f); else ticking = false }; f() };

const ranges = FREQ.map((f, i) => {
  const l = document.createElement("label"), o = document.createElement("output"), r = document.createElement("input"), n = document.createElement("span");
  r.type = "range"; r.min = -MAX; r.max = MAX; r.step = .5; n.textContent = name(f); l.append(o, r, n); $("faders").append(l);
  r.oninput = () => { gains[i] = +r.value; sync() }; r.ondblclick = () => { gains[i] = 0; sync() };
  return [r, o];
});
const sync = () => {
  ranges.forEach(([r, o], i) => { const v = gains[i], t = (v > 0 ? "+" : v < 0 ? "−" : "") + Math.abs(v); r.value = v; o.textContent = t; r.setAttribute("aria-label", FREQ[i] + " Hz"); r.setAttribute("aria-valuetext", t + " dB") });
  [...$("presets").children].forEach((b, i) => b.setAttribute("aria-pressed", PRESETS[i][2].every((v, k) => v === gains[k])));
  apply(); if (!playing) draw();
};
const label = () => {
  $("play").innerHTML = `<svg class="i" aria-hidden="true"><use href="#i-${playing ? "pause" : "play"}"/></svg>`; $("play").append(playing ? L("หยุด", "Pause") : L("เล่น", "Play"));
  $("power").textContent = on ? L("อีควอไลเซอร์: เปิด", "Equalizer: on") : L("อีควอไลเซอร์: ปิด", "Equalizer: off"); $("power").setAttribute("aria-pressed", on);
  $("src-name").textContent = failed ? L("เบราว์เซอร์นี้เปิดไฟล์นี้ไม่ได้ ลองไฟล์อื่น เช่น MP3", "This browser can’t play that file. Try another one, such as an MP3") : file || L("เพลงตัวอย่าง", "Sample track");
};
const text = () => {
  $("presets").replaceChildren(...PRESETS.map(p => { const b = document.createElement("button"); b.type = "button"; b.className = "pill"; b.textContent = L(p[0], p[1]); b.onclick = () => { gains = [...p[2]]; sync() }; return b }));
  $("presets").setAttribute("aria-label", L("ค่าสำเร็จรูป", "Presets")); cv.setAttribute("aria-label", L("กราฟการปรับเสียงตามย่านความถี่", "Graph of the equalizer across frequencies"));
  label(); sync();
};
addEventListener("langchange", text); addEventListener("themechange", draw); addEventListener("resize", draw);
text();
}
