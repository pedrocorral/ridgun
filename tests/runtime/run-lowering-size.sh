#!/bin/sh
# @seconds 1500
# @tests TS-COMP-013, TS-COMP-047
# aspect: speed, result, memory, neighbours, targets
# The time to lower a program grows with its size, not with its square, for three shapes that
# tests/runtime/run-build-time.sh does not have:
#   - one function with a long block: N and 2N statements, each binds a name from the one before;
#   - many record fields: N and 2N fields, four to a record, every name different;
#   - one function with a block of 800 and 1600 calls, each binding a name, all added at the end.
#   - one `::` chain of N and 2N parts, and one call nested N and 2N deep, each giving its list to
#     the next: the moves of OPT-023 walk each once;
#   - guards nested N and 2N deep, each with a branch that adds 200 mentions (LLVM spends minutes
#     on one function of 60 000 operations): the count of a guard is the
#     sum of its branches, each mention counted once (FR-COMP-047 point 11).
# Beside them, a value a guard gives to a name in a block, with a list each branch gives to `::`
# and the block reads after the guard: no branch takes the list, and the program prints the sum
# for each of its three branches.
# For each shape the build of n, 2n and 4n grows as n or n log n (tests/runtime/growth.sh: the
# second step under 2.4 times the first), in the instructions of the compiler from one n and in its
# peak resident memory from another, larger; the program of 2n prints the right value, and the
# compiler stays under 1 GB of peak resident memory in the build of 1600 calls.
# Why: at every statement of a block the compiler walked all the statements that were left to
# find the names still in use, and it searched the table of fields from its start for every
# field: both the square of the size (docs/compiler/FINDINGS.md, B9 and B14). The block of calls:
# up to 1.1.50 the lowering asked the locals and the names in scope of a function by walking
# their lists (FINDINGS A144, ADR-0018 note of 1.1.51): 1600 calls took 3.2 times the 800, a
# bound of 3 times plus 300 ms did not see it.
# And one large function on the way of LLVM: what the compiler spends on it, and the bytes of the IR it hands over, grow by the same rule.
# What `opt` and `llc` then spend, each run by itself, is LLVM's, which the compiler does not shape a function to suit (FR-COMP-047
# point 11): it is held to what it is today, so that code of ours that costs them more is seen. Why they are asked at all: the
# count of the compiler says nothing of what its code costs to those who read it, and a test written so that one value stood in
# a condition for each sum made `opt` take the square of them (FINDINGS E804).
# What is counted elsewhere here is the compiler alone (ASSUMPTIONS A36), in the build with LLVM, the one a program
# gets by default, where the phase "lower to native code" writes its IR: its instructions (the
# counter of tests/runtime/counted.py follows the threads of the compiler and none of the programs
# it starts) and its peak (the one it gives with --timings).
# Every shape is measured for each back end of growth.sh (`back_ends`): the build for the pure
# x86-64 encoder fails until step 5a (ASSUMPTIONS A9), each line with its name (FINDINGS E121).
# The rule of growth found two more (1.1.68.51): a call nested n deep spent n × n instructions in
# the phase "parse", where each `(` walked its group to its end for a `=>` (FINDINGS E79, 1.1.68.52);
# and the peak of the compiler for a chain of n `::` grew as n × n, the lowering of a tail position
# giving each part a new list of what is after it (FINDINGS E78, 1.1.68.54).
# Run from the repository root:  sh tests/runtime/run-lowering-size.sh
set -u
ulimit -v 6000000
repo=$PWD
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

# gen_chain <n> <file>: build makes xs :: [k + 0] :: ... :: [k + n - 1]; main prints its length
gen_chain() {
  awk -v n="$1" 'BEGIN {
    print "fn :: build Int => [Int]"
    print "      build k ="
    print "        xs = [k]"
    line = "        xs"
    for (i = 0; i < n; i++) line = line " :: [k + " i "]"
    print line
    print ""
    print "fn :: main => ()"
    print "      main =  echo (list len (build 1))"
  }' > "$2"
}

# gen_nest <n> <file>: grow (grow (... (grow xs))) n deep, each adding one item; main prints the length
gen_nest() {
  awk -v n="$1" 'BEGIN {
    print "fn :: grow [Int] => [Int]"
    print "      grow xs =  xs :: [1]"
    print ""
    print "fn :: build Int => [Int]"
    print "      build k ="
    print "        xs = [k]"
    line = "xs"
    for (i = 0; i < n; i++) line = "grow (" line ")"
    print "        " line
    print ""
    print "fn :: main => ()"
    print "      main =  echo (list len (build 1))"
  }' > "$2"
}

