#!/bin/sh
# @tests TS-COMP-013
# @tests TS-COMP-008
# aspect: speed, memory, targets, result
# The types of a program are values read once (FINDINGS E38, 1.1.68.19): the parser reads each type of
# a signature, the module pass reads its names and gives the built-in words their meaning, and the
# checker, the lowering and the back ends take the value; up to 1.1.68 each of them read the text of
# the type again. A program of n functions, each with a list of options, a function type and a list
# of lists in its signature:
#   speed:   the build of 3000 functions takes at most 3 times the time of 1500 plus 1000 ms;
#   memory:  the peak memory of the compiler for 3000 functions is at most 3 times that of 1500 plus
#            100 MB;
#   targets: the program of 3000 functions built for the pure x86-64 encoder gives the same number,
#            and the build for wasm32 is a module;
#   result:  the program gives 4 + (n + 3): the first and the last function on one element each.
# Run from the repository root:  sh tests/runtime/run-type-values.sh
set -u
ulimit -v 6000000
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

build_ms() {
  best=0
  for try in 1 2; do
    t0=$(date +%s%N)
    (cd "$1" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o prog --quiet > prog.log 2>&1) || { echo 0; return; }
    t1=$(date +%s%N)
    t=$(( (t1 - t0) / 1000000 ))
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
gen_sigs 1500 s1500
gen_sigs 3000 s3000

ts=$(build_ms s1500)
tl=$(build_ms s3000)
if [ "$ts" -eq 0 ] || [ "$tl" -eq 0 ]; then
  echo "FAIL  type values, speed: a build failed (1500: $ts ms, 3000: $tl ms)"; tail -5 s1500/prog.log s3000/prog.log; failed=1
elif [ "$tl" -le $((ts * 3 + 1000)) ]; then
  echo "ok    type values, speed: 3000 functions build in $tl ms, 1500 in $ts ms"
else
  echo "FAIL  type values, speed: 3000 functions take $tl ms, over 3 times the $ts ms of 1500 plus 1000 ms"; failed=1
fi

out=$(timeout 60 s3000/prog 2>&1)
if [ "$out" = "3007" ]; then echo "ok    type values, result: the program of 3000 functions prints 3007"; else echo "FAIL  type values, result: the program printed '$out', not 3007"; failed=1; fi

ks=$(peak_kb s1500)
kl=$(peak_kb s3000)
if [ "$ks" -eq 0 ] || [ "$kl" -eq 0 ]; then
  echo "FAIL  type values, memory: a build failed ($ks KB, $kl KB)"; failed=1
elif [ "$kl" -le $((ks * 3 + 100000)) ]; then
  echo "ok    type values, memory: 3000 functions take $kl KB, 1500 take $ks KB"
else
  echo "FAIL  type values, memory: 3000 functions take $kl KB, over 3 times the $ks KB of 1500 plus 100 MB"; failed=1
fi

(cd s3000 && timeout 600 "$ridgunc" build main.ridgun -o prog_x --quiet --target x86_64-elf > bx.log 2>&1)
rx=$(timeout 60 s3000/prog_x 2>&1)
(cd s3000 && timeout 600 "$ridgunc" build main.ridgun -o prog.wasm --quiet --target wasm32 > bw.log 2>&1)
if [ "$rx" = "3007" ] && [ "$(head -c 4 s3000/prog.wasm 2> /dev/null | od -An -c | tr -d ' ')" = '\0asm' ]; then
  echo "ok    type values, targets: the pure x86-64 build prints 3007 too, and the wasm32 build is a module"
else
  echo "FAIL  type values, targets: the x86-64 build printed '$rx' (3007), or the wasm32 build is not a module"; tail -3 s3000/bx.log s3000/bw.log; failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the types of a program are read once"
exit "$failed"
