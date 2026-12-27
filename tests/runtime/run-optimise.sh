#!/bin/sh
# @seconds 3600
# @tests TS-COMP-070
# aspect: result, errors, context, neighbours, speed, memory
# Stage 8, the optimiser of M (middle/opt, design 06, 13 and 16), through `ridgunc dump --stage 8`,
# which prints each function of M as stage 8 gives it, then the diagnostics of every stage up to 6
# and the faults the verifiers of M find: the form of M, and the holders of every value on every
# path (each holder given away or let go once, no value read after it was let go):
#   result:     a small call is opened and the identities of M follow it (a choice on a value built
#               in view is its arm, a part of it the atom it was built with); a function given a
#               function value built in view gets one copy for it, with what the value took from
#               around it as parameters and its applications direct calls; a call whose value is
#               given back at once is the last act; a function that calls itself last and makes a
#               counted state anew is an entry and a round; a value at its last use gives its block
#               to the value of its size made next, and its parts with it (`unpack`, `block`); the
#               build marks `sole` what it knows has one holder; each function that calls itself
#               has a line of what a round pays (`round costs`);
#   errors:     a program stage 5 refuses is said once with status 1, and stage 8 adds nothing;
#   context:    a function that hands itself a new function value gets no copy for it (R7 ends);
#               a function of words alone gets no round; a value kept after a call gets one more
#               holder before it, and the function called asks at run time where its round knows;
#               a function reached only through a function value asks too;
#   context:    the compiler itself: the values an operation changes while a second holder stands and nothing reads
#               them again (`copied unread`, FINDINGS E800), each copied whole at each turn: at most as many as
#               the line below says, which may only go down; and no copy of a function made after its rows were read as
#               groups, a round of which is no loop (16 R18), in the compiler or in any case; nor a copy that would have taken the items
#               of a list refused for where the handle of a range goes (16 R15);
#   neighbours: every case of tests/cases that builds goes through stage 8 with no fault of either
#               verifier, status 0;
#   speed, memory: a program of n functions, each a choice over a type of three constructors that
#               calls the next, n = 1 000, 2 000 and 4 000: the instructions and the peak of the
#               dump grow as n or n log n (FR-COMP-047 points 11 to 13).
# Not covered here: targets (M is the same for every target; stage 9 and the back end read them);
# the run of what stage 8 gives (the back end of step 5 builds from it).
# Run from the repository root:  sh tests/runtime/run-optimise.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/optimise.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    optimise: $1"; }
bad() { echo "FAIL  optimise: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"
. "$repo/tests/runtime/every-case.sh"

# dumped <file>: M as stage 8 gives it and the diagnostics of a source, then its status.
dumped() { (ulimit -v 3000000; timeout 30 "$ridgunc" dump --stage 8 "$1" 2>&1; echo "rc=$?"); }

. "$repo/tests/runtime/shown.sh"

# gone <name> <file> <regex>...: each pattern matches a line of M as stage 7 gives it, the input of
# the optimiser, and no line of M as stage 8 gives it: what a lacks says is gone was there, in the
# same spelling, so a dump written another way fails here instead of passing.
gone() {
  name=$1; file=$2; shift 2
  before=$( (ulimit -v 3000000; timeout 30 "$ridgunc" dump --stage 7 "$file" 2>&1; echo "rc=$?") )
  after=$(dumped "$file")
  if ! printf '%s\n' "$before" | tail -1 | grep -qx 'rc=0' || ! printf '%s\n' "$after" | tail -1 | grep -qx 'rc=0'; then
    bad "$name: $(printf '%s\n' "$before$after" | grep -v '^fn ')"; return
  fi
  for re in "$@"; do
    printf '%s\n' "$before" | grep -qE -- "$re" || { bad "$name: no line of stage 7 matches '$re'"; nearest "$before" "$re"; echo "      the whole text:"; whole "$before"; return; }
    if hit=$(printf '%s\n' "$after" | grep -E -- "$re"); then bad "$name: a line of stage 8 matches '$re':"; whole "$hit"; return; fi
  done
  ok "$name"
}

cat > "$tmp/open.ridgun" <<'PYEND'
type Shape = Circle Real | Square Real | Dot

type Cell = Cell Int Int

fn :: cells [Cell] Int => [Cell]
      cells xs n =
        | n == 0 => xs
        | otherwise => cells ([Cell n n] :: xs) (n - 1)

fn :: area Shape => Real
      area (Circle r) =  r * r * 3.0
      area (Square s) =  s * s
      area Dot =  0.0

fn :: grown [Int] Int => [Int]
      grown xs n =
        | n == 0 => xs
        | otherwise => grown ([n] :: xs) (n - 1)

fn :: twice String => String
      twice s =  s + s

fn :: firsts [String] => [String]
      firsts [] =  []
      firsts (x:rest) =  [x] :: (firsts rest)

fn :: count down Int Int => Int
      count down 0 acc =  acc
      count down n acc =  count down (n - 1) (acc + n)

fn :: main => ()
      main =
        xs = grown [] 5
        echo (area (Square 2.0)) (list len xs)
        echo (twice "ab")
        echo (firsts ["a", "b"])
        echo (count down 10 0)
        echo (list len (cells [] 5))
PYEND
shows "a small call is opened, and the choice and the part of a value built in view are known" "$tmp/open.ridgun" \
  '^fn main \(\) unit = .*let i[0-9]+\.n[0-9]+: real = prim Real_Real_\* \[2\.0 2\.0\]' '= call grown _ _ \['
gone "a small call opened is gone, and so is a function nothing calls any more" "$tmp/open.ridgun" \
  'call area _ \[' '^fn area _ \(' '^fn twice _ \('
shows "a list at its last use gives its first item and the list after it, a value is let go after its last use" "$tmp/open.ridgun" \
  'let l0\.0: counted = part 0 list l0; let given\(l0\.0\): counted = l0\.0; let given\(l0\.1\): counted = unpack list sole l0 \[given\(l0\.0\)\] parts \[0\]; let n[0-9]+: counted = call firsts _ \[given\(l0\.1\)\]' \
  'let n[0-9]+: int = prim list_len \[n2\]; let _: unit = dec n2;'
# The entry asks once whether its count stays inside its bounds and calls the bounded or the checked
# copy (16 R19); each copy is an entry and a round of its own.
shows "a function that calls itself last and makes a counted state anew is an entry and a round" "$tmp/open.ridgun" \
  '^fn grown _ _ \(l0: counted l1: int\) counted = join i0\.exit0\(\) = \(tail grown _ _/checked \[l0 l1\]\) in .*tail grown _ _/bounded \[l0 l1\]' \
  '^fn grown _ _/bounded \(l0: counted l1: int\) counted known \[word l1\] = .*tail grown _ _/bounded/round \[n[0-9]+ n[0-9]+\]\)\)$' \
  '^fn grown _ _/bounded/round \(l0: counted l1: int\) counted known \[word l1\] = .*tail grown _ _/bounded/round \[n[0-9]+ n[0-9]+\]\)\)$' \
  '^fn grown _ _/checked/round \(l0: counted l1: int\) counted = .*tail grown _ _/checked/round \[n[0-9]+ n[0-9]+\]\)\)$'
shows "context: a function of words alone gets no round" "$tmp/open.ridgun" \
  '^fn count down _ _ \(l0: int l1: int\) int = .*tail count down _ _ \[n[0-9]+ n[0-9]+\]' '!count down _ _/round'
shows "every function that calls itself has a line of what a round pays" "$tmp/open.ridgun" \
  '^round count down _ _: one loop$' '^round firsts _: .*its call of itself is not its last act' \
  '^round grown _ _/bounded/round: one loop$' '^round grown _ _/checked/round: one loop$' '^round cells _ _/bounded/round: it makes n[0-9]+ in a new block each round$' '!^round grown _ _:' '!^round area'

cat > "$tmp/copy.ridgun" <<'PYEND'
fn :: each add [Int] (Int => Int) => [Int]
      each add [] f =  []
      each add (x:xs) f =  [f x] :: (each add xs f)

fn :: sum by [Int] (Int => Int) Int => Int
      sum by [] f acc =  acc
      sum by (x:xs) f acc =  sum by xs f (acc + (f x))

fn :: main => ()
      main =
        k = 3
        echo (each add [1, 2, 3] (x => x + k))
        echo (sum by [1, 2, 3] (x => x * 2) 0)
PYEND
shows "a function given a function value built in view gets a copy for it" "$tmp/copy.ridgun" \
  'call each add _ _/for1\.1 #[0-9]+ \[n[0-9]+ 3\]' '^given #[0-9]+: main/lambda' \
  '^fn each add _ _/for1\.1 #[0-9]+ \(l0: counted held0\.0: int\) counted = .*prim Int_Int_\+ ((lends|takes) [0-9]+ )?\[given\(l0\.0\) held0\.0\]' \
  'call sum by _ _ _/for1\.0 #[0-9]+ \[n[0-9]+ 0\]' \
  '^fn each add _ _/for1\.1 #'
gone "the function value built in view, its apply and the function it was given to are gone" "$tmp/copy.ridgun" \
  'call value' '^fn each add _ _ \(' '^fn main/lambda'

cat > "$tmp/next.ridgun" <<'PYEND'
fn :: in order [A] (A, (B => C) => C) ([B] => C) => C
      in order [] _ rest =  rest []
      in order (p:ps) step rest =  step p (a => in order ps step (as => rest ([a] :: as)))

fn :: tens Int (Int => [Int]) => [Int]
      tens x k =  k (x * 10)

fn :: main => ()
      main =  echo (in order [1, 2, 3] (tens) (xs => xs))
PYEND
shows "context: a function that hands itself a new function value gets no copy for it" "$tmp/next.ridgun" \
  '^given #[0-9]+: tens _ _$' '^fn in order _ _ _(/kinds [^/]+)?/for1\.0 #[0-9]+ \(l0: counted l2: counted\) [a-z]+ = ' '!in order _ _ _(/kinds [^/]+)?/for2\.'
# The copy for what its variables stand for (16 R17) may be named before the copy for the value.
# `tens` hands its value to the lambda that calls `in order` again: a cycle of the graph of calls
# (06, inlining; a recursion through a value is a cycle), so it is called, not opened.
shows "a call whose value is given back at once is the last act" "$tmp/next.ridgun" \
  'tail tens _ _ \[given\(got\(l0\.0\)\) [a-z0-9.]+\]' 'tail in order _ _ _(/kinds [^/]+)?/for1\.0 #[0-9]+ \[[a-z0-9.]+ [a-z0-9.]+\]' '!= call [^;]*; ret '

cat > "$tmp/blocks.ridgun" <<'PYEND'
type Two = Two [Int] [Int]

type Pair = Pair Int Int

fn :: flipped Two Bool => Two
      flipped t flag =  flag ->
        | True => t
        | False => t ->
          | Two a b => flipped (Two b a) True

fn :: settle Pair Int => Pair
      settle p 0 =  p
      settle p n =  p ->
        | Pair a b => settle (Pair b a) (n - 1)

fn :: ordered Pair => Pair
      ordered p =  p ->
        | Pair a b and a > b => Pair b a
        | otherwise => p

fn :: main => ()
      main =
        t = flipped (Two [1] [2, 3]) False
        t ->
          | Two a b => echo a b
        x = Pair 1 2
        y = settle x 3
        zs = [x, y]
        echo (list len zs)
        k = sys time ns
        q = ordered (Pair k 1)
        echo (list len [q])
PYEND
shows "a value at its last use gives its parts and its block to the value of its size made next" "$tmp/blocks.ridgun" \
  'let block\(l0\): block = unpack sole l0 \[given\(l2\.Two\.0\) given\(l2\.Two\.1\)\] parts \[0 1\]; let n[0-9]+: counted = reuse sole block\(l0\) Two \[given\(l2\.Two\.1\) given\(l2\.Two\.0\)\]' \
  'reuse sole block\(n[0-9]+\) Pair \[1 n[0-9]+\]'
shows "context: a value kept after a call gets a holder before it; the entry asks, the round knows" "$tmp/blocks.ridgun" \
  'let _: unit = inc n[0-9]+; let n[0-9]+: counted = call settle _ _ \[n[0-9]+ 3\]' \
  '^fn settle _ _ \(l0: counted l1: int\) counted = .*reuse asked block\(l0\) Pair' \
  '^fn settle _ _/round \(l0: counted l1: int\) counted = .*reuse sole block\(l0\) Pair'
shows "context: a round that writes its value in place is one loop" "$tmp/blocks.ridgun" '^round settle _ _/round: one loop$' '!^round settle _ _:'

cat > "$tmp/value.ridgun" <<'PYEND'
type Pair = Pair Int Int

fn :: settle Pair Int => Pair
      settle p 0 =  p
      settle p n =  p ->
        | Pair a b => settle (Pair b a) (n - 1)

fn :: through [(Pair => Pair)] Pair => Pair
      through [] p =  p
      through (f:rest) p =  through rest (f p)

fn :: main => ()
      main =
        (through [(p => settle p 3), (p => p)] (Pair 1 2)) ->
          | Pair a b => echo a b
PYEND
shows "context: a function reached only through a function value asks" "$tmp/value.ridgun" \
  '^fn settle _ _ \(l0: counted l1: int\) counted = .*reuse asked block\(l0\) Pair' '^fn through _ _/round .*call value given\(l0\.0\) \[l1\]'

# errors: a program stage 5 refuses.
printf 'fn :: main => ()\n      main =  echo (1 + "a")\n' > "$tmp/e.ridgun"
out=$(dumped "$tmp/e.ridgun")
n=$(printf '%s\n' "$out" | grep -c 'error at')
if [ "$n" -eq 1 ] && printf '%s\n' "$out" | tail -1 | grep -qx 'rc=1' && ! printf '%s\n' "$out" | grep -q 'internal error'; then ok "a program stage 5 refuses is said once, status 1"; else bad "refused program: $n diagnostics, $(printf '%s\n' "$out" | tail -1); $(printf '%s\n' "$out" | grep 'error')"; fi

# context, speed: a map of a list puts each value it makes, or takes from the list, in its place and copies none.
printf 'fn :: main => ()\n      main =\n        xs = [[1, 2], [3, 4]]\n        echo (xs map (x => list reverse x)) (xs map (x => x))\n' > "$tmp/put.ridgun"
timeout 60 "$ridgunc" dump --stage copies "$tmp/put.ridgun" > "$tmp/put.txt" 2>&1; rc=$?
if [ "$rc" -eq 0 ] && ! grep -q '^copied: prl placed' "$tmp/put.txt"; then ok "a value put at a place of the results is stored, not copied"; else bad "a map copies the values it puts (status $rc): $(cat "$tmp/put.txt")"; fi

# context: what the compiler copies where it could grow in place.
timeout 300 "$ridgunc" dump --stage copies src/main/ridgun/ridgunc/main.ridgun > "$tmp/copies.txt" 2>&1; rc=$?
n=$(grep -c '^copied: ' "$tmp/copies.txt")
if [ "$rc" -ne 0 ] || [ ! -f src/main/ridgun/ridgunc/main.ridgun ]; then bad "the copies of the compiler were not read (status $rc): $(cat "$tmp/copies.txt")"
elif [ "$n" -le 68 ]; then ok "the compiler copies $n values where it changes them and reads them no more, at most 68"
else bad "the compiler copies $n values where it changes them and reads them no more, over 68:"; grep '^copied: ' "$tmp/copies.txt"; fi

# context, speed: no copy is made of a body whose rows were read as groups, in the compiler and, below, in the cases.
timeout 300 "$ridgunc" dump --stage 8 src/main/ridgun/ridgunc/main.ridgun 2>&1 | grep -a '^copies made of rows\|^copies refused' > "$tmp/counted.txt"
grep '^copies made of rows' "$tmp/counted.txt" > "$tmp/grouped.txt"
if grep -q '^copies refused .* handles 0$' "$tmp/counted.txt"; then ok "the compiler, $(grep '^copies refused' "$tmp/counted.txt")"
else bad "copies of the compiler are refused for a handle, or it does not say: $(cat "$tmp/counted.txt")"; fi
if [ "$(cat "$tmp/grouped.txt")" = "copies made of rows read as groups: 0" ]; then ok "the compiler makes no copy of a function whose rows were read as groups"
else bad "the compiler makes copies of functions whose rows were read as groups, or does not say: $(cat "$tmp/grouped.txt")"; fi

# neighbours: every case that builds.
every_case 3000000 8 '^fn ' builds '^copies made of rows read as groups: 0$' '^copies refused .* handles 0$'
if [ -z "$faults" ]; then ok "the $n cases that build go through stage 8 with no fault, with no copy of rows read as groups, and with none refused for the handle of a range"; else bad "cases with a fault in stage 8:$faults"; fi

# speed and memory
choices_of() {
  awk -v n="$1" 'BEGIN { printf "type Tri = One Int | Two Int Int | Three\n\n"; for (i = 0; i < n; i++) { printf "fn :: f%d Tri => Int\n      f%d (One a) =  a + %d\n      f%d (Two a b) =  a + b\n      f%d Three =  f%d (One %d)\n\n", i, i, i, i, i, (i + 1) % n, i } printf "fn :: main => ()\n      main =  echo (f0 Three)\n" }'
}
choices_of 1000 > "$tmp/once.ridgun"
out=$(dumped "$tmp/once.ridgun")
if printf '%s\n' "$out" | tail -1 | grep -qx 'rc=0' && ! printf '%s\n' "$out" | grep -q 'internal error'; then ok "choices_of 1 000: optimised M with no fault"; else bad "choices_of 1 000: $(printf '%s\n' "$out" | grep -v '^fn ')"; fi
each() { choices_of "$1" > "$tmp/each.ridgun"; exec $under "$ridgunc" dump --stage 8 "$tmp/each.ridgun"; }
if grows "instructions each" 1000 2000000000; then ok "choices_of instructions: $grown"; else bad "choices_of speed, in instructions: $grown"; fi
if grows "peak_kb each" 1000 4096 4; then ok "choices_of peak in KB: $grown"; else bad "choices_of memory, in KB: $grown"; fi
# one long body: a list of n items, each a sum of the parameter with a way out of its word, so a chain
# of n joins with every item alive to its end (FINDINGS E618, E663): it starts at 2 000 items, where a
# set of all that is alive walked at each join would be most of the cost
items_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: build Int => [Int]\n      build k =\n        [k"; for (i = 1; i < n; i++) printf ", k + %d", i; printf "]\n\nfn :: main => ()\n      main =  echo (list len (build 1))\n" }'
}
each() { items_of "$1" > "$tmp/items.ridgun"; exec $under "$ridgunc" dump --stage 8 "$tmp/items.ridgun"; }
if grows "instructions each" 2000 2000000000; then ok "items_of instructions: $grown"; else bad "items_of speed, in instructions: $grown"; fi
# n values built on two ways and taken apart after them, one after the other: a run of n joins, each in
# the code of the one before, whose parameter is written as its ways (FINDINGS E666)
pairs_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run x0 =\n"; for (i = 0; i < n; i++) { printf "        p%d = (x%d %% 2 == 0) ->\n          | True => (x%d + 1, %d)\n          | False => (%d, x%d - 1)\n        a%d, b%d = p%d\n        x%d = a%d + b%d\n", i, i, i, i, i, i, i, i, i, i + 1, i, i } printf "        x%d\n\nfn :: main => ()\n      main =  echo (run 7)\n", n }'
}
pairs_of 40 > "$tmp/pairs.ridgun"
gone "n pairs built on two ways and taken apart after them are not made" "$tmp/pairs.ridgun" '= tuple \['
each() { pairs_of "$1" > "$tmp/pairs.ridgun"; exec $under "$ridgunc" dump --stage 8 "$tmp/pairs.ridgun"; }
if grows "instructions each" 500 1000000000; then ok "pairs_of instructions: $grown"; else bad "pairs_of speed, in instructions: $grown"; fi
# one part of a value read once and held by n tuples: the values that hold it stand in one list of a table,
# which grows where it stands (`listed put`, FINDINGS E712)
kept_of() {
  awk -v n="$1" 'BEGIN { printf "type Box = bx_a: [Int], bx_b: Int\n\nfn :: held Box => [([Int], Int)]\n      held b =\n        x = bx_a b\n        [(x, 0)"; for (i = 1; i < n; i++) printf ", (x, %d)", i; printf "]\n\nfn :: main => ()\n      main =  echo (list len (held (Box [list len (cli args)] 2)))\n" }'
}
each() { kept_of "$1" > "$tmp/kept.ridgun"; exec $under "$ridgunc" dump --stage 8 "$tmp/kept.ridgun"; }
if grows "instructions each" 2000 1000000000; then ok "kept_of instructions: $grown"; else bad "kept_of speed, in instructions: $grown"; fi
[ "$failed" -eq 0 ] && echo "ok    the optimiser of stage 8"
exit $failed
