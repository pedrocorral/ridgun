#!/bin/sh
# @tests TS-COMP-064
# aspect: result, neighbours, errors, targets, speed, memory, context
# Stage 3c, the trie of templates and the scopes (front/meaning/template, front/meaning/scope),
# through its unit checks (src/test/ridgun/test scope.ridgun), over the graph of files of a world
# made of a map of paths:
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   context:       for every source of tests/cases, src/test/ridgun and src/main/ridgun, the files
#                  its graph reaches on the disk give their scopes (src/test/ridgun/test declare
#                  sources.ridgun, stage 3c), with no diagnostic but in the cases that must not
#                  build (`expect-build-error`) and the sources of tests/runtime/declare-decided.txt;
#   speed, memory: an entry that imports n modules, each offering one module with `export`: its
#                  scope sees n + 4 modules; the instructions (n = 300, 600 and 1 200) and the peak
#                  (n = 8 000 to 32 000, four sizes a doubling: from 2 000 to 8 000 the peak is
#                  the cost of starting and the stairs of the heap, 165 MB at 2 378 and 134 at
#                  2 828, and the line of the first half lay under that of the second, 1.1.68.101
#                  and 1.1.68.102 alike; from 8 000 to 32 000 the steps are 1.88 and 1.91, the
#                  modules a line; ASSUMPTIONS A107) grow as n or n log n (tests/runtime/growth.sh,
#                  FR-COMP-047 points 10 to 13; FINDINGS E57, E109); n modules that each declare and
#                  read one name: the instructions (n = 300, 600 and 1 200) and the peak (n = 1 500
#                  to 6 000, four sizes a doubling: at 1 000, 2 000 and 3 000 one block that grows by doubling gave
#                  steps of 43 and 87 MB, at 1 500 of 98 and 91; FINDINGS E66, E101, E103);
#                  n modules each offering the next and n modules that import the first, each
#                  seeing n + 3 modules: the outlook of `export` is made once for each module and
#                  shared by the sections that import it, so the instructions (n = 300, 600 and 1 200)
#                  and the peak (n = 2 000 to 8 000, four sizes a doubling) grow as n log n, not as the n × n modules
#                  the scopes see in all (FR-COMP-047 point 11; FINDINGS E120).
# Run from the repository root:  sh tests/runtime/run-scope.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/scope.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    scope: $1"; }
bad() { echo "FAIL  scope: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test scope.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test scope" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test declare sources.ridgun" -o "$tmp/sources" --quiet > "$tmp/sources.log" 2>&1
if [ -x "$tmp/sources" ]; then
  find tests/cases src/test/ridgun src/main/ridgun -name '*.ridgun' | sort | tr '\n' '\0' | timeout 1800 xargs -0 -n 50 "$tmp/sources" 3c > "$tmp/sources.txt" 2>&1
  n=$(grep -c '^rows ' "$tmp/sources.txt")
  grep '^said ' "$tmp/sources.txt" | sed -E 's/^said ([^:]*) file [0-9]+ at [0-9]+:.*/\1/' | sort -u > "$tmp/said.txt"
  : > "$tmp/faults.txt"
  while IFS= read -r p; do
    if grep -q 'expect-build-error' "$p"; then continue; fi
    why=$(awk -F'\t' -v p="$p" '$1 == p { print $2 }' tests/runtime/declare-decided.txt)
    if [ -n "$why" ]; then ok "$p: $(grep -c "^said $p " "$tmp/sources.txt") diagnostic(s), decided: $why"; else echo "$p" >> "$tmp/faults.txt"; fi
  done < "$tmp/said.txt"
  if [ "$n" -gt 900 ] && [ ! -s "$tmp/faults.txt" ] && [ "$(grep -vc '^rows \|^said ' "$tmp/sources.txt")" -eq 0 ]; then ok "the scopes of the $n sources, with no diagnostic but in the cases that must not build and the decided ones"; else bad "the scopes of the sources ($n): $(cat "$tmp/faults.txt" | tr '\n' ' ') $(grep "^said $(cat "$tmp/faults.txt") " "$tmp/sources.txt") $(grep -v '^rows \|^said ' "$tmp/sources.txt")"; fi
else
  bad "the run over the sources does not build: $(cat "$tmp/sources.log")"
fi

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 100 2>&1); b=$(timeout 120 "$t" 200 2>&1); c=$(timeout 120 "$t" 300 2>&1)
  if [ "$a|$b|$c" = "104 1|204 1|304 1" ]; then ok "an entry that imports n modules sees n + 4 and reads one name of them once: $a, $b and $c"; else bad "100, 200 and 300 modules gave '$a', '$b' and '$c', not '104 1', '204 1' and '304 1'"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 300 500000000; then ok "instructions, an entry that sees n modules (FINDINGS E57): $grown"; else bad "speed, in instructions, an entry that sees n modules: $grown"; fi
  if grows "peak_kb each" 8000 4096 4; then ok "peak in KB, an entry that sees n modules: $grown"; else bad "memory, in KB, an entry that sees n modules: $grown"; fi
  a=$(timeout 120 "$t" 100 tags 2>&1); b=$(timeout 120 "$t" 200 tags 2>&1); c=$(timeout 120 "$t" 300 tags 2>&1)
  if [ "$a $b $c" = "201 401 601" ]; then ok "n modules that each declare and read one name read it once in each of their two sections and in the entry: $a, $b and $c"; else bad "100, 200 and 300 modules of one name gave '$a', '$b' and '$c' readings, not 201, 401 and 601"; fi
  each() { exec $under "$t" "$1" tags; }
  if grows "instructions each" 300 500000000; then ok "instructions, n modules of one name (FINDINGS E66): $grown"; else bad "speed, in instructions, n modules of one name: $grown"; fi
  if grows "peak_kb each" 1500 4096 4; then ok "peak in KB, n modules of one name: $grown"; else bad "memory, in KB, n modules of one name: $grown"; fi
  a=$(timeout 120 "$t" 100 chain 2>&1); b=$(timeout 120 "$t" 200 chain 2>&1); c=$(timeout 120 "$t" 300 chain 2>&1)
  if [ "$a|$b|$c" = "103 201|203 401|303 601" ]; then ok "n modules that import the first of a chain of n offers each see n + 3 and read its last name, as the modules of the chain do: $a, $b and $c"; else bad "chains of 100, 200 and 300 gave '$a', '$b' and '$c', not '103 201', '203 401' and '303 601'"; fi
  each() { exec $under "$t" "$1" chain; }
  if grows "instructions each" 300 500000000; then ok "instructions, n sections that see a chain of n offers (FINDINGS E120): $grown"; else bad "speed, in instructions, n sections that see a chain of n offers: $grown"; fi
  if grows "peak_kb each" 2000 4096 4; then ok "peak in KB, n sections that see a chain of n offers: $grown"; else bad "memory, in KB, n sections that see a chain of n offers: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the scopes: the tiers of each section, one trie of templates"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
