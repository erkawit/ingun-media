// Single place for release facts.
// published: false hides every download link and says the files are being prepared.
// Links name the version, because releases/latest breaks while a new release has no files yet. Change them once its files are up.
window.RELEASE = {
  published: true,
  repo: "https://github.com/erkawit/ingun-media",
  version: "1.0.2",
  sums: "https://github.com/erkawit/ingun-media/releases/download/v1.0.2/SHA256SUMS.txt",
  windows: { url: "https://github.com/erkawit/ingun-media/releases/download/v1.0.2/IngUn-Media-Setup.exe", portable: "https://github.com/erkawit/ingun-media/releases/download/v1.0.2/IngUn-Media-Portable.zip", size: "24.0 MB", requires: "Windows 10 (1809)+ 64-bit" },
  mac: { url: "https://github.com/erkawit/ingun-media/releases/download/v1.0.2/IngUn-Media.dmg", pkg: "https://github.com/erkawit/ingun-media/releases/download/v1.0.2/IngUn-Media.pkg", size: "43.5 MB", requires: "macOS 12+" },
  android: { url: "https://github.com/erkawit/ingun-media/releases/download/v1.0.2/IngUn-Media.apk", size: "52.1 MB", requires: "Android 7+" },
  // [Thai, English, Windows, Mac, Android]: true, false or "untested" (built, not tried).
  // The table stays hidden while this list is empty.
  features: [
    ["อีควอไลเซอร์ 10 แถบ 31 แถบ และแบบกำหนดเอง", "Equalizer with 10 bands, 31 bands or your own points", true, true, true],
    ["คลังสื่อ คิว และเพลย์ลิสต์", "Library, queue and playlists", true, true, true],
    ["คำบรรยายและเลือกแทร็กเสียง", "Subtitles and choice of sound track", true, true, true],
    ["เปิดลิงก์สตรีม", "Streaming links", true, true, true],
    ["แจ้งรุ่นใหม่และอัปเดตในแอพ", "Update inside the app", true, true, true],
    ["ลากไฟล์มาวางเพื่อเล่น", "Drop files to play them", true, true, false],
    ["ให้หน้าต่างอยู่บนสุด", "Keep the window on top", true, true, false],
    ["เล่นต่อเมื่อปิดจอ และคุมจากหน้าจอล็อก", "Play with the screen off, with lock screen controls", false, false, true],
    ["ดูหนังในหน้าต่างเล็กเหนือแอพอื่น", "Films in a small window over other apps", false, false, true]
  ]
};
