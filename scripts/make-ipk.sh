#!/bin/bash
# Packs the built game as an .ipk. Nothing from the LEGO Island disc goes in.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
: "${WORK:?}" "${DIST:?}" "${ARES:?}" "${SDK:?}"
APPID=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["id"])' "$ROOT/webos/appinfo.json")
VER=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["version"])' "$ROOT/webos/appinfo.json")
STAGE=$(mktemp -d); trap 'rm -rf "$STAGE"' EXIT
A=$STAGE/$APPID; mkdir -p "$A/lib" "$A/licenses"
"$SDK/bin/arm-webos-linux-gnueabi-strip" -o "$A/isle" "$WORK/stage/bin/isle"; chmod 755 "$A/isle"
"$SDK/bin/arm-webos-linux-gnueabi-strip" -o "$A/lib/libSDL3.so.0" "$(readlink -f "$WORK/stage/lib/libSDL3.so.0")"
chmod 755 "$A/lib/libSDL3.so.0"
cp "$WORK/gamecontrollerdb/gamecontrollerdb.txt" "$A/gamecontrollerdb.txt"
cp "$ROOT/webos/appinfo.json" "$ROOT/webos/icon.png" "$ROOT/webos/largeIcon.png" "$ROOT/webos/README-TV.txt" "$A/"
L=$A/licenses; D=$WORK/build-isle
cp "$WORK/isle-portable/LICENSE" "$L/LICENSE-isle-portable-LGPL-3.0.txt"
cp "$D/3rdparty/libweaver-src/LICENSE" "$L/LICENSE-libweaver-GPL-3.0.txt"
cp "$WORK/sdl3-webos/LICENSE.txt" "$L/LICENSE-SDL3.txt"
cp "$D/_deps/iniparser-src/LICENSE" "$L/LICENSE-iniparser.txt"
cp "$D/_deps/miniaudio-src/LICENSE" "$L/LICENSE-miniaudio.txt"
cp "$D/_deps/libsmacker-src/COPYING" "$L/LICENSE-libsmacker-LGPL-2.1.txt"
cp "$WORK/gamecontrollerdb/LICENSE" "$L/LICENSE-SDL_GameControllerDB.txt"
for f in "$L"/*; do [ -s "$f" ] || { echo "empty $f"; exit 1; }; done
if find "$A" -iname '*.si' -o -iname '*.wdb' -o -iname '*.dta' -o -iname '*.iso' | grep -q .; then
  echo "ERROR: game data in package" >&2; exit 1; fi
mkdir -p "$DIST"; rm -f "$DIST/${APPID}_${VER}_arm.ipk"
"$ARES" --no-minify -o "$DIST" "$A"
ls -la "$DIST"
