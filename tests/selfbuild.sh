#!/bin/sh
# The new compiler takes no more time and no more peak memory than the one installed to compile the compiler (FR-COMP-047 point 11,
# point 13): both compile the sources of this tree, by turns, nine runs each, and the middle of the nine is compared.
#   sh tests/selfbuild.sh INSTALLED NEW         from the root of the repository
# Two ways, each held for itself:
#   build     the program for x86-64 Linux by LLVM, as bin/ridgunc is made. The time of LLVM is LLVM's, which the point leaves out: a build
#             that is not measured comes first for each compiler and leaves the objects of LLVM in a cache of its own, where each run
#             measured finds them all. So a run is the whole build, from the sources to the file linked, and starts no tool; one that adds an
#             object to the cache had to call LLVM, and fails.
#   wasm      the stages up to the code of each function for wasm32 (`dump --stage 10w`), which the compiler writes itself.
# One run gives two numbers, on one processor: the instructions of the compiler and its processor time (its own and the system's for
# it). The least and the most of the nine are said beside the middle, so that who reads sees whether the runs tell the two apart. Each
# fails when the middle of the new one is over that of the installed one.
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
turns=9; main=src/main/ridgun/ridgunc/main.ridgun
# run WAY NAME COMPILER BEFORE...: the compiler named takes its own sources that way, started by the words BEFORE
run() {
  way=$1; name=$2; z=$3; shift 3
  case $way in
    build) env -u RIDGUN_NO_CACHE -u RIDGUN_KEEP_IR XDG_CACHE_HOME="$tmp/cache.$name" "$@" "$z" build --timings --target x86_64-linux -o "$tmp/made.$name" "$main" ;;
    wasm) RIDGUN_NO_CACHE=1 "$@" "$z" dump --stage 10w "$main" ;;
  esac
}
# kept NAME: how many objects LLVM has made for that compiler
kept() { find "$tmp/cache.$1" -name '*.o' 2>/dev/null | wc -l; }
# told WAY NAME: ends the check when that way called LLVM since the build that filled the cache
told() { [ "$1" != build ] || [ "$(kept "$2")" -eq "$(cat "$tmp/objects.$2")" ] || { echo "FAIL  selfbuild: a build of $2 called LLVM again: its IR is not the same twice"; exit 1; }; }
filled() {
  run build "$1" "$2" timeout 1800 > "$tmp/out" 2> "$tmp/err" || { echo "FAIL  selfbuild: $2 does not build the compiler: $(cat "$tmp/out" "$tmp/err")"; exit 1; }
  kept "$1" > "$tmp/objects.$1"; [ "$(cat "$tmp/objects.$1")" -gt 0 ] || { echo "FAIL  selfbuild: $2 kept no object"; exit 1; }
}
# one WAY NAME COMPILER: a line `instructions milliseconds` more in the file of WAY and NAME
one() {
  run "$1" "$2" "$3" busybox time -f '%U %S' -o "$tmp/time" timeout 900 python3 -I tests/runtime/counted.py "$tmp/count" > "$tmp/out" 2> "$tmp/err" || {
    echo "FAIL  selfbuild: $3 does not compile the compiler: $(cat "$tmp/time" "$tmp/err")"; exit 1; }
  [ -s "$tmp/out" ] && [ -s "$tmp/count" ] || { echo "FAIL  selfbuild: $3 wrote nothing, or there is no counter"; exit 1; }
  told "$1" "$2"
  awk -v n="$(head -1 "$tmp/count")" 'END { if (NF != 2 || n + 0 <= 0) exit 1; printf "%s %d\n", n, ($1 + $2) * 1000 }' "$tmp/time" >> "$tmp/$1.$2" || { echo "FAIL  selfbuild: a run gave no measure"; exit 1; }
}
# of FILE COLUMN LINE: that line of the nine, from the least
of() { awk -v c="$2" '{ print $c }' "$tmp/$1" | sort -n | sed -n "$3p"; }
# peak WAY NAME COMPILER: KB at its peak, counted; or why there is no count
peak() { run "$1" "$2" "$3" timeout 1800 python3 -I tests/runtime/peak.py 2>&1 | sed 's/^\([0-9][0-9]*\) [0-9][0-9]*$/\1/'; }
fails=0
filled installed "$1"; filled new "$2"
for way in build wasm; do
  before="$(peak "$way" installed "$1") $(peak "$way" installed "$1")"; after="$(peak "$way" new "$2") $(peak "$way" new "$2")"
  told "$way" installed; told "$way" new
  said="selfbuild $way, KB at the peak, two runs: installed $before, new $after"
  if echo "$before $after" | awk 'NF == 4 && !/[^0-9 ]/ && $1 == $2 && $3 == $4 && $3 <= $1 { ok = 1 } END { exit !ok }'; then echo "ok    $said"; else echo "FAIL  $said"; fails=$((fails + 1)); fi
done
for way in build wasm; do
  turn=0
  while [ "$turn" -lt "$turns" ]; do
    if [ $((turn % 2)) -eq 0 ]; then one "$way" installed "$1"; one "$way" new "$2"; else one "$way" new "$2"; one "$way" installed "$1"; fi
    turn=$((turn + 1))
  done
  column=0
  for what in instructions "ms of processor time"; do
    column=$((column + 1)); before=$(of "$way.installed" $column 5); after=$(of "$way.new" $column 5)
    said="selfbuild $way, $what: installed $before ($(of "$way.installed" $column 1) to $(of "$way.installed" $column $turns)), new $after ($(of "$way.new" $column 1) to $(of "$way.new" $column $turns))"
    if awk -v a="$before" -v b="$after" 'BEGIN { exit !(b <= a) }'; then echo "ok    $said"; else echo "FAIL  $said"; fails=$((fails + 1)); fi
  done
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$fails" -eq 0 ]
