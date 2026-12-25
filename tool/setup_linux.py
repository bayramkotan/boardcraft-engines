#!/usr/bin/env python3
"""Gives the Linux build of BoardCraft Engines its window title and icon.

Run from the project root after `flutter create --platforms=linux .` (the
CI builds run it; running it again changes nothing): the window is titled
"BoardCraft Engines" and shows assets/icon.png (bundled with the app)
in the title bar and the task bar.
"""

from pathlib import Path
import re
import sys

SRC = Path("linux/runner/my_application.cc")
MARK = "BoardCraft Engines: window icon"
CMAKE = Path("linux/CMakeLists.txt")
APP_ID = "tech.kotan.boardcraft_engines"  # lib/desktop_icon.dart: linuxAppId


def main() -> None:
    if not SRC.exists():
        sys.exit("linux/runner/my_application.cc not found: run flutter create first")
    text = SRC.read_text(encoding="utf-8")
    text = text.replace('"boardcraft_engines"', '"BoardCraft Engines"')
    if MARK not in text:
        anchor = "gtk_window_set_default_size(window,"
        i = text.find(anchor)
        if i < 0:
            sys.exit("gtk_window_set_default_size not found")
        end = text.index(";", i) + 1
        icon = (
            f"\n\n  // {MARK} (bundle/data/flutter_assets/assets/icon.png).\n"
            "  {\n"
            '    g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);\n'
            "    if (exe != nullptr) {\n"
            "      g_autofree gchar* dir = g_path_get_dirname(exe);\n"
            "      g_autofree gchar* icon = g_build_filename(\n"
            '          dir, "data", "flutter_assets", "assets", "icon.png", nullptr);\n'
            "      gtk_window_set_icon_from_file(window, icon, nullptr);\n"
            "    }\n"
            "  }"
        )
        text = text[:end] + icon + text[end:]
    SRC.write_text(text, encoding="utf-8")
    # Under Wayland the desktop finds the icon by the id of the app.
    cmake, n = re.subn(r'set\(APPLICATION_ID "[^"]*"\)',
                       f'set(APPLICATION_ID "{APP_ID}")',
                       CMAKE.read_text(encoding="utf-8"))
    if n != 1:
        sys.exit("APPLICATION_ID not found in linux/CMakeLists.txt")
    CMAKE.write_text(cmake, encoding="utf-8")
    print("linux runner ready")


if __name__ == "__main__":
    main()
