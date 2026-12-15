#!/bin/sh
# How a cost grows with the size n of what a program is given: one rule for every check of speed
# and memory of tests/runtime (FR-COMP-047 p10 to p13), read by the scripts that measure (`.` it).
# A cost is measured at n, 2n and 3n. The cost of starting the program, and any other part that
# does not depend on n, is the same in all three and leaves the two steps, from n to 2n and from 2n
# to 3n. The second step must be less than 1.2 times the first: a cost that grows as n gives 1,
# n log n 1.05 (at 20 000), n^1.25 1.14, n^1.5 1.30, the square 5/3; FR-COMP-047 p11 allows n log n
# at most, so 1.2 leaves room for it and refuses n^1.5. The first step must be at least the floor
# given, so that the work of n stands well above what any run does whatever its size; under it the
# check fails saying so, and the sizes are raised, not the bound.
# Why not two sizes against a bound such as `2n < 3 times n + 300 ms`: with a cost of starting and
# a slack, a cost that grows as the square passes (146 ms for 10 000 lines allows 738 ms, and the
# square gives 584). Why not the cost at 0 taken from n and 2n: a program given nothing runs in a
# few ms, and the steps of the sizes take the cost of starting away with no measure of it.
#   grows COST N FLOOR   COST is a command that prints the cost of a size (the words of COST, then
#                        the size); sets `grown` to what was measured; status 0 when it holds.
#   instructions RUN n   the instructions the program runs for `RUN n`, counted by valgrind
#                        (cachegrind, no cache simulated); "no-valgrind" when it is not installed,
#                        which the check refuses as a run with no measure.
#   peak_kb RUN n        the peak resident memory of `RUN n` and of what it starts, in KB, as the
#                        kernel gives it when the run ends (`busybox time -v`, from wait4), with
#                        transparent huge pages off for the run (tests/runtime/nothp.py);
#                        "no-busybox" or "no-python3" when one is not installed. Why huge pages
#                        off: where they are `always`, khugepaged merges a region of 2 MB with as
#                        few as one page present (max_ptes_none 511) when its scan, every 10 s,
#                        passes, so the peak counts pages the program never touched, by the
#                        timing of the scan (FINDINGS E112: 274 of 346 MB of one run were huge
#                        pages; one run of 469 MB among more than 20 of 346). Not VmHWM read from /proc
#                        while it runs: a run can end between two reads (the layout of 60 000
#                        lines read 255 524 KB in one run and 283 176 KB in another; the kernel
#                        gives 255 456 and 255 160). Memory is measured at sizes whose runs take
#                        seconds: a structure that grows by doubling makes the steps of small sizes
#                        uneven, the same in every run (the layout of 5 000 lines: steps of 24 668
#                        and 18 388 KB; of 20 000: 83 008 and 84 936). A run whose peak is one value
#                        that grows by doubling is uneven at every size: the heap gives a block
#                        above 4 KiB at a power of two and keeps it (heap.ll), so that peak climbs
#                        by stairs (the code of the pure x86-64 encoder, a list of Int: 49, 76, 88,
#                        80, 82, 129 and 139 MB over `check` for 3 000 to 9 000 functions).
#   self_kb RUN n        the peak resident memory of the compiler alone in `RUN n`, in KB: the last
#                        line of `--timings` (VmHWM of the process, read by the compiler as it
#                        ends), not the programs it starts. For a build: the instructions and the
#                        peak are then both those of the compiler (ASSUMPTIONS A36). Needs `repo`,
#                        the root of the repository (tests/runtime/timed.sh).
#   back_ends            the targets a measure of a build runs for, each with its own lines
#                        (FR-COMP-047 p12: every back end, in the gate): LLVM (`x86_64-linux`) and
#                        the pure x86-64 encoder (`x86_64-elf`). The encoder keeps its tables of
#                        labels as lists and its code as a list of Int until step 5a (ASSUMPTIONS
#                        A9): a square in time and stairs in memory, so its lines fail, each with
#                        its name, until then, as the cases of ASSUMPTIONS A37 do (FINDINGS E121).
# Why instructions and not the time on the clock or on the CPU (ASSUMPTIONS A35): with other work
# on the machine, the time of one lint of 40 000 lines, the least of three, was 4 924 ms in one run
# and 5 319 ms in the next, and the CPU time of 60 000 lines 7 919 ms and 9 003 ms; a program
# whose instructions grow by steps of 1.006 then showed steps of 1.29. The instructions are the
# same in every run of the same program on the same input, so the check of a line never fails by
# chance and the check of a square never passes by it.
# RUN is a shell function whose last command is `exec $under PROGRAM ...`: `under` is the counter
# of instructions or of memory, which runs the program and says what it measured. The output of the
# program is not read here: each script checks what its program prints by runs of its own.

back_ends="x86_64-linux x86_64-elf"

grows() {
  g1=$($1 "$2"); g2=$($1 $(($2 * 2))); g3=$($1 $(($2 * 3)))
  grown="$g1 at $2, $g2 at $(($2 * 2)), $g3 at $(($2 * 3))"
  for g in "$g1" "$g2" "$g3"; do
    case $g in ''|*[!0-9]*) grown="$grown: a run gave no measure"; return 1 ;; esac
  done
  d1=$((g2 - g1)); d2=$((g3 - g2))
  grown="$grown (steps $d1 and $d2)"
  if [ "$d1" -lt "$3" ]; then
    grown="$grown: the first step is under $3, too small to stand above what any run does"
    return 1
  fi
  [ $((10 * d2)) -lt $((12 * d1)) ] || { grown="$grown: the second step is not under 1.2 times the first"; return 1; }
}

instructions() {
  command -v valgrind > /dev/null 2>&1 || { echo "no-valgrind"; return; }
  log=$(mktemp) || return
  (under="valgrind --tool=cachegrind --cache-sim=no --cachegrind-out-file=/dev/null --log-file=$log"; "$1" "$2") > /dev/null 2>&1
  sed -n 's/.*I *refs: *\([0-9,]*\).*/\1/p' "$log" | tr -d , | head -1
  rm -f "$log"
}

self_kb() {
  (under="sh $repo/tests/runtime/timed.sh"; "$1" "$2") 2> /dev/null | sed -n 's/^\[ridgunc timings\] peak resident memory: \([0-9]*\) KB$/\1/p' | tail -1
}

growth_tools=${repo:-$PWD}/tests/runtime

peak_kb() {
  command -v busybox > /dev/null 2>&1 || { echo "no-busybox"; return; }
  command -v python3 > /dev/null 2>&1 || { echo "no-python3"; return; }
  (under="python3 -I $growth_tools/nothp.py busybox time -v"; "$1" "$2") 2>&1 > /dev/null | sed -n 's/.*Maximum resident set size (kbytes): *\([0-9]*\).*/\1/p' | tail -1
}
