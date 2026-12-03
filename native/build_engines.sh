#!/usr/bin/env bash
# Builds the open source engines BoardCraft Engines hosts in its releases,
# from their unmodified official sources:
#   Stockfish 19        official-stockfish/Stockfish        tag sf_19
#   Fairy-Stockfish 14  fairy-stockfish/Fairy-Stockfish     tag fairy_sf_14 (largeboards)
#   Pikafish            official-pikafish/Pikafish          master at build time, with
#                       the network its own `make net` fetches (master-net):
#                       release tags and the moving master-net do not always
#                       match, so both come from the same moment; the commit
#                       is written to the run summary and to pikafish.commit
# for android-arm64 and android-x64 (Android NDK), linux-x64 (gcc) and
# windows-x64 (MinGW-w64 cross compiler). The release asset names are the
# ones in catalog.json: <engine>-<platform>[.exe], plus pikafish.nnue.
#
# Usage: native/build_engines.sh <output dir>
# A failing build is reported and skipped; the script never fails, so the
# release still comes out with the engines that built.

set -u
OUT="$(mkdir -p "${1:-out}" && cd "${1:-out}" && pwd)"
NDK="${ANDROID_NDK_LATEST_HOME:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}"
NDK_BIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
JOBS="$(nproc 2>/dev/null || echo 2)"
WORK="$(mktemp -d)"
SUMMARY=()

declare -A REPO=(
  [stockfish]=official-stockfish/Stockfish
  [fairy-stockfish]=fairy-stockfish/Fairy-Stockfish
  [pikafish]=official-pikafish/Pikafish
)
declare -A TAG=(
  [stockfish]=sf_19
  [fairy-stockfish]=fairy_sf_14
  [pikafish]=""
)
declare -A BIN=(
  [stockfish]=stockfish
  [fairy-stockfish]=stockfish
  [pikafish]=pikafish
)
declare -A EXTRA=(
  [stockfish]=""
  [fairy-stockfish]="largeboards=yes"
  [pikafish]=""
)

build() { # engine platform make-args...
  local engine="$1" platform="$2"
  shift 2
  local ext=""
  [ "${platform%%-*}" = windows ] && ext=".exe"
  local asset="$OUT/$engine-$platform$ext"
  if [ -s "$asset" ]; then
    SUMMARY+=("| $engine | $platform | $(du -h "$asset" | cut -f1) (cache) |")
    return
  fi
  local src="$WORK/$engine"
  if [ ! -d "$src" ]; then
    local branch=()
    [ -n "${TAG[$engine]}" ] && branch=(--branch "${TAG[$engine]}")
    git clone -q --depth 1 "${branch[@]}" "https://github.com/${REPO[$engine]}" "$src" || {
      SUMMARY+=("| $engine | $platform | download failed |")
      return
    }
  fi
  echo "::group::$engine $platform"
  local ok=no
  (
    cd "$src/src" || exit 1
    make clean >/dev/null 2>&1
    # shellcheck disable=SC2086
    make -j"$JOBS" build "$@" ${EXTRA[$engine]}
  ) && {
    local made="$src/src/${BIN[$engine]}"
    [ -f "$made.exe" ] && made="$made.exe"
    if [ -f "$made" ]; then
      cp "$made" "$asset"
      case "$platform" in
        android-*) "$NDK_BIN/llvm-strip" "$asset" 2>/dev/null || true ;;
        windows-*) x86_64-w64-mingw32-strip "$asset" 2>/dev/null || true ;;
        *) strip "$asset" 2>/dev/null || true ;;
      esac
      chmod 755 "$asset"
      ok=yes
    fi
  }
  # Pikafish keeps its network beside the program, not inside it.
  if [ "$engine" = pikafish ] && [ -f "$src/src/pikafish.nnue" ] && [ ! -s "$OUT/pikafish.nnue" ]; then
    cp "$src/src/pikafish.nnue" "$OUT/pikafish.nnue"
    git -C "$src" log -1 --format='%H %ci' > "$OUT/pikafish.commit"
  fi
  echo "::endgroup::"
  if [ "$ok" = yes ]; then
    SUMMARY+=("| $engine | $platform | $(du -h "$asset" | cut -f1) |")
  else
    echo "::warning::$engine for $platform failed to build"
    SUMMARY+=("| $engine | $platform | failed |")
  fi
}

for engine in stockfish fairy-stockfish pikafish; do
  if [ -d "$NDK_BIN" ]; then
    PATH="$NDK_BIN:$PATH" build "$engine" android-arm64 ARCH=armv8 COMP=ndk
    PATH="$NDK_BIN:$PATH" build "$engine" android-x64 ARCH=x86-64-sse41-popcnt COMP=ndk \
      COMPCXX=x86_64-linux-android29-clang++
  else
    SUMMARY+=("| $engine | android | no NDK |")
  fi
  build "$engine" linux-x64 ARCH=x86-64-avx2 COMP=gcc
  if command -v x86_64-w64-mingw32-g++ >/dev/null; then
    build "$engine" windows-x64 ARCH=x86-64-avx2 COMP=mingw
  else
    SUMMARY+=("| $engine | windows-x64 | no MinGW |")
  fi
done
[ -s "$OUT/pikafish.nnue" ] && SUMMARY+=("| pikafish.nnue | all | $(du -h "$OUT/pikafish.nnue" | cut -f1) |")
[ -s "$OUT/pikafish.commit" ] && SUMMARY+=("| pikafish source | commit | $(cut -c1-12 "$OUT/pikafish.commit") |")

{
  echo "### Engines"
  echo
  echo "| Engine | Platform | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
