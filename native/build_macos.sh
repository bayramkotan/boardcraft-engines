#!/usr/bin/env bash
# Builds the engines BoardCraft Engines offers on macOS (Apple silicon),
# from the same unmodified sources as the other platforms (see
# build_engines.sh): its own BoardCraft Mancala, Shatranj and Classics,
# Stockfish 19, Pikafish, Berserk, Ethereal (classical), Caissa,
# Stormphrax, Lc0 (also for the Maia networks), KataGo (Eigen CPU backend)
# and GNU Go. Fairy-Stockfish, RubiChess, Obsidian and Koivisto, which do
# not build here, and everything for Intel Macs come from build_cross.sh.
# The networks and data files (pikafish.nnue, the Lc0/Maia networks,
# KataGo's network and settings) come from the Linux job and serve every
# platform.
#
# Run on a macOS machine (the release workflow's macos job; meson, ninja,
# cmake and eigen from Homebrew): native/build_macos.sh <output dir>
# A failing build is reported and skipped; the script never fails.

set -u
OUT="$(mkdir -p "${1:-out}" && cd "${1:-out}" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
JOBS="$(sysctl -n hw.ncpu 2>/dev/null || echo 3)"
SUMMARY=()

done_one() { # engine asset
  if [ -s "$2" ]; then
    strip "$2" 2>/dev/null || true
    chmod 755 "$2"
    SUMMARY+=("| $1 | macos-arm64 | $(du -h "$2" | cut -f1) |")
  else
    rm -f "$2"
    echo "::warning::$1 for macos-arm64 failed to build"
    SUMMARY+=("| $1 | macos-arm64 | failed |")
  fi
}

clone() { # repo dir [tag]
  git clone -q --depth 1 ${3:+--branch "$3"} --recurse-submodules "https://github.com/$1" "$2"
}

# BoardCraft's own engines.
for own in "bc-mancala mancala" "bc-shatranj shatranj" "bc-classics classics" "bc-draughts draughts"; do
  read -r engine src <<<"$own"
  clang -O3 -std=gnu11 -pthread -o "$OUT/$engine-macos-arm64" "$HERE/bcengines/$src.c"
  done_one "$engine" "$OUT/$engine-macos-arm64"
done

# Stockfish family: their own "apple-silicon" build.
sf_family() { # engine repo tag binary extra...
  local engine="$1" repo="$2" tag="$3" bin="$4"
  shift 4
  echo "::group::$engine"
  if clone "$repo" "$WORK/$engine" "$tag" &&
     (cd "$WORK/$engine/src" && make -j"$JOBS" build ARCH=apple-silicon COMP=clang "$@"); then
    cp "$WORK/$engine/src/$bin" "$OUT/$engine-macos-arm64"
    git -C "$WORK/$engine" log -1 --format="$engine macos %H %ci" >> "$OUT/sources-macos.txt"
  fi
  echo "::endgroup::"
  done_one "$engine" "$OUT/$engine-macos-arm64"
}
sf_family stockfish official-stockfish/Stockfish sf_19 stockfish
sf_family pikafish official-pikafish/Pikafish "" pikafish

# More chess engines, each with its own make arguments (as for Android
# arm64, with Apple's clang and the system C++ library).
more() { # engine repo tag dir program make-args...
  local engine="$1" repo="$2" tag="$3" dir="$4" prog="$5"
  shift 5
  echo "::group::$engine"
  if clone "$repo" "$WORK/$engine" "$tag" &&
     (cd "$WORK/$engine/$dir" && make -j"$JOBS" "$@"); then
    local made
    made="$(cd "$WORK/$engine/$dir" && ls -t $prog 2>/dev/null | grep -v -e '\.[a-z]*$' | head -1)"
    [ -n "$made" ] && cp "$WORK/$engine/$dir/$made" "$OUT/$engine-macos-arm64"
    git -C "$WORK/$engine" log -1 --format="$engine macos %H %ci" >> "$OUT/sources-macos.txt"
  fi
  echo "::endgroup::"
  done_one "$engine" "$OUT/$engine-macos-arm64"
}
more berserk jhonnold/berserk "" src 'berserk*' \
  build ARCH=arm64 ARM64=-mcpu=apple-m1 CC=clang
