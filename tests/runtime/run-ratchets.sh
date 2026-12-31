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
# One function for one rule: none is written twice under two names (twins.py). A copy of one, under another name and with other names for what it binds, must be said.
if said=$(python3 -I tests/runtime/twins.py $files); then echo "ok    ratchet a function written twice: none ($said)"
else echo "FAIL  ratchet a function written twice: $(printf '%s\n' "$said" | grep -c .), where none is allowed:"; printf '%s\n' "$said"; failed=1; fi
held=$(mktemp -d); trap 'rm -rf "$held"' EXIT
printf 'fn :: first told [Int] Int => Int\n      first told (x:_) _ =  x\n      first told [] n =  n\n\nfn :: head or [Int] Int => Int\n      head or (k:_) _ =  k\n      head or [] other =  other\n\nfn :: last told [Int] Int => Int\n      last told (_:x) n =  last told x n\n      last told [] n =  n\n' > "$held/two.ridgun"
said=$(python3 -I tests/runtime/twins.py "$held/two.ridgun")
case $said in
  "one function written twice: $held/two.ridgun:1 \`first told\`, $held/two.ridgun:5 \`head or\`") echo "ok    ratchet a function written twice: one with other names is said, and one that does something else is not";;
  *) echo "FAIL  ratchet a function written twice: of three functions, two of them one, it says: $said"; failed=1;;
esac
# A match names every constructor, those of one answer joined by `or` (alternatives.py): two alternatives left apart with one answer must be said, and those that bind a name are not.
if said=$(python3 -I tests/runtime/alternatives.py $files); then echo "ok    ratchet alternatives of one answer left apart: none ($said)"
else echo "FAIL  ratchet alternatives of one answer left apart: $(printf '%s\n' "$said" | grep -c .), where none is allowed:"; printf '%s\n' "$said"; failed=1; fi
printf 'fn :: rank Tier => Int\n      rank t =  t ->\n        | TierOwn => 0\n        | TierDirect => 0\n        | TierFar n => n\n        | TierNear n => n\n        | TierBuiltin => 3\n        | (_, TierOwn) => 4\n        | (TierOwn, _) => 4\n        | (TierFar n, _) => 5\n        | ((TierOwn):_) => 5\n' > "$held/apart.ridgun"
said=$(python3 -I tests/runtime/alternatives.py "$held/apart.ridgun")
case $said in
  "$held/apart.ridgun:4 gives the answer of the alternative above it
$held/apart.ridgun:9 gives the answer of the alternative above it") echo "ok    ratchet alternatives of one answer left apart: two that bind nothing are said, in parentheses too, and two of which one binds a name are not";;
  *) echo "FAIL  ratchet alternatives of one answer left apart: of nine alternatives, two pairs of them of one answer, it says: $said"; failed=1;;
esac
# A group says a failure whole: what a line cuts off is what nobody can read after the run.
cuts=$(grep -nE '(bad "|no "|echo "FAIL |echo "fault ).*(head -c ?[0-9]|head -n? ?[0-9]|cut -c ?1-[0-9])' tests/runtime/*.sh tests/editors/*.sh | grep -v '^tests/runtime/run-ratchets\.sh:')
if [ -z "$cuts" ]; then echo "ok    ratchet a failure cut short: none"
else echo "FAIL  ratchet a failure cut short: $(printf '%s\n' "$cuts" | grep -c .), where none is allowed:"; printf '%s\n' "$cuts"; failed=1; fi
# A rule of stage 8 is left out by its text, and a text that moved is said here, in a second, and not by run-rules.sh after the install: each stands once, with the check it names.
mkdir "$held/tree" && cp -r src "$held/tree/"
if said=$(python3 -I tests/runtime/rules.py write "$held/tree"); then echo "ok    ratchet a rule that stands otherwise than its table: none"
else echo "FAIL  ratchet a rule that stands otherwise than its table: $(printf '%s\n' "$said" | grep -c .), where none is allowed:"; printf '%s\n' "$said"; failed=1; fi
rm -rf "$held/tree"; mkdir "$held/tree" && cp -r src "$held/tree/"
sed -i 's/^      stretch steps *=  */&1 + /' "$held/tree/src/main/ridgun/lib/common/builtins.ridgun"
said=$(python3 -I tests/runtime/rules.py write "$held/tree")
case $said in
  "FAIL  the rule stands otherwise than this test knows (0 times in common/builtins): R18: a stretch is of 16 384 steps: "*) echo "ok    ratchet a rule that stands otherwise than its table: one that moved is said";;
  *) echo "FAIL  ratchet a rule that stands otherwise than its table: of one rule written otherwise it says: $said"; failed=1;;
esac
# An entry of the runtime gives a word, whatever its row says it is for: wasm32 takes one off its stack after each call, and one that gives none is no module there.
wordless() { for entry in $(grep -o 'EntryRow "[a-z_]*"' src/main/ridgun/lib/back/runtime/entries.ridgun | cut -d'"' -f2); do grep -rnE "^define .*@rg_$entry\\(" "$1" | grep -vE ':define ([a-z_]+ )*i64 @'; done; }
none=$(wordless src/main/runtime)
if [ -z "$none" ]; then echo "ok    ratchet an entry of the runtime that gives no word: none"
else echo "FAIL  ratchet an entry of the runtime that gives no word: $(printf '%s\n' "$none" | grep -c .), where none is allowed:"; printf '%s\n' "$none"; failed=1; fi
printf 'define void @rg_room_ended(i64 %%w) {\ndefine i64 @rg_room_put(i64 %%w, i64 %%q, i64 %%v) {\n' > "$held/entries.ll"
if [ "$(wordless "$held/entries.ll" | grep -c 'rg_room_ended')" = 1 ] && [ "$(wordless "$held/entries.ll" | grep -c .)" = 1 ]; then echo "ok    ratchet an entry of the runtime that gives no word: one is said"
else echo "FAIL  ratchet an entry of the runtime that gives no word: of two, one of which gives none, it says: $(wordless "$held/entries.ll")"; failed=1; fi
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
# The check itself: a source with one line more than its module is said.
mkdir -p "$held/prelude" "$held/lib/front/meaning"
cp src/main/ridgun/prelude/embed.sh src/main/ridgun/prelude/prelude.ridgun "$held/prelude/"; cp src/main/ridgun/lib/front/meaning/prelude.ridgun "$held/lib/front/meaning/"
sh "$held/prelude/embed.sh" --check > "$held/said" 2>&1 || { echo "FAIL  generated: a copy of the prelude as it stands is refused: $(cat "$held/said")"; failed=1; }
echo '-- one line more' >> "$held/prelude/prelude.ridgun"
if sh "$held/prelude/embed.sh" --check > "$held/said" 2>&1; then echo "FAIL  generated: a prelude its module does not hold is not said"; failed=1
else echo "ok    generated: a prelude its module does not hold is said"; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
