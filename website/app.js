{
const $ = id => document.getElementById(id), root = document.documentElement, R = window.RELEASE;
if (!R.published) for (const p of [R.windows, R.mac, R.android]) p.url = p.portable = p.pkg = "";
const EN = {
  skip:"Skip to content", n0:"Tour", n1:"Try the EQ", n2:"File types", n3:"Download", n4:"Guide",
  h1:"Music and video, in one app",
  sub:"IngUn Media is a media player for Windows, Mac and Android, designed to be light, easy to use, and precise about sound with a detailed equalizer.",
  try:"Try the equalizer", cap:"The real app on a computer and a phone. Switch dark and light at the top right",
  m1:"See what IngUn Media can do",
  e1:"Shape the sound right here", e2:"Press play, then move each band up or down and listen to the difference. Use the sample track or choose a song of your own. Your file plays only in this browser and is not sent anywhere.",
  e3:"Choose my song", e4:"This demo runs on the web page with 10 bands. In the app, choose 10 bands, 31 bands, or place up to 20 points of your own, with ±15 dB of range and 22 presets.",
  f0:"For everyday files and the old ones you kept", f0b:"File types we have played on a Linux test machine, using the same player engine versions as the app. Installing and playing files passed our tests on Windows, Mac and an emulated Android phone.", f4:"Video", f5:"Audio",
  l1:"Easy on the eyes, day and night", l2:"Dark and light themes, with menus in 12 languages including Thai. Try the text size on this sample track list.", l3:"Text size", l4:"Bold",
  v0:"Everything for playing media, in an easy app", v0b:"IngUn Media is the fourth IngUn app, after IngUn Explorer, IngUn Browser and IngUn Compress.",
  v1:"Pick up where you stopped", v1b:"A library, playlists and a queue, a sleep timer, and streaming links that open right in the app.",
  v2:"Fine control over playback", v2b:"Change the speed, repeat just an A-B section, save a picture from a video, and use subtitles in SRT, ASS, VTT and more.",
  v3:"At home on your device", v3b:"On a computer, use the keyboard’s media keys and drag files in. On Android, keep playing with the screen off, control it from the lock screen, and shrink it to a floating window.",
  v4:"No usage data collected", v4b:"The app does not record or send what you open or listen to. It only asks GitHub whether there is a new version, which you can switch off in Settings.",
  f1:"What this version does", f2:"Feature", d1:"Download IngUn Media", d2:"The installers for all three systems are being built and tested. Download links will appear here when the first version is ready.", v7:"SHA-256 values for this version",
  d3:"On version 1.0.0? Download from this page and install over it one last time. From 1.0.1 on, the app tells you about new versions and updates itself.",
  w1:"Download the file and open it", w2:"If a blue warning appears, see how to open it the first time", w3:"Portable version, no installation (.zip)", k0:"Installer package (.pkg)", k1:"Open the .dmg file, then double-click the IngUn icon", k2:"If your Mac blocks it, see how to open it the first time", a1:"Download the APK and tap to open it", a2:"If asked, allow your browser to install apps. You can turn this off again afterwards", o0:"If your computer warns you the first time", o1:"The warning appears because the installer does not have a publisher certificate from Microsoft or Apple yet. It does not mean a virus was found. Only open files you downloaded from this page.", o2:"Open the downloaded file once. When your Mac says it cannot be opened, press Done", o3:"Press the button below to open Privacy & Security. If your browser asks, allow it", o4:"Under Security, press Open Anyway. Scroll down if you do not see it. That button stays for about an hour after you try to open the file", o5:"Enter your Mac password, then open the app", o6:"Open Privacy & Security", o7:"This button works when you view this page on a Mac", o8:"If the button does nothing, open the Apple menu, choose System Settings, then Privacy & Security. On macOS 12, choose System Preferences, Security & Privacy, then General.", o9:"Open the installer. If a blue window says Windows protected your PC, press More info", o10:"Check that the file name is IngUn-Media-Setup.exe, then press Run anyway", o11:"Follow the installer to the end", o12:"The windows shown are drawings. The real text can differ by system version and language.",
  dn:"One coffee buys this project a little more time...", db:"Donate with Buy Me a Coffee", man:"User guide", src:"Source code on GitHub", top:"Back to top"
};
const nodes = [...document.querySelectorAll("[data-i]")], TH = {};
nodes.forEach(n => TH[n.dataset.i] = n.textContent);
const store = (k, v) => { try { if (v === undefined) return localStorage[k]; localStorage[k] = v } catch {} };
let lang = store("lang") || (/^th/i.test(navigator.language) ? "th" : "en");
const L = (th, en) => lang === "th" ? th : en;
const ic = (k, c = "") => `<svg class="i ${c}" aria-hidden="true"><use href="#i-${k}"/></svg>`;

// The sample list for trying the text size.
const SONGS = [ // icon, Thai, English, length
  ["music", "เช้าที่ดอยเสมอดาว", "Morning at Doi Samer Dao", "4:12"],
  ["movie", "ทะเลหมอก", "Sea of Mist", "12:40"],
  ["music", "ถนนลอยฟ้า", "Sky Road", "3:35"],
  ["music", "คืนฝนพรำ", "Rainy Night", "5:08"]
];
const title = s => L(s[1], s[2]);
const isDark = () => root.dataset.theme ? root.dataset.theme === "dark" : matchMedia("(prefers-color-scheme:dark)").matches;
// [screenshot, Thai tab, English tab, Thai title, English title, Thai text, English text, [[label th, label en, value th, value en]...]]
const TOUR = [
  ["film", "วิดีโอ", "Video", "ดูวิดีโอพร้อมคำบรรยาย", "Watch with subtitles", "ภาพได้พื้นที่มากที่สุด คำบรรยาย เสียง คิว และเต็มจออยู่ในแถบเดียวด้านล่าง", "The picture gets most of the space. Subtitles, volume, the queue and full screen sit in one bar at the bottom.", [["คำบรรยาย", "Subtitles", "SRT, ASS, VTT, SUB, SMI"], ["ความเร็ว", "Speed", "ปรับได้", "Adjustable"]]],
  ["music", "เพลง", "Music", "ฟังเพลงโดยเห็นคิวถัดไป", "Listen and see what comes next", "เห็นปก ชื่อเพลง และศิลปิน ส่วนคิวอยู่ด้านข้าง ลากเพื่อสลับลำดับได้", "Cover, title and artist up front, with the queue beside them. Drag to change the order.", [["เพลย์ลิสต์", "Playlists", "M3U, M3U8, PLS"], ["ตั้งเวลาหยุด", "Sleep timer", "มี", "Yes"]]],
  ["eq", "อีควอไลเซอร์", "Equalizer", "ปรับเสียงได้ตั้งแต่ง่ายจนถึงละเอียด", "From quick changes to fine detail", "เลือก 10 แถบ 31 แถบ หรือวางจุดเอง ระบบลดระดับเสียงให้อัตโนมัติเพื่อป้องกันเสียงแตก", "Choose 10 bands, 31 bands or your own points. The app lowers the level by itself to prevent distortion.", [["ช่วงปรับ", "Range", "±15 dB"], ["ความถี่", "Frequencies", "20 Hz – 20 kHz"], ["ค่าสำเร็จรูป", "Presets", "22"]]],
  ["library", "คลังสื่อ", "Library", "เพลงและวิดีโออยู่ที่เดียวกัน", "Songs and videos in one place", "เพิ่มโฟลเดอร์ที่เก็บไฟล์ไว้ แล้วค้นหา หรือกรองดูเฉพาะเพลงหรือวิดีโอ", "Add the folders you keep files in, then search, or show only music or only video.", [["กรองดู", "Show", "ทั้งหมด เพลง วิดีโอ", "All, music, video"]]]
];
const DEVICES = [["Mac", "Mac"], ["Windows", "Windows"], ["Android", "Android"]];
let scene = 0, device = 0;
// One screen in both looks; the style sheet shows the one that fits the theme.
const pictures = (name, phone, alt) => ["light", "dark"].map(m => { const i = phone ? new Image(720, 1600) : new Image(1280, 800); i.className = m === "light" ? "lt" : "dk"; i.loading = "lazy"; i.alt = alt; i.src = `img/app/${phone ? "phone-" : ""}${name}-${m}.webp`; return i });
const paint = () => document.querySelectorAll("#track .shot").forEach(b => {
  const back = b.hasAttribute("data-back"), k = TOUR[back ? (scene + 1) % TOUR.length : scene]; // the device behind previews the next screen
  b.replaceChildren(...pictures(k[0], b.hasAttribute("data-ph"), back ? "" : "IngUn Media: " + L(k[3], k[4])));
});
const about = () => {
  const [, , , t1, t2, p1, p2, facts] = TOUR[scene];
  $("tt").textContent = L(t1, t2); $("tp").textContent = L(p1, p2);
  $("tk").replaceChildren(...facts.map(([a, b, v, w]) => { const r = document.createElement("div"), x = document.createElement("dt"), y = document.createElement("dd"); x.textContent = L(a, b); y.textContent = L(v, w ?? v); r.append(x, y); return r }));
  [...$("devs").children].forEach((b, n) => b.setAttribute("aria-pressed", n === device));
  $("note").textContent = L("หน้าจอจริงของแอพพร้อมไฟล์ตัวอย่าง วางบนภาพจำลองของอุปกรณ์", "Real app screens with sample files, placed on drawings of each device");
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
  $("view").innerHTML = SONGS.map((s, i) => `<div class="row${i ? "" : " on"}">${ic(s[0], "k-" + s[0])}<span>${title(s)}</span><small>${s[3]}</small></div>`).join("");
  ["herodl","dw","dm","da"].forEach(i => $(i).replaceChildren());
  const get = [["windows", "dw", "mw", "Windows"], ["mac", "dm", "mm", "Mac"], ["android", "da", "ma", "Android"]], ready = get.filter(g => R[g[0]].url);
  if (ready.length) ready.forEach(g => button("herodl", g[0], L("ดาวน์โหลดสำหรับ ", "Download for ") + g[3])); else button("herodl", "windows");
  get.forEach(([k, box, meta, name]) => { button(box, k, L("ดาวน์โหลดสำหรับ ", "Download for ") + name); $(meta).textContent = [R.published && L("รุ่น ", "Version ") + R.version, R[k].size, R[k].requires].filter(Boolean).join(", ") });
  $("soon").hidden = R.published; $("now").hidden = $("first-open").hidden = !R.published;
  [["zip", R.windows.portable], ["pkg", R.mac.pkg]].forEach(([id, url]) => { $(id).hidden = !url; if (url) $(id).firstElementChild.href = url });
  const onMac = /Mac/.test(navigator.platform) && !navigator.maxTouchPoints; // this link opens the Mac's own settings
  $("macnote").hidden = onMac; if (!onMac) { $("macset").removeAttribute("href"); $("macset").setAttribute("aria-disabled", "true") }
  if (R.published && R.sums) { $("sums").href = R.sums; $("sums").hidden = false }
  $("features").hidden = !R.features.length;
  $("feat").replaceChildren(...R.features.map(([th, en, w, m, a]) => {
    const tr = document.createElement("tr"), c = (t, k) => { const td = document.createElement("td"); td.textContent = t; td.className = k || ""; tr.append(td) };
    c(L(th, en)); [w, m, a].forEach(v => c(v ? v === "untested" ? L("รอทดสอบบนเครื่องจริง", "Awaiting tests on real devices") : L("มี", "Yes") : L("ไม่มี", "No"), v === true ? "y" : "n")); return tr;
  }));
  if (R.repo) { $("src").href = R.repo; $("src").hidden = false }
  $("tabs").replaceChildren(...TOUR.map((s, i) => { const b = document.createElement("button"); b.type = "button"; b.id = "tab" + i; b.setAttribute("role", "tab"); b.setAttribute("aria-controls", "track"); b.textContent = L(s[1], s[2]); b.onclick = () => show(i, true); return b }));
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
