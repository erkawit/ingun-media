#!/bin/bash
# Plays the sample files in the installed app and saves pictures of the screen.
set -ex
APP="/Applications/IngUn Media.app"
export INGUN_DATA="$RUNNER_TEMP/data"
S="$HOME/Samples"
mkdir -p shots "$INGUN_DATA"; cp -R test/samples "$S"
printf '{"folders":["%s"],"language":"th","sound":{"on":true,"ten":[5,4,3,1,-1,-1,0,2,3,4],"bass":3,"treble":2,"width":1.2,"night":true,"level":true,"crossfeed":true}}' "$S" > "$INGUN_DATA/media.json"
shot() { screencapture -x "shots/$1.png"; }
fail() {
  shot error; cat shots/log.txt || true; sleep 10
  ls -t ~/Library/Logs/DiagnosticReports/IngUn* 2>/dev/null | head -1 | while read -r f; do python3 tool/ci/crash.py "$f"; done
  echo "::error::$1"; exit 1
}
keys() { osascript -e "tell application \"System Events\" to $1"; sleep "${2:-1}"; }
title() { osascript -e 'tell application "System Events" to get name of first window of (first process whose unix id is '$P')'; }
front() { osascript -e 'tell application "System Events" to set frontmost of (first process whose unix id is '$P') to true'; sleep 1; }
"$APP/Contents/MacOS/IngUn Media" "$S" > shots/log.txt 2>&1 & P=$!
sleep 14; kill -0 $P || fail "The app closed"
front; shot 1-music
sleep 60
FILM=$(find "$S" -name '*.mkv' -size +1000k); SONG=$(find "$S" -name '*.mp3')
# Opened from Finder while the app is open.
open -a "$APP" "$FILM"; sleep 6; shot 2-film
T=$(title); echo "Window title: $T"; [ "$T" != "IngUn Media" ] || fail "The film did not open"
[ "$(pgrep -f "$APP/Contents/MacOS/" | wc -l)" -eq 1 ] || fail "A second copy opened"
front; keys 'keystroke "f"' 4; shot 3-full-screen; keys 'key code 53' 4; shot 3-back
keys 'keystroke "s"' 2; shot 3-picture
open -a "$APP" "$SONG"; sleep 6; shot 4-song
ps -o rss=,%cpu= -p $P | awk '{printf "Memory: %d MB, processor: %s%%\n", $1/1024, $2}'
front
keys 'keystroke "l" using command down' 3; shot 5-library
keys 'keystroke "e" using command down' 3; shot 5-equalizer
keys 'keystroke "," using command down' 3; shot 5-settings
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true'; sleep 3; shot 6-dark-settings
keys 'keystroke "e" using command down' 3; shot 6-dark-equalizer
# Files of the app's kinds go to it once it is the default; asked the way the settings do.
cat > default.swift <<'W'
import AppKit
import UniformTypeIdentifiers
let app = URL(fileURLWithPath: "/Applications/IngUn Media.app")
for e in ["mkv", "opus", "flac", "mp4", "mp3", "ape"] {
  let t = UTType(filenameExtension: e)!
  let can = NSWorkspace.shared.urlsForApplications(toOpen: t).contains { $0.path == app.path }
  print(e, t.identifier, can ? "offered" : "NOT OFFERED")
  if !can { exit(1) }
}
W
swift default.swift || fail "Not offered for its files"
keys 'keystroke "q" using command down' 5
! kill -0 $P 2>/dev/null || fail "The app did not close"
python3 tool/ci/played.py "$INGUN_DATA/media.json" "$S" || fail "Some files did not play"
! grep -E "Unhandled Exception|EXCEPTION CAUGHT|Fatal" shots/log.txt
grep 'Sound filters: .*bass treble dynaudnorm acompressor crossfeed pan' shots/log.txt || fail "The engine lacks sound filters"
# A file that is not what its name says.
head -c 50000 /dev/zero > "$RUNNER_TEMP/broken.mp4"
"$APP/Contents/MacOS/IngUn Media" "$RUNNER_TEMP/broken.mp4" > shots/log.txt 2>&1 & P=$!
sleep 9; shot 7-broken; kill -0 $P || fail "A broken file closed the app"
# Songs from the web.
python3 tool/ci/web.py serve "$SONG" 2> /dev/null & W=$!
printf '#EXTM3U\nhttps://localhost:8443/pretender.mp3\nhttps://storage.googleapis.com/exoplayer-test-media-0/play.mp3\n' > "$RUNNER_TEMP/web.m3u8"
open -a "$APP" "$RUNNER_TEMP/web.m3u8" || true; sleep 12; shot 8-web
keys 'keystroke "q" using command down' 4; kill $W
python3 tool/ci/web.py check "$INGUN_DATA/media.json" || fail "https"
