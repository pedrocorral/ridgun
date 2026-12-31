#!/bin/sh
# @tests TS-COMP-031, TS-COMP-036, TS-COMP-047
# aspect: result, neighbours, errors, context
# A function that does one loop on its tensors and calls itself with one less in its counter
# runs as that loop done that many times (FR-COMP-031 point 6). This checks that the step is
# really taken, which no case does: a function that is not taken runs one loop for each call
# and gives the same values. (So up to 1.0.86 the step written with writes in place was never
# taken, and nothing said so but a time measured by another team: ADR-0020, "As built
# (1.0.87)".)
# How: the text of the IR is kept (`RIDGUN_KEEP_IR=<file>`) and `round-loops.py` counts its loops
# that run a loop over elements each time round and reserve no block on the way round (the round
# of a step that is taken: no call opened anew, no block made, no holder asked). The count is
# compared between programs, not with a fixed number:
#   1. a program with one step with new names        -> some blocks (n1 > 0)
#   2. the same step written with writes in place    -> as many as 1
#   3. both steps in one program                     -> twice as many
#   4. steps that FR-COMP-036 lists as not taken (the tensors change places, a written tensor
#      read by index, a stop that reads the state, a clock as a number of the loop) -> as many as
#      `ridgunc steps` says are taken. FR-COMP-036 is the floor; the rule is FR-COMP-047 point 14:
#      a round is taken when it pays nothing beyond its work, however its stop is written (16 R12).
#      For them the build and `ridgunc steps` must agree, and the cases hold their values.
#   5. each way of writing of FR-COMP-036, alone     -> some for those that must be taken
#   6. a step whose one expression reads 40 tensors of two element types, and one of 300 statements -> taken, or as many as
#      `ridgunc steps` says with its reason (FR-COMP-047 AC-11), with the values of the functions as written
# Run from the repository root:  sh tests/runtime/run-repeated-steps.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/repeated.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
fail=0

names='fn :: step new Tensor[U32 * n] Tensor[U32 * n] Int => Tensor[U32 * n] Tensor[U32 * n]
      step new a b k =
        | k <= 0 => (a, b)
        | otherwise =>
          a1 = a_i + b_i
          b1 = (b_i xor a1_i) rotl 7
          step new a1 b1 (k - 1)
'
place='fn :: step place Tensor[U32 * n] Tensor[U32 * n] Int => ()
      step place a b k =
        | k <= 0 => ()
        | otherwise =>
          a_i = a_i + b_i
          b_i = (b_i xor a_i) rotl 7
          step place a b (k - 1)
'
unfit='fn :: swapped Tensor[U32 * n] Tensor[U32 * n] Int => ()
      swapped a b k =
        | k <= 0 => ()
        | otherwise =>
          a_i = a_i + b_i
          swapped b a (k - 1)

fn :: by index Tensor[U32 * n] Tensor[U32 * n] Tensor[U32 * n] Int => ()
      by index a b p k =
        | k <= 0 => ()
        | otherwise =>
          a_i = a_i + b_(p_i)
          b_i = b_i + 1
          by index a b p (k - 1)
'
head='fn :: main => ()
      main =
        a = Tensor[U32 * 4] with 3
        b = Tensor[U32 * 4] with 5
        p = Tensor[U32 * 4] with 1
'
use_names='        x, y = step new a b 3
        echo x_(0) y_(3)
'
use_place='        step place a b 3
        echo a_(0) b_(3)
'
use_unfit='        swapped a b 4
        by index a b p 2
        echo a_(0) b_(3)
'

# told_taken <name>: the number of functions of <name>.ridgun `ridgunc steps` says are taken
told_taken() { timeout 120 "$ridgunc" steps "$1.ridgun" 2>&1 | grep -c ': taken$'; }

# blocks <name>: builds <name>.ridgun, prints the number of rounds taken in its IR
blocks() {
  rm -f "$1.ll"
  if ! RIDGUN_NO_CACHE=1 RIDGUN_KEEP_IR="$tmp/$1.ll" timeout 120 "$ridgunc" build "$1.ridgun" -o "$1" > "$1.build.log" 2>&1 || [ ! -f "$1.ll" ]; then
    echo "-1"; return
  fi
  python3 -I "$repo/tests/runtime/round-loops.py" "$tmp/$1.ll" "$repo/src/main/ridgun/lib/back/runtime/entries.ridgun"
}

printf '%s\n%s%s' "$names" "$head" "$use_names" > one.ridgun
printf '%s\n%s%s' "$place" "$head" "$use_place" > two.ridgun
printf '%s\n%s\n%s%s%s' "$names" "$place" "$head" "$use_names" "$use_place" > both.ridgun
printf '%s\n%s%s' "$unfit" "$head" "$use_unfit" > none.ridgun
n1=$(blocks one); n2=$(blocks two); n3=$(blocks both); n4=$(blocks none)

