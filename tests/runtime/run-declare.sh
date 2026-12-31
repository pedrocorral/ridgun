#!/bin/sh
# @tests TS-COMP-063
# aspect: result, neighbours, errors, targets, speed, memory, context
# Stage 3b, the symbols (front/meaning/declare, `declare files`), through its unit checks
# (src/test/ridgun/test declare.ridgun), over the graph of files of a world made of a map of paths:
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   context:       for every source of tests/cases, src/test/ridgun and src/main/ridgun, the files
#                  its graph reaches on the disk give their rows (src/test/ridgun/test declare
#                  sources.ridgun), with no diagnostic but in the cases that must not build
#                  (`expect-build-error`) and the sources of tests/runtime/declare-decided.txt;
#   speed, memory: a file of n declarations (a type with a constructor and a function, in turn):
#                  3n rows; the instructions (n = 2 000, 4 000 and 8 000) and the peak (n = 20 000,
#                  40 000 and 80 000) grow as n or n log n (tests/runtime/growth.sh, FR-COMP-047
#                  points 10 to 13).
# Run from the repository root:  sh tests/runtime/run-declare.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/declare.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    declare: $1"; }
bad() { echo "FAIL  declare: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test declare.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test declare" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test declare sources.ridgun" -o "$tmp/sources" --quiet > "$tmp/sources.log" 2>&1
if [ -x "$tmp/sources" ]; then
  find tests/cases src/test/ridgun src/main/ridgun -name '*.ridgun' | sort | tr '\n' '\0' | timeout 1800 xargs -0 -n 50 "$tmp/sources" > "$tmp/sources.txt" 2>&1
  n=$(grep -c '^rows ' "$tmp/sources.txt")
  grep '^said ' "$tmp/sources.txt" | sed -E 's/^said ([^:]*) file [0-9]+ at [0-9]+:.*/\1/' | sort -u > "$tmp/said.txt"
  : > "$tmp/faults.txt"
  while IFS= read -r p; do
    if grep -q 'expect-build-error' "$p"; then continue; fi
    why=$(awk -F'\t' -v p="$p" '$1 == p { print $2 }' tests/runtime/declare-decided.txt)
    if [ -n "$why" ]; then ok "$p: $(grep -c "^said $p " "$tmp/sources.txt") diagnostic(s), decided: $why"; else echo "$p" >> "$tmp/faults.txt"; fi
  done < "$tmp/said.txt"
  if [ "$n" -gt 900 ] && [ ! -s "$tmp/faults.txt" ] && [ "$(grep -vc '^rows \|^said ' "$tmp/sources.txt")" -eq 0 ]; then ok "the rows of the $n sources, with no diagnostic but in the cases that must not build and the decided ones"; else bad "the rows of the sources ($n): $(cat "$tmp/faults.txt" | tr '\n' ' ') $(grep -v '^rows \|^said ' "$tmp/sources.txt")"; fi
else
  bad "the run over the sources does not build: $(cat "$tmp/sources.log")"
fi

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 1000 2>&1); b=$(timeout 120 "$t" 2000 2>&1); c=$(timeout 120 "$t" 3000 2>&1)
  if [ "$a $b $c" = "3002 6002 9002" ]; then ok "a file of n declarations gives 3n rows and two modules: $a, $b and $c"; else bad "1 000, 2 000 and 3 000 declarations gave '$a', '$b' and '$c' rows, not 3002, 6002 and 9002"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 2000 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 20000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the symbols: one row for each declaration, the built-ins first"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
