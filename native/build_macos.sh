#!/usr/bin/env bash
# Builds the engines BoardCraft Engines offers on macOS (Apple silicon):
# its own BoardCraft Mancala and BoardCraft Shatranj, and Stockfish 19 from
# its official source. Run on a macOS machine (the release workflow's
# macos job): native/build_macos.sh <output dir>
# A failing build is reported and skipped; the script never fails.

set -u
OUT="$(mkdir -p "${1:-out}" && cd "${1:-out}" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
SUMMARY=()

for own in "bc-mancala mancala" "bc-shatranj shatranj" "bc-classics classics"; do
  read -r engine src <<<"$own"
  if clang -O2 -std=gnu11 -pthread -o "$OUT/$engine-macos-arm64" "$HERE/bcengines/$src.c"; then
    strip "$OUT/$engine-macos-arm64" 2>/dev/null || true
    SUMMARY+=("| $engine | macos-arm64 | $(du -h "$OUT/$engine-macos-arm64" | cut -f1) |")
  else
    SUMMARY+=("| $engine | macos-arm64 | failed |")
  fi
done

if git clone -q --depth 1 --branch sf_19 https://github.com/official-stockfish/Stockfish "$WORK/stockfish" &&
   (cd "$WORK/stockfish/src" && make -j"$(sysctl -n hw.ncpu)" build ARCH=apple-silicon COMP=clang); then
  cp "$WORK/stockfish/src/stockfish" "$OUT/stockfish-macos-arm64"
  strip "$OUT/stockfish-macos-arm64" 2>/dev/null || true
  SUMMARY+=("| stockfish | macos-arm64 | $(du -h "$OUT/stockfish-macos-arm64" | cut -f1) |")
else
  SUMMARY+=("| stockfish | macos-arm64 | failed |")
fi

{
  echo "### macOS engines"
  echo
  echo "| Engine | Platform | Size |"
  echo "|---|---|---|"
  printf '%s\n' "${SUMMARY[@]}"
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
rm -rf "$WORK"
exit 0