# gen_guards <n> <file>: g is n guards nested, the guard of depth i with the branch `x > i` and
# an `otherwise` that adds i and 200 mentions of x; main prints g 1
gen_guards() {
  awk -v n="$1" 'BEGIN {
    items = "x"
    for (j = 1; j < 200; j++) items = items " + x"
    print "fn :: g Int => Int"
    print "      g x ="
    for (i = 0; i < n; i++) printf "%" (8 + 2 * i) "s| x > %d =>\n", "", i
    printf "%" (8 + 2 * n) "sx\n", ""
    for (i = n - 1; i >= 0; i--) printf "%" (8 + 2 * i) "s| otherwise => %d + %s\n", "", i, items
    print ""
    print "fn :: main => ()"
    print "      main =  echo (g 1)"
  }' > "$2"
}

# gen_calls <n> <file>: total is one block of n statements s<i> = g <i>, then their sum
gen_calls() {
  awk -v n="$1" 'BEGIN {
    print "fn :: g Int => Int"
    print "      g x =  x + 1"
    print ""
    print "fn :: total => Int"
    print "      total ="
    for (i = 1; i <= n; i++) print "        s" i " = g " i
    line = "        0"
    for (i = 1; i <= n; i++) line = line " + s" i
    print line
    print ""
    print "fn :: main => ()"
    print "      main =  echo total"
  }' > "$2"
}

. "$repo/tests/runtime/growth.sh"

# The build of the shape `$gen` at a size, under the counter that `under`
# names (growth.sh).
each() { [ -f "$tmp/$gen$1.ridgun" ] || "$gen" "$1" "$tmp/$gen$1.ridgun"; cd "$tmp" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" build "$gen$1.ridgun" -o "$gen$1-$target.x" --quiet --target "$target"; }

failed=0

# shape <name> <generator> <n> <what the program of 2n prints>
shape() {
  name=$1; gen=$2; n=$3; m=$4; want=$5
  for target in $back_ends; do
    if grows "instructions each" "$n" 500000000; then echo "ok    lowering size, $name, $target, instructions: $grown"; else echo "FAIL  lowering size, $name, $target, instructions: $grown"; failed=1; fi
    if grows "self_kb each" "$m" 4096 4; then echo "ok    lowering size, $name, $target, peak in KB: $grown"; else echo "FAIL  lowering size, $name, $target, peak in KB: $grown"; failed=1; fi
  done
  out=$(cd "$tmp" && timeout 30 "./$gen$((n * 2))-x86_64-linux.x" 2>&1)
  if [ "$out" = "$want" ]; then
    echo "ok    lowering size, $name: the program of $((n * 2)) prints the right value"
  else
    echo "FAIL  lowering size, $name: the program printed '$(printf %s "$out")', not '$want'"
    failed=1
  fi
}

# gen_apart <n> <file>: g is n guards nested, each branch 200 sums over eight values in an order of its own, so that nothing LLVM
# finds twice is there because the program says it twice.
gen_apart() {
  awk -v n="$1" 'function row(  s, j) {
    s = ""
    for (j = 0; j < 200; j++) { r = (r * 69069 + 12345) % 2147483648; s = s (j ? " + " : "") "v" int(r / 65536) % 8 }
    return s
  }
  BEGIN {
    r = 7
    print "fn :: g Int Int Int Int Int Int Int Int => Int"
    print "      g v0 v1 v2 v3 v4 v5 v6 v7 ="
    for (i = 0; i < n; i++) printf "%" (8 + 2 * i) "s| v0 > %d =>\n", "", i
    printf "%" (8 + 2 * n) "sv0\n", ""
    for (i = n - 1; i >= 0; i--) printf "%" (8 + 2 * i) "s| otherwise => %d + %s\n", "", i, row()
    print ""
    print "fn :: main => ()"
    print "      main =  echo (g 1 2 3 4 5 6 7 8)"
  }' > "$2"
}

# gen_added <n> <file>: g adds its one value n times, each sum bound to a name
gen_added() {
  awk -v n="$1" 'BEGIN {
    print "fn :: g Int => Int"
    print "      g x ="
    print "        a0 = x"
    for (i = 1; i <= n; i++) print "        a" i " = a" (i - 1) " + x"
    print "        a" n
    print ""
    print "fn :: main => ()"
    print "      main =  echo (g (str to int \"3\"))"
  }' > "$2"
}

