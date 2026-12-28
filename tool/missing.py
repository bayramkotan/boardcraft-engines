"""Which engine files of catalog.json a release lacks, and why. The list
goes into builds.json ("missing") and, as a table, onto the page of the
Actions run, so a missing engine is seen at once.
"""

import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def missing(have, reasons, macs):
    """{file: reason} for the catalogue's files not in [have]. Without
    [macs] the files for macOS, which join later, are left out."""
    with open(os.path.join(ROOT, "catalog.json"), encoding="utf-8") as fh:
        engines = json.load(fh)["engines"]
    out = {}
    for e in engines:
        for platform, asset in e["files"].items():
            if "://" in asset or asset in have:
                continue
            if platform.startswith("macos") and not macs:
                continue
            out[asset] = reasons.get(asset, "not built")
    return out


def report(lacking, title):
    text = [f"### {title}", ""]
    if lacking:
        text += ["| File | Reason |", "|---|---|"]
        text += [f"| {f} | {r.replace('|', '/')} |" for f, r in sorted(lacking.items())]
    else:
        text += ["Every engine is there for every system."]
    for f, r in sorted(lacking.items()):
        print(f"::warning::{f} is missing: {r}")
    print("\n".join(text))
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as out:
            out.write("\n".join(text) + "\n")
