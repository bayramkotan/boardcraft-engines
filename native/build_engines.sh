#!/usr/bin/env bash
# Builds the engines BoardCraft Engines hosts in its releases: its own
# (native/bcengines: BoardCraft Mancala, BoardCraft Shatranj, BoardCraft
# Classics) and the open
# source ones from their unmodified official sources:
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
    # Fairy-Stockfish 14 asks clang for -fexperimental-new-pass-manager,
    # which the clang of new NDKs no longer knows (the new pass manager is
    # the only one now): the flag is dropped, the code is not touched.
    sed -i 's/-fexperimental-new-pass-manager//g' "$src/src/Makefile"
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

# ---------------------------------------------------------------------------
# BoardCraft's own engines, from this repository (native/bcengines, GPL-3):
# BoardCraft Mancala (mangala, kalah, oware) and BoardCraft Shatranj
# (shatranj, makruk, chaturanga) and BoardCraft Classics (morris,
# hnefatafl, alquerque, fanorona, fox and geese, konane, gomoku). Small C
# programs: built fresh every time, never taken
# from the cache, for all four platforms.
# ---------------------------------------------------------------------------
HERE="$(cd "$(dirname "$0")" && pwd)"
MINGW_CC="$(command -v x86_64-w64-mingw32-gcc-posix || command -v x86_64-w64-mingw32-gcc || true)"
build_own() { # engine source platform
  local engine="$1" src="$HERE/bcengines/$2.c" platform="$3" ext="" cc="" strip_cmd="strip"
  case "$platform" in
    android-arm64) cc="$NDK_BIN/aarch64-linux-android29-clang"; strip_cmd="$NDK_BIN/llvm-strip" ;;
    android-x64) cc="$NDK_BIN/x86_64-linux-android29-clang"; strip_cmd="$NDK_BIN/llvm-strip" ;;
    linux-x64) cc="gcc -static" ;;
    windows-x64) cc="$MINGW_CC -static"; ext=".exe"; strip_cmd="x86_64-w64-mingw32-strip" ;;
  esac
  local asset="$OUT/$engine-$platform$ext"
  rm -f "$asset"
  echo "::group::$engine $platform"
  # shellcheck disable=SC2086
  if [ -n "${cc%% *}" ] && command -v "${cc%% *}" >/dev/null &&
     $cc -O2 -std=gnu11 -pthread -o "$asset" "$src" -lm; then
    $strip_cmd "$asset" 2>/dev/null || true
    chmod 755 "$asset"
    SUMMARY+=("| $engine | $platform | $(du -h "$asset" | cut -f1) |")
  else
    rm -f "$asset"
    echo "::warning::$engine for $platform failed to build"
    SUMMARY+=("| $engine | $platform | failed |")
  fi
  echo "::endgroup::"
}
for own in "bc-mancala mancala" "bc-shatranj shatranj" "bc-classics classics"; do
  read -r engine src <<<"$own"
  for platform in android-arm64 android-x64 linux-x64 windows-x64; do
    build_own "$engine" "$src" "$platform"
  done
done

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

# ---------------------------------------------------------------------------
# More chess engines (v0.2.0), each with its own build: the recipe gives the
# source folder, the make arguments and the program the build leaves. Their
# networks are fetched by their own makefiles and built into the program.
# Linux x64 and Windows x64 (MinGW); a build that fails is skipped and the
# app hides it (builds.json).
# ---------------------------------------------------------------------------
declare -A SRC_REPO=(
  [rubichess]=Matthies/RubiChess
  [berserk]=jhonnold/berserk
  [ethereal]=AndyGrant/Ethereal
  [obsidian]=gab8192/Obsidian
  [stormphrax]=Ciekce/Stormphrax
  [koivisto]=Luecx/Koivisto
  [caissa]=Witek902/Caissa
)

# recipe <engine> <platform>: prints "<dir>|<make args>|<program glob>"
# MinGW on Linux finds only lower-case Windows headers; some engines write
# them as on Windows (Windows.h, AclAPI.h). Small forwarding headers.
WINSHIM="$WORK/winshim"
mkdir -p "$WINSHIM"
for h in Windows AclAPI WinBase; do
  echo "#include <$(echo "$h" | tr 'A-Z' 'a-z').h>" > "$WINSHIM/$h.h"
done

