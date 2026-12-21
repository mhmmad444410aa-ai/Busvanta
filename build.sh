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
if [[ "${2:-debug}" == release ]]; then
    : "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?Missing private keystore path}"
    : "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?Missing signing password}"
    export GODOT_ANDROID_KEYSTORE_RELEASE_USER=busvanta
    "$engine" --headless --export-release Android "$out"
    cert="$(apksigner verify --print-certs "$out")"
    grep -Fx 'Signer #1 certificate SHA-256 digest: b21afb75e55978df12c413712ff28c9b67d76e447c69113b66e243c3bb818204' <<< "$cert"
    manifest="$(aapt dump badging "$out")"
    grep -F "package: name='com.mhmmad.busvanta'" <<< "$manifest"
    if grep -q 'application-debuggable' <<< "$manifest"; then exit 1; fi
elif [[ "${2:-debug}" == debug ]]; then
    "$engine" --headless --export-debug Android "$out"
else
    echo 'Expected debug or release' >&2
    exit 2
fi
apksigner verify --verbose "$out"
zipalign -c -P 16 4 "$out"
aapt dump badging "$out" | grep -E "^package:|sdkVersion|targetSdkVersion|native-code|uses-permission"
python3 verify.py "$out" > "$out.report.json"
