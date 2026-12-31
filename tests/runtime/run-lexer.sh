#!/bin/sh
# @tests TS-COMP-055
# aspect: result, errors, neighbours, targets, speed, memory
# Stage 1a of the reading (front/read/lexer, 04 and 08 step 1): the bytes of one file to its tokens,
# beside its unit checks (src/test/ridgun/test lexer.ridgun):
#   result, errors, neighbours: the unit checks pass (words, marks, numbers, texts and their code,
#            comments, places, the faults of a text left open or a byte that is no part of the
#            language);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   speed:   n lines of 17 tokens are read in time that grows as n, from n = 10 000
#            (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second step under 2.4
#            times the first); 10 000 and 20 000 lines give 170 000 and 340 000 tokens; up to the
#            moves of 1.1.68.32 they grew as the square;
#   memory:  the peak resident memory grows as n, by the same rule, from n = 20 000 (runs of
#            seconds, where a structure that grows by doubling leaves even steps), read when the run
#            ends.
# Run from the repository root:  sh tests/runtime/run-lexer.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/lexer.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    lexer: $1"; }
bad() { echo "FAIL  lexer: $1"; failed=1; }
src="$repo/src/test/ridgun/test lexer.ridgun"
. "$PWD/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test lexer" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 10000 2>&1); b=$(timeout 120 "$t" 20000 2>&1)
  if [ "$a" = "170000" ] && [ "$b" = "340000" ]; then ok "10000 gives '$a', 20000 gives '$b'"; else bad "result: 10000 gave '$a', 20000 gave '$b'"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 10000 500000000; then ok "lines, instructions: $grown"; else bad "speed of lines, in instructions: $grown"; fi
  if grows "peak_kb each" 20000 4096 4; then ok "lines, peak in KB: $grown"; else bad "memory of lines, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the lexer reads a file to its tokens in one pass"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
