#!/usr/bin/env bash
# Builds the engines for the systems the other scripts do not build on,
# all on one Linux machine: Zig's C/C++ compiler (clang with the headers
# and libraries of every system in one package, `pip install ziglang`)
# makes the programs for
#   linux-arm64 windows-arm64 macos-x64 freebsd-x64 freebsd-arm64
# and the ones the native jobs do not make for the older platforms:
#   linux-x64      Lc0 (also for Maia), KataGo, GNU Go, Ethereal
#   windows-x64    Lc0 (also for Maia), KataGo, GNU Go, Obsidian
#   macos-arm64    Fairy-Stockfish, RubiChess, Obsidian, Koivisto, Ethereal,
#                  Stormphrax
#   android-arm64  Obsidian, Koivisto            (with the Android NDK)
#   android-x64    Obsidian, Koivisto, Stormphrax (with the Android NDK)
#
# The sources are the same as in build_engines.sh and are not changed,
# except for the small, named fixes below. Obsidian and Koivisto are
# written with SSE instructions only: on ARM the open sse2neon header (MIT)
# turns those into NEON ones, so the engines themselves stay as they are.
#
# Usage: native/build_cross.sh <output dir> <platform>...
#   ENGINES="lc0 gnugo"   only these engines
#   BC_CACHE=<dir>        sources and networks are kept and looked for here
# Needs git, curl, make, cmake, ninja, meson, python3 with ziglang, and
# Eigen's headers (libeigen3-dev). A failing build is reported and
# skipped; the script never fails.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$(mkdir -p "${1:-out}" && cd "${1:-out}" && pwd)"
shift
[ $# -gt 0 ] || set -- linux-arm64 windows-arm64 macos-x64 freebsd-x64 freebsd-arm64
JOBS="$(nproc 2>/dev/null || echo 2)"
WORK="$(mktemp -d)"
CACHE="${BC_CACHE:-$WORK/cache}"
LOGS="${BC_LOGS:-$OUT}"
mkdir -p "$CACHE/src" "$CACHE/nets"
NDK="${ANDROID_NDK_LATEST_HOME:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}"
NDK_BIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
ZIG="$(command -v zig || python3 -c 'import os, ziglang; print(os.path.join(os.path.dirname(ziglang.__file__), "zig"))' 2>/dev/null)"
EIGEN="${EIGEN:-/usr/include/eigen3}"
GNUGO_URL=https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz
SUMMARY=()

ALL="bc-mancala bc-shatranj bc-classics bc-draughts scan stockfish fairy-stockfish pikafish rubichess berserk ethereal obsidian stormphrax koivisto caissa lc0 katago gnugo"
default_engines() {
  case "$1" in
    # Ethereal made by GCC 15 (linux-x64) and Obsidian made by MinGW's GCC
    # (windows-x64) build but stop at their first move; clang's play.
    linux-x64) echo "lc0 katago gnugo ethereal" ;;
    windows-x64) echo "lc0 katago gnugo obsidian" ;;
    macos-arm64) echo "fairy-stockfish rubichess obsidian koivisto ethereal stormphrax" ;;
    android-arm64) echo "obsidian koivisto" ;;
    android-x64) echo "obsidian koivisto stormphrax" ;;
    *) echo "$ALL" ;;
  esac
}

declare -A REPO=(
  [stockfish]=official-stockfish/Stockfish:sf_19
  [fairy-stockfish]=fairy-stockfish/Fairy-Stockfish:fairy_sf_14
  [pikafish]=official-pikafish/Pikafish:
  [rubichess]=Matthies/RubiChess:20240817
  [berserk]=jhonnold/berserk:
  [ethereal]=AndyGrant/Ethereal:
  [obsidian]=gab8192/Obsidian:
  [stormphrax]=Ciekce/Stormphrax:
  [koivisto]=Luecx/Koivisto:
  [caissa]=Witek902/Caissa:
  [scan]=rhalbersma/scan:
  [lc0]=LeelaChessZero/lc0:v0.32.1
  [katago]=lightvector/KataGo:
  [zlib]=madler/zlib:v1.3.1
  [sse2neon]=DLTcollab/sse2neon:v1.8.0
  [simde]=simd-everywhere/simde-no-tests:v0.8.2
)

