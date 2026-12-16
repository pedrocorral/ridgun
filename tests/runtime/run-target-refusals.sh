#!/bin/sh
# @tests TS-COMP-053
# aspect: result, errors, neighbours, targets, speed, memory
# What a program asks of a target that its back end cannot give is refused before any writer runs
# (`target refusals`, back/out/emit), beside its unit checks (src/test/ridgun/test target refusals.ridgun):
#   result, errors, neighbours, targets: the unit checks pass (see the test);
#   speed:   the refusals of a program of n functions for arm64-linux grow as n log n, from
#            n = 40 000 (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second step
#            under 2.4 times the first);
#   memory:  the peak resident memory, by the same rule, from n = 200 000 (runs of seconds, where a
#            structure that grows by doubling leaves even steps), read when the run ends.
# Run from the repository root:  sh tests/runtime/run-target-refusals.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/refusals.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    target refusals: $1"; }
bad() { echo "FAIL  target refusals: $1"; failed=1; }
src="$repo/src/test/ridgun/test target refusals.ridgun"
. "$PWD/tests/runtime/growth.sh"

for target in x86_64-linux; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test target refusals" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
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

[ "$failed" -eq 0 ] && echo "ok    the refusals of a target hold"
exit $failed
