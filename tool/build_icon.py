#!/usr/bin/env python3
"""Draws the icon of BoardCraft Engines and writes it for every platform.

    python3 tool/build_icon.py      (needs Pillow and rsvg-convert)

BoardCraft and BoardCraft Engines share one family of marks, drawn here
from plain shapes: a stem of board squares in ivory and gold, and on it the
letter of the app with go stones set into it.
  B  BoardCraft: two pieces side by side with the board
  E  BoardCraft Engines: three pistons, each at its own height of strength
The master drawing is written to tool/icon.svg.
"""

import io
import subprocess
from pathlib import Path

from PIL import Image

LETTER = 'E'
ROOT = Path(__file__).resolve().parent.parent

# The stem: five squares of the board.
X, Y, S = 236, 187, 130
EDGE = X + S

DEFS = '''<defs>
<linearGradient id="bg" x1="0.1" y1="0" x2="0.8" y2="1"><stop offset="0" stop-color="#226069"/><stop offset="0.5" stop-color="#113B43"/><stop offset="1" stop-color="#081D22"/></linearGradient>
<radialGradient id="glow" cx="0.42" cy="0.2" r="0.75"><stop offset="0" stop-color="#9FEAE4" stop-opacity="0.24"/><stop offset="1" stop-color="#9FEAE4" stop-opacity="0"/></radialGradient>
<linearGradient id="rim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.38"/><stop offset="0.25" stop-color="#FFFFFF" stop-opacity="0.04"/><stop offset="1" stop-color="#000000" stop-opacity="0.25"/></linearGradient>
<linearGradient id="gold" gradientUnits="userSpaceOnUse" x1="200" y1="G0" x2="330" y2="G1"><stop offset="0" stop-color="#FFD67A"/><stop offset="0.55" stop-color="#F4B845"/><stop offset="1" stop-color="#DD962D"/></linearGradient>
<linearGradient id="ivory" gradientUnits="userSpaceOnUse" x1="200" y1="187" x2="360" y2="837"><stop offset="0" stop-color="#FFFEFA"/><stop offset="0.6" stop-color="#F8F1E2"/><stop offset="1" stop-color="#EADFC8"/></linearGradient>
<radialGradient id="stone" cx="0.36" cy="0.28" r="0.85"><stop offset="0" stop-color="#4B7880"/><stop offset="0.35" stop-color="#1A3E46"/><stop offset="1" stop-color="#071A1E"/></radialGradient>
<filter id="sh" x="-30%" y="-30%" width="160%" height="170%"><feDropShadow dx="0" dy="18" stdDeviation="20" flood-color="#010809" flood-opacity="0.55"/></filter>
</defs>'''


def stem():
    out, r = [], 34
    for i in range(5):
        y = Y + i * S
        if i == 0:
            d = f'M{X + r} {y}H{EDGE + 1}V{y + S}H{X}V{y + r}a{r} {r} 0 0 1 {r} -{r}Z'
        elif i == 4:
            d = f'M{X} {y}H{EDGE + 1}V{y + S}H{X + r}a{r} {r} 0 0 1 -{r} -{r}Z'
        else:
            d = f'M{X} {y}H{EDGE + 1}V{y + S}H{X}Z'
        out.append((d, 'gold' if i % 2 else 'ivory'))
    return out


def shape(letter):
    """The parts of the letter (path, colour), its stones (x, y, radius)
    and where the gold begins and ends."""
    if letter == 'B':
        top, low = 310, 340
        mid = Y + top
        parts = [
            (f'M{EDGE} {Y}H596a{top / 2} {top / 2} 0 0 1 0 {top}H{EDGE}Z', 'ivory'),
            (f'M{EDGE} {mid}H622a{low / 2} {low / 2} 0 0 1 0 {low}H{EDGE}Z', 'gold'),
        ]
        return parts + stem(), [(590, Y + top / 2, 78), (616, mid + low / 2, 86)], (400, 850)
    arms = [(Y, 704, 'ivory'), (Y + 2 * S, 566, 'gold'), (Y + 4 * S, 744, 'ivory')]
    parts = [(f'M{EDGE} {y}H{x}a{S / 2} {S / 2} 0 0 1 0 {S}H{EDGE}Z', f)
             for y, x, f in arms]
    return parts + stem(), [(x - 4, y + S / 2, 45) for y, x, _ in arms], (300, 760)


def stone(x, y, r):
    hx, hy = x - r * 0.32, y - r * 0.42
    return (f'<circle cx="{x}" cy="{y}" r="{r + 5}" fill="#0A2024" opacity="0.28"/>'
            f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#stone)"/>'
            f'<ellipse cx="{hx:.1f}" cy="{hy:.1f}" rx="{r * 0.3:.1f}" ry="{r * 0.17:.1f}" '
            f'fill="#fff" opacity="0.32" transform="rotate(-32 {hx:.1f} {hy:.1f})"/>')


