#!/bin/sh
# @tests TS-COMP-051
# aspect: result, errors, neighbours, targets, speed, memory
# The verifier of the native program (middle/lower/native; 02: a verifier for each stage) and the
# faults the lowering records, beside their unit checks (src/test/ridgun/test native verifier.ridgun):
#   result, errors, neighbours: the unit checks pass (see the test);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   speed:   `on target` and the verifier, over a program of n functions of which every other one
#            asks for the target (`sys os`), grow as n log n, from n = 40 000
#            (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second step under 2.4
#            times the first);
#   memory:  the peak resident memory, by the same rule, from n = 200 000 (runs of seconds, where a
#            structure that grows by doubling leaves even steps), read when the run ends.
# Run from the repository root:  sh tests/runtime/run-native.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/native.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    native: $1"; }
bad() { echo "FAIL  native: $1"; failed=1; }
src="$repo/src/test/ridgun/test native verifier.ridgun"
. "$PWD/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test native verifier" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 200000 2>&1); b=$(timeout 120 "$t" 400000 2>&1)
  if [ "$a" = "0" ] && [ "$b" = "0" ]; then ok "200000 gives '$a', 400000 gives '$b'"; else bad "result: 200000 gave '$a', 400000 gave '$b'"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 40000 500000000; then ok "functions, instructions: $grown"; else bad "speed of functions, in instructions: $grown"; fi
  if grows "peak_kb each" 200000 4096 4; then ok "functions, peak in KB: $grown"; else bad "memory of functions, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the verifier of the native program holds"
exit $failed
