#!/bin/sh
# @tests TS-COMP-028
# aspect: context, neighbours
# The ratchets of docs/compiler/design/01-rules.md §9: counts of patterns the old code still has, over
# the hand-written files of src/main/ridgun/lib and src/main/ridgun/ridgunc (the generated runtimes
# x86rt, wasmrt and llvminl apart), lines under 1500 characters. A count may only go down: each line
# below is the highest count allowed, and a change that lowers a count lowers its line. The gate fails
# when a count is over its line.
#   context:    the I/O count leaves out comments and ridgunc/main.ridgun, where the driver is;
#   neighbours: the history and citation counts read comments, where the docs are the home of the facts.
# Run from the repository root:  sh tests/runtime/run-ratchets.sh
set -u
files=$(find src/main/ridgun/lib src/main/ridgun/ridgunc -name '*.ridgun' | grep -v '/back/runtime/\(x86rt\|wasmrt\|llvminl\)\.ridgun' | sort)
count() { cat $files | awk 'length($0) < 1500' | grep -cE "$1"; }
count_io() {
  for f in $files; do
    case $f in *ridgunc/main.ridgun) continue ;; esac
    awk 'length($0) < 1500' "$f" | grep -v '^ *--'
  done | grep -cE "$1"
}
failed=0
check() {  # check <name> <highest allowed> <count>
  if [ "$3" -gt "$2" ]; then
    echo "FAIL  ratchet $1: $3, more than $2: a change added what 01 §9 counts down"
    failed=1
  elif [ "$3" -lt "$2" ]; then
    echo "ok    ratchet $1: $3 (its line is $2: lower the line to $3)"
  else
    echo "ok    ratchet $1: $3"
  fi
}
check "reserved names in texts" 110 "$(count '"__[a-zA-Z]')"
check "text surgery" 547 "$(count 'str starts with|str contains|str slice|str ends with|str char at')"
check "literal tests of a text" 162 "$(count '[=!]= "[A-Za-z_|:]')"
check "types as text" 117 "$(count 'parse type str|rtype to str')"
check "built-in by name at a call site" 103 "$(count 'call number "')"
check "I/O inside stages" 96 "$(count_io '\b(echo|sys exit|shell exec|read file|write file) ')"
check "number sentinels" 69 "$(count '\(0 - [12]\)')"
check "history comments" 0 "$(count 'Up to 1\.[0-9]')"
check "findings and tasks cited in code" 1 "$(count 'FINDINGS|RG-[0-9]+|TASK-[0-9]+')"
exit $failed
