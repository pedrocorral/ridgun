#!/bin/sh
# @seconds 3600
# @tests TS-COMP-066
# aspect: result, neighbours, errors, targets, speed, memory, context
# The leaves of stage 4, the reader of names (front/meaning/reader), through their unit checks
# (src/test/ridgun/test reader.ridgun), and its combiners (front/meaning/compose, src/test/ridgun/test
# reader compose.ridgun):
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   context:       the compiler read as the one program it is, then each program of src/test/ridgun
#                  and tests/cases, to stage 4 (`read program`): every function of every file gives
#                  no internal error, the verifier of N finds no fault in any, and every entry is
#                  read;
#   speed, memory: each measure at its sizes grows as n (tests/runtime/growth.sh, ASSUMPTIONS A105
#                  and A107, FR-COMP-047 points 10 to 13): the instructions at n, 2n and 4n, the
#                  peak at nine sizes from n to 4n. n operands joined by `+` and `*` in turn give a
#                  tree of n operands (instructions from 20 000, peak from 100 000). From
#                  src/test/ridgun/test reader compose.ridgun: a value and n names read left to right
#                  give n calls (2 000; 10 000); a clause of n parameters, each a word, gives n
#                  patterns and no diagnostic (2 000; 4 000); a block of n statements, each binding a
#                  word from the one before, gives n - 1 nested Let and no diagnostic (2 000; 4 000);
#                  a text of n codes is one join of its 2n parts and no diagnostic (2 000; 16 000).
# Run from the repository root:  sh tests/runtime/run-reader.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/reader.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    reader: $1"; }
bad() { echo "FAIL  reader: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test reader.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test reader" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test reader compose.ridgun" -o "$tmp/n-$target" --quiet --target "$target" > "$tmp/n-$target.log" 2>&1
  out=$(timeout 60 "$tmp/n-$target" 2>&1)
  if [ "$out" = "[PASS] test reader compose" ]; then ok "the checks of the combiners pass ($target)"; else bad "the checks of the combiners ($target): $(cat "$tmp/n-$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 1000 2>&1); b=$(timeout 120 "$t" 2000 2>&1)
  if [ "$a $b" = "1000 2000" ]; then ok "n operands joined give a tree of n operands: $a and $b"; else bad "1000 and 2000 operands gave '$a' and '$b' operands, not 1000 and 2000"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 20000 50000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 100000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

t=$tmp/n-x86_64-linux
if [ -x "$t" ]; then
  # The context: the compiler as the one program it is, then each program of the suites; every
  # function of every file of each, read once and verified (paths may hold spaces).
  { echo src/main/ridgun/ridgunc/main.ridgun; find src/test/ridgun tests/cases -name '*.ridgun' | sort; } > "$tmp/entries.txt"
  tr '\n' '\0' < "$tmp/entries.txt" | xargs -0 timeout 1800 "$t" sources > "$tmp/sources.txt" 2>&1
  sed -n 's/^read \(.*\) [0-9]* said, [0-9]* internal, [0-9]* functions, [0-9]* faults$/\1/p' "$tmp/sources.txt" | sort -u > "$tmp/read.txt"
  nf=$(sed -n 's/^read .* \([0-9]*\) functions, [0-9]* faults$/\1/p' "$tmp/sources.txt" | awk '{ n += $1 } END { print n + 0 }')
  ne=$(wc -l < "$tmp/entries.txt"); nr=$(wc -l < "$tmp/read.txt"); ni=$(grep -c '^ice ' "$tmp/sources.txt")
  nu=$(sort "$tmp/entries.txt" | comm -23 - "$tmp/read.txt" | wc -l); ns=$(grep -c '^said ' "$tmp/sources.txt")
  if [ "$nu" -eq 0 ] && [ "$ni" -eq 0 ]; then ok "every function of the compiler and of the $ne programs of the suites reads to stage 4 with no internal error, and the verifier of N finds no fault: $nr files, $nf functions, $ns diagnostics at their cause"; else bad "the context: $nu of $ne entries not read, $ni internal errors: $(grep -m 3 '^ice \|^missing ' "$tmp/sources.txt")"; fi
  a=$(timeout 120 "$t" 100 2>&1); b=$(timeout 120 "$t" 200 2>&1)
  if [ "$a $b" = "100 200" ]; then ok "a value and n names read left to right give n calls: $a and $b"; else bad "100 and 200 names gave '$a' and '$b' calls, not 100 and 200"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 2000 50000000; then ok "instructions, n names read left to right: $grown"; else bad "speed, in instructions, n names read left to right: $grown"; fi
  if grows "peak_kb each" 10000 4096 4; then ok "peak in KB, n names read left to right: $grown"; else bad "memory, in KB, n names read left to right: $grown"; fi
  a=$(timeout 120 "$t" patterns 100 2>&1); b=$(timeout 120 "$t" patterns 200 2>&1)
  if [ "$a / $b" = "100 0 / 200 0" ]; then ok "a clause of n parameters gives n patterns and no diagnostic: $a and $b"; else bad "clauses of 100 and 200 parameters gave '$a' and '$b' (patterns, diagnostics), not '100 0' and '200 0'"; fi
  each() { exec $under "$t" patterns "$1"; }
  if grows "instructions each" 2000 50000000; then ok "instructions, a clause of n parameters: $grown"; else bad "speed, in instructions, a clause of n parameters: $grown"; fi
  if grows "peak_kb each" 4000 4096 4; then ok "peak in KB, a clause of n parameters: $grown"; else bad "memory, in KB, a clause of n parameters: $grown"; fi
  a=$(timeout 120 "$t" block 100 2>&1); b=$(timeout 120 "$t" block 200 2>&1)
  if [ "$a / $b" = "99 0 / 199 0" ]; then ok "a block of n statements gives n - 1 nested Let and no diagnostic: $a and $b"; else bad "blocks of 100 and 200 statements gave '$a' and '$b' (Let, diagnostics), not '99 0' and '199 0'"; fi
  each() { exec $under "$t" block "$1"; }
  if grows "instructions each" 2000 50000000; then ok "instructions, a block of n statements: $grown"; else bad "speed, in instructions, a block of n statements: $grown"; fi
  if grows "peak_kb each" 4000 4096 4; then ok "peak in KB, a block of n statements: $grown"; else bad "memory, in KB, a block of n statements: $grown"; fi
  a=$(timeout 120 "$t" text 100 2>&1); b=$(timeout 120 "$t" text 200 2>&1)
  if [ "$a / $b" = "200 0 / 400 0" ]; then ok "a text of n codes is one join of its 2n parts and no diagnostic: $a and $b"; else bad "texts of 100 and 200 codes gave '$a' and '$b' (parts of the join, diagnostics), not '200 0' and '400 0'"; fi
  each() { exec $under "$t" text "$1"; }
  if grows "instructions each" 2000 50000000; then ok "instructions, a text of n codes: $grown"; else bad "speed, in instructions, a text of n codes: $grown"; fi
  if grows "peak_kb each" 16000 4096 4; then ok "peak in KB, a text of n codes: $grown"; else bad "memory, in KB, a text of n codes: $grown"; fi
else
  bad "no build of the combiners to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the leaves of the reader of names"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