recipe() {
  local win=""
  [ "$2" = windows-x64 ] && win="CXX=x86_64-w64-mingw32-g++ CC=x86_64-w64-mingw32-gcc OS=Windows_NT"
  if [ "$2" = android-arm64 ]; then
    # Android (arm64, NDK clang, static C++ runtime). Not built for it:
    # Ethereal and Obsidian (their makefiles only know x86), Stormphrax
    # (its build runs a network permuter compiled for the target) and
    # Koivisto (its NEON code does not compile with clang).
    local cc="$NDK_BIN/aarch64-linux-android29-clang"
    case "$1" in
      rubichess)  echo "src|build ARCH=armv8 COMP=ndk EVALFILE=default CXX=$cc++ MYCC=$cc AR=$NDK_BIN/llvm-ar|RubiChess*" ;;
      berserk)    echo "src|build ARCH=arm64 ARM64=-march=armv8-a CC=$cc|berserk*" ;;
      caissa)     echo "src|neon EXE=caissa CC=$cc++ LIBS= 'FLAGS=-std=c++20 -O3 -flto -fno-rtti -fno-exceptions -fomit-frame-pointer -fno-math-errno -fno-trapping-math -w -static-libstdc++'|caissa*" ;;
    esac
    return
  fi
  if [ "$2" = windows-x64 ]; then
    case "$1" in
      # No PGO (the instrumented program cannot run here); zlib and the
      # embedded network built with the MinGW tools too; static.
      rubichess)  echo "src|build ARCH=x86-64-avx2 EVALFILE=default $win MYCC=x86_64-w64-mingw32-gcc AR=x86_64-w64-mingw32-ar EXTRALDFLAGS=-static|RubiChess*" ;;
      # Its makefile adds Linux linker flags from the build machine.
      berserk)    echo "src|build ARCH=avx2 CC=x86_64-w64-mingw32-gcc KERNEL=Windows 'LIBS=-pthread -lm -static -Wl,--stack,8388608'|berserk*" ;;
      ethereal)   echo "src|avx2-popcnt CC=x86_64-w64-mingw32-gcc EXT=.exe|Ethereal-avx2*" ;;
      obsidian)   echo ".|nopgo build=avx2 $win|Obsidian*" ;;
      # Clang only: clang for the MinGW target with lld; the network
      # permuter comes from the Linux build (same avx2-bmi2 layout).
      stormphrax) echo ".|avx2-bmi2 EXE=stormphrax OS=Windows_NT 'CC=clang --target=x86_64-w64-mingw32' 'CXX=clang++ --target=x86_64-w64-mingw32' 'LDFLAGS=-fuse-ld=lld -static'|stormphrax*" ;;
      koivisto)   echo "src_files|build DEBUG=0 NATIVE=0 PGO=0 LTO=1 STATIC=1 EXE=koivisto $win|koivisto*" ;;
      caissa)     echo "src|avx2 EXE=caissa $win|caissa*" ;;
    esac
    return
  fi
  case "$1" in
    rubichess)  echo "src|build ARCH=x86-64-avx2 EVALFILE=default|RubiChess*" ;;
    berserk)    echo "src|build ARCH=avx2 CC=clang|berserk*" ;;
    ethereal)   echo "src|avx2-popcnt CC=gcc|Ethereal-avx2*" ;;
    obsidian)   echo ".|nopgo build=avx2|Obsidian*" ;;
    stormphrax) echo ".|avx2-bmi2 EXE=stormphrax|stormphrax*" ;;
    koivisto)   echo "src_files|build DEBUG=0 NATIVE=0 PGO=0 LTO=1 STATIC=1 EXE=koivisto|koivisto*" ;;
    caissa)     echo "src|avx2 EXE=caissa|caissa*" ;;
  esac
}

