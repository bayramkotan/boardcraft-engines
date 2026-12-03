# BoardCraft Engines

Downloads chess, shogi, xiangqi, go and draughts engines and runs them for
[BoardCraft](https://bayramkotan.com). Install an engine here and BoardCraft
finds it by itself.

- **Android**: the app's engine server runs the installed engines; BoardCraft
  talks to it on `127.0.0.1:47811` (`list`, `run <id>`).
- **Linux / Windows**: BoardCraft reads the list of installed engines from
  `registry.json` in `~/.local/share/boardcraft-engines/` or
  `%APPDATA%\boardcraft-engines\` and starts them itself.

The engines in the releases are built from their official sources without
changes by `native/build_engines.sh`:

| Engine | Games | Licence | Source |
|---|---|---|---|
| Stockfish 19 | chess | GPL-3.0 | https://github.com/official-stockfish/Stockfish/tree/sf_19 |
| Fairy-Stockfish 14 | shogi, xiangqi | GPL-3.0 | https://github.com/fairy-stockfish/Fairy-Stockfish/tree/fairy_sf_14 |
| Pikafish | xiangqi | GPL-3.0 (network: no commercial use) | https://github.com/official-pikafish/Pikafish |
| RubiChess | chess | GPL-3.0 | https://github.com/Matthies/RubiChess |
| Berserk | chess | GPL-3.0 | https://github.com/jhonnold/berserk |
| Ethereal | chess | GPL-3.0 | https://github.com/AndyGrant/Ethereal |
| Obsidian | chess | GPL-3.0 | https://github.com/gab8192/Obsidian |
| Stormphrax | chess | GPL-3.0 | https://github.com/Ciekce/Stormphrax |
| Koivisto | chess | GPL-3.0 | https://github.com/Luecx/Koivisto |
| Caissa | chess | MIT | https://github.com/Witek902/Caissa |
| Leela Chess Zero (CPU, T1 network) | chess | GPL-3.0 | https://github.com/LeelaChessZero/lc0 |
| Maia 1100 / 1500 / 1900 (on Lc0) | chess | GPL-3.0 | https://github.com/CSSLab/maia-chess |

Stockfish, Fairy-Stockfish and Pikafish are built for Android, Linux and
Windows; the newer engines for Linux and Windows (Lc0 and Maia for Linux
for now). Each release carries `builds.json`, the list of files that really
built, and `sources.txt`, the commit each engine was built from; the app
only offers what is in `builds.json`.

Engines whose licence does not allow redistribution are never put in the
releases; the catalogue points to their authors' own downloads.

The Android app targets API level 28 on purpose: newer targets cannot run
programs an app downloads. It is published here (and later on F-Droid),
not on Google Play.

Licence: GPL-3.0 (see LICENSE).