more ethereal AndyGrant/Ethereal "" src 'ethereal*' \
  basic CC=clang EXE=ethereal 'CFLAGS=-O3 -std=gnu11 -DNDEBUG -DUSE_NNUE=0' 'LIBS=-pthread -lm'
more caissa Witek902/Caissa "" src 'caissa*' \
  neon EXE=caissa CC=clang++ LIBS= \
  'FLAGS=-std=c++20 -O3 -flto -fno-rtti -fno-exceptions -fomit-frame-pointer -fno-math-errno -fno-trapping-math -w'
# Stormphrax's own build for the machine it runs on (Apple silicon has the
# dot product its fastest arm64 path uses); it permutes its network for it.
more stormphrax Ciekce/Stormphrax "" . 'stormphrax*' \
  EXE=stormphrax CC=clang CXX=clang++

# Lc0 (and the Maia networks it plays with): the release tag the Android
# build uses, through meson with Apple's Accelerate for BLAS; built for
# every Apple silicon Mac (not -march=native), without the Metal backend.
echo "::group::lc0"
if clone LeelaChessZero/lc0 "$WORK/lc0" v0.32.1 &&
   (cd "$WORK/lc0" && meson setup build/release --buildtype release \
      -Dgtest=false -Dpython_bindings=false -Dopencl=false -Ddnnl=false \
      -Donednn=false -Dcudnn=false -Dplain_cuda=false -Donnx=false \
      -Dmetal=disabled -Dnative_arch=false -Dispc=false &&
    ninja -C build/release lc0); then
  cp "$WORK/lc0/build/release/lc0" "$OUT/lc0-macos-arm64"
  echo "lc0 macos v0.32.1" >> "$OUT/sources-macos.txt"
fi
echo "::endgroup::"
done_one lc0 "$OUT/lc0-macos-arm64"

# KataGo: Eigen CPU backend, as on Linux.
echo "::group::katago"
if clone lightvector/KataGo "$WORK/katago" "" &&
   cmake -S "$WORK/katago/cpp" -B "$WORK/katago/build" -DUSE_BACKEND=EIGEN \
     -DNO_GIT_REVISION=1 -DNO_LIBZIP=1 -DCMAKE_BUILD_TYPE=Release &&
   make -C "$WORK/katago/build" -j"$JOBS" katago; then
  cp "$WORK/katago/build/katago" "$OUT/katago-macos-arm64"
  git -C "$WORK/katago" log -1 --format="katago macos %H %ci" >> "$OUT/sources-macos.txt"
fi
echo "::endgroup::"
done_one katago "$OUT/katago-macos-arm64"

# Scan (international draughts): native/scan.sh, as on the other platforms.
echo "::group::scan"
if clone rhalbersma/scan "$WORK/scan" "" &&
   bash "$HERE/scan.sh" "$WORK/scan" "$OUT/scan-macos-arm64" clang++ -pthread; then
  git -C "$WORK/scan" log -1 --format="scan macos %H %ci" >> "$OUT/sources-macos.txt"
else
  rm -f "$OUT/scan-macos-arm64"
fi
echo "::endgroup::"
done_one scan "$OUT/scan-macos-arm64"

# GNU Go 3.8 with the same one-line fix in its sort as on the other
# platforms (clang: see build_engines.sh).
echo "::group::gnugo"
if curl -fsSL -o "$WORK/gnugo.tar.gz" https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz &&
   tar -C "$WORK" -xzf "$WORK/gnugo.tar.gz" &&
   perl -0pi -e 's/^  int gap = nel;$/  int gap = nel;\n  if (nel < 2) return;/m' "$WORK/gnugo-3.8/utils/gg_utils.c" &&
   grep -q 'if (nel < 2) return;' "$WORK/gnugo-3.8/utils/gg_utils.c" &&
   (cd "$WORK/gnugo-3.8" && CFLAGS="-O2 -fcommon" ./configure --without-readline >/dev/null &&
    make -j"$JOBS"); then
  cp "$WORK/gnugo-3.8/interface/gnugo" "$OUT/gnugo-macos-arm64"
  echo "gnugo 3.8 macos https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz" >> "$OUT/sources-macos.txt"
fi
echo "::endgroup::"
done_one gnugo "$OUT/gnugo-macos-arm64"

{
  echo "### macOS engines"
  echo
  echo "| Engine | Platform | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
