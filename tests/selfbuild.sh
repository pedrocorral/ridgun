#!/bin/sh
# The new compiler takes no more time and no more peak memory than the one installed to compile the compiler (FR-COMP-047 point 11,
# point 13): both compile the sources of this tree, by turns, nine runs each, and the middle of the nine is compared.
#   sh tests/selfbuild.sh INSTALLED NEW         from the root of the repository
# What is measured are the stages of the compiler up to the text it hands to LLVM (`dump --stage 10w`): the time LLVM then takes is
# LLVM's, which the point leaves out. One run gives two numbers, on one processor: the instructions of the compiler and its processor
# time (its own and the system's for it). The least and the most of the nine are said beside the middle, so that who reads sees
# whether the runs tell the two apart. Each fails when the middle of the new one is over that of the installed one.
# The peak of memory is counted apart, from the tables of pages (tests/runtime/peak.py), twice for each: the two runs must agree, and
# one KB more fails. It is the one definition of a peak in these tests, that of `exact_kb` (runtime/growth.sh): every page resident,
# those of the program's own file with them, huge pages off. Not the `ru_maxrss` of the runs above: it counts pages of huge pages that
# the program never touched (growth.sh, FINDINGS E112 and E988).
# Not a group of the gate: it asks for two compilers. tests/may-install.sh asks for its record.
set -u
if [ $# -ne 2 ]; then echo "usage: sh tests/selfbuild.sh <installed compiler> <new compiler>"; exit 2; fi
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/selfbuild.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
turns=9
# one NAME COMPILER: a line `instructions milliseconds` more in the file of NAME
one() {
  RIDGUN_NO_CACHE=1 busybox time -f '%U %S' -o "$tmp/time" timeout 900 python3 -I tests/runtime/counted.py "$tmp/count" "$2" dump --stage 10w src/main/ridgun/ridgunc/main.ridgun > "$tmp/ir" 2> "$tmp/err" || {
    echo "FAIL  selfbuild: $2 does not compile the compiler: $(cat "$tmp/time" "$tmp/err")"; exit 1; }
  [ -s "$tmp/ir" ] && [ -s "$tmp/count" ] || { echo "FAIL  selfbuild: $2 wrote nothing, or there is no counter"; exit 1; }
  awk -v n="$(head -1 "$tmp/count")" 'END { if (NF != 2 || n + 0 <= 0) exit 1; printf "%s %d\n", n, ($1 + $2) * 1000 }' "$tmp/time" >> "$tmp/$1" || { echo "FAIL  selfbuild: a run gave no measure"; exit 1; }
}
turn=0
while [ "$turn" -lt "$turns" ]; do
  if [ $((turn % 2)) -eq 0 ]; then one installed "$1"; one new "$2"; else one new "$2"; one installed "$1"; fi
  turn=$((turn + 1))
done
# of NAME COLUMN LINE: that line of the nine, from the least
of() { awk -v c="$2" '{ print $c }' "$tmp/$1" | sort -n | sed -n "$3p"; }
fails=0; column=0
for what in instructions "ms of processor time"; do
  column=$((column + 1)); before=$(of installed $column 5); after=$(of new $column 5)
  said="selfbuild, $what: installed $before ($(of installed $column 1) to $(of installed $column $turns)), new $after ($(of new $column 1) to $(of new $column $turns))"
  if awk -v a="$before" -v b="$after" 'BEGIN { exit !(b <= a) }'; then echo "ok    $said"; else echo "FAIL  $said"; fails=$((fails + 1)); fi
done
# peak COMPILER: KB at its peak, counted; or why there is no count
peak() { RIDGUN_NO_CACHE=1 timeout 1800 python3 -I tests/runtime/peak.py "$1" dump --stage 10w src/main/ridgun/ridgunc/main.ridgun 2>&1 | sed 's/^\([0-9][0-9]*\) [0-9][0-9]*$/\1/'; }
before="$(peak "$1") $(peak "$1")"; after="$(peak "$2") $(peak "$2")"
said="selfbuild, KB at the peak, two runs: installed $before, new $after"
if echo "$before $after" | awk 'NF == 4 && !/[^0-9 ]/ && $1 == $2 && $3 == $4 && $3 <= $1 { ok = 1 } END { exit !ok }'; then echo "ok    $said"; else echo "FAIL  $said"; fails=$((fails + 1)); fi
echo "ended: 3 lines, $fails fail"
[ "$fails" -eq 0 ]
