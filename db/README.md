# bc-db

The database engine of [BoardCraft](https://boardcraft.me): keep, list,
search and explore game records of 18 board games from the command line, or
from another program through JSON.

Chess, chess variants (960, Capablanca, crazyhouse, three-check, king of the
hill, atomic, antichess, horde, racing kings), shatranj, makruk, chaturanga,
go (9, 13, 19), shogi, xiangqi, janggi, Turkish draughts, checkers,
international draughts, mangala, kalah, oware, nine men's morris, hnefatafl,
tablut, brandubh, alquerque, fanorona, fox and geese, konane and gomoku.

```
bc-db import masters games.pgn more/ archive.pgn.zst
bc-db ls masters --sort elo
bc-db search masters --player carlsen --won --from 2015
bc-db search masters --moves "e4 c5 Nf3 d6" --elo 2600 --both
bc-db tree masters --moves "1. d4 Nf6 2. c4 e6"
bc-db show masters 12 --at 40
bc-db edit masters 12 --result 1-0 --tag Site=Ankara
bc-db dedupe masters --yes
bc-db export masters wins.pgn --player carlsen --won
bc-db board --rules shogi --moves "7g7f 3c3d" --legal
```

`bc-db help` lists every command and filter.

## Install

```
cargo install bc-db
pip install bc-db
npm install -g bc-db
```

or take `bc-db-<platform>` from a
[release](https://github.com/kotan-tech/boardcraft-engines/releases/latest).
`cargo` compiles SQLite and needs a C compiler. Version 0.1.27 of `bc-engine`
brought `bc-db` too: update `bc-engine` first if you have that one.

## Files

It reads PGN, PDN, SGF, KIF, KI2, CSA, USI lines and the PSQ files of gomoku
programs; folders of them, and `.zst`, `.gz`, `.tgz` and `.zip`. Every move is played
through the rules of its game; a record that does not fit is refused and the
reason is given (`--partial` keeps it up to the wrong move). It writes PGN,
PDN, SGF, KIF and JSON lines.

A database is one SQLite file (`.bcdb`) in the folder of the BoardCraft
Engines app; `BCE_HOME` or `--dir` sets another one. Positions are indexed, so
a position is found whatever the order of the moves: every ply in databases up
to 20,000 games, the first 30 plies after that (`reindex --depth N`, or
`--deep` to play through every game). Deleted games go to a trash first.

## For programs

Every command answers in JSON with `--json`. `bc-db serve` reads one question
a line and answers each with one line:

```
{"id": 1, "args": ["tree", "masters", "--moves", "e4 e5"]}
{"id": 1, "ok": true, "result": {"total": 1200, "moves": [...]}}
```

GPL-3.0-or-later. The opening names are from the CC0
[chess-openings](https://github.com/lichess-org/chess-openings) collection.
