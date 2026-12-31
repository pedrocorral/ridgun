#!/bin/sh
# @part ONLY
# @tests TS-COMP-073
# aspect: result, context, targets
# A construct gives one result wherever its value comes from. Two tables, and every program is made from
# them: the places a value can come from (the program below: each line of `main` is one) and the
# constructs (`constructs`: a type, a value of it, and what is asked of it). Each construct is built once
# for each back end, with every place in it, and prints the same text at every place.
# Why a table and not cases: of ten faults that gave a wrong result or refused a right program (FINDINGS
# E623 to E634, E683), nine were a construct every case used with its value in one place: a tensor given
# back bare and never in a list, a character written and never read, a function of a type variable never
# called where the caller had one too. A new construct is one row here; a new place is one line, asked of
# every construct at once.
# Not covered here: speed and memory (the cases of tests/cases/perf), two constructs in one expression.
# Run from the repository root:  sh tests/runtime/run-places.sh   RIDGUNC=/path   ONLY=name
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/places.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0; held=0

# places <type> <value> <text of v>: the program after the declarations of the construct.
places() {
cat << PROGRAM

type Holder = hld_value: $1, hld_count: Int

type Kept A = Kept A | Lost

fn :: shown $1 => String
      shown v =  "$3"

fn :: handed $1 => String
      handed v =  shown v

fn :: made Int => $1
      made _ =  $2

fn :: chosen Int => $1
      chosen n =
        | n > 5 => made n
        | otherwise => $2

fn :: head shown [$1] => String
      head shown (x:_) =  shown x
      head shown [] =  "none"

fn :: kept shown (Kept $1) => String
      kept shown (Kept x) =  shown x
      kept shown Lost =  "none"

fn :: same A => A
      same x =  x

fn :: beside A B => B A
      beside a b =  (b, a)

fn :: applied (A => B) A => B
      applied f x =  f x

fn :: main => ()
      main =
        x = made 1
        n = str to int "7"
        echo "written:" (shown ($2))
        echo "a name:" (shown x)
        echo "a parameter:" (handed x)
        echo "a result:" (shown (made n))
        echo "one of two ways:" (shown (chosen n)) (shown (chosen 1))
        echo "a part of a list:" (head shown [x, made n])
        a, b = (made n, 2.5)
        echo "a part of a tuple:" (shown a) b
        h = Holder (made n) 3
        echo "a part of a record:" (shown (hld_value h)) (hld_count h)
        echo "a record made again:" (shown (hld_value (h with hld_count = 4)))
        echo "a part of a constructor:" (kept shown (Kept (made n)))
        echo "a type variable:" (shown (same x))
        r, c = beside x 0.5
        echo "beside a real:" (shown c) r
        q, s = beside 1.5 x
        echo "after a real:" (shown q) s
        echo "through a function value:" (applied (shown) x)
        f = (k => (shown x) + (int to str k))
        echo "taken by a lambda:" (f n)
        echo "the item of a fold:" ([x, made n] fold (acc e => acc + (shown e)) "")
        echo "the state of a fold:" (shown ([1, 2] fold (acc _ => same acc) x))
        echo "items of a map:" ([x] map (e => shown e))
PROGRAM
}

# wanted <text>: what the program prints when each place gives the text.
wanted() {
cat << LINES
written: $1
a name: $1
a parameter: $1
a result: $1
one of two ways: $1 $1
a part of a list: $1
a part of a tuple: $1 2.5
a part of a record: $1 3
a record made again: $1
a part of a constructor: $1
a type variable: $1
beside a real: $1 0.5
after a real: $1 1.5
through a function value: $1
taken by a lambda: ${1}7
the item of a fold: $1$1
the state of a fold: $1
items of a map: [$1]
LINES
}

# holds <name> <type> <value> <text of v> <text wanted>, its declarations on standard input.
holds() {
  cat > "$tmp/declared"
  [ -z "${ONLY:-}" ] || [ "$ONLY" = "$1" ] || return 0
  { cat "$tmp/declared"; places "$2" "$3" "$4"; } > "$tmp/main.ridgun"
  wanted "$5" > "$tmp/wanted"
  for target in x86_64-linux x86_64-elf wasm32; do
    out=$tmp/x; [ "$target" = wasm32 ] && out=$tmp/x.wasm
    [ "$target" = wasm32 ] && ! command -v wasm2c > /dev/null 2>&1 && { echo "not run  places: $1 (wasm32): wasm2c is not here"; continue; }
    if ! RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build "$tmp/main.ridgun" -o "$out" --quiet --target "$target" > "$tmp/log" 2>&1; then
      echo "FAIL  places: $1 ($target) does not build: $(cat "$tmp/log")"; failed=1; continue
    fi
    if [ "$target" = wasm32 ] && ! timeout 300 sh tests/wasm/host-build.sh "$tmp/x.wasm" "$tmp/x" > "$tmp/log" 2>&1; then
      echo "FAIL  places: $1 ($target): the host does not build it: $(cat "$tmp/log")"; failed=1; continue
    fi
    timeout 30 "$tmp/x" > "$tmp/got" 2> "$tmp/err"
    rc=$?
    if [ "$rc" -eq 0 ] && cmp -s "$tmp/got" "$tmp/wanted"; then held=$((held + 1))
    else echo "FAIL  places: $1 ($target), status $rc: $(diff "$tmp/got" "$tmp/wanted") $(cat "$tmp/err")"; failed=1; fi
  done
}

