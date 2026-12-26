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
# hnefatafl, alquerque, fanorona, fox and geese, konane, gomoku) and
# BoardCraft Draughts (Turkish, checkers, international). Small C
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
     $cc -O3 -std=gnu11 -pthread -o "$asset" "$src" -lm; then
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
for own in "bc-mancala mancala" "bc-shatranj shatranj" "bc-classics classics" "bc-draughts draughts"; do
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

# Engines built from a release tag instead of the newest code: RubiChess's
# development code (after its 20240817 release) did not answer "go" in
# BoardCraft; the release is the version the rating lists know.
declare -A SRC_TAG=(
  [rubichess]=20240817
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
    # Android (arm64, NDK clang, static C++ runtime). Obsidian and Koivisto,
    # written with SSE only, come from build_cross.sh. Ethereal is the
    # classical (non-NNUE) build like on Linux; Stormphrax uses plain NEON
    # (armv8-a, no dot product) so it runs on every arm64 phone; its
    # network needs no permutation for that layout (see build_more).
    local cc="$NDK_BIN/aarch64-linux-android29-clang"
    case "$1" in
      rubichess)  echo "src|build ARCH=armv8 COMP=ndk EVALFILE=default CXX=$cc++ MYCC=$cc AR=$NDK_BIN/llvm-ar|RubiChess*" ;;
      berserk)    echo "src|build ARCH=arm64 ARM64=-march=armv8-a CC=$cc|berserk*" ;;
      caissa)     echo "src|neon EXE=caissa CC=$cc++ LIBS= 'FLAGS=-std=c++20 -O3 -flto -fno-rtti -fno-exceptions -fomit-frame-pointer -fno-math-errno -fno-trapping-math -w -static-libstdc++'|caissa*" ;;
      ethereal)   echo "src|basic CC=$cc EXE=ethereal 'CFLAGS=-O3 -std=gnu11 -DNDEBUG -DUSE_NNUE=0' 'LIBS=-pthread -lm'|ethereal*" ;;
      stormphrax) echo ".|-f build.mk TYPE=native IS_CALLED_FROM_MAKEFILE=yea EXE=stormphrax CC=$cc CXX=$cc++ 'FLAGS_NATIVE=-DSP_NATIVE -march=armv8-a -DSP_DISABLE_NEON_DOTPROD' LDFLAGS=-static-libstdc++ \"VERSION=\$(cat version.txt)\" \"EVALFILE=\$(cat network.txt).nnue\" -o tmp/permute-native|stormphrax*" ;;
    esac
    return
  fi
  if [ "$2" = android-x64 ]; then
    # Android x64 (emulators and Chromebooks): SSE4.1 and POPCNT.
    local cc="$NDK_BIN/x86_64-linux-android29-clang"
    case "$1" in
      rubichess)  echo "src|build ARCH=x86-64-sse4-popcnt COMP=ndk EVALFILE=default CXX=$cc++ MYCC=$cc AR=$NDK_BIN/llvm-ar|RubiChess*" ;;
      berserk)    echo "src|build ARCH=sse41 CC=$cc|berserk*" ;;
      caissa)     echo "src|sse4 EXE=caissa CC=$cc++ LIBS= 'FLAGS=-std=c++20 -O3 -flto -fno-rtti -fno-exceptions -fomit-frame-pointer -fno-math-errno -fno-trapping-math -w -static-libstdc++ -msse4.1 -mpopcnt'|caissa*" ;;
      ethereal)   echo "src|basic CC=$cc EXE=ethereal 'CFLAGS=-O3 -std=gnu11 -DNDEBUG -DUSE_NNUE=0 -DUSE_POPCNT -mpopcnt' 'LIBS=-pthread -lm'|ethereal*" ;;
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
  local tag="${SRC_TAG[$engine]:-}"
  git clone -q --depth 1 ${tag:+--branch "$tag"} "https://github.com/${SRC_REPO[$engine]}" "$src" || {
    SUMMARY+=("| $engine | $platform | download failed |")
    return
  }
  IFS='|' read -r dir args glob <<<"$(recipe "$engine" "$platform")"
  echo "::group::$engine $platform"
  local ok=no made=""
  local cpath="" path="$PATH"
  [ "$platform" = windows-x64 ] && cpath="$WINSHIM"
  case "$platform" in android-*) path="$NDK_BIN:$PATH" ;; esac
  if [ "$engine" = rubichess ]; then
    # RubiChess embeds its network with "ld -r -b binary": the object has
    # to be made by the target's linker.
    local shim="$WORK/ldshim-$platform"
    mkdir -p "$shim"
    case "$platform" in
      android-arm64) printf '#!/bin/sh\nexec "%s/ld.lld" -m aarch64linux "$@"\n' "$NDK_BIN" > "$shim/ld" ;;
      android-x64) printf '#!/bin/sh\nexec "%s/ld.lld" -m elf_x86_64 "$@"\n' "$NDK_BIN" > "$shim/ld" ;;
      windows-x64) printf '#!/bin/sh\nexec x86_64-w64-mingw32-ld "$@"\n' > "$shim/ld" ;;
      *) printf '#!/bin/sh\nexec /usr/bin/ld "$@"\n' > "$shim/ld" ;;
    esac
    chmod 755 "$shim/ld"
    path="$shim:$path"
  fi
  if [ "$engine" = stormphrax ] && [ "$platform" = android-arm64 ]; then
    # Plain NEON keeps the network's own layout (its permuter, run for this
    # layout, reports that no permutation is needed), so the downloaded
    # network is the permuted file and the permuter, which would have to
    # run on the phone, is not built.
    (cd "$src" && make download-net >/dev/null 2>&1 || true
     net="$(cat network.txt).nnue"
     mkdir -p tmp && [ -s "$net" ] && cp "$net" "tmp/${net}_permuted_native")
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
  for platform in android-arm64 android-x64; do
    if [ -d "$NDK_BIN" ] && [ -n "$(recipe "$engine" "$platform")" ]; then
      build_more "$engine" "$platform"
    fi
  done
  if command -v x86_64-w64-mingw32-g++ >/dev/null; then
    build_more "$engine" windows-x64
  fi