# The source of an engine, once; every platform builds in its own copy.
source_of() { # engine
  local dir="$CACHE/src/$1" repo="${REPO[$1]}" tag
  tag="${repo##*:}"
  if [ ! -d "$dir" ]; then
    git clone -q --depth 1 ${tag:+--branch "$tag"} --recurse-submodules --shallow-submodules \
      "https://github.com/${repo%%:*}" "$dir.part" 2>/dev/null && mv "$dir.part" "$dir"
  fi
  [ -d "$dir" ]
}
copy_of() { # engine platform -> the folder
  source_of "$1" || return 1
  rm -rf "${WORK:?}/$1-$2"
  cp -r "$CACHE/src/$1" "$WORK/$1-$2" && echo "$WORK/$1-$2"
}
# A network of the cache put where the engine's makefile looks for it, so
# it is downloaded once.
net_in() { # file dir
  [ -s "$CACHE/nets/$1" ] && cp "$CACHE/nets/$1" "$2/$1"
  return 0
}
net_keep() { # file dir
  [ -s "$CACHE/nets/$1" ] || { [ -s "$2/$1" ] && cp "$2/$1" "$CACHE/nets/$1"; }
  return 0
}

# ---------------------------------------------------------------------------
# A folder of tools for one platform that comes first in PATH: compilers
# under all their usual names, ar, ranlib, strip, and a `uname` that
# answers for the target, so each engine's own makefile builds as if it
# ran there.
# ---------------------------------------------------------------------------
setup() { # platform
  PLAT="$1"
  OS_NAME="${PLAT%%-*}" CPU_NAME="${PLAT##*-}"
  TB="$WORK/tools-$PLAT"
  EXT="" SYSNAME=Linux
  local triple cpu cc cxx link="-s" ztarget
  mkdir -p "$TB/include"
  if [ "$CPU_NAME" = arm64 ]; then ztarget=aarch64 cpu=""; else ztarget=x86_64 cpu="-mcpu=haswell"; fi
  case "$OS_NAME" in
    linux) triple="$ztarget-linux-gnu.2.28" ;;
    windows) triple="$ztarget-windows-gnu" EXT=".exe" SYSNAME=MINGW64_NT-10.0 link="-s -Wl,--stack,8388608" ;;
    macos) triple="$ztarget-macos.11.0" SYSNAME=Darwin; [ "$CPU_NAME" = arm64 ] && cpu="-mcpu=apple_m1" ;;
    freebsd) triple="$ztarget-freebsd.14.0" SYSNAME=FreeBSD ;;
    android) triple="$ztarget-linux-android29"; [ "$CPU_NAME" = x64 ] && cpu="-msse4.1 -mpopcnt" || cpu="-march=armv8-a" ;;
  esac
  if [ "$OS_NAME" = android ]; then
    [ -x "$NDK_BIN/$triple-clang" ] || return 1
    cc="$NDK_BIN/$triple-clang" cxx="$NDK_BIN/$triple-clang++ -static-libstdc++"
    link="-s -Wl,-z,max-page-size=16384"
  else
    [ -x "$ZIG" ] || return 1
    cc="$ZIG cc -target $triple" cxx="$ZIG c++ -target $triple"
  fi
  # Some engines write the Windows headers as on Windows (Windows.h).
  if [ "$OS_NAME" = windows ]; then
    local h
    for h in Windows AclAPI WinBase; do
      echo "#include <$(echo "$h" | tr 'A-Z' 'a-z').h>" > "$TB/include/$h.h"
    done
    # _mm_malloc, which Ethereal and Fairy-Stockfish use on Windows,
    # exists on x64 only.
    printf '%s\n' '#include <malloc.h>' '#define _mm_malloc(s, a) _aligned_malloc(s, a)' \
      '#define _mm_free(p) _aligned_free(p)' > "$TB/include/mm.h"
  fi
  local machine=x86_64
  [ "$CPU_NAME" = arm64 ] && { [ "$OS_NAME" = macos ] || [ "$OS_NAME" = freebsd ] && machine=arm64 || machine=aarch64; }
  cat > "$TB/uname" <<EOS
#!/bin/sh
case "\${1:-}" in
  -m|-p) echo $machine ;;
  -r) echo 1 ;;
  -o) echo "$SYSNAME" ;;
  -a) echo "$SYSNAME build 1 $machine" ;;
  *) echo "$SYSNAME" ;;
esac
EOS
  # The processor is the platform's, not what a makefile or this machine
  # says; options only GCC or another linker knows are left out. Link time
  # optimisation: not for macOS, where Zig's own linker has none, nor for
  # Windows, where the C library then misses its own functions.
  local lto=keep
  case "$OS_NAME" in macos|windows) lto=drop ;; esac
  cat > "$TB/compile" <<EOS
