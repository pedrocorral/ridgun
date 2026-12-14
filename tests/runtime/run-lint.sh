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
#              FINDINGS E69, the names of F5, the values of F6, the lists of A3, the texts of D8): each line is below, and a change
#              that lowers a count lowers its line;
#   errors:    a tree with an import to the right is refused with the file, line and column, status 1;
#              a line without `--root` is refused with the form of the command, status 2;
#   speed:     n lines of items, each with a call that acts, are linted in time that grows as n:
#              20 000 lines take less than 3 times 10 000, plus 300 ms; 10 000 lines more give as
#              many findings more;
#   memory:    the peak resident memory of 20 000 lines is less than 2.5 times that of 10 000.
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
ms() { echo $(( $(date +%s%N) / 1000000 )); }

# result, neighbours, targets
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test lint.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test lint" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

# context
lib=src/main/ridgun/lib
timeout 300 "$ridgunc" lint --root "$lib" $(find "$lib" -name '*.ridgun' | sort) src/main/ridgun/ridgunc/main.ridgun > "$tmp/self.txt" 2>&1
fresh='/lib/front/read/(token|lexer|layout|surface|cursor|parser|print|dump|compose)\.ridgun:|/lib/driver/(dumps|report|lints)\.ridgun:|/lib/tools/lint\.ridgun:|/lib/common/(id|span|diag|graph|compose)\.ridgun:'
n=$(grep -cE "$fresh" "$tmp/self.txt")
if [ "$n" -eq 0 ]; then ok "the files 08 writes break no rule"; else bad "the files 08 writes break $n:"; grep -E "$fresh" "$tmp/self.txt" | head -20; fi
counted='import each other \(S1: a cycle\)$|^breaks rule F5 |^breaks rule F6 |^breaks rule A3 |^breaks rule D8 '
n=$(grep -vE "$counted" "$tmp/self.txt" | grep -c .)
if [ "$n" -eq 0 ]; then ok "the compiler keeps the line of the folders and acts on the world in driver/ only"; else bad "the compiler breaks $n rules that are not counted:"; grep -vE "$counted" "$tmp/self.txt" | head -20; fi
held() {  # held <name> <highest allowed> <pattern>
  c=$(grep -cE "$3" "$tmp/self.txt")
  if [ "$c" -gt "$2" ]; then bad "$1: $c, more than $2"; grep -E "$3" "$tmp/self.txt" | head -20
  elif [ "$c" -lt "$2" ]; then ok "$1: $c (its line is $2: lower the line to $c)"
  else ok "$1: $c"; fi
}
held "cycles of modules (S1, FINDINGS E69)" 3 'import each other \(S1: a cycle\)$'
held "names that say no thing (F5)" 183 '^breaks rule F5 '
held "values no clause reads (F6)" 26 '^breaks rule F6 '
held "lists made longer at their end (A3)" 286 '^breaks rule A3 '
held "texts of a program outside a table (D8)" 53 '^breaks rule D8 '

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
t0=$(ms); a=$(lint_of 10000); t1=$(ms); b=$(lint_of 20000); t2=$(ms); c=$(lint_of 30000)
small=$((t1 - t0)); large=$((t2 - t1))
if [ "$a" -gt 0 ] && [ "$b" -gt "$a" ] && [ $((c - b)) -eq $((b - a)) ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "lines: 20 000 take $large ms, 10 000 take $small ms ($a, $b and $c findings)"; else bad "speed: 10 000 gave $a findings in $small ms, 20 000 gave $b in $large ms, 30 000 gave $c (at most 3 times plus 300 ms; growing by one step)"; fi
peak() {
  (cd "$tmp/s$1" && exec "$ridgunc" lint --root lib lib/common/big.ridgun) > /dev/null 2>&1 &
  pid=$!; top=0
  while kill -0 "$pid" 2> /dev/null; do
    v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
    case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    sleep 0.01
  done
  wait "$pid"; echo "$top"
}
p2=$(peak 10000); p4=$(peak 20000)
if [ "$p2" -gt 0 ] && [ $((2 * p4)) -lt $((5 * p2)) ]; then ok "lines: the peak of 20 000 is $p4 KB, of 10 000 $p2 KB"; else bad "memory: the peak of 20 000 is $p4 KB, of 10 000 $p2 KB (at most 2.5 times)"; fi

[ "$failed" -eq 0 ] && echo "ok    ridgunc lint reads the rules of 01 §9 over S"
exit $failed
