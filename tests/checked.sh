#!/bin/sh
# One check of a compiler, run and written down with the bytes it ran on (FINDINGS E983).
#   sh tests/checked.sh <record> <name> <binary> <command>...
# The record gets a line `check <sha256 of the binary> <name> <exit> <seconds> <when it ended>`, then a line
# `fails <sha256> <name> <line>` for each line of its output that says a failure: one that begins with FAIL or [FAIL].
# A check that failed says that it came to its end by its last line, `ended: <lines> lines, <those that fail> fail`, counted over its lines
# that begin with ok or FAIL. When that agrees with what is read here, the record gets a line `ended <sha256> <name> <lines> <fails>`.
# The exit status is that of the command; 99 when the binary changed while it was checked, for nobody knows then which was read;
# 98 when there is no binary. The whole output goes on, and stays in the folder <record>.logs.
# tests/may-install.sh reads the record.
set -u
if [ $# -lt 4 ]; then echo "usage: sh tests/checked.sh <record> <name> <binary> <command>..."; exit 2; fi
record=$1; name=$2; binary=$3; shift 3
bytes() { sha256sum "$binary" 2> /dev/null | cut -c1-64; }
hash=$(bytes); [ -n "$hash" ] || { echo "FAIL  $name: there is no $binary"; exit 98; }
mkdir -p "$record.logs" || exit 98
log=$record.logs/$name.txt; start=$(date +%s)
"$@" > "$log" 2>&1; status=$?
[ "$(bytes)" = "$hash" ] || { echo "FAIL  $name: $binary changed while it was checked" >> "$log"; status=99; }
cat "$log"
{ echo "check $hash $name $status $(($(date +%s) - start)) $(date +%FT%T)"
  sed -nE "s/^[[:space:]]*(\\[?FAIL.*)/fails $hash $name \\1/p" "$log"
  lines=$(grep -cE '^[[:space:]]*\[?(ok|FAIL)' "$log"); fails=$(grep -cE '^[[:space:]]*\[?FAIL' "$log")
  if [ "$(tail -n 1 "$log")" = "ended: $lines lines, $fails fail" ]; then echo "ended $hash $name $lines $fails"; fi; } >> "$record" || exit 98
echo "check $name: exit $status"
exit "$status"