build_more() { # engine platform
  local engine="$1" platform="$2" ext=""
  [ "$platform" = windows-x64 ] && ext=".exe"
  local asset="$OUT/$engine-$platform$ext"
  if [ -s "$asset" ]; then
    SUMMARY+=("| $engine | $platform | $(du -h "$asset" | cut -f1) (cache) |")
    return
  fi
  local src="$WORK/$engine-$platform"
  git clone -q --depth 1 "https://github.com/${SRC_REPO[$engine]}" "$src" || {
    SUMMARY+=("| $engine | $platform | download failed |")
    return
  }
  IFS='|' read -r dir args glob <<<"$(recipe "$engine" "$platform")"
  echo "::group::$engine $platform"
  local ok=no made=""
  local cpath="" path="$PATH"
  [ "$platform" = windows-x64 ] && cpath="$WINSHIM"
  [ "$platform" = android-arm64 ] && path="$NDK_BIN:$PATH"
  if [ "$engine" = rubichess ]; then
    # RubiChess embeds its network with "ld -r -b binary": the object has
    # to be made by the target's linker.
    local shim="$WORK/ldshim-$platform"
    mkdir -p "$shim"
    case "$platform" in
      android-arm64) printf '#!/bin/sh\nexec "%s/ld.lld" -m aarch64linux "$@"\n' "$NDK_BIN" > "$shim/ld" ;;
      windows-x64) printf '#!/bin/sh\nexec x86_64-w64-mingw32-ld "$@"\n' > "$shim/ld" ;;
      *) printf '#!/bin/sh\nexec /usr/bin/ld "$@"\n' > "$shim/ld" ;;
    esac
    chmod 755 "$shim/ld"
    path="$shim:$path"
  fi
  if [ "$engine" = stormphrax ] && [ "$platform" = windows-x64 ] &&
     [ -x "$WORK/stormphrax-linux-x64/tmp/permute-avx2-bmi2" ]; then
    mkdir -p "$src/tmp"
    cp "$WORK/stormphrax-linux-x64/tmp/permute-avx2-bmi2" "$src/tmp/"
    touch "$src/tmp/permute-avx2-bmi2"
  fi
  # The recipe may quote arguments with spaces, so it goes through eval.
  if (cd "$src/$dir" && eval "PATH=\"\$path\" CPATH=\"\$cpath\" make -j$JOBS $args"); then
    for f in $(cd "$src/$dir" && ls -t $glob 2>/dev/null); do
      case "$f" in *.o|*.d|*.h|*.cpp|*.c|*.nnue|*.bin|*.net|*.nn) continue ;; esac
      [ -f "$src/$dir/$f" ] && { made="$src/$dir/$f"; break; }
    done
  fi
  if [ -n "$made" ]; then
    cp "$made" "$asset"
    case "$platform" in
      android-*) "$NDK_BIN/llvm-strip" "$asset" 2>/dev/null || true ;;
      windows-*) x86_64-w64-mingw32-strip "$asset" 2>/dev/null || true ;;
      *) strip "$asset" 2>/dev/null || true ;;
    esac
    chmod 755 "$asset"
    git -C "$src" log -1 --format="$engine %H %ci" >> "$OUT/sources.txt"
    ok=yes
  fi
  echo "::endgroup::"
  if [ "$ok" = yes ]; then
    SUMMARY+=("| $engine | $platform | $(du -h "$asset" | cut -f1) |")
  else
    echo "::warning::$engine for $platform failed to build"
    SUMMARY+=("| $engine | $platform | failed |")
  fi
}

for engine in rubichess berserk ethereal obsidian stormphrax koivisto caissa; do
  build_more "$engine" linux-x64
  if [ -d "$NDK_BIN" ] && [ -n "$(recipe "$engine" android-arm64)" ]; then
    build_more "$engine" android-arm64
  fi
  if command -v x86_64-w64-mingw32-g++ >/dev/null; then
    build_more "$engine" windows-x64
  fi
done

# Leela Chess Zero (Linux, CPU with BLAS, its own build.sh) and the Maia networks (human-like
# play at 1100 to 1900, CSSLab/maia-chess, GPL-3) it plays with.
if [ ! -s "$OUT/lc0-linux-x64" ]; then
  echo "::group::lc0 linux-x64"
  if git clone -q --depth 1 --recurse-submodules https://github.com/LeelaChessZero/lc0 "$WORK/lc0" &&
     (cd "$WORK/lc0" && ./build.sh release); then
    cp "$WORK/lc0/build/release/lc0" "$OUT/lc0-linux-x64" && strip "$OUT/lc0-linux-x64" || true
    git -C "$WORK/lc0" log -1 --format="lc0 %H %ci" >> "$OUT/sources.txt"
  fi
  echo "::endgroup::"
fi
if [ -s "$OUT/lc0-linux-x64" ]; then
  SUMMARY+=("| lc0 | linux-x64 | $(du -h "$OUT/lc0-linux-x64" | cut -f1) |")
else
  SUMMARY+=("| lc0 | linux-x64 | failed |")