done

# Scan 3.1 (international draughts, GPL-3): one command for every platform
# (native/scan.sh), and its evaluation as a file of its own.
scan_go() { # platform libraries c++...
  local platform="$1" libs="$2" ext=""
  shift 2
  [ "$platform" = windows-x64 ] && ext=".exe"
  local asset="$OUT/scan-$platform$ext"
  if [ ! -s "$asset" ] || [ ! -s "$OUT/scan-eval" ]; then
    echo "::group::scan $platform"
    [ -d "$WORK/scan" ] || git clone -q --depth 1 https://github.com/rhalbersma/scan "$WORK/scan"
    if command -v "$1" >/dev/null && SCAN_LIBS="$libs" bash "$HERE/scan.sh" "$WORK/scan" "$asset" "$@"; then
      cp "$WORK/scan/data/eval" "$OUT/scan-eval"
      git -C "$WORK/scan" log -1 --format="scan $platform %H %ci" >> "$OUT/sources.txt"
    else
      rm -f "$asset"
    fi
    echo "::endgroup::"
  fi
  if [ -s "$asset" ]; then
    SUMMARY+=("| scan | $platform | $(du -h "$asset" | cut -f1) |")
  else
    echo "::warning::scan for $platform failed to build"
    SUMMARY+=("| scan | $platform | failed |")
  fi
}
scan_go linux-x64 "" g++ -mpopcnt -flto -pthread -static -s
scan_go windows-x64 -lws2_32 x86_64-w64-mingw32-g++-posix -mpopcnt -pthread -static -s
if [ -d "$NDK_BIN" ]; then
  scan_go android-arm64 "" "$NDK_BIN/aarch64-linux-android29-clang++" -static-libstdc++ -s
  scan_go android-x64 "" "$NDK_BIN/x86_64-linux-android29-clang++" -msse4.1 -mpopcnt -static-libstdc++ -s
fi

