#!/bin/bash
# Builds the setup screen for the simulator, checks a real download, takes screenshots.
set -euo pipefail
SRC="$1"; HERE="$(cd "$(dirname "$0")" && pwd)"; OUT="$PWD/shots"; APP="$PWD/Setup.app"; ID=com.example.gxsetup
mkdir -p "$OUT" "$APP"
FLAGS=(-std=c++20 -Wall -Wextra -Wno-unused-parameter -I"$SRC")
LIBS=(-framework UIKit -framework Foundation -framework QuartzCore -framework UniformTypeIdentifiers -lz)
xcrun -sdk iphoneos clang++ -target arm64-apple-ios16.0 "${FLAGS[@]}" -x objective-c++ -fobjc-arc -fsyntax-only "$SRC/GXSetup.mm"
xcrun -sdk iphonesimulator clang++ -target arm64-apple-ios16.0-simulator "${FLAGS[@]}" -fobjc-arc \
  "$SRC/GXSetup.mm" "$SRC/GXDataInstaller.cpp" "$HERE/harness.mm" "${LIBS[@]}" -o "$APP/Setup"
cp "$HERE/Info.plist" "$APP/"; codesign -f -s - "$APP"
UDID=$(xcrun simctl list devices available -j | python3 -c "
import json,sys
d=[x for k,v in json.load(sys.stdin)['devices'].items() if 'iOS' in k for x in v if x['name'].startswith('iPhone')]
print(([x for x in d if 'Pro' in x['name']] or d)[-1]['udid'])")
xcrun simctl boot "$UDID"; xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl install "$UDID" "$APP"
shot() { xcrun simctl io "$UDID" screenshot "$OUT/$1.png" >/dev/null 2>&1
  local w h; w=$(sips -g pixelWidth "$OUT/$1.png" | awk 'END{print $2}'); h=$(sips -g pixelHeight "$OUT/$1.png" | awk 'END{print $2}')
  if ((w < h)); then sips -r 270 "$OUT/$1.png" >/dev/null; fi; }
launch() { xcrun simctl terminate "$UDID" $ID 2>/dev/null || true
  xcrun simctl launch --stderr="$OUT/$1.log" "$UDID" $ID -GXSetupLanguage "$2" >/dev/null; }
wait_for() { for _ in $(seq 60); do grep -q "$2" "$OUT/$1.log" && return 0; sleep 1; done; echo "TIMEOUT $1: $2"; tail -5 "$OUT/$1.log"; return 1; }
FAIL=0
for i in 0 1 2; do launch "first-$i" $i; sleep 6; shot "1-first-$i"; done
grep -h "hook=" "$OUT/first-0.log"; grep -q "hook=1" "$OUT/first-0.log" || FAIL=1
SIMCTL_CHILD_GX_URL="https://example.com/" launch web 0; wait_for web "ZIP fayl emas" || FAIL=1; sleep 1; shot 2-not-zip
SIMCTL_CHILD_GX_PAUSE=1 SIMCTL_CHILD_GX_URL="$GX_BIG_URL" launch pause 0; sleep 9; shot 3-downloading
sleep 7; shot 4-paused; sleep 8; shot 5-resumed
grep -q "state=2" "$OUT/pause.log" || { echo "pause failed"; FAIL=1; }
grep -E "state=1" "$OUT/pause.log" | tail -1; awk '/state=2/{p=1} p&&/state=1/{r=1} END{exit !r}' "$OUT/pause.log" || { echo "resume failed"; FAIL=1; }
xcrun simctl uninstall "$UDID" $ID; xcrun simctl install "$UDID" "$APP"
SIMCTL_CHILD_GX_URL="$GX_TEST_URL" launch ok 0
DATA="$(xcrun simctl get_app_container "$UDID" $ID data)/Documents/GameData"
for _ in $(seq 60); do [ -f "$DATA/INIZH.big" ] && [ -f "$DATA/ZH_Generals/INI.big" ] && break; sleep 1; done
sleep 4; shot 6-ready; ls -lR "$DATA" || true
rm -rf ref; mkdir ref; unzip -q "$HERE/test-data.zip" -d ref
cmp "ref/Zero Hour/INIZH.big" "$DATA/INIZH.big" && cmp "ref/Zero Hour/ZH_Generals/INI.big" "$DATA/ZH_Generals/INI.big" && echo "DOWNLOAD+INSTALL OK" || FAIL=1
echo "FAIL=$FAIL"; exit $FAIL
