#!/bin/sh
# @tests TS-COMP-061
# aspect: result, neighbours, errors, targets, speed, memory
# The data of stages 3 and 4 (03 §2, §3, §5): `Type` and `Sig` (front/meaning/types), the table of
# symbols (front/meaning/symbols), N and its walk (front/meaning/core), the verifier of N
# (front/meaning/verify) and its dump (front/meaning/dump), through their unit checks
# (src/test/ridgun/test core.ridgun):
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:       the same checks built for LLVM and for the x86-64 encoder;
#   speed, memory: a function of n lets in a chain, its locals at scattered places, numbered by
#                  `number locals`, verified and dumped, n = 20 000, 40 000 and
#                  80 000: no fault, the dump grows by one step; the instructions and the peak grow
#                  as n or n log n (tests/runtime/growth.sh, FR-COMP-047 points 10 to 13).
# Not covered here: N made from a source (tests/runtime/run-reader.sh, test reader compose e23)
# and the context of the compiler, which reads no N yet.
# Run from the repository root:  sh tests/runtime/run-core.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/core.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    core: $1"; }
bad() { echo "FAIL  core: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test core.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test core" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" 20000 2>&1); b=$(timeout 120 "$t" 40000 2>&1); c=$(timeout 120 "$t" 60000 2>&1)
  fa=${a%% *}; fb=${b%% *}; fc=${c%% *}; la=${a#* }; lb=${b#* }; lc=${c#* }
  if [ "$fa$fb$fc" = "000" ] && [ "$lb" -gt "$la" ] 2> /dev/null && [ $((lc - lb)) -ge $((lb - la)) ] && [ $((lc - lb)) -le $(((lb - la) * 11 / 10)) ]; then
    ok "no fault; the dump is $la, $lb and $lc bytes at 20 000, 40 000 and 60 000"
  else
    bad "the chains gave '$a', '$b' and '$c' (no fault, the dump growing by one step)"
  fi
  each() { exec $under "$t" "$1"; }
  if grows "instructions each" 20000 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  if grows "peak_kb each" 20000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the data of N, its verifier and its dump"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
