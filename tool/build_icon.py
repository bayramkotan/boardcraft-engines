#!/usr/bin/env python3
"""Draws the icon of BoardCraft Engines and writes it for every platform.

    python3 tool/build_icon.py      (needs Pillow and rsvg-convert)

BoardCraft and BoardCraft Engines share one family of icons, drawn here from
plain shapes: four squares of a board, each with a piece of another game.
  BoardCraft          a go stone, a chess rook, a shogi king, a draughtsman
  BoardCraft Engines  the same board in gold and night blue; a gear with a
                      spark stands in place of the draughtsman
The master drawing is written to tool/icon.svg.
"""

import io
import math
import subprocess
from pathlib import Path

from PIL import Image

ENGINES = True
ROOT = Path(__file__).resolve().parent.parent

# The two colours of the squares.
LIGHT, DARK = ('brass', 'night') if ENGINES else ('ivory', 'teal')
# The middles of the four squares, a little towards the middle of the board.
LEFT, RIGHT, TOP, LOW = 279, 742, 282, 740

DEFS = '''<defs>
<linearGradient id="rim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF" stop-opacity="0.5"/><stop offset="0.25" stop-color="#FFF" stop-opacity="0.05"/><stop offset="1" stop-color="#000" stop-opacity="0.3"/></linearGradient>
<linearGradient id="wood" x1="0" y1="0" x2="0.7" y2="1"><stop offset="0" stop-color="#FFDB8C"/><stop offset="0.55" stop-color="#F5BC55"/><stop offset="1" stop-color="#D98F2C"/></linearGradient>
<linearGradient id="ivory" x1="0" y1="0" x2="0.5" y2="1"><stop offset="0" stop-color="#FFFEFA"/><stop offset="0.6" stop-color="#F9F0DC"/><stop offset="1" stop-color="#E6D5B2"/></linearGradient>
<linearGradient id="teal" x1="0" y1="0" x2="0.6" y2="1"><stop offset="0" stop-color="#27A0B0"/><stop offset="1" stop-color="#0F6C7A"/></linearGradient>
<radialGradient id="black" cx="0.35" cy="0.25" r="0.9"><stop offset="0" stop-color="#6A7C86"/><stop offset="0.35" stop-color="#25313A"/><stop offset="1" stop-color="#070B0E"/></radialGradient>
<radialGradient id="red" cx="0.36" cy="0.26" r="0.95"><stop offset="0" stop-color="#FF8A66"/><stop offset="0.5" stop-color="#E0432A"/><stop offset="1" stop-color="#9A1D12"/></radialGradient>
<filter id="ss" x="-40%" y="-40%" width="180%" height="190%"><feDropShadow dx="0" dy="9" stdDeviation="8" flood-color="#1A0E02" flood-opacity="0.5"/></filter>
<clipPath id="tile"><rect width="1024" height="1024" rx="230"/></clipPath><linearGradient id="night" x1="0" y1="0" x2="0.6" y2="1"><stop offset="0" stop-color="#1D3F4A"/><stop offset="1" stop-color="#0B2029"/></linearGradient>
<linearGradient id="brass" x1="0" y1="0" x2="0.6" y2="1"><stop offset="0" stop-color="#FFD676"/><stop offset="1" stop-color="#E89A2C"/></linearGradient>
</defs>'''


def stone(x, y, r):
    hx, hy = x - r * 0.33, y - r * 0.45
    return (f'<g filter="url(#ss)"><circle cx="{x}" cy="{y}" r="{r}" fill="url(#black)"/></g>'
            f'<ellipse cx="{hx:.1f}" cy="{hy:.1f}" rx="{r * 0.32:.1f}" ry="{r * 0.17:.1f}" '
            f'fill="#fff" opacity="0.35" transform="rotate(-32 {hx:.1f} {hy:.1f})"/>')


