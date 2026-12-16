#!/bin/sh
# @tests TS-COMP-054
# aspect: result, errors, neighbours, targets, speed, memory
# The loader of the program reads only through the world the driver gives it (`RgWorld`,
# front/meaning/modules; 04 stage 3), beside its unit checks (src/test/ridgun/test loader world.ridgun):
#   result, errors, neighbours, targets: the unit checks pass, on a world of texts in memory;
#   speed:   a chain of n modules, each importing the next, loads in time that grows as n log n,
#            from n = 2 000 (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second
#            step under 2.4 times the first);
#   memory:  the peak resident memory, by the same rule, from n = 10 000 (runs of seconds, where a
#            structure that grows by doubling leaves even steps), read when the run ends.
# Run from the repository root:  sh tests/runtime/run-loader-world.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/loader.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    loader world: $1"; }
bad() { echo "FAIL  loader world: $1"; failed=1; }
src="$repo/src/test/ridgun/test loader world.ridgun"
. "$PWD/tests/runtime/growth.sh"

for target in x86_64-linux; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test loader world" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 10000 2>&1); b=$(timeout 120 "$t" 20000 2>&1)
  if [ "$a" = "10002" ] && [ "$b" = "20002" ]; then ok "10000 gives '$a', 20000 gives '$b'"; else bad "result: 10000 gave '$a', 20000 gave '$b'"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 2000 500000000; then ok "modules, instructions: $grown"; else bad "speed of modules, in instructions: $grown"; fi
  if grows "peak_kb each" 10000 4096 4; then ok "modules, peak in KB: $grown"; else bad "memory of modules, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the loader reads only through its world"
exit $failed