#!/usr/bin/env bash
cxx=\$1; shift
args=() sources=() named=no linking=yes
for a in "\$@"; do
  case "\$a" in
    -c|-S|-E) linking=no ;;
    -o) named=yes ;;
    *.c|*.cpp) sources+=("\$a") ;;
    -march=*|-mcpu=*|-mtune=*|-m64|-mpopcnt|-msse*|-mssse3|-mavx*|-mbmi*|-mfma|-mlzcnt|-mno-*|-mfpu=*|-mdynamic-no-pic) continue ;;
    -fuse-ld=*|-static|-static-libgcc|-static-libstdc++|-lstdc++|-lgcov|-latomic|-s) continue ;;
    -flto-partition=*|-fno-peel-loops|-fno-tracer|-fno-reorder-blocks-and-partition|-fno-tree-loop-distribute-patterns) continue ;;
    -lrt|-ldl) [ "$OS_NAME" = windows ] && continue ;;
    -fexperimental-new-pass-manager|-Wl,--no-as-needed|-Wl,--whole-archive|-Wl,--no-whole-archive|-Wl,--stack,*|*/STACK:*|-Wl,-z,stack-size=*) continue ;;
    -flto|-flto=*) [ $lto = drop ] && continue; a=-flto ;;
  esac
  args+=("\$a")
