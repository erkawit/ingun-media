{
const $ = id => document.getElementById(id), root = document.documentElement;
const store = (k, v) => { try { if (v === undefined) return localStorage[k]; localStorage[k] = v } catch {} };
const { GROUPS, PAGES, TOUR, KEYS } = window.MANUAL;
const DEVICES = [["windows", "Windows"], ["mac", "Mac"], ["android", "Android"]];
let lang = store("lang") || (/^th/i.test(navigator.language) ? "th" : "en");
let device = store("manualDevice"); if (!DEVICES.some(d => d[0] === device)) device = /Android/i.test(navigator.userAgent) ? "android" : /Mac/i.test(navigator.userAgent) ? "mac" : "windows";
let read = new Set((store("manualRead") || "").split(",").filter(id => PAGES.slice(1).some(p => p.id === id)));
const TOTAL = PAGES.length - 1; // the welcome page is not a chapter
let page = PAGES[0];
const L = (th, en) => lang === "th" ? th : en, T = p => p[lang === "th" ? "th" : "en"];
const el = (tag, cls, text) => { const e = document.createElement(tag); if (cls) e.className = cls; if (text !== undefined) e.textContent = text; return e };
const button = (cls, text, f) => { const b = el("button", cls, text); b.type = "button"; b.onclick = f; return b };

/* The mascot, redrawn from the logo so its face can change. */
const N = "#020d34";
const EYES = {
  open: `<g class="lid" stroke="none"><ellipse cx="183" cy="242" rx="20" ry="26" fill="${N}"/><ellipse cx="329" cy="242" rx="20" ry="26" fill="${N}"/><circle cx="190" cy="232" r="6" fill="#fff"/><circle cx="336" cy="232" r="6" fill="#fff"/></g>`,
  happy: `<path d="M160 250q23-32 46 0M306 250q23-32 46 0"/>`,
  wink: `<ellipse cx="183" cy="242" rx="20" ry="26" fill="${N}" stroke="none"/><path d="M306 246q23-23 46 0"/>`,
  sleep: `<path d="M160 238q23 25 46 0M306 238q23 25 46 0"/>`,
  look: `<circle cx="183" cy="242" r="30" fill="#fff" stroke-width="9"/><circle cx="329" cy="242" r="30" fill="#fff" stroke-width="9"/><circle cx="194" cy="245" r="14" fill="${N}" stroke="none"/><circle cx="340" cy="245" r="14" fill="${N}" stroke="none"/>`
};
EYES.wow = EYES.open;
const BODY = `<path fill="${N}" stroke="light-dark(${N},#ebe8ee)" stroke-width="5" d="M22 72Q22 5 85 5H135Q165 5 181 32L199 64H313L331 32Q347 5 377 5H427Q490 5 490 72V322Q490 378 434 424 372 474 278 506 256 512 234 506 140 474 78 424 22 378 22 322Z"/><path fill="#b080f8" d="M40 120V72Q40 21 88 21H132Q154 21 166 42L186 77H98Q66 77 64 112 48 114 40 120Z"/><path fill="#ff2fb3" d="M472 120V72Q472 21 424 21H380Q358 21 346 42L326 77H414Q446 77 448 112 464 114 472 120Z"/><path fill="#fff" d="M78 121V112Q78 91 100 91H412Q434 91 434 112V121Z"/><path stroke="#cfc0ee" stroke-width="13" stroke-linecap="round" d="M106 107H407"/><path stroke="#5a14f0" stroke-width="13" stroke-linecap="round" d="M106 107H245"/><circle cx="245" cy="107" r="12" fill="#5a14f0"/><path fill="url(#fur)" d="M38 155Q38 133 60 133H452Q474 133 474 155V322Q474 370 424 412 366 460 272 490 256 495 240 490 146 460 88 412 38 370 38 322Z"/>`;
const cat = (mood = "open") => `<svg class="cat" viewBox="16 0 480 512" aria-hidden="true">${BODY}<path fill="#fff" d="M99 256Q102 194 131 168 153 148 176 170L198 187Q206 192 216 192H296Q306 192 314 187L336 170Q359 148 381 168 410 194 412 256 414 348 256 348 98 348 99 256Z"/><g fill="none" stroke="${N}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round">${EYES[mood] || EYES.open}${mood === "wow" ? `<ellipse cx="256" cy="304" rx="13" ry="16" fill="${N}" stroke="none"/>` : `<path d="M209 281Q212 297 231 297 256 297 256 276 256 297 281 297 300 297 303 281"/>`}</g><path fill="${N}" d="M242 262Q242 254 250 254H262Q270 254 270 262 270 268 256 279 242 268 242 262Z"/><path stroke="#23f5da" stroke-width="15" stroke-linecap="round" d="M149 398V412M172 387V421M196 374V431M316 374V431M340 387V421M363 398V412"/><path fill="#fff" stroke="#fff" stroke-width="16" stroke-linejoin="round" d="M232 373V438L284 405Z"/></svg>`;

/* The same cat with a job on its front instead of a face. */
const JOBS = {
  install: `<path d="M256 180V350M186 284 256 352 326 284M170 410H342"/>`,
  play: `<path d="M190 200V390L350 295Z"/>`,
  video: `<rect x="120" y="190" width="272" height="190" rx="28"/><path d="M168 330H250M290 330H344"/>`,
  library: `<path d="M215 370V215L335 190V345"/><circle cx="182" cy="370" r="33"/><circle cx="302" cy="345" r="33"/>`,
  equalizer: `<path d="M156 190V390M256 190V390M356 190V390M126 330H186M226 240H286M326 300H386"/>`,
  away: `<path d="M130 330V290A126 126 0 0 1 382 290V330"/><rect x="118" y="310" width="50" height="86" rx="22"/><rect x="344" y="310" width="50" height="86" rx="22"/>`
};
const badge = id => `<svg viewBox="16 0 480 512" aria-hidden="true">${BODY}<g fill="none" stroke="#fff" stroke-width="26" stroke-linecap="round" stroke-linejoin="round">${JOBS[id]}</g></svg>`;

const keyText = s => device !== "mac" ? s : s.replace("Ctrl+", "⌘").replace("Shift+", "⇧");
/* [[Ctrl+O]] is a key, {{Play all}} a button in the app. */
const inline = s => s.replace(/\[\[(.+?)\]\]/g, (_, k) => `<kbd>${keyText(k)}</kbd>`).replace(/\{\{(.+?)\}\}/g, `<b class="ui">$1</b>`);
const plain = s => { const d = new DOMParser().parseFromString(inline(s), "text/html"); d.querySelectorAll("[data-p]").forEach(e => { if (!e.dataset.p.includes(device)) e.remove() }); if (RELEASE.published) d.querySelectorAll("[data-soon]").forEach(e => e.remove()); return d.body };

/* A picture by name: the desktop or the phone one, in the light and dark look where there are both. */
const DESK = [1280, 800], PHONE = [720, 1600], two = (n, size) => [[`${n}-light.webp`, `${n}-dark.webp`], size];
const SHOTS = {
  music: { desk: two("app/music", DESK), android: two("app/phone-music", PHONE) },
  film: { desk: two("app/film", DESK), android: two("app/phone-film", PHONE) },
  eq: { desk: two("app/eq", DESK), android: two("app/phone-eq", PHONE) },
  library: { desk: two("app/library", DESK), android: two("app/phone-library", PHONE) },
  eq31: { desk: [["manual/eq31.webp"], DESK] },
  setup: { desk: [["manual/setup.webp"], [960, 580]] }
};
const picture = f => {
  const s = SHOTS[f.dataset.shot], [files, size] = (device === "android" && s.android) || s.desk, fr = el("div", "fr");
  if (size === PHONE) f.classList.add("ph");
  files.forEach((n, i) => { const m = new Image(...size); if (files.length > 1) m.className = i ? "dk" : "lt"; m.loading = "lazy"; m.alt = f.dataset.alt; m.src = "img/" + n; fr.append(m) });
  f.prepend(fr); f.append(el("figcaption", "", f.dataset.alt)); return fr;
};

const DEMOS = {
  tour(box) {
    const f = el("figure", "pic"); f.dataset.shot = "music"; f.dataset.alt = L("แตะตัวเลขบนภาพ หรือแตะรายการด้านล่าง", "Tap a number on the picture, or an item below"); box.className = ""; box.append(f);
    const fr = picture(f), list = el("ol", "spots"), all = [];
    const pick = n => all.forEach(([a, b], i) => [a, b].forEach(x => x.setAttribute("aria-pressed", i === n)));
    TOUR[device === "android" ? "android" : "desk"].forEach(([x, y, th, en, th2, en2], i) => {
      const p = button("pin", i + 1, () => pick(i)); p.style.left = x + "%"; p.style.top = y + "%"; p.setAttribute("aria-label", L(th, en)); fr.append(p);
      const b = button("", undefined, () => pick(i)), t = el("span"); b.append(el("i", "", i + 1), t); t.append(el("b", "", L(th, en))); const d = el("span"); d.innerHTML = inline(L(th2, en2)); t.append(d);
      const li = el("li"); li.append(b); list.append(li); all.push([p, b]);
    });
    box.append(list); pick(0);
  },
  /* A pretend film that answers the app's own keys and taps. */
  film(box, say) {
    const touch = device === "android", LEN = 180, clock = s => `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, "0")}`;
    let at = 42, on = false, vol = 80, speed = 1, a = null, b = null, off, tap;
    const f = el("div", "film"), flash = el("b"), track = el("div", "track"), part = el("u"), bar = el("i"), stat = el("div", "stat"), acts = el("div", "acts"), [sT, sV, sS] = [el("span"), el("span"), el("span")];
    f.innerHTML = `<svg viewBox="0 0 800 400" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><circle class="sun" cx="520" cy="190" r="44" fill="#ffe9a8"/><path fill="#7c1d86" d="M0 270 110 220l90 40 130-70 110 60 120-30 240 90v90H0z"/><path fill="#471267" d="M0 330l150-60 130 45 150-30 160 50 210-60v125H0z"/><path fill="#1d0838" d="M0 380l200-45 180 40 200-25 220 30v20H0z"/></svg>`;
    f.append(flash); f.tabIndex = 0; f.setAttribute("role", "group"); f.setAttribute("aria-label", L("หนังตัวอย่าง", "Sample film")); track.append(bar, part); stat.append(sT, sV, sS);
    const show = t => { flash.textContent = t; clearTimeout(off); off = setTimeout(() => flash.textContent = "", 800) };
    const draw = () => { f.classList.toggle("on", on); bar.style.width = at / LEN * 100 + "%"; part.hidden = a === null; if (a !== null) { part.style.left = a / LEN * 100 + "%"; part.style.width = Math.max(.6, ((b ?? a) - a) / LEN * 100) + "%" } sT.textContent = `${clock(at)} / ${clock(LEN)}`; sV.textContent = L("เสียง ", "Volume ") + vol + "%"; sS.textContent = L("ความเร็ว ", "Speed ") + speed.toFixed(2) + "×"; go.textContent = (on ? L("หยุดชั่วคราว", "Pause") : L("เล่น", "Play")) + (touch ? "" : " (Space)") };
    const toggle = () => { on = !on; show(on ? "▶" : "❚❚"); say(on ? L("กำลังเล่น", "Playing") : L("หยุดไว้ก่อน", "Paused")); draw() };
    const seek = s => { at = Math.min(LEN, Math.max(0, at + s)); show((s < 0 ? "−" : "+") + (Math.abs(s) === 60 ? L("1 นาที", "1 min") : Math.abs(s))); draw() };
    const louder = n => { vol = Math.min(200, Math.max(0, vol + n)); show(vol + "%"); say(vol > 100 ? L("เกิน 100% เสียงดังขึ้นแต่อาจแตกได้", "Above 100% it gets louder, but may distort.") : ""); draw() };
    const faster = v => { speed = Math.min(4, Math.max(.25, v)); show(speed.toFixed(2) + "×"); draw() };
    const mark = () => {
      if (a === null) { a = at; say(L("ตั้งจุดเริ่มแล้ว ปล่อยให้เล่นไปอีกนิด แล้วกดอีกครั้งเพื่อตั้งจุดจบ", "Start is set. Let it play a little, then press again for the end.")) }
      else if (b === null && at > a) { b = at; say(L("เล่นวนช่วงสีชมพูแล้ว กดอีกครั้งเพื่อเลิก", "The pink part now repeats. Press once more to stop.")) }
      else { a = b = null; say(L("เลิกวนแล้ว", "No longer repeating")) }
      draw();
    };
    const timer = setInterval(() => { if (!f.isConnected) return clearInterval(timer); if (!on) return; at += .25 * speed; if (b !== null && at >= b) at = a; if (at >= LEN) { at = LEN; on = false } draw() }, 250);
    const go = button("btn go", "", toggle), add = (t, k, fn) => acts.append(button("btn", t + (touch || !k ? "" : ` (${k})`), fn));
    acts.append(go);
    if (touch) { add(L("แตะสองครั้งฝั่งซ้าย", "Double-tap the left"), "", () => seek(-10)); add(L("แตะสองครั้งฝั่งขวา", "Double-tap the right"), "", () => seek(10)) }
    else { add(L("ถอย 5 วิ", "Back 5 s"), "←", () => seek(-5)); add(L("ข้าม 5 วิ", "Forward 5 s"), "→", () => seek(5)) }
    add(L("เบาลง", "Quieter"), "↓", () => louder(-5)); add(L("ดังขึ้น", "Louder"), "↑", () => louder(5)); add(L("วนช่วงนี้", "Repeat a part"), "L", mark); add(L("ช้าลง", "Slower"), "[", () => faster(speed - .05)); add(L("เร็วขึ้น", "Faster"), "]", () => faster(speed + .05));
    f.onclick = e => {
      if (!touch) return toggle();
      const now = Date.now(); if (now - (tap || 0) > 350) return tap = now;
      tap = 0; const r = f.getBoundingClientRect(), x = (e.clientX - r.left) / r.width; x > .35 && x < .65 ? toggle() : seek(x < .5 ? -10 : 10);
    };
    f.onkeydown = e => {
      if (e.ctrlKey || e.metaKey || e.altKey) return;
      const m = { " ": toggle, k: toggle, ArrowLeft: () => seek(e.shiftKey ? -60 : -5), ArrowRight: () => seek(e.shiftKey ? 60 : 5), ArrowUp: () => louder(5), ArrowDown: () => louder(-5), l: mark, "[": () => faster(speed - .05), "]": () => faster(speed + .05), Backspace: () => faster(1) }[e.key.length === 1 ? e.key.toLowerCase() : e.key];
      if (m) { e.preventDefault(); m() }
    };
    box.append(f, track, stat, acts); draw(); say(touch ? L("แตะสองครั้งที่ซ้าย กลาง หรือขวาของภาพ", "Double-tap the left, middle or right of the picture.") : L("คลิกที่ภาพ แล้วลองกดปุ่มบนแป้นพิมพ์จริงได้เลย", "Click the picture, then try the real keys on your keyboard."));
  },
  queue(box, say) {
    const songs = L(["เช้าริมทะเล", "ฝนกลางเดือนหก", "ทุ่งข้าวหลังฝน"], ["Paper Lanterns", "Night Bus Home", "Orchard Light"]), extra = L(["ขับรถเที่ยว", "ลมหนาวแรก"], ["Slow Tide", "First Frost"]);
    let q = [...songs], now = 0;
    const duo = el("div", "two"), left = el("div", "box"), right = el("div", "box"), acts = el("div", "acts"), note = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 18V6l10-2v12"/><circle cx="6.500" cy="18" r="2.500"/><circle cx="16.500" cy="16" r="2.500"/></svg>';
    const row = (t, cls) => { const r = el("div", "f" + cls); r.innerHTML = note; r.append(el("span", "", t)); return r };
    const small = (t, label, f, dead) => { const b = button("mini", t, f); b.setAttribute("aria-label", label); b.title = label; b.disabled = !!dead; return b };
    extra.forEach(t => {
      const r = row(t, ""), w = el("div", "acts"); left.append(r, w); w.style.margin = "0 0 12px";
      w.append(button("btn", L("เล่นเป็นรายการถัดไป", "Play next"), () => { q.splice(now + 1, 0, t); draw(); say(L(`“${t}” จะเล่นต่อจากเพลงนี้`, `“${t}” comes right after this one.`)) }), button("btn", L("เพิ่มลงคิว", "Add to queue"), () => { q.push(t); draw(); say(L(`“${t}” ไปต่อท้ายคิว`, `“${t}” went to the end.`)) }));
    });
    left.prepend(el("b", "", L("คลังสื่อ", "Library")));
    const draw = () => {
      right.replaceChildren(el("b", "", `${L("คิว", "Queue")}  ${now + 1}/${q.length}`), ...q.map((t, i) => {
        const r = row(t, i === now ? " now" : ""); if (i === now) r.setAttribute("aria-current", "true");
        r.append(small("↑", L("เลื่อนขึ้น: ", "Move up: ") + t, () => { [q[i - 1], q[i]] = [q[i], q[i - 1]]; if (now === i) now--; else if (now === i - 1) now++; draw() }, !i), small("×", L("นำออก: ", "Remove: ") + t, () => { q.splice(i, 1); if (i < now) now--; now = Math.min(now, q.length - 1); draw(); say(L("นำออกจากคิวแล้ว ไฟล์จริงยังอยู่", "Out of the queue. The file itself is still there.")) }, q.length === 1)); return r;
      }));
      next.disabled = now >= q.length - 1;
    };
    const next = button("btn go", L("ถัดไป", "Next"), () => { now++; draw(); say(L("กำลังเล่น ", "Now playing ") + q[now]) });
    acts.append(next, button("btn", L("เริ่มใหม่", "Start over"), () => { q = [...songs]; now = 0; draw(); say("") })); duo.append(left, right); box.append(duo, acts); draw(); say(L("ลองกดสองปุ่มนี้ แล้วดูว่าเพลงไปอยู่ตรงไหนของคิว", "Press both buttons and see where the song lands in the queue."));
  },
  eq(box, say) {
    const F = ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"], SET = [["เรียบ", "Flat", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]], ["เพิ่มเสียงทุ้ม", "Bass boost", [6, 5.5, 4.5, 2.5, .5, 0, 0, 0, 0, 0]], ["เน้นเสียงร้อง", "Vocals", [-3, -2.5, -1, .5, 2, 4, 4, 2.5, .5, -1]], ["ลูกทุ่ง หมอลำ", "Luk thung", [2.5, 3, 2, .5, 1, 2.5, 3.5, 3, 2, 1]], ["ร็อก", "Rock", [4.5, 3.5, 2, .5, -1, -.5, 1, 2.5, 3.5, 4]], ["เสียงพูด", "Speech", [-9, -6, -2, 1, 2.5, 4, 4, 2.5, -1, -4]]];
    const TIPS = [["เสียงต่ำสุด สั่นในอก", "the deepest rumble"], ["เสียงเบสและกลอง", "bass and drums"], ["ความอุ่นของเบส", "warmth of the bass"], ["ความหนาของเสียง", "body"], ["เสียงร้องช่วงล่าง", "lower voice"], ["เนื้อเสียงร้อง", "the voice itself"], ["ความชัดของคำพูด", "clarity of words"], ["ความคมของเสียง", "edge"], ["เสียง ส ซ และฉาบ", "S sounds and cymbals"], ["ประกายปลายเสียง", "air and sparkle"]];
    let g = [...SET[1][2]];
    const chips = el("div", "chips"), bands = el("div", "bands"), svg = document.createElementNS("http://www.w3.org/2000/svg", "svg"); svg.setAttribute("viewBox", "0 0 600 150"); svg.setAttribute("class", "curve"); svg.setAttribute("aria-hidden", "true");
    const draw = () => {
      const p = g.map((v, i) => [30 + i * 60, 75 - v * 4.4]), d = `M0 ${p[0][1]}H30` + p.slice(1).map(([x, y], i) => `C${x - 30} ${p[i][1]} ${x - 30} ${y} ${x} ${y}`).join("") + "H600";
      svg.innerHTML = `<path d="${d}V75H0Z" fill="var(--sky)" opacity=".28"/><path d="M0 75H600" stroke="var(--hair)" stroke-width="2"/><path d="${d}" fill="none" stroke="var(--blue)" stroke-width="4"/>`;
      [...bands.children].forEach((l, i) => { l.children[0].textContent = (g[i] > 0 ? "+" : "") + g[i]; l.children[1].value = g[i] }); [...chips.children].forEach((b, i) => b.setAttribute("aria-pressed", SET[i][2].every((v, n) => v === g[n])));
    };
    SET.forEach(([th, en, v]) => chips.append(button("btn", L(th, en), () => { g = [...v]; draw(); const top = Math.max(...v); say(top > 0 ? L(`ย่านที่เพิ่มมากสุด +${top} dB แอพจึงลดเสียงรวมให้เล็กน้อย เสียงจะไม่แตก`, `The highest band is +${top} dB, so the app turns the whole sound down a little to keep it clean.`) : L("ไม่ปรับอะไร ฟังตามต้นฉบับ", "Nothing changed: the original sound.")) })));
    F.forEach((f, i) => { const l = el("label"), r = el("input"); Object.assign(r, { type: "range", min: -15, max: 15, step: .5 }); r.setAttribute("aria-label", f + " Hz"); r.oninput = () => { g[i] = +r.value; draw(); say(`${f} Hz: ${L(...TIPS[i])}`) }; r.ondblclick = () => { g[i] = 0; draw() }; l.append(el("output"), r, el("span", "", f)); bands.append(l) });
    box.append(chips, svg, bands); draw(); say(L("เลือกพรีเซ็ต หรือเลื่อนทีละแถบเพื่อดูว่าแต่ละแถบคือเสียงอะไร", "Pick a preset, or move a band to learn which sound it is."));
  },
  quiz(box, say) {
    const pool = KEYS.flatMap(g => g.rows).filter(r => r.quiz), ask = el("p"), acts = el("div", "acts"); let last, score = 0, n = 0;
    const next = () => {
      const q = pool.filter(r => r !== last).sort(() => Math.random() - .5)[0]; last = q; ask.textContent = L("อยาก", "You want to: ") + L(q.th, q.en) + L(" กดปุ่มไหน", "");
      const opts = [q, ...pool.filter(r => r !== q).sort(() => Math.random() - .5).slice(0, 2)].sort(() => Math.random() - .5);
      acts.replaceChildren(...opts.map(o => button("btn", keyText(o.k[0]), () => { n++; if (o === q) score++; say((o === q ? L("ถูกต้อง เก่งมาก", "Right, well done") : L("ข้อที่แล้วยังไม่ใช่ คำตอบคือ ", "Not quite. The last answer was ") + keyText(q.k[0])) + L(`  ได้ ${score} จาก ${n}`, `  Score ${score} of ${n}`)); next(); acts.firstChild.focus({ preventScroll: true }) })));
    };
    box.append(ask, acts); next(); say(L("เลือกคำตอบได้เลย", "Pick an answer"));
  }
};
const TITLES = { film: ["ลองเล่น: คุมหนังด้วยปลายนิ้ว", "Try it: control the film"], queue: ["ลองเล่น: แซงคิวหรือต่อท้าย", "Try it: next, or last in line"], eq: ["ลองเล่น: ปั้นเสียง", "Try it: shape the sound"], quiz: ["เกมทายปุ่มลัด", "Shortcut quiz"] };

const keyTable = box => KEYS.forEach(g => {
  const w = el("div", "wide"), t = el("table"), h = el("tr"); h.append(el("th", "", L(g.th, g.en)), el("th", "", L("ปุ่ม", "Keys"))); t.append(h);
  g.rows.forEach(r => { const tr = el("tr"), k = el("td"); r.k.forEach(x => k.append(el("kbd", "", keyText(x)))); tr.append(el("td", "", L(r.th, r.en[0].toUpperCase() + r.en.slice(1))), k); t.append(tr) }); w.append(t); box.append(w);
});

const drawNav = () => {
  $("nav").replaceChildren(...GROUPS.flatMap(g => [el("h2", "", L(g.th, g.en)), ...PAGES.filter(p => p.g === g.id).flatMap(p => { const n = PAGES.indexOf(p), a = el("a"); a.href = "#" + p.id; const t = el("span", "tick" + (read.has(p.id) ? " y" : ""), read.has(p.id) ? "" : n || ""); if (!n) t.innerHTML = cat("happy"); if (read.has(p.id)) { t.setAttribute("role", "img"); t.setAttribute("aria-label", L("อ่านแล้ว", "Read")) } a.append(t, el("span", "", T(p).t)); if (p !== page) return a; a.setAttribute("aria-current", "page"); return [a, ...(n ? [...$("page").querySelectorAll("h2")].map((h, i) => { const x = el("a", "sub", `${n}.${i + 1} ${h.textContent}`); x.href = "#" + h.id; return x }) : [])] })]));
  const n = read.size, all = TOTAL, d = el("div"), b = el("div", "bar"), i = el("i"); i.style.width = n / all * 100 + "%"; b.append(i);
  d.append(el("span", "", n === all ? L("อ่านครบทุกบทแล้ว เก่งมาก", "Every page read. Well done!") : L(`อ่านแล้ว ${n} จาก ${all} บท`, `${n} of ${all} pages read`)), b); $("score").innerHTML = cat(n === all ? "happy" : n ? "open" : "sleep"); $("score").append(d);
};
const done = id => { if (read.has(id) || id === PAGES[0].id) return; read.add(id); store("manualRead", [...read].join(",")); drawNav(); if (read.size === TOTAL) party() };
const party = () => { if ($("page").querySelector(".party")) return; const b = el("div", "party"); b.innerHTML = cat("happy"); b.append(el("b", "", L("อ่านครบทุกบทแล้ว", "You have read every page")), el("p", "", L("น้อง IngUn ภูมิใจในตัวคุณ ไปเปิดเพลงโปรดกันเถอะ", "The IngUn cat is proud of you. Time to play something you love."))); $("page").querySelector(".next").before(b) };

let watch;
const render = (scroll = true) => {
  const [id, part] = decodeURIComponent(location.hash.slice(1)).split("/"); page = PAGES.find(p => p.id === id) || PAGES[0];
  const p = T(page), at = PAGES.indexOf(page), main = $("page"), body = el("div"), home = at === 0;
  root.lang = lang; document.title = (home ? "" : p.t + " | ") + L("คู่มือใช้งาน IngUn Media", "IngUn Media user guide");
  if (home) { const h = el("div", "hello"), t = el("div"), go = el("a", "btn", L("เริ่มจากติดตั้งแอพ", "Start with installing")); go.href = "#install"; t.append(el("h1", "", p.h), el("p", "sum", p.s), go); h.innerHTML = cat("happy"); h.prepend(t); body.append(h) }
  else { const g = GROUPS.find(g => g.id === page.g), h = el("div", "top"), t = el("div"); t.append(el("p", "crumb", L("บทที่ ", "Chapter ") + at + " / " + L(g.th, g.en)), el("h1", "", p.t), el("p", "sum", p.s)); h.innerHTML = cat(page.mood); h.prepend(t); body.append(h) }
  const dev = el("div", "dev"); dev.setAttribute("role", "group"); dev.setAttribute("aria-label", L("อุปกรณ์ของคุณ", "Your device"));
  DEVICES.forEach(([k, n]) => { const b = button("", n, () => { device = k; store("manualDevice", k); const y = scrollY; render(false); scrollTo(0, y); $("page").querySelector('.dev [aria-pressed="true"]').focus({ preventScroll: true }) }); b.setAttribute("aria-pressed", k === device); dev.append(b) });
  const text = plain(p.b); if (home) { dev.style.marginTop = "24px" } body.append(dev, ...text.childNodes);
  body.querySelectorAll("h2").forEach((h, i) => h.id = page.id + "/" + (i + 1));
  body.querySelectorAll(".tip,.warn").forEach(t => { const d = el("div"); d.append(...t.childNodes); t.innerHTML = cat(t.dataset.mood || (t.className === "tip" ? "wink" : "wow")); t.append(d) });
  body.querySelectorAll("[data-shot]").forEach(picture);
  body.querySelectorAll("[data-keys]").forEach(keyTable);
  body.querySelectorAll("[data-demo]").forEach(b => { const k = b.dataset.demo; b.className = "demo"; let say = () => {}, out; if (TITLES[k]) { const h = el("div", "h"); h.innerHTML = cat("wink"); h.append(el("span", "", L(...TITLES[k]))); b.append(h); out = el("p", "say"); out.setAttribute("aria-live", "polite"); say = s => out.textContent = s } DEMOS[k](b, say); if (out) b.append(out) });
  body.querySelectorAll(".pic img").forEach(m => { if (m.closest("[data-demo]")) return; const a = el("a", m.className); a.href = m.src; a.target = "_blank"; a.rel = "noopener"; a.setAttribute("aria-label", L("เปิดภาพขนาดเต็ม: ", "Open full-size picture: ") + m.alt); m.className = ""; m.replaceWith(a); a.append(m) });
  body.querySelectorAll("[data-cards]").forEach(c => { c.className = "cards"; c.dataset.cards.split(" ").forEach((id, i) => { const q = PAGES.find(x => x.id === id), a = el("a"), s = el("span"); a.href = "#" + id; a.style.setProperty("--k", ["var(--skysoft)", "var(--mintsoft)", "var(--greensoft)"][i % 3]); a.innerHTML = badge(id); s.append(el("b", "", T(q).t), el("small", "", T(q).s)); a.append(s); c.append(a) }) });
  const nx = el("div", "next"); [[at - 1, L("ก่อนหน้า", "Previous")], [at + 1, L("บทต่อไป", "Next")]].forEach(([i, l]) => { const q = PAGES[i] || (i > 0 && PAGES[0]); if (!q) return; const a = el("a"); a.href = "#" + q.id; a.append(el("small", "", PAGES[i] ? l : L("จบแล้ว", "The end")), document.createTextNode(PAGES[i] ? T(q).t : L("กลับหน้าแรกของคู่มือ", "Back to the first page"))); nx.append(a) }); body.append(nx);
  main.replaceChildren(...body.childNodes);
  $("skip").textContent = L("ข้ามไปเนื้อหา", "Skip to content"); $("here").textContent = L("คู่มือใช้งาน", "User guide"); $("get").textContent = L("ดาวน์โหลดแอพ", "Download the app");
  $("lang").textContent = L("English", "ไทย"); $("lang").lang = L("en", "th"); $("q").placeholder = L("ค้นหาในคู่มือ", "Search the guide"); $("q").setAttribute("aria-label", $("q").placeholder); $("menu").textContent = L("สารบัญ", "Contents");
  themeButton(); drawNav(); if (read.size === TOTAL) party();
  watch?.disconnect(); watch = new IntersectionObserver(e => { if (e.some(x => x.isIntersecting)) done(page.id) }); watch.observe(nx);
  if (scroll) { const h = part && document.getElementById(page.id + "/" + part); h ? h.scrollIntoView() : scrollTo(0, 0) }
};
const open = v => { $("side").classList.toggle("open", v); $("menu").setAttribute("aria-expanded", v) };
$("skip").onclick = e => { e.preventDefault(); $("page").focus() };
$("menu").onclick = () => { $("q").value = ""; find(); open(!$("side").classList.contains("open")) };
const find = () => {
  const q = $("q").value.trim().toLowerCase(); $("nav").hidden = $("score").hidden = !!q; $("hits").hidden = !q; if (!q) return;
  const words = q.split(/\s+/), out = [];
  PAGES.forEach(p => {
    const parts = [[p.id, T(p).t, T(p).t + " " + T(p).s + " "]]; let n = 0;
    for (const e of plain(T(p).b).children) { if (e.tagName === "H2") parts.push([p.id + "/" + ++n, T(p).t + ": " + e.textContent, e.textContent + " "]); else if (e.dataset.keys !== undefined) KEYS.forEach(g => g.rows.forEach(r => parts.at(-1)[2] += L(r.th, r.en) + " " + r.k.map(keyText).join(" ") + ", ")); else parts.at(-1)[2] += [...e.querySelectorAll("li,summary,p,td")].map(x => x.textContent).join(" ") + (e.children.length && e.querySelector("li,summary,p,td") ? " " : e.textContent + " ") }
    parts.forEach(([id, t, s]) => { const low = (t + " " + s).toLowerCase(); if (words.every(w => low.includes(w))) out.push([words.every(w => t.toLowerCase().includes(w)) ? 0 : 1, id, t, s.replace(/\s+/g, " ")]) });
  });
  out.sort((a, b) => a[0] - b[0]);
  $("hits").replaceChildren(...out.slice(0, 12).map(([, id, t, s]) => {
    const a = el("a"), m = el("small"), i = Math.max(0, s.toLowerCase().indexOf(words[0])), from = Math.max(0, i - 24); a.href = "#" + id; a.append(el("b", "", t));
    if (s.toLowerCase().includes(words[0])) m.append((from ? "…" : "") + s.slice(from, i).replace(/^[\u0e31\u0e33-\u0e3a\u0e47-\u0e4e]+/, ""), el("mark", "", s.slice(i, i + words[0].length)), s.slice(i + words[0].length, i + 60) + "…"); a.append(m); return a;
  }));
  if (!out.length) { const d = el("div", "none"); d.innerHTML = cat("look"); d.append(el("p", "", L("ไม่เจอคำนี้ ลองใช้คำที่สั้นลง", "Nothing found. Try a shorter word."))); $("hits").append(d) }
};
$("q").oninput = () => { find(); open(!!$("q").value.trim()) };
$("side").addEventListener("click", e => { if (e.target.closest("a")) { open(false); $("q").value = ""; find() } });
addEventListener("keydown", e => { if (e.key === "Escape") open(false); if (e.key === "/" && !/INPUT|TEXTAREA/.test(document.activeElement.tagName)) { e.preventDefault(); $("q").focus() } });
const dark = () => root.dataset.theme ? root.dataset.theme === "dark" : matchMedia("(prefers-color-scheme:dark)").matches;
const themeButton = () => { $("theme").innerHTML = dark() ? '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.600 5.600 7 7M17 17l1.400 1.400M5.600 18.400 7 17M17 7l1.400-1.400"/></svg>' : '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 14.500A8.500 8.500 0 0 1 9.500 4 8.500 8.500 0 1 0 20 14.500z"/></svg>'; $("theme").setAttribute("aria-label", dark() ? L("ใช้โทนสว่าง", "Use the light theme") : L("ใช้โทนมืด", "Use the dark theme")) };
$("theme").onclick = () => { root.dataset.theme = dark() ? "light" : "dark"; store("theme", root.dataset.theme); themeButton() };
matchMedia("(prefers-color-scheme:dark)").addEventListener("change", themeButton);
$("lang").onclick = () => { lang = L("en", "th"); store("lang", lang); find(); render(false) };
addEventListener("hashchange", () => { render(); $("page").focus({ preventScroll: true }) });
render();
}
