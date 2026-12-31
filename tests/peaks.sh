#!/bin/sh
# The peak of memory of each form of tests/runtime/run-points.sh built by one compiler is not above that of the same form built
# by the compiler installed (FR-COMP-047 point 13), at 20 000 and 80 000 rounds, for LLVM and for the encoder.
#   sh tests/peaks.sh INSTALLED NEW         from the root of the repository
# A peak is counted (tests/runtime/peak.py). A form fails when it takes one KB more, when two runs of it differ, or when a second
# copy of the installed compiler's program does not give what the first gives: a measure that moves by itself decides nothing.
# Then the programs of threads (tests/runtime/thread_peaks.ridgun), each at two sizes on every processor, and those of agents that end on one processor too. How many
# threads run at one moment is not the same twice, so their peak, the one the system gives at the end, is read seven times by turns, and a line fails when the
# least of the new is above the most of the installed. Why not the middles: of twenty lines of one and the same program one would fail in most runs. A line that
# holds says that no difference was seen between the two, and gives both ranges.
# Not a group of the gate: it asks for two compilers. tests/may-install.sh asks for its record.
set -u
ulimit -v 6000000
if [ $# -ne 2 ]; then echo "usage: sh tests/peaks.sh <installed compiler> <new compiler>"; exit 2; fi
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/peaks.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
repo=$PWD
. "$repo/tests/runtime/growth.sh"
RIDGUNC=$2 sh tests/runtime/run-points.sh --program "$tmp/points.ridgun" "$tmp/forms" || { echo "FAIL  peaks: no program"; exit 1; }
forms=$(awk '{ print $2; if ($3 != "-") print $3 }' "$tmp/forms" | sort -u)
[ -n "$forms" ] || { echo "FAIL  peaks: no forms"; exit 1; }
ran() { exec $under "$tmp/$program" "$form" "$1"; }
twice() { program=$1; one=$(exact_kb ran "$n"); two=$(exact_kb ran "$n"); if [ "$one" = "$two" ]; then echo "$one"; else echo "$one and then $two"; fi; }
lines=0; fails=0
for target in x86_64-linux x86_64-elf; do
  for way in "installed $1" "new $2"; do
    RIDGUN_NO_CACHE=1 timeout 300 "${way#* }" build "$tmp/points.ridgun" -o "$tmp/${way%% *}" --quiet --target "$target" > "$tmp/log" 2>&1 || {
      echo "FAIL  peaks: ${way#* } refuses the program ($target): $(cat "$tmp/log")"; exit 1; }
  done
  cp "$tmp/installed" "$tmp/again" || exit 1
  for form in $forms; do
    for n in 20000 80000; do
      before=$(twice installed); after=$(twice new); again=$(twice again)
      said="peaks: $form ($target), $n rounds: installed $before KB, new $after"; lines=$((lines + 1))
      case $before$after$again in
        ''|*[!0-9]*) said="$said, copy $again: a run gave no measure, or two" ;;
        *) if [ "$before" -ne "$again" ]; then said="$said, and a copy of the installed one $again"; elif [ "$after" -le "$before" ]; then echo "ok    $said"; continue; fi ;;
      esac
      echo "FAIL  $said"; fails=$((fails + 1))
    done
  done
done
one=$(taskset -cp $$ | sed 's/.*: *//; s/[,-].*//')
# threaded SAID N COMMAND...: the program of the installed and of the new compiler seven times by turns, as COMMAND FORM N
threaded() {
  said=$1; form=$2; n=$3; under=$4; : > "$tmp/installed.kb"; : > "$tmp/new.kb"; turn=0
  while [ "$turn" -lt 7 ]; do
    if [ $((turn % 2)) -eq 0 ]; then order="installed new"; else order="new installed"; fi
    for way in $order; do
      # shellcheck disable=SC2086
      busybox time -f %M -o "$tmp/kb" $under "$tmp/$way.threads" "$form" "$n" > "$tmp/out.$way" 2>&1 || { echo "FAIL  $said: the program of the $way compiler ended with $?: $(cat "$tmp/out.$way")"; return 1; }
      tail -n 1 "$tmp/kb" >> "$tmp/$way.kb"
    done
    cmp -s "$tmp/out.installed" "$tmp/out.new" || { echo "FAIL  $said: the two do not answer the same: $(cat "$tmp/out.installed" "$tmp/out.new")"; return 1; }
    turn=$((turn + 1))
  done
  range() { sort -n "$tmp/$1.kb" | awk '{ v[NR] = $1 } END { print v[1], v[4], v[7] }'; }
  before=$(range installed); after=$(range new); said="$said: KB, the least, the middle and the most of seven: installed $before, new $after"
  if [ "${after%% *}" -gt "${before##* }" ]; then echo "FAIL  $said"; return 1; fi
  echo "ok    $said"
}
for target in x86_64-linux x86_64-elf; do
  for way in "installed $1" "new $2"; do
    RIDGUN_NO_CACHE=1 timeout 300 "${way#* }" build tests/runtime/thread_peaks.ridgun -o "$tmp/${way%% *}.threads" --quiet --target "$target" > "$tmp/log" 2>&1 || {
      echo "FAIL  peaks: ${way#* } refuses the programs of threads ($target): $(cat "$tmp/log")"; exit 1; }
  done
  for line in "texts 5" "texts 20" "turns 200" "turns 800" "many 48" "many 192" "ended 4000" "ended 16000" "pieces 20000" "pieces 80000"; do
    lines=$((lines + 1)); threaded "peaks: threads, $line ($target)" ${line} "timeout 120" || fails=$((fails + 1))
  done
  for line in "ended 4000" "ended 16000"; do
    lines=$((lines + 1)); threaded "peaks: threads, $line on one processor ($target)" ${line} "timeout 120 taskset -c $one" || fails=$((fails + 1))
  done
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$fails" -eq 0 ]