done
extra=($cpu -Wno-everything)
[ "$OS_NAME" = android ] || extra+=(-fno-sanitize=undefined)
[ "$OS_NAME" = windows ] && extra+=(-I "$TB/include")
[ -n "\${BC_FORCE_INCLUDE:-}" ] && extra+=(-include "\$BC_FORCE_INCLUDE")
[ \$linking = yes ] && [ \${#args[@]} -gt 1 ] && extra+=($link)
# Several files in one go without -o: one object each, which Zig does not
# do for Windows.
if [ \$linking = no ] && [ \$named = no ] && [ \${#sources[@]} -gt 1 ]; then
  rest=()
  for a in "\${args[@]}"; do case "\$a" in *.c|*.cpp) ;; *) rest+=("\$a") ;; esac; done
  for a in "\${sources[@]}"; do "\$0" "\$cxx" "\${rest[@]}" "\$a" -o "\$(basename "\${a%.*}").o" || exit 1; done
  exit 0
fi
if [ "\$cxx" = yes ]; then exec $cxx "\${extra[@]}" "\${args[@]}"; fi
exec $cc "\${extra[@]}" "\${args[@]}"
EOS
  local n
  for n in cc gcc clang; do printf '#!/bin/sh\nexec "%s/compile" no "$@"\n' "$TB" > "$TB/$n"; done
  for n in c++ g++ clang++; do printf '#!/bin/sh\nexec "%s/compile" yes "$@"\n' "$TB" > "$TB/$n"; done
  if [ "$OS_NAME" = android ]; then
    for n in ar ranlib; do printf '#!/bin/sh\nexec "%s/llvm-%s" "$@"\n' "$NDK_BIN" "$n" > "$TB/$n"; done
  else
    local fmt=""
    [ "$OS_NAME" = macos ] && fmt="--format=darwin"
    printf '#!/bin/sh\nexec "%s" ar %s "$@"\n' "$ZIG" "$fmt" > "$TB/ar"
    printf '#!/bin/sh\nexec "%s" ranlib "$@"\n' "$ZIG" > "$TB/ranlib"
  fi
  # Linked with -s already; stripping again would break the signature an
  # Apple silicon program must have.
  printf '#!/bin/sh\nexit 0\n' > "$TB/strip"
  # RubiChess puts its network into an object with "ld -r -b binary <file>
  # -o <object>", which only GNU ld can do: the same object by .incbin.
  cat > "$TB/ld" <<EOS
#!/usr/bin/env bash
[ "\$1 \$2 \$3 \$5" = "-r -b binary -o" ] || { echo "ld: not made for: \$*" >&2; exit 1; }
name=_binary_\$(echo "\$4" | tr -c 'A-Za-z0-9\n' _)
us=""; sec='.section .rodata'
[ $OS_NAME = macos ] && { us=_; sec='.section __TEXT,__const'; }
[ $OS_NAME = windows ] && sec='.section .rdata,"dr"'
{
  echo "\$sec"
  echo ".globl \$us\${name}_start"; echo ".globl \$us\${name}_end"; echo ".globl \$us\${name}_size"
  echo ".balign 64"; echo "\$us\${name}_start:"; echo ".incbin \"\$4\""; echo "\$us\${name}_end:"
  echo ".set \$us\${name}_size, \$us\${name}_end - \$us\${name}_start"
} > "\$6.s"
exec "$TB/cc" -c "\$6.s" -o "\$6"
EOS
  find "$TB" -maxdepth 1 -type f -exec chmod 755 {} +
}
inside() { PATH="$TB:$PATH" "$@"; }

finish() { # engine program source-dir
  local asset="$OUT/$1-$PLAT$EXT"
  if [ -n "$2" ] && [ -s "$2" ]; then
    cp "$2" "$asset" && chmod 755 "$asset"
    [ -d "${3:-}/.git" ] && git -C "$3" log -1 --format="$1 $PLAT %H %ci" >> "$OUT/sources-cross.txt"
    SUMMARY+=("| $1 | $PLAT | $(du -h "$asset" | cut -f1) |")
    return 0
  fi
  echo "::warning::$1 for $PLAT failed to build"
  SUMMARY+=("| $1 | $PLAT | failed |")
}

# The folder with zlib for the platform (KataGo needs it, Lc0 too).
zlib_for() {
  local dir="$WORK/zlib-$PLAT"
  if [ ! -s "$dir/lib/libz.a" ]; then
    source_of zlib || return 1
    mkdir -p "$dir/lib" "$dir/include" "$dir/o"
    cp "$CACHE/src/zlib"/z*.h "$dir/include/"
    local f
    for f in "$CACHE/src/zlib"/*.c; do
      "$TB/cc" -O2 -DHAVE_UNISTD_H -c "$f" -o "$dir/o/$(basename "$f" .c).o" || return 1
    done
    "$TB/ar" rcs "$dir/lib/libz.a" "$dir"/o/*.o
  fi
  echo "$dir"
}

# On ARM: a folder whose immintrin.h is sse2neon, and the header that
# comes first in every file. The engine then sees an SSSE3 processor.
sse_on_arm() {
  local dir="$WORK/sse2neon"
  if [ ! -s "$dir/first.h" ]; then
    source_of sse2neon || return 1
    mkdir -p "$dir"
    cp "$CACHE/src/sse2neon/sse2neon.h" "$dir/"
    local h
    for h in immintrin xmmintrin emmintrin tmmintrin nmmintrin; do echo '#include "sse2neon.h"' > "$dir/$h.h"; done
    cat > "$dir/first.h" <<'EOS'
#include "sse2neon.h"
#undef __ARM_NEON
#define __SSE2__ 1
#define __SSSE3__ 1
EOS
  fi
  echo "$dir"
}

build() { # engine
  local e="$1" src made="" n
  unset BC_FORCE_INCLUDE
  case "$e" in
    bc-*)
      made="$WORK/$e-$PLAT$EXT"
      "$TB/cc" -O3 -std=gnu11 -pthread -o "$made" "$HERE/bcengines/${e#bc-}.c" -lm || made=""
      finish "$e" "$made"
      ;;

    stockfish|fairy-stockfish|pikafish)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      local arch=x86-64-avx2 more=()
      [ "$CPU_NAME" = arm64 ] && arch=armv8
      [ "$PLAT" = macos-arm64 ] && arch=apple-silicon
      [ "$e" = fairy-stockfish ] && more=(largeboards=yes)
      n="$(grep -hoE 'nn-[0-9a-f]{12}\.nnue' "$src/src/evaluate.h" | head -1)"
      [ "$e" = pikafish ] && n=pikafish.nnue
      [ "$e" = fairy-stockfish ] && n=""
      [ -n "$n" ] && net_in "$n" "$src/src"
      [ "$e-$PLAT" = fairy-stockfish-windows-arm64 ] && export BC_FORCE_INCLUDE="$TB/include/mm.h"
      (cd "$src/src" && inside make -j"$JOBS" build ARCH=$arch COMP=clang CXX=clang++ \
        COMPCXX=clang++ ${more[@]+"${more[@]}"})
      [ -n "$n" ] && net_keep "$n" "$src/src"
      made="$src/src/stockfish"
      [ "$e" = pikafish ] && made="$src/src/pikafish"
      [ -f "$made.exe" ] && made="$made.exe"
      finish "$e" "$made" "$src"
      ;;

    rubichess)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      n="$(grep 'NNUEDEFAULT ' "$src/src/RubiChess.h" | awk '{print $3}' | tr -d '\r')"
      net_in "$n" "$src/src"
      # On a Mac it takes memory for its AVX2 network from malloc, which
      # aligns to 16 bytes where 64 are needed: on an Intel Mac it stopped
      # at once.
      if [ "$OS_NAME" = macos ]; then
        sed -i 's/^#define allocalign64(x) malloc(x)/static inline void* bc_align64(size_t n) { void* p = nullptr; return posix_memalign(\&p, 64, n) ? nullptr : p; }\n#define allocalign64(x) bc_align64(x)/' "$src/src/RubiChess.h"
        grep -q bc_align64 "$src/src/RubiChess.h" || { finish "$e" ""; return; }
      fi
      local rarch=x86-64-avx2
      [ "$CPU_NAME" = arm64 ] && rarch=armv8
      # Its old zlib takes every Apple system for Mac OS 9 and defines
      # fdopen away; defined as itself it stays.
      (cd "$src/src" && inside make -j"$JOBS" build ARCH=$rarch COMP=clang EVALFILE=default \
        "CFLAGS=-O3 -Dfdopen=fdopen")
      net_keep "$n" "$src/src"
      made="$src/src/RubiChess"
      [ -f "$made.exe" ] && made="$made.exe"
      finish "$e" "$made" "$src"
      ;;

    berserk)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      n="$(sed -n 's/^MAIN_NETWORK *= *//p' "$src/src/makefile")"
      net_in "$n" "$src/src"
      local barch=avx2
      [ "$CPU_NAME" = arm64 ] && barch=arm64
      (cd "$src/src" && inside make build ARCH=$barch ARM64= CC=clang KERNEL=$SYSNAME)
      net_keep "$n" "$src/src"
      made="$src/src/berserk"
      [ -f "$made.exe" ] && made="$made.exe"
      finish "$e" "$made" "$src"
      ;;

    ethereal)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      local pop=""
      [ "$CPU_NAME" = x64 ] && pop=-DUSE_POPCNT
      # setjmp with a second argument exists on x64 Windows only.
      if [ "$PLAT" = windows-arm64 ]; then
        sed -i 's/_setjmp(thread->jbuffer, NULL)/setjmp(thread->jbuffer)/' "$src/src/search.c"
        export BC_FORCE_INCLUDE="$TB/include/mm.h"
      fi
      [ "$OS_NAME" = macos ] && export BC_FORCE_INCLUDE="$HERE/bigstack.h"
      (cd "$src/src" && inside make basic CC=clang EXE=ethereal \
        "CFLAGS=-O3 -std=gnu11 -DNDEBUG -DUSE_NNUE=0 $pop -flto" "LIBS=-pthread -lm")
      made="$src/src/ethereal"
      [ -f "$made.exe" ] && made="$made.exe"
      finish "$e" "$made" "$src"
      ;;

    obsidian)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      n="$(sed -n 's/^DEFAULT_NET *= *//p' "$src/Makefile")"
      net_in "$n" "$src"
      (cd "$src" && inside make download-net) >/dev/null 2>&1
      net_keep "$n" "$src"
      made="$src/obsidian$EXT"
      (cd "$src" && one_command "$made" -std=c++17 -DNDEBUG "-DEvalFile=\"$n\"" -O3 -fno-math-errno \
        -funroll-loops -fno-exceptions -flto -pthread src/*.cpp -- src/fathom/src/tbprobe.c) || made=""
      finish "$e" "$made" "$src"
      ;;

    koivisto)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      made="$src/koivisto$EXT"
      (cd "$src/src_files" && one_command "$made" -std=c++17 -DNDEBUG -O3 -flto -DMINOR_VERSION=2 \
        -DMAJOR_VERSION=9 '-DEVALFILE="../networks/default.net"' -pthread ./*.cpp nn/*.cpp -- syzygy/tbprobe.c) || made=""
      finish "$e" "$made" "$src"
      ;;

    stormphrax)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      n="$(cat "$src/network.txt").nnue"
      net_in "$n" "$src"
      [ -s "$src/$n" ] || (cd "$src" && curl -fsSLO "https://github.com/Ciekce/stormphrax-nets/releases/download/${n%.nnue}/$n")
      net_keep "$n" "$src"
      stormphrax "$src" "$n"
      made="$src/stormphrax"
      [ -f "$made.exe" ] && made="$made.exe"
      finish "$e" "$made" "$src"
      ;;

    caissa)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      n="$(sed -n 's/^NET_VERSION *= *//p' "$src/src/makefile").pnn"
      mkdir -p "$src/data/neuralNets"
      net_in "$n" "$src/data/neuralNets"
      local cgoal=avx2 cos=""
      [ "$CPU_NAME" = arm64 ] && cgoal=neon
      [ "$OS_NAME" = windows ] && cos=OS=Windows_NT
      (cd "$src/src" && inside make $cgoal EXE=caissa CC=clang++ $cos)
      net_keep "$n" "$src/data/neuralNets"
      made="$(ls "$src"/src/caissa-*-"$([ $cgoal = avx2 ] && echo x64-avx2 || echo aarch64-neon)$EXT" 2>/dev/null | head -1)"
      finish "$e" "$made" "$src"
      ;;

    scan)
      src="$(copy_of "$e" "$PLAT")" || { finish "$e" ""; return; }
      made="$src/scan$EXT"
      SCAN_LIBS="$([ "$OS_NAME" = windows ] && echo -lws2_32)" \
        bash "$HERE/scan.sh" "$src" "$made" "$TB/c++" -pthread || made=""
      finish "$e" "$made" "$src"
      ;;

    lc0) lc0 ;;
    katago) katago ;;
    gnugo) gnugo ;;
  esac
}

