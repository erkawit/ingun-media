#!/bin/bash
# Uses the disk image as a person does, twice: a first install, then an update.
set -ex
APP="/Applications/IngUn Media.app"
mkdir -p shots
shot() { screencapture -x "shots/$1.png"; }
why() {
  ps -axo pid=,comm= | grep IngUn
  ls -t ~/Library/Logs/DiagnosticReports/IngUn* 2>/dev/null | head -1 | while read -r f; do python3 tool/ci/crash.py "$f"; done
}
fail() { shot setup-error; sleep 10; why || true; echo "::error::$1"; exit 1; }
dark() { osascript -e "tell application \"System Events\" to tell appearance preferences to set dark mode to $1"; sleep 2; }
enter() { osascript -e 'tell application "System Events" to key code 36'; }
running() { ps -axo comm= | grep -qF "$1"; }
[ ! -e "$APP" ] || fail "The app is already installed"
open dist/IngUn-Media.dmg; sleep 5
shot setup-0-disk
V="/Volumes/IngUn Media/IngUn Media.app"
codesign --verify --deep --strict "$V"
for name in setup setup-dark; do
  [ $name = setup ] || dark true
  open "$V"; sleep 8
  running "$V" || fail "The installer did not open"
  shot $name-1-welcome
  enter; sleep 0.6; shot $name-2-installing
  sleep 8; shot $name-3-done
  codesign --verify --deep --strict "$APP" || fail "Nothing was installed"
  ls -A /Applications | grep -F .ingun && fail "Leftovers in Applications"
  enter; sleep 7
  running "$APP/Contents/MacOS/" || fail "The installed app did not open"
  ! running "$V" || fail "The installer is still open"
  shot $name-4-opened
  pkill -f "$APP/Contents/MacOS/"; sleep 2
done
dark false
hdiutil detach "/Volumes/IngUn Media"
rm -rf "$APP"
# Apple's installer, for the logo and the introduction.
open dist/IngUn-Media.pkg; sleep 6; shot setup-pkg
enter; sleep 2; shot setup-pkg-2
pkill -x Installer || true
