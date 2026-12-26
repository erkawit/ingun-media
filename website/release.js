// Single place for release facts.
// published: false hides every download link and says the app is in development.
// Set it to true once the files are on the GitHub release, then review the texts in index.html and app.js that say "กำลังพัฒนา" / "in development".
window.RELEASE = {
  published: false,
  repo: "",
  version: "",
  sums: "",
  windows: { url: "", size: "", requires: "" },
  mac: { url: "", size: "", requires: "" },
  android: { url: "", size: "", requires: "" },
  // [Thai, English, Windows, Mac, Android]: true, false or "untested" (built, not tried on a real device).
  // The table stays hidden while this list is empty.
  features: []
};
