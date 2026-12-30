#!/usr/bin/env python3
"""Makes lib/ui/strings_<code>.dart for the languages besides English and
Turkish.

Every text of lib/ui/strings.dart is written as _t('English', 'Türkçe').
tool/i18n/<code>.json maps the English text (as written in the source,
with its $name and ${...} parts) to the translation. For every member of
class S that has a translated text, the part file overrides it with the
same body, each _t(...) replaced by its translation; a member with no
translated text stays English.

    python3 tool/gen_strings.py            write the part files
    python3 tool/gen_strings.py --list     print the English texts (JSON)
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'lib' / 'ui' / 'strings.dart'
I18N = ROOT / 'tool' / 'i18n'

CLASSES = {
    'de': 'SDe',
    'es': 'SEs',
    'fr': 'SFr',
    'it': 'SIt',
    'pt': 'SPt',
    'ru': 'SRu',
    'ja': 'SJa',
    'zh': 'SZh',
    'ar': 'SAr',
    'fa': 'SFa',
    'ur': 'SUr',
    'hi': 'SHi',
    'id': 'SId',
    'az': 'SAz',
    'ko': 'SKo',
}


def skip_string(src, i):
    """Index after the Dart string literal starting at src[i] (' or ")."""
    q = src[i]
    triple = src.startswith(q * 3, i)
    j = i + (3 if triple else 1)
    while j < len(src):
        c = src[j]
        if c == '\\':
            j += 2
            continue
        if triple and src.startswith(q * 3, j):
            return j + 3
        if not triple and c == q:
            return j + 1
        if c == '$' and j + 1 < len(src) and src[j + 1] == '{':
            j = skip_braces(src, j + 1)
            continue
        j += 1
    raise ValueError('unterminated string')


def skip_braces(src, i):
    depth = 0
    j = i
    while j < len(src):
        c = src[j]
        if c in '\'"':
            j = skip_string(src, j)
            continue
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                return j + 1
        j += 1
    raise ValueError('unbalanced braces')


def literals_at(src, i):
    """Adjacent string literals from i: (joined content, end index)."""
    parts = []
    j = i
    while True:
        while j < len(src) and src[j] in ' \t\r\n':
            j += 1
        if j < len(src) and src[j] in '\'"':
            end = skip_string(src, j)
            q = src[j]
            parts.append(src[j + 1:end - 1].replace('\\' + q, q) if q == "'"
                         else src[j + 1:end - 1])
            j = end
        else:
            break
    return ''.join(parts), j


def t_calls(body):
    """(start, end, english) of every _t(...) call in body."""
    out = []
    i = 0
    while True:
        k = body.find('_t(', i)
        if k < 0:
            return out
        if k > 0 and (body[k - 1].isalnum() or body[k - 1] == '_'):
            i = k + 3
            continue
        en, j = literals_at(body, k + 3)
        # Skip the Turkish argument up to the closing parenthesis.
        depth = 1
        while depth:
            c = body[j]
            if c in '\'"':
                j = skip_string(body, j)
                continue
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
            j += 1
        out.append((k, j, en))
        i = j


def members(src):
    """(name, text) of the members of class S that use _t."""
    start = src.index('class S {')
    body_start = src.index('{', start) + 1
    end = skip_braces(src, src.index('{', start))
    out = []
    i = body_start
    decl = re.compile(r'\n  (?:@override\n  )?((?:String|List<String>) '
                      r'(?:get )?(\w+)[^\n]*)')
    while True:
        m = decl.search(src, i, end)
        if not m:
            return out
        j = m.start(1)
        # The member ends at ';' (arrow body) or the matching '}' at depth
        # 0 of parentheses and brackets.
        depth = 0
        k = j
        while k < end:
            c = src[k]
            if c in '\'"':
                k = skip_string(src, k)
                continue
            if c in '([':
                depth += 1
            elif c in ')]':
                depth -= 1
            elif c == '{':
                if depth == 0 and '=>' not in src[j:k]:
                    k = skip_braces(src, k)
                    break
                depth += 1
            elif c == '}':
                depth -= 1
            elif c == ';' and depth == 0:
                k += 1
                break
            k += 1
        text = src[j:k]
        if '_t(' in text:
            out.append((m.group(2), text))
        i = k


def dart_literal(text):
    return "'" + text.replace("'", "\\'") + "'"


def main():
    src = SOURCE.read_text(encoding='utf-8')
    ms = members(src)
    english = []
    for _, text in ms:
        for _, _, en in t_calls(text):
            if en not in english:
                english.append(en)
    if '--list' in sys.argv:
        print(json.dumps(english, ensure_ascii=False, indent=1))
        return
    for code, cls in CLASSES.items():
        path = I18N / f'{code}.json'
        table = json.loads(path.read_text(encoding='utf-8')) if path.exists() else {}
        lines = [
            '// Made by tool/gen_strings.py from tool/i18n/%s.json; do not edit.' % code,
            '// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps',
            '',
            "part of 'strings.dart';",
            '',
            f'class {cls} extends S {{',
            f"  const {cls}() : super('{code}');",
        ]
        done = 0
        for name, text in ms:
            calls = t_calls(text)
            if not any(en in table for _, _, en in calls):
                continue
            out = text
            for a, b, en in reversed(calls):
                if en in table:
                    out = out[:a] + dart_literal(table[en]) + out[b:]
                    done += 1
            lines.append('')
            lines.append('  @override')
            lines.append('  ' + out)
        lines.append('}')
        (ROOT / 'lib' / 'ui' / f'strings_{code}.dart').write_text(
            '\n'.join(lines) + '\n', encoding='utf-8')
        missing = [e for e in english if e not in table]
        print(f'{code}: {done} texts, {len(missing)} still English')


if __name__ == '__main__':
    main()