# Compiles C++ files (and, after "--", C files) in one go, on ARM through
# sse2neon.
one_command() { # program c++-args... -- c-files...
  local prog="$1" args=() inc=() o=() f
  shift
  while [ $# -gt 0 ] && [ "$1" != -- ]; do args+=("$1"); shift; done
  shift
  if [ "$CPU_NAME" = arm64 ]; then
    local s
    s="$(sse_on_arm)" || return 1
    inc=("-I$s" -include "$s/first.h")
  fi
  for f in "$@"; do
    "$TB/cc" -O3 -DNDEBUG -c "$f" -o "$prog.$(basename "$f").o" || return 1
    o+=("$prog.$(basename "$f").o")
  done
  "$TB/c++" ${inc[@]+"${inc[@]}"} "${args[@]}" "${o[@]}" -o "$prog"
}

# Stormphrax permutes its network for the processor with a small program
# that must run here: made with this machine's own compiler for AVX2. On
# plain ARM the network needs no change (its permuter says so). It has no
# code for x64 without AVX2 (Android emulators, small Chromebooks): there
# the open SIMDe headers (MIT) write its AVX2 instructions with SSE4.1.
stormphrax() { # src net
  local type=avx2-bmi2 flags=()
  mkdir -p "$1/tmp"
  if [ "$CPU_NAME" = arm64 ]; then
    type=native
    flags=("FLAGS_NATIVE=-DSP_NATIVE -DSP_DISABLE_NEON_DOTPROD")
    cp "$1/$2" "$1/tmp/${2}_permuted_native"
  else
    if [ ! -s "$CACHE/nets/${2}_avx2" ]; then
      (cd "$1" && clang++ -std=c++20 -fconstexpr-steps=2097152 -O1 -DNDEBUG -DSP_AVX2_BMI2 -DSP_FAST_PEXT \
        -march=haswell -I3rdparty/fmt/include -DSP_VERSION=x -w -o tmp/permute-here \
        preprocess/permute.cpp 3rdparty/fmt/src/format.cc && tmp/permute-here "$2" "$CACHE/nets/${2}_avx2")
    fi
    if [ "$OS_NAME" = android ]; then
      type=native
      source_of simde || return 1
      mkdir -p "$1/shim"
      echo '#pragma once' > "$1/shim/immintrin.h"
      cat > "$1/shim/first.h" <<'EOS'
#define SIMDE_ENABLE_NATIVE_ALIASES
#include "x86/sse4.2.h"
#include "x86/avx2.h"
#include "x86/fma.h"
#define __AVX2__ 1
EOS
      flags=("FLAGS_NATIVE=-DSP_NATIVE -Ishim -I$CACHE/src/simde"
        "CXXFLAGS=-std=c++20 -fconstexpr-steps=2097152 -include shim/first.h")
    fi
    cp "$CACHE/nets/${2}_avx2" "$1/tmp/${2}_permuted_$type"
  fi
  touch "$1/tmp/permute-$type"
  sleep 1
  touch "$1/tmp/${2}_permuted_$type"
  (cd "$1" && inside make -j"$JOBS" -f build.mk TYPE=$type IS_CALLED_FROM_MAKEFILE=yea \
    EXE=stormphrax CC=clang CXX=clang++ DETECTED_OS=$([ "$OS_NAME" = windows ] && echo Windows || echo "$SYSNAME") \
    MKDIR="mkdir -p" "VERSION=$(cat "$1/version.txt")" "EVALFILE=$2" \
    -o "tmp/permute-$type" -o "tmp/${2}_permuted_$type" ${flags[@]+"${flags[@]}"})
}

lc0() {
  local src z sys="$OS_NAME" cpu=x86_64
  src="$(copy_of lc0 "$PLAT")" && z="$(zlib_for)" || { finish lc0 ""; return; }
  [ "$CPU_NAME" = arm64 ] && cpu=aarch64
  [ "$OS_NAME" = macos ] && sys=darwin
  # For Windows it always downloads an old zlib from zlib.net: the one
  # built above instead.
  sed -i "s/deps += subproject('zlib').get_variable('zlib_dep')/deps += dependency('zlib')/" "$src/meson.build"
  # Zig's Windows headers have no windows.globalization.h: abseil does
  # without it below that version of the Windows headers.
  local wdef=""
  [ "$OS_NAME" = windows ] && wdef="'-D_WIN32_WINNT=0x0A00', '-DNTDDI_VERSION=0x0A000000', "
  # abseil asks CoreFoundation, which only Apple's own SDK has, for the
  # name of the local time zone; Lc0 never uses it. It gets "none".
  if [ "$OS_NAME" = macos ]; then
    sed -i "s/required: host_machine.system() == 'darwin'/required: false/" \
      "$src"/subprojects/packagefiles/abseil-cpp-*/meson.build
    # Eigen does the arithmetic, as on the other systems, not Accelerate.
    sed -i 's/^#ifdef __APPLE__$/#if defined(__APPLE__) \&\& defined(USE_BLAS)/' "$src/src/neural/backends/blas/blas.h"
    mkdir -p "$z/include/CoreFoundation"
    cat > "$z/include/CoreFoundation/CFTimeZone.h" <<'EOS'
#pragma once
typedef const void* CFTimeZoneRef;
typedef const void* CFStringRef;
typedef unsigned CFStringEncoding;
typedef long CFIndex;
enum { kCFStringEncodingUTF8 = 0x08000100 };
static inline CFTimeZoneRef CFTimeZoneCopyDefault() { return nullptr; }
static inline CFStringRef CFTimeZoneGetName(CFTimeZoneRef) { return nullptr; }
static inline CFIndex CFStringGetLength(CFStringRef) { return 0; }
static inline CFIndex CFStringGetMaximumSizeForEncoding(CFIndex n, CFStringEncoding) { return n; }
static inline bool CFStringGetCString(CFStringRef, char*, CFIndex, CFStringEncoding) { return false; }
static inline void CFRelease(const void*) {}
EOS
  fi
  mkdir -p "$z/lib/pkgconfig"
  printf 'Name: zlib\nDescription: zlib\nVersion: 1.3.1\nLibs: -L%s/lib -lz\nCflags: -I%s/include\n' "$z" "$z" \
    > "$z/lib/pkgconfig/zlib.pc"
  printf 'Name: Eigen3\nDescription: Eigen\nVersion: 3.4.0\nCflags: -I%s\n' "$EIGEN" > "$z/lib/pkgconfig/eigen3.pc"
  cat > "$WORK/lc0-$PLAT.ini" <<EOS
[host_machine]
system = '$sys'
cpu_family = '$cpu'
cpu = '$cpu'
endian = 'little'

[properties]
pkg_config_libdir = ['$z/lib/pkgconfig']

[built-in options]
cpp_args = [$wdef'-isystem$EIGEN', '-I$z/include']
cpp_link_args = ['-L$z/lib']

[binaries]
c = '$TB/cc'
cpp = '$TB/c++'
ar = '$TB/ar'
strip = '$TB/strip'
ranlib = '$TB/ranlib'
pkg-config = 'pkg-config'
EOS
  (cd "$src" && meson setup build --cross-file "$WORK/lc0-$PLAT.ini" --buildtype release \
     -Db_lto=false -Dopenblas=false -Dmkl=false -Ddnnl=false -Daccelerate=false -Dgtest=false \
     -Dopencl=false -Donednn=false -Dpython_bindings=false -Dcudnn=false -Dplain_cuda=false \
     -Ddx=false -Dmetal=disabled -Donnx=false -Dnative_arch=false -Dispc=false &&
   ninja -C build "lc0$EXT")
  finish lc0 "$src/build/lc0$EXT" "$src"
}

katago() {
  local src z system cpu=x86_64
  src="$(copy_of katago "$PLAT")" && z="$(zlib_for)" || { finish katago ""; return; }
  case "$OS_NAME" in linux) system=Linux ;; windows) system=Windows ;; macos) system=Darwin ;; freebsd) system=FreeBSD ;; esac
  [ "$CPU_NAME" = arm64 ] && cpu=aarch64
  # Clang's C++ library on Windows opens a file by the standard path type
  # only, not by the look-alike KataGo carries for older compilers.
  if [ "$OS_NAME" = windows ]; then
    sed -i -e 's#\.open(gfs::u8path(filename), mode)#.open(std::filesystem::path(gfs::u8path(filename).wstring()), mode)#' \
      -e 's/^#include <fstream>$/#include <filesystem>\n#include <fstream>/' "$src/cpp/core/fileutils.cpp"
  fi
  cat > "$WORK/katago-$PLAT.cmake" <<EOS
