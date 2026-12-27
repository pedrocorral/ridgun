#!/bin/sh
# aspect: speed, memory
# How a cost grows with the size n of what a program is given: one rule for every check of speed
# and memory of tests/runtime (FR-COMP-047 p10 to p13), read by the scripts that measure (`.` it).
# A cost is measured at n, 2n and 4n (ASSUMPTIONS A105). The cost of starting the program, and any
# other part that does not depend on n, is the same in all three and leaves the two steps, from n to
# 2n and from 2n to 4n. The second step must be less than 2.4 times the first: a cost that grows as
# n gives 2, n log n 2.12 (at 20 000), n^1.5 2.83, the square 4; FR-COMP-047 p11 allows n log n at
# most, so 2.4 leaves room for it and refuses n^1.5. Why sizes that double: memory moves by the law
# "times two" (the heap gives a block above 4 KiB at a power of two and keeps it, and a structure
# that grows doubles), so its peak climbs by stairs; at n, 2n and 3n the two larger sizes fall on
# one stair or on two by chance of n (the scope of 1.1.68.101: 115 116, 210 476 and 335 276 KB at
# 2 000, 4 000 and 6 000, steps of 1.31; 210 344 KB at 4 000 and 210 984 at 4 500), and at sizes
# that double a structure that doubles is at the same point of its stair at all three, so its
# stairs grow as the sizes do (the same probe: 115 116, 210 476 and 387 112 KB at 2 000, 4 000 and
# 8 000, steps of 1.85). Time has no stairs; the rule is one for both. The first step must be at
# least the floor given, so that the work of n stands well above what any run does whatever its
# size; under it the sizes are raised, not the bound: n doubles until the first step stands over the
# floor, four times at most, and each time only the sizes past those measured are run. N is where to
# begin. A cost over the rule is asked again from twice the size, twice at most, and the line says the steps that were over.
# A cost of a n + b n^2 does not pass by it: its second step over its first grows with n, so one that is over at a size is
# over at every size above; and n^1.5 is over at all of them. What passes is a cost whose first step was uneven, as the peak
# of the heap is while the stairs of its blocks are not small beside the step (FINDINGS E742, E820). Why not a size written higher by hand: it is a fact of how fast the compiler was on the day
# it was written, and each gain of speed made checks fail that measured nothing wrong.
# Why not two sizes against a bound such as `2n < 3 times n + 300 ms`: with a cost of starting and
# a slack, a cost that grows as the square passes (146 ms for 10 000 lines allows 738 ms, and the
# square gives 584). Why not the cost at 0 taken from n and 2n: a program given nothing runs in a
# few ms, and the steps of the sizes take the cost of starting away with no measure of it.
#   grows COST N FLOOR [PER]
#                        COST is a command that prints the cost of a size (the words of COST, then
#                        the size); sets `grown` to what was measured; status 0 when it holds. PER
#                        is the number of sizes measured in each doubling, 1 when not given: the
#                        sizes are n 2^(i/PER) for i from 0 to 2 PER, n being N or the first
#                        doubling of it that gives a first step of FLOOR, and each step, from n to 2n and
#                        from 2n to 4n, is the rise of the line fitted by least squares to the sizes
#                        of its half (with PER 1 the two sizes of the half: the difference, the rule
#                        above as it reads). The instructions are measured with PER 1, the same in
#                        every run and smooth in n; memory with PER 4. Why 4 for memory: the peak of
#                        the heap climbs by stairs that are not where the doubling puts them; a
#                        slot keeps the free blocks of a run until more than half of its blocks
#                        are free, so the peak lies anywhere between the live bytes and twice them,
#                        not monotone in n (the scope, an entry that sees n modules, 1.1.68.102:
#                        174 388 KB at 2 500 and 128 436 at 2 750, 318 388 at 4 500 and 278 580 at
#                        5 000), and three sizes pass or fail by the stairs they hit (142 516 KB at
#                        2 000 against 115 112 in the build before, the same code for the modules:
#                        steps of 2.64). The line through five sizes of a half reads the growth
#                        over the stairs; at large n the same probe is a line, 36.7 KB a module
#                        from 8 000 to 16 000 and 32.8 from 16 000 to 32 000. Why not the largest
#                        over a doubling: the stairs are not periodic in the doubling, and it gave
#                        3.4. Why not the live bytes counted by the runtime: a counter on every
#                        allocation and free of every program; this rule is undone in this file
#                        alone (ASSUMPTIONS A107).
#   instructions RUN n   the instructions `RUN n` runs in user mode, as the processor counts
#                        them, with every thread it starts and none of the programs it starts
#                        (ASSUMPTIONS A36: the compiler alone, not opt, llc and ld), by the
#                        counter of the kernel (tests/runtime/counted.py); one run, for the count of
#                        the same run does not move (416 922 939 and 416 922 855 for `seq 1
#                        5000000`), as the threads of the program share one processor (FINDINGS
#                        E797). "no-python3" when python3 is not installed, "no-counter" when
#                        the kernel gives no counter (kernel.perf_event_paranoid above 2, which goes
#                        back to 3 at each start of this machine): a state the check knows, a line
#                        with no measure, which the gate names apart; not a pass and not a failure
#                        of the compiler. A run that does not end with status 0 gives no measure
#                        either, and says its status: the count of a run that stopped is the count
#                        of part of it. Why not valgrind: it ran the program on its own processor,
#                        which moved the stack pointer of a faulting push before the fault, so a
#                        program whose stack grows past what is mapped at its start (the runtime
#                        maps more on that fault) stopped with signal 11 under it, and its count
#                        passed or failed by where it stopped (FINDINGS E470). Why not `perf stat`:
#                        it counts the programs a run starts, or with --no-inherit leaves out its
#                        threads. One counter for every check.
#   exact_kb RUN n       the peak resident memory of a program of one thread, in KB, counted from its pages
#                        (tests/runtime/peak.py): the same number at each run. For a program that takes a
#                        few MB or less, of which `peak_kb` sees nothing under the 1 500 KB and more of
#                        the program that starts it (FINDINGS E985); a text beginning with "no-" when
#                        there is no measure;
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

