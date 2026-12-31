#!/bin/sh
# @tests TS-COMP-060, TS-COMP-047
# @tests TS-COMP-050
# aspect: result, errors, neighbours, targets, speed, memory, context
# `ridgunc lint --root DIR [--design FILE] FILES` (01 §9; 08 step 1f): the rules the compiler keeps for its own code,
# read over S (tools/lint), beside its unit checks (src/test/ridgun/test lint.ridgun):
#   result, neighbours: the unit checks pass (S1: the line of the folders and the cycles of modules;
#              S2: what acts on the world outside driver/; the place of a file under the root);
#   targets:   the unit checks on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   context:   the compiler itself (src/main/ridgun/lib, ridgunc/main.ridgun and stable): every finding is one that tests/known-lint.txt
#              holds by the rule, the folder and what it is of, and every line of the list is found; no version of the list is
#              longer than the one before (tests/runtime/known.py; FINDINGS E76, E990, E992, E993, E994, E995, E1001);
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
  if [ "$out" = "[PASS] test lint" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(cat "$tmp/$target.log") $out"; fi
done

# context
lib=src/main/ridgun/lib
# The programs of the library are given with it, so that rule L7 knows what a program reaches. `stable` is held to
# the same rules.
# The knots are those the trees of the design mark (09 §3), and who may open an outcome is in 09 §7: both read at each run (tests/runtime/design_names.py).
python3 -I tests/runtime/design_names.py . --design > "$tmp/design.txt" && [ -s "$tmp/design.txt" ] || bad "nothing was read from the design"
timeout 300 "$ridgunc" lint --root "$lib" --design "$tmp/design.txt" $(find "$lib" -name '*.ridgun' | sort) src/main/ridgun/ridgunc/main.ridgun src/main/ridgun/stable/*.ridgun > "$tmp/self.txt" 2>&1
# Whatever a rule finds is held by name (tests/runtime/known.py, tests/known-lint.txt): the rule, the folder and what it is of. A finding that is
# not known is refused, and so is a line of the list that is found no more; the list of a kind only grows
# shorter from the version that first asks it.
got=$(python3 -I tests/runtime/lint_known.py < "$tmp/self.txt" | python3 -I tests/runtime/known.py . tests/known-lint.txt $(python3 -I tests/runtime/lint_known.py --kinds)); rc=$?
if [ "$rc" -eq 0 ]; then ok "the compiler keeps the rules of 01 §9 and 09 §9: ${got#ok    }"; else bad "the compiler breaks a rule, or the list of what is known is not true:"; echo "$got"; fi
# context: `stable` is a program that asks the compiler (FR-TOOL-008 AC-4): its modules import one another, the
# libraries, the parts of level 1 and the paths of the disk, and no stage of the compiler
own=$(ls src/main/ridgun/stable | sed 's/\.ridgun$//' | tr '\n' '|')
stages=$(grep -nE '^import ' src/main/ridgun/stable/*.ridgun | grep -vE ":import (${own}strlib|io|clilib|common\.[a-z]+|driver\.paths)\$")
if [ -z "$stages" ]; then ok "no module of stable imports a stage of the compiler"; else bad "stable imports a stage of the compiler: $stages"; fi

# errors
mkdir -p "$tmp/e/lib/front/check" "$tmp/e/lib/back/out"
printf 'module :: a\nimport back.out.b\n' > "$tmp/e/lib/front/check/a.ridgun"
printf 'module :: b\n' > "$tmp/e/lib/back/out/b.ridgun"
got=$(cd "$tmp/e" && timeout 20 "$ridgunc" lint --root lib lib/front/check/a.ridgun lib/back/out/b.ridgun 2>&1); rc=$?
case $got in 'breaks rule S1 at lib/front/check/a.ridgun:2:1: front/check/a imports back.out.b:'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 1 ] && [ "$said" -eq 1 ]; then ok "an import to the right is refused at its line and column, status 1"; else bad "an import to the right: status $rc, got '$got'"; fi
got=$(timeout 20 "$ridgunc" lint lib/a.ridgun 2>&1); rc=$?
case $got in *'ridgunc lint --root <dir> [--design <file>] <file.ridgun>...'*) said=1 ;; *) said=0 ;; esac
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
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
