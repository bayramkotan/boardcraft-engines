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

- **Curated catalogue** — 18 engines, each with its author, licence and a
  link to the exact source it was built from.
- **Built here, from official sources** — every program in the releases is
  compiled by this repository's GitHub Actions from the unmodified upstream
  code, for Android, Linux and Windows.
- **Our own engines** — BoardCraft Mancala, BoardCraft Shatranj and BoardCraft Classics, written
  for games no other open engine covers well.
- **Updates and checks** — when a newer build is published, the engine's
  card shows *Update*; every download is checked against the SHA-256 the
  release publishes.
- **Every option** — each engine's own options (Hash, Threads, MultiPV,
  Skill Level, network files…) read from the engine itself and edited on
  its page; changed values go into the registry, so BoardCraft and any GUI
  reading it start the engine with them. Its own speed test (*bench*)
  measures this device.
- **Console** — start an engine and talk to it in its protocol: every line
  sent and received, ready-made commands, and a live readout of its
  analysis (score, depth, speed, best lines).
- **Learn** — fourteen lessons, from what an engine is to UCI, USI, GTP and
  the mancala and old-games protocols, reading the analysis, options, thinking time,
  networks, Android and engine matches.
- **Other apps, step by step** — exact steps for 18 programs (Arena, Cute
  Chess, BanksiaGUI, En Croissant, Nibbler, Lucas Chess, ChessBase,
  DroidFish, ShogiGUI, Sabaki, KaTrain…), with the program and arguments
  ready to copy.
- **Your own engines** — on a computer, add any engine program; it joins
  the registry and the console like the others.
- **Ten languages, your colours** — English, Türkçe, Deutsch, Español,
  Français, Italiano, Português, Русский, 日本語, 中文; system, dark or light
  look with six accent colours.
- **Gentle on your phone** — on Android the engine server asks before it
  starts, stops with one tap (in the app or the notification) and stops by
  itself after ten idle minutes.

## Screenshots

<!-- shots:start -->
<p align="center">
  <img src="docs/screenshots/engines-home-dark.png" width="24%" alt="The engine catalogue">
  <img src="docs/screenshots/engines-connect-dark.png" width="24%" alt="Connect: how Stockfish starts and talks">
  <img src="docs/screenshots/engines-home-light.png" width="24%" alt="The catalogue in the light theme">
  <img src="docs/screenshots/engines-connect-mancala.png" width="24%" alt="Connect: BoardCraft Mancala">
</p>

<sub>The screenshots are taken by the apps themselves on GitHub Actions (the
Screenshots workflows), so they always show the current versions.</sub>
<!-- shots:end -->

## Download

