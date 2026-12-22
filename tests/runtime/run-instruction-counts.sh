#!/bin/sh
# @tests TS-COMP-002, TS-COMP-047, TS-VM-004
# aspect: speed, targets
# The instructions a turn of a program costs, as the processor counts them (growth.sh, ASSUMPTIONS
# A35): the same in every run, so a cost that rises by one instruction for each block is seen, which
# no time on the clock shows. The table below is the only list: a program of tests/cases, the turns
# it does, and the most instructions a turn may cost built by LLVM (x86_64-linux) and by the encoder
# (x86_64-elf). The start of a program counts too; it is under 0.2 of an instruction a turn here.
#   records, tuples: a block of two values made, kept and let go. A block with no real asks once
#   whether it has one, a tuple never: 3 and 0 instructions more than when no block held a real.
#   reals: a sum of reals in a loop, with no block made.
#   characters: a character read from a tensor and compared with one written, at most 20 by LLVM
#   (FR-COMP-002 AC-6), with no entry of the runtime called in the round.
#   searches: a turn is one search of a tree of 1 008 names that the caller keeps, with ten
#   comparisons of two names beside it; and one search of one or two trees of numbers, kept by the
#   caller or searched at their last use. A search of a kept tree counts nothing at a level.
# Run from the repository root:  sh tests/runtime/run-instruction-counts.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/counts.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
. tests/runtime/growth.sh
failed=0

cat > "$tmp/table.txt" << 'TABLE'
perf/a_million_records_of_two_fields_kept 1000000 264.2 321.2
perf/a_million_tuples_of_two_numbers_kept 1000000 260.2 315.2
perf/a_sum_of_reals_in_a_loop_keeps_no_real 3000000 4.1 38.1
perf/four_million_characters_of_a_tensor_compared 4000000 17.1 127.1
perf/a_search_in_a_tree_the_caller_keeps_costs_no_count 1000000 2200 3370
perf/two_trees_searched_together_and_one_at_its_last_use 2500000 1590 3100
TABLE

run_built() { exec $under "$tmp/$1"; }

while read -r name turns llvm elf; do
  for target in $back_ends; do
    case $target in x86_64-linux) most=$llvm ;; *) most=$elf ;; esac
    if ! RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "tests/cases/$name.ridgun" -o "$tmp/x" --quiet --target "$target" > "$tmp/log" 2>&1; then
      echo "FAIL  $name ($target) does not build: $(head -c 300 "$tmp/log")"; failed=1; continue
    fi
    n=$(instructions run_built x)
    case $n in ''|*[!0-9]*) echo "FAIL  $name ($target): $n"; failed=1; continue ;; esac
    each=$(awk -v n="$n" -v t="$turns" 'BEGIN { printf "%.2f", n / t }')
    if awk -v e="$each" -v m="$most" 'BEGIN { exit !(e <= m) }'; then echo "ok    $name ($target): $each instructions a turn, at most $most"
    else echo "FAIL  $name ($target): $each instructions a turn, at most $most"; failed=1; fi
  done
done < "$tmp/table.txt"

[ "$failed" -eq 0 ] && echo "ok    no turn costs more than its line"
exit $failed
