#!/bin/sh
# The peak of memory of each form of tests/runtime/run-points.sh built by one compiler is not above that of the same form built
# by the compiler installed (FR-COMP-047 point 13), at 20 000 and 80 000 rounds, for LLVM and for the encoder.
#   sh tests/peaks.sh INSTALLED NEW         from the root of the repository
# A peak is counted (tests/runtime/peak.py). A form fails when it takes one KB more, when two runs of it differ, or when a second
# copy of the installed compiler's program does not give what the first gives: a measure that moves by itself decides nothing.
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
echo "ended: $lines lines, $fails fail"
[ "$fails" -eq 0 ]
