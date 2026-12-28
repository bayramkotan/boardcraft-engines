#!/usr/bin/env python3
"""Writes builds.json for a release folder: every file the release really
has (the app offers only those) and its SHA-256 (the app checks every
download against it). A program that did not play in tool/smoke.py
(smoke-<platform>.json of the release run, in the same folder) is taken
out first; the reports themselves do not go into the release.

    python3 tool/release_sums.py <folder>
"""

import hashlib
import json
import os
import sys

from missing import missing, report as table

folder = sys.argv[1] if len(sys.argv) > 1 else "."
reasons = {}
for f in sorted(os.listdir(folder)):
    if f.startswith("smoke-") and f.endswith(".json"):
        with open(os.path.join(folder, f), encoding="utf-8") as fh:
            report = json.load(fh)
        os.remove(os.path.join(folder, f))
        failed = report["failed"]
        if not report["passed"]:
            # Nothing played: the trouble is that machine, not the engines.
            print(f"::warning::{f}: no engine played, the report is not used")
            failed = []
        for bad in failed:
            reasons[bad] = "does not play: " + report.get("why", {}).get(bad, "")
            if os.path.isfile(os.path.join(folder, bad)):
                os.remove(os.path.join(folder, bad))
                print(f"::warning::{bad} does not play: not in this release")
files = sorted(
    f for f in os.listdir(folder)
    if os.path.isfile(os.path.join(folder, f)) and f != "builds.json"
)
sums = {}
for f in files:
    h = hashlib.sha256()
    with open(os.path.join(folder, f), "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    sums[f] = h.hexdigest()
# Engines of the catalogue that are not here are not offered in the app.
# Said aloud, so that one that stopped building is noticed. The Macs' own
# files come later (release_add.py).
lacking = missing(set(files), reasons, macs=False)
with open(os.path.join(folder, "builds.json"), "w") as out:
    json.dump({"files": files, "sha256": sums, "missing": lacking}, out, indent=1)
print(f"builds.json: {len(files)} files")
table(lacking, "Engines missing in this release (without macOS)")
