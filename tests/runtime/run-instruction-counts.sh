#!/bin/sh
# @tests TS-COMP-002, TS-COMP-047, TS-VM-004
# aspect: speed, targets
# The instructions a turn of a program costs, as the processor counts them (growth.sh, ASSUMPTIONS
# A35): the same in every run, so a cost that rises by one instruction for each block is seen, which
# no time on the clock shows. The table below is the only list: a program of tests/cases, the turns
# it does, the most a requirement allows a turn on every target (- when none says a number), and the
# line drawn from the measure for LLVM (x86_64-linux) and for the encoder (x86_64-elf), which keeps what
# was gained. The lower of the two is the bound: a line from a measure never lets pass what a
# requirement refuses (FINDINGS E688). The start of a program counts too; it is under 0.2 of an instruction a turn here.
#   records, tuples: a block of two values made, kept and let go. A block with no real asks once
#   whether it has one, a tuple never: 3 and 0 instructions more than when no block held a real.
#   reals: a sum of reals in a loop, with no block made.
#   characters: a character read from a tensor and compared with one written, at most 20
#   on every target (FR-COMP-002 AC-6), with no entry of the runtime called in the round.
#   tables: a byte read, and a table of 256 read at it: no place, rank or size is asked, as the types
#   write them.
#   searches: a turn is one search of a tree of 1 008 names that the caller keeps, with half
#   a walk of ten steps beside it, the yardstick of its time; and one search of one or two trees of numbers, kept by the
#   caller or searched at their last use. A search of a kept tree counts nothing at a level.
#   sums: seven sums and a difference a round, nine values alive across them; the entry that stands beside each keeps the
#   registers, so no value goes through memory for it (FINDINGS E807).
#   items: the items of a list added by index, from a list whole and from one without its first item: the bounds are asked
#   once a loop and no turn asks them (FINDINGS E821).
#   maps: an element of the new tensor and the new list two maps make, of a thousand elements and of a hundred
#   thousand: each is written once, by the map, and nothing fills the block before (FINDINGS E826).
#   records of a list: one made, mapped, kept or let go by a filter, and read by a round of the program, each at the last use of
#   its list; and one read by `fold` and by that round in a list that is read again, which takes what it took before any round
#   took the items of a list (FR-COMP-047 AC-14).
#   groups: a group of two `||` lines nobody comes for, against the same two lines written plainly, on one processor: at most 125 instructions more, for lines of five rounds and for lines
#   of ten alike. It is the small fixed cost point 15 of FR-COMP-047 allows, so it does not grow with the lines (16 R15); in time it is under 5 ns, which no clock tells in a group of 28.
#   check: `ridgunc check` of a program of one line, in all: at most the 278 millions the compiler
#   before the rewrite took (FINDINGS E622). It is what every check pays before the program itself: the
#   rows of the built-ins and the prelude read, and the types of what the program reaches.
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
perf/a_million_records_of_two_fields_kept 1000000 - 257.9 276.9
perf/a_million_tuples_of_two_numbers_kept 1000000 - 253.9 270.9
perf/a_sum_of_reals_in_a_loop_keeps_no_real 3000000 - 4.1 7.1
perf/four_million_characters_of_a_tensor_compared 4000000 20 16.1 18.8
perf/a_table_of_bytes_read_at_a_byte_asks_nothing 10000000 - 18.1 27.1
perf/a_search_in_a_tree_the_caller_keeps_costs_no_count 1000000 - 1872.5 2127.7
perf/two_trees_searched_together_and_one_at_its_last_use 2500000 - 1555.3 1938.7
perf/seven_sums_a_round_of_nine_values_alive_touch_no_frame 3000000 - 52.8 64.0
perf/a_sum_of_ints_beside_one_of_reals_in_a_loop_touches_no_frame 3000000 - 12.2 18.3
perf/a_loop_over_the_items_of_a_list_asks_its_bounds_once 4499499 - 24.5 35.8
perf/a_map_of_a_thousand_elements_writes_each_once 4000000 - 71.2 105.7
perf/a_map_of_a_hundred_thousand_elements_writes_each_once 4000000 - 72.1 106.8
perf/the_records_of_a_list_at_its_last_use_are_taken_by_each_round_over_it 1000000 - 370.6 425.9
perf/the_records_of_a_list_read_again_are_only_read 2000000 - 115.3 143.0
TABLE
# A limit that is no number would compare as a text and hold always.
unread=$(grep -vE '^[a-z_0-9/]+ [0-9]+ (-|[0-9.]+) [0-9.]+ [0-9.]+$' "$tmp/table.txt")
[ -z "$unread" ] || { echo "FAIL  a line of the table is not a name, its turns and its limits: $unread"; exit 1; }

