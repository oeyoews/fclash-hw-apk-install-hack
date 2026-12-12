#!/usr/bin/env bash
# 将 FlClash APK 的安装包名从 com.follow.clash 改为 com.oeyoews.netk（等长替换，避免重链资源）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC_APK="${1:-$ROOT/FlClash-0.9.5-android-armv7.apk}"
WORK="$ROOT/apk_nores"
OUT="$ROOT/FlClash-0.9.5-armv7-com.oeyoews.netk.apk"

OLD_PKG='com.follow.clash'
NEW_PKG='com.oeyoews.netk'

rm -rf "$WORK"
mise exec java@21 -- java -jar "$ROOT/tools/apktool.jar" d -r -f -o "$WORK" "$SRC_APK"

python3 <<PY
from pathlib import Path
OLD_PKG = '$OLD_PKG'
NEW_PKG = '$NEW_PKG'
manifest_path = Path('$WORK/AndroidManifest.xml')
buf = bytearray(manifest_path.read_bytes())
replacements = [
    OLD_PKG,
    f'{OLD_PKG}.permission.RECEIVE_BROADCASTS',
    f'{OLD_PKG}.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
    f'{OLD_PKG}.files',
    f'{OLD_PKG}.flutter.image_provider',
    f'{OLD_PKG}.mlkitinitprovider',
    f'{OLD_PKG}.androidx-startup',
]

def utf16le(s):
    return s.encode('utf-16-le')

def replace_exact(buf, old, new):
    ob, nb = utf16le(old), utf16le(new)
    i = 0
    while True:
        idx = buf.find(ob, i)
        if idx == -1:
            return
        end = idx + len(ob)
        if end + 2 <= len(buf) and int.from_bytes(buf[end:end+2], 'little') == ord('.'):
            i = idx + 2
            continue
        buf[idx:end] = nb
        i = end

for old in replacements:
    replace_exact(buf, old, old.replace(OLD_PKG, NEW_PKG))
manifest_path.write_bytes(buf)
PY

UNSIGNED="$ROOT/FlClash-repack-unsigned.apk"
mise exec java@21 -- java -jar "$ROOT/tools/apktool.jar" b "$WORK" -o "$UNSIGNED"
mise exec java@21 -- java -jar "$ROOT/tools/uber-apk-signer.jar" --apks "$UNSIGNED" \
  --ks "$ROOT/tools/release.keystore" --ksPass android --ksAlias release --ksKeyPass android \
  --allowResign --overwrite
cp "$UNSIGNED" "$OUT"
echo "输出: $OUT (package=$NEW_PKG)"