#!/usr/bin/env python3
"""Absolute Elo of a BoardCraft engine against Fairy-Stockfish's UCI_Elo.

Fairy-Stockfish weakens itself to a given UCI_Elo (500-2850). Its scale is
anchored to the CCRL list (goldfish 1.13 = 2000) and was fitted with games
at 60s+0.6s. The engine under test plays a gauntlet against several such
levels; every opening (a few random plies) is played twice with the colours
swapped. The rating is the maximum-likelihood fit over all levels at once,
with a 95% interval from the likelihood curve.

The referee is pyffish (Fairy-Stockfish's own rules): legal moves, mate,
stalemate, repetition and counting rules. An illegal move, a crash or a
flag fall loses.

    pip install pyffish
    python3 tool/elo_anchor.py --engine ./bc-shatranj --fairy ./fairy \\
        --variant shatranj --elos 1200,1500,1800 --games 40 --tc 6+0.06

Prints one line per level and the fitted rating; --json writes the result.
"""

import argparse
import concurrent.futures as cf
import json
import math
import random
import subprocess
import sys
import threading
import time

import pyffish as sf


class Engine:
    def __init__(self, cmd, options):
        self.p = subprocess.Popen(
            cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL, text=True, bufsize=1)
        self.send('uci')
        self.wait('uciok', 10)
        for k, v in options.items():
            self.send(f'setoption name {k} value {v}')
        self.send('isready')
        self.wait('readyok', 10)

    def send(self, s):
        self.p.stdin.write(s + '\n')
        self.p.stdin.flush()

    def wait(self, word, timeout):
        end = time.monotonic() + timeout
        result = []

        def read():
            for line in self.p.stdout:
                if line.split()[:1] == [word]:
                    result.append(line.strip())
                    return

        t = threading.Thread(target=read, daemon=True)
        t.start()
        t.join(max(0.0, end - time.monotonic()))
        return result[0] if result else None

    def go(self, fen0, moves, wtime, btime, inc_ms, budget):
        # Always an explicit FEN: start positions differ between programs
        # (shatranj kings on d or e), Fairy-Stockfish's is the reference.
        self.send(f'position fen {fen0}' + (' moves ' + ' '.join(moves) if moves else ''))
        self.send(f'go wtime {wtime} btime {btime} winc {inc_ms} binc {inc_ms}')
        line = self.wait('bestmove', budget)
        if line is None:
            return None
        parts = line.split()
        return parts[1] if len(parts) > 1 else None

    def close(self):
        try:
            self.send('quit')
            self.p.wait(2)
        except Exception:
            self.p.kill()


def play(args, test_cmd, level, opening, test_white):
    """One game; returns the test engine's score (1, 0.5, 0) and a reason."""
    v = args.variant
    test = Engine(test_cmd, {'UCI_Variant': v, 'Hash': 16})
    fairy = Engine([args.fairy], {
        'UCI_Variant': v, 'Threads': 1, 'Hash': 16, 'Use NNUE': 'false',
        'UCI_LimitStrength': 'true', 'UCI_Elo': level})
    base_ms = int(args.base * 1000)
    inc_ms = int(args.inc * 1000)
    clock = [base_ms, base_ms]  # white, black
    moves = list(opening)
    fen0 = sf.start_fen(v)
    try:
        while True:
            fen = sf.get_fen(v, fen0, moves)
            legal = sf.legal_moves(v, fen0, moves)
            white = ' w ' in fen
            if not legal:
                r = sf.game_result(v, fen0, moves)  # side to move's view
                s = 0.5 if r == 0 else (1.0 if r > 0 else 0.0)
                if (white == test_white):
                    return s, 'end'
                return 1 - s, 'end'
            end, r = sf.is_immediate_game_end(v, fen0, moves)
            if not end:
                end, r = sf.is_optional_game_end(v, fen0, moves)
            if end:
                s = 0.5 if r == 0 else (1.0 if r > 0 else 0.0)
                return (s if white == test_white else 1 - s), 'rule'
            if len(moves) >= args.max_plies:
                return 0.5, 'length'
            side = 0 if white else 1
            eng = test if white == test_white else fairy
            t0 = time.monotonic()
            mv = eng.go(fen0, moves, clock[0], clock[1], inc_ms,
                        clock[side] / 1000 + 5)
            used = int((time.monotonic() - t0) * 1000)
            clock[side] -= used
            loser_is_test = eng is test
            who = 'engine' if loser_is_test else 'fairy'
            if mv is None:
                return (0.0 if loser_is_test else 1.0), f'{who} crash/timeout'
            if mv not in legal:
                return (0.0 if loser_is_test else 1.0), f'{who} illegal {mv} after {" ".join(moves)}'
            if clock[side] < -args.grace_ms:
                return (0.0 if loser_is_test else 1.0), f'{who} flag'
            clock[side] = max(clock[side], 0) + inc_ms
            moves.append(mv)
    finally:
        test.close()
        fairy.close()


