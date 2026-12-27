#!/bin/sh
# @tests TS-COMP-009
# aspect: result, context, targets
# Builds the Linux x86-64 runtime object and the thread tests (threads.ll),
# links them as an executable and runs it ROUNDS times (default 20) on all processors, on two and on one: a race
# that shows once in a few runs is found by repetition, and which steps meet hangs on how many threads run at once. The processors the runtime reads must be
# those the system gives the process. After each part the threads come to rest and each count of threads is that of the
# threads in the states it names (at_rest.c), on a copy of the runtime whose counts are seen.
# Run from the repository root: sh tests/runtime/run-threads.sh [rounds]
set -eu
command -v cc > /dev/null 2>&1 || { echo "not run  threads: cc is not here"; exit 77; }
. tests/runtime/at_rest.sh
rounds=${1:-20}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r src/main/runtime "$tmp/runtime"
counts_seen "$tmp/runtime/core/agents.ll" || { echo "FAIL  a count of threads stands otherwise than this test knows"; exit 1; }
sh "$tmp/runtime/build-linux-x86_64.sh" "$tmp/rt.o" >/dev/null
at_rest_made "$tmp/at_rest.o"
llc -O2 -filetype=obj tests/runtime/threads.ll -o "$tmp/threads.o"
ld -T tests/runtime/program.lds "$tmp/threads.o" "$tmp/at_rest.o" "$tmp/rt.o" -o "$tmp/threads"
# held <what> <the command that holds it to its processors…>
held() {
  what=$1; shift; i=1
  while [ "$i" -le "$rounds" ]; do
    out=$(timeout 120 "$@" "$tmp/threads" 2>&1) || {
      said=$?; [ "$said" -ne 124 ] || said="124: it had not ended after 120 s"
      echo "$what: round $i failed, status $said"; echo "$out"; exit 1; }
    i=$((i + 1))
  done
  echo "$what: $rounds rounds passed"
}
# the processors it may use, as the system says them
set -- $(python3 -I -c 'import os; print(*sorted(os.sched_getaffinity(0)))')
held "one processor" taskset -c "$1"
[ $# -lt 2 ] || held "two processors" taskset -c "$1,$2"
held "all processors" env
echo "$out"
# The workers that run at once are one for each processor the process may use (design 16 R15): the
# runtime reads the count from the system, and it must be what the system says.
said=$(printf '%s\n' "$out" | sed -n 's/^processors //p')
want=$(python3 -I -c 'import os; print(len(os.sched_getaffinity(0)))')
[ "$said" = "$want" ] || { echo "the runtime reads $said processors, the system says $want"; exit 1; }
