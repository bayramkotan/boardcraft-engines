# bc-engines

BoardCraft Engines from the command line: install, update and run strong
game engines on Windows, Linux and macOS.

```
bc-engines list                 # engines for this computer
bc-engines install stockfish    # download, check (SHA-256) and install
bc-engines install --all
bc-engines update               # newer builds of the installed engines
bc-engines run stockfish        # start it here (UCI, USI, GTP...)
bc-engines path katago          # the launcher to give Sabaki, Cute Chess, Arena...
bc-engines remove gnugo
```

Chess (Stockfish, Lc0 + Maia, Berserk, Ethereal, ...), chess variants and
shogi (Fairy-Stockfish), xiangqi (Pikafish), go (KataGo, GNU Go), mancala
and more. The list comes from the
[catalogue](https://github.com/kotan-tech/boardcraft-engines/blob/main/catalog.json),
so new engines arrive without a new version.

Install it any of these ways:

```
cargo install bc-engines
pip install bc-engines
npm install -g bc-engines
```

Engines go to the same folder as the BoardCraft Engines app
(`~/.local/share/boardcraft-engines`, `%APPDATA%\boardcraft-engines`,
`~/Library/Application Support/boardcraft-engines`; `BCE_HOME` sets
another), so [BoardCraft](https://boardcraft.me) and the app find them.

GPL-3.0-or-later · each engine keeps its own licence (`bc-engines info <id>`).
https://github.com/kotan-tech/boardcraft-engines
