// Single place for release facts.
// published: false hides every download link and says the files are being prepared.
// Set it to true once the files are on the GitHub release, then review the texts in index.html and app.js about preparing and testing.
window.RELEASE = {
  published: false,
  repo: "",
  version: "",
  sums: "",
  windows: { url: "", size: "", requires: "Windows 10 (1809)+ 64-bit" },
  mac: { url: "", size: "", requires: "macOS 12+" },
  android: { url: "", size: "", requires: "Android 7+" },
  // [Thai, English, Windows, Mac, Android]: true, false or "untested" (built, not tried on a real device).
  // The table stays hidden while this list is empty.
  features: []
};