def openings(variant, n, plies, seed):
    rng = random.Random(seed)
    fen0 = sf.start_fen(variant)
    out = []
    while len(out) < n:
        moves = []
        for _ in range(plies):
            legal = sf.legal_moves(variant, fen0, moves)
            if not legal:
                break
            moves.append(rng.choice(legal))
        if len(moves) == plies:
            out.append(moves)
    return out


def expected(r, e):
    return 1 / (1 + 10 ** ((e - r) / 400))


def loglik(r, results):
    s = 0.0
    for e, w, d, l in results:
        p = min(max(expected(r, e), 1e-9), 1 - 1e-9)
        s += (w + d / 2) * math.log(p) + (l + d / 2) * math.log(1 - p)
    return s


def fit(results):
    grid = [x / 2 for x in range(0, 8001)]  # 0..4000 step 0.5
    ll = [loglik(r, results) for r in grid]
    best = max(range(len(grid)), key=lambda i: ll[i])
    top = ll[best]
    inside = [grid[i] for i in range(len(grid)) if ll[i] >= top - 1.92]
    return grid[best], min(inside), max(inside)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--engine', required=True, help='engine under test')
    ap.add_argument('--fairy', required=True, help='Fairy-Stockfish binary')
    ap.add_argument('--variant', required=True)
    ap.add_argument('--elos', required=True, help='comma separated UCI_Elo')
    ap.add_argument('--games', type=int, default=40, help='per level (even)')
    ap.add_argument('--tc', default='6+0.06', help='seconds+increment')
    ap.add_argument('--plies', type=int, default=4, help='random opening plies')
    ap.add_argument('--max-plies', type=int, default=400)
    ap.add_argument('--grace-ms', type=int, default=200)
    ap.add_argument('--jobs', type=int, default=2)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--json')
    args = ap.parse_args()
    args.base, args.inc = (float(x) for x in args.tc.split('+'))
    levels = [int(x) for x in args.elos.split(',')]
    test_cmd = [args.engine]

    ops = openings(args.variant, args.games // 2, args.plies, args.seed)
    jobs = []
    for lv in levels:
        for o in ops:
            for tw in (True, False):
                jobs.append((lv, o, tw))
    tally = {lv: [0, 0, 0] for lv in levels}
    notes = {}
    t0 = time.time()
    with cf.ThreadPoolExecutor(args.jobs) as ex:
        futs = {ex.submit(play, args, test_cmd, lv, o, tw): lv
                for lv, o, tw in jobs}
        for f in cf.as_completed(futs):
            lv = futs[f]
            s, why = f.result()
            tally[lv][0 if s == 1 else 1 if s == 0.5 else 2] += 1
            if why not in ('end', 'rule', 'length'):
                notes[why] = notes.get(why, 0) + 1
    results = [(lv, *tally[lv]) for lv in levels]
    for lv, w, d, l in results:
        n = w + d + l
        print(f'{args.variant} vs Fairy UCI_Elo {lv}: +{w} ={d} -{l} '
              f'({(w + d / 2) / n * 100:.1f}%)')
    r, lo, hi = fit(results)
    print(f'{args.variant}: {r:.0f} (95%: {lo:.0f}-{hi:.0f}), '
          f'{sum(sum(t) for t in tally.values())} games, '
          f'{time.time() - t0:.0f} s' + (f', notes {notes}' if notes else ''))
    if args.json:
        with open(args.json, 'w') as fh:
            json.dump({'variant': args.variant, 'tc': args.tc, 'elo': r,
                       'low': lo, 'high': hi, 'notes': notes,
                       'levels': [dict(elo=lv, win=w, draw=d, loss=l)
                                  for lv, w, d, l in results]}, fh, indent=1)


if __name__ == '__main__':
    sys.exit(main())
