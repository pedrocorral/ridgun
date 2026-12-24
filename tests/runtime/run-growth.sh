#!/bin/sh
# @tests TS-COMP-076
# aspect: speed, context
# Every stage grows as the program, whatever the program is long in (FR-COMP-047 points 11 to 13;
# FINDINGS E710, E712, E715). Why this group beside the shapes run-types.sh, run-lowering.sh,
# run-optimise.sh and run-lir.sh hold: each of those asks one stage of a few shapes, and the faults
# found on 2026-12-23 were all of a shape nobody had asked. Here one shape is long in one thing, and
# every stage is asked of all of them.
#
# A shape is a program of n of one thing: clauses, constructors, members of a union, levels of unions, declarations of
# one function, fields, parameters, parts of a
# pattern, parameters of a round, loops, new
# tensors, values let go, function values, texts, real sums, guards, choices one after another, changes of a
# mutable local, choices each in the one before, lists joined, calls each in the one before, texts of one
# length as values and as heads of clauses, calls of a generic function, types that
# hold one another, comments. The instructions the compiler runs are
# counted (growth.sh, `instructions`) for the dump of each stage at n, 2n and 4n. What a stage costs
# of its own is its count less that of the stage before it, so a stage that grows as the square is not
# hidden by those before it; the three writers of stage 10 (LLVM, the encoder, WebAssembly) each come
# after stage 9, none after another. The rule is that of growth.sh: the step from 2n to 4n is under 2.4 times
# the step from n to 2n. A step under the floor is what any run does and is not judged: the line says
# so.
#   result: one line for each shape, with the stages asked; a stage over the rule is named with its
#   three counts.
# Then the programs themselves (points 2, 12 and 13; FINDINGS E768 to E770): a list held in a value is made
# longer n times, and the value is asked for something else of it before, after, or in one way of a choice. A
# list that is copied each time makes the run grow as the square. One program holds every form, each run by its
# name, in its default build.
#   result: one line for each form, with the instructions of the run at n, 2n and 4n.
# Not covered here: the peak of memory (the groups named above measure it); what `opt`, `llc` and
# `ld` cost; the forms on the other targets (what copies is decided at stage 8, the same for all).
# Run from the repository root:  sh tests/runtime/run-growth.sh [shape...]    RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 8000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/growth.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
. "$repo/tests/runtime/growth.sh"
stages="2 3b 3d 4 5 6 7 8 9 10 10e 10w"
floor=60000000

ends='fn :: main => ()\n      main =  echo '

