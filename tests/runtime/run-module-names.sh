#!/bin/sh
# @tests TS-COMP-038
# @tests TS-COMP-024
# aspect: speed, memory, targets, result
# The names of a program of many modules that each declare the same names (FINDINGS E37, 1.1.68.15):
# n modules each declare a function `tag`, a record type with a field `count` and functions of their
# own; the root module declares `tag` too, and `list take`, a function of the prelude. The module pass
# keeps the module that owns each name (`RModOwner`), the names some module declares (sets), and the
# prelude functions another module shadows (`RCollidedFns`): one walk of the names each.
#   speed:   `ridgunc check` of n modules (the loader, the module pass and the normalization in the
#            phase "parse", the checker) grows as n or n log n, from n = 200 (tests/runtime/growth.sh:
#            the instructions at n, 2n and 4n, the second step under 2.4 times the first); with a
#            table of names for each body it grew as the square (FINDINGS E66);
#   memory:  the peak resident memory of the same check, by the same rule, from n = 1 600: growth.sh
#            measures memory at sizes whose runs take seconds, and a check of 200 to 800 modules
#            takes less than one, where the stairs of the heap make the steps uneven (41 to 55 MB
#            and 55 to 93 MB with 1.1.68.158, steps 13 664 and 38 164 KB; from 1 600, 129 473 and
#            260 058);
#   targets: the program of 400 modules built for the pure x86-64 encoder gives the same number, and
#            the build for wasm32 is a module;
#   result:  the program gives 1 + n + 0 + 5 + 1 (`c1 tag`, `cn tag`, the root's `tag`, the field of a
#            record of `c1`, the length of the root's `list take`).
# Run from the repository root:  sh tests/runtime/run-module-names.sh
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/modnames.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1

# gen_clash <n> <dir>: modules c1 .. cn and main.ridgun.
gen_clash() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    for (i = 1; i <= n; i++) {
      f = d "/c" i ".ridgun"
      print "type Box" i " = count: Int, name: String" > f
      print "" > f
      print "fn :: tag => Int" > f
      print "      tag =  " i > f
      print "" > f
      print "fn :: c" i " tag => Int" > f
      print "      c" i " tag =  tag" > f
      print "" > f
      print "fn :: c" i " count Box" i " => Int" > f
      print "      c" i " count b =  count b" > f
      close(f)
    }
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) print "import c" i > f
    print "" > f
    print "fn :: tag => Int" > f
    print "      tag =  0" > f
    print "" > f
    print "fn :: list take [Int] Int => [Int]" > f
    print "      list take _ _ =  [9]" > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo ((c1 tag) + (c" n " tag) + tag + (c1 count (Box1 5 \"a\")) + (list len (list take [1, 2] 2)))" > f
  }'
}

. "$repo/tests/runtime/growth.sh"

# The check of n modules, under the counter that `under` names (growth.sh).
each() { [ -d "$tmp/m$1" ] || gen_clash "$1" "$tmp/m$1"; cd "$tmp/m$1" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check main.ridgun; }

failed=0
gen_clash 400 m400

if grows "instructions each" 200 500000000; then echo "ok    module names, speed, instructions: $grown"; else echo "FAIL  module names, speed, instructions: $grown"; failed=1; fi
(cd m400 && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o prog --quiet > prog.log 2>&1) || { echo "FAIL  module names: the build of 400 modules"; tail -5 m400/prog.log; failed=1; }

out=$(timeout 60 m400/prog 2>&1)
if [ "$out" = "407" ]; then echo "ok    module names, result: the program of 400 modules prints 407"; else echo "FAIL  module names, result: the program printed '$out', not 407"; failed=1; fi

if grows "peak_kb each" 1600 4096 4; then echo "ok    module names, memory, peak in KB: $grown"; else echo "FAIL  module names, memory, peak in KB: $grown"; failed=1; fi

(cd m400 && timeout 600 "$ridgunc" build main.ridgun -o prog_x --quiet --target x86_64-elf > bx.log 2>&1)
rx=$(timeout 60 m400/prog_x 2>&1)
(cd m400 && timeout 600 "$ridgunc" build main.ridgun -o prog.wasm --quiet --target wasm32 > bw.log 2>&1)
if [ "$rx" = "407" ] && [ "$(head -c 4 m400/prog.wasm 2> /dev/null | od -An -c | tr -d ' ')" = '\0asm' ]; then
  echo "ok    module names, targets: the pure x86-64 build prints 407 too, and the wasm32 build is a module"
else
  echo "FAIL  module names, targets: the x86-64 build printed '$rx' (407), or the wasm32 build is not a module"; tail -3 m400/bx.log m400/bw.log; failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the names of many modules are kept in one walk each"
exit "$failed"