Get the latest build from
[**Releases**](https://github.com/kotan-tech/boardcraft-engines/releases/latest):

| Platform | File |
|---|---|
| Android (arm64, x64) | `boardcraft-engines-vX.Y.Z.apk` |
| Linux x64 | `boardcraft-engines-vX.Y.Z-linux-x64.AppImage` — one file: make it executable and run it; or the folder: `boardcraft-engines-vX.Y.Z-linux-x64.tar.gz` |
| Windows x64 | `boardcraft-engines-vX.Y.Z-windows-x64-portable.exe` — one file, nothing to install; or the folder: `boardcraft-engines-vX.Y.Z-windows-x64.zip` |
| macOS (Apple silicon) | `boardcraft-engines-vX.Y.Z-macos.zip` — not signed: open it the first time with a right click and *Open* |

> **Android:** the app targets API level 28 on purpose — newer targets may
> not run programs an app downloads (Termux works the same way). That is why
> it is published here, and later on F-Droid, rather than on Google Play.

## The engines

| Game | Engine | Licence | Android | Linux | Windows | macOS |
|---|---|---|:-:|:-:|:-:|:-:|
| **Chess** | [Stockfish 19](https://github.com/official-stockfish/Stockfish/tree/sf_19) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | [RubiChess](https://github.com/Matthies/RubiChess) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | [Berserk](https://github.com/jhonnold/berserk) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | [Caissa](https://github.com/Witek902/Caissa) | MIT | ✅ | ✅ | ✅ | ✅ |
| | [Ethereal](https://github.com/AndyGrant/Ethereal) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | [Obsidian](https://github.com/gab8192/Obsidian) | GPL-3.0 | | ✅ | ✅ | |
| | [Stormphrax](https://github.com/Ciekce/Stormphrax) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | [Koivisto](https://github.com/Luecx/Koivisto) | GPL-3.0 | | ✅ | ✅ | |
| | [Leela Chess Zero](https://github.com/LeelaChessZero/lc0) (CPU, T1 network) 🧠 | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | [Maia 1100 / 1500 / 1900](https://github.com/CSSLab/maia-chess) — plays like a human 🧠 | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Chess variants** (Chess960, Capablanca, Crazyhouse, Three-check, King of the Hill, Atomic, Antichess, Horde, Racing Kings) | Fairy-Stockfish 14 (`UCI_Variant` per game, `UCI_Chess960`) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Shogi** | [Fairy-Stockfish 14](https://github.com/fairy-stockfish/Fairy-Stockfish/tree/fairy_sf_14) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Xiangqi** | [Pikafish](https://github.com/official-pikafish/Pikafish) | GPL-3.0 ¹ | ✅ | ✅ | ✅ | ✅ |
| | Fairy-Stockfish 14 | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Janggi** | Fairy-Stockfish 14 (`UCI_Variant janggi`) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Shatranj · Makruk** | [BoardCraft Shatranj](native/bcengines) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| | Fairy-Stockfish 14 | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Mangala · Kalah · Oware** | [BoardCraft Mancala](native/bcengines) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Chaturanga** | BoardCraft Shatranj · Fairy-Stockfish 14 | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Nine men's morris · Hnefatafl · Alquerque · Fanorona · Fox and geese · Konane · Gomoku** | [BoardCraft Classics](native/bcengines) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |
| **Go** | [KataGo](https://github.com/lightvector/KataGo) (CPU, b6 network) 🧠 | MIT | ✅ | ✅ | ✅ | ✅ |
| | [GNU Go 3.8](https://www.gnu.org/software/gnugo/) | GPL-3.0 | ✅ | ✅ | ✅ | ✅ |

🧠 a neural network that learned by itself · ¹ Pikafish's network has its
own licence and forbids commercial use.

On Android and macOS (Apple silicon), Obsidian and Koivisto are missing:
Obsidian's code has only x86 paths and Koivisto's ARM path is unfinished,
and their code is not changed here. Lc0, KataGo and GNU Go are built for
Windows on Windows (MSYS2, MinGW-w64 GCC, static), the macOS engines on a
Mac (native/build_macos.sh). Android x64 (emulators, Chromebooks) has the engines that
build for it; the app shows only those.

RubiChess is built from its latest release (20240817), the version the
rating lists know. GNU Go gets one fix in its own sort routine (sorting no
elements made its end pointer wrap): built with clang, as on Android, it
otherwise stopped at its first move with "You stepped on a bug".

Every release carries `builds.json` (the files that really built — the app
only offers those) and `sources.txt` (the commit each engine came from).
Engines whose licence does not allow redistribution are never put in the
releases; the catalogue points to their authors' own downloads.

### From the command line: `bc-engine` (since 0.1.16; 0.1.14 and 0.1.15 were named bc-engines)

The same engines without the app, on Windows, Linux and macOS:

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
`bc-engine-linux-x64`, `bc-engine-windows-x64.exe` and
`bc-engine-macos-arm64`.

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
| Linux | `~/.local/share/boardcraft-engines/engines/<id>/<id>` |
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
| `gtp` | go | GTP (KataGo, GNU Go) |

## Our own engines

Small, fast C programs in [`native/bcengines`](native/bcengines), with the
same rules as BoardCraft and checked against them move by move on thousands
of random positions.

### BoardCraft Mancala

Turkish **mangala** (Turkish Intelligence and Mind Games Federation rules),
**Kalah** (6 pits, 4 stones) and **Oware / Awale** (Abapa rules).
Iterative-deepening alpha-beta with principal variation search, a hash
table and history ordering; extra turns are read as the same side moving
again, captures and extra turns are played out past the horizon
(quiescence, since 1.1), and positions near the end are solved exactly.
Since 1.2 late quiet moves are searched one ply shallower first, and a
depth cut short by the clock still gives its best move.
Since 1.3 a store holding more than half of all stones counts as a won
game at once (stores only grow), so the search stops there.
Since 1.4 the oware evaluation counts the opponent's best capture if he
were to move now (half of it: the side to move can often answer).

```text
uci
setoption name UCI_Variant value oware      # mangala | kalah | oware
setoption name MultiPV value 3              # 1-6
setoption name Skill Level value 20         # 0-20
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

**Shatranj** (medieval Arabic chess) and **makruk** (Thai chess)
over UCI, with Fairy-Stockfish's FEN letters — shatranj `K Q(firzan)
B(alfil) N R P`, makruk `K M(met) S(khon) N R P`. It knows the bare-king
rule, stalemate as a win in shatranj and a draw in makruk, the 70-move rule
and makruk's counting rules. PVS with a hash table, quiescence, null move,
late move reductions, killer and history moves and check extensions; since
1.2 also reverse futility, futility and late move pruning near the leaves;
since 1.3 aspiration windows, deeper reductions of very late moves, and a
depth cut short by the clock still gives its best move; since 1.4 delta
pruning of hopeless captures in quiescence, internal iterative reduction
without a hash move, and smaller reductions for moves with a good history.
Since 1.4.1 a pawn's promotion carries its letter (`a7a8q` in shatranj
and chaturanga, `a5a6m` in makruk), as UCI and Fairy-Stockfish write it.

**Measured strength.** `tool/elo_anchor.py` plays the engine against
Fairy-Stockfish 14 weakened with `UCI_Elo` (anchored to the CCRL list), at
6 s + 0.06 s a game, random openings played with both colours; the rating
is the maximum-likelihood fit over all levels. Fairy-Stockfish ran without
NNUE (classical evaluation), so the scale is approximate.

| Game | Elo | 95% | Games |
|---|---|---|---|
| Shatranj | 2518 | 2412–2626 | 80 |
| Makruk | 2402 | 2298–2506 | 80 |
| Chaturanga | 2443 | 2305–2582 | 36 |

### BoardCraft Classics

Seven old games with BoardCraft's own rules: **nine men's morris**
(flying with three men), **hnefatafl** (Fetlar rules on 11 x 11, and the
same rules on tablut's 9 x 9 and brandubh's 7 x 7), **alquerque**,
**fanorona** (approach and withdrawal, chains), **fox and geese** (13 or 17 geese),
**konane** (8 x 8) and **gomoku** (freestyle and exactly five). Since 1.1:
principal variation search with a hash table (compact move keys), killer
and history moves, late move reductions and a capture quiescence search
(morris, hnefatafl, alquerque, fox and geese) — two or three plies deeper
than 1.0 in the same time. Gomoku reads only the points near the stones,
wins and blocks first. Since 1.2: fanorona's moves are told apart by a
numeric key (about four times faster), the game's earlier positions are
looked up in a small hash set, mate scores are stored relative to the
node, and a depth cut short by the clock still gives its best move. Since
1.3 gomoku reads threats: four in a row with the move wins, two separate
winning points of the other side cannot both be blocked, an open three
of the side to move becomes an open four, and against the other side's
open three only the blocks and our own fours are searched (+91 Elo
against 1.2).
`result` prints -2 (going on), -1 (drawn) or the
winning side, for match scripts.

```text
uci
setoption name UCI_Variant value morris      # morris | hnefatafl | tablut | brandubh | alquerque | fanorona | foxgeese | foxgeese17 | konane | gomoku | gomokustd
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
- **Moves:** squares numbered from the top left, row by row, from 0:
  `<from>-<to>`, every stop of a jump (`2-12-22`), `-1` for a man placed
  from the hand, then the taken pieces in ascending order after an `x`
  (`x7.17`).

All three engines also answer `d` (show the board), `moves` (legal moves),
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
gcc -O2 -pthread -o bc-mancala  native/bcengines/mancala.c
gcc -O2 -pthread -o bc-shatranj native/bcengines/shatranj.c
gcc -O2 -pthread -o bc-classics native/bcengines/classics.c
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
sources are linked there and in each release's `sources.txt`.

<div align="center">
<sub>Made for <a href="https://boardcraft.me">BoardCraft</a> by <a href="https://kotan.tech">Kotan Tech</a></sub>
</div>
