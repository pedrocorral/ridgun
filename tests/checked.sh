#!/bin/sh
# One check of a compiler, run and written down with the bytes it ran on (FINDINGS E983).
#   sh tests/checked.sh <record> <name> <binary> <command>...
# The record gets a line `check <sha256 of the binary> <name> <exit> <seconds> <when it ended>`, then a line
# `fails <sha256> <name> <line>` for each line of its output that says a failure: one that begins with FAIL or [FAIL].
# A check marks that it came to its end, and says nothing else by it: the last thing its script does before it gives its status is
#   echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
# and the script is the last word of the command that is one. The lines it said and those that fail are counted here, those that begin with ok or FAIL, and the record
# gets `ended <sha256> <name> <lines> <fails>`. One that ends with 0 and has no such mark left in the middle, and fails with 95; one that ends with 0 and says a line that
# fails is red, with 1. One cut off, by its time or by a signal, keeps its status and has no such line (FINDINGS E1264).
# Otherwise the exit status is that of the command; 99 when the binary changed while it was checked, for nobody knows then which was read;
# 98 when there is no binary; 97, with nothing run nor written, when a part of a group is given under its name. The whole output goes on, and stays in the folder <record>.logs.
# The name of a group of the gate stands for the whole of it: only its own script takes it, with nothing after it, and with none of the words set that make it run a
# part, which the script names itself (`# @part WORD`). A part is written under another name, and an install that asks for the group does not find it (FINDINGS E1094).
# A group that compares times says it, `# @clocked`, and a run of it counts, green or red, only when other programs used no more than half of a processor
# while it lasted. That is told from the clocks of the machine over the whole run, before a line of it is read (ASSUMPTIONS A231). One that does not count is
# void: the record gets `void <sha256> <name> <exit> <hundredths of a processor others used> <when it ended>`, its output stays in <name>.void<n>.txt, and the group is
# run again once others have used less than that for fifteen seconds. Twelve void runs, or two hours with no such time, and the check fails with 96: no run says
# anything of the group, and none is taken for it. No bound of a group is touched: it asks a measure that is one.
# tests/may-install.sh reads the record.
set -u
if [ $# -lt 4 ]; then echo "usage: sh tests/checked.sh <record> <name> <binary> <command>..."; exit 2; fi
record=$1; name=$2; binary=$3; shift 3
script=$(dirname "$0")/runtime/run-$name.sh; [ "$name" != editors ] || script=$(dirname "$0")/editors/run-editors.sh
part() { echo "FAIL  $name: $1; that is not the whole group, and a part is written under a name of its own"; exit 97; }
if [ -f "$script" ]; then
  for last in "$@"; do :; done
  [ "$last" -ef "$script" ] || part "the command does not end with $script"
  for word in $(sed -n 's/^# @part \([A-Z_][A-Z_]*\)$/\1/p' "$script"); do
    [ -z "$(printenv "$word")" ] || part "$word is set"
    for given in "$@"; do case $given in "$word="?*) part "$word is given" ;; esac; done
  done
fi
bytes() { sha256sum "$binary" 2> /dev/null | cut -c1-64; }
hash=$(bytes); [ -n "$hash" ] || { echo "FAIL  $name: there is no $binary"; exit 98; }
mkdir -p "$record.logs" || exit 98
log=$record.logs/$name.txt
case $record in /*) mark=$record.logs/$name.ended ;; *) mark=$PWD/$record.logs/$name.ended ;; esac
ends=""; for word in "$@"; do case $word in *.sh) [ ! -f "$word" ] || ends=${word##*/} ;; esac; done
clocked=$(sed -n 's/^# @clocked$/yes/p' "$script" 2> /dev/null)
# What every program has used of the processors since the machine began, and what this check and the programs it ran have, in ticks of the clock.
used() { awk '/^cpu /{print $2 + $3 + $4 + $7 + $8 + $9}' /proc/stat; }
mine() { awk '{sub(/^.*\) /, ""); print $12 + $13 + $14 + $15}' /proc/$$/stat; }
ticks=$(getconf CLK_TCK); void=0
quiet() {  # others use no more than half of a processor for five times three seconds one after another
  still=0; looks=0
  while [ "$still" -lt 5 ]; do
    [ "$looks" -lt 2400 ] || return 1
    was=$(used); sleep 3; if [ $(($(used) - was)) -le $((3 * ticks / 2)) ]; then still=$((still + 1)); else still=0; fi
    looks=$((looks + 1))
  done
}
while :; do
  start=$(date +%s); all=$(used); own=$(mine)
  rm -f "$mark"; RIDGUN_ENDED=$mark "$@" > "$log" 2>&1; status=$?
  [ -n "$clocked" ] || break
  others=$(($(used) - all - $(mine) + own)); share=$((100 * others / ticks / ($(date +%s) - start + 1)))
  [ "$share" -gt 50 ] || { echo "clocks $hash $name $share" >> "$record"; break; }
  void=$((void + 1)); mv "$log" "$record.logs/$name.void$void.txt"
  echo "void $hash $name $status $share $(date +%FT%T)" >> "$record"
  echo "void  $name: others used $share hundredths of a processor while it ran; it ended with $status, which says nothing"
  if [ "$void" -ge 12 ] || ! quiet; then
    echo "FAIL  $name: other programs left it no machine to be timed on, $void runs void" > "$log"; status=96; break
  fi
done
[ "$(bytes)" = "$hash" ] || { echo "FAIL  $name: $binary changed while it was checked" >> "$log"; status=99; }
came=""; [ -z "$ends" ] || [ ! -f "$mark" ] || [ "$(cat "$mark")" != "$ends" ] || came=yes; rm -f "$mark"
if [ "$status" -eq 0 ] && [ -z "$came" ]; then echo "FAIL  $name: it ended with 0 and did not come to its end" >> "$log"; status=95; fi
lines=$(grep -cE '^[[:space:]]*\[?(ok|FAIL)' "$log"); fails=$(grep -cE '^[[:space:]]*\[?FAIL' "$log")
[ "$status" -ne 0 ] || [ "$fails" -eq 0 ] || status=1
cat "$log"
{ echo "check $hash $name $status $(($(date +%s) - start)) $(date +%FT%T)"
  sed -nE "s/^[[:space:]]*(\\[?FAIL.*)/fails $hash $name \\1/p" "$log"
  [ -z "$came" ] || echo "ended $hash $name $lines $fails"; } >> "$record" || exit 98
echo "check $name: exit $status"
exit "$status"
