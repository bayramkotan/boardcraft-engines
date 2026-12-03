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

Engines whose licence does not allow redistribution are never put in the
releases; the catalogue points to their authors' own downloads.

The Android app targets API level 28 on purpose: newer targets cannot run
programs an app downloads. It is published here (and later on F-Droid),
not on Google Play.

Licence: GPL-3.0 (see LICENSE).
