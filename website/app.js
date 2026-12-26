{
const $ = id => document.getElementById(id), root = document.documentElement, R = window.RELEASE;
if (!R.published) for (const p of [R.windows, R.mac, R.android]) p.url = "";
const EN = {
  skip:"Skip to content", n0:"Tour", n1:"Try the EQ", n2:"File types", n3:"Download", n4:"Guide",
  h1:"Music and video, in one app",
  sub:"IngUn Media is a media player for Windows, Mac and Android, designed to be light, easy to use, and precise about sound with a detailed equalizer.",
  try:"Try the equalizer", cap:"The real app on a computer; the phone is a mock-up. Switch dark and light at the top right",
  m1:"See what IngUn Media can do",
  e1:"Shape the sound right here", e2:"Press play, then move each band up or down and listen to the difference. Use the sample track or choose a song of your own. Your file plays only in this browser and is not sent anywhere.",
  e3:"Choose my song", e4:"This demo runs on the web page with 10 bands. In the app, choose 10 bands, 31 bands, or place up to 20 points of your own, with ±15 dB of range and 22 presets.",
  f0:"For everyday files and the old ones you kept", f0b:"File types we have played on a Linux test machine, using the same player engine versions as the app. We are repeating the tests on Windows, Mac and Android.", f4:"Video", f5:"Audio",
  l1:"Easy on the eyes, day and night", l2:"Dark and light themes, with menus in 12 languages including Thai. Try the text size on this sample track list.", l3:"Text size", l4:"Bold",
  v0:"Everything for playing media, in an easy app", v0b:"IngUn Media is the fourth IngUn app, after IngUn Explorer, IngUn Browser and IngUn Compress.",
  v1:"Pick up where you stopped", v1b:"A library, playlists and a queue, a sleep timer, and streaming links that open right in the app.",
  v2:"Fine control over playback", v2b:"Change the speed, repeat just an A-B section, save a picture from a video, and use subtitles in SRT, ASS, VTT and more.",
  v3:"At home on your device", v3b:"On a computer, use the keyboard’s media keys and drag files in. On Android, keep playing with the screen off, control it from the lock screen, and shrink it to a floating window.",
  v4:"No usage data collected", v4b:"The app does not record or send what you open or listen to.",
  f1:"What this version does", f2:"Feature", d1:"Download IngUn Media", d2:"The installers for all three systems are being built and tested. Download links will appear here when the first version is ready.", v7:"SHA-256 values for this version",
  dn:"One coffee buys this project a little more time...", db:"Donate with Buy Me a Coffee", man:"User guide", src:"Source code on GitHub", top:"Back to top"
};
const nodes = [...document.querySelectorAll("[data-i]")], TH = {};
nodes.forEach(n => TH[n.dataset.i] = n.textContent);
const store = (k, v) => { try { if (v === undefined) return localStorage[k]; localStorage[k] = v } catch {} };
let lang = store("lang") || (/^th/i.test(navigator.language) ? "th" : "en");
const L = (th, en) => lang === "th" ? th : en;
const ic = (k, c = "") => `<svg class="i ${c}" aria-hidden="true"><use href="#i-${k}"/></svg>`;

// ---- Phone mock-up, until there are screenshots from Android. Only fixed strings from this file go into the markup.
const SONGS = [
  ["", "เช้าที่ดอยเสมอดาว", "Morning at Doi Samer Dao", "วงตัวอย่าง", "Sample Band", "FLAC", "4:12", "music"],
  ["b", "ทะเลหมอก", "Sea of Mist", "คลิปทริปน่าน", "Nan trip clips", "MKV", "12:40", "movie"],
  ["c", "ถนนลอยฟ้า", "Sky Road", "วงตัวอย่าง", "Sample Band", "MP3", "3:35", "music"],
  ["d", "คืนฝนพรำ", "Rainy Night", "เปียโนตัวอย่าง", "Sample Piano", "WAV", "5:08", "music"],
  ["b", "วันรับปริญญา", "Graduation Day", "วิดีโอครอบครัว", "Family videos", "MP4", "8:21", "movie"],
  ["c", "กาแฟแก้วแรก", "First Coffee", "เปียโนตัวอย่าง", "Sample Piano", "OPUS", "2:57", "music"]
];
const title = s => L(s[1], s[2]), by = s => L(s[3], s[4]);
const WAVE = [22,38,55,40,70,92,64,48,80,58,36,66,88,50,30,60,76,44,54,34,62,82,46,28];
const EQ = [["31",36],["62",28],["125",38],["250",50],["500",58],["1k",54],["2k",44],["4k",34],["8k",30],["16k",40]];
const SCENES = {
  video: () => `<div class="vid"><svg aria-hidden="true"><use href="#film"/></svg><p>${L("ถึงยอดดอยก่อนพระอาทิตย์ขึ้นพอดี", "We reached the top just before sunrise")}</p></div>`,
  music: () => `<div class="now"><div class="art"></div><div><small>${by(SONGS[0])}</small><b>${title(SONGS[0])}</b><div class="wave">${WAVE.map(h => `<i style="height:${h}%"></i>`).join("")}</div></div></div>`,
  eq: () => `<div class="eqm"><div class="hd"><b>${L("อีควอไลเซอร์", "Equalizer")}</b>${[L("ปกติ", "Flat"), L("เบส", "Bass"), L("เสียงร้อง", "Vocal")].map((t, i) => `<span class="chip${i === 1 ? " on" : ""}">${t}</span>`).join("")}</div><div class="bands">${EQ.map(([f, y]) => `<div><u style="--y:${y}%"></u><small>${f}</small></div>`).join("")}</div></div>`,
  list: () => `<div class="hd2"><b>${L("ทั้งหมด", "All")}</b></div><div class="pl">${SONGS.map((s, i) => `<div class="${i ? "" : "on"}"><div class="art ${s[0]}">${ic(s[7])}</div><div><b>${title(s)}</b><small>${by(s)}</small></div><em>${s[5]}</em><small>${s[6]}</small></div>`).join("")}</div>`
};
const isDark = () => root.dataset.theme ? root.dataset.theme === "dark" : matchMedia("(prefers-color-scheme:dark)").matches;
const SIDE = [["video", "movie", "วิดีโอ", "Video"], ["music", "music", "เพลง", "Music"], ["list", "list", "คลังสื่อ", "Library"], ["eq", "eq", "อีควอไลเซอร์", "Equalizer"]];
const app = (k, phone) => {
  const s = SONGS[k === "video" ? 1 : 0], here = SIDE.find(x => x[0] === k);
  return `<div class="app${phone ? " ph" : ""}">` +
    (phone ? `<div class="hb">${ic("menu")}<b>${L(here[2], here[3])}</b>${ic("search")}</div>` : `<div class="ls"><div class="ws"><img src="img/logo.png" alt=""><b>IngUn Media</b></div>${SIDE.map(x => `<div class="${x[0] === k ? "on" : ""}">${ic(x[1])}<span>${L(x[2], x[3])}</span></div>`).join("")}</div>`) +
    `<div class="mn">${SCENES[k]()}</div>` +
    `<div class="tp"><div><div class="art ${s[0]}"></div><div class="tx"><b>${title(s)}</b><small>${by(s)}</small></div></div><div class="ct">${ic("back")}<span class="pb">${ic("pause")}</span>${ic("fwd")}</div><div><small>${k === "video" ? "5:19" : "1:46"}</small><span class="sk"></span><small>${s[6]}</small></div><div class="ex">${ic("cc")}${ic("vol")}${ic("full")}</div></div></div>`;
};

// [phone scene, screenshot, Thai tab, English tab, Thai title, English title, Thai text, English text, [[label th, label en, value th, value en]...]]
const TOUR = [
  ["video", "film", "วิดีโอ", "Video", "ดูวิดีโอพร้อมคำบรรยาย", "Watch with subtitles", "ภาพได้พื้นที่มากที่สุด คำบรรยาย เสียง คิว และเต็มจออยู่ในแถบเดียวด้านล่าง", "The picture gets most of the space. Subtitles, volume, the queue and full screen sit in one bar at the bottom.", [["คำบรรยาย", "Subtitles", "SRT, ASS, VTT, SUB, SMI"], ["ความเร็ว", "Speed", "ปรับได้", "Adjustable"]]],
  ["music", "music", "เพลง", "Music", "ฟังเพลงโดยเห็นคิวถัดไป", "Listen and see what comes next", "เห็นปก ชื่อเพลง และศิลปิน ส่วนคิวอยู่ด้านข้าง ลากเพื่อสลับลำดับได้", "Cover, title and artist up front, with the queue beside them. Drag to change the order.", [["เพลย์ลิสต์", "Playlists", "M3U, M3U8, PLS"], ["ตั้งเวลาหยุด", "Sleep timer", "มี", "Yes"]]],
  ["eq", "eq", "อีควอไลเซอร์", "Equalizer", "ปรับเสียงได้ตั้งแต่ง่ายจนถึงละเอียด", "From quick changes to fine detail", "เลือก 10 แถบ 31 แถบ หรือวางจุดเอง ระบบลดระดับเสียงให้อัตโนมัติเพื่อป้องกันเสียงแตก", "Choose 10 bands, 31 bands or your own points. The app lowers the level by itself to prevent distortion.", [["ช่วงปรับ", "Range", "±15 dB"], ["ความถี่", "Frequencies", "20 Hz – 20 kHz"], ["ค่าสำเร็จรูป", "Presets", "22"]]],
  ["list", "library", "คลังสื่อ", "Library", "เพลงและวิดีโออยู่ที่เดียวกัน", "Songs and videos in one place", "เพิ่มโฟลเดอร์ที่เก็บไฟล์ไว้ แล้วค้นหา หรือกรองดูเฉพาะเพลงหรือวิดีโอ", "Add the folders you keep files in, then search, or show only music or only video.", [["กรองดู", "Show", "ทั้งหมด เพลง วิดีโอ", "All, music, video"]]]
];
const DEVICES = [["Mac", "Mac"], ["Windows", "Windows"], ["Android", "Android"]];
let scene = 0, device = 0;
const paint = () => {
  document.querySelectorAll("#track .shot").forEach(b => {
    const ph = b.hasAttribute("data-ph"), back = b.hasAttribute("data-back");
    const k = TOUR[back ? (scene + 1) % TOUR.length : scene], name = L(k[4], k[5]); // the device behind previews the next screen
    if (ph) {
      b.innerHTML = app(k[0], true);
      if (back) b.setAttribute("aria-hidden", "true"); else { b.setAttribute("role", "img"); b.setAttribute("aria-label", L("ภาพจำลอง: ", "Mock-up: ") + name) }
    } else b.replaceChildren(...["light", "dark"].map(m => { const i = new Image(1280, 800); i.className = m === "light" ? "lt" : "dk"; i.loading = "lazy"; i.alt = back ? "" : "IngUn Media: " + name; i.src = `img/app/${k[1]}-${m}.webp`; return i }));
  });
  $("hp").innerHTML = app("music", true);
};
const about = () => {
  const [, , , , t1, t2, p1, p2, facts] = TOUR[scene];
  $("tt").textContent = L(t1, t2); $("tp").textContent = L(p1, p2);
  $("tk").replaceChildren(...facts.map(([a, b, v, w]) => { const r = document.createElement("div"), x = document.createElement("dt"), y = document.createElement("dd"); x.textContent = L(a, b); y.textContent = L(v, w ?? v); r.append(x, y); return r }));
  [...$("devs").children].forEach((b, n) => b.setAttribute("aria-pressed", n === device));
  $("note").textContent = DEVICES[device][0] === "Android" ? L("ภาพจำลองหน้าจอบน Android ชื่อเพลงและวิดีโอเป็นตัวอย่าง", "Mock-up of the Android screens, with sample songs and videos") : L("หน้าจอจริงของแอพพร้อมไฟล์ตัวอย่าง วางบนภาพจำลองของอุปกรณ์", "Real app screens with sample files, placed on drawings of each device");
  $("prev").disabled = !device; $("next").disabled = device === DEVICES.length - 1;
};
const show = (i, focus) => {
  scene = i;
  [...$("tabs").children].forEach((b, n) => { b.setAttribute("aria-selected", n === i); b.tabIndex = n === i ? 0 : -1; if (n === i && focus) { b.focus({ preventScroll: true }); $("tabs").scrollTo({ left: b.offsetLeft - $("tabs").offsetLeft - ($("tabs").clientWidth - b.offsetWidth) / 2, behavior: "smooth" }) } });
  $("track").setAttribute("aria-labelledby", "tab" + i);
  paint(); about();
};
const slide = n => { device = Math.max(0, Math.min(DEVICES.length - 1, n)); $("track").scrollTo({ left: device * $("track").clientWidth, behavior: matchMedia("(prefers-reduced-motion:reduce)").matches ? "auto" : "smooth" }); about() };
$("prev").onclick = () => slide(device - 1);
$("next").onclick = () => slide(device + 1);
let settle;
$("track").onscroll = () => { clearTimeout(settle); settle = setTimeout(() => { const n = Math.round($("track").scrollLeft / $("track").clientWidth); if (n !== device) { device = n; about() } }, 120) };
addEventListener("resize", () => $("track").scrollTo({ left: device * $("track").clientWidth, behavior: "instant" }));
$("tabs").onkeydown = e => { const d = { ArrowRight: 1, ArrowLeft: -1 }[e.key]; if (d) { e.preventDefault(); show((scene + d + TOUR.length) % TOUR.length, true) } };

$("fs").oninput = e => $("view").style.setProperty("--fs", e.target.value + "px");
$("fw").onchange = e => $("view").style.setProperty("--fw", e.target.checked ? 700 : 400);

const button = (box, key, label) => {
  const p = R[key], el = document.createElement(p.url ? "a" : "p");
  if (p.url) { el.href = p.url; el.className = "btn"; el.innerHTML = ic("down"); el.append(label) } else { el.className = "wait"; el.innerHTML = ic("clock"); el.append(L("กำลังเตรียมไฟล์ให้ดาวน์โหลด", "The download is being prepared")) }
  $(box).append(el);
};
const themeLabel = () => {
  const d = isDark(); $("theme").setAttribute("aria-label", L("โทนสี", "Colour theme"));
  document.querySelectorAll("#theme button").forEach(b => { const k = b.dataset.t === "dark"; b.setAttribute("aria-pressed", k === d); b.title = k ? L("โทนมืด", "Dark") : L("โทนสว่าง", "Light"); b.setAttribute("aria-label", b.title) });
};
const themed = () => { themeLabel(); dispatchEvent(new Event("themechange")) };

const chips = (id, list) => $(id).replaceChildren(...list.map(t => { const li = document.createElement("li"); li.textContent = t; return li }));
chips("xv", ["MP4", "MKV", "WebM", "MOV", "AVI", "WMV", "FLV", "MPG", "TS", "M2TS", "VOB", "3GP", "OGV", "M4V", "RM", "MXF", "DV", "ASF", "F4V", "SWF", "NUT"]);
chips("xa", ["MP3", "FLAC", "WAV", "ALAC", "M4A", "AAC", "OGG", "OPUS", "WMA", "AIFF", "AC3", "E-AC3", "DTS", "WavPack", "TTA", "Speex", "MP2", "AU", "CAF", "MKA", "VOC", "W64"]);

const render = () => {
  root.lang = lang; nodes.forEach(n => n.textContent = L(TH, EN)[n.dataset.i]);
  document.title = L("IngUn Media | โปรแกรมเล่นเพลงและวิดีโอสำหรับ Windows, Mac และ Android", "IngUn Media | Music and video player for Windows, Mac and Android");
  $("lang").textContent = L("English", "ไทย"); $("lang").lang = L("en", "th"); themeLabel();
  $("view").innerHTML = SONGS.slice(0, 4).map((s, i) => `<div class="row${i ? "" : " on"}">${ic(s[7], "k-" + s[7])}<span>${title(s)}</span><small>${s[6]}</small></div>`).join("");
  ["herodl","dw","dm","da"].forEach(i => $(i).replaceChildren());
  const get = [["windows", "dw", "mw", "Windows"], ["mac", "dm", "mm", "Mac"], ["android", "da", "ma", "Android"]], ready = get.filter(g => R[g[0]].url);
  if (ready.length) ready.forEach(g => button("herodl", g[0], L("ดาวน์โหลดสำหรับ ", "Download for ") + g[3])); else button("herodl", "windows");
  get.forEach(([k, box, meta, name]) => { button(box, k, L("ดาวน์โหลดสำหรับ ", "Download for ") + name); $(meta).textContent = [R.published && L("รุ่น ", "Version ") + R.version, R[k].size, R[k].requires].filter(Boolean).join(", ") });
  $("soon").hidden = R.published;
  if (R.published && R.sums) { $("sums").href = R.sums; $("sums").hidden = false }
  $("features").hidden = !R.features.length;
  $("feat").replaceChildren(...R.features.map(([th, en, w, m, a]) => {
    const tr = document.createElement("tr"), c = (t, k) => { const td = document.createElement("td"); td.textContent = t; td.className = k || ""; tr.append(td) };
    c(L(th, en)); [w, m, a].forEach(v => c(v ? v === "untested" ? L("รอทดสอบบนเครื่องจริง", "Awaiting tests on real devices") : L("มี", "Yes") : L("ไม่มี", "No"), v === true ? "y" : "n")); return tr;
  }));
  if (R.repo) { $("src").href = R.repo; $("src").hidden = false }
  $("tabs").replaceChildren(...TOUR.map((s, i) => { const b = document.createElement("button"); b.type = "button"; b.id = "tab" + i; b.setAttribute("role", "tab"); b.setAttribute("aria-controls", "track"); b.textContent = L(s[2], s[3]); b.onclick = () => show(i, true); return b }));
  $("devs").replaceChildren(...DEVICES.map((d, i) => { const b = document.createElement("button"); b.type = "button"; b.textContent = L(...d); b.onclick = () => slide(i); return b }));
  $("devs").setAttribute("role", "group"); $("devs").setAttribute("aria-label", L("อุปกรณ์", "Device"));
  $("prev").setAttribute("aria-label", L("อุปกรณ์ก่อนหน้า", "Previous device")); $("next").setAttribute("aria-label", L("อุปกรณ์ถัดไป", "Next device"));
  show(scene);
  dispatchEvent(new Event("langchange"));
};
$("lang").onclick = () => { lang = L("en", "th"); store("lang", lang); render() };
document.querySelectorAll("#theme button").forEach(b => b.onclick = () => { root.dataset.theme = b.dataset.t; store("theme", b.dataset.t); themed() });
matchMedia("(prefers-color-scheme:dark)").addEventListener("change", themed);
render();
}