# The rule runs in a shell of its own and gives back its text and its status, so no name it uses is
# one of the script that asks. Why: a script kept the size its memory starts at in a name the rule used
# too, and its memory was measured from another size (FINDINGS E776).
grows() { grown=$(growth_rule "$@"; st=$?; printf '%s' "$grown"; exit "$st"); }

growth_rule() {
  per=${4:-1}; from=$2; raised=0; asked=1; vals=""; grown=""
  while :; do
    sizes=$(awk -v n="$from" -v p="$per" 'BEGIN { for (i = 0; i <= 2 * p; i++) printf "%d ", int(n * 2 ^ (i / p) + 0.5) }')
    known=$(echo $vals | wc -w); at=0
    for m in $sizes; do
      at=$((at + 1)); [ "$at" -gt "$known" ] || continue
      g=$($1 "$m")
      case $g in ''|*[!0-9]*) grown="${grown}$g at $m: a run gave no measure"; return 1 ;; esac
      vals="$vals $g"; grown="${grown}$g at $m, "
    done
    steps=$(echo "$sizes|$vals" | awk -F'|' -v p="$per" '
      function rise(a, b,   k, sx, sy, sxx, sxy, c) {
        c = 0; sx = 0; sy = 0; sxx = 0; sxy = 0
        for (k = a; k <= b; k++) { sx += x[k]; sy += y[k]; sxx += x[k] * x[k]; sxy += x[k] * y[k]; c++ }
        return (c * sxy - sx * sy) / (c * sxx - sx * sx) * (x[b] - x[a])
      }
      { split($1, xs, " "); split($2, ys, " "); for (k = 1; k <= 2 * p + 1; k++) { x[k - 1] = xs[k]; y[k - 1] = ys[k] }
        printf "%d %d", rise(0, p), rise(p, 2 * p) }')
    d1=${steps% *}; d2=${steps#* }
    if [ "$d1" -lt "$3" ]; then
      [ "$raised" -lt 4 ] || break
      raised=$((raised + 1))
    else
      [ $((10 * d2)) -ge $((24 * d1)) ] && [ "$asked" -lt 3 ] || break
      asked=$((asked + 1)); grown="${grown}steps $d1 and $d2, over the rule; again from twice the size: "
    fi
    # The sizes that double again: those measured are the first ones of the next round.
    from=$((from * 2)); vals=$(echo $vals | cut -d' ' -f$((per + 1))-)
  done
  grown="${grown%, } (steps $d1 and $d2)"
  if [ "$d1" -lt "$3" ]; then
    grown="$grown: the first step is under $3 at 16 times the size given, too small to stand above what any run does"
    return 1
  fi
  [ $((10 * d2)) -lt $((24 * d1)) ] || { grown="$grown: the second step is not under 2.4 times the first"; return 1; }
}

instructions() {
  command -v python3 > /dev/null 2>&1 || { echo "no-python3"; return; }
  log=$(mktemp) || return
  (under="python3 -I $growth_tools/counted.py $log"; "$1" "$2") > /dev/null 2>&1
  st=$?
  # A run that ends with the status its program gives for this input (`run_status`, 0 unless the
  # check says another, as `ridgunc lint` gives 1 for a rule broken) is a run that gave its measure.
  [ "$st" -eq "${run_status:-0}" ] && st=0
  n=$(sed -n 's/^\([0-9][0-9]*\)$/\1/p' "$log" | head -1)
  rm -f "$log"
  if [ -z "$n" ]; then echo "no-counter"
  elif [ "$st" -ne 0 ]; then echo "the-run-ended-with-status-$st"
  else echo "$n"; fi
}

self_kb() {
  (under="sh $repo/tests/runtime/timed.sh"; "$1" "$2") 2> /dev/null | sed -n 's/^\[ridgunc timings\] peak resident memory: \([0-9]*\) KB$/\1/p' | tail -1
}

growth_tools=${repo:-$PWD}/tests/runtime

exact_kb() {
  command -v python3 > /dev/null 2>&1 || { echo "no-python3"; return; }
  (under="timeout 120 python3 -I $growth_tools/peak.py"; "$1" "$2") 2>&1 > /dev/null | sed 's/^\([0-9][0-9]*\) [0-9][0-9]*$/\1/' | tail -1
}

peak_kb() {
  command -v busybox > /dev/null 2>&1 || { echo "no-busybox"; return; }
  command -v python3 > /dev/null 2>&1 || { echo "no-python3"; return; }
  (under="python3 -I $growth_tools/nothp.py busybox time -v"; "$1" "$2") 2>&1 > /dev/null | sed -n 's/.*Maximum resident set size (kbytes): *\([0-9]*\).*/\1/p' | tail -1
}
