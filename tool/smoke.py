#!/usr/bin/env python3
"""Starts every engine of a platform and asks it for a move in each of its
games, the way BoardCraft does (protocol, options and arguments from
catalog.json). A program that gives no move in any of them has failed.

    python3 tool/smoke.py <platform> <folder with the release files>
        [--runner "qemu-aarch64-static -L /usr/aarch64-linux-gnu"]
        [--only stockfish,lc0] [--report smoke.json]

Prints a table (also into the run summary of GitHub Actions) and writes
the report: {"platform": ..., "passed": [files], "failed": [files],
"why": {file: reason}}.
tool/release_sums.py leaves failed files out of the release list, so the
app never offers an engine that does not run. Always ends with 0.
"""

import argparse
import json
import os
import queue
import shlex
import subprocess
import threading
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TIMEOUT = 300


class Engine:
    def __init__(self, cmd, cwd):
        self.p = subprocess.Popen(
            cmd, cwd=cwd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT)
        self.q = queue.Queue()
        self.last = ""
        threading.Thread(target=self._read, daemon=True).start()

    def _read(self):
        for line in self.p.stdout:
            self.q.put(line.decode("utf-8", "replace").rstrip())
        self.q.put(None)

    def send(self, text):
        self.p.stdin.write((text + "\n").encode())
        self.p.stdin.flush()

    def wait(self, test):
        end = time.time() + TIMEOUT
        while True:
            left = end - time.time()
            if left <= 0:
                raise RuntimeError("no answer; last line: " + self.last[:80])
            try:
                line = self.q.get(timeout=left)
            except queue.Empty:
                continue
            if line is None:
                raise RuntimeError(
                    f"stopped (code {self.p.wait()}); last line: {self.last[:80]}")
            if line.strip():
                self.last = line
            if test(line):
                return line

    def close(self):
        try:
            self.send("quit")
            self.p.wait(10)
        except Exception:
            self.p.kill()


def play(engine, game, spec, data):
    proto = spec["protocol"]
    if proto == "gtp":
        for c in ("boardsize 9", "clear_board", "komi 7", "genmove b"):
            engine.send(c)
            line = engine.wait(lambda x: x[:1] in "=?" and x != "")
            if line.startswith("?"):
                raise RuntimeError(f"{c}: {line}")
        return line[1:].strip()
    if proto == "hub":
        engine.send("hub")
        engine.wait(lambda x: x.strip() == "wait")
        engine.send("init")
        engine.wait(lambda x: x.strip() == "ready")
        engine.send("pos pos=W" + "b" * 20 + "e" * 10 + "w" * 20)
        engine.send("level move-time=0.5")
        engine.send("go think")
        done = engine.wait(lambda x: x.startswith("done"))
        if "move=" not in done:
            raise RuntimeError(done)
        return done.split("move=")[1].split()[0]
    usi = proto == "usi"
    engine.send("usi" if usi else "uci")
    offered = []

    def ready(line):
        if line.startswith("option name "):
            offered.append(line.split()[2])
        return line.startswith("usiok" if usi else "uciok")

    engine.wait(ready)
    options = {"Hash": "16", "Threads": "2"}
    options.update(spec.get("options", {}))
    if game == "chessvariants":
        options["UCI_Variant"] = "crazyhouse"
    for k, v in options.items():
        if k in ("Hash", "Threads") and k not in offered:
            continue
        v = v.replace("{data:", data + os.sep).replace("}", "")
        engine.send(f"setoption name {k} value {v}")
    engine.send("isready")
    engine.wait(lambda x: x.startswith("readyok"))
    engine.send("position startpos")
    engine.send("go nodes 20" if "WeightsFile" in options
                else "go btime 0 wtime 0 byoyomi 500" if usi else "go movetime 700")
    move = engine.wait(lambda x: x.startswith("bestmove")).split()
    if len(move) < 2 or move[1] in ("(none)", "0000", "none", "resign"):
        raise RuntimeError(" ".join(move))
    return move[1]


def main():
    a = argparse.ArgumentParser()
    a.add_argument("platform")
    a.add_argument("folder")
    a.add_argument("--data")
    a.add_argument("--runner", default="")
    a.add_argument("--only", default="")
    a.add_argument("--report", default="")
    o = a.parse_args()
    folder = os.path.abspath(o.folder)
    data = os.path.abspath(o.data or folder)
    only = set(filter(None, o.only.split(",")))
    with open(os.path.join(ROOT, "catalog.json"), encoding="utf-8") as f:
        engines = json.load(f)["engines"]
    rows, ok, bad, why = [], set(), set(), {}
    for e in engines:
        asset = e["files"].get(o.platform)
        if not asset or (only and e["id"] not in only):
            continue
        path = os.path.join(folder, asset)
        if not os.path.isfile(path):
            rows.append((e["id"], "", "not built"))
            continue
        if os.name != "nt":
            os.chmod(path, 0o755)
        args = [x.replace("{data:", data + os.sep).replace("}", "")
                for x in e.get("args", [])]
        for game, spec in e["games"].items():
            for attempt in (1, 2):
                eng = None
                start = time.time()
                try:
                    eng = Engine(shlex.split(o.runner) + [path] + args, folder)
                    move = play(eng, game, spec, data)
                    rows.append((e["id"], game, f"{move} ({time.time() - start:.1f} s)"))
                    ok.add(asset)
                    break
                except Exception as x:  # noqa: BLE001
                    if attempt == 2:
                        rows.append((e["id"], game, f"FAILED: {x}"))
                        bad.add(asset)
                        why[asset] = " ".join(f"{x}".split())[:200]
                finally:
                    if eng:
                        eng.close()
            print(*rows[-1], sep=" | ", flush=True)
    text = [f"### Engines tried on {o.platform}", "", "| Engine | Game | Move |", "|---|---|---|"]
    text += ["| " + " | ".join(r).replace("\n", " ") + " |" for r in rows]
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as f:
            f.write("\n".join(text) + "\n")
    if o.report:
        with open(o.report, "w", encoding="utf-8") as f:
            json.dump({"platform": o.platform, "passed": sorted(ok),
                       "failed": sorted(bad - ok),
                       "why": {k: why[k] for k in sorted(bad - ok)}}, f, indent=1)
    print(f"{o.platform}: {len(ok)} files play, {len(bad - ok)} do not")


main()