def man(x, y, r):
    out = f'<g filter="url(#ss)"><circle cx="{x}" cy="{y}" r="{r}" fill="url(#red)"/></g>'
    for k in (0.74, 0.42):
        out += (f'<circle cx="{x}" cy="{y + r * .02:.1f}" r="{r * k:.1f}" fill="none" '
                f'stroke="#7E140B" stroke-opacity="0.5" stroke-width="{r * .055:.1f}"/>'
                f'<circle cx="{x}" cy="{y + r * .055:.1f}" r="{r * k:.1f}" fill="none" '
                f'stroke="#fff" stroke-opacity="0.45" stroke-width="{r * .03:.1f}"/>')
    return out + (
        f'<path d="M{x - r * .86:.1f} {y - r * .18:.1f}A{r * .88:.1f} {r * .88:.1f} 0 0 1 '
        f'{x - r * .1:.1f} {y - r * .87:.1f}" fill="none" stroke="#fff" stroke-opacity="0.6" '
        f'stroke-width="{r * .06:.1f}" stroke-linecap="round"/>')


KOMA = 'M0 -128L72 -92L98 122H-98L-72 -92Z'
KING = 'M-46 -38H46M0 -38V70M-36 14H36M-54 72H54M24 34L34 50'
ROOK = ('M-84 -118H-48V-92H-19V-118H19V-92H48V-118H84V-52L56 -28C56 20 60 48 74 76'
        'C94 84 100 96 100 122H-100C-100 96 -94 84 -74 76C-60 48 -56 20 -56 -28L-84 -52Z')
SPARK = 'M22 -108L-66 18H-8L-26 108L70 -26H8Z'


def koma(x, y, s):
    return (f'<g transform="translate({x} {y}) scale({s})"><g filter="url(#ss)">'
            f'<path d="{KOMA}" fill="url(#wood)" stroke="#B5762A" stroke-width="5" stroke-linejoin="round"/></g>'
            '<path d="M0 -118L66 -86" stroke="#fff" stroke-opacity="0.7" stroke-width="7" fill="none"/>'
            f'<path d="{KING}" stroke="#2B1505" stroke-width="17" stroke-linecap="round" fill="none"/></g>')


def rook(x, y, s):
    return (f'<g transform="translate({x} {y}) scale({s})"><g filter="url(#ss)">'
            f'<path d="{ROOK}" fill="url(#ivory)" stroke="url(#ivory)" stroke-width="10" stroke-linejoin="round"/></g>'
            '<path d="M-56 -28H56M-70 76H70" stroke="#A98F5E" stroke-opacity="0.6" stroke-width="9"/>'
            '<path d="M-34 -10C-34 24 -38 42 -44 60" stroke="#fff" stroke-width="13" stroke-linecap="round" fill="none"/></g>')


def teeth(x, y, r, n=8, high=1.2):
    pts = []
    for i in range(n):
        for d, k in ((-.30, 1), (-.19, high), (.19, high), (.30, 1)):
            a = (i + d) * 2 * math.pi / n
            pts.append(f'{x + math.cos(a) * r * k:.1f},{y + math.sin(a) * r * k:.1f}')
    return ' '.join(pts)


def spark(x, y, s, colour):
    return (f'<path transform="translate({x} {y}) scale({s})" d="{SPARK}" fill="{colour}" '
            f'stroke="{colour}" stroke-width="16" stroke-linejoin="round"/>')


def gear(x, y, r):
    return (f'<g filter="url(#ss)"><polygon points="{teeth(x, y, r)}" fill="#12303A" '
            'stroke="#12303A" stroke-width="16" stroke-linejoin="round"/></g>'
            + spark(x, y, r / 153, '#FFD067'))


def pieces():
    last = gear(RIGHT, LOW, 150) if ENGINES else man(RIGHT, LOW, 160)
    return stone(LEFT, TOP, 158) + rook(RIGHT, TOP, 1.27) + koma(LEFT, LOW, 1.28) + last


