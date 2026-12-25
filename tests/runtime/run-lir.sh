#!/bin/sh
# @tests TS-COMP-071
# aspect: result, errors, context, neighbours, speed, memory
# Stage 9, layout (back/lir, design 07 and 14 §4 to §6), through `ridgunc dump --stage 9`, which
# prints each function of L, then the pool, then the diagnostics of every stage up to 6 and the
# faults the verifiers of M and L find (every slot set before it is read on every path, every
# `Leave` and `Again` inside its label, every entry given the operands of its row):
#   result:     a value of a constructor is a block of its header (kind, parts, its number in the
#               program, ASSUMPTIONS A139), the address
#               of its name and its parts; a constructor with no part is a block of the pool; the
#               truth values are words; an Int outside 63 bits is a number of the pool; a choice on
#               the constructor of a block reads its place once and compares it, the last case with
#               no test; a sum and a product of two Ints are written in place with the test that
#               keeps them in 63 bits, else the entry of their row; a function that calls itself
#               last sets its parameters and starts its `repeat` again; a join is a block its jumps
#               leave; a function value is a block of its header, the address of the second entry of
#               its function and what it took from around it, and applying it calls that address;
#               the second entry reads what the value took and calls the function last; a row of
#               the registry that takes the rest of its operands takes them as one tuple, freed
#               after the call; the slots are shared by their live ranges (07), so the frame of a
#               function is far smaller than its variables;
#   errors:     a program stage 5 refuses is said once with status 1, and layout adds nothing;
#   context:    a word read before any test in a `repeat`, from a parameter the `repeat` does not
#               set, is read once before it (`read once`, 16 R14), and a part read under a test is
#               not; a call of itself leaves a parameter it passes unchanged as it is;
#   neighbours: every case of tests/cases that builds goes through stage 9 with no fault of M or L,
#               status 0;
#   speed, memory: a program of n functions, each a choice over a type of three constructors that
#               calls the next, n = 1 000, 2 000 and 4 000: the instructions and the peak of the
#               dump grow as n or n log n (FR-COMP-047 points 11 to 13).
# Not covered here: targets (L is the same for every target; stage 10 reads it); the run of what
# stage 9 gives (the back end of step 5 builds from it), so a slot shared by two values live at once
# would show only then: the verifier of L checks that a slot is set before it is read, not that it
# keeps its value.
# Run from the repository root:  sh tests/runtime/run-lir.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/lir.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    lir: $1"; }
bad() { echo "FAIL  lir: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"
. "$repo/tests/runtime/every-case.sh"

# dumped <file>: L and the diagnostics of a source, then its status.
dumped() { (ulimit -v 3000000; timeout 30 "$ridgunc" dump --stage 9 "$1" 2>&1; echo "rc=$?"); }

# shows <name> <file> <regex>...: status 0, no fault, and each pattern in the dump; a pattern that
# starts with ! must match no line.
shows() {
  name=$1; out=$(dumped "$2"); shift 2
  if ! printf '%s\n' "$out" | tail -1 | grep -qx 'rc=0' || printf '%s\n' "$out" | grep -q 'internal error'; then
    bad "$name: $(printf '%s\n' "$out" | grep -v '^fn ' | head -c 400)"; return
  fi
  for re in "$@"; do
    case $re in
      !*) if printf '%s\n' "$out" | grep -qE -- "${re#!}"; then bad "$name: a line matches '${re#!}'"; return; fi ;;
      *) printf '%s\n' "$out" | grep -qE -- "$re" || { bad "$name: no line matches '$re'"; return; } ;;
    esac
  done
  ok "$name"
}

cat > "$tmp/values.ridgun" <<'PYEND'
type Shape = Dot | Box Int Int

type Pair = Pair Int Int

fn :: area Shape => Int
      area s =  s ->
        | Dot => 0
        | Box w h => w * h

fn :: total [Shape] Int => Int
      total [] acc =  acc
      total (s:rest) acc =  total rest (acc + area s)

fn :: scaled Int Pair Int => Int
      scaled n p acc =
        | n == 0 => acc
        | otherwise => scaled (n - 1) p (acc + (first of p))

fn :: first of Pair => Int
      first of (Pair a _) =  a

