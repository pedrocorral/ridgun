#!/bin/sh
# @tests TS-COMP-013
# aspect: speed, result
# The time to lower a program grows with its size, not with its square, for two shapes that
# tests/runtime/run-build-time.sh does not have:
#   - one function with a long block: N and 2N statements, each binds a name from the one before;
#   - many record fields: N and 2N fields, four to a record, every name different.
# For each shape the phase "lower to native code" of the second program takes at most 3 times
# the first (twice the work, with room for noise), and the program prints the right value.
# Why: at every statement of a block the compiler walked all the statements that were left to
# find the names still in use, and it searched the table of fields from its start for every
# field: both the square of the size (docs/compiler/FINDINGS.md, B9 and B14).
# Run from the repository root:  sh tests/runtime/run-lowering-size.sh
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/loweringsize.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1

# gen_block <n> <file>: main is one block of n statements; a<i> is a<i-1> + 1
gen_block() {
  awk -v n="$1" 'BEGIN {
    print "fn :: main => ()"
    print "      main ="
    print "        a0 = 0"
    for (i = 1; i <= n; i++) print "        a" i " = a" (i - 1) " + 1"
    print "        echo a" n
  }' > "$2"
}

# gen_fields <n> <file>: n / 4 records of four fields; main reads one field of the last record
gen_fields() {
  awk -v n="$1" 'BEGIN {
    t = int(n / 4)
    for (i = 1; i <= t; i++) {
      print "type Rec" i " = r" i "_a: Int, r" i "_b: Int, r" i "_c: Int, r" i "_d: Int"
      print ""
    }
    print "fn :: main => ()"
    print "      main ="
    print "        echo (r" t "_c (Rec" t " 1 2 3 4))"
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

# shape <name> <generator> <n> <what the large program prints>
shape() {
  name=$1; gen=$2; n=$3; want=$4
  "$gen" "$n" small.ridgun
  "$gen" $((n * 2)) large.ridgun
  ts=$(lower_ms small.ridgun small)
  tl=$(lower_ms large.ridgun large)
  if [ "$ts" -eq 0 ] || [ "$tl" -eq 0 ]; then
    echo "FAIL  lowering size, $name: a build failed or printed no time ($n: $ts ms, $((n * 2)): $tl ms)"; head -c 400 build.log; echo
    failed=1
    return
  fi
  if [ "$tl" -le $((ts * 3 + 300)) ]; then
    echo "ok    lowering size, $name: lowering $((n * 2)) takes $tl ms, $n takes $ts ms"
  else
    echo "FAIL  lowering size, $name: lowering $((n * 2)) takes $tl ms, over 3 times the $ts ms of $n"
    failed=1
  fi
  out=$(timeout 30 ./large 2>&1)
  if [ "$out" = "$want" ]; then
    echo "ok    lowering size, $name: the program of $((n * 2)) prints the right value"
  else
    echo "FAIL  lowering size, $name: the program printed '$(printf %s "$out" | head -c 200)', not '$want'"
    failed=1
  fi
}

shape "statements of a block" gen_block 1000 2000
# 12 000 and 24 000 fields. Up to 1.0.68 the second took 6.2 s against 1.6 s: the string pool
# and the binds of the type checker copied their list for each name (docs/compiler/FINDINGS.md
# B26).
shape "record fields" gen_fields 12000 3

cd /
[ "$failed" -eq 0 ] && echo "the lowering time grows with the size of the block and with the number of fields"
exit "$failed"
