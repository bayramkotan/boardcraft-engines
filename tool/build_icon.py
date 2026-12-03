#!/usr/bin/env python3
"""Draws the BoardCraft Engines icon and writes it where the platforms want
it (run from the project root; needs Pillow):
  * android/app/src/main/res/mipmap-*/ic_launcher.png   the launcher icon
  * android/app/src/main/res/drawable-*/ic_stat_engines.png
                                                        the notification icon
  * windows/runner/resources/app_icon.ico               the Windows icon
  * tool/icon_1024.png                                  the master picture
The picture: a gold gear on BoardCraft's green lacquer, a board in its
middle (the engines that turn the games). Drawn here, no outside art.
"""

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

N = 1024
SS = 4  # supersampling
W = N * SS
CX = CY = W / 2


def layer():
    return Image.new('RGBA', (W, W), (0, 0, 0, 0))


def gradient(top, bottom):
    g = Image.new('RGBA', (W, W))
    d = ImageDraw.Draw(g)
    for y in range(W):
        t = y / W
        d.line([(0, y), (W, y)],
               fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)) + (255,))
    return g


def gear_mask(r_tip, r_root, hole, teeth=10, top=0.16):
    pts = []
    for i in range(teeth):
        a0 = 2 * math.pi * i / teeth + math.pi / teeth
        flank = (0.5 - top) * 0.55
        for ang, rad in [(-0.5, r_root), (-0.5 + flank, r_root), (-top, r_tip),
                         (top, r_tip), (0.5 - flank, r_root), (0.5, r_root)]:
            a = a0 + ang * 2 * math.pi / teeth
            pts.append((CX + rad * math.cos(a), CY + rad * math.sin(a)))
    m = Image.new('L', (W, W), 0)
    d = ImageDraw.Draw(m)
    d.polygon(pts, fill=255)
    d.ellipse([CX - r_root, CY - r_root, CX + r_root, CY + r_root], fill=255)
    d.ellipse([CX - hole, CY - hole, CX + hole, CY + hole], fill=0)
    return m


R_TIP, R_ROOT, HOLE = W * 0.385, W * 0.325, W * 0.225


def colour_icon():
    img = layer()
    mask = Image.new('L', (W, W), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, W - 1, W - 1], radius=int(W * 0.225), fill=255)
    img.paste(gradient((24, 84, 62), (9, 36, 28)), (0, 0), mask)
    hl = Image.new('L', (W, W), 0)
    ImageDraw.Draw(hl).ellipse([-W * 0.3, -W * 0.6, W * 1.3, W * 0.4], fill=34)
    hl = ImageChops.multiply(hl.filter(ImageFilter.GaussianBlur(W * 0.06)), mask)
    shine = layer()
    shine.paste((255, 255, 255, 255), (0, 0, W, W))
    shine.putalpha(hl)
    img = Image.alpha_composite(img, shine)
    g = gear_mask(R_TIP, R_ROOT, HOLE)
    shadow = layer()
    shadow.paste((0, 0, 0, 255), (0, 0, W, W))
    shadow.putalpha(g.filter(ImageFilter.GaussianBlur(W * 0.014)).point(lambda v: int(v * 0.55)))
    img = Image.alpha_composite(
        img, shadow.transform((W, W), Image.AFFINE, (1, 0, -W * 0.006, 0, 1, -W * 0.016)))
    gold = gradient((248, 216, 118), (190, 132, 38))
    gold.putalpha(g)
    img = Image.alpha_composite(img, gold)
    edge = layer()
    edge.paste((120, 80, 16, 255), (0, 0, W, W))
    edge.putalpha(g.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.GaussianBlur(W * 0.002))
                  .point(lambda v: min(255, v * 2)))
    img = Image.alpha_composite(img, edge)
    well = Image.new('L', (W, W), 0)
    ImageDraw.Draw(well).ellipse([CX - HOLE, CY - HOLE, CX + HOLE, CY + HOLE], fill=255)
    dark = layer()
    dark.paste((10, 40, 30, 255), (0, 0, W, W))
    dark.putalpha(well)
    img = Image.alpha_composite(img, dark)
    bd = HOLE * 0.86
    disc = Image.new('L', (W, W), 0)
    ImageDraw.Draw(disc).ellipse([CX - bd, CY - bd, CX + bd, CY + bd], fill=255)
    board = layer()
    d = ImageDraw.Draw(board)
    n, cs = 5, 2 * bd / 5
    for i in range(n):
        for j in range(n):
            d.rectangle([CX - bd + i * cs, CY - bd + j * cs, CX - bd + (i + 1) * cs, CY - bd + (j + 1) * cs],
                        fill=(244, 234, 210, 255) if (i + j) % 2 == 0 else (22, 86, 64, 255))
    board.putalpha(disc)
    img = Image.alpha_composite(img, board)
    lower = Image.new('L', (W, W), 0)
    ImageDraw.Draw(lower).ellipse([CX - bd, CY - bd + W * 0.03, CX + bd, CY + bd + W * 0.03], fill=255)
    inner = layer()
    inner.paste((0, 0, 0, 255), (0, 0, W, W))
    inner.putalpha(ImageChops.subtract(disc, lower).filter(ImageFilter.GaussianBlur(W * 0.01))
                   .point(lambda v: int(v * 0.5)))
    img = Image.alpha_composite(img, inner)
    ImageDraw.Draw(img).ellipse([CX - bd, CY - bd, CX + bd, CY + bd],
                                outline=(150, 104, 26, 255), width=int(W * 0.007))
    return img.resize((N, N), Image.LANCZOS)


def status_icon():
    """White gear with a 2 x 2 board in it, on transparent (Android tints it)."""
    g = gear_mask(W * 0.46, W * 0.38, W * 0.25)
    d = ImageDraw.Draw(g)
    q = W * 0.17
    d.rectangle([CX - q, CY - q, CX, CY], fill=255)
    d.rectangle([CX, CY, CX + q, CY + q], fill=255)
    img = layer()
    img.paste((255, 255, 255, 255), (0, 0, W, W))
    img.putalpha(g)
    return img.resize((N, N), Image.LANCZOS)


def main():
    icon = colour_icon()
    icon.save('tool/icon_1024.png')
    res = Path('android/app/src/main/res')
    for name, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        d = res / f'mipmap-{name}'
        d.mkdir(parents=True, exist_ok=True)
        icon.resize((px, px), Image.LANCZOS).save(d / 'ic_launcher.png')
    stat = status_icon()
    for name, px in [('mdpi', 24), ('hdpi', 36), ('xhdpi', 48), ('xxhdpi', 72), ('xxxhdpi', 96)]:
        d = res / f'drawable-{name}'
        d.mkdir(parents=True, exist_ok=True)
        stat.resize((px, px), Image.LANCZOS).save(d / 'ic_stat_engines.png')
    ico = Path('windows/runner/resources/app_icon.ico')
    ico.parent.mkdir(parents=True, exist_ok=True)
    icon.save(ico, sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print('icons written')


if __name__ == '__main__':
    main()
