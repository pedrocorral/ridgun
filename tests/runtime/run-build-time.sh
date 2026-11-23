#!/bin/sh
# aspect: speed, result, neighbours
# The time of a build grows with the size of the program, not with its square.
# A program of N small functions, with one `idem ::` and one `arch ::` function among them,
# is built for N = 1500 and N = 3000. The phase "lower to native code" of the second takes at
# most 3 times the first (twice the work, with room for noise), and the program prints the
# right numbers.
# Why: from 1.0.47 to 1.0.66 the compiler looked for the marker of each function in the whole
# list of functions, three times a build (`idem names`, `cpu operation names`): the square of
# the number of functions. A test program of Vonkeep spent 11 s in this phase, 2.5 s without.
# Run from the repository root:  sh tests/runtime/run-build-time.sh
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/buildtime.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1

# gen <n> <file>: f1 .. fn, each calls the one before; main calls the last, the idem and the arch
gen() {
  awk -v n="$1" 'BEGIN {
    print "idem :: table => [Int]"
    print "        table =  [1, 2, 3]"
    print ""
    print "arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]"
    print "        twice a        =  a_i + a_i"
    print "        twice a on x64 =  a_i shl 1"
    print ""
    print "fn :: step0 Int => Int"
    print "      step0 x =  x"
    for (i = 1; i <= n; i++) {
      print ""
      print "fn :: step" i " Int => Int"
      print "      step" i " x =  (step" (i - 1) " x) + 1"
    }
    print ""
    print "fn :: main => ()"
    print "      main ="
    print "        echo (step" n " 0) (list len table) (list len table)"
    print "        echo (twice (Tensor[U32 * 4] with 21))"
  }' > "$2"
}

# lower_ms <file> <out>: the best of two builds, in ms; 0 when the build fails
lower_ms() {
  best=0
  for try in 1 2; do
    timeout 600 "$ridgunc" build "$1" -o "$2" --quiet --timings > build.log 2>&1 || { echo 0; return; }
    t=$(sed -n 's/.*lower to native code: \([0-9]*\) ms.*/\1/p' build.log | head -1)
    case $t in ''|*[!0-9]*) echo 0; return ;; esac
    if [ "$best" -eq 0 ] || [ "$t" -lt "$best" ]; then best=$t; fi
  done
  echo "$best"
}

failed=0
gen 1500 small.ridgun
gen 3000 large.ridgun
ts=$(lower_ms small.ridgun small)
tl=$(lower_ms large.ridgun large)
if [ "$ts" -eq 0 ] || [ "$tl" -eq 0 ]; then
  echo "FAIL  build time: a build failed or printed no time (1500: $ts ms, 3000: $tl ms)"; head -c 400 build.log; echo
  exit 1
fi
if [ "$tl" -le $((ts * 3 + 300)) ]; then
  echo "ok    build time: lowering 3000 functions takes $tl ms, 1500 functions $ts ms"
else
  echo "FAIL  build time: lowering 3000 functions takes $tl ms, over 3 times the $ts ms of 1500 functions"
  failed=1
fi
out=$(timeout 30 ./large 2>&1)
want="3000 3 3
Tensor(shape=[4], data=[42, 42, 42, 42])"
if [ "$out" = "$want" ]; then
  echo "ok    build time: the program of 3000 functions, with its idem and its arch function, prints the right numbers"
else
  echo "FAIL  build time: the program printed '$out'"
  failed=1
fi
cd /
[ "$failed" -eq 0 ] && echo "the build time grows with the size of the program"
exit "$failed"
