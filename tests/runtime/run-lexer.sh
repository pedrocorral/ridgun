#!/bin/sh
# @tests TS-COMP-055
# aspect: result, errors, neighbours, targets, speed, memory
# Stage 1a of the reading (front/read/lexer, 04 and 08 step 1): the bytes of one file to its tokens,
# beside its unit checks (src/test/ridgun/test lexer.ridgun):
#   result, errors, neighbours: the unit checks pass (words, marks, numbers, texts and their code,
#            comments, places, the faults of a text left open or a byte that is no part of the
#            language);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   speed:   n lines of 17 tokens are read in time that grows as n: 20 000 lines take less than
#            3 times 10 000, plus 300 ms (557 ms and 294 ms on 2026-12-13; up to the moves of
#            1.1.68.32 they grew as the square);
#   memory:  the peak resident memory of 20 000 lines is less than 2.5 times that of 10 000.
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
ms() { echo $(( $(date +%s%N) / 1000000 )); }

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test lexer" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  t0=$(ms); a=$(timeout 120 "$t" 10000 2>&1); t1=$(ms); b=$(timeout 120 "$t" 20000 2>&1); t2=$(ms)
  small=$((t1 - t0)); large=$((t2 - t1))
  if [ "$a" = "170000" ] && [ "$b" = "340000" ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "20 000 lines take $large ms, 10 000 take $small ms"; else bad "speed: 10 000 lines gave '$a' in $small ms, 20 000 gave '$b' in $large ms (at most 3 times plus 300 ms)"; fi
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
  p2=$(peak 10000); p4=$(peak 20000)
  if [ "$p2" -gt 0 ] && [ $((2 * p4)) -lt $((5 * p2)) ]; then ok "the peak of 20 000 lines is $p4 KB, of 10 000 $p2 KB"; else bad "memory: the peak of 20 000 lines is $p4 KB, of 10 000 $p2 KB (at most 2.5 times)"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the lexer reads a file to its tokens in one pass"
exit $failed
