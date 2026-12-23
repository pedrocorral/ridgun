#!/bin/sh
# @tests TS-COMP-028
# aspect: context, neighbours
# The ratchets of docs/compiler/design/01-rules.md §9: counts of patterns the old code still has, over
# the hand-written files of src/main/ridgun/lib and src/main/ridgun/ridgunc (the generated runtimes
# x86rt and wasmrt and the embedded prelude apart), lines under 1500 characters. A count may only go down: each line
# below is the highest count allowed, and a change that lowers a count lowers its line. The gate fails
# when a count is over its line.
#   context:    I/O inside stages (01 S2) is no longer a count: `ridgunc lint` reads it over S and
#               allows none (tests/runtime/run-lint.sh, TS-COMP-060);
#   neighbours: the history and citation counts read comments, where the docs are the home of the facts;
#               text surgery leaves out the lexer of stage 1a, the printer of S (front/read/print)
#               and driver/, and the literal tests of a text the lexer and driver/settings, the homes
#               their goals name.
# Run from the repository root:  sh tests/runtime/run-ratchets.sh
set -u
files=$(find src/main/ridgun/lib src/main/ridgun/ridgunc -name '*.ridgun' | grep -v '/back/runtime/\(x86rt\|wasmrt\)\.ridgun\|/front/meaning/prelude\.ridgun' | sort)
count() { cat $files | awk 'length($0) < 1500' | grep -cE "$1"; }
# The same count without the files a goal of 01 §9 names as the home of the pattern (a regular
# expression of paths): what is there is the goal reached, not old code to count down.
count_but() { for f in $files; do echo "$f" | grep -qE "$1" || awk 'length($0) < 1500' "$f"; done | grep -cE "$2"; }
# The calls written in code, comments left out; the file that defines the word is not a call of it.
count_code() {
  for f in $files; do
    case $f in */lib/common/map.ridgun) continue ;; esac
    awk 'length($0) < 1500' "$f" | grep -v '^ *--'
  done | grep -cE "$1"
}
# The words of the system built-ins, as a program writes them ("sys_getpid" is `sys getpid`).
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
check "reserved names in texts" 4 "$(count '"__[a-zA-Z]')"
check "text surgery" 74 "$(count_but '/lib/front/read/lexer\.ridgun$|/lib/front/read/print\.ridgun$|/lib/driver/' 'str starts with|str contains|str slice|str ends with|str char at')"
check "literal tests of a text" 13 "$(count_but '/lib/front/read/lexer\.ridgun$|/lib/driver/settings\.ridgun$' '[=!]= "[A-Za-z_|:]')"
check "types as text" 0 "$(count 'parse type str|rtype to str')"
check "built-in by name at a call site" 0 "$(count 'call number "')"
check "number sentinels" 0 "$(count '\(0 - [12]\)')"
check "history comments" 0 "$(count 'Up to 1\.[0-9]')"
check "a value for a missing key (a map asked with one)" 0 "$(count_code '(key|text|ordered|name|str) map get |ordered get ')"
check "a value for a missing place (a list asked with one)" 0 "$(count_code 'list (nth|last) or ')"
check "findings and tasks cited in code" 0 "$(count 'FINDINGS|RG-[0-9]+|TASK-[0-9]+')"
exit $failed
