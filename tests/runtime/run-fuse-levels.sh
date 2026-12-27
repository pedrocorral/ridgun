#!/bin/sh
# @tests TS-COMP-031
# A fused element-wise loop is in the program three times: for the plain
# x86-64 instructions, for AVX2 and for AVX-512 (FR-COMP-031). The case suite
# runs the widest one this machine has. This builds the fused cases and runs
# them at each level the machine has (RIDGUN_CPU=2 and RIDGUN_CPU=3 keep the
# level down): the output must be the one the case promises.
# What a case promises: the lines `--   <text>` after `-- expect-output:` (another header
# after them is not output). Every process has a bound of memory and of time; the work
# folder is in the cache folder of the user and is removed at the end.
# Run from the repository root: sh tests/runtime/run-fuse-levels.sh
# aspect: targets, result
set -eu
ulimit -v 6000000
ridgunc=${RIDGUNC:-bin/ridgunc}
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base"
tmp=$(mktemp -d "$base/fuselevels.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
failed=0
for case in fused_elementwise_expressions packed_u16_and_u32_tensors_wrap_at_their_width fused_statements_share_one_loop elementwise_selection_by_index tensor_sum_min_and_max_run_in_the_loop mulhi_and_clmul_on_numbers_and_tensors fused_step_repeated_by_its_own_call fused_step_repeated_with_fixed_tensors_and_a_moving_number elementwise_width_conversion elementwise_write_by_index write_every_element_of_a_tensor_in_place write_every_element_by_each_holder writes_in_place_repeated_by_a_counter write_and_read_apart_are_two_loops lent_destination_keeps_its_holders repeated_step_reads_a_tensor_after_a_moving_number steps_that_repeat_by_what_they_are a_total_is_a_number_after_its_loop steps_with_several_stops_or_their_own_condition steps_with_stops_written_other_ways step_in_place_reads_a_table_by_index one_tensor_under_two_names_written_and_read_apart one_loop_of_statements_on_one_tensor_under_two_names real_literal_in_a_loop_that_writes_in_place a_letter_twice_on_one_tensor_is_its_diagonal a_diagonal_stands_wherever_a_tensor_takes_letters; do
  src=tests/cases/tensors/$case.ridgun
  awk '/^-- expect-output:/ { on = 1; next } on && /^--   / { print substr($0, 6); next } { on = 0 }' "$src" > "$tmp/want"
  ends=$(sed -n 's/^-- expect-exit: *//p' "$src"); ends=${ends:-0}
  timeout 600 "$ridgunc" build "$src" -o "$tmp/prog" --quiet
  for level in 2 3 4; do
    RIDGUN_CPU=$level timeout 120 "$tmp/prog" > "$tmp/got" 2>&1 && status=0 || status=$?
    if [ "$status" -eq "$ends" ] && cmp -s "$tmp/want" "$tmp/got"; then
      echo "ok    $case at level $level"
    else
      echo "FAIL  $case at level $level: status $status, not $ends"
      diff "$tmp/want" "$tmp/got" || true
      failed=1
    fi
  done
done
[ "$failed" -eq 0 ] && echo "all levels give the promised output"
exit "$failed"
