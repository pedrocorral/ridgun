#!/bin/sh
# @tests TS-COMP-038
# @tests TS-COMP-024
# aspect: speed, memory, targets, result
# The names of a program of many modules that each declare the same names (FINDINGS E37, 1.1.68.15):
# n modules each declare a function `tag`, a record type with a field `count` and functions of their
# own; the root module declares `tag` too, and `list take`, a function of the prelude. The module pass
# keeps the module that owns each name (`RModOwner`), the names some module declares (sets), and the
# prelude functions another module shadows (`RCollidedFns`): one walk of the names each.
#   speed:   the phase "parse" (which holds the module pass) of 400 modules takes at most 3 times the
#            time of 200 modules plus 300 ms;
#   memory:  the peak memory of the compiler for 400 modules is at most 3 times that of 200 plus 100 MB;
#   targets: the program of 400 modules built for the pure x86-64 encoder gives the same number, and
#            the build for wasm32 is a module;
#   result:  the program gives 1 + n + 0 + 5 + 1 (`c1 tag`, `cn tag`, the root's `tag`, the field of a
#            record of `c1`, the length of the root's `list take`).
# Run from the repository root:  sh tests/runtime/run-module-names.sh
set -u
ulimit -v 6000000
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

parse_ms() {
  best=0
  for try in 1 2; do
    (cd "$1" && timeout 600 "$ridgunc" build main.ridgun -o prog --quiet --timings > prog.log 2>&1) || { echo 0; return; }
    t=$(sed -n 's/.*\[ridgunc timings\] parse: \([0-9]*\) ms.*/\1/p' "$1/prog.log" | head -1)
    case $t in ''|*[!0-9]*) echo 0; return ;; esac
    if [ "$best" -eq 0 ] || [ "$t" -lt "$best" ]; then best=$t; fi
  done
  echo "$best"
}

peak_kb() {
  (cd "$1" && RIDGUN_NO_CACHE=1 exec "$ridgunc" build main.ridgun -o mem.out --quiet > mem.log 2>&1) &
  pid=$!
  top=0
  while kill -0 "$pid" 2> /dev/null; do
    for q in $pid $(pgrep -P "$pid" 2> /dev/null); do
      v=$(awk '/VmHWM/{print $2}' "/proc/$q/status" 2> /dev/null)
      case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    done
    sleep 0.05
  done
  wait "$pid" || top=0
  echo "$top"
}

failed=0
gen_clash 200 m200
gen_clash 400 m400

ts=$(parse_ms m200)
tl=$(parse_ms m400)
if [ "$ts" -eq 0 ] || [ "$tl" -eq 0 ]; then
  echo "FAIL  module names, speed: a build failed or printed no time (200: $ts ms, 400: $tl ms)"; tail -5 m200/prog.log m400/prog.log; failed=1
elif [ "$tl" -le $((ts * 3 + 300)) ]; then
  echo "ok    module names, speed: 400 modules take $tl ms, 200 take $ts ms"
else
  echo "FAIL  module names, speed: 400 modules take $tl ms, over 3 times the $ts ms of 200 plus 300 ms"; failed=1
fi

out=$(timeout 60 m400/prog 2>&1)
if [ "$out" = "407" ]; then echo "ok    module names, result: the program of 400 modules prints 407"; else echo "FAIL  module names, result: the program printed '$out', not 407"; failed=1; fi

ks=$(peak_kb m200)
kl=$(peak_kb m400)
if [ "$ks" -eq 0 ] || [ "$kl" -eq 0 ]; then
  echo "FAIL  module names, memory: a build failed ($ks KB, $kl KB)"; failed=1
elif [ "$kl" -le $((ks * 3 + 100000)) ]; then
  echo "ok    module names, memory: 400 modules take $kl KB, 200 take $ks KB"
else
  echo "FAIL  module names, memory: 400 modules take $kl KB, over 3 times the $ks KB of 200 plus 100 MB"; failed=1
fi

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
