#!/bin/sh
# @tests TS-COMP-049
# aspect: result, targets, speed, memory
# The small types every stage shares (src/main/ridgun/lib/common: map, id, span, diag, graph; 08
# step 0) beside their unit checks (src/test/ridgun/test common.ridgun):
#   result:  the unit checks pass;
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   speed:   a map of n keys and the components of a cycle of n nodes grow as n log n, from
#            n = 10 000 (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second step
#            under 2.4 times the first); with a list as the stack of the walk they grew as the
#            square and 20 000 ran out of memory;
#   memory:  the peak resident memory grows as n log n, by the same rule, from n = 40 000 (runs of
#            seconds, where a structure that grows by doubling leaves even steps), read when the run
#            ends: each addition to a persistent map copies the path to its key.
# Run from the repository root:  sh tests/runtime/run-common.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/common.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    common: $1"; }
bad() { echo "FAIL  common: $1"; failed=1; }
src="$repo/src/test/ridgun/test common.ridgun"
. "$PWD/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test common" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 40000 2>&1); b=$(timeout 120 "$t" 80000 2>&1)
  if [ "$a" = "40000 1 40000" ] && [ "$b" = "80000 1 80000" ]; then ok "40000 gives '$a', 80000 gives '$b'"; else bad "result: 40000 gave '$a', 80000 gave '$b'"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 20000 500000000; then ok "keys and nodes, instructions: $grown"; else bad "speed of keys and nodes, in instructions: $grown"; fi
  if grows "peak_kb each" 40000 4096 4; then ok "keys and nodes, peak in KB: $grown"; else bad "memory of keys and nodes, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the common types hold"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
