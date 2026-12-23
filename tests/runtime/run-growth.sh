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
# hidden by those before it. The rule is that of growth.sh: the step from 2n to 4n is under 2.4 times
# the step from n to 2n. A step under the floor is what any run does and is not judged: the line says
# so.
#   result: one line for each shape, with the stages asked; a stage over the rule is named with its
#   three counts.
# Not covered here: the peak of memory (the groups named above measure it); what `opt`, `llc` and
# `ld` cost; the run of the programs.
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
stages="2 3b 3d 4 5 6 7 8 9 10 10e"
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
# A union of n types, a constructor of each taken by a clause of its own.
unions() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "type M%d = C%d Int\n", i, i; printf "type Many = M0"; for (i = 1; i < n; i++) printf " | M%d", i; printf "\n\nfn :: told Many => Int\n"; for (i = 0; i < n; i++) printf "      told (C%d x) =  x + %d\n", i, i; printf "\n" }'; printf "$ends"'(told (C0 1))\n'; }
# Two unions at each level, each of the two of the level below: 2 to the n ways lead down.
levels() { awk -v n="$1" 'BEGIN { printf "type Fig = Fig Int\ntype Kiwi = Kiwi Int\ntype U0 = Fig | Kiwi\ntype V0 = Fig | Kiwi\n"; for (i = 1; i <= n; i++) printf "type U%d = U%d | V%d\ntype V%d = U%d | V%d\n", i, i - 1, i - 1, i, i - 1, i - 1; printf "\nfn :: told U%d => Int\n      told (Fig x) =  x\n      told (Kiwi x) =  x + 1\n\n", n }'; printf "$ends"'(told (Fig 1))\n'; }
# A function written in n declarations, each of one constructor.
declarations() { awk -v n="$1" 'BEGIN { printf "type Many = C0 Int"; for (i = 1; i < n; i++) printf " | C%d Int", i; printf "\n\n"; for (i = 0; i < n; i++) printf "fn :: told Many => Int\n      told (C%d x) =  x + %d\n\n", i, i }'; printf "$ends"'(told (C0 1))\n'; }
# Each type holds the next one, and the last a `mut` field: what the last holds, all of them do.
types() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "type T%d = h%d: T%d, g%d: Int\n", i, i, i + 1, i; printf "type T%d = mut h%d: Int\n\nfn :: run T0 => Int\n      run t =  g0 t\n\n", n, n }'; printf "$ends"'1\n'; }

# shape N of each at the size its runs start from.
sizes="clauses:1000 constructors:200 unions:200 levels:50 declarations:200 fields:100 parameters:50 parts:50 turns:50 loops:100 tensors:100 reads:200 values:250 functions:100 texts:500 reals:500 guards:250 nested:15 joined:500 applied:500 constants:1000 words:500 choices:100 changes:500 generics:100 types:250 comments:4000"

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
    s1=$((c2 - b2 - c1 + b1)); s2=$((c4 - b4 - c2 + b2))
    if [ "$s1" -lt "$floor" ] && [ "$s2" -lt $((24 * floor / 10)) ]; then quiet="$quiet $stage"
    elif [ $((10 * s2)) -lt $((24 * s1)) ]; then asked="$asked $stage"
    else over="$over; stage $stage: $((c1 - b1)) of its own at $n, $((c2 - b2)) at $((2 * n)), $((c4 - b4)) at $((4 * n))"; fi
    b1=$c1; b2=$c2; b4=$c4
  done
  rm -f "$tmp"/s*.ridgun
  if [ -z "$over" ]; then echo "ok    growth: $shape, from $n: every stage as the program (judged:$asked; under the floor:$quiet)"
  else echo "FAIL  growth: $shape, from $n:${over#;}"; failed=1; fi
done
[ "$failed" -eq 0 ] && echo "ok    every stage grows as the program in each of its shapes"
exit $failed
