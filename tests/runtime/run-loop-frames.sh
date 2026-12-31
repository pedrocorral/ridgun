#!/bin/sh
# @tests TS-COMP-011
# aspect: speed, targets
# No round of the loops below reads or writes a word of the frame: what a loop works on lies in registers, whatever stands
# beside it and whatever its way out calls (docs/compiler/design/07-back.md, the home of a slot). It is read in the listing of
# stage 10 of the encoder of x86-64 (loop_frames.py). For LLVM the registers are its own to give, and the line of
# run-instruction-counts.sh holds the round. A time of the whole program does not see it: the loop of the second case waited 12
# cycles a round for its own write and ended in time (FINDINGS E875).
# not run on wasm32: its slots are locals of the machine, and it has no frame of this kind.
# Run from the repository root:  sh tests/runtime/run-loop-frames.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/frames.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
for c in perf/seven_sums_a_round_of_nine_values_alive_touch_no_frame perf/a_sum_of_ints_beside_one_of_reals_in_a_loop_touches_no_frame perf/a_sum_of_reals_in_a_loop_keeps_no_real; do
  if ! timeout 120 "$ridgunc" dump --stage 10e "tests/cases/$c.ridgun" > "$tmp/listing" 2>&1; then
    echo "FAIL  loop-frames: $c has no listing: $(cat "$tmp/listing")"; failed=1; continue
  fi
  touched=$(python3 -I tests/runtime/loop_frames.py "$tmp/listing"); r=$?
  if [ $r -ne 0 ]; then echo "FAIL  loop-frames: no loop is found in $c"; failed=1
  elif [ "$touched" -ne 0 ]; then echo "FAIL  loop-frames: the rounds of $c read or write the frame $touched times"; failed=1
  else echo "ok    loop-frames: $c"; fi
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ $failed -eq 0 ] || exit 1
