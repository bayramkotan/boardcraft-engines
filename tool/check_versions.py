"""Every file that names the version of the app says the same.

Run at the start of the release: a number left behind (a Cargo.lock in
v0.1.34) stops the run within a minute and not at its end."""

import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def find(path: str, pattern: str) -> str:
    m = re.search(pattern, (ROOT / path).read_text(encoding="utf-8"), re.M)
    return m.group(1) if m else "none"


def main() -> int:
    found = {
        "pubspec.yaml": find("pubspec.yaml", r"^version: ([\d.]+)"),
        "lib/store.dart": find("lib/store.dart", r"appVersion = '([\d.]+)'"),
    }
    for folder, name in (("cli", "bc-engine"), ("db", "bc-db"), ("portable", "bce-portable")):
        found[f"{folder}/Cargo.toml"] = find(f"{folder}/Cargo.toml", r'^version = "([\d.]+)"')
        found[f"{folder}/Cargo.lock"] = find(
            f"{folder}/Cargo.lock", rf'^name = "{name}"\r?\nversion = "([\d.]+)"'
        )
    for folder in ("cli", "db"):
        path = f"{folder}/npm/package.json"
        found[path] = json.loads((ROOT / path).read_text(encoding="utf-8"))["version"]
    found["portable/portable.rc"] = find("portable/portable.rc", r'"ProductVersion", "([\d.]+)"')
    numbers = find("portable/portable.rc", r"^FILEVERSION ([\d,]+)")
    found["portable/portable.rc (FILEVERSION)"] = ".".join(numbers.split(",")[:3])
    # The tag of a release run, else what the pubspec says.
    ref = os.environ.get("GITHUB_REF_NAME", "")
    want = ref[1:] if re.fullmatch(r"v[\d.]+", ref) else found["pubspec.yaml"]
    wrong = {k: v for k, v in found.items() if v != want}
    for path, version in wrong.items():
        print(f"::error::{path} says {version}, not {want}")
    if not wrong:
        print(f"{len(found)} files say {want}")
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