def svg(body, gold, box='0 0 1024 1024'):
    defs = DEFS.replace('G0', str(gold[0])).replace('G1', str(gold[1]))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{box}">\n'
            f'{defs}\n{body}\n</svg>\n')


def mark():
    parts, stones, gold = shape(LETTER)
    body = '<g filter="url(#sh)">' + ''.join(
        f'<path d="{d}" fill="url(#{f})" stroke="url(#{f})" stroke-width="2"/>'
        for d, f in parts) + '</g>'
    return body + ''.join(stone(*p) for p in stones), gold


def ground(radius):
    r = f'width="1024" height="1024" rx="{radius}"'
    out = f'<rect {r} fill="url(#bg)"/><rect {r} fill="url(#glow)"/>'
    if radius:
        out += ('<rect x="4" y="4" width="1016" height="1016" '
                f'rx="{radius - 4}" fill="none" stroke="url(#rim)" stroke-width="8"/>')
    return out


def flat():
    """The mark in one colour, the stones cut out (Android tints it)."""
    parts, stones, gold = shape(LETTER)
    holes = ''.join(f'<circle cx="{x}" cy="{y}" r="{r + 6}" fill="#000"/>'
                    for x, y, r in stones)
    return ('<mask id="m"><rect x="-600" y="-600" width="2400" height="2400" '
            f'fill="#fff"/>{holes}</mask><g mask="url(#m)" fill="#fff">'
            + ''.join(f'<path d="{d}" stroke="#fff" stroke-width="2"/>'
                      for d, _ in parts) + '</g>'), gold


def draw(text, px):
    png = subprocess.run(
        ['rsvg-convert', '-w', str(px), '-h', str(px)],
        input=text.encode(), capture_output=True, check=True).stdout
    return Image.open(io.BytesIO(png)).convert('RGBA')


def save(img, path):
    full = ROOT / path
    full.parent.mkdir(parents=True, exist_ok=True)
    img.save(full)


def main():
    body, gold = mark()
    tile = svg(ground(230) + body, gold)
    (ROOT / 'tool/icon.svg').write_text(tile, encoding='utf-8')

    res = 'android/app/src/main/res'
    sizes = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    # An adaptive icon is 108 dp wide, the middle 72 dp of it are seen.
    wide = '-256 -256 1536 1536'
    ground_a = svg('<g transform="translate(-256 -256) scale(1.5)">'
                   + ground(0) + '</g>', gold, wide)
    front = svg(f'<g transform="translate(40 40) scale(0.922)">{body}</g>', gold, wide)
    one, _ = flat()
    mono = svg(f'<g transform="translate(40 40) scale(0.922)">{one}</g>', gold, wide)
    for name, k in sizes.items():
        folder = f'{res}/mipmap-{name}'
        save(draw(tile, round(48 * k)), f'{folder}/ic_launcher.png')
        big = round(108 * k)
        save(draw(ground_a, big), f'{folder}/ic_launcher_background.png')
        save(draw(front, big), f'{folder}/ic_launcher_foreground.png')
        save(draw(mono, big), f'{folder}/ic_launcher_monochrome.png')
    xml = ROOT / res / 'mipmap-anydpi-v26/ic_launcher.xml'
    xml.parent.mkdir(parents=True, exist_ok=True)
    xml.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        + ''.join(f'    <{p} android:drawable="@mipmap/ic_launcher_{p}" />\n'
                  for p in ('background', 'foreground', 'monochrome'))
        + '</adaptive-icon>\n', encoding='utf-8')

    ico = ROOT / 'windows/runner/resources/app_icon.ico'
    ico.parent.mkdir(parents=True, exist_ok=True)
    each = [draw(tile, n) for n in (256, 128, 64, 48, 32, 24, 16)]
    each[0].save(ico, sizes=[i.size for i in each], append_images=each[1:])

    # In the app, for the Linux packages and the README.
    save(draw(tile, 512), 'assets/icon.png')
    save(draw(tile, 1024), 'tool/icon_1024.png')
    # The notification icon: white, nothing around it.
    flat_icon = svg(one, gold, '132 142 740 740')
    for name, k in sizes.items():
        save(draw(flat_icon, round(24 * k)),
             f'{res}/drawable-{name}/ic_stat_engines.png')
    # macOS: the tile stands in its own margin (`flutter create` keeps
    # files that are there already).
    mac = svg(ground(230) + body, gold, '-124 -124 1272 1272')
    for px in (16, 32, 64, 128, 256, 512, 1024):
        save(draw(mac, px),
             f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{px}.png')
    print('icons written')


if __name__ == '__main__':
    main()
