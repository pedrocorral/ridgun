#!/bin/sh
# @tests TS-COMP-008
# aspect: result, neighbours, errors, targets, context, speed, memory
# The checks of `--strict` over S (src/main/ridgun/lib/front/check/strictness.ridgun), through their
# unit checks (src/test/ridgun/test strict.ridgun):
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   context:       the compiler itself passes `ridgunc check --strict`, every check of the mode;
#   speed, memory: n lines of signatures with comments read and checked, n = 10 000, 20 000 and
#                  40 000: the diagnostics grow by one step; the instructions and the peak grow as
#                  n or n log n (tests/runtime/growth.sh, FR-COMP-047 points 10 to 13).
# Not covered here: the checks of `--strict` over the old tree (the calls, the bodies, the values a
# line drops), which tests/cases/strict holds, and `--strict` through a build (the same cases).
# Run from the repository root:  sh tests/runtime/run-strict.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/strict.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    strict: $1"; }
bad() { echo "FAIL  strict: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test strict.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test strict" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

RIDGUN_NO_CACHE=1 timeout 900 "$ridgunc" check --strict src/main/ridgun/ridgunc/main.ridgun > "$tmp/self.txt" 2>&1
if grep -q 'passed — 0 error(s)' "$tmp/self.txt"; then ok "the compiler passes its own check --strict"; else bad "the compiler under check --strict: $(grep -v '^\[ridgunc check\] Static' "$tmp/self.txt")"; fi

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 10000 2>&1); b=$(timeout 120 "$t" 20000 2>&1); c=$(timeout 120 "$t" 30000 2>&1)
  if [ "$a" -gt 0 ] 2> /dev/null && [ "$b" -gt "$a" ] && [ $((c - b)) -eq $((b - a)) ]; then ok "diagnostics: $a, $b and $c at 10 000, 20 000 and 30 000"; else bad "diagnostics: 10 000 gave '$a', 20 000 gave '$b', 30 000 gave '$c' (growing by one step)"; fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 10000 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 20000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    --strict checks S"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
