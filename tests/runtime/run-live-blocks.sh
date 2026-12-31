#!/bin/sh
# @part TARGETS
# @tests TS-COMP-078
# aspect: result, memory, errors, neighbours, targets
# What a program leaves alive at its end. With the variable RIDGUN_LIVE in its environment a program waits for the work it
# left, lets go of what the runtime keeps until the end (core/call.ll, `rg_roots_let_go`), and must then have no block
# alive: else it says how many and ends with status 1. Every case of tests/cases is run so (tests/run_case.sh,
# run-cases-alone.sh); this group asks that the count itself tells the truth, on each target:
#   - a program that holds nothing, one whose answers are kept by `idem`, one with agents alive at the end, one that sets
#     variables and one that maps on threads leave none;
#   - nor does one that maps over tensors whose elements are lists, or pairs that hold lists, tensors or function values, and it prints what it should: a tensor read for the last time,
#     whose block the map may take, and one read again after; an element used once and twice; its list given on as it is, read, and gone over;
#   - a program whose agent keeps its own handle in its state leaves its blocks alive, as nobody else holds them: it is
#     told, with how many; without the word it ends as it did;
#   - a program that ends by `sys exit` or by a trap is not counted: its own status and text are all it gives.
# Run from the repository root:  sh tests/runtime/run-live-blocks.sh   RIDGUNC=/path   TARGETS (default the three)
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/live.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
failed=0
bad() { echo "FAIL  $1"; failed=1; }

cat > none.ridgun <<'R'
type Tree = Leaf | Node Tree Int Tree

fn :: grown Int => Tree
      grown 0 =  Leaf
      grown n =  Node (grown (n - 1)) n (grown (n - 1))

fn :: total Tree => Int
      total Leaf =  0
      total (Node a n b) =  (total a) + n + (total b)

fn :: main => ()
      main =
        tree = grown 10
        t = Tensor[I64 * 1000] with 3
        echo (total tree) (tensor sum t) ([1, 2, 3] map (x => "n{x}"))
R
cat > none.want <<'R'
2036 3000 [n1, n2, n3]
R
cat > kept.ridgun <<'R'
idem :: letters Int String => [String]
        letters n s =  [1, 2, 3] map (x => "{s}{x + n}")

idem :: counter => Agent Int Int
        counter =  agent added 0

fn :: added Int Int => (Int, Int)
      added total n =  (total + n, total + n)

fn :: main => ()
      main =
        echo (letters 1 "a") (letters 2 "b") (letters 1 "a")
        r = ask 5 to counter
        echo r
        sys setenv "KEPT" "a value of some length" -> ()
        echo (sys getenv "KEPT")
R
cat > kept.want <<'R'
[a2, a3, a4] [b3, b4, b5] [a2, a3, a4]
5
a value of some length
R
cat > threads.ridgun <<'R'
fn :: added [Int] Int => [Int]
      added held n =  held :: [n]

fn :: main => ()
      main =
        sink = agent sink added []
        [1, 2, 3, 4] ||map (n => sent n sink) -> ()
        sevens = Tensor[I64 * 5000] with 7
        texts = sevens ||map (n => "n{n}")
        echo texts_(4999)

fn :: sent Int (SinkAgent Int [Int]) => Int
      sent n sink =
        send n to sink
        n
R
echo n7 > threads.want
cat > elements.ridgun <<'R'
fn :: up Int Int [Int] => [Int]
      up a b acc =
        | a >= b => acc
        | otherwise => up (a + 1) b (acc :: [a])

fn :: pairs of Int => Tensor[([Int], Int)]
      pairs of n =  (tensor from list (up 1 (n + 1) [])) map (k => (up 0 k [], k))

fn :: ones in ([Int], Int) => [Int]
      ones in (xs, _) =  xs map (_ => 1)

fn :: sum in ([Int], Int) => Int
      sum in (xs, _) =  xs fold (a x => a + x) 0

fn :: list in ([Int], Int) => [Int]
      list in (xs, _) =  xs

fn :: number in ([Int], Int) => Int
      number in (_, n) =  n

fn :: main => ()
      main =
        echo ((pairs of 3) map (p => (ones in p, number in p)))
        echo ((pairs of 3) map (p => (number in p, ones in p)))
        echo ((pairs of 3) map (p => ones in p))
        echo ((pairs of 3) map (p => (list in p, (number in p) + 1)))
        echo ((pairs of 3) map (p => (sum in p, number in p)))
        held = pairs of 3
        echo (held map (p => (ones in p, number in p)))
        echo held
        lists = tensor from list [[1, 2], [], [3]]
        echo (lists map (xs => xs map (x => x + 1)))
R
cat > elements.want <<'R'
[([1], 1), ([1, 1], 2), ([1, 1, 1], 3)]
[(1, [1]), (2, [1, 1]), (3, [1, 1, 1])]
[[1], [1, 1], [1, 1, 1]]
[([0], 2), ([0, 1], 3), ([0, 1, 2], 4)]
[(0, 1), (1, 2), (3, 3)]
[([1], 1), ([1, 1], 2), ([1, 1, 1], 3)]
[([0], 1), ([0, 1], 2), ([0, 1, 2], 3)]
[[2, 3], [], [4]]
R
cat > kinds.ridgun <<'R'
fn :: up Int Int [Int] => [Int]
      up a b acc =
        | a >= b => acc
        | otherwise => up (a + 1) b (acc :: [a])

