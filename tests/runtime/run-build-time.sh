#!/bin/sh
# @tests TS-COMP-013
# aspect: speed, result, neighbours, context, targets, memory, errors
# @tests TS-COMP-045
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
# ── A change in one function builds one part again (Vonkeep, item 5; 1.0.77) ──
# speed, result, context. A program of 6000 functions that main reaches through 120 others has
# more than 3 MB of IR: ridgunc writes
# it in parts, a function always in the same part, and the object of a part is kept by its
# hash. A text and a function have names made of their content and of their name, so a new
# text or a new function does not change the IR of the others (1.0.78). The objects of this
# test are in a folder of their own.
XDG_CACHE_HOME=$tmp/cache; export XDG_CACHE_HOME
gen2() {
  awk -v n="$1" -v k="$2" -v extra="${4:-}" 'BEGIN {
    print "fn :: base Int [Int] => Int"
    print "      base x xs =  x + (list len xs)"
    if (extra == "text") { print ""; print "fn :: note Int => String"; print "      note x =  \"a text that was not in the program before\"" }
    if (extra == "fn") { print ""; print "fn :: added Int => Int"; print "      added x =  x + 100" }
    for (i = 1; i <= n; i++) {
      print ""
      print "fn :: step" i " Int [Int] => Int"
      print "      step" i " x xs ="
      print "        | x > " i " => (base x xs) + " (i == 3000 ? k : 1)
      print "        | otherwise => (base (x + " (i % 7) ") ([x] :: xs)) + " (i == 3000 ? k : 1)
    }
    for (g = 0; g < n / 50; g++) {
      print ""
      print "fn :: group" g " Int Int => Int"
      print "      group" g " x acc ="
      line = "        acc"
      for (j = 1; j <= 50; j++) line = line " + (step" (g * 50 + j) " x [1, 2])"
      print line
    }
    print ""
    print "fn :: main => ()"
    print "      main ="
    print "        t0 = 0"
    for (g = 0; g < n / 50; g++) print "        t" (g + 1) " = group" g " 0 t" g
    if (extra == "text") print "        echo (t" (n / 50) " + (str len (note 1)))"
    else if (extra == "fn") print "        echo (added t" (n / 50) ")"
    else print "        echo t" (n / 50)
  }' > "$3"
}
llvm_ms() { sed -n 's/.*LLVM: opt, llc, link: \([0-9]*\) ms.*/\1/p' "$1" | head -1; }
# step i 0 [1, 2] is (i % 7) + 3 + 1, and the sum of i % 7 for 1 .. 6000 is 17998: 41998 in all
want1=41998
gen2 6000 1 parts.ridgun
timeout 900 "$ridgunc" build parts.ridgun -o parts1 --quiet --timings > b1.log 2>&1; cold=$(llvm_ms b1.log)
timeout 900 "$ridgunc" build parts.ridgun -o parts2 --quiet --timings > b2.log 2>&1; same=$(llvm_ms b2.log)
gen2 6000 5 parts.ridgun
timeout 900 "$ridgunc" build parts.ridgun -o parts3 --quiet --timings > b3.log 2>&1; one=$(llvm_ms b3.log)
r1=$(timeout 30 ./parts1 2>&1); r3=$(timeout 30 ./parts3 2>&1)
gen2 6000 5 parts.ridgun text
timeout 900 "$ridgunc" build parts.ridgun -o parts5 --quiet --timings > b5.log 2>&1; text=$(llvm_ms b5.log)
r5=$(timeout 30 ./parts5 2>&1)
gen2 6000 5 parts.ridgun fn
timeout 900 "$ridgunc" build parts.ridgun -o parts6 --quiet --timings > b6.log 2>&1; added=$(llvm_ms b6.log)
r6=$(timeout 30 ./parts6 2>&1)
gen2 6000 5 parts.ridgun
case "$cold$same$one$text$added" in ''|*[!0-9]*) cold=0; same=0; one=0; text=0; added=0 ;; esac
if [ "$r5" = "$((want1 + 4 + 41))" ] && [ "$r6" = "$((want1 + 4 + 100))" ] && [ "$cold" -gt 0 ] && [ $((text * 2)) -lt "$cold" ] && [ $((added * 2)) -lt "$cold" ]; then echo "ok    build in parts: a new text and a new function build few parts again ($text ms and $added ms of LLVM) and give $r5 and $r6"; else echo "FAIL  build in parts: with a new text LLVM took $text ms and the program gave '$r5'; with a new function $added ms and '$r6' (the first build: $cold ms)"; failed=1; fi
if [ "$r1" = "$want1" ] && [ "$r3" = "$((want1 + 4))" ] && cmp -s parts1 parts2; then echo "ok    build in parts: the program of 6000 functions gives $r1, and $r3 after the change of one function"; else echo "FAIL  build in parts: the programs gave '$r1' and '$r3' ($want1 and $((want1 + 4))), or two builds of the same text differ"; failed=1; fi
if [ "$cold" -gt 0 ] && [ $((same * 3)) -lt "$cold" ] && [ $((one * 2)) -lt "$cold" ]; then echo "ok    build in parts: LLVM takes $cold ms the first time, $same ms with nothing changed, $one ms after a change in one function"; else echo "FAIL  build in parts: LLVM took $cold ms the first time, $same ms with nothing changed, $one ms after a change in one function"; failed=1; fi

