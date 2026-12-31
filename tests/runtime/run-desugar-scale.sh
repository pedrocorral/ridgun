#!/bin/sh
# @seconds 1500
# @tests TS-COMP-038
# @tests TS-COMP-006
# aspect: speed, memory, targets, context, result
# The rewrites of the tree (lambdas lifted with the locals they use, alternatives in a body lifted
# with their captures), read from a library the way a project takes one: n functions in a bundle in
# .stable/deps (`module :: scalelib`), each with alternatives on a local and a lambda inside each
# alternative that uses a local, a parameter and the value of the alternative; each calls the one
# before, and `main` imports the bundle and calls the last. The rewrites left the parser on
# 2026-12-13 (`desugar.ridgun`, `tree.ridgun`; ADR-0045 step 2).
#   speed:   `ridgunc check` of n functions (the loader, the module pass and the rewrites in the
#            phase "parse", the checker) grows as n or n log n, from n = 200 (tests/runtime/growth.sh:
#            the instructions at n, 2n and 4n, the second step under 2.4 times the first);
#   memory:  the peak resident memory of the same check, by the same rule;
#   targets: the program of 400 functions built for the pure x86-64 encoder gives the same number,
#            and the build for wasm32 is a module;
#   context: the functions are in a bundle in .stable/deps, not in the file of the program;
#   result:  with k = 0 each function adds 3 + 2i for an even i and 1 + 2i for an odd one:
#            161200 for 400 functions.
# Run from the repository root:  sh tests/runtime/run-desugar-scale.sh
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/desugar.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1

# gen_lib <n> <dir>: the bundle of n functions in <dir>/.stable/deps and main.ridgun in <dir>.
gen_lib() {
  mkdir -p "$2/.stable/deps" "$2/target"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/.stable/deps/scalelib.ridgunlib"
    print "module :: scalelib" > f
    print "" > f
    print "fn :: plus Int Int => Int" > f
    print "      plus a b =  a + b" > f
    for (i = 1; i <= n; i++) {
      prev = (i == 1) ? "0" : "f" (i - 1) " sum xs k"
      print "" > f
      print "fn :: f" i " sum [Int] Int => Int" > f
      print "      f" i " sum xs k =" > f
      print "        d = k + " i > f
      print "        prev = " prev > f
      print "        (d % 2) ->" > f
      print "          | 0 => prev + ((xs map (x => x + d)) -> fold (a b => plus a b) 0)" > f
      print "          | r => prev + ((xs map (x => x + d - r)) -> fold (a b => plus a b) 0)" > f
    }
    close(f)
    f = d "/main.ridgun"
    print "import scalelib" > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo (f" n " sum [1, 2] 0)" > f
  }'
}

. "$repo/tests/runtime/growth.sh"

# The check of n functions of the bundle, under the counter that `under` names (growth.sh).
each() { [ -d "$tmp/l$1" ] || gen_lib "$1" "$tmp/l$1"; cd "$tmp/l$1" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check main.ridgun; }

failed=0
gen_lib 400 l400

if grows "instructions each" 200 500000000; then echo "ok    rewrites, speed, instructions: $grown"; else echo "FAIL  rewrites, speed, instructions: $grown"; failed=1; fi
(cd l400 && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o prog --quiet > prog.log 2>&1) || { echo "FAIL  rewrites: the build of 400 functions"; cat l400/prog.log; failed=1; }

out=$(timeout 60 l400/prog 2>&1)
if [ "$out" = "161200" ]; then
  echo "ok    rewrites, result and context: the program of 400 functions of a bundle prints 161200"
else
  echo "FAIL  rewrites, result and context: the program printed '$out', not 161200"; failed=1
fi

if grows "peak_kb each" 200 4096 4; then echo "ok    rewrites, memory, peak in KB: $grown"; else echo "FAIL  rewrites, memory, peak in KB: $grown"; failed=1; fi

(cd l400 && timeout 600 "$ridgunc" build main.ridgun -o prog_x --quiet --target x86_64-elf > bx.log 2>&1)
rx=$(timeout 60 l400/prog_x 2>&1)
(cd l400 && timeout 600 "$ridgunc" build main.ridgun -o prog.wasm --quiet --target wasm32 > bw.log 2>&1)
if [ "$rx" = "161200" ] && [ "$(head -c 4 l400/prog.wasm 2> /dev/null | od -An -c | tr -d ' ')" = '\0asm' ]; then
  echo "ok    rewrites, targets: the pure x86-64 build prints 161200 too, and the wasm32 build is a module"
else
  echo "FAIL  rewrites, targets: the x86-64 build printed '$rx' (161200), or the wasm32 build is not a module"; tail -n 3 l400/bx.log l400/bw.log; failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the rewrites of a library of many functions hold, in time and memory that grow with it"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
