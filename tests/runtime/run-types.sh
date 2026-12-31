#!/bin/sh
# @seconds 3600
# @tests TS-COMP-067
# aspect: result, errors, neighbours, speed, memory
# Stage 5, the types (front/check, design 05 and 11), through `ridgunc dump --stage 5`, which prints T
# of every function a program reaches, then the diagnostics:
#   result:     the T of small programs, each function compared whole with its golden line: a list
#               bound to a name; a quota of bytes whose value is made of `Ok` and `QuotaExceeded`
#               (ASSUMPTIONS A127); types written alone in a signature, one an unknown of the body
#               and one left the variable (A128); a row of a table read with one index and clauses
#               chosen by rank (FR-COMP-020); an Int given where a type that embeds it is asked,
#               with its conversion (`inject`); a lambda of no parameter called by `()`; the elements
#               of a tensor of texts and of bytes listed, the bytes read as Int (A129);
#   errors:     an operator with no declaration for its operands, said once; more indices than
#               dimensions; a variable of the signature where no declaration takes it, named by
#               its letter, the sum around it silent (design 05); a text of two characters where a
#               Char is wanted, while one of one character fills it (FR-COMP-020 point 6); each
#               with status 1;
#   neighbours: every case of tests/cases that builds gives no diagnostic at stage 5, but those
#               tests/runtime/declare-decided.txt holds, each of which still gives one;
#   speed, memory: a list literal of n numbers, a function of n clauses each matching a number, a
#               chain of n values and a sum of n tensors read at a letter, and a chain of n
#               values whose shape is lost at the first, n in three steps: the instructions and the peak of the dump grow
#               as n or n log n (05: near linear, union by size; FR-COMP-047 points 11 to 13).
# Not covered here: context and targets (stage 5 reads no target; the stages after it, and the
#   build, are covered by the suites of the build).
# Run from the repository root:  sh tests/runtime/run-types.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/types.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    types: $1"; }
bad() { echo "FAIL  types: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"
. "$repo/tests/runtime/every-case.sh"

# dumped <file>: T and the diagnostics of a source, then its status.
dumped() { (ulimit -v 2000000; timeout 30 "$ridgunc" dump --stage 5 "$1" 2>&1; echo "rc=$?"); }

# golden <name> <source> <fn line> ...: each line is printed whole, with status 0.
golden() {
  name=$1; printf '%s' "$2" > "$tmp/g.ridgun"; shift 2
  out=$(dumped "$tmp/g.ridgun")
  miss=""
  for want in "$@"; do printf '%s\n' "$out" | grep -qxF "$want" || miss="$miss | $want"; done
  printf '%s\n' "$out" | tail -1 | grep -qx 'rc=0' || miss="$miss | status 0"
  if [ -z "$miss" ]; then ok "$name"; else bad "$name: missing$miss; got: $(printf '%s\n' "$out" | grep -v '^fn [a-z ]* _')"; fi
}

# refused <name> <source> <diagnostic> <count>: said that many times, status 1.
refused() {
  printf '%s' "$2" > "$tmp/r.ridgun"
  out=$(dumped "$tmp/r.ridgun")
  n=$(printf '%s\n' "$out" | grep -cF "$3")
  if [ "$n" -eq "$4" ] && printf '%s\n' "$out" | tail -1 | grep -qx 'rc=1'; then ok "$1"; else bad "$1: '$3' said $n times, $(printf '%s\n' "$out" | tail -1); $(printf '%s\n' "$out" | grep 'error at')"; fi
}

golden "a list bound to a name" 'fn :: main => ()
      main =
        xs = [1, 2, 3]
        echo (list len xs)
' 'fn main () = (match [] (arm  => (let l0: [Int] (list (lit 1)^3: Int (lit 2)^4: Int (lit 3)^5: Int)^2: [Int] (call echo _...[Int] (call list len _[Int] (var l0)^8: [Int])^7: Int)^6: ())^1: ()))^0: ()'

golden "a quota of bytes gives its type of two constructors" 'type Kept = Ok Int | QuotaExceeded

fn :: little => Kept
      little =
        with region 64_KB do
          1 + 2

fn :: main => ()
      main =  little -> ()
' 'fn little () = (match [] (arm  => (scope (lit 65536)^2: Int (call Int_Int_+ (lit 1)^4: Int (lit 2)^5: Int)^3: Int)^1: Kept))^0: Kept'

golden "types written alone in a signature" 'type Box T = Full T | Empty

fn :: pass Tensor => Tensor
      pass t =  t

fn :: count Box => Int
      count (Full _) =  1
      count Empty =  0

fn :: main => ()
      main =  echo (count (Full 3))
' 'fn pass _ (l0: Tensor[v0]) = (match [(var l0)^1: Tensor[v0]] (arm l1: Tensor[v0] => (var l1)^2: Tensor[v0]))^0: Tensor[v0]' 'fn count _ (l0: Box v0) = (match [(var l0)^1: Box v0] (arm (Full _: v0): Box v0 => (lit 1)^2: Int) (arm (Empty ): Box v0 => (lit 0)^3: Int))^0: Int'

golden "a row read with one index, clauses by rank" 'fn :: row of Tensor[Real * 2 * 3] => Tensor[Real * 3]
      row of m =  m[1]

fn :: by rank Tensor[Int] => Int
      by rank (Tensor[Int * r * c] m) =  r * c
      by rank (Tensor[Int * n] v) =  n
      by rank _ =  0

fn :: main => ()
      main =  echo (by rank (Tensor[Int * 4]))
' 'fn row of _ (l0: Tensor[Real * 2 * 3]) = (match [(var l0)^1: Tensor[Real * 2 * 3]] (arm l1: Tensor[Real * 2 * 3] => (read (var l1)^3: Tensor[Real * 2 * 3] (lit 1)^4: Int)^2: Tensor[Real * 3]))^0: Tensor[Real * 3]' 'fn by rank _ (l0: Tensor[Int]) = (match [(var l0)^1: Tensor[Int]] (arm (l1 as (Tensor l2: Int l3: Int): Tensor[Int]): Tensor[Int] => (call Int_Int_* (var l2)^3: Int (var l3)^4: Int)^2: Int) (arm (l4 as (Tensor l5: Int): Tensor[Int]): Tensor[Int] => (var l5)^5: Int) (arm _: Tensor[Int] => (lit 0)^6: Int))^0: Int'

golden "an Int where a type that embeds it is asked" 'type Num = Int Int | Real Real

fn :: show Num => String
      show (Int n) =  int to str n
      show (Real r) =  "real"

fn :: main => ()
      main =  echo (show 5)
' 'fn main () = (match [] (arm  => (call echo _...[String] (call show _ (inject Int (lit 5)^3: Int)^3: Num)^2: String)^1: ()))^0: ()'

golden "a lambda of no parameter called by ()" 'fn :: main => ()
      main =
        t = (=> 5)
        echo (t ())
' 'fn main () = (match [] (arm  => (let l0: ( => Int) (lambda [] (lit 5)^3: Int)^2: ( => Int) (call echo _...[Int] (apply (var l0)^6: ( => Int) (tuple )^7: ())^5: Int)^4: ())^1: ()))^0: ()'

golden "the elements of a tensor listed as each is read" 'fn :: texts => Int
      texts =  list len (tensor to list (Tensor[String * 2] with "a"))

fn :: bytes => [Int]
      bytes =  tensor to list (Tensor[U8 * 2])

fn :: main => ()
      main =  echo texts (bytes)
' 'fn texts () = (match [] (arm  => (call list len _[String] (call tensor to list _[String, String] (tensor (lit "a")^4: String (lit 2)^5: Int)^3: Tensor[String * 2])^2: [String])^1: Int))^0: Int' 'fn bytes () = (match [] (arm  => (call tensor to list _[U8, Int] (tensor (lit 2)^3: Int)^2: Tensor[U8 * 2])^1: [Int]))^0: [Int]'

refused "an operator with no declaration for its operands, said once" 'fn :: main => ()
      main =  echo (1 + "a")
' 'no declaration of this name takes Int, String' 1

refused "more indices than dimensions, said once" 'fn :: main => ()
      main =
        m = Tensor[Int * 2]
        echo m_(0, 1)
' '2 indices read a tensor of 1 dimensions' 1

refused "a variable of the signature at an operator, by its letter, the outer sum silent" 'fn :: add three A A A => A
      add three a b c =  a + b + c
' 'no declaration of this name takes A, A; it may be' 1

refused "a one-character text where a Char tensor is filled, then a longer one" 'fn :: main => ()
      main =
        board = Tensor[Char * 2] with '"'"'.'"'"'
        board_(1) = '"'"'ab'"'"'
        echo board
' 'two types that must be one: String and Char' 1

# neighbours: every case that builds.
every_case 2000000 5 '^fn ' builds
if [ -z "$faults" ]; then ok "the $n cases that build give no diagnostic at stage 5"; else bad "cases with a diagnostic at stage 5:$faults"; fi

# neighbours: a source of declare-decided.txt is asked nothing by the checks of a stage, so a row stays
# only while its source says something; one that says nothing more would hide the next fault.
stale=""
while IFS='	' read -r p why; do
  case $p in ''|'#'*) continue ;; esac
  [ -f "$p" ] && [ "$(dumped "$p" | tail -1)" = "rc=0" ] && stale="$stale $p"
  [ -f "$p" ] || stale="$stale $p (no such file)"
