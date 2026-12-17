#!/bin/sh
# @tests TS-COMP-066
# aspect: result, context, targets, speed, memory, errors
# Adapter A2 (driver/adapters/a2) and the comparison run of 08 step 2 (TASK-0193):
#   result:  the golden checks of src/test/ridgun/test compare.ridgun: each form read by the old
#            reader and by stage 4 through A2 prints one tree (driver/adapters/oldtree);
#   targets: the golden checks built for LLVM and for the x86-64 encoder;
#   context: each source of src/test/ridgun and tests/cases, and the compiler's own (ridgunc/main.ridgun,
#            which imports every module of the compiler, and stable/main.ridgun), read both ways
#            (1200 seconds a side: the compiler's tree takes some 9 minutes) and compared by
#            tests/runtime/compare-trees.py, which names the decided differences it takes out.
#            The sources the old reader refuses are not compared, nor those both refuse (the old
#            tree holds an error said in it), nor the cases that say their build fails
#            (`-- expect-build-error:`), which the old path refuses after the tree. Two counts may
#            only fall: the sources whose trees differ, and the sources stages 3 and 4 refuse where
#            the old tree holds no error and the source should build (their gaps are FINDINGS rows;
#            08 step 2 brings both to 0 before the old reader goes);
#   speed, memory: a file of n units (a function bound as one sequence and read by a mask, a
#            function with a lambda) read by stages 1 to 4 and A2 gives 3n + 1 functions; a chain of
#            n modules, each importing the one before, gives n + 1 functions in the order of the
#            graph of imports; n pairs of functions whose alternatives on their parameters the rule
#            of FR-COMP-038 Alternatives 12 makes clauses of or keeps give 3n + 1 functions; the
#            instructions and the peak of all three grow as n or n log n (tests/runtime/growth.sh);
#   errors:  what stage 4 refuses costs no more as it grows: a file of n calls of words no scope
#            declares says n diagnostics, a module of n names that start with its word (ADR-0028
#            rule 2) 2n + 2, a function written n times n - 1 (FR-COMP-005 point 3), and a function
#            written again for each of the n constructors of a type none; the instructions and the
#            peak of all four grow as n or n log n
#            (FR-COMP-047 points 11 and 12: a refused reading is read once).
# Not covered: the trees given to the checker are checked and built (TASK-0194, N the path).
# Run from the repository root:  sh tests/runtime/run-compare.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
max_differ=16
max_refused=54
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/compare.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    compare: $1"; }
bad() { echo "FAIL  compare: $1"; failed=1; }

. "$repo/tests/runtime/growth.sh"

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 900 "$ridgunc" build "src/test/ridgun/test compare.ridgun" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 120 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test compare" ]; then ok "the golden checks pass ($target)"; else bad "the golden checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done
[ -x "$tmp/t-x86_64-linux" ] && cp "$tmp/t-x86_64-linux" "$tmp/t"

