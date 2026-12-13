#!/bin/sh
# @tests TS-COMP-051
# aspect: result, errors, neighbours, targets, speed, memory
# The verifier of the native program (middle/lower/native; 02: a verifier for each stage) and the
# faults the lowering records, beside their unit checks (src/test/ridgun/test native verifier.ridgun):
#   result, errors, neighbours: the unit checks pass (see the test);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   speed:   `on target` and the verifier, over a program of n functions of which every other one
#            asks for the target (`sys os`), grow as n log n: 400 000 functions take less than 3
#            times 200 000, plus 300 ms (2 670 ms and 1 283 ms on 2026-12-13, 1.1.68.28);
#   memory:  the peak resident memory of 400 000 functions is less than 2.5 times that of 200 000.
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
ms() { echo $(( $(date +%s%N) / 1000000 )); }

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test native verifier" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  t0=$(ms); a=$(timeout 120 "$t" 200000 2>&1); t1=$(ms); b=$(timeout 120 "$t" 400000 2>&1); t2=$(ms)
  small=$((t1 - t0)); large=$((t2 - t1))
  if [ "$a" = "0" ] && [ "$b" = "0" ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "400 000 functions take $large ms, 200 000 take $small ms"; else bad "speed: 200 000 gave '$a' in $small ms, 400 000 gave '$b' in $large ms"; fi
  peak() {
    "$t" "$1" > /dev/null 2>&1 &
    pid=$!
    top=0
    while kill -0 "$pid" 2> /dev/null; do
      v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
      case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
      sleep 0.01
    done
    wait "$pid"
    echo "$top"
  }
  p2=$(peak 200000); p4=$(peak 400000)
  if [ "$p2" -gt 0 ] && [ $((2 * p4)) -lt $((5 * p2)) ]; then ok "the peak of 400 000 is $p4 KB, of 200 000 $p2 KB"; else bad "memory: the peak of 400 000 is $p4 KB, of 200 000 $p2 KB (at most 2.5 times)"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the verifier of the native program holds"
exit $failed
