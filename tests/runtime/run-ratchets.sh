#!/bin/sh
# @tests TS-COMP-028
# aspect: context, neighbours
# The ratchets of docs/compiler/design/01-rules.md §9: counts of patterns the old code still has, over
# the hand-written files of src/main/ridgun/lib and src/main/ridgun/ridgunc (the generated runtimes
# x86rt, wasmrt and llvminl apart), lines under 1500 characters. A count may only go down: each line
# below is the highest count allowed, and a change that lowers a count lowers its line. The gate fails
# when a count is over its line.
#   context:    the I/O count leaves out comments, lib/driver/ and ridgunc/main.ridgun, where the
#               driver is (01 S2); it counts `echo`, the clock of `timing now` and every built-in of
#               the system rows of common/builtins.ridgun but `sys os` and `sys arch`, which name the
#               target (read from that row, so a new built-in is counted when it is added); a call
#               starts a line or follows `(`, `=`, `>`, `,` or `|`, so a name that holds the word
#               (`x86 blob echo`, the routine of the x86-64 encoder) is not a call;
#   neighbours: the history and citation counts read comments, where the docs are the home of the facts;
#               text surgery leaves out the lexer of stage 1a and driver/, and the literal tests of a
#               text the lexer and driver/cli, the homes their goals name (the printers, which the
#               goal of text surgery also names, have no file of their own yet, so they are counted).
# Run from the repository root:  sh tests/runtime/run-ratchets.sh
set -u
files=$(find src/main/ridgun/lib src/main/ridgun/ridgunc -name '*.ridgun' | grep -v '/back/runtime/\(x86rt\|wasmrt\|llvminl\)\.ridgun' | sort)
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
count_io() {
  for f in $files; do
    case $f in *ridgunc/main.ridgun|*/lib/driver/*) continue ;; esac
    awk 'length($0) < 1500' "$f" | grep -v '^ *--'
  done | grep -cE "$1"
}
# The words of the system built-ins, as a program writes them ("sys_getpid" is `sys getpid`).
io_words=$(grep '^ *system fn rows' src/main/ridgun/lib/common/builtins.ridgun | grep -o 'BuiltinFn "[a-z_0-9]*"' \
  | sed 's/BuiltinFn "//; s/"$//; s/_/ /g' | grep -vx 'sys os\|sys arch' | paste -sd'|')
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
check "text surgery" 547 "$(count_but '/lib/front/read/lexer\.ridgun$|/lib/driver/' 'str starts with|str contains|str slice|str ends with|str char at')"
check "literal tests of a text" 161 "$(count_but '/lib/front/read/lexer\.ridgun$|/lib/driver/cli\.ridgun$' '[=!]= "[A-Za-z_|:]')"
check "types as text" 117 "$(count 'parse type str|rtype to str')"
check "built-in by name at a call site" 103 "$(count 'call number "')"
check "I/O inside stages" 0 "$(count_io "(^ *|[(=>,|] *)(echo|timing now|$io_words)( |\$|\))")"
check "number sentinels" 67 "$(count '\(0 - [12]\)')"
check "history comments" 0 "$(count 'Up to 1\.[0-9]')"
check "a value for a missing key (key map get)" 120 "$(count_code 'key map get ')"
check "findings and tasks cited in code" 1 "$(count 'FINDINGS|RG-[0-9]+|TASK-[0-9]+')"
exit $failed