set(CMAKE_SYSTEM_NAME $system)
set(CMAKE_SYSTEM_PROCESSOR $cpu)
set(CMAKE_C_COMPILER $TB/cc)
set(CMAKE_CXX_COMPILER $TB/c++)
set(CMAKE_AR $TB/ar)
set(CMAKE_RANLIB $TB/ranlib)
set(CMAKE_STRIP $TB/strip)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_OSX_SYSROOT "")
set(CMAKE_OSX_DEPLOYMENT_TARGET "")
set(CMAKE_OSX_ARCHITECTURES "")
EOS
  cmake -S "$src/cpp" -B "$src/build" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$WORK/katago-$PLAT.cmake" \
    -DUSE_BACKEND=EIGEN -DNO_GIT_REVISION=1 -DNO_LIBZIP=1 -DCMAKE_BUILD_TYPE=Release \
    -DEIGEN3_INCLUDE_DIRS="$EIGEN" -DZLIB_INCLUDE_DIR="$z/include" -DZLIB_LIBRARY="$z/lib/libz.a" &&
    ninja -C "$src/build" katago
  finish katago "$src/build/katago$EXT" "$src"
}

# GNU Go: the pattern files it generates while building come from
# generators made for this machine; chars are signed as it expects, and
# its sort gets the one-line fix of build_engines.sh.
gnugo() {
  local tar="$CACHE/src/gnugo-3.8.tar.gz" host="$WORK/gnugo-host/gnugo-3.8" src="$WORK/gnugo-$PLAT" triple
  [ -s "$tar" ] || curl -fsSL -o "$tar" "$GNUGO_URL" || { rm -f "$tar"; finish gnugo ""; return; }
  if [ ! -x "$host/patterns/mkpat" ]; then
    mkdir -p "$WORK/gnugo-host" && tar -C "$WORK/gnugo-host" -xzf "$tar" &&
      (cd "$host" && CFLAGS="-O1 -std=gnu89 -fcommon -fsigned-char -w" ./configure --without-readline --without-curses >/dev/null &&
       make -j"$JOBS" >/dev/null 2>&1)
  fi
  mkdir -p "$src" && tar -C "$src" -xzf "$tar" && src="$src/gnugo-3.8"
  case "$OS_NAME" in
    linux) triple=unknown-linux-gnu ;;
    windows) triple=w64-mingw32 ;;
    macos) triple=apple-darwin20 ;;
    freebsd) triple=unknown-freebsd14 ;;
  esac
  # Its config.sub is from 2008: the ARM systems it does not know go by
  # x86_64, which only names the folder; the compiler decides.
  sed -i 's/^  int gap = nel;$/  int gap = nel;\n  if (nel < 2) return;/' "$src/utils/gg_utils.c"
  (cd "$src" && CC="$TB/cc" AR="$TB/ar" RANLIB="$TB/ranlib" \
     CFLAGS="-O2 -std=gnu89 -fcommon -fsigned-char" ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes \
     ./configure --build=x86_64-pc-linux-gnu --host="x86_64-$triple" --without-readline --without-curses >/dev/null &&
   sed -i "s#\./mkpat#$host/patterns/mkpat#g; s#\./joseki #$host/patterns/joseki #g; s#\./mkeyes#$host/patterns/mkeyes#g; s#\./uncompress_fuseki#$host/patterns/uncompress_fuseki#g; s#\./mkmcpat#$host/patterns/mkmcpat#g" \
     patterns/Makefile &&
   make -j"$JOBS" AR="$TB/ar")
  local made="$src/interface/gnugo$EXT"
  [ -f "$made" ] && echo "gnugo 3.8 $PLAT $GNUGO_URL" >> "$OUT/sources-cross.txt"
  finish gnugo "$made"
}

for platform in "$@"; do
  if ! setup "$platform"; then
    SUMMARY+=("| all | $platform | no compiler |")
    continue
  fi
  for engine in ${ENGINES:-$(default_engines "$platform")}; do
    echo "::group::$engine $platform"
    if [ -n "${BC_LOGS:-}" ]; then
      build "$engine" > "$LOGS/$engine-$platform.log" 2>&1
    else
      build "$engine" 2>&1
    fi
    echo "::endgroup::"
    [ -d "$WORK/$engine-$platform" ] && rm -rf "${WORK:?}/$engine-$platform"
  done
done

{
  echo "### Engines built with Zig"
  echo
  echo "| Engine | Platform | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