fn :: main => ()
      main =
        echo "{total [Box 2 3, Dot, Box 1 4] 0} {scaled 3 (Pair 5 6) 0} {True} {4611686018427387904}"
PYEND
# The header of a constructor is 4 + (its parts << 8) + (its number in the program << 32) (common/repr,
# ASSUMPTIONS A139): Box, the second constructor of Shape, is numbered after Dot, which has no part
# and lies in the pool; Pair is the one constructor of its type. The numbers come from the program
# (the prelude's constructors come first), so the lines read the headers and check their arithmetic.
header_of() { sed 's/.*+ 0] := \([0-9]*\);.*/\1/'; }
vout=$(dumped "$tmp/values.ridgun")
hdot=$(printf '%s\n' "$vout" | sed -n 's/^pool[0-9]* = block \([0-9]*\) form pool[0-9]*$/\1/p' | head -1)
hbox=$(printf '%s\n' "$vout" | grep -oE 's[0-9]+ = rt block_new \[4\]; \[s[0-9]+ \+ 0\] := [0-9]+; \[s[0-9]+ \+ 8\] := &pool[0-9]+; \[s[0-9]+ \+ 16\] := 5; \[s[0-9]+ \+ 24\] := 7;' | head -1 | header_of)
hpair=$(printf '%s\n' "$vout" | grep -oE '\[s[0-9]+ \+ 0\] := [0-9]+; \[s[0-9]+ \+ 8\] := &pool[0-9]+; \[s[0-9]+ \+ 16\] := 11; \[s[0-9]+ \+ 24\] := 13;' | head -1 | header_of)
hdot=${hdot:-0}; hbox=${hbox:-0}; hpair=${hpair:-0}
dot=$((hdot >> 32)); box=$((hbox >> 32))
if [ $((hbox & 4294967295)) -eq 516 ] && [ $((hpair & 4294967295)) -eq 516 ] && [ $((hdot & 4294967295)) -eq 4 ] && [ "$dot" -gt 0 ] && [ "$box" -eq $((dot + 1)) ] && [ $((hpair >> 32)) -ne "$box" ] && [ $((hpair >> 32)) -ne "$dot" ]; then
  ok "a value of a constructor is a block of its header, the address of its name and its parts"
else
  bad "a value of a constructor is a block of its header, the address of its name and its parts: headers Dot $hdot, Box $hbox, Pair $hpair"
fi
shows "a constructor with no part is a block of the pool, a truth value a word, a big Int a number of the pool" "$tmp/values.ridgun" \
  '^pool[0-9]+ = block [0-9]+ form pool[0-9]+$' 's[0-9]+ = rt text_of_value \[6\]' \
  '^pool[0-9]+ = number 4611686018427387904$' 'rt text_of_value \[&pool[0-9]+\]'
# area is opened into total (design 06: a function in no cycle of the graph of calls), so the
# choice lies in total and reads the item the list gave, which it lets go.
shows "a choice on the constructor of a block reads its number once, the last case with no test" "$tmp/values.ridgun" \
  "block b1 \\(s[0-9]+ = fixed \\[s([0-9]+) \\+ 0\\]; s[0-9]+ = shr s[0-9]+ 32; if s[0-9]+ == $dot \\(rt value_dec \\[s\\1\\]; s[0-9]+ = 1; leave b1\\) else \\(s[0-9]+ = fixed tested \\[s\\1 \\+ 16\\]; s[0-9]+ = fixed tested \\[s\\1 \\+ 24\\];" \
  "!if s[0-9]+ == $box \\("
shows "a sum and a product of two Ints are one operation each that says when it does not fit, and the entry of the row stands aside" "$tmp/values.ridgun" \
  's[0-9]+ = sub s[0-9]+ 1; s[0-9]+ = add s1 s[0-9]+, or \(leave b[0-9]+\);.*; leave b[0-9]+\); aside \(s[0-9]+ = rt Int_Int_\+ \[s1 s[0-9]+\]\)\)' \
  's[0-9]+ = sar s[0-9]+ 1; s[0-9]+ = sub s[0-9]+ 1; s[0-9]+ = mul s[0-9]+ s[0-9]+, or \(leave b[0-9]+\); s[0-9]+ = add s[0-9]+ 1; leave b[0-9]+\); aside \(s[0-9]+ = rt Int_Int_\* \[s[0-9]+ s[0-9]+\]\)\)' \
  '!if s[0-9]+ < 0 \(s[0-9]+ = rt Int_Int'
