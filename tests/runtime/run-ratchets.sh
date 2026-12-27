#!/bin/sh
# @tests TS-COMP-028
# @tests TS-COMP-077
# aspect: context, neighbours
# The patterns docs/compiler/design/01-rules.md §9 counted down while the old code went. Each is at its
# goal since 1.1.68.175, so none is allowed any more: a line of the hand-written files of
# src/main/ridgun/lib and src/main/ridgun/ridgunc that holds one fails, outside the files that are its
# home. Left out: the generated runtimes x86rt, arm64rt and wasmrt, the embedded prelude, lines of 1500
# characters or more.
#   context:    I/O inside stages (01 S2) is read over S by `ridgunc lint`, which allows none
#               (tests/runtime/run-lint.sh, TS-COMP-060);
#   neighbours: a text is taken apart by the lexer and the printer of S, by driver/, by the words on
#               texts every other module calls (common/names) and where a span is read from its file
#               (common/span); a word is told by its text in the lexer and in driver/settings; the names the
#               linker of WebAssembly gives are in the writer of that format (ASSUMPTIONS A213).
# Then each generated file is the one its source gives: the script that writes it makes it again and compares
# (`--check`). A file left behind builds, and is another runtime than the one the IR says (FINDINGS E798).
# Run from the repository root:  sh tests/runtime/run-ratchets.sh
set -u
files=$(find src/main/ridgun/lib src/main/ridgun/ridgunc -name '*.ridgun' | grep -v '/back/runtime/\(x86rt\|arm64rt\|wasmrt\)\.ridgun\|/front/meaning/prelude\.ridgun' | sort)
failed=0
none() {  # none <name> <pattern> [<files that are its home>] [code: comments are not read]
  found=$(for f in $files; do
      [ -n "${3:-}" ] && printf '%s\n' "$f" | grep -qE "$3" && continue
      awk -v f="$f" -v code="${4:-}" 'length($0) < 1500 && !(code != "" && $0 ~ /^ *--/) { print f ":" FNR ": " $0 }' "$f"
    done | grep -E "^[^:]*:[0-9]*: .*($2)")
  if [ -z "$found" ]; then
    echo "ok    ratchet $1: none"
  else
    echo "FAIL  ratchet $1: $(printf '%s\n' "$found" | grep -c .), where 01 §9 allows none:"
    printf '%s\n' "$found"
    failed=1
  fi
}
[ -n "$files" ] || { echo "FAIL  ratchet: no file to read under src/main/ridgun"; exit 1; }
none "reserved names in texts" '"__[a-zA-Z]' '/lib/back/out/wasm\.ridgun$'
none "text surgery" 'str starts with|str contains|str slice|str ends with|str char at' '/lib/front/read/(lexer|print)\.ridgun$|/lib/driver/|/lib/common/(names|span)\.ridgun$'
none "literal tests of a text" '[=!]= "[A-Za-z_|:]' '/lib/front/read/lexer\.ridgun$|/lib/driver/settings\.ridgun$'
none "texts as patterns from the checker on" '\| [^=]*"[A-Za-z_][^"]*"[^=]* => |     [a-z][^="]*"[A-Za-z_][^"]*"[^="]* =  ' '/lib/(common|driver|front/read|front/meaning)/|/ridgunc/' code
none "types as text" 'parse type str|rtype to str'
none "built-in by name at a call site" 'call number "'
none "number sentinels" '\(0 - [12]\)'
none "history comments" 'Up to 1\.[0-9]'
none "a value for a missing key (a map asked with one)" '(key|text|ordered|name|str) map get |ordered get ' '/lib/common/map\.ridgun$' code
none "a value for a missing place (a list asked with one)" 'list (nth|last) or ' '/lib/common/map\.ridgun$' code
none "findings and tasks cited in code" 'FINDINGS|RG-[0-9]+|TASK-[0-9]+'
sources=$files; files=$(find src/main/runtime -name '*.ll' | sort)
none "findings and tasks cited in the runtime" 'FINDINGS|RG-[0-9]+|TASK-[0-9]+'
files=$sources
# A group says a failure whole: what a line cuts off is what nobody can read after the run.
cuts=$(grep -nE '(bad "|no "|echo "FAIL |echo "fault ).*(head -c ?[0-9]|head -n? ?[0-9]|cut -c ?1-[0-9])' tests/runtime/*.sh tests/editors/*.sh | grep -v '^tests/runtime/run-ratchets\.sh:')
if [ -z "$cuts" ]; then echo "ok    ratchet a failure cut short: none"
else echo "FAIL  ratchet a failure cut short: $(printf '%s\n' "$cuts" | grep -c .), where none is allowed:"; printf '%s\n' "$cuts"; failed=1; fi
# A script runs inside the bound of the gate, and no shell gives itself more than it has: one that asks for more is refused, and one with `set -e` ends before its first check.
bound=$(sed -n 's/^bound=\([0-9][0-9]*\)$/\1/p' tests/gate.sh)
[ -n "$bound" ] || { echo "FAIL  ratchet: tests/gate.sh says no bound of memory"; exit 1; }
over=$(find tests -name '*.sh' -exec grep -nHE 'ulimit -v [0-9]' {} + | awk -v bound="$bound" '{ n = $0; sub(/.*ulimit -v /, "", n); if (n + 0 > bound) print }')
if [ -z "$over" ]; then echo "ok    ratchet more memory than the gate has: none"
else echo "FAIL  ratchet more memory than the gate has ($bound KB): $(printf '%s\n' "$over" | grep -c .), where none is allowed:"; printf '%s\n' "$over"; failed=1; fi
for script in src/main/ridgun/prelude/embed.sh src/main/runtime/build-linux.sh src/main/runtime/build-wasm32.sh; do
  if said=$(sh "$script" --check 2>&1); then echo "ok    generated: what $script writes is what its source gives"
  else echo "FAIL  generated: $said"; failed=1; fi
done
exit $failed