done < tests/runtime/declare-decided.txt
if [ -z "$stale" ]; then ok "each source of declare-decided.txt still gives the diagnostic it is there for"; else bad "rows of declare-decided.txt to delete, their sources give no diagnostic:$stale"; fi

# speed and memory
list_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: main => ()\n      main =\n        xs = ["; for (i = 0; i < n; i++) printf (i ? ", %d" : "%d"), i; printf "]\n        echo (list len xs)\n" }'
}
clauses_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: pick Int => Int\n"; for (i = 0; i < n; i++) printf "      pick %d =  %d\n", i, i + 1; printf "      pick k =  k\n\nfn :: main => ()\n      main =  echo (pick 3)\n" }'
}
# A chain of n values given to a function of a variable, each held until the one before it is known,
# the first known at the end: a held constraint waits on its unknowns, so the work is the chain, not
# its length times the constraints held (11-compose-types, `round`).
chain_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: pass A => A\n      pass x =  x\n\nfn :: main => ()\n      main =\n        x0 = []\n"; for (i = 1; i <= n; i++) printf "        x%d = pass x%d\n", i, i - 1; printf "        echo (list len (x%d :: [1]))\n", n }'
}
# A sum of n tensors read at one letter: every operation reads the letters of the values it takes, not of
# every read under it (`LetterReads`).
sum_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: total Tensor[Real * n] => Tensor[Real * n]\n      total a =  a_i"; for (i = 1; i < n; i++) printf " + a_i"; printf "\n\nfn :: main => ()\n      main =  echo (total (Tensor [1.0, 2.0]))\n" }'
}
# A chain of n values from one of two shapes, the last given where a shape is written, each value given
# through two calls: what the first one's type loses goes from a name to its use and, in a call inside a call,
# the other way, so no one order of the places takes it down the chain. Each place is asked again only when a
# type it reads comes down (`shapes lowered`).
lowered_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: pass A => A\n      pass x =  x\n\nfn :: loose Tensor[U8] => Tensor[U8]\n      loose t =  t\n\nfn :: corner Tensor[U8 * 4] => Int\n      corner t =  t_(3)\n\nfn :: main => ()\n      main =\n        f =\n          | (cli args) == [] => (i => Tensor[U8 * 4])\n          | otherwise => (i => loose Tensor[U8 * 4])\n        x0 = f 1\n"; for (i = 1; i <= n; i++) printf "        x%d = pass (pass x%d)\n", i, i - 1; printf "        echo (corner x%d)\n", n }'
}
# Each shape starts at the size where the first step of its instructions stands above the floor of
# `grows`: a shape whose stages got cheaper starts larger, the floor and the bound of the second step
# stay. A list of literals starts at 8 000: at 4 000 its first step fell to 1.4e9 once a join with an
# empty side stopped copying the other side (FINDINGS E475).
# The memory is measured from four times that size, where the runs take seconds (growth.sh): the heap
# keeps what is free for up to a period and a half (FR-VM-005), so the peak of a run of half a second
# holds a part of what an earlier stage let go, more or less of it by where the period ends. A chain
# of 8 000, 16 000, 32 000 and 64 000 values takes 122, 208, 406 and 800 MB: 1.70, 1.95 and 1.97 times
# for each doubling (FINDINGS E570).
for sized in "list_of 8000" "clauses_of 4000" "chain_of 4000" "sum_of 2000" "lowered_of 2000"; do
  shape=${sized% *}; start=${sized#* }
  $shape 4000 > "$tmp/once.ridgun"
  if dumped "$tmp/once.ridgun" | tail -1 | grep -qx 'rc=0'; then ok "$shape 4 000: no diagnostic"; else bad "$shape 4 000: $(dumped "$tmp/once.ridgun" | grep 'error at')"; fi
  each() { $shape "$1" > "$tmp/each.ridgun"; exec $under "$ridgunc" dump --stage 5 "$tmp/each.ridgun"; }
  if grows "instructions each" "$start" 2000000000; then ok "$shape instructions: $grown"; else bad "$shape speed, in instructions: $grown"; fi
  if grows "peak_kb each" $((4 * start)) 4096 2; then ok "$shape peak in KB: $grown"; else bad "$shape memory, in KB: $grown"; fi
done

# What one operation holds at the peak, beside what a name does: an operator has some thirty rows, and a stage
# that writes them for each operation before it reads any grows as the program and still holds thirty times what
# it needs (FINDINGS E667: 38 KB for each `+`, five times the peak of as many names). No growth sees it, so the two
# are asked of one size.
named_of() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 1; i <= n; i++) printf "        s%d = k\n", i; printf "        s1\n\nfn :: main => ()\n      main =  echo (run 1)\n" }'; }
added_of() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 1; i <= n; i++) printf "        s%d = k + %d\n", i, i; printf "        s1\n\nfn :: main => ()\n      main =  echo (run 1)\n" }'; }
each() { $shape "$1" > "$tmp/each.ridgun"; exec $under "$ridgunc" dump --stage 5 "$tmp/each.ridgun"; }
shape=named_of; names=$(peak_kb each 12800); shape=added_of; sums=$(peak_kb each 12800)
case "$names$sums" in
  *[!0-9]*|'') bad "the peak of 12 800 names and of as many sums gave '$names' and '$sums'" ;;
  *) if [ "$sums" -lt $((2 * names)) ]; then ok "12 800 sums hold under twice what as many names do at the peak, in KB: $sums and $names"; else bad "12 800 sums hold twice what as many names do at the peak, or more, in KB: $sums and $names"; fi ;;
esac

[ "$failed" -eq 0 ] && echo "ok    the types of stage 5"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
