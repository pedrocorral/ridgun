#!/bin/sh
# @tests TS-COMP-031
# aspect: result, neighbours, errors
# A function that does one loop on its tensors and calls itself with one less in its counter
# runs as that loop done that many times (FR-COMP-031 point 6). This checks that the step is
# really taken, which no case does: a function that is not taken runs one loop for each call
# and gives the same values. (So up to 1.0.86 the step written with writes in place was never
# taken, and nothing said so but a time measured by another team: ADR-0020, "As built
# (1.0.87)".)
# How: the LLVM back end writes a loop that runs several times with a block `rhead:` round
# its element loop, and no other loop has one. The text of the IR is kept
# (`RIDGUN_KEEP_IR=<file>`) and its `rhead:` blocks are counted against the number of
# functions of the program that must be taken. The back end writes each loop once for each
# level of the processor it serves, so the count is compared between programs, not with a
# fixed number:
#   1. a program with one step with new names        -> some blocks (n1 > 0)
#   2. the same step written with writes in place    -> as many as 1
#   3. both steps in one program                     -> twice as many
#   4. steps that do not fit (the counter is read; the tensors change places in the call;
#      a written tensor is read by index)            -> none
# Run from the repository root:  sh tests/runtime/run-repeated-steps.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/repeated.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
fail=0

names='fn :: step new Tensor[U32 * n] Tensor[U32 * n] Int => Tensor[U32 * n] Tensor[U32 * n]
      step new a b k
        | k <= 0 = (a, b)
        | otherwise =
          a1 = a_i + b_i
          b1 = (b_i xor a1_i) rotl 7
          step new a1 b1 (k - 1)
'
place='fn :: step place Tensor[U32 * n] Tensor[U32 * n] Int => ()
      step place a b k
        | k <= 0 = ()
        | otherwise =
          a_i = a_i + b_i
          b_i = (b_i xor a_i) rotl 7
          step place a b (k - 1)
'
unfit='fn :: counted Tensor[U32 * n] Int => ()
      counted a k
        | k <= 0 = ()
        | otherwise =
          a_i = a_i + k
          counted a (k - 1)

fn :: swapped Tensor[U32 * n] Tensor[U32 * n] Int => ()
      swapped a b k
        | k <= 0 = ()
        | otherwise =
          a_i = a_i + b_i
          swapped b a (k - 1)

fn :: by index Tensor[U32 * n] Tensor[U32 * n] Tensor[U32 * n] Int => ()
      by index a b p k
        | k <= 0 = ()
        | otherwise =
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
use_unfit='        counted a 3
        swapped a b 4
        by index a b p 2
        echo a_(0) b_(3)
'

# blocks <name>: builds <name>.ridgun, prints the number of `rhead:` blocks of its IR
blocks() {
  rm -f "$1.ll"
  if ! RIDGUN_NO_CACHE=1 RIDGUN_ONE_FILE=1 RIDGUN_KEEP_IR="$tmp/$1.ll" timeout 120 "$ridgunc" build "$1.ridgun" -o "$1" > "$1.build.log" 2>&1 || [ ! -f "$1.ll" ]; then
    echo "-1"; return
  fi
  grep -c '^rhead:' "$1.ll"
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
# the functions as written, one call for each time. `counted`: a = 3 + 3 + 2 + 1 = 9.
# `swapped`, four times: a 14, b 19, a 33, b 52. `by index`, twice (p is 1): a 85, b 53;
# a 138, b 54.
if [ "$out4" = "138 54" ]; then echo "ok    repeated steps: the steps that do not fit give the elements of the functions as written ($out4)"; else echo "FAIL  repeated steps: the steps that do not fit give '$out4', expected '138 54'"; fail=1; fi

if [ "$n1" -gt 0 ]; then echo "ok    repeated steps: a step with new names is taken ($n1 blocks)"; else echo "FAIL  repeated steps: a step with new names is not taken ($n1 blocks)"; fail=1; fi
if [ "$n2" -eq "$n1" ] && [ "$n2" -gt 0 ]; then echo "ok    repeated steps: the step written in place is taken ($n2 blocks)"; else echo "FAIL  repeated steps: the step written in place has $n2 blocks, the one with new names $n1"; fail=1; fi
if [ "$n3" -eq $((n1 + n2)) ]; then echo "ok    repeated steps: both in one program are taken ($n3 blocks)"; else echo "FAIL  repeated steps: both in one program have $n3 blocks, expected $((n1 + n2))"; fail=1; fi
if [ "$n4" -eq 0 ]; then echo "ok    repeated steps: a step that reads its counter, one that gives its tensors in other places and one that reads a written tensor by index are not taken"; else echo "FAIL  repeated steps: steps that do not fit have $n4 blocks, expected 0"; fail=1; fi

if [ "$fail" -eq 0 ]; then echo "every step that must repeat is taken, and no other"; fi
exit $fail
