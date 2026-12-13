#!/bin/sh
# @tests TS-COMP-049
# aspect: result, targets, speed, memory
# The small types every stage shares (src/main/ridgun/lib/common: map, id, span, diag, graph; 08
# step 0) beside their unit checks (src/test/ridgun/test common.ridgun):
#   result:  the unit checks pass;
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   speed:   a map of n keys and the components of a cycle of n nodes grow as n log n: 80 000
#            take less than 3 times 40 000 (1 820 ms and 845 ms on 2026-12-13; with a list as the
#            stack of the walk they grew as the square and 20 000 ran out of memory);
#   memory:  the peak resident memory grows as n log n: 80 000 take less than 2.5 times 40 000
#            (1 441 076 KB and 684 872 KB on 2026-12-13: each addition to a persistent map
#            copies the path to its key).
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
ms() { echo $(( $(date +%s%N) / 1000000 )); }

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test common" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  t0=$(ms); a=$(timeout 120 "$t" 40000 2>&1); t1=$(ms); b=$(timeout 120 "$t" 80000 2>&1); t2=$(ms)
  small=$((t1 - t0)); large=$((t2 - t1))
  if [ "$a" = "40000 1 40000" ] && [ "$b" = "80000 1 80000" ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "80 000 take $large ms, 40 000 take $small ms"; else bad "speed: 40 000 gave '$a' in $small ms, 80 000 gave '$b' in $large ms (at most 3 times plus 300 ms)"; fi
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
  p40=$(peak 40000); p80=$(peak 80000)
  if [ "$p40" -gt 0 ] && [ $((2 * p80)) -lt $((5 * p40)) ]; then ok "the peak of 80 000 is $p80 KB, of 40 000 $p40 KB"; else bad "memory: the peak of 80 000 is $p80 KB, of 40 000 $p40 KB (at most 2.5 times)"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the common types hold"
exit $failed
