#!/bin/sh
# @seconds 1500
# @tests TS-COMP-013
# @tests TS-COMP-008
# aspect: speed, memory, targets, result
# The types of a program are values read once (FINDINGS E38, 1.1.68.19): the parser reads each type of
# a signature, the module pass reads its names and gives the built-in words their meaning, and the
# checker, the lowering and the back ends take the value; up to 1.1.68 each of them read the text of
# the type again. A program of n functions, each with a list of options, a function type and a list
# of lists in its signature:
#   speed:   the build of n functions grows as n or n log n, from n = 500 (tests/runtime/growth.sh:
#            the instructions of the compiler at n, 2n and 4n, the second step under 2.4 times the
#            first; LLVM, which the compiler starts, is not counted);
#   memory:  the peak resident memory of the compiler alone in the same build (the one it gives
#            with --timings), by the same rule, from n = 1500 (ASSUMPTIONS A36); both for each back
#            end of growth.sh (`back_ends`), the pure x86-64 encoder failing until step 5a, each line
#            with its name (FINDINGS E121);
#   targets: the program of 3000 functions built for the pure x86-64 encoder gives the same number,
#            and the build for wasm32 is a module;
#   result:  the program gives 4 + (n + 3): the first and the last function on one element each.
# Run from the repository root:  sh tests/runtime/run-type-values.sh
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/typevalues.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1

# gen_sigs <n> <dir>: main.ridgun with functions f1 .. fn.
gen_sigs() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) {
      print "fn :: f" i " [Maybe Int] (Int => [Int]) [[String]] => Int" > f
      print "      f" i " xs g ys =  " i " + (list len (g " i ")) + (list len xs) + (list len ys)" > f
      print "" > f
    }
    print "fn :: main => ()" > f
    print "      main =  echo ((f1 [Some 1] (x => [x]) [[\"a\"]]) + (f" n " [Some 2] (x => [x]) [[\"b\"]]))" > f
  }'
}

. "$repo/tests/runtime/growth.sh"

# The build of n functions, under the counter that `under` names (growth.sh).
each() { [ -d "$tmp/s$1" ] || gen_sigs "$1" "$tmp/s$1"; cd "$tmp/s$1" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" build main.ridgun -o "each-$target" --quiet --target "$target"; }

failed=0
gen_sigs 3000 s3000

for target in $back_ends; do
  if grows "instructions each" 500 500000000; then echo "ok    type values, speed, $target, instructions: $grown"; else echo "FAIL  type values, speed, $target, instructions: $grown"; failed=1; fi
done
(cd s3000 && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o prog --quiet > prog.log 2>&1) || { echo "FAIL  type values: the build of 3000 functions"; cat s3000/prog.log; failed=1; }

out=$(timeout 60 s3000/prog 2>&1)
if [ "$out" = "3007" ]; then echo "ok    type values, result: the program of 3000 functions prints 3007"; else echo "FAIL  type values, result: the program printed '$out', not 3007"; failed=1; fi

for target in $back_ends; do
  if grows "self_kb each" 1500 4096 4; then echo "ok    type values, memory, $target, peak in KB: $grown"; else echo "FAIL  type values, memory, $target, peak in KB: $grown"; failed=1; fi
done

(cd s3000 && timeout 600 "$ridgunc" build main.ridgun -o prog_x --quiet --target x86_64-elf > bx.log 2>&1)
rx=$(timeout 60 s3000/prog_x 2>&1)
(cd s3000 && timeout 600 "$ridgunc" build main.ridgun -o prog.wasm --quiet --target wasm32 > bw.log 2>&1)
if [ "$rx" = "3007" ] && [ "$(head -c 4 s3000/prog.wasm 2> /dev/null | od -An -c | tr -d ' ')" = '\0asm' ]; then
  echo "ok    type values, targets: the pure x86-64 build prints 3007 too, and the wasm32 build is a module"
else
  echo "FAIL  type values, targets: the x86-64 build printed '$rx' (3007), or the wasm32 build is not a module"; cat s3000/bx.log s3000/bw.log; failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the types of a program are read once"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