fn :: later ((Int => Int), Int) => ((Int => Int), Int)
      later (f, k) =  ((x => (f x) + 1), k)

fn :: applied ((Int => Int), Int) => Int
      applied (f, k) =  f k

fn :: doubled (Tensor[Int], Int) => (Tensor[Int], Int)
      doubled (t, k) =
        d_i = t_i * 2
        (d, k)

fn :: main => ()
      main =
        ks = tensor from list [1, 2, 3]
        shifts = ks map (k => ((x => x + k), k))
        raised = shifts map later
        echo (raised map applied)
        rows = ks map (k => (tensor from list (up 0 k []), k))
        echo (rows map doubled)
        echo rows
R
cat > kinds.want <<'R'
Tensor(shape=[3], data=[3, 5, 7])
[(Tensor(shape=[1], data=[0]), 1), (Tensor(shape=[2], data=[0, 2]), 2), (Tensor(shape=[3], data=[0, 2, 4]), 3)]
[(Tensor(shape=[1], data=[0]), 1), (Tensor(shape=[2], data=[0, 1]), 2), (Tensor(shape=[3], data=[0, 1, 2]), 3)]
R
cat > ring.ridgun <<'R'
type Held = Held (SinkAgent Held [Held])

fn :: kept [Held] Held => [Held]
      kept held h =  held :: [h]

fn :: main => ()
      main =
        sink = agent sink kept []
        send (Held sink) to sink
        agent flush sink
        echo "sent"
R
echo sent > ring.want
cat > leaves.ridgun <<'R'
fn :: main => ()
      main =
        held = [1, 2, 3] map (x => "n{x}")
        echo held
        sys exit 3
R
echo '[n1, n2, n3]' > leaves.want
cat > traps.ridgun <<'R'
fn :: element Tensor[I64 * n] Int => Int
      element t k =  t_(k)

fn :: main => ()
      main =
        sevens = Tensor[I64 * 3] with 7
        echo (element sevens 9)
R

# run PROGRAM WORD: its output in out, what it says as an error in err, its status in st
run() {
  if [ "$2" = asked ]; then RIDGUN_LIVE=1 timeout 60 "./$1" > out 2> err; else timeout 60 "./$1" > out 2> err; fi
  st=$?
}
targets=${TARGETS:-x86_64-linux x86_64-elf wasm32}
if ! command -v wasm2c > /dev/null 2>&1 || ! command -v cc > /dev/null 2>&1; then targets=${targets%wasm32}; echo "not run  wasm32: wasm2c or cc is not here"; fi
for t in $targets; do
  for p in none kept threads elements kinds ring leaves traps; do
    [ "$p $t" != "threads wasm32" ] || continue
    timeout 120 "$ridgunc" build $p.ridgun -o p --target "$t" --quiet > build.log 2>&1 || { bad "$t $p does not build: $(cat build.log)"; continue; }
    if [ "$t" = wasm32 ]; then mv p p.wasm; (cd "$repo" && timeout 300 sh tests/wasm/host-build.sh "$tmp/p.wasm" "$tmp/p") > build.log 2>&1 || { bad "$t $p: the host does not build it"; continue; }; fi
    run p plain; plain=$st; cp out plain.out; cp err plain.err
    run p asked
    case $p in
      none|kept|threads|elements|kinds) [ "$st" -eq 0 ] && [ ! -s err ] && cmp -s out $p.want || bad "$t $p: status $st, $(cat err), $(cat out)" ;;
      ring)
        [ "$plain" -eq 0 ] && [ ! -s plain.err ] && cmp -s plain.out ring.want || bad "$t ring, not asked: status $plain, $(cat plain.err)"
        [ "$st" -eq 1 ] && cmp -s out ring.want && grep -qx 'runtime error: blocks still alive at the end, held by no value: [1-9][0-9]*' err || bad "$t ring: an agent that holds itself is not told: status $st, $(cat err)" ;;
      leaves) [ "$st" -eq 3 ] && [ ! -s err ] && cmp -s out leaves.want || bad "$t leaves: status $st, $(cat err)" ;;
      traps) [ "$st" -eq "$plain" ] && [ "$st" -ne 0 ] && [ -s err ] && cmp -s err plain.err || bad "$t traps: status $st and $plain, $(cat err)" ;;
    esac
    rm -f p p.wasm
  done
done
# every runner of a case asks for the count
for f in tests/run_case.sh tests/runtime/run-cases-alone.sh; do
  grep -q 'RIDGUN_LIVE=1' "$repo/$f" || bad "$f runs a case and does not ask what it leaves"
done
[ "$failed" -eq 0 ] && echo "what a program leaves alive at its end is told, and what the runtime keeps is let go"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
