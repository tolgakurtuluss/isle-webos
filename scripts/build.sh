#!/bin/bash
# Builds isle-portable (LEGO Island) for LG webOS TVs and packages it as an .ipk.
# No game data is built in or downloaded: players bring their own LEGO Island disc.
#
# Usage: scripts/build.sh            (work dir: ./work, output: ./dist)
# Needs: git, curl, cmake >= 3.25, ninja, python3, node + npm (for ares-package).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$ROOT/work}
DIST=${DIST:-$ROOT/dist}
JOBS=${JOBS:-$(nproc)}

# ---- pinned versions ------------------------------------------------------
ISLE_REPO=https://github.com/isledecomp/isle-portable.git
ISLE_REF=76c622a5b4313fda0e97778173f8de610eaba5ff          # master, 2026-12-27
SDL3_REPO=https://github.com/webosbrew/SDL-webOS.git
SDL3_REF=998d4919e0127a120e1c3dac3df4deec85e4e139          # branch webOS-3.4.x (SDL 3.4.16)
SDK_TAG=webos-b17b4cc                                      # same NDK SDL-webOS's own CI uses
SDK_URL=https://github.com/openlgtv/buildroot-nc4/releases/download/$SDK_TAG/arm-webos-linux-gnueabi_sdk-buildroot.tar.gz
ARES_CLI=@webos-tools/cli@3.2.6
# community gamepad list (mdqinc/SDL_GameControllerDB), packed next to the program
GCDB_REV=ad9777100860e892d4970b7061e0efddd08f9f8a
GCDB_SHA256=c1f20cc2d80da42dcd056aaa95b4f1f1faa40eee7bb1bc8584b9633919b913b8
GCDB_LICENSE_SHA256=97f35b302b361680ec1e891e95d2d52097bb95abff361434916d99dc1305f127
# ---------------------------------------------------------------------------

mkdir -p "$WORK" "$DIST"
fetch() { # repo ref dir
  if [ ! -d "$3/.git" ]; then
    git init -q "$3"
    git -C "$3" remote add origin "$1"
  fi
  git -C "$3" fetch -q --depth 1 origin "$2"
  git -C "$3" checkout -q -f FETCH_HEAD
  git -C "$3" clean -fdq
}

echo "==> webOS NDK ($SDK_TAG)"
SDK=$WORK/arm-webos-linux-gnueabi_sdk-buildroot
if [ ! -x "$SDK/bin/arm-webos-linux-gnueabi-gcc" ]; then
  curl -fL -o "$WORK/sdk.tar.gz" "$SDK_URL"
  tar xzf "$WORK/sdk.tar.gz" -C "$WORK"
  rm -f "$WORK/sdk.tar.gz"
  "$SDK/relocate-sdk.sh"
fi
TC=$SDK/share/buildroot/toolchainfile.cmake

echo "==> gamepad list (SDL_GameControllerDB $GCDB_REV)"
mkdir -p "$WORK/gamecontrollerdb"
for f in gamecontrollerdb.txt:$GCDB_SHA256 LICENSE:$GCDB_LICENSE_SHA256; do
  name=${f%%:*}; sum=${f##*:}
  if ! echo "$sum  $WORK/gamecontrollerdb/$name" | sha256sum -c --status - 2>/dev/null; then
    curl -fsSL -o "$WORK/gamecontrollerdb/$name" "https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/$GCDB_REV/$name"
    echo "$sum  $WORK/gamecontrollerdb/$name" | sha256sum -c -
  fi
done

echo "==> SDL3 for webOS"
fetch "$SDL3_REPO" "$SDL3_REF" "$WORK/sdl3-webos"

echo "==> isle-portable + webOS patch"
fetch "$ISLE_REPO" "$ISLE_REF" "$WORK/isle-portable"
git -C "$WORK/isle-portable" apply "$ROOT/patches/isle-webos.patch"

echo "==> build"
cmake -S "$WORK/isle-portable" -B "$WORK/build-isle" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TC" \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo -DFETCHCONTENT_SOURCE_DIR_SDL3="$WORK/sdl3-webos" -DWEBOS=ON \
  -DSDL_TESTS=OFF -DSDL_OFFSCREEN=OFF -DSDL_DISKAUDIO=OFF -DSDL_KMSDRM=OFF -DSDL_STATIC=OFF -DSDL_SHARED=ON \
  -DSDL_VENDOR_INFO="webOS Backport" -DSDL_WEBOS_HAVE_LIBHELPER=ON \
  -DISLE_USE_LWS=OFF -DISLE_BUILD_CONFIG=OFF -DBUILD_SHARED_LIBS=OFF -DCMAKE_INSTALL_PREFIX="$WORK/stage"
cmake --build "$WORK/build-isle" -j"$JOBS"
cmake --install "$WORK/build-isle"

echo "==> ares-package"
ARES=$WORK/ares/node_modules/.bin/ares-package
if [ ! -x "$ARES" ]; then
  mkdir -p "$WORK/ares"
  (cd "$WORK/ares" && npm init -y >/dev/null && npm i --silent "$ARES_CLI" >/dev/null)
fi

WORK="$WORK" DIST="$DIST" ARES="$ARES" SDK="$SDK" "$ROOT/scripts/make-ipk.sh"