for f in one two both none; do
  if [ ! -x "$f" ]; then echo "FAIL  repeated steps: $f.ridgun does not build"; sed 's/^/      /' "$f.build.log"; fail=1; fi
done
[ "$fail" -eq 0 ] || exit 1

out1=$(timeout 20 ./one); out2=$(timeout 20 ./two); out3=$(timeout 20 ./both | tr '\n' ' '); out4=$(timeout 20 ./none)
if [ "$out1" = "$out2" ] && [ -n "$out1" ]; then echo "ok    repeated steps: the two forms give the same elements ($out1)"; else echo "FAIL  repeated steps: new names give '$out1', in place '$out2'"; fail=1; fi
# the functions as written, one call for each time. `swapped`, four times: a 8, b 13, a 21,
# b 34. `by index`, twice (p is 1): a 55, b 35; a 90, b 36.
if [ "$out4" = "90 36" ]; then echo "ok    repeated steps: the steps that do not fit give the elements of the functions as written ($out4)"; else echo "FAIL  repeated steps: the steps that do not fit give '$out4', expected '90 36'"; fail=1; fi

if [ "$n1" -gt 0 ]; then echo "ok    repeated steps: a step with new names is taken ($n1 blocks)"; else echo "FAIL  repeated steps: a step with new names is not taken ($n1 blocks)"; fail=1; fi
if [ "$n2" -eq "$n1" ] && [ "$n2" -gt 0 ]; then echo "ok    repeated steps: the step written in place is taken ($n2 blocks)"; else echo "FAIL  repeated steps: the step written in place has $n2 blocks, the one with new names $n1"; fail=1; fi
if [ "$n3" -eq $((n1 + n2)) ]; then echo "ok    repeated steps: both in one program are taken ($n3 blocks)"; else echo "FAIL  repeated steps: both in one program have $n3 blocks, expected $((n1 + n2))"; fail=1; fi
t4=$(told_taken none)
if [ "$n4" -eq "$t4" ]; then echo "ok    repeated steps: a step that gives its tensors in other places and one that reads a written tensor by index: $n4 taken, as \`ridgunc steps\` says"; else echo "FAIL  repeated steps: steps that do not fit have $n4 rounds taken, \`ridgunc steps\` says $t4"; fail=1; fi