clauses() { awk -v n="$1" 'BEGIN { printf "fn :: pick Int => Int\n"; for (i = 0; i < n; i++) printf "      pick %d =  %d\n", i, (i * 7) % 1000; printf "      pick k =  k\n\n" }'; printf "$ends"'(pick (list len (cli args)))\n'; }
constructors() { awk -v n="$1" 'BEGIN { printf "type Many = C0 Int"; for (i = 1; i < n; i++) printf " | C%d Int", i; printf "\n\nfn :: told Many => Int\n"; for (i = 0; i < n; i++) printf "      told (C%d a) =  a + %d\n", i, i; printf "\n" }'; printf "$ends"'(told (C1 (list len (cli args))))\n'; }
fields() { awk -v n="$1" 'BEGIN { printf "type Wide = f0: Int"; for (i = 1; i < n; i++) printf ", f%d: Int", i; printf "\n\nfn :: made Int => Wide\n      made k =  Wide"; for (i = 0; i < n; i++) printf " k"; printf "\n\nfn :: summed Wide => Int\n      summed w =  (f0 w)"; for (i = 1; i < n; i++) printf " + (f%d w)", i; printf "\n\n" }'; printf "$ends"'(summed (made (list len (cli args))))\n'; }
parameters() { awk -v n="$1" 'BEGIN { printf "fn :: joined"; for (i = 0; i < n; i++) printf " Int"; printf " => Int\n      joined"; for (i = 0; i < n; i++) printf " p%d", i; printf " =  p0"; for (i = 1; i < n; i++) printf " + p%d", i; printf "\n\nfn :: main => ()\n      main =\n        k = list len (cli args)\n        echo (joined"; for (i = 0; i < n; i++) printf " k"; printf ")\n" }'; }
loops() { awk -v n="$1" 'BEGIN { printf "fn :: run Tensor[Int * 8] => Int\n      run x0 =\n"; for (i = 1; i <= n; i++) printf "        x%d_i = x%d_i + %d\n", i, i - 1, i; printf "        tensor sum x%d\n\n", n }'; printf "$ends"'(run (Tensor[Int * 8] with 1))\n'; }
tensors() { awk -v n="$1" 'BEGIN { printf "fn :: run Tensor[Int * 8] => Int\n      run x =\n"; for (i = 1; i <= n; i++) printf "        a%d_i = x_i * %d\n        s%d = tensor sum a%d\n", i, i, i, i; printf "        s1"; for (i = 2; i <= n; i++) printf " + s%d", i; printf "\n\n" }'; printf "$ends"'(run (Tensor[Int * 8] with 1))\n'; }
reads() { awk -v n="$1" 'BEGIN { printf "fn :: run Tensor[Int * 8] Tensor[Int * 8] => Int\n      run x y =\n        a_i = x_i"; for (i = 1; i < n; i++) printf " + %s_i", (i % 2 ? "y" : "x"); printf "\n        tensor sum a\n\n" }'; printf "$ends"'(run (Tensor[Int * 8] with 1) (Tensor[Int * 8] with 2))\n'; }
values() { awk -v n="$1" 'BEGIN { printf "type Two = Two Int Int | One Int\n\nfn :: turned Two => Two\n      turned (Two a b) =  Two (b + 1) a\n      turned (One a) =  Two a a\n\nfn :: told Two => Int\n      told (Two a b) =  a + b\n      told (One a) =  a\n\nfn :: run Two => Two\n      run v0 =\n"; for (i = 1; i <= n; i++) printf "        v%d = turned v%d\n", i, i - 1; printf "        v%d\n\n", n }'; printf "$ends"'(told (run (One (list len (cli args)))))\n'; }
functions() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => [Int]\n      run k =\n"; for (i = 1; i <= n; i++) printf "        a%d = [k, %d] map (x => x * k + %d)\n", i, i, i; printf "        a1"; for (i = 2; i <= n; i++) printf " :: a%d", i; printf "\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
texts() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => [String]\n      run k =\n        ["; for (i = 0; i < n; i++) printf "%s\"text %d of {k}\"", (i ? ", " : ""), i; printf "]\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
reals() { awk -v n="$1" 'BEGIN { printf "fn :: run Real => Real\n      run x =  x"; for (i = 1; i < n; i++) printf " %s %d.5", (i % 2 ? "+" : "*"), i % 9 + 1; printf "\n\n" }'; printf "$ends"'(run (int to real (list len (cli args))))\n'; }
guards() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        | k > %d => k + %d\n", 100000 - i, i; printf "        | otherwise => k\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# Choices each in the one before, each with a body of its own: what a stage carries through the statements
# around a statement, it carries n times.
nested() { awk -v n="$1" 'BEGIN { items = "k"; for (j = 1; j < 60; j++) items = items " + k"; printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "%" (8 + 2 * i) "s| k > %d =>\n", "", i; printf "%" (8 + 2 * n) "sk\n", ""; for (i = n - 1; i >= 0; i--) printf "%" (8 + 2 * i) "s| otherwise => %d + %s\n", "", i, items; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# Lists of one item joined, and calls each in the one before.
joined() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => [Int]\n      run k =\n        [k]"; for (i = 0; i < n; i++) printf " :: [k + %d]", i; printf "\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
applied() { awk -v n="$1" 'BEGIN { printf "fn :: grown [Int] => [Int]\n      grown xs =  xs :: [1]\n\nfn :: run Int => [Int]\n      run k =\n        "; for (i = 0; i < n; i++) printf "grown ("; printf "[k]"; for (i = 0; i < n; i++) printf ")"; printf "\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
# Texts of one length, no two the same: as values, and as the heads of clauses.
constants() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => [String]\n      run k =\n        ["; for (i = 0; i < n; i++) printf "%s\"w%d\"", (i ? ", " : ""), 100000 + i; printf "]\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
words() { awk -v n="$1" 'BEGIN { printf "fn :: told String => Int\n"; for (i = 0; i < n; i++) printf "      told \"w%d\" =  %d\n", 100000 + i, i; printf "      told s =  str len s\n\n" }'; printf "$ends"'(told "w100001")\n'; }
choices() { awk -v n="$1" 'BEGIN { printf "fn :: run (Maybe Int) Int => Int\n      run m k =\n"; for (i = 1; i <= n; i++) printf "        a%d = m ->\n          | Some x => x + %s\n          | Nothing => %d\n", i, (i > 1 ? "a" (i - 1) : "k"), i; printf "        a%d\n\n", n }'; printf "$ends"'(run (Some 1) (list len (cli args)))\n'; }
changes() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        mut t = k\n"; for (i = 1; i <= n; i++) printf "        t = t * 3 + %d\n", i; printf "        t\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
generics() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "type T%d = N%d Int\n\nfn :: put%d Int => [T%d]\n      put%d k =  doubled (N%d k)\n\n", i, i, i, i, i, i; printf "fn :: doubled A => [A]\n      doubled x =  [x, x]\n\nfn :: run Int => Int\n      run k =  0"; for (i = 0; i < n; i++) printf " + (list len (put%d k))", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
comments() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "-- line %d says what the next one says\n", i; printf "\n" }'; printf "$ends"'1\n'; }

# One constructor of n parts taken apart by a pattern, changed and made again, and taken apart again.
parts() { awk -v n="$1" 'BEGIN { l = ""; m = ""; t = ""; for (i = 0; i < n; i++) { l = l " p" i; m = m " (p" i " + 1)"; t = t (i ? " + p" : "p") i } printf "type Wide = Wide"; for (i = 0; i < n; i++) printf " Int"; printf "\n\nfn :: moved Wide => Wide\n      moved (Wide%s) =  Wide%s\n\nfn :: summed Wide => Int\n      summed (Wide%s) =  %s\n\nfn :: made Int => Wide\n      made k =  Wide", l, m, l, t; for (i = 0; i < n; i++) printf " k"; printf "\n\n" }'; printf "$ends"'(summed (moved (made (list len (cli args)))))\n'; }
# A function of n parameters that calls itself with each of them changed, or given in the place of another.
turns() { awk -v n="$1" 'BEGIN { printf "fn :: turned"; for (i = 0; i < n; i++) printf " Int"; printf " => Int\n      turned"; for (i = 0; i < n; i++) printf " p%d", i; printf " =\n        | p0 > 1000 => p1\n        | otherwise => turned (p0 + 1)"; for (i = 1; i < n; i++) printf (i % 2 ? " (p%d + 1)" : " p%d"), (i % 2 ? i : (i + 2) % n); printf "\n\nfn :: main => ()\n      main =\n        k = list len (cli args)\n        echo (turned"; for (i = 0; i < n; i++) printf " k"; printf ")\n" }'; }
# A choice of n conditions, with n lists alive that both of its ways take: each condition goes to one join.
holders() { awk -v n="$1" 'BEGIN { printf "fn :: chosen Int"; for (i = 0; i < n; i++) printf " [Int]"; printf " => [[Int]]\n      chosen k"; for (i = 0; i < n; i++) printf " p%d", i; printf " =\n        | k > 0"; for (i = 1; i < n; i++) printf " and k != %d", i; printf " => [p0"; for (i = 1; i < n; i++) printf ", p%d", i; printf "]\n        | otherwise => [p%d", n - 1; for (i = n - 2; i >= 0; i--) printf ", p%d", i; printf "]\n\nfn :: main => ()\n      main =\n        k = list len (cli args)\n        echo (list len (chosen k"; for (i = 0; i < n; i++) printf " [k]"; printf "))\n" }'; }
# n conditions, any of which chooses, with n lists alive that both ways take: two joins, met at each condition.
eithers() { holders "$1" | sed 's/ and k != / or k == /g'; }
# A union of n types, a constructor of each taken by a clause of its own.
unions() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "type M%d = C%d Int\n", i, i; printf "type Many = M0"; for (i = 1; i < n; i++) printf " | M%d", i; printf "\n\nfn :: told Many => Int\n"; for (i = 0; i < n; i++) printf "      told (C%d x) =  x + %d\n", i, i; printf "\n" }'; printf "$ends"'(told (C0 1))\n'; }
# Two unions at each level, each of the two of the level below: 2 to the n ways lead down.
levels() { awk -v n="$1" 'BEGIN { printf "type Fig = Fig Int\ntype Kiwi = Kiwi Int\ntype U0 = Fig | Kiwi\ntype V0 = Fig | Kiwi\n"; for (i = 1; i <= n; i++) printf "type U%d = U%d | V%d\ntype V%d = U%d | V%d\n", i, i - 1, i - 1, i, i - 1, i - 1; printf "\nfn :: told U%d => Int\n      told (Fig x) =  x\n      told (Kiwi x) =  x + 1\n\n", n }'; printf "$ends"'(told (Fig 1))\n'; }
# A function written in n declarations, each of one constructor.
declarations() { awk -v n="$1" 'BEGIN { printf "type Many = C0 Int"; for (i = 1; i < n; i++) printf " | C%d Int", i; printf "\n\n"; for (i = 0; i < n; i++) printf "fn :: told Many => Int\n      told (C%d x) =  x + %d\n\n", i, i }'; printf "$ends"'(told (C0 1))\n'; }
# Each type holds the next one, and the last a `mut` field: what the last holds, all of them do.
types() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "type T%d = h%d: T%d, g%d: Int\n", i, i, i + 1, i; printf "type T%d = mut h%d: Int\n\nfn :: run T0 => Int\n      run t =  g0 t\n\n", n, n }'; printf "$ends"'1\n'; }

# shape N of each at the size its runs start from.
sizes="clauses:1000 constructors:200 unions:200 levels:50 declarations:200 fields:100 parameters:50 parts:50 turns:100 holders:50 eithers:50 loops:100 tensors:100 reads:200 values:250 functions:100 texts:500 reals:500 guards:250 nested:15 joined:500 applied:500 constants:1000 words:500 choices:100 changes:500 generics:100 types:250 comments:4000"

each() { exec $under "$ridgunc" dump --stage "$stage" "$tmp/s$1.ridgun"; }

for pair in $sizes; do
  shape=${pair%:*}; n=${pair#*:}
  [ $# -eq 0 ] || case " $* " in *" $shape "*) ;; *) continue ;; esac
  over=""; asked=""; quiet=""; b1=0; b2=0; b4=0
  for k in 1 2 4; do $shape $((n * k)) > "$tmp/s$((n * k)).ridgun"; done
  said=$(timeout 120 "$ridgunc" check "$tmp/s$n.ridgun" 2>&1) || { echo "FAIL  growth: the program of $n $shape is refused: $(printf '%s' "$said" | head -c 300)"; failed=1; continue; }
  for stage in $stages; do
    c1=$(instructions each "$n"); c2=$(instructions each $((2 * n))); c4=$(instructions each $((4 * n)))
    case "$c1$c2$c4" in ''|*[!0-9]*) over="$over; stage $stage gave no measure ($c1, $c2, $c4)"; break ;; esac
    case $stage in 10*) b1=$l1; b2=$l2; b4=$l4 ;; esac
    s1=$((c2 - b2 - c1 + b1)); s2=$((c4 - b4 - c2 + b2))
    if [ "$s1" -lt "$floor" ] && [ "$s2" -lt $((24 * floor / 10)) ]; then quiet="$quiet $stage"
    elif [ $((10 * s2)) -lt $((24 * s1)) ]; then asked="$asked $stage"
    else over="$over; stage $stage: $((c1 - b1)) of its own at $n, $((c2 - b2)) at $((2 * n)), $((c4 - b4)) at $((4 * n))"; fi
    b1=$c1; b2=$c2; b4=$c4
    if [ "$stage" = 9 ]; then l1=$c1; l2=$c2; l4=$c4; fi
  done
  rm -f "$tmp"/s*.ridgun
  if [ -z "$over" ]; then echo "ok    growth: $shape, from $n: every stage as the program (judged:$asked; under the floor:$quiet)"
  else echo "FAIL  growth: $shape, from $n:${over#;}"; failed=1; fi
done

forms="field_after count_after count_before both_ways of_a_pair"
ran() { exec $under "$tmp/lists" "$form" "$1"; }
cat > "$tmp/lists.ridgun" <<'END'
type Row = rw_items: [Int], rw_open: Bool

fn :: field after Row Int => Row
      field after r x =
        more = (rw_items r) :: [x]
        | x % 2 == 0 => Row more True
        | otherwise => Row more (not (rw_open r))

fn :: count after ([Int], Int) Int => [Int] Int
      count after (xs, n) x =
        more = xs :: [x]
        | x % 2 == 0 => (more, n)
        | otherwise => (more, n + (list len xs))

fn :: count before Row Int => Row
      count before r x =
        n = list len (rw_items r)
        | n > 1000000000 => r
        | otherwise => r with rw_items = (rw_items r) :: [x]

fn :: both ways Row Int => Row
      both ways r x =
        | rw_open r => Row ((rw_items r) :: [x]) False
        | otherwise => Row ((rw_items r) :: [x + 1]) True

fn :: of a pair (Row, Int) Int => Row Int
      of a pair (r, n) x =
        next = (x % 2 == 0) ->
          | True => r with rw_items = (rw_items r) :: [x]
          | False => r
        (next, n + 1)

fn :: counted Int Int [Int] => [Int]
      counted n k acc =
        | k >= n => acc
        | otherwise => counted n (k + 1) (acc :: [k])

fn :: told Row => Int
      told r =  (rw_items r) ->
        | (x:_) => x + (list len (rw_items r))
        | [] => 0

fn :: run form String [Int] => Int
      run form form xs =  form ->
        | "field_after" => told (xs fold (acc x => field after acc x) (Row [] False))
        | "count_after" => second told (xs fold (acc x => count after acc x) ([], 0))
        | "count_before" => told (xs fold (acc x => count before acc x) (Row [] False))
        | "both_ways" => told (xs fold (acc x => both ways acc x) (Row [] False))
        | "of_a_pair" => first told (xs fold (acc x => of a pair acc x) (Row [] False, 0))
        | otherwise => 0

fn :: first told (Row, Int) => Int
      first told (r, n) =  (told r) + n

fn :: second told ([Int], Int) => Int
      second told (xs, n) =  (list len xs) + n

fn :: main => ()
      main =  (cli args) ->
        | (_:(form:(n:_))) => echo (run form form (counted (str to int n) 0 []))
        | otherwise => echo 0
END
wanted=""
for form in $forms; do
  if [ $# -eq 0 ]; then wanted="$wanted $form"; else case " $* " in *" $form "*) wanted="$wanted $form" ;; esac; fi
done
if [ -n "$wanted" ]; then
  said=$("$ridgunc" build "$tmp/lists.ridgun" -o "$tmp/lists" --quiet 2>&1) || { echo "FAIL  growth: the program of lists is refused: $(printf '%s' "$said" | head -c 300)"; failed=1; wanted=""; }
fi
for form in $wanted; do
  # What it prints is asked at a small size, so a form that did nothing is not taken for one that grows well.
  said=$(timeout 10 "$tmp/lists" "$form" 10 2>&1)
  case $said in ''|0|*[!0-9]*) echo "FAIL  growth: a list made longer, $form: 10 rounds print '$said'"; failed=1; continue ;; esac
  if grows "instructions ran" 20000 500000; then echo "ok    growth: a list made longer, $form: $grown"
  else echo "FAIL  growth: a list made longer, $form: $grown"; failed=1; fi
done
[ "$failed" -eq 0 ] && echo "ok    every stage grows as the program in each of its shapes, and each list in place"
exit $failed