# targets: the pure x86-64 encoder and WebAssembly write one file; the same program gives the same number
timeout 600 "$ridgunc" build parts.ridgun -o parts_x --quiet --target x86_64-elf > bx.log 2>&1
rx=$(timeout 30 ./parts_x 2>&1)
timeout 600 "$ridgunc" build parts.ridgun -o parts.wasm --quiet --target wasm32 > bw.log 2>&1
if [ "$rx" = "$r3" ] && [ "$(head -c 4 parts.wasm | od -An -c | tr -d ' ')" = '\0asm' ]; then echo "ok    build in parts: the pure x86-64 build gives $rx too, and the wasm32 build is a module"; else echo "FAIL  build in parts: the x86-64 build gave '$rx' ($r3), or the wasm32 build is not a module"; failed=1; fi
# memory: the build of the program in parts stays inside 5 GB of address space (it takes 4.3 GB,
# and 1.6 GB of real memory, as the build in one file did)
( ulimit -v 5000000; timeout 900 "$ridgunc" build parts.ridgun -o parts4 --quiet --timings > b4.log 2>&1 ); rc4=$?
if [ "$rc4" -eq 0 ] && cmp -s parts3 parts4; then echo "ok    build in parts: the build runs inside 5 GB of address space and gives the same file"; else echo "FAIL  build in parts: with 5 GB the build ended with status $rc4, or its file differs"; tail -3 b4.log; failed=1; fi
# errors: a type error in one of the 6000 functions stops the build with the name of the function
sed 's/^        | x > 3000 => (base x xs) + 5$/        | x > 3000 => (base x xs) + "five"/' parts.ridgun > bad.ridgun
rm -f bad
timeout 600 "$ridgunc" build bad.ridgun -o bad --quiet > be.log 2>&1; rce=$?
if [ "$rce" -ne 0 ] && grep -q "step3000" be.log && [ ! -e bad ]; then echo "ok    build in parts: a type error in one function stops the build and names it"; else echo "FAIL  build in parts: the build with a type error ended with status $rce: $(head -c 200 be.log)"; failed=1; fi

