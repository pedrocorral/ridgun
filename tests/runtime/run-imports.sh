#!/bin/sh
# @tests TS-COMP-050
# aspect: result, errors, context
# The line of the folders (docs/compiler/design/02-architecture.md, 01 rule S1): a folder of
# src/main/ridgun/lib imports common/ and the folders to its left, never one to its right, so no
# cycle between folders can be written. The check `ridgunc lint` will do this over S; until it exists
# this script reads the import lines.
#   result:  every import of the compiler keeps the line;
#   errors:  a copy of the sources with one import to the right, and one with an import of tools/
#            from a stage, are both refused, with the file and the import named;
#   context: back/runtime holds generated data that the code generators link: it stands before
#            back/gen (02 lists it as data and not in the line; FINDINGS E61). tools/ imports common/,
#            front/read and front/meaning only. A folder module (`x/mod.ridgun`) is imported by
#            the name of its folder.
# Run from the repository root:  sh tests/runtime/run-imports.sh
set -u
failed=0
ok() { echo "ok    imports: $1"; }
bad() { echo "FAIL  imports: $1"; failed=1; }

# check ROOT: prints one line for each import against the line; exit 1 when there is one.
check() {
  lib=$1/src/main/ridgun/lib
  find "$lib" -name '*.ridgun' | sort | while read -r f; do
    rel=${f#"$lib"/}
    grep '^import [a-z0-9_.]*$' "$f" | sed 's/^import //' | while read -r m; do
      p=$(echo "$m" | tr . /)
      [ -f "$lib/$p.ridgun" ] || [ -f "$lib/$p/mod.ridgun" ] || continue
      echo "$rel $p"
    done
  done | awk '
    function folder(path,   n, i, f) {
      n = split("front/read front/meaning front/check middle/lower middle/opt back/lir back/runtime back/gen back/out common driver tools", F, " ")
      for (i = 1; i <= n; i++) { f = F[i]; if (index(path "/", f "/") == 1) return f }
      return path
    }
    BEGIN {
      split("common front/read front/meaning front/check middle/lower middle/opt back/lir back/runtime back/gen back/out driver", L, " ")
      for (i in L) rank[L[i]] = i + 0
      tool["common"] = 1; tool["front/read"] = 1; tool["front/meaning"] = 1
    }
    {
      src = folder($1); tgt = folder($2)
      if (src == tgt || tgt == "common") next
      if (src == "tools") { if (tgt in tool) next }
      else if ((src in rank) && (tgt in rank) && rank[tgt] < rank[src]) next
      print $1 " imports " $2 " (" src " may not import " tgt ")"; bad = 1
    }
    END { exit bad }'
}

out=$(check "$PWD"); rc=$?
if [ "$rc" -eq 0 ]; then ok "every import keeps the line of the folders"; else bad "imports against the line:"; echo "$out"; fi

base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/imports.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
for c in right tool; do
  mkdir -p "$tmp/$c/src/main/ridgun/lib"
  cp -r src/main/ridgun/lib/. "$tmp/$c/src/main/ridgun/lib/"
done
sed -i '0,/^import /s//import back.out.elf64\nimport /' "$tmp/right/src/main/ridgun/lib/front/check/typecheck.ridgun"
mkdir -p "$tmp/tool/src/main/ridgun/lib/tools"
sed -i '0,/^import /s//import tools.formatter\nimport /' "$tmp/tool/src/main/ridgun/lib/middle/lower/compiler.ridgun"
o1=$(check "$tmp/right"); r1=$?
o2=$(check "$tmp/tool"); r2=$?
case "$r1 $o1" in "1 front/check/typecheck.ridgun imports back/out/elf64"*) ok "an import to the right is refused and named" ;; *) bad "an import to the right: rc $r1, '$o1'" ;; esac
case "$r2 $o2" in "1 middle/lower/compiler.ridgun imports tools/formatter"*) ok "an import of tools/ from a stage is refused and named" ;; *) bad "an import of tools/ from a stage: rc $r2, '$o2'" ;; esac

[ "$failed" -eq 0 ] && echo "ok    the line of the folders holds"
exit $failed