shows "a function that calls itself last sets its parameters and starts again; a join is a block its jumps leave" "$tmp/values.ridgun" \
  '^fn total _ _ \(2 of [0-9]+, addresses p0( p[0-9]+)*\) = repeat b0 \(' 'aside \(s[0-9]+ = rt Int_Int_\+ \[s1 s[0-9]+\]\)\);.* (s0 = s[0-9]+; s1|s1 = s[0-9]+; s0) = s[0-9]+; again b0\)' 'leave b1'
# The frame of total is under half the values it sets, the line the first form of this check drew
# (22 values and temporaries, under 10 slots): the slots are shared by their live ranges.
tline=$(printf '%s\n' "$vout" | grep '^fn total _ _ ')
frame=$(printf '%s\n' "$tline" | sed -n 's/^fn total _ _ (2 of \([0-9]*\), addresses p0 .*/\1/p')
sets=$(printf '%s\n' "$tline" | grep -oE '(= |; |\()s[0-9]+ = ' | wc -l)
if [ -n "$frame" ] && [ $((frame * 2)) -lt "$sets" ] && printf '%s\n' "$vout" | grep -qE '^fn main \(0 of [0-9]+, '; then
  ok "the slots are shared by their live ranges, the parameters in their places"
else
  bad "the slots are shared by their live ranges, the parameters in their places: a frame of '$frame' for $sets values set"
fi
shows "a row that takes the rest of its operands takes one tuple, in a block of the frame" "$tmp/values.ridgun" \
  's0 = frame block 8;' '\[s0 \+ 0\] := 259; \[s0 \+ 8\] := s[0-9]+; s[0-9]+ = rt echo \[s0\]; rt value_dec \[s[0-9]+\]' \
  's[0-9]+ = s0; \[s[0-9]+ \+ 0\] := 1795;.*s[0-9]+ = rt text_join \[s[0-9]+\]; rt value_dec' '!^fn main .*rt block_free'

cat > "$tmp/through.ridgun" <<'PYEND'
fn :: through all [(Int => Int)] Int => Int
      through all [] x =  x
      through all (f:rest) x =  through all rest (f x)

fn :: main => ()
      main =
        k = 7
        fs = [(x => x + k), (x => x * 2)]
        echo (through all fs 1)
PYEND
# a function value: kind 6, one value taken, one parameter left: 6 + (1 << 8) + (1 << 32). It is
# applied where the list holds it; its second entry gives what it took a holder by the rule of every
# holder added (an `Int` only when it is a block, so a test of its low bit), which the function takes.
shows "a function value is a block of the address of its second entry and what it took; applying it calls that address" "$tmp/through.ridgun" \
  '\[s[0-9]+ \+ 0\] := 4294967558; \[s[0-9]+ \+ 8\] := &main/lambda[0-9]+/value; \[s[0-9]+ \+ 16\] := 15;' \
  's[0-9]+ = fixed \[s([0-9]+) \+ 8\]; s[0-9]+ = call at s[0-9]+ \[s\1 s1\]' \
  '^fn main/lambda[0-9]+/value \(2 of 4, addresses p0\) = s2 = fixed \[s0 \+ 16\]; s3 = and s2 1; if s3 == 0 \(aside \(rt number_inc \[s2\]\)\) else \(\); tail main/lambda[0-9]+ \[s2 s1\]$' \
  '^fn main/lambda[0-9]+/value \(2 of 2, addresses p0\) = tail main/lambda[0-9]+ \[s1\]$'

# context: read once.
cat > "$tmp/once.ridgun" <<'PYEND'
type Pair = Pair Int Int

type Shape = Dot | Box Int Int

fn :: first of Pair => Int
      first of (Pair a _) =  a

fn :: spun Int Pair Int => Int
      spun n p acc =
        a = first of p
        b = n * 2
        (n == 0) ->
          | True => acc
          | False => spun (n - 1) p (acc + a + b)