# What the build tells `opt` and `llc` beside the files: the words each is called with that start with `-`, but `-o`. A tool of
# that name, found before the real one, writes them down and calls it; so the check has no copy of them to grow old.
mkdir -p "$tmp/told"
for tool in opt llc; do
  real=$(command -v "$tool") || continue
  printf '#!/bin/sh\nfor w; do case $w in -o) ;; -*) echo "$w" ;; esac; done > "%s"\nexec "%s" "$@"\n' "$tmp/told/$tool.words" "$real" > "$tmp/told/$tool"
  chmod +x "$tmp/told/$tool"
done

# The part of the IR of a size that holds its function: the longest of those the build keeps, one after the other in one file.
ir_of() {
  [ -f "$tmp/$gen$1.ridgun" ] || "$gen" "$1" "$tmp/$gen$1.ridgun"
  (cd "$tmp" && PATH="$tmp/told:$PATH" RIDGUN_NO_CACHE=1 RIDGUN_KEEP_IR="$tmp/ir$1.kept" python3 -I "$growth_tools/counted.py" "$tmp/own$1" "$ridgunc" build "$gen$1.ridgun" -o "ir$1.x" --quiet) > /dev/null 2>&1 || return 1
  mkdir -p "$tmp/ir$1" && awk -v d="$tmp/ir$1" '/^target datalayout/ { n++ } { print > (d "/" (n + 0) ".ll") }' "$tmp/ir$1.kept"
  mv "$(ls -S "$tmp/ir$1"/*.ll | head -1)" "$tmp/ir$1.ll" && rm -rf "$tmp/ir$1" "$tmp/ir$1.kept"
}

# `opt` as the build runs it, on that part, under the counter that `under` names; what it gives stays for `llc`.
reads() { [ -f "$tmp/ir$1.ll" ] || ir_of "$1" || exit 1; exec $under opt $(cat "$tmp/told/opt.words") "$tmp/ir$1.ll" -o "$tmp/ir$1.bc"; }

# `llc` as the build runs it, on what `opt` gave.
writes() { [ -f "$tmp/ir$1.bc" ] || (under=; reads "$1") || exit 1; exec $under llc $(cat "$tmp/told/llc.words") "$tmp/ir$1.bc" -o "$tmp/ir$1.o"; }

# The instructions of the compiler in the build that gave that IR, and the bytes of the IR.
spends() { [ -f "$tmp/ir$1.ll" ] || ir_of "$1" || { echo "no-build"; return; }; [ -s "$tmp/own$1" ] && head -1 "$tmp/own$1" || echo "no-counter"; }
hands() { [ -f "$tmp/ir$1.ll" ] || ir_of "$1" || { echo "no-build"; return; }; wc -c < "$tmp/ir$1.ll"; }

# for_llvm <name> <generator> <n>: what the compiler spends on the code of n, 2n and 4n, and the bytes it hands to LLVM.
for_llvm() {
  name=$1; gen=$2
  rm -f "$tmp"/ir*.ll "$tmp"/ir*.bc "$tmp"/own*
  if grows spends "$3" 500000000; then echo "ok    lowering size, $name, the compiler alone, instructions: $grown"; else echo "FAIL  lowering size, $name, the compiler alone, instructions: $grown"; failed=1; fi
  if grows hands "$3" 100000; then echo "ok    lowering size, $name, handed to LLVM, bytes: $grown"; else echo "FAIL  lowering size, $name, handed to LLVM, bytes: $grown"; failed=1; fi
}

# held_today <opt or llc> <n>=<instructions>...: what the tool spends on the code `for_llvm` was given last is at most a twentieth more than
# what was measured. The numbers are of one version of LLVM (`counts_of`): with another there is nothing to hold it to, and that is said and
# fails, until they are measured again.
counts_of=19.1.7
held_today() {
  tool=$1; shift
  here=$($tool --version | sed -n 's/.*LLVM version \([0-9.]*\).*/\1/p')
  if [ "$here" != "$counts_of" ]; then echo "FAIL  lowering size, $name, $tool: no counts for this version of LLVM (${here:-not told}; those kept are of $counts_of)"; failed=1; return; fi
  case $tool in opt) run=reads ;; *) run=writes ;; esac
  for pair; do
    n=${pair%=*}; was=${pair#*=}; got=$(instructions $run "$n")
    said="lowering size, $name, $tool of LLVM $here, instructions: $got at $n, $was before"
    if awk -v got="$got" -v was="$was" 'BEGIN { exit !(got ~ /^[0-9]+$/ && got + 0 <= 1.05 * was) }'; then echo "ok    $said"; else echo "FAIL  $said: over by more than a twentieth"; failed=1; fi
  done
}

