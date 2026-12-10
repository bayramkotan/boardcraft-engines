#!/usr/bin/env bash
# Builds the GPL-3 engines shipped with BoardCraft Mobile for Android from
# their unmodified upstream releases:
#   Stockfish 19            https://github.com/official-stockfish/Stockfish (tag sf_19)
#   Fairy-Stockfish 14      https://github.com/fairy-stockfish/Fairy-Stockfish (tag fairy_sf_14)
# They run as separate programs (UCI / USI over stdin and stdout) and are
# never linked into the app. Each binary is packed as lib<name>.so so that
# Android extracts it next to the app's native libraries, where it may be
# executed. The exact commands below are the "scripts used to control
# compilation" the GPL asks for; they are also listed on the licence page.
#
# Usage: native/build_engines.sh <output dir>   (needs the Android NDK)
# Output: <output dir>/<abi>/libstockfish.so, libfairy.so
# A failing engine is reported and skipped; the script itself never fails,
# so the APK is still built without it.

set -u
OUT="$(mkdir -p "${1:-native/engines/out}" && cd "${1:-native/engines/out}" && pwd)"
NDK="${ANDROID_NDK_LATEST_HOME:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}"
if [ -z "$NDK" ] || [ ! -d "$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin" ]; then
  echo "::warning::Android NDK not found; no engines built"
  exit 0
fi
export PATH="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH"
JOBS="$(nproc 2>/dev/null || echo 2)"
WORK="$(mktemp -d)"
SUMMARY=()

fetch() { # repo tag dir
  [ -d "$WORK/$3" ] || git clone -q --depth 1 --branch "$2" "https://github.com/$1" "$WORK/$3"
}

build() { # name abi repo tag dir binary make-args...
  local name="$1" abi="$2" repo="$3" tag="$4" dir="$5" bin="$6"
  shift 6
  if [ -s "$OUT/$abi/lib$name.so" ]; then
    SUMMARY+=("| $name | $abi | $(du -h "$OUT/$abi/lib$name.so" | cut -f1) (cache) |")
    return
  fi
  fetch "$repo" "$tag" "$dir" || {
    SUMMARY+=("| $name | $abi | download failed |")
    return
  }
  echo "::group::$name $abi"
  local ok=no
  (
    cd "$WORK/$dir/src" &&
      make clean >/dev/null 2>&1
    make -j"$JOBS" build "$@" COMP=ndk
  ) && [ -f "$WORK/$dir/src/$bin" ] && {
    mkdir -p "$OUT/$abi"
    cp "$WORK/$dir/src/$bin" "$OUT/$abi/lib$name.so"
    llvm-strip "$OUT/$abi/lib$name.so" 2>/dev/null || true
    chmod 755 "$OUT/$abi/lib$name.so"
    ok=yes
  }
  echo "::endgroup::"
  if [ "$ok" = yes ]; then
    SUMMARY+=("| $name | $abi | $(du -h "$OUT/$abi/lib$name.so" | cut -f1) |")
  else
    echo "::warning::$name for $abi failed to build"
    SUMMARY+=("| $name | $abi | failed |")
  fi
}

SF=(official-stockfish/Stockfish sf_19 stockfish stockfish)
FSF=(fairy-stockfish/Fairy-Stockfish fairy_sf_14 fairy stockfish)
build stockfish arm64-v8a "${SF[@]}" ARCH=armv8
build stockfish x86_64 "${SF[@]}" ARCH=x86-64-sse41-popcnt
build fairy arm64-v8a "${FSF[@]}" ARCH=armv8 largeboards=yes
build fairy x86_64 "${FSF[@]}" ARCH=x86-64-sse41-popcnt largeboards=yes \
  COMPCXX=x86_64-linux-android29-clang++

{
  echo "### Bundled engines"
  echo
  echo "| Engine | ABI | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
