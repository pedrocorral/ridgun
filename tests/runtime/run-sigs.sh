#!/bin/sh
# @tests TS-COMP-065
# aspect: result, neighbours, errors, targets, speed, memory, context
# Stage 3d, the signatures (front/meaning/sigs), through its unit checks
# (src/test/ridgun/test sigs.ridgun), over the graph of files of a world made of a map of paths:
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   context:       for every source of tests/cases, src/test/ridgun and src/main/ridgun, the files
#                  its graph reaches on the disk give their signatures (src/test/ridgun/test declare
#                  sources.ridgun, stage 3d), with no diagnostic but in the cases that must not
#                  build (`expect-build-error`) and the sources of tests/runtime/declare-decided.txt;
#   speed, memory: an entry with n types, each with a constructor and a function that takes it, has
#                  3 n + 2 signatures of its sources; the instructions (n = 800, 1 600 and 3 200) and
#                  the peak (n = 8 000 to 32 000, four sizes a doubling: from 2 000 the fitted
#                  steps were 2.40, the first half the cost of starting, 132 MB at 2 000; from
#                  4 000 1.61, and 2.50 in 1.1.68.125 with the same peak at 16 000 as before; from
#                  8 000 2.13, and 1.89 in 1.1.68.127, about 49 KB a type at every doubling; ASSUMPTIONS
#                  A107; at 1 000, 2 000 and 3 000 a block that grows by doubling gave steps of 63
#                  and 120 MB, FINDINGS E103) grow as n or
#                  n log n (tests/runtime/growth.sh, FR-COMP-047 points 10 to 13).
#                  Each constructor reads the row of its type once (`Belongs`, 1.1.68.91, FINDINGS
#                  E127): steps of 0.94e9 and 0.95e9 instructions, 100 and 110 MB of peak.
# Run from the repository root:  sh tests/runtime/run-sigs.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/sigs.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    sigs: $1"; }
bad() { echo "FAIL  sigs: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test sigs.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test sigs" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test declare sources.ridgun" -o "$tmp/sources" --quiet > "$tmp/sources.log" 2>&1
if [ -x "$tmp/sources" ]; then
  # The file of the library is read with each of the others, its faults said there, and is no program: its own words
  # (`Block`, `Region`) are seen in the library alone (FINDINGS E852).
  find tests/cases src/test/ridgun src/main/ridgun -name '*.ridgun' ! -path src/main/ridgun/prelude/prelude.ridgun | sort | tr '\n' '\0' | timeout 1800 xargs -0 -n 50 "$tmp/sources" 3d > "$tmp/sources.txt" 2>&1
  n=$(grep -c '^rows ' "$tmp/sources.txt")
  grep '^said ' "$tmp/sources.txt" | sed -E 's/^said ([^:]*) file [0-9]+ at [0-9]+:.*/\1/' | sort -u > "$tmp/said.txt"
  : > "$tmp/faults.txt"
  while IFS= read -r p; do
    if grep -q 'expect-build-error' "$p"; then continue; fi
    why=$(awk -F'\t' -v p="$p" '$1 == p { print $2 }' tests/runtime/declare-decided.txt)
    if [ -n "$why" ]; then ok "$p: $(grep -c "^said $p " "$tmp/sources.txt") diagnostic(s), decided: $why"; else echo "$p" >> "$tmp/faults.txt"; fi
  done < "$tmp/said.txt"
  if [ "$n" -gt 900 ] && [ ! -s "$tmp/faults.txt" ] && [ "$(grep -vc '^rows \|^said ' "$tmp/sources.txt")" -eq 0 ]; then ok "the signatures of the $n sources, with no diagnostic but in the cases that must not build and the decided ones"; else bad "the signatures of the sources ($n): $(cat "$tmp/faults.txt" | tr '\n' ' ') $(grep "^said $(cat "$tmp/faults.txt") " "$tmp/sources.txt") $(grep -v '^rows \|^said ' "$tmp/sources.txt")"; fi
else
  bad "the run over the sources does not build: $(cat "$tmp/sources.log")"
fi

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 100 2>&1); b=$(timeout 120 "$t" 200 2>&1); c=$(timeout 120 "$t" 300 2>&1)
  if [ "$a $b $c" = "302 602 902" ]; then ok "an entry with n types has 3 n + 2 signatures: $a, $b and $c"; else bad "100, 200 and 300 types gave '$a', '$b' and '$c' signatures, not 302, 602 and 902"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 800 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 8000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the signatures: each written type read once, in the scope of its section"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
