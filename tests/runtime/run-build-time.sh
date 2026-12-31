#!/bin/sh
# @seconds 1500
# @tests TS-COMP-013
# aspect: speed, result, neighbours, context, targets, memory, errors
# @tests TS-COMP-045
# The cost of a build grows with the size of the program, not with its square.
# A program of N small functions, with one `idem ::` and one `arch ::` function among them, is
# built with LLVM at N = 1500, 3000 and 6000: the instructions and the peak resident memory of the
# compiler alone (the counter of tests/runtime/counted.py follows the threads of the compiler and
# none of the programs it starts, as LLVM; the peak is the one the
# compiler gives with --timings) grow by two steps, the second under 2.4 times the first
# (tests/runtime/growth.sh, ASSUMPTIONS A35, A36). The program of 3000 prints the right numbers.
# The same for each back end of growth.sh (`back_ends`): the build for the pure x86-64 encoder
# fails until step 5a, each line with its name (FINDINGS E121): its tables of labels are lists and
# its code a list of Int (ASSUMPTIONS A9); its build of 1500, 3000 and 4500 functions gave steps of
# 1.17 in instructions, `lookup label offset` alone growing 3.95 times from 1500 to 3000, and its
# peak climbs by the stairs of that list (growth.sh).
# Why: from 1.0.47 to 1.0.66 the compiler looked for the marker of each function in the whole
# list of functions, three times a build (`idem names`, `cpu operation names`): the square of
# the number of functions. A test program of Vonkeep spent 11 s in this phase, 2.5 s without.
# Run from the repository root:  sh tests/runtime/run-build-time.sh
set -u
ulimit -v 6000000
repo=$PWD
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

. "$repo/tests/runtime/growth.sh"

# The build of the program of $1 functions, under the counter `under` names (growth.sh).
each() { [ -f "$tmp/g$1.ridgun" ] || gen "$1" "$tmp/g$1.ridgun"; cd "$tmp" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" build "g$1.ridgun" -o "g$1-$target" --quiet --target "$target"; }

failed=0
for target in $back_ends; do
  if grows "instructions each" 1500 500000000; then echo "ok    build time, $target, instructions: $grown"; else echo "FAIL  build time, $target, instructions: $grown"; failed=1; fi
  if grows "self_kb each" 1500 4096 4; then echo "ok    build time, $target, peak in KB: $grown"; else echo "FAIL  build time, $target, peak in KB: $grown"; failed=1; fi
done
out=$(timeout 30 ./g3000-x86_64-linux 2>&1)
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
# The phase the cache of objects saves: opt and llc of every part (the driver prints the link apart).
llvm_ms() { sed -n 's/.*LLVM: opt and llc: \([0-9]*\) ms.*/\1/p' "$1" | head -1; }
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
for ms in "$cold" "$same" "$one" "$text" "$added"; do
  case "$ms" in ''|*[!0-9]*) echo "FAIL  build in parts: a build with --timings printed no line 'LLVM: opt and llc: N ms' (logs b1, b2, b3, b5, b6 in $tmp)"; failed=1; cold=0; same=0; one=0; text=0; added=0; break ;; esac
done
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
if [ "$rc4" -eq 0 ] && cmp -s parts3 parts4; then echo "ok    build in parts: the build runs inside 5 GB of address space and gives the same file"; else echo "FAIL  build in parts: with 5 GB the build ended with status $rc4, or its file differs"; cat b4.log; failed=1; fi
# errors: a type error in one of the 6000 functions stops the build with the name of the function
sed 's/^        | x > 3000 => (base x xs) + 5$/        | x > 3000 => (base x xs) + "five"/' parts.ridgun > bad.ridgun
rm -f bad
timeout 600 "$ridgunc" build bad.ridgun -o bad --quiet > be.log 2>&1; rce=$?
if [ "$rce" -ne 0 ] && grep -q "step3000" be.log && [ ! -e bad ]; then echo "ok    build in parts: a type error in one function stops the build and names it"; else echo "FAIL  build in parts: the build with a type error ended with status $rce: $(cat be.log)"; failed=1; fi

