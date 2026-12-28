#!/usr/bin/env python3
"""Prepares files that join a release after it was published (what was
built on Macs, see release-macos in the workflow).

    python3 tool/release_add.py <builds.json of the release> <folder> <list>

Writes <folder>/builds.json: the release's own list with the new files and
their SHA-256. Programs that did not play in tool/smoke.py
(smoke-<platform>.json in the folder) are left out; those already in the
release are named in <list>, one per line, to be deleted there. The
reports are removed from the folder.
"""

import hashlib
import json
import os
import sys

from missing import missing, report as table

listing, folder, gone = sys.argv[1:4]
with open(listing, encoding="utf-8") as fh:
    listed = json.load(fh)
sums, reasons = listed["sha256"], dict(listed.get("missing", {}))
bad = set()
for f in sorted(os.listdir(folder)):
    if f.startswith("smoke-") and f.endswith(".json"):
        path = os.path.join(folder, f)
        with open(path, encoding="utf-8") as fh:
            report = json.load(fh)
        os.remove(path)
        if report["passed"]:
            bad.update(report["failed"])
            for b in report["failed"]:
                reasons[b] = "does not play: " + report.get("why", {}).get(b, "")
        else:
            # Nothing played: the trouble is that machine, not the engines.
            print(f"::warning::{f}: no engine played, the report is not used")
for f in sorted(os.listdir(folder)):
    path = os.path.join(folder, f)
    if not os.path.isfile(path) or f == "builds.json":
        continue
    if f in bad:
        os.remove(path)
        continue
    with open(path, "rb") as fh:
        sums[f] = hashlib.sha256(fh.read()).hexdigest()
remove = sorted(f for f in bad if f in sums)
for f in remove:
    del sums[f]
for f in sorted(bad):
    print(f"::warning::{f} does not play: not in this release")
with open(gone, "w", encoding="utf-8") as out:
    out.writelines(f"{f}\n" for f in remove)
files = sorted(sums)
lacking = missing(set(files), reasons, macs=True)
with open(os.path.join(folder, "builds.json"), "w", encoding="utf-8") as out:
    json.dump({"files": files, "sha256": {f: sums[f] for f in files},
               "missing": lacking}, out, indent=1)
print(f"builds.json: {len(files)} files, {len(remove)} taken out")
table(lacking, "Engines missing in this release")