# Leela Chess Zero (Linux, CPU with BLAS, its own build.sh; for every x86-64
# CPU, not only the build machine's: -Dnative_arch=false) and the Maia networks (human-like
# play at 1100 to 1900, CSSLab/maia-chess, GPL-3) it plays with.
if [ ! -s "$OUT/lc0-linux-x64" ]; then
  echo "::group::lc0 linux-x64"
  if git clone -q --depth 1 --recurse-submodules https://github.com/LeelaChessZero/lc0 "$WORK/lc0" &&
     (cd "$WORK/lc0" && ./build.sh release -Dnative_arch=false); then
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
# One fix in its sort (utils/gg_utils.c): asked to sort no elements, its
# end pointer wraps below the array; clang (the Android NDK's) compiles
# that comparison as true and GNU Go stops at its first genmove with an
# assertion ("You stepped on a bug"). Sorting fewer than two elements
# now returns at once, which changes nothing else.
gnugo_fix() {
  sed -i 's/^  int gap = nel;$/  int gap = nel;\n  if (nel < 2) return;/' "$1/utils/gg_utils.c" &&
    grep -q 'if (nel < 2) return;' "$1/utils/gg_utils.c"
}
if [ ! -s "$OUT/gnugo-linux-x64" ]; then
  echo "::group::gnugo linux-x64"
  if curl -fsSL -o "$WORK/gnugo.tar.gz" https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz &&
     tar -C "$WORK" -xzf "$WORK/gnugo.tar.gz" && gnugo_fix "$WORK/gnugo-3.8" &&
     (cd "$WORK/gnugo-3.8" && CFLAGS="-O2 -fcommon" ./configure --without-readline >/dev/null && make -j"$JOBS"); then
    cp "$WORK/gnugo-3.8/interface/gnugo" "$OUT/gnugo-linux-x64" && strip "$OUT/gnugo-linux-x64" || true
    echo "gnugo 3.8 https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz" >> "$OUT/sources.txt"
  fi
  echo "::endgroup::"
fi
[ -s "$OUT/gnugo-linux-x64" ] && SUMMARY+=("| gnugo | linux-x64 | $(du -h "$OUT/gnugo-linux-x64" | cut -f1) |") ||
  SUMMARY+=("| gnugo | linux-x64 | failed |")

# ---------------------------------------------------------------------------
# Lc0, KataGo and GNU Go for Android (arm64 since v0.1.8, x64 since v0.1.17). Their sources are not
# changed; only how they are built:
#   Lc0     the latest release tag (master needs a C++ time zone library the
#           NDK does not have), Eigen CPU backend, the NDK through a meson
#           cross file like Lc0's own cross-files/aarch64-linux-android.
#   KataGo  the Eigen CPU backend through the NDK's CMake toolchain.
#   GNU Go  cross-compiled; the pattern files it generates while building
#           come from the Linux build's own generators (they cannot run the
#           phone's programs), and chars are signed as GNU Go expects.
# ---------------------------------------------------------------------------
LC0_ANDROID_TAG=v0.32.1
android_done() { # engine asset source-line platform
  if [ -s "$2" ]; then
    "$NDK_BIN/llvm-strip" "$2" 2>/dev/null || true
    chmod 755 "$2"
    [ -n "$3" ] && echo "$3" >> "$OUT/sources.txt"
    SUMMARY+=("| $1 | $4 | $(du -h "$2" | cut -f1) |")
  else
    rm -f "$2"
    echo "::warning::$1 for $4 failed to build"
    SUMMARY+=("| $1 | $4 | failed |")
  fi
}

# Lc0, KataGo and GNU Go for one Android ABI (arm64 since v0.1.8, x64 for
# emulators and Chromebooks since v0.1.17): the same steps, another target.
android_go() { # platform
  local plat="$1" triple cpu abi host
  case "$plat" in
    android-arm64) triple=aarch64-linux-android29; cpu=aarch64; abi=arm64-v8a; host=aarch64-unknown-linux ;;
    android-x64) triple=x86_64-linux-android29; cpu=x86_64; abi=x86_64; host=x86_64-linux-android ;;
  esac
  local cc="$NDK_BIN/$triple-clang" src

  # Lc0
  if [ -s "$OUT/lc0-$plat" ]; then
    SUMMARY+=("| lc0 | $plat | $(du -h "$OUT/lc0-$plat" | cut -f1) (cache) |")
  else
    echo "::group::lc0 $plat"
    src="$WORK/lc0-$plat"
    cat > "$WORK/lc0-$plat.ini" <<EOF
[host_machine]
system = 'android'
cpu_family = '$cpu'
cpu = '$cpu'
endian = 'little'

[properties]
pkg_config_libdir = ['/usr/share/pkgconfig']

[built-in options]
cpp_args = ['-isystem/usr/include/eigen3']
cpp_link_args = ['-llog', '-static-libstdc++']

