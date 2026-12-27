# bc-engine

BoardCraft Engines from the command line: install, update and run strong
game engines on Windows, Linux, macOS and FreeBSD.

```
bc-engine list                  # engines for this computer
bc-engine install stockfish     # download, check (SHA-256) and install
bc-engine install --all
bc-engine update                # newer builds of the installed engines
bc-engine run stockfish         # start it here (UCI, USI, GTP...)
bc-engine path katago           # the launcher to give Sabaki, Cute Chess, Arena...
bc-engine add-path stockfish    # then just type: stockfish
bc-engine remove gnugo
```

**Engines by name.** `bc-engine add-path <id>...` (or `--all`) puts a
small launcher for each engine on PATH (`~/.local/bin`; on Windows
`%APPDATA%\boardcraft-engines\path`, added to your PATH once), so
`stockfish`, `katago` or `gnugo` start from any terminal. It first looks
for other programs of the same name: a system Stockfish is never replaced
or hidden, it says where that one is and suggests `--as <name>` (or
`--force`). `bc-engine add-path --list` shows them, `remove-path` takes
them away; updating or removing an engine updates its launcher.

Chess (Stockfish, Lc0 + Maia, Berserk, Ethereal, ...), chess variants and
shogi (Fairy-Stockfish), xiangqi (Pikafish), go (KataGo, GNU Go), mancala
and more. The list comes from the
[catalogue](https://github.com/kotan-tech/boardcraft-engines/blob/main/catalog.json),
so new engines arrive without a new version.

**Game databases.** The package also brings `bc-db`: import, list, search
and explore records of 18 board games (PGN, PDN, SGF, KIF, CSA).

```
bc-db import masters games.pgn
bc-db search masters --player carlsen --won
bc-db tree masters --moves "e4 c5"
bc-db help
```

Install it any of these ways:

```
cargo install bc-engine
pip install bc-engine
npm install -g bc-engine
```

Engines go to the same folder as the BoardCraft Engines app
(`~/.local/share/boardcraft-engines`, `%APPDATA%\boardcraft-engines`,
`~/Library/Application Support/boardcraft-engines`; `BCE_HOME` sets
another), so [BoardCraft](https://boardcraft.me) and the app find them.

GPL-3.0-or-later · each engine keeps its own licence (`bc-engine info <id>`).
https://github.com/kotan-tech/boardcraft-engines
