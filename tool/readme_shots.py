#!/usr/bin/env python3
"""Writes the Screenshots section of README.md from the pictures that are
really in docs/screenshots, and checks every link to a file of this
repository, so the README on GitHub never shows a broken picture or link.

    python3 tool/readme_shots.py          # rewrite the section, then check
    python3 tool/readme_shots.py --check  # only check (exit 1 on a problem)

The section lies between <!-- shots:start --> and <!-- shots:end -->.
"""

import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
README = os.path.join(ROOT, 'README.md')
SHOTS = 'docs/screenshots'

# (file, width, alt text) per row; a row keeps only its existing pictures.
ENGINES = [
    [
        ('engines-desktop.png', 98, 'On a computer: the shelf of boards, the engines and an engine\'s page'),
        ('engines-databases.png', 98, 'A game database: the opening tree on the board'),
    ],
    [
        ('engines-home-dark.png', 24, 'The engines'),
        ('engines-engine.png', 24, "An engine's page"),
        ('engines-console.png', 24, 'The console: the moves an engine thinks about'),
        ('engines-learn.png', 24, 'Learn'),
    ],
    [
        ('engines-home-light.png', 24, 'The light theme'),
        ('engines-options.png', 24, 'Every option an engine has'),
        ('engines-apps.png', 24, 'Other apps, step by step'),
        ('engines-settings.png', 24, 'Settings'),
    ],
]
BOARDCRAFT = [
    [
        ('boardcraft-home.png', 19, 'BoardCraft'),
        ('boardcraft-shatranj.png', 19, 'Shatranj'),
        ('boardcraft-mangala.png', 19, 'Mangala'),
        ('boardcraft-xiangqi-iznik-light.png', 19, 'Xiangqi, Iznik theme'),
    ],
    [
        ('boardcraft-shogi-sideways.png', 58, 'Shogi with the screen turned sideways'),
    ],
]


def rows(groups):
    out = []
    for row in groups:
        have = [x for x in row if os.path.isfile(os.path.join(ROOT, SHOTS, x[0]))]
        if not have:
            continue
        out.append('<p align="center">')
        for name, width, alt in have:
            out.append(f'  <img src="{SHOTS}/{name}" width="{width}%" alt="{alt}">')
        out.append('</p>')
    return out


def section():
    lines = rows(ENGINES)
    bc = rows(BOARDCRAFT)
    if bc:
        lines += ['', '**In BoardCraft** — the engines installed here, playing and analysing:', ''] + bc
    if not lines:
        lines = ['<sub>Screenshots follow with the next run of the Screenshots workflow.</sub>']
    else:
        lines += ['', '<sub>The interface of the app with sample data.</sub>']
    return '\n'.join(lines)


def check(text):
    """Links and pictures pointing into the repository that are missing."""
    bad = []
    targets = re.findall(r'\]\(([^)\s]+)\)', text) + re.findall(r'(?:src|href)="([^"]+)"', text)
    heads = {re.sub(r'[^\w\- ]', '', h.lstrip('#').strip().lower()).replace(' ', '-')
             for h in text.split('\n') if h.startswith('#')}
    for t in targets:
        if t.startswith(('http://', 'https://', 'mailto:')):
            continue
        if t.startswith('#'):
            if t[1:] not in heads:
                bad.append(t)
        elif not os.path.exists(os.path.join(ROOT, t.split('#')[0])):
            bad.append(t)
    return bad


def main():
    text = open(README, encoding='utf-8').read()
    if '--check' not in sys.argv:
        start, end = '<!-- shots:start -->', '<!-- shots:end -->'
        a, b = text.index(start) + len(start), text.index(end)
        text = text[:a] + '\n' + section() + '\n' + text[b:]
        with open(README, 'w', encoding='utf-8', newline='\n') as f:
            f.write(text)
    bad = check(text)
    for t in bad:
        print('missing:', t)
    print('README links: ' + ('OK' if not bad else f'{len(bad)} missing'))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