# ── Unions of declared types (ADR-0039, FR-COMP-045; 1.1.46) ──
# speed, memory, result. n unions of two levels (`Pw = Pu | Pc | ReplyErr`, `Pu = Pa | Pb`), each
# matched by one function, against the same functions over n sum types with the same constructors.
# The members, their constructors, their limits and the parameters that follow are made once, by
# maps (`typedef map`, `with members`). `ridgunc check` of the unions grows by the rule of
# growth.sh in instructions (400, 800, 1200) and in peak memory (800, 1600, 2400); at 800 it runs
# at most 1.5 times the instructions of the check of the sum types, and its peak is at most 64 MB
# over theirs (the bound of 1.1.46, for 800). Why the growth: up to 1.1.50 both grew faster than the size (FINDINGS A144: 675
# and 2 984 ms for 800 and 1600 sum types).
gen_unions() {
  awk -v n="$1" -v plain="${3:-}" 'BEGIN {
    for (i = 0; i < n; i++) {
      if (plain == "") {
        print "type Pa" i " = Pa" i " Int"; print "type Pb" i " = Pb" i; print "type Pc" i " = Pc" i " String"
        print "type Pu" i " = Pa" i " | Pb" i; print "type Pw" i " = Pu" i " | Pc" i " | ReplyErr"
      } else { print "type Pw" i " = Pa" i " Int | Pb" i " | Pc" i " String | Late" i " | Gone" i }
      print ""; print "fn :: w" i " Pw" i " => Int"; print "      w" i " (Pa" i " k) =  k"; print "      w" i " Pb" i " =  1"
      print "      w" i " (Pc" i " s) =  str len s"
      if (plain == "") { print "      w" i " Timeout =  0"; print "      w" i " Stopped =  0" } else { print "      w" i " Late" i " =  0"; print "      w" i " Gone" i " =  0" }
      print ""
    }
    print "fn :: main => ()"; print "      main ="; print "        t0 = 0"
    for (i = 0; i < n; i++) print "        t" (i + 1) " = t" i " + (w" i " (Pa" i " 1))"
    print "        echo t" n " (w0 Pb0) (w0 (Pc0 \"abc\"))"
  }' > "$2"
}
# The check of the program of $1 unions, and of $1 sum types, under the counter `under` names.
unions_each() { [ -f "$tmp/u$1.ridgun" ] || gen_unions "$1" "$tmp/u$1.ridgun"; cd "$tmp" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check "u$1.ridgun"; }
sums_each() { [ -f "$tmp/s$1.ridgun" ] || gen_unions "$1" "$tmp/s$1.ridgun" plain; cd "$tmp" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check "s$1.ridgun"; }
if grows "instructions unions_each" 400 500000000; then echo "ok    unions, instructions: $grown"; else echo "FAIL  unions, instructions: $grown"; failed=1; fi
if grows "peak_kb unions_each" 800 4096 4; then echo "ok    unions, peak in KB: $grown"; else echo "FAIL  unions, peak in KB: $grown"; failed=1; fi
iu=$(instructions unions_each 800); is=$(instructions sums_each 800)
case "$iu$is" in
  ''|*[!0-9]*) echo "FAIL  unions: a check gave no count ($iu and $is)"; failed=1 ;;
  *) if [ $((iu * 2)) -le $((is * 3)) ]; then echo "ok    unions: the check of 800 functions over unions runs $iu instructions, over sum types $is"; else echo "FAIL  unions: the check of 800 functions over unions runs $iu instructions, over 1.5 times the $is over sum types"; failed=1; fi ;;
esac
mu=$(peak_kb unions_each 800); mp=$(peak_kb sums_each 800)
case "$mu$mp" in
  ''|*[!0-9]*) echo "FAIL  unions: a check gave no peak ($mu and $mp)"; failed=1 ;;
  *) if [ "$mu" -le $((mp + 65536)) ]; then echo "ok    unions: the check of 800 unions peaks at $mu KB, of 800 sum types at $mp KB"; else echo "FAIL  unions: the check of 800 unions peaks at $mu KB, of 800 sum types at $mp KB (at most 65536 KB more)"; failed=1; fi ;;
esac
cd "$tmp" || exit 1
RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build u800.ridgun -o unions --quiet > ub.log 2>&1
RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build s800.ridgun -o sums --quiet > sb.log 2>&1
ou=$(timeout 30 ./unions 2>&1); op=$(timeout 30 ./sums 2>&1)
if [ "$ou" = "800 1 3" ] && [ "$op" = "800 1 3" ]; then
  echo "ok    unions: both programs print 800 1 3"
else
  echo "FAIL  unions: the programs printed '$ou' and '$op' (800 1 3)"
  failed=1
fi

# ── Names of one word given the values of names of another (FINDINGS E645) ──
# speed, memory, result. A function of n lines `r7_a = glue key nonce aad b7_a`: whether each line
# writes a tensor at a letter or a name of two words is told by the types, and the build asks it once
# for each line. `ridgunc check` grows by the rule of growth.sh. Why: up to 1.1.68.169 each line held the
# questions of those before it, and six lines took 3.4 GB where five took 60 MB.
gen_names() {
  awk -v n="$1" 'BEGIN {
    print "fn :: glue String String String String => String"; print "      glue a b c d =  a + b + c + d"; print ""
    print "fn :: main => ()"; print "      main ="; print "        key = \"k\""; print "        nonce = \"n\""; print "        aad = \"a\""
    for (i = 1; i <= n; i++) print "        b" i "_a = \"{key}" i "\""
    for (i = 1; i <= n; i++) print "        r" i "_a = glue key nonce aad b" i "_a"
    print "        echo \"{r1_a} {r" n "_a}\""
  }' > "$2"
}
names_each() { [ -f "$tmp/n$1.ridgun" ] || gen_names "$1" "$tmp/n$1.ridgun"; cd "$tmp" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check "n$1.ridgun"; }
if grows "instructions names_each" 600 100000000; then echo "ok    names of one word, instructions: $grown"; else echo "FAIL  names of one word, instructions: $grown"; failed=1; fi
if grows "peak_kb names_each" 600 4096 4; then echo "ok    names of one word, peak in KB: $grown"; else echo "FAIL  names of one word, peak in KB: $grown"; failed=1; fi
cd "$tmp" || exit 1
gen_names 60 n60.ridgun
RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build n60.ridgun -o names60 --quiet > nb.log 2>&1
on=$(timeout 30 ./names60 2>&1)
if [ "$on" = "knak1 knak60" ]; then echo "ok    names of one word: the program of 60 lines prints $on"; else echo "FAIL  names of one word: the program of 60 lines printed '$on' (knak1 knak60): $(cat nb.log)"; failed=1; fi

cd /
[ "$failed" -eq 0 ] && echo "the build time grows with the size of the program"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
