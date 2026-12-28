#!/usr/bin/env python3
"""Looks into a built APK: is everything in it that Android needs?

    python3 tool/check_apk.py app-release.apk

Up to v0.1.29 the APK had an old MainActivity in an old package: bc-db was
in it, but the app could not find it. The build stops here instead.
"""

import sys
import zipfile

PACKAGE = "tech.kotan.boardcraft_engines"
OLD = "com.bayramkotan.boardcraft_engines"


def problems(path: str) -> list[str]:
    bad = []
    with zipfile.ZipFile(path) as z:
        names = set(z.namelist())
        code = b"".join(z.read(n) for n in names if n.startswith("classes") and n.endswith(".dex"))
        manifest = z.read("AndroidManifest.xml")
        for abi in ("arm64-v8a", "x86_64"):
            f = f"lib/{abi}/libbcdb.so"
            if f not in names:
                bad.append(f"{f} (bc-db) is missing")
            elif z.read(f)[:4] != b"\x7fELF":
                bad.append(f"{f} is not a program")

    def in_manifest(text: str) -> bool:
        return text.encode("utf-16-le") in manifest or text.encode() in manifest

    for name in ("MainActivity", "EngineHostService"):
        if not in_manifest(f"{PACKAGE}.{name}"):
            bad.append(f"the manifest does not name {PACKAGE}.{name}")
        if f"L{PACKAGE.replace('.', '/')}/{name};".encode() not in code:
            bad.append(f"the class {PACKAGE}.{name} is missing")
    if in_manifest(OLD) or OLD.replace(".", "/").encode() in code:
        bad.append(f"the old package {OLD} is still there")
    # What the app asks MainActivity for, and the notification's button.
    for word in ("libraryDir", "storage", "browse", "removeOldApp", f"{PACKAGE}.STOP"):
        if word.encode() not in code:
            bad.append(f'"{word}" is not in the code')
    return bad


if __name__ == "__main__":
    found = problems(sys.argv[1])
    for x in found:
        print(f"::error::APK: {x}")
    if found:
        sys.exit(1)
    print("APK: app id, engine server and bc-db are in place")