# FR-COMP-036: each way of writing a step, alone in a program. The functions are those of
# tests/cases/tensors/steps_that_repeat_by_what_they_are.ridgun (one text for the values and
# for this check): `n1` to `n7`, `p1` to `p4` and `x5` must be taken; `x1` to `x12` are taken as
# `ridgunc steps` says (point 4 above).
case_file=$OLDPWD/tests/cases/tensors/steps_that_repeat_by_what_they_are.ridgun
form() { # form <function> <1: must be taken, a: as `ridgunc steps` says> <statement that calls it>
  awk -v f="$1" 'BEGIN { RS = ""; ORS = "\n\n" } $0 ~ ("fn :: " f " ") { print }' "$case_file" > "f_$1.ridgun"
  printf 'fn :: mk Int => Tensor[U32 * 5]\n      mk v =  Tensor[U32 * 5] with v\n\nfn :: main => ()\n      main =\n        p = Tensor[U32 * 5] with 1\n        %s\n        echo p_(0)\n' "$3" >> "f_$1.ridgun"
  n=$(blocks "f_$1")
  if [ "$n" -lt 0 ]; then echo "FAIL  repeated steps: the form $1 does not build"; sed 's/^/      /' "f_$1.build.log"; fail=1
  elif [ "$n" -gt 0 ]; then taken="$taken $1"
  elif [ "$2" = a ]; then left="$left $1"
  else echo "FAIL  repeated steps: the form $1 is not taken (0 blocks)"; fail=1
  fi
}
taken=""; left=""
form n1 1 "x, y = n1 3 (mk 3) (mk 5)"
form n2 1 "x, y = n2 (mk 3) (mk 5) 3"
form n3 1 "x = n3 (mk 3) (mk 5) 0 3"
form n4 1 "x = n4 (mk 3) (mk 5) 3"
form n5 1 "x, y = n5 (mk 3) (mk 5) 3"
form n6 1 "x, y = n6 (mk 3) (mk 5) 1 2 3"
form n7 1 "x = n7 (mk 3) (mk 5) 1 3"
form p1 1 "p1 3 (mk 3) (mk 5)"
form p2 1 "p2 (mk 3) (mk 5) 3"
form p3 1 "x = p3 (mk 3) (mk 5) 0 3"
form p4 1 "x = p4 (mk 3) (mk 5) 3"
form x1 a "x, y = x1 (mk 3) (mk 5) 3"
form x2 a "x = x2 (mk 3) p 3"
form x3 a "x = x3 (mk 3) 2 3"
form x4 a "x = x4 (mk 3) (mk 5) 3"
form x5 1 "x = x5 (mk 3) (mk 5) 3 3"
form x6 a "x6 (mk 3) (mk 5) p 3"
form x7 a "x = x7 (mk 3) (mk 5) 3"
form x8 a "x = x8 (mk 3) 1 5"
form x9 a "x9 p p 9"
form x10 a "x10 p p (mk 3) 9"
form x11 a "x = x11 (mk 3) 3"
form x12 a "x = x12 (mk 3) (mk 5) 3"
# the first way of writing (the counter last, `k <= 0`) with a call as a number of the loop:
# taken up to 1.0.89, where the call ran once for all the times
printf 'fn :: stamp Tensor[U32 * n] Int => Tensor[U32 * n]\n      stamp a k =\n        | k <= 0 => a\n        | otherwise =>\n          b = a_i + (sys time ns)\n          stamp b (k - 1)\n\nfn :: main => ()\n      main =\n        x = stamp (Tensor[U32 * 5] with 1) 3\n        echo "done"\n' > stamp.ridgun
ns=$(blocks stamp)
ts=$(told_taken stamp)
if [ "$ns" -eq "$ts" ]; then echo "ok    repeated steps: a step that reads a clock as a number of its loop: $ns taken, as \`ridgunc steps\` says"; else echo "FAIL  repeated steps: a step that reads a clock as a number of its loop has $ns rounds taken, \`ridgunc steps\` says $ts"; fail=1; fi
# FR-COMP-036 AC-14 to AC-16: several stops, the step under its own condition, `==` with a
# step that is not one (functions of steps_with_several_stops_or_their_own_condition.ridgun).
case_file=$OLDPWD/tests/cases/tensors/steps_with_several_stops_or_their_own_condition.ridgun
form t1 1 "x = t1 (mk 3) (mk 5) 3 9"
form t2 1 "x = t2 (mk 3) (mk 5) 3"
form t3 1 "t3 (mk 3) (mk 5) 0 3"
form t4 1 "x = t4 (mk 3) (mk 5) 4 9"
form t5 1 "x = t5 (mk 3) (mk 5) 0 3 9"
form t6 1 "x = t6 (mk 3) (mk 5) 3 9"
form t7 1 "x = t7 (mk 3) (mk 5) 3 2"
form t8 1 "x = t8 (mk 3) (mk 5) 3 0 9223372036854775807"
# FR-COMP-036 AC-20: a step in place that reads a table by index (the question whether the
# table is apart from the tensors written is asked when the step is entered).
case_file=$OLDPWD/tests/cases/tensors/step_in_place_reads_a_table_by_index.ridgun
form h1 1 "h1 (mk 3) (mk 7) p 3"
form h2 1 "x = h2 (mk 3) (mk 5) (mk 1) (mk 2) p 3"
# ADR-0035: every written application keeps the place where it is written (`EAt`), the call of the
# function itself and the result of its stop included. The build and `ridgunc steps` find the step
# in the function without those places (FINDINGS A88: in ddc4767 the build took every step and
# `ridgunc steps` said "not taken" for each). The stop gives a call of another function.
printf 'fn :: pair of Tensor[U32 * n] Tensor[U32 * n] => Tensor[U32 * n] Tensor[U32 * n]\n      pair of a b =  (a, b)\n\nfn :: w1 Tensor[U32 * n] Tensor[U32 * n] Int => Tensor[U32 * n] Tensor[U32 * n]\n      w1 a b k =\n        | k == 0 => pair of a b\n        | otherwise =>\n          a1 = a_i + b_i\n          b1 = (b_i xor a1_i) rotl 7\n          w1 a1 b1 (k - 1)\n\nfn :: mk Int => Tensor[U32 * 5]\n      mk v =  Tensor[U32 * 5] with v\n\nfn :: main => ()\n      main =\n        x, y = w1 (mk 3) (mk 5) 3\n        echo x_(0) y_(0)\n' > written.ridgun
nw=$(blocks written)
told_w=$(timeout 120 "$ridgunc" steps written.ridgun 2>&1 | grep '^w1:')
if [ "$nw" -gt 0 ] && [ "$told_w" = "w1: taken" ]; then echo "ok    repeated steps: a step whose stop gives a call of another function is taken ($nw blocks), and \`ridgunc steps\` says so"; else echo "FAIL  repeated steps: a step whose stop gives a call of another function: $nw blocks, \`ridgunc steps\` says '$told_w'"; [ "$nw" -lt 0 ] && sed 's/^/      /' written.build.log; fail=1; fi
# FR-COMP-047 AC-11, no number ends it: an expression over 40 tensors, 20 of U8, 19 and the one it makes again of U32, and a step of 300 statements in place
awk 'BEGIN {
  printf "fn :: wide"; for (i = 1; i <= 20; i++) printf " Tensor[U8 * n]"; for (i = 1; i <= 20; i++) printf " Tensor[U32 * n]"; printf " Int => Tensor[U32 * n]\n      wide"
  for (i = 1; i <= 20; i++) printf " b%d", i; for (i = 1; i <= 19; i++) printf " w%d", i; printf " a k =\n        | k <= 0 => a\n        | otherwise =>\n          a1 = a_i"
  for (i = 1; i <= 20; i++) printf " + (b%d_i as U32)", i; for (i = 1; i <= 19; i++) printf " + w%d_i", i; printf "\n          wide"
  for (i = 1; i <= 20; i++) printf " b%d", i; for (i = 1; i <= 19; i++) printf " w%d", i; printf " a1 (k - 1)\n\nfn :: main => ()\n      main =\n        b = Tensor[U8 * 5] with 1\n        w = Tensor[U32 * 5] with 2\n        x = wide"
  for (i = 1; i <= 20; i++) printf " b"; for (i = 1; i <= 19; i++) printf " w"; printf " (Tensor[U32 * 5] with 7) 3\n        echo x_(0) x_(4)\n" }' > wide.ridgun
