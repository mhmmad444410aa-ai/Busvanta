#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
engine="${G:-godot}"
out="${1:-/tmp/Busvanta-debug.apk}"
"$engine" --version | grep '^4.5.1.stable'
"$engine" --headless --editor --import
"$engine" --headless --script validate.gd
"$engine" --headless --script motion_check.gd
"$engine" --headless --script clearance.gd
log="$(mktemp)"
BUSVANTA_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 180 "$engine" --headless -- auto 2>&1 | tee "$log"
grep -q "Gameplay and menus passed" "$log"
if grep -Eq "SCRIPT ERROR|ERROR:|Overflow " "$log"; then exit 1; fi
"$engine" --headless --export-debug Android "$out"
apksigner verify --verbose "$out"
zipalign -c -P 16 4 "$out"
aapt dump badging "$out" | grep -E "^package:|sdkVersion|targetSdkVersion|native-code|uses-permission"
python3 verify.py "$out" > "$out.report.json"