# ── The constructs ──
holds "a whole number" Int '41' '{v + 1}' 42 < /dev/null
holds "a whole number of more than a word" Int '4611686018427387904' '{v + 1}' 4611686018427387905 < /dev/null
holds "a truth value" Bool '3 > 2' '{v and (1 < 2)}' True < /dev/null
holds "a real" Real '2.5' '{v * 2.0 + 0.25}' 5.25 < /dev/null
holds "a text" String '"ab"' '{v == "ab"} {v + "c"}' 'True abc' < /dev/null
holds "a character" Char 'letter 1' "{v == 'b'} {v}" 'True b' << 'D'
fn :: letter Int => Char
      letter i =
        t = Tensor[Char * 2] with 'b'
        t_(i)
D
holds "a list of lists joined" '[[Int]]' '[[1], [2, 3]]' '{v fold (acc xs => acc :: xs) []}' '[1, 2, 3]' < /dev/null
holds "a list of reals added" '[Real]' '[1.5, 2.5]' '{v fold (acc x => acc + x) 0.0}' 4.0 < /dev/null
holds "a tuple taken apart" '(Int, Real)' '(3, 1.5)' '{both v}' '3 2.0' << 'D'
fn :: both (Int, Real) => String
      both (a, b) =  "{a} {b + 0.5}"
D
holds "a record made again" Pos 'Pos 3 1.5' '{pos_x (v with pos_x = 9)} {pos_x v} {pos_y v}' '9 3 1.5' << 'D'
type Pos = pos_x: Int, pos_y: Real
D
holds "a choice on constructors" Shape 'Box 2 0.5' '{area v}' 1.5 << 'D'
type Shape = Dot | Box Int Real

fn :: area Shape => Real
      area Dot =  0.0
      area (Box _ h) =  h + 1.0
D
holds "a union with an Int among its members" Cell 'cell of 5' '{kind of v} {v}' 'number 5' << 'D'
type Cell = Blank | Int | Real

fn :: cell of Int => Cell
      cell of n =  n

fn :: kind of Cell => String
      kind of Blank =  "blank"
      kind of (Int _) =  "number"
      kind of (Real _) =  "real"
D
holds "a cause two members of a union reach" AppErr 'stopped cause' '{cause of v}' stopped << 'D'
type NetErr = ReplyErr | Refused Int

type AppErr = NetErr | ReplyErr

fn :: stopped cause => AppErr
      stopped cause =  Stopped

fn :: cause of AppErr => String
      cause of Timeout =  "timeout"
      cause of Stopped =  "stopped"
      cause of (Refused _) =  "refused"
D
holds "a Maybe of a real" '(Maybe Real)' 'Some 1.5' '{given of v}' 2.5 << 'D'
fn :: given of (Maybe Real) => Real
      given of (Some x) =  x + 1.0
      given of Nothing =  0.0
D
holds "a function value that takes nothing" '(Int => Int)' '(k => k + 1)' '{v 4}' 5 < /dev/null
holds "a function value that takes a real" '(Real => Real)' 'adder 1.5' '{v 4.0}' 5.5 << 'D'
fn :: adder Real => (Real => Real)
      adder k =  (x => x + k)
D
holds "a tensor read at a place" 'Tensor[Int * 3]' 'Tensor [1, 2, 3]' '{tensor sum v} {v_(1)}' '6 2' < /dev/null
holds "the least of a tensor of reals" 'Tensor[Real * 2]' 'Tensor [1.5, 0.5]' '{(tensor min v) + 0.5}' 1.0 < /dev/null
holds "a table read at a tensor" 'Tensor[Int * 4]' 'Tensor [3, 1, 2, 0]' '{tensor to list (picked v)}' '[40, 20, 30, 10]' << 'D'
fn :: picked Tensor[Int * n] => Tensor[Int * n]
      picked t =
        table = Tensor [10, 20, 30, 40]
        r_i = table_(t_i)
        r
D
holds "a tensor made by its elements" 'Tensor[Real * 2 * 2]' 'square of 1.5' '{tensor to list (turned v)}' '[1.5, 1.5, 1.5, 1.5]' << 'D'
fn :: square of Real => Tensor[Real * 2 * 2]
      square of x =  Tensor[Real * 2 * 2] with x

fn :: turned Tensor[Real * n * n] => Tensor[Real * n * n]
      turned a =
        b_ji = a_ij
        b
D
holds "an agent asked" '(Agent Int Int)' 'doubler 2' '{ask 3 to v}' 6 << 'D'
fn :: doubler Int => Agent Int Int
      doubler k =  agent (m => m * k)
D

[ "$failed" -eq 0 ] && echo "every construct gives its result at each of the places, in $held programs"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
