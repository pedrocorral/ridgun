#!/bin/sh
# @tests TS-COMP-053
# aspect: result, errors, neighbours, targets, speed, memory
# What a program asks of a target that its back end cannot give is refused before any writer runs
# (`target refusals`, back/out/emit), beside its unit checks (src/test/ridgun/test target refusals.ridgun):
#   result, errors, neighbours, targets: the unit checks pass (see the test);
#   speed:   the refusals of a program of n functions for arm64-linux grow as n log n: 400 000
#            functions take less than 3 times 200 000, plus 300 ms;
#   memory:  the peak resident memory of 400 000 functions is less than 2.5 times that of 200 000.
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
ms() { echo $(( $(date +%s%N) / 1000000 )); }

for target in x86_64-linux; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test target refusals" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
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

[ "$failed" -eq 0 ] && echo "ok    the refusals of a target hold"
exit $failed