# beside <file> <shape and its arguments>: the shape in a process of its own, what it says in the
# file. Three run at a time: what is counted is the instructions and the memory of one compiler, which
# the ones beside it do not change.
beside() { lane=$1; shift; (shape "$@"; exit "$failed") > "$tmp/$lane.said" 2>&1 & }

# said <file>...: what each lane said, in the order given; a lane with no word is a failure.
said() {
  for lane in "$@"; do
    cat "$tmp/$lane.said"
    if [ ! -s "$tmp/$lane.said" ] || grep -q "^FAIL" "$tmp/$lane.said"; then failed=1; fi
  done
}

beside block "statements of a block" gen_block 1000 8000 2000
# 12 000 and 24 000 fields. Up to 1.0.68 the second took 6.2 s against 1.6 s: the string pool
# and the binds of the type checker copied their list for each name (docs/compiler/FINDINGS.md
# B26).
beside fields "record fields" gen_fields 12000 12000 3
beside calls "calls of a block" gen_calls 800 6400 1282400
wait
said block fields calls

# The peak resident memory of the compiler in the build of the block of 1600 calls.
calls_build() { cd "$tmp" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" build gen_calls1600.ridgun -o large3 --quiet; }
top=$(self_kb calls_build 1600)
case $top in ''|*[!0-9]*) top=0 ;; esac
if [ "$top" -gt 0 ] && [ "$top" -le 1048576 ]; then
  echo "ok    lowering size, calls of a block: the build of 1600 peaks at $top KB (at most 1048576)"
else
  echo "FAIL  lowering size, calls of a block: the build of 1600 peaks at $top KB (at most 1048576)"
  failed=1
fi

# In 1.1.68.32 and 1.1.68.33 the moves counted the arguments of a call again for every call around
# it: a call nested 4000 deep lowered in 2205 ms against 602 ms for 2000 (66 and 58 ms with
# 1.1.68.31), which a bound of 3 times plus 300 ms let pass at 1000 and 2000 (FINDINGS B38).
beside chain "a chain of ::" gen_chain 2000 2000 4001
beside nest "a call nested deep" gen_nest 2000 2000 4001
# Up to 1.1.68.84 the count of a guard was its whole text, taken again at every guard around it:
# a body of guards nested d deep cost d times its size (FINDINGS E119).
beside guards "guards nested deep" gen_guards 20 30 201
wait
said chain nest guards
# What LLVM spends was measured on 1.1.68.180. `llc` takes about 1 489 817 n + 118.9 n * n on the first shape, measured to 32 000 (FINDINGS E846).
for_llvm "one value added n times" gen_added 2000
held_today opt 2000=2987839504 4000=5955772074 8000=11898929721
held_today llc 2000=3461181561 4000=7859940167 8000=19525629723
for_llvm "guards nested deep, each branch its own" gen_apart 30
held_today opt 30=10493527502 60=21735747314 120=46429117836
held_today llc 30=14706018459 60=34241533130 120=72890669580

cat > "$tmp/branches.ridgun" <<'SHEND'
fn :: g [Int] Int => Int
      g xs x =
        n =
          | x > 0 => list len (xs :: [x])
          | otherwise =>
            | x > 0 - 5 => list len (xs :: [x, x])
            | otherwise => list len (xs :: [x, x, x])
        n + (list len xs)

fn :: main => ()
      main =
        echo (g [1, 2] 3)
        echo (g [1, 2] 0)
        echo (g [1, 2] (0 - 9))
SHEND
out=$(cd "$tmp" && RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build branches.ridgun -o branches.x --quiet 2>&1 && timeout 30 ./branches.x 2>&1)
if [ "$out" = "$(printf '5\n6\n7')" ]; then
  echo "ok    lowering size, a list read in every branch of a guard and after it: 5, 6 and 7"
else
  echo "FAIL  lowering size, a list read in every branch of a guard and after it: '$(printf %s "$out")', not 5, 6 and 7"
  failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the lowering time grows with the size of the block, with the number of fields, with the calls of a block, with the depth of a chain and with the depth of guards"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
