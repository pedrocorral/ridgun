#!/bin/sh
# @tests TS-COMP-060
# @tests TS-COMP-050
# aspect: result, errors, neighbours, targets, speed, memory, context
# `ridgunc lint --root DIR FILES` (01 §9; 08 step 1f): the rules the compiler keeps for its own code,
# read over S (tools/lint), beside its unit checks (src/test/ridgun/test lint.ridgun):
#   result, neighbours: the unit checks pass (S1: the line of the folders and the cycles of modules;
#              S2: what acts on the world outside driver/; the place of a file under the root);
#   targets:   the unit checks on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   context:   the compiler itself (src/main/ridgun/lib and ridgunc/main.ridgun): no finding in the
#              files 08 writes (the reader of step 1, the driver's dumps, report and lints, the lint,
#              common/id, span, diag, graph, compose); in the code before 08 no import against the line
#              of the folders (02, TS-COMP-050) and nothing that acts on the world outside driver/
#              (01 S2), and the counts of the rules it still breaks may only go down (the cycles of
#              FINDINGS E69, the names of F5, the values of F6, the lists of A3, the texts of D8, the levels of F3,
#              the functions no program reaches of L7): each line is below, and a change
#              that lowers a count lowers its line;
#   errors:    a tree with an import to the right is refused with the file, line and column, status 1;
#              a line without `--root` is refused with the form of the command, status 2;
#   speed:     n lines of items, each with a call that acts, are linted in time that grows as n,
#              from n = 2 000 (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second
#              step under 2.4 times the first); 10 000 lines more give as many findings more (the
#              lines of k findings in a file of n lines grew as k times n up to 1.1.68.47, FINDINGS
#              B42);
#   memory:    the peak resident memory, by the same rule, from n = 20 000 (runs of seconds, where a
#              structure that grows by doubling leaves even steps), read when the run ends.
# Run from the repository root:  sh tests/runtime/run-lint.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/lint.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    lint: $1"; }
bad() { echo "FAIL  lint: $1"; failed=1; }
. "$PWD/tests/runtime/growth.sh"

# result, neighbours, targets
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test lint.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test lint" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