[binaries]
c = '$cc'
cpp = '$cc++'
ar = '$NDK_BIN/llvm-ar'
strip = '$NDK_BIN/llvm-strip'
ranlib = '$NDK_BIN/llvm-ranlib'
pkg-config = 'pkg-config'
EOF
    if git clone -q --depth 1 --branch "$LC0_ANDROID_TAG" --recurse-submodules \
         https://github.com/LeelaChessZero/lc0 "$src" &&
       (cd "$src" && meson setup build-android --cross-file "$WORK/lc0-$plat.ini" \
          --buildtype release -Dopenblas=false -Dgtest=false -Dopencl=false -Ddnnl=false \
          -Donednn=false -Dpython_bindings=false -Dcudnn=false -Dplain_cuda=false \
          -Donnx=false -Dnative_arch=false -Dispc=false &&
        ninja -C build-android lc0); then
      cp "$src/build-android/lc0" "$OUT/lc0-$plat"
    fi
    echo "::endgroup::"
    android_done lc0 "$OUT/lc0-$plat" "lc0 $plat $LC0_ANDROID_TAG" "$plat"
  fi

  # KataGo
  if [ -s "$OUT/katago-$plat" ]; then
    SUMMARY+=("| katago | $plat | $(du -h "$OUT/katago-$plat" | cut -f1) (cache) |")
  else
    echo "::group::katago $plat"
    src="$WORK/katago-$plat"
    if git clone -q --depth 1 https://github.com/lightvector/KataGo "$src" &&
       cmake -S "$src/cpp" -B "$src/build-android" \
         -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
         -DANDROID_ABI="$abi" -DANDROID_PLATFORM=android-29 -DANDROID_STL=c++_static \
         -DUSE_BACKEND=EIGEN -DNO_GIT_REVISION=1 -DNO_LIBZIP=1 -DCMAKE_BUILD_TYPE=Release \
         -DEIGEN3_INCLUDE_DIRS=/usr/include/eigen3 "-DCMAKE_CXX_FLAGS=-include endian.h" &&
       make -C "$src/build-android" -j"$JOBS" katago; then
      cp "$src/build-android/katago" "$OUT/katago-$plat"
    fi
    echo "::endgroup::"
    android_done katago "$OUT/katago-$plat" \
      "$(git -C "$src" log -1 --format="katago $plat %H %ci" 2>/dev/null)" "$plat"
  fi

  # GNU Go
  if [ -s "$OUT/gnugo-$plat" ]; then
    SUMMARY+=("| gnugo | $plat | $(du -h "$OUT/gnugo-$plat" | cut -f1) (cache) |")
  else
    echo "::group::gnugo $plat"
    local hostdir="$WORK/gnugo-3.8/patterns"
    [ -s "$WORK/gnugo.tar.gz" ] ||
      curl -fsSL -o "$WORK/gnugo.tar.gz" https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz
    # The Linux build may have come from the cache: its generators are made
    # here then.
    if [ ! -x "$hostdir/mkpat" ] && tar -C "$WORK" -xzf "$WORK/gnugo.tar.gz"; then
      (cd "$WORK/gnugo-3.8" && CFLAGS="-O2 -fcommon" ./configure --without-readline >/dev/null &&
       make -j"$JOBS" >/dev/null)
    fi
    src="$WORK/gnugo-$plat"
    mkdir -p "$src"
    if [ -x "$hostdir/mkpat" ] && tar -C "$src" -xzf "$WORK/gnugo.tar.gz" &&
       gnugo_fix "$src/gnugo-3.8" &&
       (cd "$src/gnugo-3.8" &&
        CC="$cc" AR="$NDK_BIN/llvm-ar" \
          RANLIB="$NDK_BIN/llvm-ranlib" CFLAGS="-O2 -fcommon -fsigned-char" \
          ./configure --build=x86_64-pc-linux-gnu --host="$host" \
          --without-readline >/dev/null &&
        sed -i "s#\./mkpat#$hostdir/mkpat#g; s#\./joseki #$hostdir/joseki #g; s#\./mkeyes#$hostdir/mkeyes#g; s#\./uncompress_fuseki#$hostdir/uncompress_fuseki#g; s#\./mkmcpat#$hostdir/mkmcpat#g" \
          patterns/Makefile &&
        make -j"$JOBS"); then
      cp "$src/gnugo-3.8/interface/gnugo" "$OUT/gnugo-$plat"
    fi
    echo "::endgroup::"
    android_done gnugo "$OUT/gnugo-$plat" \
      "gnugo 3.8 $plat https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz" "$plat"
  fi
}
if [ -d "$NDK_BIN" ]; then
  android_go android-arm64
  android_go android-x64
else
  SUMMARY+=("| lc0, katago, gnugo | android | no NDK |")
fi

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