# ── Unions of declared types (ADR-0039, FR-COMP-045; 1.1.46) ──
# speed, memory, result. n unions of two levels (`Pw = Pu | Pc | ChanErr`, `Pu = Pa | Pb`), each
# matched by one function, against the same functions over n sum types with the same constructors.
# The members, their constructors, their limits and the parameters that follow are made once, by
# maps (`typedef map`, `with members`): the check with unions takes at most 1.5 times (+300 ms) the
# check without them, and its peak memory at most 64 MB more. Measured 2026-12-11 with 800: 878 and
# 675 ms; with 1600: 2946 and 2984 ms (both grow faster than the size: FINDINGS A144).
gen_unions() {
  awk -v n="$1" -v plain="${3:-}" 'BEGIN {
    for (i = 0; i < n; i++) {
      if (plain == "") {
        print "type Pa" i " = Pa" i " Int"; print "type Pb" i " = Pb" i; print "type Pc" i " = Pc" i " String"
        print "type Pu" i " = Pa" i " | Pb" i; print "type Pw" i " = Pu" i " | Pc" i " | ChanErr"
      } else { print "type Pw" i " = Pa" i " Int | Pb" i " | Pc" i " String | Late" i }
      print ""; print "fn :: w" i " Pw" i " => Int"; print "      w" i " (Pa" i " k) =  k"; print "      w" i " Pb" i " =  1"
      print "      w" i " (Pc" i " s) =  str len s"
      if (plain == "") print "      w" i " Timeout =  0"; else print "      w" i " Late" i " =  0"
      print ""
    }
    print "fn :: main => ()"; print "      main ="; print "        t0 = 0"
    for (i = 0; i < n; i++) print "        t" (i + 1) " = t" i " + (w" i " (Pa" i " 1))"
    print "        echo t" n " (w0 Pb0) (w0 (Pc0 \"abc\"))"
  }' > "$2"
}
# check_ms <file> <out>: the best of two checks, in ms; 0 when the build fails
check_ms() {
  best=0
  for try in 1 2; do
    timeout 600 "$ridgunc" build "$1" -o "$2" --quiet --timings > check.log 2>&1 || { echo 0; return; }
    t=$(sed -n 's/.*typecheck and analysis: \([0-9]*\) ms.*/\1/p' check.log | head -1)
    case $t in ''|*[!0-9]*) echo 0; return ;; esac
    if [ "$best" -eq 0 ] || [ "$t" -lt "$best" ]; then best=$t; fi
  done
  echo "$best"
}
# peak_kb <file> <out>: the peak resident memory of the build and of every process it starts
descendants() { for c in $(pgrep -P "$1" 2> /dev/null); do echo "$c"; descendants "$c"; done; }
peak_kb() {
  timeout 600 "$ridgunc" build "$1" -o "$2" --quiet > /dev/null 2>&1 &
  pid=$!
  top=0
  while kill -0 "$pid" 2> /dev/null; do
    for p in $pid $(descendants "$pid"); do
      v=$(awk '/VmHWM/{print $2}' "/proc/$p/status" 2> /dev/null)
      case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    done
    sleep 0.02
  done
  wait "$pid"
  echo "$top"
}
gen_unions 800 unions.ridgun
gen_unions 800 sums.ridgun plain
tu=$(check_ms unions.ridgun unions)
tp=$(check_ms sums.ridgun sums)
if [ "$tu" -eq 0 ] || [ "$tp" -eq 0 ]; then
  echo "FAIL  unions: a build failed or printed no time (unions: $tu ms, sums: $tp ms)"; head -c 400 check.log; echo
  failed=1
elif [ "$tu" -le $((tp * 3 / 2 + 300)) ]; then
  echo "ok    unions: the check of 800 functions over unions takes $tu ms, over sum types $tp ms"
else
  echo "FAIL  unions: the check of 800 functions over unions takes $tu ms, over 1.5 times the $tp ms over sum types"
  failed=1
fi
mu=$(peak_kb unions.ridgun unions2)
mp=$(peak_kb sums.ridgun sums2)
if [ "$mu" -gt 0 ] && [ "$mp" -gt 0 ] && [ "$mu" -le $((mp + 65536)) ]; then
  echo "ok    unions: the build with unions peaks at $mu KB, without them at $mp KB"
else
  echo "FAIL  unions: the build with unions peaks at $mu KB, without them at $mp KB (at most 65536 KB more)"
  failed=1
fi
ou=$(timeout 30 ./unions 2>&1); op=$(timeout 30 ./sums 2>&1)
if [ "$ou" = "800 1 3" ] && [ "$op" = "800 1 3" ]; then
  echo "ok    unions: both programs print 800 1 3"
else
  echo "FAIL  unions: the programs printed '$ou' and '$op' (800 1 3)"
  failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the build time grows with the size of the program"
exit "$failed"