# context
lib=src/main/ridgun/lib
# The programs of the library are given with it, so that rule L7 knows what a program reaches. `stable` is held to
# the same rules.
timeout 300 "$ridgunc" lint --root "$lib" $(find "$lib" -name '*.ridgun' | sort) src/main/ridgun/ridgunc/main.ridgun src/main/ridgun/stable/*.ridgun > "$tmp/self.txt" 2>&1
fresh='/lib/front/read/(token|lexer|layout|surface|cursor|parser|print|dump|compose)\.ridgun:|/lib/front/meaning/(types|symbols|core|verify|dump|files|declare|rowsdump|template|scope|scopedump)\.ridgun:|/lib/driver/(dumps|report|lints)\.ridgun:|/lib/tools/lint\.ridgun:|/lib/common/(id|span|diag|graph|compose)\.ridgun:'
# The findings of a rule that the design itself breaks are held by their count below, over every
# file, and not here (FINDINGS E76: 09 puts `Out`, which holds a `Diag`, on level 1).
designed='^breaks rule F3 '
n=$(grep -E "$fresh" "$tmp/self.txt" | grep -vE "$designed" | grep -c .)
if [ "$n" -eq 0 ]; then ok "the files 08 writes break no rule"; else bad "the files 08 writes break $n:"; grep -E "$fresh" "$tmp/self.txt" | grep -vE "$designed" | head -20; fi
counted='^breaks rule L7 |import each other \(S1: a cycle\)$|^breaks rule F5 |^breaks rule F6 |^breaks rule A3 |^breaks rule D8 |^breaks rule F3 '
n=$(grep -vE "$counted" "$tmp/self.txt" | grep -c .)
if [ "$n" -eq 0 ]; then ok "the compiler keeps the line of the folders and acts on the world in driver/ only"; else bad "the compiler breaks $n rules that are not counted:"; grep -vE "$counted" "$tmp/self.txt" | head -20; fi
# context: `stable` is a program that asks the compiler (FR-TOOL-008 AC-4): its modules import one another, the
# libraries, the parts of level 1 and the paths of the disk, and no stage of the compiler
own=$(ls src/main/ridgun/stable | sed 's/\.ridgun$//' | tr '\n' '|')
stages=$(grep -nE '^import ' src/main/ridgun/stable/*.ridgun | grep -vE ":import (${own}strlib|io|clilib|common\.[a-z]+|driver\.paths)\$")
if [ -z "$stages" ]; then ok "no module of stable imports a stage of the compiler"; else bad "stable imports a stage of the compiler: $stages"; fi
held() {  # held <name> <highest allowed> <pattern>
  c=$(grep -cE "$3" "$tmp/self.txt")
  if [ "$c" -gt "$2" ]; then bad "$1: $c, more than $2"; grep -E "$3" "$tmp/self.txt" | head -20
  elif [ "$c" -lt "$2" ]; then ok "$1: $c (its line is $2: lower the line to $c)"
  else ok "$1: $c"; fi
}
held "cycles of modules (S1, FINDINGS E69)" 0 'import each other \(S1: a cycle\)$'
held "names that say no thing (F5)" 0 '^breaks rule F5 '
held "values no clause reads (F6)" 0 '^breaks rule F6 '
held "lists made longer at their end (A3)" 0 '^breaks rule A3 '
held "texts of a program outside a table (D8)" 3 '^breaks rule D8 '
held "functions no program reaches (L7)" 0 '^breaks rule L7 '
held "parts of level 1 that import the language (F3, FINDINGS E76)" 1 '^breaks rule F3 '

# errors
mkdir -p "$tmp/e/lib/front/check" "$tmp/e/lib/back/out"
printf 'module :: a\nimport back.out.b\n' > "$tmp/e/lib/front/check/a.ridgun"
printf 'module :: b\n' > "$tmp/e/lib/back/out/b.ridgun"
got=$(cd "$tmp/e" && timeout 20 "$ridgunc" lint --root lib lib/front/check/a.ridgun lib/back/out/b.ridgun 2>&1); rc=$?
case $got in 'breaks rule S1 at lib/front/check/a.ridgun:2:1: front/check/a imports back.out.b:'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 1 ] && [ "$said" -eq 1 ]; then ok "an import to the right is refused at its line and column, status 1"; else bad "an import to the right: status $rc, got '$got'"; fi
got=$(timeout 20 "$ridgunc" lint lib/a.ridgun 2>&1); rc=$?
case $got in *'ridgunc lint --root <dir> <file.ridgun>...'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 2 ] && [ "$said" -eq 1 ]; then ok "a line without --root is refused with the form of the command, status 2"; else bad "no root: status $rc, got '$got'"; fi

# speed and memory: n lines, five to an item, each item with a call that acts.
lines() {
  mkdir -p "$tmp/s$1/lib/common"
  awk -v n="$1" 'BEGIN { for (i = 1; i <= n / 5; i++) {
    print "-- item " i
    print "fn :: f" i " String => String"
    print "      f" i " p ="
    print "        y = p + \"" i "\""
    print "        read file (g y)" } }' > "$tmp/s$1/lib/common/big.ridgun"
}
lint_of() { (cd "$tmp/s$1" && timeout 120 "$ridgunc" lint --root lib lib/common/big.ridgun 2>&1 | grep -c '^breaks rule S2'); }
for k in 10000 20000 30000; do lines $k; done
a=$(lint_of 10000); b=$(lint_of 20000); c=$(lint_of 30000)
if [ "$a" -gt 0 ] && [ "$b" -gt "$a" ] && [ $((c - b)) -eq $((b - a)) ]; then ok "lines: $a, $b and $c findings at 10 000, 20 000 and 30 000"; else bad "result: 10 000 gave $a findings, 20 000 gave $b, 30 000 gave $c (growing by one step)"; fi
# The input of a size is made where that size is measured, before the run: `grows` asks for sizes
# between the doublings (four a doubling for memory; ASSUMPTIONS A107).
each() { [ -f "$tmp/s$1/lib/common/big.ridgun" ] || lines "$1"; cd "$tmp/s$1" && exec $under "$ridgunc" lint --root lib lib/common/big.ridgun; }
# The program measured breaks rule S2 on purpose, so each run ends with status 1, the status of a
# rule broken that this group checks above (FINDINGS E489).
run_status=1
# It starts at 4 000 lines, where the first step of its instructions stands above the floor of
# `grows` (2 000 to 4 000 lines is 4.1e8, 4 000 to 8 000 is 8.2e8); the floor and the bound of the
# second step are kept.
if grows "instructions each" 4000 500000000; then ok "lines, instructions: $grown"; else bad "speed of lines, in instructions: $grown"; fi
if grows "peak_kb each" 20000 4096 4; then ok "lines, peak in KB: $grown"; else bad "memory of lines, in KB: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    ridgunc lint reads the rules of 01 §9 over S"
exit $failed