awk 'BEGIN {
  printf "fn :: long Tensor[U32 * n] Tensor[U32 * n] Int => ()\n      long a b k =\n        | k <= 0 => ()\n        | otherwise =>\n"
  for (i = 1; i <= 150; i++) printf "          a_i = a_i + b_i\n          b_i = b_i xor a_i\n"
  printf "          long a b (k - 1)\n\nfn :: main => ()\n      main =\n        a = Tensor[U32 * 5] with 3\n        b = Tensor[U32 * 5] with 5\n        long a b 2\n        echo a_(0) b_(4)\n" }' > long.ridgun
a=3; b=5; i=0; while [ "$i" -lt 300 ]; do a=$(((a + b) & 4294967295)); b=$((b ^ a)); i=$((i + 1)); done
# three rounds of 20 ones and 19 twos over 7
for f in wide long; do
  case $f in wide) want="181 181"; what="an expression that reads 40 tensors of two types" ;; *) want="$a $b"; what="a step of 300 statements" ;; esac
  n=$(blocks $f)
  if [ "$n" -lt 0 ]; then echo "FAIL  repeated steps: $what does not build"; sed 's/^/      /' "$f.build.log"; fail=1; continue; fi
  got=$(timeout 20 "./$f"); said=$(timeout 120 "$ridgunc" steps $f.ridgun 2>&1 | grep "^$f:")
  [ "$got" = "$want" ] || { echo "FAIL  repeated steps: $what gives '$got', and the function as written '$want'"; fail=1; }
  case $n,$said in
    [1-9]*,"$f: taken") echo "ok    repeated steps: $what is one loop, repeated ($n blocks)" ;;
    0,"$f: not taken: "?*) echo "ok    repeated steps: $what is not taken, and \`ridgunc steps\` says why: $said" ;;
    *) echo "FAIL  repeated steps: $what has $n blocks and \`ridgunc steps\` says '$said'"; fail=1 ;;
  esac
done
[ -z "$taken" ] || echo "ok    repeated steps: taken, each way of writing alone:$taken"
[ -z "$left" ] || echo "ok    repeated steps: not taken (the telling below says why):$left"

# Telling (FR-COMP-036 point 8): `ridgunc steps` says, for each function, what the builds
# above showed: "taken" for those with a loop that runs several times, "not taken" and a
# reason for the others. One code decides and tells; this holds that it stays so.
for cf in steps_that_repeat_by_what_they_are steps_with_several_stops_or_their_own_condition step_in_place_reads_a_table_by_index; do
  timeout 120 "$ridgunc" steps "$OLDPWD/tests/cases/tensors/$cf.ridgun" > "told_$cf.txt" 2>&1
done
cat told_*.txt > told.txt
for f in $taken; do
  if ! grep -q "^$f: taken$" told.txt; then echo "FAIL  repeated steps: \`ridgunc steps\` does not say that $f is taken: $(grep "^$f:" told.txt)"; fail=1; fi
done
for f in $left; do
  if ! grep -q "^$f: not taken: ." told.txt; then echo "FAIL  repeated steps: \`ridgunc steps\` does not say why $f is not taken: $(grep "^$f:" told.txt)"; fail=1; fi
done
if [ "$fail" -eq 0 ]; then echo "ok    repeated steps: \`ridgunc steps\` says the same for each of the$(echo "$taken $left" | wc -w) functions"; fi

if [ "$fail" -eq 0 ]; then echo "every step that must repeat is taken, and the build and \`ridgunc steps\` agree on the others"; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $fail
