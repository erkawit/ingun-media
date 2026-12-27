#!/bin/bash
# Uses the app on a running emulator the way a person would, in Thai, and
# saves pictures of it.
set -ex
P=com.ingun.media
mkdir -p shots
shot() { sleep "${2:-2}"; adb exec-out screencap -p > "shots/$1.png"; }
fail() { shot error 0; adb logcat -d > shots/full-log.txt; echo "::error::$1"; exit 1; }
alive() { adb shell pidof $P > /dev/null || fail "The app closed"; }
tap() { python3 tool/ci/tap.py "$@" || fail "Could not tap $*"; }
state() { adb shell dumpsys media_session | grep -A40 "package=$P" | grep -m1 -oE 'state=(PlaybackState \{state=)?[A-Z]*\(?[0-9]+' || true; }
# The runner is slow, and "Launcher isn't responding" would cover the app.
adb shell settings put global hide_error_dialogs 1
adb install test.apk
for i in $(seq 30); do adb shell "mkdir -p /sdcard/Music && touch /sdcard/Music/.r && rm /sdcard/Music/.r" && break; sleep 2; done
adb push test/samples/. /sdcard/Music/
adb shell "content call --uri content://media --method scan_volume --arg external_primary" || true
sleep 5
adb shell cmd locale set-app-locales $P --locales th
adb shell am start -W -n $P/.MainActivity; shot 1-empty 8
tap 'แท็บที่ 2'; shot 2-library-asks
# Allows the music and the videos in the system's own window.
tap --last อนุญาต; shot 2-permission 3
adb shell pm grant $P android.permission.READ_MEDIA_AUDIO; adb shell pm grant $P android.permission.READ_MEDIA_VIDEO
adb shell am force-stop $P
adb shell am start -W -n $P/.MainActivity; sleep 6
tap 'แท็บที่ 2'; shot 3-library 4
# A song, asked for by another app, with the address the phone gives for it.
id() { adb shell content query --uri content://media/external/$1/media --projection _id:_display_name | tr -d '\r' | grep -F "$2" | grep -oE '_id=[0-9]+' | cut -d= -f2 | head -1; }
SONG=$(id audio .mp3); FILM=$(id video เกาะ)
[ -n "$SONG" ] && [ -n "$FILM" ] || fail "The phone does not list the samples"
adb shell am start -W -a android.intent.action.VIEW -t audio/mpeg -d content://media/external/audio/media/$SONG --grant-read-uri-permission -n $P/.MainActivity
shot 4-song 7; alive
adb shell dumpsys media_session | grep -A30 "package=$P" | head -40
adb shell dumpsys media_session | grep -A40 "package=$P" | grep -qE 'state=(PLAYING|3)' || fail "Android does not know that it plays"
# On in the background, with a notice, and buttons that work.
adb shell input keyevent HOME; sleep 3
adb shell dumpsys activity services $P | grep -q 'isForeground=true' || fail "Nothing keeps the music going"
adb shell cmd statusbar expand-notifications; shot 5-notification 9; adb shell cmd statusbar collapse
adb shell input keyevent KEYCODE_MEDIA_PAUSE; sleep 2
adb shell dumpsys media_session | grep -A40 "package=$P" | grep -qE 'state=(PAUSED|2)' || fail "The pause button did nothing"
adb shell input keyevent KEYCODE_MEDIA_PLAY; sleep 2
adb shell dumpsys media_session | grep -A40 "package=$P" | grep -qE 'state=(PLAYING|3)' || fail "The play button did nothing"
adb shell am start -W -n $P/.MainActivity; sleep 2
tap 'แท็บที่ 3'; shot 6-equalizer
tap 'แท็บที่ 4'; shot 7-settings
# A film, over the song.
adb shell am start -W -a android.intent.action.VIEW -t video/x-matroska -d content://media/external/video/media/$FILM --grant-read-uri-permission -n $P/.MainActivity
shot 8-film 9; alive
# The sky of the film is anything but black.
python3 -m pip install -q pillow
python3 - <<'W' || fail "The film is not to be seen"
from PIL import Image
i = Image.open("shots/8-film.png").convert("RGB")
i = i.crop((i.width // 4, i.height // 8, i.width * 3 // 4, i.height * 5 // 8)).resize((40, 60))
lit = sum(max(p) > 90 for p in i.getdata())
print("Lit parts of the film:", lit, "of", 40 * 60)
raise SystemExit(lit < 300)
W
adb shell settings put system user_rotation 1; adb shell settings put system accelerometer_rotation 0; shot 8-film-wide 15
adb shell settings put system user_rotation 0; sleep 4
adb shell cmd uimode night yes; shot 9-dark 10; tap 'แท็บที่ 3'; shot 9-dark-equalizer; tap 'แท็บที่ 2'; shot 9-dark-library
adb shell am start -W -a android.intent.action.VIEW -t audio/mpeg -d content://media/external/audio/media/$SONG --grant-read-uri-permission -n $P/.MainActivity; shot 9-dark-song 7
# Songs from the web. 10.0.2.2 is the computer that the emulator runs on.
python3 tool/ci/web.py serve test/samples/*.mp3 2> /dev/null & W=$!
adb shell am start -W -a android.intent.action.VIEW -d https://10.0.2.2:8443/pretender.mp3 -t audio/mpeg -n $P/.MainActivity; shot 9-web-refused 6
adb shell am start -W -a android.intent.action.VIEW -d https://storage.googleapis.com/exoplayer-test-media-0/play.mp3 -t audio/mpeg -n $P/.MainActivity; shot 9-web 10
kill $W
# Every file of the phone, one after the other, as the list on the first page plays them.
adb root; sleep 3; adb wait-for-device
adb shell am force-stop $P
adb shell am start -W -a android.intent.action.VIEW -t audio/x-mpegurl -d file:///data/data/$P/files/x.m3u -n $P/.MainActivity || true
sleep 4; alive
adb shell "grep -c x.m3u /data/data/$P/files/media.json" | grep -q '^0' || fail "Another app may point at private files"
adb shell cat /data/data/$P/files/media.json > "$RUNNER_TEMP/media.json"
python3 tool/ci/web.py check "$RUNNER_TEMP/media.json" || fail https
# Pictures for the website: a library with names in it, every page in light and dark.
python3 -m pip install -q mutagen
python3 - "$RUNNER_TEMP/songs" <<'W'
import os, shutil, sys
from mutagen.easyid3 import EasyID3
os.makedirs(sys.argv[1])
for title, artist in [("Paper Lanterns", "Mira Vale"), ("ฝนกลางเดือนหก", "นวล"), ("Night Bus Home", "The Late Ferry"), ("Orchard Light", "Mira Vale"), ("ทุ่งข้าวหลังฝน", "นวล"), ("Slow Tide", "วงคลื่นใส")]:
    f = f"{sys.argv[1]}/{title}.mp3"
    shutil.copy("test/samples/เช้าริมทะเล.mp3", f)
    t = EasyID3(f)
    t["title"], t["artist"] = title, artist
    t.save()
W
adb shell 'cd /sdcard/Music && rm -f a.* v.* svtav1.mkv x265.mkv'
adb push "$RUNNER_TEMP/songs/." /sdcard/Music/
adb shell "content call --uri content://media --method scan_volume --arg external_primary" || true
sleep 5
adb shell cmd uimode night no
adb shell pm clear $P; adb shell cmd locale set-app-locales $P --locales th
adb shell pm grant $P android.permission.READ_MEDIA_AUDIO; adb shell pm grant $P android.permission.READ_MEDIA_VIDEO
SONG=$(id audio เช้า); FILM=$(id video เกาะ)
play() { adb shell am start -W -a android.intent.action.VIEW -t "$2" -d "content://media/external/$1" --grant-read-uri-permission -n $P/.MainActivity; }
adb shell am start -W -n $P/.MainActivity; sleep 6
tap 'แท็บที่ 3'; tap 'เรียบ'; tap 'ฟังเบาๆ'
# One thing over another, again and again: the page must follow what sounds.
for i in 1 2 3 4 5; do
  play video/media/$FILM video/x-matroska; sleep 3
  play audio/media/$SONG audio/mpeg; sleep 4; tap --see วงคลื่นใส
done
for look in light dark; do
  adb shell cmd uimode night $([ $look = dark ] && echo yes || echo no)
  play audio/media/$SONG audio/mpeg; shot web-song-$look 8
  tap --see วงคลื่นใส
  tap 'แท็บที่ 2'; shot web-library-$look 3
  tap 'แท็บที่ 3'; shot web-equalizer-$look 3
  play video/media/$FILM video/x-matroska; shot web-film-$look 10
done
# A song of the library shows on the Play page at once, and Android's back returns to the library.
adb shell cmd uimode night no
tap 'แท็บที่ 2'; tap 'Orchard Light'; sleep 4; shot 9-library-plays
adb shell dumpsys media_session | grep -A40 "package=$P" | grep -qE 'state=(PLAYING|3)' || fail "The library did not play"
# The screen cannot be read while the time moves.
adb shell input keyevent KEYCODE_MEDIA_PAUSE; sleep 2; tap --see สุ่มเล่น; tap --see 'Orchard Light'
adb shell input keyevent BACK; sleep 2; tap --see เรียงลำดับ; tap --see 'Night Bus Home'; shot 9-library-back; alive
# Where the app asks for new versions.
updates() {
  adb root; sleep 3; adb wait-for-device
  adb shell am force-stop $P
  adb shell "D=/data/data/$P/files; mkdir -p \$D/updates; echo '$1' > \$D/updates/state.json; chown -R \$(stat -c %u:%g \$D) \$D/updates; restorecon -R \$D"
  adb unroot; sleep 3; adb wait-for-device
}
# The app updates itself: "Later" at first, then "Install now" when it opens again.
cp test.apk IngUn-Media.apk
adb shell appops set $P REQUEST_INSTALL_PACKAGES allow
python3 tool/ci/releases.py 8123 IngUn-Media.apk & SERVER=$!
installed() { adb shell dumpsys package $P | grep -m1 lastUpdateTime; }
updates '{"source":"http://10.0.2.2:8123"}'; OLD=$(installed)
adb shell am start -W -n $P/.MainActivity; sleep 8
tap --see 'มีเวอร์ชันใหม่ 9.9.9'; tap --see 'อีกบรรทัดหนึ่ง'; shot 10-update-found
tap 'อัปเดตเลย'; shot 10-update-downloading 1
sleep 15; tap --see 'พร้อมติดตั้งแล้ว'; shot 10-update-ready
tap --last ภายหลัง
adb shell am force-stop $P; adb shell am start -W -n $P/.MainActivity; sleep 8
tap --see 'พร้อมติดตั้งแล้ว'; shot 10-update-asks-again
tap --last ติดตั้งทันที; shot 10-update-android 5
tap Update; sleep 15; shot 10-update-done
[ "$(installed)" != "$OLD" ]
tap Open; sleep 6; tap --see 9.9.9; shot 10-update-opened
kill $SERVER
adb logcat -d > shots/full-log.txt
grep 'Sound filters: .*bass treble dynaudnorm acompressor crossfeed pan' shots/full-log.txt || fail "The engine lacks sound filters"
! grep -E "FATAL EXCEPTION|EXCEPTION CAUGHT|Unhandled Exception" shots/full-log.txt
adb shell dumpsys meminfo $P | grep -E "TOTAL PSS" || true
echo "Used the app on Android $(adb shell getprop ro.build.version.release)"
