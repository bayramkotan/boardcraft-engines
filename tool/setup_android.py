#!/usr/bin/env python3
"""Turns the Flutter-generated Android project into BoardCraft Engines.

Run from the project root after `flutter create` (the CI build runs it
too; running it again changes nothing):
  * the app's id and namespace: tech.kotan.boardcraft_engines, also when
    the project was made with another one
  * MainActivity.kt and EngineHostService.kt from tool/android/; copies
    in another package are removed (the app would start those)
  * the manifest: internet, foreground service and notification
    permissions, and the exported engine server service
  * build.gradle(.kts): libraries unpacked (bc-db is one of them), targetSdk 28 and minSdk 26. Android lets apps that
    target API 28 run programs they downloaded into their own folder
    (Termux works the same way), which is why this app is published on
    GitHub and F-Droid, not on Google Play.
"""

from pathlib import Path
import re
import shutil
import sys

ROOT = Path("android/app")
PACKAGE = "tech.kotan.boardcraft_engines"


def kotlin() -> None:
    target = ROOT / "src/main/kotlin" / PACKAGE.replace(".", "/")
    target.mkdir(parents=True, exist_ok=True)
    for name in ("MainActivity.kt", "EngineHostService.kt"):
        shutil.copyfile(Path("tool/android") / name, target / name)
    # A Java MainActivity from an older template would clash.
    for java in (ROOT / "src/main/java").rglob("MainActivity.java"):
        java.unlink()
    # Nor may copies stay in another package: up to v0.1.29 the app ran an
    # old MainActivity from there and never saw the new one.
    for old in sorted((ROOT / "src").rglob("*.kt")):
        if old.name in ("MainActivity.kt", "EngineHostService.kt") and old.parent != target:
            old.unlink()
            folder = old.parent
            while folder.name != "kotlin" and not any(folder.iterdir()):
                folder.rmdir()
                folder = folder.parent


def manifest() -> None:
    path = ROOT / "src/main/AndroidManifest.xml"
    text = path.read_text(encoding="utf-8")
    perms = [
        "android.permission.INTERNET",
        "android.permission.FOREGROUND_SERVICE",
        "android.permission.POST_NOTIFICATIONS",
        # Games are exported to the Download folder.
        "android.permission.WRITE_EXTERNAL_STORAGE",
        # Offers to remove the app of before v0.1.30 (another id).
        "android.permission.REQUEST_DELETE_PACKAGES",
    ]
    for p in perms:
        if p not in text:
            text = re.sub(
                r"(<manifest[^>]*>)",
                lambda m: m.group(1) + f'\n    <uses-permission android:name="{p}"/>',
                text,
                count=1,
            )
    text = text.replace(
        'android:label="boardcraft_engines"', 'android:label="BoardCraft Engines"'
    )
    if "EngineHostService" not in text:
        text = text.replace(
            "</application>",
            '        <service\n'
            '            android:name=".EngineHostService"\n'
            '            android:exported="true" />\n'
            "    </application>",
            1,
        )
    path.write_text(text, encoding="utf-8")


def gradle() -> None:
    for name in ("build.gradle.kts", "build.gradle"):
        path = ROOT / name
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        kts = name.endswith(".kts")
        eq = " = " if kts else " "
        for key in ("namespace", "applicationId"):
            text, n = re.subn(rf'(?m)^(\s*{key}\s*=?\s*)["\'][^"\']*["\']',
                              rf'\g<1>"{PACKAGE}"', text)
            if n != 1:
                sys.exit(f"{path}: {key} not found")
        text = re.sub(r"targetSdk(Version)?\s*=?\s*[\w.]+", f"targetSdk{eq}28", text)
        text = re.sub(r"minSdk(Version)?\s*=?\s*[\w.]+", f"minSdk{eq}26", text)
        mark = "BoardCraft Engines: lint"
        if mark not in text:
            if kts:
                text += (
                    f"\n// {mark}: target API level 28 on purpose (see tool/setup_android.py).\n"
                    "android {\n    lint {\n        checkReleaseBuilds = false\n"
                    "        abortOnError = false\n    }\n}\n"
                )
            else:
                text += (
                    f"\n// {mark}: target API level 28 on purpose (see tool/setup_android.py).\n"
                    "android {\n    lint {\n        checkReleaseBuilds false\n"
                    "        abortOnError false\n    }\n}\n"
                )
        # bc-db lies in the APK as libbcdb.so; it must be unpacked to run.
        mark = "BoardCraft Engines: programs"
        if mark not in text:
            text += (
                f"\n// {mark} among the libraries are unpacked (libbcdb.so).\n"
                "android {\n    packaging {\n        jniLibs {\n"
                f"            useLegacyPackaging{eq}true\n        }}\n    }}\n}}\n"
            )
        path.write_text(text, encoding="utf-8")
        return
    sys.exit("android/app/build.gradle(.kts) not found: run flutter create first")


if __name__ == "__main__":
    if not ROOT.exists():
        sys.exit("android/ not found: run flutter create first")
    kotlin()
    manifest()
    gradle()
    print("android project ready")