run_built() { exec $under "$tmp/$1"; }

while read -r name turns asked llvm elf; do
  for target in $back_ends; do
    case $target in x86_64-linux) most=$llvm ;; *) most=$elf ;; esac
    most=$(awk -v m="$most" -v a="$asked" 'BEGIN { print (a != "-" && a + 0 < m + 0) ? a : m }')
    if ! RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "tests/cases/$name.ridgun" -o "$tmp/x" --quiet --target "$target" > "$tmp/log" 2>&1; then
      echo "FAIL  $name ($target) does not build: $(cat "$tmp/log")"; failed=1; continue
    fi
    n=$(instructions run_built x)
    case $n in ''|*[!0-9]*) echo "FAIL  $name ($target): $n"; failed=1; continue ;; esac
    each=$(awk -v n="$n" -v t="$turns" 'BEGIN { printf "%.2f", n / t }')
    if awk -v e="$each" -v m="$most" 'BEGIN { exit !(e <= m) }'; then echo "ok    $name ($target): $each instructions a turn, at most $most"
    else echo "FAIL  $name ($target): $each instructions a turn, at most $most"; failed=1; fi
  done
done < "$tmp/table.txt"

cat > "$tmp/group.ridgun" << 'R'
fn :: spun Int Int => Int
      spun 0 acc =  acc
      spun k acc =  spun (k - 1) ((acc * 31 + k) % 1000003)

fn :: grouped Int Int => Int
      grouped n seed =
        || spun n seed -> a
        || spun n (seed + 1) -> b
        (a * 7 + b) % 1000003

fn :: plain Int Int => Int
      plain n seed =
        a = spun n seed
        b = spun n (seed + 1)
        (a * 7 + b) % 1000003

fn :: many Bool Int Int Int => Int
      many _ _ 0 acc =  acc
      many True n k acc =  many True n (k - 1) ((acc + (grouped n k)) % 1000003)
      many False n k acc =  many False n (k - 1) ((acc + (plain n k)) % 1000003)

-- the rounds of a line: five, or ten when the program is given "ten"; the lines of a group, or plain ones when it is given "plain"
fn :: main => ()
      main =
        given = (w => (cli args) list contains w)
        n = (given "ten") ->
          | True => 10
          | False => 5
        echo (many (not (given "plain")) n 100000 0)
R
one=$(python3 -I -c 'import os; print(min(os.sched_getaffinity(0)))')
run_group() { exec $under taskset -c "$one" "$tmp/group" $1; }
if ! RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/group.ridgun" -o "$tmp/group" --quiet > "$tmp/log" 2>&1; then echo "FAIL  the group of two lines does not build: $(cat "$tmp/log")"; failed=1
else
  for rounds in five ten; do
    g=$(instructions run_group "$rounds"); p=$(instructions run_group "$rounds plain")
    case $g$p in ''|*[!0-9]*) echo "FAIL  a group of two lines of $rounds rounds: $g, $p"; failed=1; continue ;; esac
    more=$(((g - p) / 100000))
    if [ "$more" -le 125 ]; then echo "ok    a group of two lines of $rounds rounds: $more instructions more than plain lines, at most 125"
    else echo "FAIL  a group of two lines of $rounds rounds: $more instructions more than plain lines, at most 125"; failed=1; fi
  done
fi

printf 'fn :: main => ()\n      main =  echo 1\n' > "$tmp/one.ridgun"
run_check() { exec $under "$ridgunc" check "$tmp/$1.ridgun"; }
n=$(instructions run_check one)
case $n in
  ''|*[!0-9]*) echo "FAIL  check of a program of one line: $n"; failed=1 ;;
  *) if [ "$n" -le 278000000 ]; then echo "ok    check of a program of one line: $n instructions, at most 278000000"
     else echo "FAIL  check of a program of one line: $n instructions, at most 278000000"; failed=1; fi ;;
esac

[ "$failed" -eq 0 ] && echo "ok    no turn costs more than its line"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
