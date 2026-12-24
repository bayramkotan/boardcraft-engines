#!/usr/bin/env python3
"""A match between two builds of a BoardCraft engine.

Every opening (a few random plies) is played twice with the sides swapped.
A third process referees with its own "result" command (-2 going on, -1
drawn, 0 / 1 the winner), so repetitions and move limits count as in the
app. Prints wins, draws, losses, the Elo difference and its 95% error.

    python3 tool/match.py --a ./new --b ./old --variant shatranj \\
        --games 400 --go "movetime 50"
    ... --tc 2+0.02        a clock instead (seconds + increment)
"""

import argparse
import concurrent.futures as cf
import math
import random
import subprocess
import threading
import time


class Engine:
    def __init__(self, path, options):
        self.path = path
        self.p = subprocess.Popen([path], stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE,
                                  stderr=subprocess.DEVNULL, text=True)
        for k, v in options.items():
            self.send(f'setoption name {k} value {v}')
        self.ask('isready', 'readyok')

    def send(self, s):
        self.p.stdin.write(s + '\n')
        self.p.stdin.flush()

    def ask(self, s, word):
        self.send(s)
        while True:
            line = self.p.stdout.readline()
            if not line:
                raise RuntimeError(f'{self.path} died')
            if line.startswith(word):
                return line.split()

    def close(self):
        try:
            self.send('quit')
            self.p.wait(2)
        except Exception:
            self.p.kill()


_local = threading.local()


def engines(args):
    if not hasattr(_local, 'e'):
        a = {'UCI_Variant': args.variant, 'Hash': args.hash}
        b = dict(a)
        a.update(x.split('=', 1) for x in args.opt_a)
        b.update(x.split('=', 1) for x in args.opt_b)
        _local.e = (Engine(args.a, a), Engine(args.b, b),
                    Engine(args.referee or args.a,
                           {'UCI_Variant': args.variant}))
    return _local.e


def opening(args, seed):
    ref = engines(args)[2]
    rng = random.Random(seed)
    while True:
        moves = []
        for _ in range(args.plies + rng.randrange(2)):
            ref.send('position startpos' + (' moves ' + ' '.join(moves) if moves else ''))
            legal = [x for x in ref.ask('moves', args.moves_word) if x != 'moves']
            if not legal:
                break
            moves.append(rng.choice(legal))
        ref.send('position startpos moves ' + ' '.join(moves))
        if ref.ask('result', 'result')[1] != '-2':
            continue
        if args.balance:
            # The referee thinks a moment: decided openings tell nothing.
            ref.send('go nodes 30000')
            score = 0
            while True:
                line = ref.p.stdout.readline()
                if ' score mate ' in line:
                    score = 99999
                elif ' score cp ' in line:
                    score = int(line.split(' score cp ')[1].split()[0])
                if line.startswith('bestmove'):
                    break
            if abs(score) > args.balance:
                continue
        return moves


def play(args, moves, a_first):
    """A's score of one game and why it ended."""
    a, b, ref = engines(args)
    for e in (a, b):
        e.send('ucinewgame')
        e.send(f'setoption name UCI_Variant value {args.variant}')
        e.ask('isready', 'readyok')
    moves = list(moves)
    clock = [args.base, args.base]
    for _ in range(args.max_plies):
        pos = 'position startpos moves ' + ' '.join(moves)
        ref.send(pos)
        r = int(ref.ask('result', 'result')[1])
        if r != -2:
            return (0.5 if r == -1 else float((r == 0) == a_first)), 'end'
        ref.send('side')
        side = int(ref.ask('side', 'side')[1])
        e = a if (side == 0) == a_first else b
        e.send(pos)
        if args.tc:
            go = (f'go wtime {int(clock[0] * 1000)} btime {int(clock[1] * 1000)} '
                  f'winc {int(args.inc * 1000)} binc {int(args.inc * 1000)}')
        else:
            go = 'go ' + args.go
        t0 = time.monotonic()
        try:
            mv = e.ask(go, 'bestmove')[1]
        except RuntimeError:
            del _local.e
            return (0.0 if e is a else 1.0), 'crash of ' + ('A' if e is a else 'B')
        if args.tc:
            clock[side] -= time.monotonic() - t0
            if clock[side] < -0.05:
                return (0.0 if e is a else 1.0), 'time of ' + ('A' if e is a else 'B')
            clock[side] = max(0, clock[side]) + args.inc
        if mv in ('(none)', '0000'):
            return (0.0 if e is a else 1.0), 'no move of ' + ('A' if e is a else 'B')
        moves.append(mv)
    return 0.5, 'length'


def elo(p):
    p = min(max(p, 1e-6), 1 - 1e-6)
    return -400 * math.log10(1 / p - 1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--a', required=True)
    ap.add_argument('--b', required=True)
    ap.add_argument('--referee')
    ap.add_argument('--variant', required=True)
    ap.add_argument('--games', type=int, default=200)
    ap.add_argument('--go', default='movetime 50')
    ap.add_argument('--tc')
    ap.add_argument('--plies', type=int, default=5)
    ap.add_argument('--max-plies', type=int, default=400)
    ap.add_argument('--hash', type=int, default=16)
    ap.add_argument('--jobs', type=int, default=2)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--opt-a', action='append', default=[])
    ap.add_argument('--opt-b', action='append', default=[])
    ap.add_argument('--balance', type=int, default=0,
                    help='only openings within so many centipawns')
    ap.add_argument('--moves-word', default='moves')
    args = ap.parse_args()
    args.base = args.inc = 0.0
    if args.tc:
        args.base, args.inc = (float(x) for x in args.tc.split('+'))

    def pair(i):
        o = opening(args, args.seed * 100000 + i)
        return [play(args, o, True), play(args, o, False)]

    w = d = l = 0
    why = {}
    pairs = []
    t0 = time.time()
    with cf.ThreadPoolExecutor(args.jobs) as ex:
        for res in ex.map(pair, range(args.games // 2)):
            pairs.append((res[0][0] + res[1][0]) / 2)
            for s, y in res:
                w, d, l = w + (s == 1), d + (s == 0.5), l + (s == 0)
                if y != 'end':
                    why[y] = why.get(y, 0) + 1
    n = len(pairs)
    p = sum(pairs) / n
    var = sum((x - p) ** 2 for x in pairs) / max(1, n - 1)
    se = math.sqrt(var / n)
    lo, hi = elo(p - 1.96 * se), elo(p + 1.96 * se)
    print(f'{args.variant}: +{w} ={d} -{l}  {100 * p:.1f}%  Elo {elo(p):+.0f} '
          f'({lo:+.0f} .. {hi:+.0f})  {time.time() - t0:.0f} s  {why or ""}', flush=True)


if __name__ == '__main__':
    main()
