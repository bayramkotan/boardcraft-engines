#!/usr/bin/env bash
# Scan 3.1 (international draughts, Fabien Letouzey, GPL-3) from its own
# repository, for the platform of the given compiler:
#
#   native/scan.sh <folder with the clone> <program to make> <c++ command...>
#
# Small changes, because the apps start it from any folder: the
# evaluation file is named on the command line ("scan hub <file>"), there
# need be no scan.ini, and the opening book (a file of its own) is off.
# SCAN_LIBS: libraries that have to stand after the sources (Windows).
set -euo pipefail
src="$1" out="$2"
shift 2
if [ ! -f "$src/.boardcraft" ]; then
  python3 - "$src/src" <<'P'
import sys
folder = sys.argv[1]


def change(name, old, new):
    path = f'{folder}/{name}'
    with open(path, encoding='utf-8') as f:
        text = f.read()
    if text.count(old) != 1:
        sys.exit(f'{name}: "{old}" is not there once')
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text.replace(old, new))


change('eval.cpp', 'std::string("data/eval") + var::variant_name()',
       'var::Eval_File.empty() ? std::string("data/eval") + var::variant_name() : var::Eval_File')
change('var.cpp', 'static std::map<std::string, std::string> Var;',
       'std::string Eval_File;\n\nstatic std::map<std::string, std::string> Var;')
change('var.hpp', 'extern int  TT_Size;', 'extern std::string Eval_File;\nextern int  TT_Size;')
change('var.cpp', 'set("book", "true");', 'set("book", "false");')
change('var.cpp', 'set("bb-size", "5");', 'set("bb-size", "0");')
change('socket.cpp', '#include <arpa/inet.h>', '#include <arpa/inet.h>\n#include <netinet/in.h>')
change('main.cpp', '   var::load("scan.ini");',
       '   if (argc > 2) var::Eval_File = argv[2];\n   else var::load("scan.ini");')
P
  touch "$src/.boardcraft"
fi
"$@" -std=c++14 -O2 -DNDEBUG -fno-rtti -w -o "$out" "$src"/src/*.cpp ${SCAN_LIBS:-}