fn :: width Int Shape Int => Int
      width n s acc =  s ->
        | Dot => acc
        | Box w _ => (n == 0) ->
          | True => acc
          | False => width (n - 1) s (acc + w)

fn :: main => ()
      main =  echo "{spun 3 (Pair 5 6) 0} {width 3 (Box 2 1) 0}"
PYEND
# Dot is numbered just before Box, whose header main writes (4 + (2 << 8) + (its number << 32)).
hob=$(dumped "$tmp/once.ridgun" | grep -oE '\[s[0-9]+ \+ 0\] := [0-9]+; \[s[0-9]+ \+ 8\] := &pool[0-9]+; \[s[0-9]+ \+ 16\] := 5; \[s[0-9]+ \+ 24\] := 3;' | head -1 | header_of)
odot=$(( (${hob:-0} >> 32) - 1 ))
shows "a word read before any test of a repeat from a parameter it does not set is read once, one under a test is not" "$tmp/once.ridgun" \
  "^fn width _ _ _ \\(3 of [0-9]+, addresses p1\\) = s([0-9]+) = fixed \\[s1 \\+ 0\\]; repeat b0 \\(s[0-9]+ = shr s[0-9]+ 32; if s[0-9]+ == $odot \\(s[0-9]+ = and s0 1; if s[0-9]+ == 0 \\(aside \\(rt number_dec \\[s0\\]\\)\\) else \\(\\); return s2\\) else \\(s[0-9]+ = fixed tested \\[s1 \\+ 16\\];" \
  'aside \(s[0-9]+ = rt Int_Int_\+ \[s2 s[0-9]+\]\)\);.* (s0 = s[0-9]+; s2|s2 = s[0-9]+; s0) = s[0-9]+; again b0' '!s1 = s[0-9]+; (s[02] = s[0-9]+; )*again b0'

# errors: a program stage 5 refuses.
printf 'fn :: main => ()\n      main =  echo (1 + "a")\n' > "$tmp/e.ridgun"
out=$(dumped "$tmp/e.ridgun")
n=$(printf '%s\n' "$out" | grep -c 'error at')
if [ "$n" -eq 1 ] && printf '%s\n' "$out" | tail -1 | grep -qx 'rc=1' && ! printf '%s\n' "$out" | grep -q 'internal error'; then ok "a program stage 5 refuses is said once, status 1"; else bad "refused program: $n diagnostics, $(printf '%s\n' "$out" | tail -1); $(printf '%s\n' "$out" | grep 'error' | head -c 400)"; fi

# neighbours: every case that builds.
every_case 3000000 9 '^fn \|^pool' builds
if [ -z "$faults" ]; then ok "the $n cases that build go through stage 9 with no fault"; else bad "cases with a fault in stage 9:$faults"; fi

# speed and memory
choices_of() {
  awk -v n="$1" 'BEGIN { printf "type Tri = One Int | Two Int Int | Three\n\n"; for (i = 0; i < n; i++) { printf "fn :: f%d Tri => Int\n      f%d (One a) =  a + %d\n      f%d (Two a b) =  a + b\n      f%d Three =  f%d (One %d)\n\n", i, i, i, i, i, (i + 1) % n, i } printf "fn :: main => ()\n      main =  echo (f0 Three)\n" }'
}
choices_of 1000 > "$tmp/many.ridgun"
out=$(dumped "$tmp/many.ridgun")
if printf '%s\n' "$out" | tail -1 | grep -qx 'rc=0' && ! printf '%s\n' "$out" | grep -q 'internal error'; then ok "choices_of 1 000: L with no fault"; else bad "choices_of 1 000: $(printf '%s\n' "$out" | grep -v '^fn \|^pool' | head -c 300)"; fi
each() { choices_of "$1" > "$tmp/each.ridgun"; exec $under "$ridgunc" dump --stage 9 "$tmp/each.ridgun"; }
if grows "instructions each" 1000 2000000000; then ok "choices_of instructions: $grown"; else bad "choices_of speed, in instructions: $grown"; fi
if grows "peak_kb each" 1000 4096 4; then ok "choices_of peak in KB: $grown"; else bad "choices_of memory, in KB: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    the layout of stage 9"
exit $failed