if [ -x "$tmp/t" ]; then
  mkdir "$tmp/trees"
  { find src/test/ridgun tests/cases -name '*.ridgun'; echo src/main/ridgun/ridgunc/main.ridgun; echo src/main/ridgun/stable/main.ridgun; } | sort > "$tmp/sources.txt"
  while IFS= read -r f; do printf '%s\t%s\n' "$(echo "$f" | tr '/ ' '__')" "$f"; done < "$tmp/sources.txt" > "$tmp/trees/names.txt"
  export tmp
  tr '\n' '\0' < "$tmp/sources.txt" | xargs -0 -P 2 -I{} sh -c '
    k=$(echo "$1" | tr "/ " "__")
    timeout 1200 "$tmp/t" old "$1" > "$tmp/trees/$k.old" 2>&1; echo "rc=$?" >> "$tmp/trees/$k.old"
    timeout 1200 "$tmp/t" new "$1" > "$tmp/trees/$k.new" 2>&1; echo "rc=$?" >> "$tmp/trees/$k.new"' _ {}
  python3 "$repo/tests/runtime/compare-trees.py" "$tmp/trees" > "$tmp/result.txt" 2>&1
  same=$(sed -n 's/^same //p' "$tmp/result.txt"); differ=$(sed -n 's/^differ \([0-9]*\)$/\1/p' "$tmp/result.txt")
  rold=$(sed -n 's/^refused-old //p' "$tmp/result.txt"); rnew=$(sed -n 's/^refused-new //p' "$tmp/result.txt")
  if [ -z "$same" ]; then
    bad "the comparison gave no counts: $(head -c 500 "$tmp/result.txt")"
  else
    rboth=$(sed -n 's/^refused-both //p' "$tmp/result.txt"); rexp=$(sed -n 's/^refused-expected //p' "$tmp/result.txt"); rdec=$(sed -n 's/^refused-decided //p' "$tmp/result.txt"); dexp=$(sed -n 's/^differ-expected //p' "$tmp/result.txt")
    ok "$same sources give one tree; $rold the old reader refuses, not compared; $rboth both refuse; $rexp cases that say their build fails stage 4 refuses; $rdec refusals decided in tests/runtime/declare-decided.txt; $dexp cases that say their build fails whose trees differ"
    if [ "$differ" -le "$max_differ" ]; then ok "$differ sources whose trees differ (at most $max_differ)"; else bad "$differ sources whose trees differ, more than $max_differ: $(grep -A2 '^differ [^0-9]' "$tmp/result.txt" | head -c 1500)"; fi
    if [ "$rnew" -le "$max_refused" ]; then ok "$rnew sources stages 3 and 4 refuse (at most $max_refused)"; else bad "$rnew sources stages 3 and 4 refuse, more than $max_refused: $(sed -n 's/^refused //p' "$tmp/result.txt" | head -20 | tr '\n' ' ')"; fi
  fi
  a=$(timeout 120 "$tmp/t" grow 1000 2>&1); b=$(timeout 120 "$tmp/t" grow 2000 2>&1); c=$(timeout 120 "$tmp/t" grow 3000 2>&1)
  if [ "$a $b $c" = "3001 6001 9001" ]; then ok "a file of n units gives 3n + 1 functions: $a, $b and $c"; else bad "1 000, 2 000 and 3 000 units gave '$a', '$b' and '$c' functions, not 3001, 6001 and 9001"; fi
  each() { exec $under "$tmp/t" grow "$1"; }
  if grows "instructions each" 200 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  # The peak of a file of units is measured from 4 000 (tests/runtime/growth.sh: the sizes are raised,
  # not the bound): from 2 000 the first step lies under the stair the heap holds whatever the size
  # (279 692, 430 860 and 798 988 KB at 2 000, 4 000 and 8 000 with 1.1.68.129, steps of 2.44), and
  # from 4 000 the cost of a unit is a line, about 100 KB (1 593 996 KB at 16 000, steps of 2.16).
  if grows "peak_kb each" 4000 4096 4; then ok "peak in KB: $grown"; else bad "memory, in KB: $grown"; fi
  a=$(timeout 120 "$tmp/t" files 1000 2>&1); b=$(timeout 120 "$tmp/t" files 2000 2>&1); c=$(timeout 120 "$tmp/t" files 3000 2>&1)
  if [ "$a $b $c" = "1001 2001 3001" ]; then ok "a chain of n modules gives n + 1 functions: $a, $b and $c"; else bad "chains of 1 000, 2 000 and 3 000 modules gave '$a', '$b' and '$c' functions, not 1001, 2001 and 3001"; fi
  each() { exec $under "$tmp/t" files "$1"; }
  if grows "instructions each" 500 500000000; then ok "a chain of modules, instructions: $grown"; else bad "speed of a chain of modules, in instructions: $grown"; fi
  if grows "peak_kb each" 2000 4096 4; then ok "a chain of modules, peak in KB: $grown"; else bad "memory of a chain of modules, in KB: $grown"; fi
  a=$(timeout 120 "$tmp/t" paramalts 1000 2>&1); b=$(timeout 120 "$tmp/t" paramalts 2000 2>&1); c=$(timeout 120 "$tmp/t" paramalts 3000 2>&1)
  if [ "$a $b $c" = "3001 6001 9001" ]; then ok "n pairs of alternatives on the parameters, one made clauses and one kept, give 3n + 1 functions: $a, $b and $c"; else bad "alternatives on the parameters: '$a', '$b' and '$c' functions, not 3001, 6001 and 9001"; fi
  each() { exec $under "$tmp/t" paramalts "$1"; }
  if grows "instructions each" 500 500000000; then ok "alternatives on the parameters, instructions: $grown"; else bad "speed of alternatives on the parameters, in instructions: $grown"; fi
  if grows "peak_kb each" 2000 4096 4; then ok "alternatives on the parameters, peak in KB: $grown"; else bad "memory of alternatives on the parameters, in KB: $grown"; fi
  for g in "refused calls of undeclared words:refused:1000 2000 3000" "names that start with the word of their module:worded:2002 4002 6002" "a function written again for each of n constructors:joined:0 0 0" "a function written n times:twice:999 1999 2999"; do
    what=${g%%:*}; rest=${g#*:}; mode=${rest%%:*}; want=${rest#*:}
    a=$(timeout 120 "$tmp/t" "$mode" 1000 2>&1); b=$(timeout 120 "$tmp/t" "$mode" 2000 2>&1); c=$(timeout 120 "$tmp/t" "$mode" 3000 2>&1)
    if [ "$a $b $c" = "$want" ]; then ok "$what: $a, $b and $c diagnostics at 1 000, 2 000 and 3 000"; else bad "$what: '$a', '$b' and '$c' diagnostics, not $want"; fi
    each() { exec $under "$tmp/t" "$mode" "$1"; }
    if grows "instructions each" 500 500000000; then ok "$what, instructions: $grown"; else bad "speed of $what, in instructions: $grown"; fi
    if grows "peak_kb each" 2000 4096 4; then ok "$what, peak in KB: $grown"; else bad "memory of $what, in KB: $grown"; fi
  done
else
  bad "no build of the comparison"
fi

[ "$failed" -eq 0 ] && echo "ok    the adapter A2 and the comparison run"
exit $failed
