#!/bin/sh
# @tests TS-COMP-066
# aspect: result, neighbours, errors, targets, speed, memory
# The leaves of stage 4, the reader of names (front/meaning/reader), through their unit checks
# (src/test/ridgun/test reader.ridgun):
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   speed, memory: n operands joined by `+` and `*` in turn give a tree of n operands; the
#                  instructions (n = 20 000, 40 000 and 60 000) and the peak (n = 100 000, 200 000
#                  and 300 000) grow as n or n log n (tests/runtime/growth.sh, FR-COMP-047 points
#                  10 to 13).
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
  if [ "$out" = "[PASS] test reader" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 1000 2>&1); b=$(timeout 120 "$t" 2000 2>&1)
  if [ "$a $b" = "1000 2000" ]; then ok "n operands joined give a tree of n operands: $a and $b"; else bad "1000 and 2000 operands gave '$a' and '$b' operands, not 1000 and 2000"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 20000 50000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 100000 4096; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the leaves of the reader of names"
exit $failed
