// The words of the user guide. [[Ctrl+O]] draws a key (Mac keys are worked out), {{Play all}} a button in the app.
// data-p limits a part to some devices.
// Button names must match lib/texts.dart. Write only about what the app does.
{
const G = (id, th, en) => ({ id, th, en });
const K = (th, en, ...k) => ({ th, en, k }), Q = (...a) => ({ ...K(...a), quiz: true });
window.MANUAL = {
GROUPS: [G("start", "เริ่มต้น", "Getting started"), G("daily", "ฟังและดูทุกวัน", "Every day"), G("sound", "ปรับเสียง", "Sound"), G("help", "ปรับแต่งและช่วยเหลือ", "Settings and help")],

// [left %, top %, Thai name, English name, Thai text, English text]
TOUR: {
  desk: [
    [13.500, 9.500, "สามหน้าหลัก", "The three main pages", "เล่น คลังสื่อ และอีควอไลเซอร์ จุดสีม่วงบอกว่าอีควอไลเซอร์เปิดอยู่", "Player, Library and Equalizer. A purple dot means the equalizer is on"],
    [13.500, 35, "เปิด", "Open", "เปิดไฟล์ เปิดทั้งโฟลเดอร์ หรือวางลิงก์", "Open files, a whole folder, or a link"],
    [13.500, 53, "เพลย์ลิสต์", "Playlists", "ชุดเพลงที่บันทึกไว้ กด + เพื่อสร้างใหม่", "Your saved sets. Press + to make one"],
    [46, 40, "ภาพหรือปกเพลง", "Picture or cover", "เวลาดูหนัง คลิกเพื่อหยุดหรือเล่น ดับเบิลคลิกเพื่อเต็มจอ", "With a film, click to pause or play and double-click for full screen"],
    [82, 4.300, "คิว", "Queue", "สิ่งที่จะเล่นต่อไป ลากจุดท้ายชื่อเพื่อเรียงใหม่", "What plays next. Drag the dots to reorder"],
    [30, 91.200, "เส้นเวลา", "Time line", "ลากไปยังช่วงที่ต้องการ ขีดเล็กๆ คือจุดเริ่มของแต่ละบท", "Drag to any moment. Small marks are chapters"],
    [50, 96, "ปุ่มเล่น", "Playing", "สุ่ม ก่อนหน้า เล่น ถัดไป และเล่นซ้ำ", "Shuffle, previous, play, next and repeat"],
    [80, 96, "ระดับเสียง", "Volume", "เลื่อนล้อเมาส์บนนี้ก็ได้ ไปได้ถึง 200%", "The mouse wheel works here too, up to 200%"],
    [91.300, 96, "เพิ่มเติม", "More", "ความเร็ว ตั้งเวลาปิด วนช่วง และรายละเอียดไฟล์", "Speed, sleep timer, repeat a part and file details"]],
  android: [
    [50, 38, "ภาพหรือปกเพลง", "Picture or cover", "เวลาดูหนัง แตะสองครั้งเพื่อข้าม ปัดขึ้นลงเพื่อปรับเสียง", "With a film, double-tap to skip and swipe up or down for volume"],
    [50, 78, "เส้นเวลา", "Time line", "ลากไปยังช่วงที่ต้องการ", "Drag to any moment"],
    [25.700, 82, "สุ่มเล่น", "Shuffle", "สลับลำดับในคิว", "Mixes up the queue"],
    [74.300, 82, "เล่นซ้ำ", "Repeat", "แตะวนไป: ไม่ซ้ำ ซ้ำทั้งคิว ซ้ำเพลงเดียว", "Tap through: off, the queue, just this one"],
    [16.500, 87.300, "ระดับเสียง", "Volume", "เสียงของแอพ แยกจากเสียงของเครื่อง", "The app’s own volume, apart from the phone’s"],
    [57.300, 87.300, "เพิ่มเติม", "More", "เปิดไฟล์อื่น ความเร็ว ตั้งเวลาปิด วนช่วง และหน้าต่างเล็ก", "Open another file, speed, sleep timer, repeat a part and the small window"],
    [83.500, 87.300, "คิว", "Queue", "ดูและเรียงสิ่งที่จะเล่นต่อไป", "See and reorder what plays next"],
    [50, 93, "สี่หน้าหลัก", "The four pages", "เล่น คลังสื่อ อีควอไลเซอร์ และการตั้งค่า", "Player, Library, Equalizer and Settings"]]
},

KEYS: [
  { th: "ควบคุมการเล่น", en: "Playing", rows: [Q("เล่นหรือหยุดชั่วคราว", "play or pause", "Space", "K"), Q("ถอยหรือข้าม 5 วินาที", "go back or forward 5 seconds", "← →"), Q("ถอยหรือข้าม 1 นาที", "go back or forward 1 minute", "Shift+← →"), Q("ไปรายการถัดไป", "go to the next one", "N"), Q("ไปรายการก่อนหน้า", "go to the previous one", "P"), Q("ปิดเสียง", "mute the sound", "M"), Q("เพิ่มหรือลดเสียง", "change the volume", "↑ ↓")] },
  { th: "ดูหนังและฝึกซ้อม", en: "Watching and practising", rows: [Q("ดูเต็มจอ", "fill the whole screen", "F", "F11"), K("ออกจากเต็มจอ", "Leave full screen", "Esc"), Q("เล่นซ้ำบางช่วง", "repeat a part", "L"), Q("ช้าลงหรือเร็วขึ้น", "go slower or faster", "[ ]"), K("กลับเป็นความเร็วปกติ", "Normal speed", "Backspace"), Q("ดูทีละเฟรม", "step frame by frame", ", ."), Q("บันทึกภาพจากหนัง", "save a frame of the film", "S")] },
  { th: "ไปหน้าต่างๆ", en: "Getting around", rows: [Q("เปิดไฟล์", "open files", "Ctrl+O"), K("เปิดโฟลเดอร์", "Open a folder", "Ctrl+Shift+O"), Q("เปิดลิงก์", "open a link", "Ctrl+U"), Q("ไปหน้าอีควอไลเซอร์", "go to the equalizer", "Ctrl+E"), Q("ไปหน้าคลังสื่อ", "go to the library", "Ctrl+L"), K("เปิดการตั้งค่า", "Settings", "Ctrl+,"), K("กลับไปหน้าเล่น", "Back to the player", "Esc"), Q("ให้หน้าต่างอยู่บนสุด", "keep the window on top", "T"), Q("ดูรายละเอียดไฟล์", "see the file’s details", "I")] }
],

PAGES: [
{ id: "start", g: "start", mood: "happy",
th: { t: "หน้าแรก", h: "สวัสดี มาฟังเพลงกับน้อง IngUn กัน", s: "อ่านทีละบทสั้นๆ แล้วลองเล่นในหน้านี้ได้เลย ไม่ต้องติดตั้งอะไรก่อน", b: `
<p>เลือกอุปกรณ์ของคุณไว้ก่อน ขั้นตอน ภาพ และปุ่มลัดทุกบทจะเปลี่ยนตามให้</p>
<h2>อยากทำอะไร</h2><div data-cards="install play video library equalizer away"></div>
<h2>สามอย่างแรกที่ควรลอง</h2><ol class="steps">
<li data-p="windows mac">ลากเพลงหรือวิดีโอมาวางบนหน้าต่าง แอพจะเล่นให้ทันที</li><li data-p="android">แตะ {{เปิดไฟล์}} แล้วเลือกเพลงหรือวิดีโอ</li>
<li data-p="windows mac">กด [[Space]] เพื่อหยุด แล้วกดอีกครั้งเพื่อเล่นต่อ</li><li data-p="android">ระหว่างดูหนัง แตะสองครั้งที่ขอบขวาของภาพเพื่อข้าม 10 วินาที</li>
<li data-p="windows mac">กด [[Ctrl+E]] แล้วเลือกพรีเซ็ตเสียงที่ชอบ</li><li data-p="android">แตะ {{อีควอไลเซอร์}} ด้านล่าง แล้วเลือกพรีเซ็ตเสียงที่ชอบ</li></ol>
<div class="tip"><b>น้อง IngUn กระซิบ</b>อ่านถึงท้ายบทแล้วจะได้เครื่องหมายถูกในสารบัญ ลองเก็บให้ครบทุกบทนะ</div>` },
en: { t: "Welcome", h: "Hello! Let’s play something together", s: "Short pages you can read one at a time, with things to try right here. Nothing to install first.", b: `
<p>Choose your device first. The steps, pictures and shortcuts on every page follow it.</p>
<h2>What would you like to do?</h2><div data-cards="install play video library equalizer away"></div>
<h2>Three things to try first</h2><ol class="steps">
<li data-p="windows mac">Drop a song or a video on the window. It starts at once.</li><li data-p="android">Tap {{Open files}} and choose a song or a video.</li>
<li data-p="windows mac">Press [[Space]] to pause, and again to go on.</li><li data-p="android">While a film plays, double-tap the right edge of the picture to skip 10 seconds.</li>
<li data-p="windows mac">Press [[Ctrl+E]] and pick a sound preset you like.</li><li data-p="android">Tap {{Equalizer}} at the bottom and pick a sound preset you like.</li></ol>
<div class="tip"><b>A tip from the IngUn cat</b>Reach the end of a page and it gets a tick in the contents. Can you collect them all?</div>` } },

{ id: "install", g: "start", mood: "open",
th: { t: "ติดตั้งแอพ", s: "ใช้ฟรี ไม่ต้องสมัครสมาชิก", b: `
<h2>ดาวน์โหลดและติดตั้ง</h2>
<ol class="steps" data-p="windows"><li>ไปที่ <a href="/#download">หน้าดาวน์โหลด</a> แล้วเลือกไฟล์ของ Windows</li><li>เปิดไฟล์ที่ดาวน์โหลดมา ถ้า Windows SmartScreen เตือนว่าไม่รู้จักผู้เผยแพร่ ให้ตรวจว่าไฟล์มาจากเว็บของเรา แล้วเลือก {{More info}} และ {{Run anyway}}</li><li>กด {{ติดตั้ง}} ระหว่างรอ หน้าจอจะพาดูว่าแอพทำอะไรได้บ้าง</li><li>เสร็จแล้วกด {{เปิด IngUn Media}}</li></ol>
<p data-p="windows">อยากเลือกโฟลเดอร์ที่ติดตั้ง หรือไม่เอาทางลัดบนเดสก์ท็อป ให้กด {{ตัวเลือก}} ก่อนติดตั้ง</p>
<ol class="steps" data-p="mac"><li>ไปที่ <a href="/#download">หน้าดาวน์โหลด</a> แล้วเลือกไฟล์ของ Mac</li><li>เปิดไฟล์ .dmg แล้วดับเบิลคลิกไอคอนน้อง IngUn</li><li>ถ้า macOS ไม่ยอมเปิด ไปที่ {{System Settings}} เลือก {{Privacy &amp; Security}} เลื่อนลงมากด {{Open Anyway}} ทำเฉพาะไฟล์ที่โหลดจากเว็บของเรา</li><li>กด {{ติดตั้ง}} รอจนเสร็จ แล้วกด {{เปิด IngUn Media}}</li></ol>
<ol class="steps" data-p="android"><li>เปิด <a href="/#download">หน้าดาวน์โหลด</a> บนมือถือ แล้วเลือกไฟล์ของ Android</li><li>แตะไฟล์ที่โหลดเสร็จ ถ้าเครื่องถาม ให้อนุญาตเบราว์เซอร์ติดตั้งแอพ ติดตั้งเสร็จแล้วปิดสิทธิ์นี้ได้</li><li>เปิดแอพ แตะ {{คลังสื่อ}} แล้วแตะ {{อนุญาต}} เพื่อให้เห็นเพลงและวิดีโอในเครื่อง</li></ol>
<figure class="pic" data-p="windows mac" data-shot="setup" data-alt="หน้าจอติดตั้ง แนะนำแอพไปด้วยระหว่างรอ (ในภาพเป็นภาษาอังกฤษ)"></figure>
<h2>เครื่องแบบไหนใช้ได้</h2><p data-p="windows">Windows 10 (1809) ขึ้นไป แบบ 64 บิต ถ้าไม่อยากติดตั้ง ให้โหลดรุ่นพกพา (.zip) แตกไฟล์แล้วเปิดใช้ได้เลย</p><p data-p="mac">macOS 12 ขึ้นไป</p><p data-p="android">Android 7 ขึ้นไป</p>
<h2>อัปเดตเป็นรุ่นใหม่</h2><p>ตั้งแต่รุ่น 1.0.1 แอพจะบอกเองเมื่อมีรุ่นใหม่ ถ้ายังใช้รุ่น 1.0.0 ให้ดาวน์โหลดจาก<a href="/#download">หน้าดาวน์โหลด</a>แล้วติดตั้งทับหนึ่งครั้งก่อน</p><ol class="steps"><li>เมื่อหน้าต่างรุ่นใหม่ขึ้นมา อ่านว่ามีอะไรเปลี่ยน แล้วกด {{อัปเดตเลย}}</li><li>รอดาวน์โหลดจนครบ หรือกด {{ดาวน์โหลดต่อเบื้องหลัง}} แล้วฟังเพลงต่อไปก่อน</li><li>กด {{ติดตั้งทันที}} หรือ {{ภายหลัง}} ถ้าเลือกภายหลัง แอพจะถามอีกครั้งเมื่อเปิดครั้งต่อไป</li></ol><p data-p="windows mac">แอพจะปิด อัปเดต แล้วเปิดขึ้นมาใหม่</p><p data-p="windows">รุ่นพกพา (.zip) จะบันทึกไฟล์ใหม่ไว้ในโฟลเดอร์ดาวน์โหลด กด {{แสดงไฟล์}} แล้วปิดแอพ จากนั้นแตกไฟล์ทับโฟลเดอร์เดิม</p><p data-p="android">Android จะให้กดยืนยันก่อนติดตั้ง และครั้งแรกจะขออนุญาตให้ IngUn Media ติดตั้งแอพ</p><p>เพลย์ลิสต์ พรีเซ็ต และการตั้งค่าของคุณยังอยู่ครบ อยากตรวจเอง เปิด {{การตั้งค่า}} แล้วกด {{ตรวจหาเวอร์ชันใหม่}}</p>` },
en: { t: "Install the app", s: "Free, with no account needed", b: `
<h2>Download and install</h2>
<ol class="steps" data-p="windows"><li>Go to the <a href="/#download">download page</a> and choose the Windows file.</li><li>Open it. If Windows SmartScreen says the publisher is unknown, check that the file came from our site, then choose {{More info}} and {{Run anyway}}.</li><li>Press {{Install}}. While you wait, the screen shows you what the app can do.</li><li>When it is done, press {{Open IngUn Media}}.</li></ol>
<p data-p="windows">To choose the folder or skip the desktop shortcut, press {{Options}} before installing.</p>
<ol class="steps" data-p="mac"><li>Go to the <a href="/#download">download page</a> and choose the Mac file.</li><li>Open the .dmg and double-click the IngUn icon.</li><li>If macOS blocks it, open {{System Settings}}, choose {{Privacy &amp; Security}}, scroll down and press {{Open Anyway}}. Do this only for a file from our site.</li><li>Press {{Install}}, wait, then press {{Open IngUn Media}}.</li></ol>
<ol class="steps" data-p="android"><li>Open the <a href="/#download">download page</a> on your phone and choose the Android file.</li><li>Tap the finished download. If asked, allow your browser to install apps. You can turn that off again afterwards.</li><li>Open the app, tap {{Library}}, then {{Allow}}, to see the music and videos on your device.</li></ol>
<figure class="pic" data-p="windows mac" data-shot="setup" data-alt="The installer shows you around while you wait"></figure>
<h2>What it runs on</h2><p data-p="windows">64-bit Windows 10 (1809) or newer. To skip installing, get the portable .zip, unpack it and run the app.</p><p data-p="mac">macOS 12 or newer.</p><p data-p="android">Android 7 or newer.</p>
<h2>Update to a new version</h2><p>From version 1.0.1 on, the app tells you when there is a new version. If yours is 1.0.0, get the new one from the <a href="/#download">download page</a> and install it over the old one, just this once.</p><ol class="steps"><li>When the window about a new version appears, read what changed and press {{Update now}}.</li><li>Wait for the download, or press {{Continue in the background}} and keep listening.</li><li>Press {{Install now}} or {{Later}}. After Later, the app asks again the next time you open it.</li></ol><p data-p="windows mac">The app closes, updates and opens again.</p><p data-p="windows">The portable version (.zip) saves the new file in your Downloads folder. Press {{Show the file}}, close the app and unpack it over the old folder.</p><p data-p="android">Android asks you to confirm. The first time, it also asks you to allow installs from IngUn Media.</p><p>Your playlists, presets and settings stay. To check yourself, open {{Settings}} and press {{Check for updates}}.</p>` } },

{ id: "play", g: "start", mood: "happy",
th: { t: "เปิดเพลงและวิดีโอ", s: "จากไฟล์แรกจนคุมได้คล่องมือ", b: `
<h2>เปิดไฟล์</h2><ul><li data-p="windows mac">ลากไฟล์หรือทั้งโฟลเดอร์มาวางบนหน้าต่าง</li><li data-p="windows mac">หรือกด {{เปิดไฟล์}} ([[Ctrl+O]]) หรือ {{เปิดโฟลเดอร์}} ([[Ctrl+Shift+O]])</li><li data-p="android">แตะ {{เปิดไฟล์}} แล้วเลือกไฟล์</li><li data-p="android">ระหว่างที่เล่นอยู่ แตะ ⋯ แล้วเลือก {{เปิดไฟล์}} หรือ {{เปิดลิงก์}}</li><li data-p="android">หรือแตะไฟล์จากแอพอื่น เช่น แอพจัดการไฟล์ แล้วเลือกเปิดด้วย IngUn Media</li><li>ไฟล์ที่เพิ่งเล่นจะอยู่ใต้หัวข้อ {{เล่นล่าสุด}} ในหน้าแรก</li></ul>
<p data-p="windows mac">เปิดไฟล์เดียว แอพจะนำไฟล์ชนิดเดียวกันในโฟลเดอร์นั้นมาต่อคิวให้ด้วย จึงกดถัดไปได้เลย</p>
<h2>คุมการเล่น</h2><div data-demo="film"></div>
<ul data-p="windows mac"><li>คลิกที่ภาพเพื่อหยุดหรือเล่นต่อ ดับเบิลคลิกเพื่อเต็มจอ</li><li>เลื่อนล้อเมาส์บนภาพเพื่อปรับเสียง</li><li>เวลาเต็มจอ ปุ่มจะหายไปเองใน 3 วินาที ขยับเมาส์เพื่อเรียกกลับ</li></ul>
<ul data-p="android"><li>แตะสองครั้งฝั่งซ้ายเพื่อถอย ฝั่งขวาเพื่อข้าม ครั้งละ 10 วินาที</li><li>แตะสองครั้งตรงกลางเพื่อหยุดหรือเล่นต่อ</li><li>ปัดขึ้นหรือลงบนภาพเพื่อปรับเสียง</li><li>หมุนเครื่องเป็นแนวนอนเพื่อดูหนังแบบไม่มีอะไรบัง แตะหนึ่งครั้งเพื่อเรียกปุ่ม</li></ul>
<h2>เสียงเบาไป</h2><p>แถบเสียงเลื่อนได้ถึง 200% เกิน 100% แล้วเสียงอาจแตกในบางไฟล์ ถ้าได้ยินว่าแตกให้ลดลงมา</p>
<h2>เล่นต่อจากที่ค้างไว้</h2><p>ไฟล์ที่ยาวตั้งแต่ 8 นาทีขึ้นไป แอพจะจำไว้ว่าดูถึงไหน เปิดใหม่ก็เล่นต่อจากตรงนั้น ปิดได้ใน {{การตั้งค่า}} ที่ {{เล่นต่อจากที่ค้างไว้}}</p>` },
en: { t: "Open music and videos", s: "From the first file to full control", b: `
<h2>Open a file</h2><ul><li data-p="windows mac">Drop files or a whole folder on the window.</li><li data-p="windows mac">Or press {{Open files}} ([[Ctrl+O]]) or {{Open folder}} ([[Ctrl+Shift+O]]).</li><li data-p="android">Tap {{Open files}} and choose.</li><li data-p="android">While something plays, tap ⋯ and choose {{Open files}} or {{Open link}}.</li><li data-p="android">Or tap a file in another app, such as your file manager, and open it with IngUn Media.</li><li>What you played lately waits under {{Recently played}} on the first screen.</li></ul>
<p data-p="windows mac">Open one file, and the others of the same kind in that folder join the queue. Next works right away.</p>
<h2>Control it</h2><div data-demo="film"></div>
<ul data-p="windows mac"><li>Click the picture to pause or go on. Double-click for full screen.</li><li>Scroll over the picture to change the volume.</li><li>In full screen the buttons hide after 3 seconds. Move the mouse to bring them back.</li></ul>
<ul data-p="android"><li>Double-tap the left side to go back 10 seconds, the right side to skip 10.</li><li>Double-tap the middle to pause or go on.</li><li>Swipe up or down on the picture for the volume.</li><li>Hold the phone sideways to see only the film. Tap once to bring the buttons back.</li></ul>
<h2>Too quiet?</h2><p>The volume goes up to 200%. Above 100% some files may distort. If you hear that, turn it down a little.</p>
<h2>Carry on where you stopped</h2><p>For files of 8 minutes or more, the app remembers your place and carries on from there. To switch that off, use {{Continue where I stopped}} in {{Settings}}.</p>` } },

{ id: "screen", g: "start", mood: "look",
th: { t: "ทัวร์หน้าจอ", s: "รู้จักปุ่มสำคัญในหนึ่งนาที", b: `
<h2>อะไรอยู่ตรงไหน</h2><div data-demo="tour"></div>
<h2 data-p="windows mac">อยากได้พื้นที่เพิ่ม</h2><p data-p="windows mac">กดปุ่มข้างชื่อแอพเพื่อ {{ซ่อนแถบข้าง}} และกดปุ่ม {{คิว}} มุมขวาล่างเพื่อซ่อนคิว ถ้าหน้าต่างแคบ คิวจะซ่อนเอง กดปุ่ม {{คิว}} เมื่ออยากดู</p>
<h2 data-p="android">ฟังไป เปิดหน้าอื่นไป</h2><p data-p="android">ตอนอยู่หน้าคลังสื่อหรืออีควอไลเซอร์ แถบเล็กด้านล่างจะบอกว่าเล่นอะไรอยู่ แตะที่แถบเพื่อกลับไปหน้าเล่น</p>
<h2>เมนูของไฟล์</h2><p>กด ⋮ ท้ายชื่อไฟล์<span data-p="windows mac"> หรือคลิกขวาที่ไฟล์</span><span data-p="android"> หรือแตะค้างที่ไฟล์</span> เพื่อเพิ่มลงคิวหรือเพลย์ลิสต์</p>` },
en: { t: "Tour of the screen", s: "The buttons that matter, in a minute", b: `
<h2>What is where</h2><div data-demo="tour"></div>
<h2 data-p="windows mac">Need more room?</h2><p data-p="windows mac">Press the button beside the app’s name to {{Hide sidebar}}, and {{Queue}} at the bottom right to hide the queue. In a narrow window the queue hides by itself. Press {{Queue}} when you want to see it.</p>
<h2 data-p="android">Listen while you look around</h2><p data-p="android">In the library or the equalizer, a small bar at the bottom shows what is playing. Tap it to return to the player.</p>
<h2>The menu on every file</h2><p>Press ⋮ beside a file<span data-p="windows mac"> or right-click it</span><span data-p="android"> or press and hold it</span> to add it to the queue or a playlist.</p>` } },

{ id: "video", g: "daily", mood: "open",
th: { t: "ดูหนังและคำบรรยาย", s: "ใส่คำบรรยาย ปรับภาพ และเก็บฉากที่ชอบ", b: `
<figure class="pic" data-shot="film" data-alt="หนังพร้อมคำบรรยายไทย"></figure>
<h2>ใส่คำบรรยาย</h2><p>กดปุ่ม {{คำบรรยายและแทร็กเสียง}} ใกล้ปุ่มเสียง แล้วเลือกคำบรรยายที่มากับไฟล์ หรือเลือก {{เปิดไฟล์คำบรรยาย}} เพื่อใช้ไฟล์ของคุณเอง</p><ul data-p="windows mac"><li>ตั้งชื่อไฟล์คำบรรยายให้เหมือนชื่อหนังและไว้โฟลเดอร์เดียวกัน แอพจะโหลดให้เอง</li><li>หรือลากไฟล์คำบรรยายมาวางบนหนังที่กำลังเล่น</li></ul><p>ใช้ได้กับ SRT, ASS, SSA, VTT, SUB และ SMI</p>
<h2>คำบรรยายไม่ตรงกับเสียง</h2><ol class="steps"><li>กด ⋯ แล้วเลือก {{ภาพและคำบรรยาย}}</li><li>เลื่อน {{หน่วงคำบรรยาย}} ถ้าคำขึ้นเร็วไปให้เลื่อนไปทางขวา ถ้าขึ้นช้าไปให้เลื่อนไปทางซ้าย</li><li>ตัวอักษรเล็กไปก็เลื่อน {{ขนาดคำบรรยาย}} ในหน้าเดียวกัน</li></ol>
<h2>เปลี่ยนเสียงพากย์</h2><p>หนังที่มีหลายภาษาเลือกได้จากปุ่ม {{คำบรรยายและแทร็กเสียง}} ใต้หัวข้อ {{แทร็กเสียง}}</p>
<h2>ปรับภาพ</h2><p>หน้า {{ภาพและคำบรรยาย}} มีความสว่าง คอนทราสต์ ความอิ่มสี แกมมา และโทนสี เลือกสัดส่วนภาพหรือกด {{เต็มพื้นที่}} เพื่อตัดขอบดำ และกด {{หมุน}} เมื่อคลิปตะแคง</p>
<h2>เก็บภาพจากหนัง</h2><p>กด ⋯ แล้วเลือก {{บันทึกภาพนี้}}<span data-p="windows mac"> หรือกด [[S]]</span> ภาพจะไปอยู่ในโฟลเดอร์ Pictures/IngUn Media<span data-p="windows mac"> อยากได้จังหวะเป๊ะ ให้หยุดก่อนแล้วกด [[,]] หรือ [[.]] เพื่อขยับทีละเฟรม</span></p>
<h2>ข้ามไปตามบท</h2><p>ถ้าไฟล์แบ่งบทไว้ จะมีขีดเล็กๆ บนเส้นเวลา กด ⋯ แล้วเลือก {{บท}} เพื่อไปยังบทที่ต้องการ</p>` },
en: { t: "Films and subtitles", s: "Add subtitles, adjust the picture, keep a scene", b: `
<figure class="pic" data-shot="film" data-alt="A film with Thai subtitles"></figure>
<h2>Add subtitles</h2><p>Press {{Subtitles and sound track}} near the volume. Pick subtitles that came with the file, or choose {{Open subtitle file}} for your own.</p><ul data-p="windows mac"><li>Give the subtitle file the same name as the film, in the same folder, and it loads by itself.</li><li>Or drop the subtitle file on the film while it plays.</li></ul><p>Works with SRT, ASS, SSA, VTT, SUB and SMI.</p>
<h2>Subtitles out of step</h2><ol class="steps"><li>Press ⋯ and choose {{Picture and subtitles}}.</li><li>Move {{Subtitle delay}} to the right if the words come too early, to the left if they come too late.</li><li>Words too small? {{Subtitle size}} is in the same window.</li></ol>
<h2>Change the spoken language</h2><p>If a film has several, choose one under {{Sound track}} in the {{Subtitles and sound track}} menu.</p>
<h2>Adjust the picture</h2><p>{{Picture and subtitles}} has brightness, contrast, saturation, gamma and hue. Choose a shape, or {{Fill}} to lose the black bars, and press {{Rotate}} when a clip lies on its side.</p>
<h2>Keep a frame</h2><p>Press ⋯ and choose {{Save this frame}}<span data-p="windows mac">, or press [[S]]</span>. The picture goes to the folder Pictures/IngUn Media.<span data-p="windows mac"> For the exact moment, pause first and step with [[,]] or [[.]].</span></p>
<h2>Jump by chapter</h2><p>If the file has chapters, small marks show on the time line. Press ⋯ and choose {{Chapters}} to go to one.</p>` } },

{ id: "library", g: "daily", mood: "happy",
th: { t: "คลังสื่อ", s: "เพิ่มโฟลเดอร์ครั้งเดียว แล้วหาเจอทุกเพลง", b: `
<figure class="pic" data-shot="library" data-alt="คลังสื่อเรียงตามโฟลเดอร์ เพลงและวิดีโออยู่ที่เดียวกัน"></figure>
<h2>ให้แอพรู้จักไฟล์ของคุณ</h2><p data-p="windows">ครั้งแรกแอพจะเพิ่มโฟลเดอร์ Music และ Videos ให้เอง</p><p data-p="mac">ครั้งแรกแอพจะเพิ่มโฟลเดอร์ Music และ Movies ให้เอง ถ้า macOS ถาม ให้อนุญาตเพื่อให้แอพอ่านไฟล์ได้</p><p data-p="android">แตะ {{คลังสื่อ}} แล้วแตะ {{อนุญาต}} เพลงและวิดีโอในเครื่องจะขึ้นมาเอง</p><p>เก็บไว้ที่อื่นด้วยก็กดปุ่ม {{เพิ่มโฟลเดอร์}} ข้างช่องค้นหา แอพรวมโฟลเดอร์ย่อยให้ด้วย</p>
<h2>หาให้เจอ</h2><ul><li>พิมพ์ชื่อเพลง ชื่อศิลปิน หรือชื่อโฟลเดอร์ในช่อง {{ค้นหา}} พิมพ์หลายคำได้ ไม่ต้องเรียงลำดับ</li><li>เลือก {{เพลง}} หรือ {{วิดีโอ}} เพื่อดูเฉพาะชนิดนั้น</li><li>กดปุ่ม {{เรียงลำดับ}} เพื่อเรียงตามชื่อ ตามโฟลเดอร์ หรือใหม่ล่าสุดก่อน</li></ul>
<h2>เล่นทีละไฟล์หรือทั้งชุด</h2><p>กดที่ชื่อไฟล์ แอพจะเปิดหน้าเล่นให้ทันที<span data-p="android"> กดย้อนกลับเพื่อกลับมาที่เดิมในคลังสื่อ</span></p><p>กด {{เล่นทั้งหมด}} เพื่อเล่นทุกอย่างที่เห็นอยู่ ค้นหาชื่อศิลปินก่อนแล้วค่อยกด ก็จะได้ฟังเฉพาะคนนั้น ถ้าเรียงตามโฟลเดอร์ จะมีปุ่มเล่นท้ายชื่อโฟลเดอร์ด้วย</p>
<h2>เพิ่งเพิ่มไฟล์ใหม่</h2><p>แอพตรวจหาไฟล์ใหม่ทุกครั้งที่เปิด ถ้าเพิ่มไฟล์ตอนแอพเปิดอยู่ ให้กด {{ค้นหาไฟล์ใหม่}}</p>
<div class="tip"><b>ไฟล์ของคุณอยู่ที่เดิม</b>คลังสื่อแค่จำว่าไฟล์อยู่ไหน ไม่ได้ย้ายหรือคัดลอก เอาโฟลเดอร์ออกจากคลังก็ไม่ลบไฟล์จริง</div>` },
en: { t: "Library", s: "Add a folder once, then find every song", b: `
<figure class="pic" data-shot="library" data-alt="The library by folder, music and videos together (in Thai)"></figure>
<h2>Show the app your files</h2><p data-p="windows">At the first start the app adds your Music and Videos folders by itself.</p><p data-p="mac">At the first start the app adds your Music and Movies folders by itself. If macOS asks, allow it so the app can read them.</p><p data-p="android">Tap {{Library}}, then {{Allow}}. The music and videos on the device appear by themselves.</p><p>Files elsewhere? Press {{Add folder}} beside the search box. Folders inside it are included.</p>
<h2>Find things</h2><ul><li>Type a title, an artist or a folder in {{Search}}. Several words work, in any order.</li><li>Choose {{Music}} or {{Videos}} to see only those.</li><li>Press {{Sort}} to order by name, by folder, or newest first.</li></ul>
<h2>Play one file or a whole set</h2><p>Press a file, and it opens on the player page right away.<span data-p="android"> Press back to return to your place in the library.</span></p><p>{{Play all}} plays everything on the list. Search for an artist first, and you hear only them. When sorted by folder, each folder has its own play button.</p>
<h2>Just added new files?</h2><p>The app looks for new files at every start. If it is already open, press {{Look for new files}}.</p>
<div class="tip"><b>Your files stay put</b>The library only remembers where files are. It never moves or copies them, and removing a folder from it deletes nothing.</div>` } },

{ id: "queue", g: "daily", mood: "wink",
th: { t: "คิวและเพลย์ลิสต์", s: "จัดว่าจะเล่นอะไรต่อ แล้วเก็บไว้ฟังอีก", b: `
<h2>เล่นถัดไป หรือต่อท้าย</h2><p>คิวคือรายการที่กำลังเล่นอยู่ตอนนี้ กด ⋮ ท้ายชื่อไฟล์ในคลังสื่อแล้วเลือกได้สองแบบ</p><div data-demo="queue"></div>
<h2>จัดลำดับในคิว</h2><p><span data-p="android">แตะปุ่ม {{คิว}} มุมขวาล่างของหน้าเล่น </span>ลากจุดท้ายชื่อเพื่อเรียงใหม่ กด × เพื่อนำออก และกด {{ล้างคิว}} เพื่อเริ่มใหม่ ไฟล์จริงไม่หายไปไหน</p>
<h2>สุ่มและเล่นซ้ำ</h2><p>กด {{สุ่มเล่น}} เพื่อสลับลำดับ ปุ่มเล่นซ้ำกดวนได้สามแบบ: ไม่เล่นซ้ำ เล่นซ้ำทั้งคิว และเล่นซ้ำรายการเดียว</p>
<h2>เก็บเป็นเพลย์ลิสต์</h2><ul><li>กดปุ่ม {{บันทึกเป็นเพลย์ลิสต์}} ด้านบนของคิว เพื่อเก็บทั้งคิว</li><li>หรือกด ⋮ ท้ายชื่อไฟล์ แล้วเลือก {{เพิ่มลงเพลย์ลิสต์}}</li><li data-p="windows mac">เพลย์ลิสต์ทั้งหมดอยู่ในแถบข้าง กด + เพื่อสร้างใหม่</li><li data-p="android">ดูเพลย์ลิสต์ทั้งหมดได้จากปุ่ม {{เพลย์ลิสต์}} ในหน้าคลังสื่อ ที่นั่นมี {{สร้างเพลย์ลิสต์}} ด้วย บนจอกว้างจะอยู่ในแถบข้าง</li></ul>
<h2>ย้ายเพลย์ลิสต์ไปเครื่องอื่น</h2><p>เปิดเพลย์ลิสต์แล้วกด {{ส่งออกเป็น M3U8}} ไฟล์นี้เก็บแค่รายชื่อ ต้องมีตัวเพลงที่อีกเครื่องด้วย แอพเปิดไฟล์ M3U, M3U8 และ PLS จากโปรแกรมอื่นได้</p>
<div class="tip"><b>เผลอลบเพลย์ลิสต์</b>กด {{เลิกทำ}} ที่แถบด้านล่างก่อนที่แถบจะหายไป เพลย์ลิสต์จะกลับมาเหมือนเดิม</div>` },
en: { t: "Queue and playlists", s: "Decide what comes next, and keep it for later", b: `
<h2>Next, or last in line</h2><p>The queue is what is playing now. Press ⋮ beside a file in the library, and you have two choices.</p><div data-demo="queue"></div>
<h2>Arrange the queue</h2><p><span data-p="android">Tap {{Queue}} at the bottom right of the player. </span>Drag the dots beside a name to reorder, press × to take it out, or {{Clear queue}} to start afresh. The files themselves stay.</p>
<h2>Shuffle and repeat</h2><p>{{Shuffle}} mixes the order. The repeat button goes round three settings: off, the whole queue, and just this one.</p>
<h2>Keep it as a playlist</h2><ul><li>Press {{Save as playlist}} above the queue to keep all of it.</li><li>Or press ⋮ beside a file and choose {{Add to playlist}}.</li><li data-p="windows mac">Your playlists are in the sidebar. Press + to make a new one.</li><li data-p="android">The {{Playlists}} button in the library has all of them, and {{New playlist}}. On a wide screen they are in the sidebar.</li></ul>
<h2>Take a playlist to another device</h2><p>Open it and press {{Export as M3U8}}. The file holds only the list, so the songs must be on the other device too. The app opens M3U, M3U8 and PLS lists from other programs.</p>
<div class="tip"><b>Deleted one by mistake?</b>Press {{Undo}} on the bar at the bottom before it goes away, and the playlist comes back.</div>` } },

{ id: "practice", g: "daily", mood: "open",
th: { t: "ความเร็วและวนช่วง", s: "แกะเพลง ฝึกภาษา หรือฟังบทเรียนให้จบไวขึ้น", b: `
<h2>วนเฉพาะท่อนที่อยากฝึก</h2><ol class="steps"><li>พอถึงต้นท่อน<span data-p="windows mac"> กด [[L]]</span><span data-p="android"> แตะ ⋯ แล้วเลือก {{เล่นซ้ำบางช่วง: ตั้งจุดเริ่ม}}</span></li><li>พอถึงท้ายท่อน<span data-p="windows mac"> กด [[L]] อีกครั้ง</span><span data-p="android"> แตะ ⋯ แล้วเลือก {{เล่นซ้ำบางช่วง: ตั้งจุดจบ}}</span> แอพจะวนช่วงนั้นไปเรื่อยๆ</li><li>อยากเลิก<span data-p="windows mac"> กด [[L]] ครั้งที่สาม</span><span data-p="android"> แตะ ⋯ แล้วเลือก {{เลิกเล่นซ้ำช่วงนี้}}</span></li></ol>
<div data-demo="film"></div>
<h2>เร็วขึ้นหรือช้าลง</h2><p>กด ⋯ แล้วเลือก {{ความเร็ว}} มีให้เลือกตั้งแต่ 0.5 ถึง 3 เท่า<span data-p="windows mac"> หรือกด [[ [ ]]] และ [[ ] ]] เพื่อปรับทีละนิด กด [[Backspace]] เพื่อกลับเป็นปกติ</span> อยากละเอียดกว่านี้ มีแถบเลื่อนในหน้าอีควอไลเซอร์ ปรับได้ตั้งแต่ 0.25 ถึง 4 เท่า</p>
<h2>เสียงไม่เพี้ยนตามความเร็ว</h2><p>แอพคงระดับเสียงเดิมไว้ให้ ถ้าอยากให้เสียงสูงต่ำตามความเร็วเหมือนเปิดเทป ให้ปิด {{คงระดับเสียงเดิม}} ในหน้าอีควอไลเซอร์</p>` },
en: { t: "Speed and repeating", s: "Learn a solo, practise a language, or finish a lecture sooner", b: `
<h2>Repeat just the hard part</h2><ol class="steps"><li>At the start of the part,<span data-p="windows mac"> press [[L]].</span><span data-p="android"> tap ⋯ and choose {{Repeat a part: set start}}.</span></li><li>At its end,<span data-p="windows mac"> press [[L]] again.</span><span data-p="android"> tap ⋯ and choose {{Repeat a part: set end}}.</span> The app goes round and round.</li><li>To stop,<span data-p="windows mac"> press [[L]] a third time.</span><span data-p="android"> tap ⋯ and choose {{Stop repeating the part}}.</span></li></ol>
<div data-demo="film"></div>
<h2>Faster or slower</h2><p>Press ⋯ and choose {{Speed}}, from 0.5 to 3 times.<span data-p="windows mac"> Or press [[ [ ]]] and [[ ] ]] for small steps, and [[Backspace]] for normal speed.</span> For finer control, the slider on the equalizer page goes from 0.25 to 4 times.</p>
<h2>Voices stay natural</h2><p>The app keeps the pitch when the speed changes. If you want it to rise and fall like a tape, switch off {{Keep the pitch}} on the equalizer page.</p>` } },

{ id: "away", g: "daily", mood: "sleep",
th: { t: "ฟังขณะทำอย่างอื่น", s: "คุมเพลงได้โดยไม่ต้องกลับมาที่แอพ", b: `
<h2 data-p="windows mac">คุมจากแป้นพิมพ์</h2><p data-p="windows mac">ปุ่มเล่น หยุด และข้ามเพลงบนแป้นพิมพ์หรือหูฟังใช้ได้ แม้หน้าต่างแอพจะถูกย่ออยู่</p>
<h2 data-p="windows mac">ดูหนังมุมจอระหว่างทำงาน</h2><p data-p="windows mac">กด [[T]] หรือกด ⋯ แล้วเลือก {{ให้หน้าต่างอยู่บนสุด}} จากนั้นย่อหน้าต่างให้เล็กแล้วลากไปมุมจอ กด [[T]] อีกครั้งเพื่อเลิก</p>
<h2 data-p="android">ปิดจอแล้วเพลงยังเล่น</h2><p data-p="android">ออกจากแอพหรือปิดจอได้เลย คุมเพลงได้จากหน้าจอล็อกและแถบแจ้งเตือน</p>
<h2 data-p="android">ฟังเสียงจากวิดีโอโดยปิดจอ</h2><p data-p="android">ปกติวิดีโอจะหยุดเมื่อออกจากแอพ ถ้าอยากฟังต่อ เปิด {{การตั้งค่า}} แล้วเปิด {{เล่นเสียงวิดีโอต่อเมื่ออยู่เบื้องหลัง}}</p>
<h2 data-p="android">ดูหนังในหน้าต่างเล็ก</h2><p data-p="android">แตะ ⋯ แล้วเลือก {{หน้าต่างเล็กเหนือแอปอื่น}} หนังจะลอยอยู่มุมจอระหว่างที่คุณใช้แอพอื่น ใช้ได้กับเครื่องที่รองรับ</p>
<h2>ตั้งเวลาปิดก่อนนอน</h2><p>กด ⋯ แล้วเลือก {{ตั้งเวลาปิด}} มี 15, 30, 45, 60 และ 90 นาที ครบเวลาแล้วแอพจะหยุดเล่นให้ ตั้งพลาดก็เลือก {{ปิด}} ในเมนูเดียวกัน</p>
<h2>ฟังวิทยุหรือสตรีมจากลิงก์</h2><ol class="steps"><li>คัดลอกลิงก์ของสตรีมหรือไฟล์</li><li>กด {{เปิดลิงก์}}<span data-p="windows mac"> ([[Ctrl+U]])</span><span data-p="android"> ในหน้าแรก หรือในเมนู ⋯ ถ้ากำลังเล่นอยู่</span> ลิงก์ที่คัดลอกไว้จะเติมให้เอง</li><li>กด {{เล่น}}</li></ol><p>ต้องเป็นลิงก์ตรงของไฟล์หรือสตรีม เช่น ที่ลงท้ายด้วย .mp3 หรือ .m3u8 ลิงก์ของหน้าเว็บวิดีโออย่าง YouTube เปิดไม่ได้</p>` },
en: { t: "While you do other things", s: "Control the music without coming back to the app", b: `
<h2 data-p="windows mac">From the keyboard</h2><p data-p="windows mac">The play, pause and skip keys on your keyboard or headset work even when the window is minimized.</p>
<h2 data-p="windows mac">A film in the corner while you work</h2><p data-p="windows mac">Press [[T]], or press ⋯ and choose {{Keep window on top}}. Then make the window small and drag it to a corner. Press [[T]] again to stop.</p>
<h2 data-p="android">Music with the screen off</h2><p data-p="android">Leave the app or switch the screen off. The controls are on the lock screen and in the notifications.</p>
<h2 data-p="android">The sound of a video, screen off</h2><p data-p="android">Videos normally pause when you leave the app. To keep listening, switch on {{Keep the sound of videos in the background}} in {{Settings}}.</p>
<h2 data-p="android">A film in a small window</h2><p data-p="android">Tap ⋯ and choose {{Small window over other apps}}. The film floats in a corner while you use other apps, on devices that support it.</p>
<h2>Fall asleep to music</h2><p>Press ⋯ and choose {{Sleep timer}}: 15, 30, 45, 60 or 90 minutes. Then the app pauses by itself. Changed your mind? Choose {{Off}} in the same menu.</p>
<h2>Radio and streams from a link</h2><ol class="steps"><li>Copy the link of the stream or file.</li><li>Press {{Open link}}<span data-p="windows mac"> ([[Ctrl+U]])</span><span data-p="android"> on the first screen, or in the ⋯ menu while something plays</span>. The link you copied is filled in.</li><li>Press {{Play}}.</li></ol><p>It must lead straight to a file or stream, such as one ending in .mp3 or .m3u8. Links to video web pages like YouTube do not open.</p>` } },

{ id: "equalizer", g: "sound", mood: "wink",
th: { t: "อีควอไลเซอร์", s: "เริ่มจากพรีเซ็ต แล้วค่อยปั้นให้เป็นของคุณ", b: `
<figure class="pic" data-shot="eq" data-alt="หน้าอีควอไลเซอร์ แบบ 10 แถบ"></figure>
<h2>ได้เสียงที่ชอบใน 10 วินาที</h2><ol class="steps"><li>เปิดเพลงที่คุ้นหู แล้วไปหน้า {{อีควอไลเซอร์}}<span data-p="windows mac"> ([[Ctrl+E]])</span></li><li>กดเมนูพรีเซ็ต มีให้เลือก 22 แบบ เช่น {{เพิ่มเสียงทุ้ม}} {{เน้นเสียงร้อง}} {{ลูกทุ่ง หมอลำ}} หรือ {{ลำโพงโน้ตบุ๊ก}}</li><li>ปิดเปิดสวิตช์ซ้ายบนเพื่อเทียบกับเสียงเดิม</li></ol>
<h2>แต่ละแถบคือเสียงอะไร</h2><div data-demo="eq"></div><p>อยากฟังเสียงจริง มี<a href="/#eq">อีควอไลเซอร์ให้ลองบนเว็บ</a>ที่หน้าแรก</p>
<h2>ปรับเองให้แม่น</h2><ul><li>ลากแถบขึ้นเพื่อเพิ่ม ลงเพื่อลด ได้ข้างละ 15 dB</li><li data-p="windows mac">เลื่อนล้อเมาส์บนแถบเพื่อขยับทีละ 0.5</li><li><span data-p="windows mac">ดับเบิลคลิก</span><span data-p="android">แตะสองครั้ง</span>ที่แถบเพื่อกลับเป็นศูนย์</li><li>กด {{ตั้งค่าใหม่}} เพื่อเริ่มจากเรียบๆ ทั้งหมด</li></ul><p>เสียงอู้อี้ ลองลดแถบ 250 ถึง 500 ก่อน การลดส่วนที่เกินมักได้เสียงดีกว่าการเพิ่มทุกแถบ</p>
<h2>10 แถบ 31 แถบ หรือกำหนดเอง</h2><p>{{10 แถบ}} เหมาะกับคนส่วนใหญ่ {{31 แถบ}} แก้เฉพาะจุดได้ละเอียดขึ้น ส่วน {{กำหนดเอง}} ให้วางจุดบนกราฟได้ถึง 20 จุด</p><figure class="pic" data-p="windows mac" data-shot="eq31" data-alt="แบบ 31 แถบ ในโหมดมืด"></figure><details><summary>วิธีใช้แบบกำหนดเอง</summary><div><ul><li>ลากจุดบนกราฟ ซ้ายขวาคือความถี่ ขึ้นลงคือความดัง</li><li><span data-p="windows mac">ดับเบิลคลิก</span><span data-p="android">แตะสองครั้ง</span>ที่ว่างบนกราฟเพื่อเพิ่มจุด ทำแบบเดียวกันบนจุดเดิมเพื่อให้กลับเป็นศูนย์</li><li data-p="windows mac">เลื่อนล้อเมาส์บนจุดเพื่อให้กว้างหรือแคบ</li><li>เลื่อน Q ใต้กราฟ ค่ามากคือแคบ ค่าน้อยคือกว้าง</li><li>เลือกชนิดของจุดได้ เช่น {{ยอดเดี่ยว}} {{ยกย่านต่ำ}} หรือ {{ตัดย่านต่ำ}}</li></ul></div></details>
<h2>เก็บไว้ใช้อีก</h2><p>กด {{บันทึกเป็นพรีเซ็ต}} แล้วตั้งชื่อ พรีเซ็ตของคุณจะอยู่บนสุดของเมนู กด ⋮ เพื่อ {{ส่งออกการตั้งค่า}} เป็นไฟล์ .txt หรือนำเข้าไฟล์จาก AutoEq และ Equalizer APO</p>
<div class="tip"><b>กลัวเสียงแตกใช่ไหม</b>เปิด {{ป้องกันเสียงแตก}} ไว้ แอพจะลดเสียงรวมลงเท่าที่จำเป็นเมื่อคุณเพิ่มแถบใดแถบหนึ่ง</div>` },
en: { t: "Equalizer", s: "Start from a preset, then make it yours", b: `
<figure class="pic" data-shot="eq" data-alt="The equalizer with 10 bands (in Thai)"></figure>
<h2>A sound you like in 10 seconds</h2><ol class="steps"><li>Play a song you know well and go to {{Equalizer}}<span data-p="windows mac"> ([[Ctrl+E]])</span>.</li><li>Open the preset menu. There are 22, such as {{Bass boost}}, {{Vocals}}, {{Luk thung}} and {{Laptop speakers}}.</li><li>Flip the switch at the top left to compare with the original.</li></ol>
<h2>What each band does</h2><div data-demo="eq"></div><p>To hear it for real, try the <a href="/#eq">equalizer on our front page</a>.</p>
<h2>Set it yourself</h2><ul><li>Drag a band up for more, down for less, up to 15 dB each way.</li><li data-p="windows mac">Scroll over a band to move it in steps of 0.5.</li><li><span data-p="windows mac">Double-click</span><span data-p="android">Double-tap</span> a band to set it to zero.</li><li>Press {{Reset}} to start again from flat.</li></ul><p>Muddy sound? Try lowering 250 to 500 first. Taking away what is too much often sounds better than raising everything.</p>
<h2>10 bands, 31 bands or parametric</h2><p>{{10 bands}} suits most people. {{31 bands}} lets you fix a narrower spot. {{Parametric}} lets you place up to 20 points on the graph.</p><figure class="pic" data-p="windows mac" data-shot="eq31" data-alt="31 bands, in the dark look (in Thai)"></figure><details><summary>How to use the parametric one</summary><div><ul><li>Drag a point. Left and right is the frequency, up and down the loudness.</li><li><span data-p="windows mac">Double-click</span><span data-p="android">Double-tap</span> an empty spot to add a point. Do the same on a point to set it to zero.</li><li data-p="windows mac">Scroll on a point to make it wider or narrower.</li><li>Move Q below the graph: high is narrow, low is wide.</li><li>Choose the type of a point, such as {{Peak}}, {{Low shelf}} or {{High pass}}.</li></ul></div></details>
<h2>Keep your setting</h2><p>Press {{Save as preset}} and give it a name. Yours come first in the menu. Press ⋮ to {{Export settings}} as a .txt file, or to import one from AutoEq or Equalizer APO.</p>
<div class="tip"><b>Worried about distortion?</b>Leave {{Prevent distortion}} on. When you raise a band, the app lowers the whole sound just as much as needed.</div>` } },

{ id: "effects", g: "sound", mood: "happy",
th: { t: "เอฟเฟกต์เสียง", s: "เลือกให้ตรงกับที่ที่คุณฟัง", b: `
<p>เลื่อนลงใต้แถบในหน้าอีควอไลเซอร์จะเจอหัวข้อ {{เอฟเฟกต์}}</p>
<h2>เลือกตามสถานการณ์</h2><ul><li><b>ดูหนังตอนดึก</b> เปิด {{โหมดกลางคืน}} เสียงพูดเบาๆ จะดังขึ้น ฉากระเบิดจะเบาลง</li><li><b>แต่ละเพลงดังไม่เท่ากัน</b> เปิด {{ปรับความดังให้เท่ากัน}}</li><li><b>ใส่หูฟังนานๆ แล้วล้า</b> ลอง {{ผสมซ้ายขวาสำหรับหูฟัง}} จะคล้ายฟังจากลำโพงในห้อง</li><li><b>ใส่หูฟังข้างเดียว</b> เปิด {{โมโน}} จะได้ยินครบทุกเสียง</li></ul>
<h2>ทุ้ม แหลม และซ้ายขวา</h2><p>{{เสียงทุ้ม}} และ {{เสียงแหลม}} เป็นทางลัดเมื่อไม่อยากยุ่งกับหลายแถบ {{ความกว้างสเตอริโอ}} ทำให้เสียงโอบขึ้นหรือแคบลง และ {{สมดุลซ้ายขวา}} ใช้เมื่อข้างหนึ่งดังกว่า</p>
<p><span data-p="windows mac">ดับเบิลคลิก</span><span data-p="android">แตะสองครั้ง</span>ที่ตัวเลขท้ายแถบเพื่อคืนค่าเดิม</p>
<div class="warn"><b>ปรับแล้วไม่ได้ยินอะไรเปลี่ยน</b>เอฟเฟกต์ทำงานเมื่อสวิตช์อีควอไลเซอร์ด้านบนเปิดอยู่</div>` },
en: { t: "Sound effects", s: "Pick what suits the place you listen in", b: `
<p>Scroll below the bands on the equalizer page to find {{Effects}}.</p>
<h2>By situation</h2><ul><li><b>A film late at night:</b> switch on {{Night mode}}. Quiet talk gets louder and explosions softer.</li><li><b>Songs of different loudness:</b> switch on {{Even loudness}}.</li><li><b>Tired from headphones:</b> try {{Headphone crossfeed}}. It feels more like speakers in a room.</li><li><b>Only one earbud in:</b> switch on {{Mono}} and miss nothing.</li></ul>
<h2>Bass, treble, left and right</h2><p>{{Bass}} and {{Treble}} are the quick way when you don’t want many bands. {{Stereo width}} makes the sound wider or narrower, and {{Balance}} helps when one side is louder.</p>
<p><span data-p="windows mac">Double-click</span><span data-p="android">Double-tap</span> the number at the end of a slider to reset it.</p>
<div class="warn"><b>Nothing seems to change?</b>Effects work while the equalizer switch at the top is on.</div>` } },

{ id: "settings", g: "help", mood: "open",
th: { t: "การตั้งค่า", s: "ธีม ภาษา และโปรแกรมหลัก", b: `
<p><span data-p="windows mac">กด {{การตั้งค่า}} ที่ล่างสุดของแถบข้าง หรือกด [[Ctrl+,]]</span><span data-p="android">แตะ {{การตั้งค่า}} ที่มุมขวาล่าง</span></p>
<h2>ธีมและภาษา</h2><p>เลือกธีม {{สว่าง}} {{มืด}} หรือ {{ตามระบบ}} แอพมี 12 ภาษา ปกติจะใช้ภาษาเดียวกับเครื่องให้เอง</p>
<h2>ให้ไฟล์เปิดด้วย IngUn Media</h2><p>ใต้หัวข้อ {{โปรแกรมเล่นหลัก}} กด {{ตั้งเป็นโปรแกรมหลัก}} แยกได้ว่าเพลงหรือวิดีโอ</p><p data-p="windows">Windows จะเปิดหน้าการตั้งค่าขึ้นมา ให้คุณยืนยันเลือก IngUn Media สำหรับไฟล์แต่ละชนิด</p><p data-p="mac">จากนั้นดับเบิลคลิกไฟล์ใน Finder ก็จะเปิดด้วย IngUn Media</p><p data-p="android">Android จะแสดงรายชื่อแอพ ให้เลือก IngUn Media แล้วแตะ {{เสมอ}} ถ้ามีแอพอื่นตั้งไว้ก่อน แอพจะบอกวิธีล้างค่านั้นให้</p>
<h2>ภาพผิดปกติ</h2><p>ถ้าวิดีโอสีเพี้ยนหรือกระตุก ลองปิด {{ใช้การ์ดจอช่วยเล่นวิดีโอ}} แล้วปิดและเปิดแอพใหม่</p>
<h2>ข้อมูลของคุณ</h2><p>แอพไม่ส่งข้อมูลการใช้งานออกไปไหน มีเพียงการถาม GitHub ว่ามีรุ่นใหม่หรือไม่ ปิดได้ที่ {{ตรวจหาเวอร์ชันใหม่อัตโนมัติ}} ส่วนประวัติการเล่นเก็บไว้ในเครื่องเท่านั้น กด {{ล้างประวัติ}} เพื่อลบรายการล่าสุดและตำแหน่งที่ดูค้างไว้ทั้งหมด</p>` },
en: { t: "Settings", s: "Theme, language and default player", b: `
<p><span data-p="windows mac">Press {{Settings}} at the bottom of the sidebar, or [[Ctrl+,]].</span><span data-p="android">Tap {{Settings}} at the bottom right.</span></p>
<h2>Theme and language</h2><p>Choose {{Light}}, {{Dark}} or {{System}}. The app has 12 languages and normally follows your device.</p>
<h2>Open files with IngUn Media</h2><p>Under {{Default player}}, press {{Set as default}}, for music and videos separately.</p><p data-p="windows">Windows opens its settings, where you confirm IngUn Media for each type of file.</p><p data-p="mac">After that, a double-click in Finder opens the file in IngUn Media.</p><p data-p="android">Android shows a list of apps. Choose IngUn Media, then {{Always}}. If another app is set already, IngUn Media tells you how to clear that.</p>
<h2>When videos look wrong</h2><p>If the colours are off or the picture stutters, switch off {{Use the graphics card for video}}, then close and open the app.</p>
<h2>Your data</h2><p>The app sends nothing about how you use it. It only asks GitHub whether there is a new version; switch that off with {{Look for new versions automatically}}. Your history stays on the device. {{Clear history}} removes the recent list and every remembered place.</p>` } },

{ id: "shortcuts", g: "help", mood: "wink",
th: { t: "ปุ่มลัด", s: "จำแค่สามปุ่มแรกก็คล่องแล้ว", b: `
<div class="warn" data-p="android" data-mood="look"><b>บทนี้สำหรับคอมพิวเตอร์</b>บนมือถือใช้การแตะและปัดแทน ดูได้ในบท <a href="#play">เปิดเพลงและวิดีโอ</a> ถ้าต่อแป้นพิมพ์กับแท็บเล็ต ปุ่มด้านล่างใช้ได้</div>
<h2>ทายดูไหม</h2><div data-demo="quiz"></div>
<h2>ปุ่มทั้งหมด</h2><div data-keys></div>` },
en: { t: "Shortcuts", s: "Learn the first three and you are quick already", b: `
<div class="warn" data-p="android" data-mood="look"><b>This page is for computers</b>On a phone you tap and swipe instead: see <a href="#play">Open music and videos</a>. With a keyboard on a tablet, the keys below work.</div>
<h2>Take a guess</h2><div data-demo="quiz"></div>
<h2>Every shortcut</h2><div data-keys></div>` } },

{ id: "help", g: "help", mood: "look",
th: { t: "แก้ปัญหา", s: "เรื่องที่เจอบ่อย พร้อมทางแก้สั้นๆ", b: `
<h2>เล่นไม่ได้หรือไม่มีเสียง</h2>
<details><summary>แอพบอกว่าเล่นไฟล์นี้ไม่ได้</summary><div><p>ไฟล์อาจโหลดมาไม่ครบ ถูกย้ายที่ หรือมีระบบล็อกลิขสิทธิ์ (DRM) ลองคัดลอกไฟล์มาใหม่แล้วเปิดอีกครั้ง</p></div></details>
<details><summary>มีภาพแต่ไม่มีเสียง</summary><div><ul><li>ดูว่ารูปลำโพงถูกปิดเสียงอยู่หรือไม่</li><li>เปิดเมนู {{คำบรรยายและแทร็กเสียง}} แล้วลองแทร็กเสียงอื่น</li><li>ตรวจระดับเสียงของเครื่อง และลำโพงหรือหูฟังที่เลือกไว้</li></ul></div></details>
<details><summary>เสียงแตก</summary><div><p>ลดระดับเสียงให้ไม่เกิน 100% แล้วเปิด {{ป้องกันเสียงแตก}} ในหน้าอีควอไลเซอร์</p></div></details>
<details><summary>เสียงไม่ตรงกับปาก</summary><div><p>มักเกิดกับหูฟังบลูทูธ กด ⋯ แล้วเลือก {{ภาพและคำบรรยาย}} ถ้าเสียงมาช้า เลื่อน {{หน่วงเสียง}} ไปทางซ้ายทีละนิด ถ้าเสียงมาเร็ว เลื่อนไปทางขวา</p></div></details>
<h2>หาไฟล์ไม่เจอ</h2>
<details><summary>ไฟล์ไม่ขึ้นในคลังสื่อ</summary><div><ul><li>กด {{ค้นหาไฟล์ใหม่}}</li><li>ดูว่าโฟลเดอร์นั้นอยู่ใน {{การตั้งค่า}} ใต้หัวข้อ {{โฟลเดอร์ของคลังสื่อ}} หรือยัง</li><li>เลือก {{ทั้งหมด}} และล้างช่องค้นหา</li><li data-p="android">ตรวจในการตั้งค่าของเครื่องว่าอนุญาตให้ IngUn Media เข้าถึงเพลงและวิดีโอแล้ว</li></ul></div></details>
<details><summary>ภาพที่บันทึกจากหนังอยู่ไหน</summary><div><p>อยู่ในโฟลเดอร์ Pictures แล้วเข้าไปที่ IngUn Media</p></div></details>
<h2>เล่นไฟล์อะไรได้บ้าง</h2><p>เล่นได้แทบทุกชนิดโดยไม่ต้องลงตัวถอดรหัสเพิ่ม ตัวอย่างที่เราลองแล้ว</p><ul><li><b>เพลง</b> MP3, AAC, M4A, FLAC, ALAC, WAV, OGG, Opus, WMA, WavPack, AIFF, AC3, DTS</li><li><b>วิดีโอ</b> MP4, MKV, WebM, MOV, AVI, WMV, FLV, MPG, TS, M2TS, VOB, 3GP, OGV, RM</li><li><b>เพลย์ลิสต์</b> M3U, M3U8, PLS</li></ul><p>อยากรู้ว่าไฟล์เป็นชนิดไหน กด ⋯ แล้วเลือก {{รายละเอียดไฟล์}}</p>
<div class="tip"><b>ลองปิดอีควอไลเซอร์ก่อน</b>ถ้าเสียงแปลกไป ปิดสวิตช์ในหน้าอีควอไลเซอร์ดู ถ้ากลับมาปกติแปลว่าอยู่ที่การปรับเสียง ไม่ใช่ที่ไฟล์</div>` },
en: { t: "Fix a problem", s: "Common troubles with short answers", b: `
<h2>It won’t play, or there is no sound</h2>
<details><summary>“This file cannot be played.”</summary><div><p>The file may be incomplete, moved, or locked with copy protection (DRM). Copy it again and try once more.</p></div></details>
<details><summary>Picture but no sound</summary><div><ul><li>Check whether the speaker icon is muted.</li><li>Open {{Subtitles and sound track}} and try another sound track.</li><li>Check your device’s volume and which speaker or headphones it uses.</li></ul></div></details>
<details><summary>The sound distorts</summary><div><p>Keep the volume at 100% or less, and switch on {{Prevent distortion}} on the equalizer page.</p></div></details>
<details><summary>Sound and lips don’t match</summary><div><p>Common with Bluetooth headphones. Press ⋯ and choose {{Picture and subtitles}}. If the sound is late, move {{Sound delay}} to the left a little at a time. If it is early, move it to the right.</p></div></details>
<h2>I can’t find a file</h2>
<details><summary>A file is missing from the library</summary><div><ul><li>Press {{Look for new files}}.</li><li>In {{Settings}}, see whether its folder is under {{Library folders}}.</li><li>Choose {{All}} and empty the search box.</li><li data-p="android">In your device’s settings, check that IngUn Media may access music and videos.</li></ul></div></details>
<details><summary>Where are the frames I saved?</summary><div><p>In your Pictures folder, inside IngUn Media.</p></div></details>
<h2>Which files can it play?</h2><p>Nearly every kind, with no extra codecs. These we have tried:</p><ul><li><b>Music:</b> MP3, AAC, M4A, FLAC, ALAC, WAV, OGG, Opus, WMA, WavPack, AIFF, AC3, DTS</li><li><b>Video:</b> MP4, MKV, WebM, MOV, AVI, WMV, FLV, MPG, TS, M2TS, VOB, 3GP, OGV, RM</li><li><b>Playlists:</b> M3U, M3U8, PLS</li></ul><p>To see what a file is, press ⋯ and choose {{File details}}.</p>
<div class="tip"><b>Try without the equalizer first</b>If the sound is odd, switch the equalizer off. If that cures it, the setting was the cause, not the file.</div>` } }
]};
}
