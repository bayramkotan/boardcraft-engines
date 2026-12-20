#!/usr/bin/env bash
# Builds, on Windows, the engines the Linux job cannot cross-compile for
# windows-x64: Lc0 (also for the Maia networks), KataGo and GNU Go, from
# the same unmodified sources as on the other platforms:
#   Lc0     the release tag the Android and macOS builds use, CPU with
#           Eigen, through meson
#   KataGo  the Eigen CPU backend through CMake
#   GNU Go  3.8 with the same one-line fix in its sort (build_engines.sh)
# All static (MinGW-w64 GCC), so the .exe needs no DLL next to it. Their
# networks and data files come from the Linux job and serve every
# platform.
#
# Run in MSYS2's MINGW64 shell with mingw-w64-x86_64 gcc, cmake, meson,
# ninja, eigen3 and zlib (the release workflow's engines-windows job):
#   native/build_windows.sh <output dir>
# A failing build is reported and skipped; the script never fails.

set -u
OUT="$(mkdir -p "${1:-out}" && cd "${1:-out}" && pwd)"
WORK="$(mktemp -d)"
JOBS="$(nproc 2>/dev/null || echo 4)"
SUMMARY=()

done_one() { # engine asset
  if [ -s "$2" ]; then
    strip "$2" 2>/dev/null || true
    SUMMARY+=("| $1 | windows-x64 | $(du -h "$2" | cut -f1) |")
  else
    rm -f "$2"
    echo "::warning::$1 for windows-x64 failed to build"
    SUMMARY+=("| $1 | windows-x64 | failed |")
  fi
}

# Lc0
echo "::group::lc0"
if git clone -q --depth 1 --branch v0.32.1 --recurse-submodules \
     https://github.com/LeelaChessZero/lc0 "$WORK/lc0" &&
   (cd "$WORK/lc0" && meson setup build --buildtype release -Ddefault_library=static \
      -Dopenblas=false -Dgtest=false -Dopencl=false -Ddnnl=false -Donednn=false \
      -Dpython_bindings=false -Dcudnn=false -Dplain_cuda=false -Ddx=false \
      -Donnx=false -Dnative_arch=false -Dispc=false \
      "-Dcpp_link_args=-static" &&
    ninja -C build lc0); then
  cp "$WORK/lc0/build/lc0.exe" "$OUT/lc0-windows-x64.exe"
  echo "lc0 windows v0.32.1" >> "$OUT/sources-windows.txt"
fi
echo "::endgroup::"
done_one lc0 "$OUT/lc0-windows-x64.exe"

# KataGo
echo "::group::katago"
if git clone -q --depth 1 https://github.com/lightvector/KataGo "$WORK/katago" &&
   cmake -S "$WORK/katago/cpp" -B "$WORK/katago/build" -G Ninja -DUSE_BACKEND=EIGEN \
     -DNO_GIT_REVISION=1 -DNO_LIBZIP=1 -DCMAKE_BUILD_TYPE=Release \
     "-DCMAKE_EXE_LINKER_FLAGS=-static" &&
   ninja -C "$WORK/katago/build" katago; then
  cp "$WORK/katago/build/katago.exe" "$OUT/katago-windows-x64.exe"
  git -C "$WORK/katago" log -1 --format="katago windows %H %ci" >> "$OUT/sources-windows.txt"
fi
echo "::endgroup::"
done_one katago "$OUT/katago-windows-x64.exe"

# GNU Go
echo "::group::gnugo"
if curl -fsSL -o "$WORK/gnugo.tar.gz" https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz &&
   tar -C "$WORK" -xzf "$WORK/gnugo.tar.gz" &&
   sed -i 's/^  int gap = nel;$/  int gap = nel;\n  if (nel < 2) return;/' "$WORK/gnugo-3.8/utils/gg_utils.c" &&
   grep -q 'if (nel < 2) return;' "$WORK/gnugo-3.8/utils/gg_utils.c" &&
   (cd "$WORK/gnugo-3.8" && CFLAGS="-O2 -fcommon" LDFLAGS="-static" \
      ./configure --without-readline >/dev/null && make -j"$JOBS"); then
  cp "$WORK/gnugo-3.8/interface/gnugo.exe" "$OUT/gnugo-windows-x64.exe"
  echo "gnugo 3.8 windows https://ftp.gnu.org/gnu/gnugo/gnugo-3.8.tar.gz" >> "$OUT/sources-windows.txt"
fi
echo "::endgroup::"
done_one gnugo "$OUT/gnugo-windows-x64.exe"

{
  echo "### Windows engines"
  echo
  echo "| Engine | Platform | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
