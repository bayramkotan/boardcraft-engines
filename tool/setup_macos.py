#!/usr/bin/env python3
"""Turns the Flutter-generated macOS project into BoardCraft Engines.

Run from the project root after `flutter create --platforms=macos .` (the
CI build runs it; running it again changes nothing):
  * no App Sandbox: the app must run the engine programs it downloads
    and write the registry BoardCraft reads;
  * network client: the catalogue and the engines are downloaded;
  * the app is named "BoardCraft Engines".
The app is not signed or notarised: open it the first time with a right
click and Open.
"""

from pathlib import Path
import re
import sys

RUNNER = Path("macos/Runner")

PLIST = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>com.apple.security.app-sandbox</key>
\t<false/>
\t<key>com.apple.security.network.client</key>
\t<true/>
{extra}</dict>
</plist>
"""


def main() -> None:
    if not RUNNER.exists():
        sys.exit("macos/Runner not found: run flutter create first")
    (RUNNER / "Release.entitlements").write_text(PLIST.format(extra=""), encoding="utf-8")
    (RUNNER / "DebugProfile.entitlements").write_text(
        PLIST.format(
            extra="\t<key>com.apple.security.cs.allow-jit</key>\n\t<true/>\n"
            "\t<key>com.apple.security.network.server</key>\n\t<true/>\n"
        ),
        encoding="utf-8",
    )
    info = RUNNER / "Configs/AppInfo.xcconfig"
    if info.exists():
        text = info.read_text(encoding="utf-8")
        text = re.sub(r"^PRODUCT_NAME = .*$", "PRODUCT_NAME = BoardCraft Engines", text, flags=re.M)
        info.write_text(text, encoding="utf-8")
    print("macos project ready")


if __name__ == "__main__":
    main()
