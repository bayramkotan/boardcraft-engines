<div align="center">

<img src="tool/icon_1024.png" width="148" alt="BoardCraft Engines">

# BoardCraft Engines

**Strong game engines, one tap away, for [BoardCraft](https://boardcraft.me).**

Chess · Shogi · Xiangqi · Janggi · Go · Shatranj · Makruk · Mangala · Kalah · Oware

[![Licence: GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-2f6b52?style=flat-square)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/kotan-tech/boardcraft-engines?style=flat-square&color=c9a227&label=release)](https://github.com/kotan-tech/boardcraft-engines/releases/latest)
![Android](https://img.shields.io/badge/Android-arm64%20%7C%20x64-3ddc84?style=flat-square&logo=android&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-x64-fcc624?style=flat-square&logo=linux&logoColor=black)
![Windows](https://img.shields.io/badge/Windows-x64-0078d4?style=flat-square&logo=windows&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-Apple%20silicon-111111?style=flat-square&logo=apple&logoColor=white)

[Screenshots](#screenshots) · [Download](#download) · [Engines](#the-engines) · [Other GUIs](#using-the-engines-in-other-guis) · [How it works](#how-it-works) · [Our own engines](#our-own-engines) · [Build](#building-from-source)

</div>

---

BoardCraft Engines is a small, open companion app. It downloads the best
open-source engines for every game BoardCraft plays, keeps them up to date
and runs them for BoardCraft. **Install an engine here and BoardCraft finds
it by itself** — no paths, no configuration.

- **Every game is its own board** — pick a board on the shelf and see its
  engines; each engine's page has the board alive with a few moves of play.
- **Curated catalogue** — 21 engines, each with its author, licence and a
  link to the exact source it was built from.
- **Built here, from official sources** — every program in the releases is
  compiled by this repository's GitHub Actions from the unmodified upstream
  code, for Android, Linux and Windows.
- **Our own engines** — BoardCraft Mancala, BoardCraft Shatranj, BoardCraft Classics
  and BoardCraft Draughts, written for games no other open engine covers well.
- **Game databases** — keep, list, search and explore your games on every
  board: PGN, PDN, SGF, KIF and CSA files in, an opening tree on the board,
  statistics and players ([more](#game-databases-bc-db)).
- **Updates and checks** — when a newer build is published, the engine's
  row shows *Update*; every download is checked against the SHA-256 the
  release publishes.
- **Every option** — each engine's own options (Hash, Threads, MultiPV,
  Skill Level, network files…) read from the engine itself and edited on
  its page; changed values go into the registry, so BoardCraft and any GUI
  reading it start the engine with them. Its own speed test (*bench*)
  measures this device.
- **Console** — an analysis board for all 18 games: play a move on the
  board or paste a position, press *Analyse*, and the lines the engine
  thinks about are drawn as arrows with their score, depth and speed. Every
  line sent and received is there too, with ready-made commands.
- **Learn** — fourteen lessons, from what an engine is to UCI, USI, GTP and
  the mancala and old-games protocols, reading the analysis, options, thinking time,
  networks, Android and engine matches.
- **Other apps, step by step** — exact steps for 18 programs (Arena, Cute
  Chess, BanksiaGUI, En Croissant, Nibbler, Lucas Chess, ChessBase,
  DroidFish, ShogiGUI, Sabaki, KaTrain…), with the program and arguments
  ready to copy.
- **Your own engines** — on a computer, add any engine program; it joins
  the registry and the console like the others.
- **Seventeen languages, your colours** — English, Türkçe, Deutsch, Español,
  Français, Italiano, Português, Русский, 日本語, 中文, العربية, فارسی, اردو,
  हिन्दी, Bahasa Indonesia, Azərbaycanca, 한국어, with the pages turned from
  right to left for Arabic, Persian and Urdu; system, dark or light
  look with nine colours; on a wide screen the list and the engine's page
  stand side by side.
- **Gentle on your phone** — on Android the engine server asks before it
  starts, stops with one tap (in the app or the notification) and stops by
  itself after ten idle minutes.

## Screenshots

<!-- shots:start -->
<p align="center">
  <img src="docs/screenshots/engines-desktop.png" width="98%" alt="On a computer: the shelf of boards, the engines and an engine's page">
  <img src="docs/screenshots/engines-databases.png" width="98%" alt="A game database: the opening tree on the board">
</p>
<p align="center">
  <img src="docs/screenshots/engines-home-dark.png" width="24%" alt="The engines">
  <img src="docs/screenshots/engines-engine.png" width="24%" alt="An engine's page">
  <img src="docs/screenshots/engines-console.png" width="24%" alt="The console: the moves an engine thinks about">
  <img src="docs/screenshots/engines-learn.png" width="24%" alt="Learn">
</p>
<p align="center">
  <img src="docs/screenshots/engines-home-light.png" width="24%" alt="The light theme">
  <img src="docs/screenshots/engines-options.png" width="24%" alt="Every option an engine has">
  <img src="docs/screenshots/engines-apps.png" width="24%" alt="Other apps, step by step">
  <img src="docs/screenshots/engines-settings.png" width="24%" alt="Settings">
</p>

<sub>The interface of the app with sample data.</sub>
<!-- shots:end -->

## Download

Get the latest build from
[**Releases**](https://github.com/kotan-tech/boardcraft-engines/releases/latest):

| Platform | File |
|---|---|
| Android (arm64, x64) | `boardcraft-engines-vX.Y.Z.apk` |
| Linux x64 | `boardcraft-engines-vX.Y.Z-linux-x64.AppImage` — one file: make it executable and run it; or the folder: `boardcraft-engines-vX.Y.Z-linux-x64.tar.gz` |
| Linux ARM (Raspberry Pi 4/5, ARM laptops) | `boardcraft-engines-vX.Y.Z-linux-arm64.tar.gz` |
| Windows x64 (also runs on Windows ARM) | `boardcraft-engines-vX.Y.Z-windows-x64-portable.exe` — one file, nothing to install; or the folder: `boardcraft-engines-vX.Y.Z-windows-x64.zip` |
| macOS (Apple silicon and Intel) | `boardcraft-engines-vX.Y.Z-macos.zip` — not signed: open it the first time with a right click and *Open* |
| FreeBSD 14 (x64) | no app; the command line program [`bc-engine`](#from-the-command-line-bc-engine-since-0116-0114-and-0115-were-named-bc-engines) installs and runs every engine |

> **Android:** the app targets API level 28 on purpose — newer targets may
> not run programs an app downloads (Termux works the same way). That is why
> it is published here, and later on F-Droid, rather than on Google Play.
>
> **From 0.1.29 or older:** since 0.1.30 the Android app has a new id
> (`tech.kotan.boardcraft_engines`), so it installs beside the old one.
> Remove the old app; the engines are downloaded again.

## The engines

Every engine is built for every platform:

| | x64 | ARM (arm64) |
|---|:-:|:-:|
| Android | ✅ | ✅ |
| Linux | ✅ | ✅ |
| Windows | ✅ | ✅ |
| macOS 11 or newer | ✅ Intel | ✅ Apple silicon |
| FreeBSD 14 | ✅ | ✅ |

| Game | Engine | Licence |
|---|---|---|
| **Chess** | [Stockfish 19](https://github.com/official-stockfish/Stockfish/tree/sf_19) | GPL-3.0 |
| | [RubiChess](https://github.com/Matthies/RubiChess) | GPL-3.0 |
| | [Berserk](https://github.com/jhonnold/berserk) | GPL-3.0 |
| | [Caissa](https://github.com/Witek902/Caissa) | MIT |
| | [Ethereal](https://github.com/AndyGrant/Ethereal) | GPL-3.0 |
| | [Obsidian](https://github.com/gab8192/Obsidian) | GPL-3.0 |
| | [Stormphrax](https://github.com/Ciekce/Stormphrax) | GPL-3.0 |
| | [Koivisto](https://github.com/Luecx/Koivisto) | GPL-3.0 |
| | [Leela Chess Zero](https://github.com/LeelaChessZero/lc0) (CPU, T1 network) 🧠 | GPL-3.0 |
| | [Maia 1100 / 1500 / 1900](https://github.com/CSSLab/maia-chess) — plays like a human 🧠 | GPL-3.0 |
| **Chess variants** (Chess960, Capablanca, Crazyhouse, Three-check, King of the Hill, Atomic, Antichess, Horde, Racing Kings) | Fairy-Stockfish 14 (`UCI_Variant` per game, `UCI_Chess960`) | GPL-3.0 |
| **Shogi** | [Fairy-Stockfish 14](https://github.com/fairy-stockfish/Fairy-Stockfish/tree/fairy_sf_14) | GPL-3.0 |
| **Xiangqi** | [Pikafish](https://github.com/official-pikafish/Pikafish) | GPL-3.0 ¹ |
| | Fairy-Stockfish 14 | GPL-3.0 |
| **Janggi** | Fairy-Stockfish 14 (`UCI_Variant janggi`) | GPL-3.0 |
| **Shatranj · Makruk** | [BoardCraft Shatranj](native/bcengines) | GPL-3.0 |
| | Fairy-Stockfish 14 | GPL-3.0 |
| **Mangala · Kalah · Oware** | [BoardCraft Mancala](native/bcengines) | GPL-3.0 |
| **Chaturanga** | BoardCraft Shatranj · Fairy-Stockfish 14 | GPL-3.0 |
| **Nine men's morris · Hnefatafl · Alquerque · Fanorona · Fox and geese · Konane · Gomoku** | [BoardCraft Classics](native/bcengines) | GPL-3.0 |
| **Turkish draughts · Checkers** | [BoardCraft Draughts](native/bcengines) | GPL-3.0 |
| **International draughts** | [Scan 3.1](https://github.com/rhalbersma/scan) | GPL-3.0 |
| | BoardCraft Draughts | GPL-3.0 |
| **Go** | [KataGo](https://github.com/lightvector/KataGo) (CPU, b6 network) 🧠 | MIT |
| | [GNU Go 3.8](https://www.gnu.org/software/gnugo/) | GPL-3.0 |

🧠 a neural network that learned by itself · ¹ Pikafish's network has its
own licence and forbids commercial use.

Linux x64, Windows x64 and Android are built on Linux
(`native/build_engines.sh`), Apple silicon on a Mac
(`native/build_macos.sh`), and everything else on Linux with Zig's C/C++
compiler, which carries the headers and libraries of every system
(`native/build_cross.sh`), Lc0, KataGo and GNU Go for Linux x64 too, so
that they start on any Linux with glibc 2.28 or newer. Obsidian and Koivisto are written with SSE
instructions only; on ARM the open
[sse2neon](https://github.com/DLTcollab/sse2neon) header turns those into
NEON ones, and both search exactly the same positions as on x64. x64 builds
need a processor with AVX2 (since about 2013); Android x64 needs SSE4.1.

Before a release is published, every program is started on its own system
and asked for a move in each of its games (`tool/smoke.py`): Linux, Windows
and macOS on x64 and ARM, and FreeBSD x64 in a virtual machine. One that
does not answer is left out. Android and FreeBSD ARM builds are not tried
this way.

RubiChess is built from its latest release (20240817), the version the
rating lists know. GNU Go gets one fix in its own sort routine (sorting no
elements made its end pointer wrap): built with clang, as on Android, it
otherwise stopped at its first move with "You stepped on a bug".
Scan is told on its command line where its evaluation file is, needs no
`scan.ini` and leaves its opening book out ([`native/scan.sh`](native/scan.sh));
its play is not changed.

Every release carries `builds.json` (the files that really built — the app
only offers those) and `sources.txt` (the commit each engine came from).
Engines whose licence does not allow redistribution are never put in the
releases; the catalogue points to their authors' own downloads.

### From the command line: `bc-engine` (since 0.1.16; 0.1.14 and 0.1.15 were named bc-engines)

The same engines without the app, on Windows, Linux, macOS and FreeBSD:

```
cargo install bc-engine         # or: pip install bc-engine / npm install -g bc-engine
bc-engine list                  # engines for this computer
bc-engine install stockfish     # or: bc-engine install --all
bc-engine update
bc-engine run stockfish         # start it here
bc-engine path katago           # the launcher to give another GUI
bc-engine add-path stockfish    # then just type stockfish
```

It uses the app's catalogue, folder, `registry.json` and launchers, so
BoardCraft and the app see what it installs (and the other way round).
Written in Rust, in [`cli/`](cli/); each release also has the programs as
`bc-engine-<platform>`: linux-x64, linux-arm64, windows-x64.exe,
windows-arm64.exe, macos-arm64, macos-x64 and freebsd-x64. On FreeBSD:

```
fetch https://github.com/kotan-tech/boardcraft-engines/releases/latest/download/bc-engine-freebsd-x64
chmod +x bc-engine-freebsd-x64
./bc-engine-freebsd-x64 install stockfish
```

### Game databases: `bc-db`

The **Databases** page of the app, and the same thing as a program of its
own: `cargo install bc-db`, `pip install bc-db`, `npm install -g bc-db`, or
`bc-db-<platform>` from a release.

```
bc-db import masters games.pgn archive.pgn.zst   # PGN PDN SGF KIF KI2 CSA USI PSQ, zip gz tgz zst
bc-db search masters --player carlsen --won --from 2015
bc-db search masters --moves "e4 c5 Nf3 d6" --elo 2600 --both
bc-db tree masters --moves "1. d4 Nf6 2. c4 e6"  # what was played and who won
bc-db show masters 12 --at 40
bc-db board --rules xiangqi --moves "h2e2" --legal   # a position and its legal moves
bc-db help                                       # everything else
```

18 games with their variants; every move is checked by the rules of its game.
A database is one SQLite file in the app's folder. Written in Rust, in
[`db/`](db/README.md). The games in `assets/games/` (ready databases of the
app) are our engines playing against themselves.

## Using the engines in other GUIs

Every engine is an ordinary console program: any GUI that speaks its
protocol can use it. In the app, **Assistant** on the Engines page asks
which program you use and which engine, then shows that program's steps
with the engine's path ready to copy; **Compare engines** shows the
engines' ratings, the difference between any two and the expected score. In the app, an engine's page has **Connect** (its
exact path, command line, options and a first session, with copy buttons)
and **Other apps** (step-by-step guides for 18 programs).

**The quickest way: launchers (since 0.1.5).** On Linux, Windows and
macOS the app keeps one small launcher per installed engine in a single
folder: `bin/<id>` (`bin\<id>.cmd` on Windows) next to the `engines`
folder. Point any GUI at the launcher: its path never changes when the
engine is updated, and it starts the engine in its own folder with the
arguments it needs (KataGo's network and configuration). The engine's
page shows the launcher under **Use in other programs**, with a copy
button; Settings shows the folder and can turn launchers off.

**1. Find the program**

| System | Path |
|---|---|
| Linux, FreeBSD | `~/.local/share/boardcraft-engines/engines/<id>/<id>` |
| Windows | `%APPDATA%\boardcraft-engines\engines\<id>\<id>.exe` |
| macOS | `~/Library/Application Support/boardcraft-engines/engines/<id>/<id>` |
| Android | run by the engine server (below) |

`registry.json` next to the `engines` folder lists every installed engine
with its path, protocol, options and arguments.

**2. Try it in a terminal**

```console
$ ~/.local/share/boardcraft-engines/engines/stockfish/stockfish
uci
id name Stockfish 19
uciok
position startpos moves e2e4
go movetime 1000
info depth 21 score cp -27 ... pv c7c5 g1f3
bestmove c7c5
```

```powershell
PS> & "$env:APPDATA\boardcraft-engines\engines\stockfish\stockfish.exe"
```

**3. Add it to your GUI** — new engine, choose the program, pick the
protocol, add the arguments and options the app shows:

| Protocol | Games | GUIs |
|---|---|---|
| UCI | chess | [Arena](http://www.playwitharena.de), [Cute Chess](https://github.com/cutechess/cutechess), [BanksiaGUI](https://banksiagui.com), [Lucas Chess](https://lucaschess.pythonanywhere.com), [En Croissant](https://encroissant.org), [Nibbler](https://github.com/rooklift/nibbler), [Scid vs. PC](https://scidvspc.sourceforge.net) |
| UCI + `UCI_Variant` | shatranj, makruk, xiangqi | [Cute Chess](https://github.com/cutechess/cutechess) (variants), [PyChess](https://pychess.github.io) |
| UCI (Pikafish) | xiangqi | [VinXiangQi](https://github.com/Vincentzyx/VinXiangQi) |
| USI | shogi | [Shogidokoro](http://shogidokoro.starfree.jp), [ShogiGUI](http://shogigui.siganus.com), [Electron Shogi](https://github.com/sunfish-shogi/electron-shogi) |
| GTP | go | [Sabaki](https://sabaki.yichuanshen.de), [Lizzie](https://github.com/featurecat/lizzie), [KaTrain](https://github.com/sanderland/katrain), [GoGui](https://github.com/Remi-Coulom/gogui) |
| UCI (Android) | chess | [DroidFish](https://github.com/peterosterlund2/droidfish): put the Android build in `DroidFish/uci` |

Options matter: Fairy-Stockfish needs `UCI_Variant` (`shogi`, `xiangqi`,
`janggi`, `shatranj`, `makruk`), Pikafish its `EvalFile`, KataGo its arguments
`gtp -model … -config …` — all shown under **Connect** and in
`registry.json`.

**On Android** only the app that downloaded a program may run it, so the
engine server does: connect to `127.0.0.1:47811` on the same device and
send `run <id>`; after `ok` the connection *is* the engine. From Termux:

```console
$ nc 127.0.0.1 47811
run stockfish
ok
uci
...
```

`list` returns `registry.json`. Any Android GUI can do the same over a
socket — BoardCraft does exactly this.

## Settings

Language (ten languages or the system's), theme (system, light, dark or
black for OLED screens), accent colour (nine), text size, density; whether
the catalogue is fetched at start and whether closed-source engines are
shown; **engine defaults** (Threads and Hash for every engine that has
them, unless it has its own value on its options page; they go into
`registry.json` for BoardCraft); launchers for other programs; the
console's text size and time stamps; and a reset of all of them.

Downloads go into a fresh folder and replace the installed engine only
when they are complete and checked, so a failed update leaves the old
engine working; a dropped connection is tried again (and resumed where
the server allows it).

## How it works

```mermaid
flowchart LR
    C[catalog.json] -->|engines, games, licences| A[BoardCraft Engines]
    R[GitHub Releases] -->|programs and networks| A
    A -->|registry.json| D[BoardCraft on Linux / Windows]
    A -->|engine server 127.0.0.1:47811| M[BoardCraft on Android]
```

**Linux and Windows.** The app writes `registry.json` — the installed
engines, their games, protocols and options — and BoardCraft starts the
programs itself:

| System | Folder |
|---|---|
| Linux | `$XDG_DATA_HOME/boardcraft-engines/` or `~/.local/share/boardcraft-engines/` |
| Windows | `%APPDATA%\boardcraft-engines\` |

**Android.** Only the app that downloaded a program may run it, so
BoardCraft Engines runs a small foreground service on `127.0.0.1:47811`
(this device only). A client sends one line:

| Command | Answer |
|---|---|
| `list` | `registry.json`, then the connection closes |
| `run <id>` | `ok`, then the engine's input and output are joined to the connection until either side closes |

BoardCraft starts the service when it needs an engine; you can stop it at
any time.

### Protocols

| Id | Games | Speaks |
|---|---|---|
| `uci` | chess | UCI |
| `usi` | shogi | USI (SFEN positions) |
| `uciXiangqi` | xiangqi | UCI with Pikafish's ranks 0–9 |
| `uciFairy` | xiangqi, shatranj, makruk, chessvariants | UCI with `UCI_Variant` (Fairy-Stockfish, BoardCraft Shatranj) |
| `uciMancala` | mangala, kalah, oware | BoardCraft Mancala's UCI style protocol (below) |
| `uciBoard` | morris, hnefatafl, alquerque, fanorona, foxgeese, konane, gomoku | BoardCraft Classics: UCI words with BoardCraft's position codes and move ids (below) |
| `uciBoard` | tr-draughts, checkers, intl-draughts | BoardCraft Draughts, the same way |
| `hub` | intl-draughts | Hub 2 (Scan) |
| `gtp` | go | GTP (KataGo, GNU Go) |

## Our own engines

Small, fast C programs in [`native/bcengines`](native/bcengines), with the
same rules as BoardCraft and checked against them move by move on thousands
of random positions.

Version 2.0 of all three (app 0.1.18) is a new generation. Each has a small
neural network per game ([`net.h`](native/bcengines/net.h): one hidden
layer, integers only, a fraction of a megabyte, built into the program),
trained by [`tool/train/bctrain.c`](tool/train/bctrain.c) on games the
engine played against itself; no outside games or engines were used. Fox
and geese is still judged by hand: a network did not beat it.

| Game | Against the previous version | 95% |
|---|---|---|
| Shatranj | +458 Elo | +357 to +675 |
| Makruk | +436 | +352 to +585 |
| Chaturanga | +458 | +348 to +733 |
| Mangala | +70 | +39 to +103 |
| Kalah | +83 | +49 to +118 |
| Oware | +759 | from +627 |
| Gomoku | +117 | +52 to +192 |
| Nine men's morris | +191 | +127 to +269 |
| Hnefatafl | +84 | +51 to +119 |
| Alquerque | +75 | +47 to +104 |
| Fanorona | +137 | +92 to +186 |
| Fox and geese (13 / 17 geese) | +26 / +84 | +7 to +46 / +51 to +119 |
| Konane | +168 | +100 to +253 |

(60 to 120 games each, 40 ms a move, one thread.)

Version 2.1 of BoardCraft Classics and BoardCraft Mancala (app 0.1.20)
thinks on several processor cores (`Threads`, 1 to 64; the app picks half
of the cores, up to four). Gomoku reads the board about two and a half
times as fast and searches for wins by fours and open threes; nine men's
morris has a new network.

| Game | 2.1 against 2.0, one thread | 95% | Games |
|---|---|---|---|
| Gomoku | +165 Elo | +122 to +213 | 240 |
| Gomoku, exactly five | +120 | +73 to +171 | 160 |
| Nine men's morris | +108 | +66 to +152 | 160 |

(80 ms a move and even openings in gomoku, 40 ms in morris.) The other
games play as they did in 2.0 on one thread. The gain from more threads
has not been measured yet.

`tool/match.py` plays these matches: pairs of games from the same random
opening with the colours changed, so luck in the opening cancels out.

### BoardCraft Mancala

Turkish **mangala** (Turkish Intelligence and Mind Games Federation rules),
**Kalah** (6 pits, 4 stones) and **Oware / Awale** (Abapa rules).
Alpha-beta with principal variation search, a hash table and late move
reductions; extra turns are read as the same side moving again. In mangala
and kalah every position with 14 stones or fewer in the pits comes from a
table made at the start (about four seconds in the background, while the
engine already plays), so the ending is exact; a line proven to the end is
reported as `info string solved`.

```text
uci
setoption name UCI_Variant value oware      # mangala | kalah | oware
setoption name MultiPV value 3              # 1-6
setoption name Skill Level value 20         # 0-20
setoption name Threads value 4              # 1-64
position fen 4,4,4,4,4,4,0,4,4,4,4,4,4,0 w 0 moves 3 6
go movetime 1000
info depth 14 multipv 1 score cp 156 nodes 2862390 pv 6 1 4 6 ...
bestmove 6
```

- **Position:** 14 counts — the first player's pits from his left (0–5),
  his store (6), the second player's pits from his left (7–12), his store
  (13) — then `w`/`b` and the plies since the last capture.
- **Moves:** the pit number 1–6, counted from the mover's left.
- **Scores:** centi-stones for the side to move; `score mate n` is a won
  (negative: lost) game.

### BoardCraft Shatranj

**Shatranj** (medieval Arabic chess), **makruk** (Thai chess)
and **chaturanga** over UCI, with Fairy-Stockfish's FEN letters — shatranj
`K Q(firzan) B(alfil) N R P`, makruk `K M(met) S(khon) N R P`. It knows the
bare-king rule, stalemate as a win in shatranj and a draw in makruk, the
70-move rule and makruk's counting rules. Since 2.0: bitboards, several
threads (`Threads`), `Ponder`, null move, singular extensions, static
exchange evaluation, continuation and correction history. It answers every
kind of `go` (clock, `nodes`, `mate`, `ponder`, `byoyomi`), and sees
repetitions also when a program sends only positions.

**Measured strength.** `tool/elo_anchor.py` plays the engine against
Fairy-Stockfish 14 weakened with `UCI_Elo` (anchored to the CCRL list), at
6 s + 0.06 s a game, random openings played with both colours; the rating
is the maximum-likelihood fit over all levels. Fairy-Stockfish ran without
NNUE (classical evaluation), so the scale is approximate.

| Game | Elo | 95% | Games |
|---|---|---|---|
| Shatranj | 3117 | 2998–3260 | 72 |
| Makruk | 3061 | 2953–3186 | 72 |
| Chaturanga | 3130 | 3008–3278 | 72 |

BoardCraft Shatranj 1.4.1 measured 2518, 2402 and 2443 the same way.
Fairy-Stockfish's `UCI_Elo` ends at 2850, so ratings above it are
extrapolated.

### BoardCraft Classics

Seven old games with BoardCraft's own rules: **nine men's morris**
(flying with three men), **hnefatafl** (Fetlar rules on 11 x 11, and the
same rules on tablut's 9 x 9 and brandubh's 7 x 7), **alquerque**,
**fanorona** (approach and withdrawal, chains), **fox and geese** (13 or 17 geese),
**konane** (8 x 8) and **gomoku** (freestyle and exactly five). Principal
variation search with a hash table, history, late move reductions and a
capture search at the horizon. Gomoku has its own search: every line of
the board is read from pattern tables, and a win by continuous fours is
followed to its end, many moves deep, as is one by fours and open threes.
`result` prints -2 (going on), -1 (drawn) or the
winning side, for match scripts.

```text
uci
setoption name UCI_Variant value morris      # morris | hnefatafl | tablut | brandubh | alquerque | fanorona | foxgeese | foxgeese17 | konane | gomoku | gomokustd
setoption name Threads value 4               # 1-64
position code 0;7/7/7/7/7/7/7;9;9 moves -1-24
go movetime 1000
info depth 6 multipv 1 score cp 30 nodes 52011 time 412 pv -1-22
bestmove -1-22
```

- **Position:** `<side>;<rows>;<hand0>;<hand1>`: 0 / 1 for the side to
  move, the rows from the top split by `/`, a piece of the first player as
  a capital letter (A = 1, B = 2: the hnefatafl king is `b`), of the second
  as a small one, a run of empty points as its length; morris writes the
  men still in hand after the board.
- A fifth field, the number of quiet plies so far, is optional.
- **Moves:** squares numbered from the top left, row by row, from 0:
  `<from>-<to>`, every stop of a jump (`2-12-22`), `-1` for a man placed
  from the hand, then the taken pieces in ascending order after an `x`
  (`x7.17`).

### BoardCraft Draughts

**Turkish draughts** (`tr-draughts`), **checkers** (American / English,
`checkers`) and **international draughts** on 10 x 10 (`intl-draughts`).
Alpha-beta with a hash table, forced captures followed to their end, late
move reductions and probcut; a hand-made evaluation with a small network
on top that learned from the engine's own games. Positions, moves and
commands are those of BoardCraft Classics; men are `A` / `a`, kings `B` /
`b`. Two more fields may follow the hands: the quiet plies so far and the
plies since the last capture or crowning.

```text
setoption name UCI_Variant value tr-draughts
position code 0;8/aaaaaaaa/aaaaaaaa/8/8/AAAAAAAA/AAAAAAAA/8;; moves 40-32
go movetime 1000
```

BoardCraft plays with the same engine written in Dart. Measured with
`tool/match.py` (60 ms a move) it had 38 wins, 2 draws and no loss
in checkers, and 40 wins of 40 on 10 x 10, against the engine BoardCraft
had before; this program had 3 wins, 12 draws and 25 losses against Scan. Networks:
`native/bcengines/nets/draughts_*.h`, trained with `tool/train/bctrain.c`
on about a million positions of its own games for each kind.

All our engines also answer `d` (show the board), `moves` (legal moves),
`perft <n>` and `bench` (a fixed search that reports `Nodes/second`, as
Stockfish does).

## Building from source

The app is Flutter:

```bash
flutter pub get
flutter test
flutter build linux --release      # or: windows, apk
```

For Android, after `flutter create`, run `python3 tool/setup_android.py`
(service, permissions, API level 28).

The engines are built by [`native/build_engines.sh`](native/build_engines.sh)
— Android NDK, gcc and MinGW-w64 — the same script the release workflow
runs:

```bash
bash native/build_engines.sh out    # every engine it can build lands in out/
```

Our own engines need nothing but a C compiler:

```bash
gcc -O3 -pthread -o bc-mancala  native/bcengines/mancala.c
gcc -O3 -pthread -o bc-shatranj native/bcengines/shatranj.c
gcc -O3 -pthread -o bc-classics native/bcengines/classics.c
gcc -O3 -pthread -o bc-draughts native/bcengines/draughts.c -lm
```

### Adding an engine

Engines come from [`catalog.json`](catalog.json); the app fetches the newest
copy from this repository, so an engine can be added without a new app
version. An entry gives the id, name, author, licence, source, the games it
plays with their protocol and options, the release file of each platform,
optional data files (networks) and command line arguments, and a `build`
stamp that turns on the *Update* button when it changes.

## Licence

BoardCraft Engines and its own engines are free software under the
[GNU General Public License v3.0](LICENSE). Every engine in the releases
keeps its own licence, shown in the app and in the table above; their
sources are linked there and in each release's `sources.txt`. The app's
typefaces (Unbounded, Onest and a cut of Noto Serif SC) are under the
[SIL Open Font License](assets/fonts/OFL.txt).

<div align="center">
<sub>Made for <a href="https://boardcraft.me">BoardCraft</a> by <a href="https://kotan.tech">Kotan Tech</a></sub>
</div>