def squares(lo=0, hi=1024):
    """Four squares that meet in the middle, from [lo] to [hi]."""
    n = 512 - lo
    return ''.join(
        f'<rect x="{x}" y="{y}" width="{n + 1}" height="{n + 1}" fill="url(#{f})"/>'
        for x, y, f in ((512, 512, LIGHT), (lo, 512, DARK), (512, lo, DARK), (lo, lo, LIGHT)))


def flat():
    """The pieces in one colour (Android tints them)."""
    def at(x, y, s, inner):
        return f'<g transform="translate({x} {y}) scale({s})">{inner}</g>'
    cut = ''
    if ENGINES:
        last = (f'<polygon points="{teeth(RIGHT, LOW, 150)}" stroke="#fff" stroke-width="16" stroke-linejoin="round"/>')
        cut += spark(RIGHT, LOW, .98, '#000')
    else:
        last = f'<circle cx="{RIGHT}" cy="{LOW}" r="160"/>'
        cut += f'<circle cx="{RIGHT}" cy="{LOW}" r="92" fill="none" stroke="#000" stroke-width="24"/>'
    cut += at(LEFT, LOW, 1.28, f'<path d="{KING}" stroke="#000" stroke-width="20" stroke-linecap="round" fill="none"/>')
    return ('<mask id="m"><rect x="-600" y="-600" width="2400" height="2400" fill="#fff"/>'
            f'{cut}</mask><g mask="url(#m)" fill="#fff"><circle cx="{LEFT}" cy="{TOP}" r="158"/>'
            + at(RIGHT, TOP, 1.27, f'<path d="{ROOK}"/>') + at(LEFT, LOW, 1.28, f'<path d="{KOMA}"/>')
            + last + '</g>')


def svg(body, box='0 0 1024 1024'):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{box}">\n{DEFS}\n{body}\n</svg>\n'


def tile():
    return (f'<g clip-path="url(#tile)">{squares()}{pieces()}</g>'
            '<rect x="5" y="5" width="1014" height="1014" rx="226" fill="none" stroke="url(#rim)" stroke-width="10"/>')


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
    whole = svg(tile())
    (ROOT / 'tool/icon.svg').write_text(whole, encoding='utf-8')

    res = 'android/app/src/main/res'
    sizes = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    # An adaptive icon is 108 dp wide, the middle 72 dp of it are seen, on
    # most phones as a circle: the pieces keep clear of its edge.
    wide = '-256 -256 1536 1536'
    small = '<g transform="translate(77 77) scale(0.85)">'
    ground_a = svg(squares(-256, 1280), wide)
    front = svg(f'{small}{pieces()}</g>', wide)
    mono = svg(f'{small}{flat()}</g>', wide)
    for name, k in sizes.items():
        folder = f'{res}/mipmap-{name}'
        save(draw(whole, round(48 * k)), f'{folder}/ic_launcher.png')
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
    each = [draw(whole, n) for n in (256, 128, 64, 48, 32, 24, 16)]
    each[0].save(ico, sizes=[i.size for i in each], append_images=each[1:])

    # In the app, for the Linux packages and the README.
    save(draw(whole, 512), 'assets/icon.png')
    save(draw(whole, 1024), 'tool/icon_1024.png')
    # The notification icon: white, nothing around it.
    flat_icon = svg(flat(), '102 102 820 820')
    for name, k in sizes.items():
        save(draw(flat_icon, round(24 * k)),
             f'{res}/drawable-{name}/ic_stat_engines.png')
    # macOS: the tile stands in its own margin (`flutter create` keeps
    # files that are there already).
    mac = svg(tile(), '-124 -124 1272 1272')
    for px in (16, 32, 64, 128, 256, 512, 1024):
        save(draw(mac, px),
             f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{px}.png')
    print('icons written')


if __name__ == '__main__':
    main()
