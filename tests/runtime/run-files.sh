#!/bin/sh
# @tests TS-COMP-062
# aspect: result, neighbours, errors, targets, speed, memory
# The graph of files of stage 3a (`files`, src/main/ridgun/lib/front/meaning/files.ridgun), through
# its unit checks (src/test/ridgun/test files.ridgun), in a world made of a map of paths to texts:
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   speed, memory: a chain of n files, each importing the next, in a world that gives the text of
#                  each file from its name (no map of the texts to measure): every file read once
#                  (n = 1 000, 2 000 and 4 000); the instructions (the same n) and the peak (n =
#                  60 000, 120 000 and 180 000) grow as n or n log n. The peak moves in blocks of
#                  tens of MB (32 MB between 42 000 and 44 000 files, nothing between 40 000 and
#                  42 000): steps of 60 000 files, some 240 MB, are what the measure resolves
#                  (tests/runtime/growth.sh, FR-COMP-047 points 10 to 13).
#   result, on the disk: for every source of tests/cases, src/test/ridgun and src/main/ridgun, the
#                  graph reads the files the loader of the build reads (src/test/ridgun/test files
#                  compare.ridgun), from the root of the repository, in its world.
# Not covered here: bundles on a disk in a world of packages set up for them (tests/runtime/
# run-modules.sh reads them through the loader of the build).
# Run from the repository root:  sh tests/runtime/run-files.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/files.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    files: $1"; }
bad() { echo "FAIL  files: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test files.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test files" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test files compare.ridgun" -o "$tmp/compare" --quiet > "$tmp/compare.log" 2>&1
if [ -x "$tmp/compare" ]; then
  find tests/cases src/test/ridgun src/main/ridgun -name '*.ridgun' | sort | tr '\n' '\0' | timeout 1800 xargs -0 -n 50 "$tmp/compare" > "$tmp/compare.txt" 2>&1
  n=$(grep -c '^same ' "$tmp/compare.txt"); d=$(grep -c '^differ ' "$tmp/compare.txt")
  if [ "$d" -eq 0 ] && [ "$n" -gt 900 ]; then ok "the graph reads the files the loader reads, for $n sources"; else bad "the graph and the loader read other files for $d of $((n + d)) sources: $(grep '^differ ' "$tmp/compare.txt" | head -3 | cut -c1-300)"; fi
else
  bad "the comparison does not build: $(head -c 300 "$tmp/compare.log")"
fi

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 1000 2>&1); b=$(timeout 120 "$t" 2000 2>&1); c=$(timeout 120 "$t" 3000 2>&1)
  if [ "$a $b $c" = "1002 2002 3002" ]; then ok "every file of a chain read once: $a, $b and $c files"; else bad "the chains of 1 000, 2 000 and 3 000 files gave '$a', '$b' and '$c' files, not 1002, 2002 and 3002"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 1000 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 60000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the graph of files reads each file once, in the order it is reached"
exit $failed