fi
# KataGo (go, MIT): Linux x64, CPU with Eigen; the small g170 b6 network
# from its own repository and its example GTP settings.
if [ ! -s "$OUT/katago-linux-x64" ]; then
  echo "::group::katago linux-x64"
  if git clone -q --depth 1 https://github.com/lightvector/KataGo "$WORK/katago" &&
     (cd "$WORK/katago/cpp" && cmake . -DUSE_BACKEND=EIGEN -DNO_GIT_REVISION=1 -DNO_LIBZIP=1 \
        -DCMAKE_BUILD_TYPE=Release && make -j"$JOBS" katago); then
    cp "$WORK/katago/cpp/katago" "$OUT/katago-linux-x64" && strip "$OUT/katago-linux-x64" || true
    cp "$WORK/katago/cpp/tests/models/g170-b6c96-s175395328-d26788732.bin.gz" "$OUT/katago-b6.bin.gz" || true
    cp "$WORK/katago/cpp/configs/gtp_example.cfg" "$OUT/katago-gtp.cfg" || true
    git -C "$WORK/katago" log -1 --format="katago %H %ci" >> "$OUT/sources.txt"
  fi
  echo "::endgroup::"
fi
[ -s "$OUT/katago-linux-x64" ] && SUMMARY+=("| katago | linux-x64 | $(du -h "$OUT/katago-linux-x64" | cut -f1) |") ||
  SUMMARY+=("| katago | linux-x64 | failed |")

# GNU Go 3.8 (go, GPL-3): Linux x64 from the GNU release.
if [ ! -s "$OUT/gnugo-linux-x64" ]; then
  echo "::group::gnugo linux-x64"
  if curl -fsSL -o "$WORK/gnugo.tar.gz" https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz &&
     tar -C "$WORK" -xzf "$WORK/gnugo.tar.gz" &&
     (cd "$WORK/gnugo-3.8" && CFLAGS="-O2 -fcommon" ./configure --without-readline >/dev/null && make -j"$JOBS"); then
    cp "$WORK/gnugo-3.8/interface/gnugo" "$OUT/gnugo-linux-x64" && strip "$OUT/gnugo-linux-x64" || true
    echo "gnugo 3.8 https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz" >> "$OUT/sources.txt"
  fi
  echo "::endgroup::"
fi
[ -s "$OUT/gnugo-linux-x64" ] && SUMMARY+=("| gnugo | linux-x64 | $(du -h "$OUT/gnugo-linux-x64" | cut -f1) |") ||
  SUMMARY+=("| gnugo | linux-x64 | failed |")

# The small T1 network Lc0 comes with (distilled 256x10, good on a CPU).
if [ ! -s "$OUT/t1-256x10.pb.gz" ]; then
  curl -fsSL -o "$OUT/t1-256x10.pb.gz" \
    https://storage.lczero.org/files/networks-contrib/t1-256x10-distilled-swa-2432500.pb.gz ||
    rm -f "$OUT/t1-256x10.pb.gz"
fi
[ -s "$OUT/t1-256x10.pb.gz" ] && SUMMARY+=("| lc0 network (T1 256x10) | all | $(du -h "$OUT/t1-256x10.pb.gz" | cut -f1) |") ||
  SUMMARY+=("| lc0 network (T1 256x10) | all | download failed |")
if [ ! -s "$OUT/maia-1500.pb.gz" ]; then
  git clone -q --depth 1 https://github.com/CSSLab/maia-chess "$WORK/maia" &&
    cp "$WORK"/maia/maia_weights/maia-*.pb.gz "$OUT/" || true
fi
ls "$OUT"/maia-*.pb.gz >/dev/null 2>&1 && SUMMARY+=("| maia networks | all | $(ls "$OUT"/maia-*.pb.gz | wc -l) files |")

[ -s "$OUT/pikafish.nnue" ] && SUMMARY+=("| pikafish.nnue | all | $(du -h "$OUT/pikafish.nnue" | cut -f1) |")
[ -s "$OUT/pikafish.commit" ] && SUMMARY+=("| pikafish source | commit | $(cut -c1-12 "$OUT/pikafish.commit") |")

# The files this release really has: the app hides engines that did not
# build for a platform.
(cd "$OUT" && ls -1 | grep -v -e '^builds.json$' | python3 -c 'import json,sys; print(json.dumps({"files": [l.strip() for l in sys.stdin if l.strip()]}, indent=1))' > builds.json)

{
  echo "### Engines"
  echo
  echo "| Engine | Platform | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
