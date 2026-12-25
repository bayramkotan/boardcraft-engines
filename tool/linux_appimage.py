#!/usr/bin/env python3
"""Makes the Linux AppImage of BoardCraft Engines from the Flutter bundle.

    python3 tool/linux_appimage.py <bundle dir> <output .AppImage>

The bundle (build/linux/x64/release/bundle) goes into an AppDir with a
starter, a .desktop file and the icon, and appimagetool (downloaded once
into build/) packs it into one file that runs on most distributions
without installing. The engines are downloaded by the app as always.
"""

import os
import shutil
import stat
import subprocess
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOL_URL = ('https://github.com/AppImage/appimagetool/releases/download/'
            'continuous/appimagetool-x86_64.AppImage')
APP_ID = 'tech.kotan.boardcraft_engines'
BINARY = 'boardcraft_engines'

DESKTOP = f"""[Desktop Entry]
Type=Application
Name=BoardCraft Engines
GenericName=Game engines
Comment=Download and run chess, shogi, xiangqi, go and draughts engines
Exec={BINARY}
Icon={APP_ID}
Categories=Game;BoardGame;
StartupWMClass={APP_ID}
Terminal=false
"""

APPRUN = f"""#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/{BINARY}" "$@"
"""


def executable(p):
    p.chmod(p.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)


def main():
    bundle, out = Path(sys.argv[1]), Path(sys.argv[2])
    appdir = ROOT / 'build' / 'BoardCraftEngines.AppDir'
    shutil.rmtree(appdir, ignore_errors=True)
    shutil.copytree(bundle, appdir / 'usr' / 'bin', symlinks=True)
    (appdir / 'AppRun').write_text(APPRUN)
    executable(appdir / 'AppRun')
    (appdir / f'{APP_ID}.desktop').write_text(DESKTOP)
    icon = ROOT / 'assets' / 'icon.png'
    shutil.copy(icon, appdir / f'{APP_ID}.png')
    icons = appdir / 'usr' / 'share' / 'icons' / 'hicolor' / '512x512' / 'apps'
    icons.mkdir(parents=True)
    shutil.copy(icon, icons / f'{APP_ID}.png')
    tool = ROOT / 'build' / 'appimagetool'
    if not tool.exists():
        urllib.request.urlretrieve(TOOL_URL, tool)
    executable(tool)
    env = dict(os.environ, ARCH='x86_64', APPIMAGE_EXTRACT_AND_RUN='1')
    subprocess.run([str(tool), '--no-appstream', str(appdir), str(out)],
                   check=True, env=env)
    executable(out)
    print(f'{out}: {out.stat().st_size // (1 << 20)} MB')


if __name__ == '__main__':
    main()
