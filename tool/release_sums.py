#!/usr/bin/env python3
"""Writes builds.json for a release folder: every file the release really
has (the app offers only those) and its SHA-256 (the app checks every
download against it).

    python3 tool/release_sums.py <folder>
"""

import hashlib
import json
import os
import sys

folder = sys.argv[1] if len(sys.argv) > 1 else "."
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
with open(os.path.join(folder, "builds.json"), "w") as out:
    json.dump({"files": files, "sha256": sums}, out, indent=1)
print(f"builds.json: {len(files)} files")
