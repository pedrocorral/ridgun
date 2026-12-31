#!/bin/sh
# @seconds 3600
# @tests TS-COMP-076, TS-COMP-047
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
# tensors, values let go, function values, texts, real sums, guards, ways out of a round over places, rounds over places each going on to the next, choices one after another, choices that each give on the value of the one before, values one choice gives known or not, values built one inside another and function values applied one inside another, ways that each build a constructor and the choice on it after them, choices one inside another that are known only later, changes of a
# mutable local, values alive across a call of the function itself with as many calls, choices each in the one before, lists joined, calls each in the one before, texts of one
# length as values and as heads of clauses, calls of a generic function, types that
# hold one another, values each made of the one before, functions whose names share their words, the words of one name, axes of a tensor of texts, sums with as many
# values alive, functions each written with a guard, functions of one code in a library, each a root, functions each giving its range of a list on, functions that each offer a range, aliases of types, comments, lines of `||` each of the one before, each an act, and each waiting over as many statements. The instructions the compiler runs are
# counted (growth.sh, `instructions`) for the dump of each stage at n, 2n and 4n. What a stage costs
# of its own is its count less that of the stage before it, so a stage that grows as the square is not
# hidden by those before it; the three writers of stage 10 (LLVM, the encoder, WebAssembly) each come
# after stage 9, none after another. The rule is that of growth.sh: the step from 2n to 4n is under 2.4 times
# the step from n to 2n. A step under the floor is what any run does and is not judged: the line says
# so. A shape no stage of which stands above it is asked from twice its size, six times at most, and fails when none is judged. A shape with a stage over the rule is asked again from twice its size, twice at most, and the line says from
# which size it held. What a stage costs of its own is one run less another, and the one before writes a text of its
# own too, so at a small size the first step is short by what the two texts differ in. A square does not pass by it:
# for a cost of a n + b n^2 the second step over the first grows with n, so one that is over is over at every size
# above. Why not the size of the shape written higher by hand: it was, for two shapes, and a third came.
#   result: one line for each shape, with the stages asked; a stage over the rule is named with its
#   three counts.
# Then programs that do not build: n functions, each with a call of one name that is not there, as after a function is renamed;
# in the others names begin with the word of the call, so the error says the words that word goes on with: the names of the n
# functions, those of n modules of which the section sees two, and those two modules it sees have both.
# `check` says n errors, and all it does grows by the same rule: what an error asks of the program is made once (FINDINGS E850).
# And n operands of a type their call does not take, all in one function and each in its own (FINDINGS E1049).
# And n facts of one place put into the table of what a round knows and asked for, as `facts` (FINDINGS E1068).
#   result: one line for each, with the instructions at n, 2n and 4n.
# Then the programs themselves (points 2, 12 and 13; FINDINGS E768 to E770): a list held in a value is made
# longer n times, and the value is asked for something else of it before, after, or in one way of a choice. A
# list that is copied each time makes the run grow as the square. One program holds every form, each run by its
# name, in its default build.
#   result: one line for each form, with the instructions of the run at n, 2n and 4n.
# Not covered here: the peak of memory but for the rows of functions (the groups named above measure it); what `opt` and `llc`
# cost; the forms on the other targets (what copies is decided at stage 8, the same for all).
# Run from the repository root:  sh tests/runtime/run-growth.sh [--stage N] [shape...]    RIDGUNC=/path/to/ridgunc
# With --stage only that stage of the shapes is judged, each at its size, and only the one before it is asked besides: what a change of a pass runs before it is
# installed. A shape that asks little of that stage says so, and is not judged.
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/growth.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
. "$repo/tests/runtime/growth.sh"
stages="2 3b 3d 4 5 6 7 8 9 10 10e 10a 10w"
floor=60000000
only=""
if [ "${1:-}" = --stage ]; then
  only=${2:-}; case " $stages " in *" $only "*) ;; *) echo "FAIL  growth: there is no stage '$only'"; exit 1 ;; esac
  # The three writers of stage 10 each come after stage 9.
  stages=$(echo $stages | tr ' ' '\n' | awk -v only="$only" '$0 == only { if (n) print (only ~ /^10/ ? "9" : before); print; exit } { before = $0; n++ }')
  shift 2
fi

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
# A round over the places of a tensor with n ways out after its count, each the same at every place: it is read once, and asks them once a stretch.
ways() { awk -v n="$1" 'BEGIN { printf "fn :: raised Tensor[Int * n] Int Int Int => Int\n      raised t way k end =\n        | k >= end => 0\n"; for (i = 0; i < n; i++) printf "        | way == %d => %d\n", 100000 + i, i; printf "        | otherwise =>\n          t_(k) = t_(k) + 1\n          raised t way (k + 1) end\n\n" }'; printf "$ends"'(raised (Tensor[Int * 9]) (list len (cli args)) 0 9)\n'; }
# n rounds over the places of a tensor, each going on to the next at its end: each is closed once, after the one it calls, with its bounded copy (16 §2).
closings() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) { printf "fn :: raised%d Tensor[Int * n] Int Int => Int\n      raised%d t k end =\n        | k >= end => ", i, i; if (i) printf "raised%d t 0 end\n", i - 1; else printf "t_(0)\n"; printf "        | otherwise =>\n          t_(k) = t_(k) + %d\n          raised%d t (k + 1) end\n\n", i + 1, i } }'; awk -v n="$1" 'BEGIN { printf "fn :: main => ()\n      main =  echo (raised%d (Tensor[Int * 8] with 1) 0 8)\n", n - 1 }'; }
guards() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        | k > %d => k + %d\n", 100000 - i, i; printf "        | otherwise => k\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# Choices each in the one before, each with a body of its own: what a stage carries through the statements
# around a statement, it carries n times.
nested() { awk -v n="$1" 'BEGIN { items = "k"; for (j = 1; j < 60; j++) items = items " + k"; printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "%" (8 + 2 * i) "s| k > %d =>\n", "", i; printf "%" (8 + 2 * n) "sk\n", ""; for (i = n - 1; i >= 0; i--) printf "%" (8 + 2 * i) "s| otherwise => %d + %s\n", "", i, items; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# Lines of `||`: each of the one before; each a reading of the clock, so all are asked about the outside; and each waiting while as many statements act before its value is used.
chained() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        || k + 1 -> x0\n"; for (i = 1; i < n; i++) printf "        || x%d + %d -> x%d\n", i - 1, i, i; printf "        x%d\n\n", n - 1 }'; printf "$ends"'(run (list len (cli args)))\n'; }
clocked() { awk -v n="$1" 'BEGIN { printf "fn :: noted Int => Int\n      noted k =  (sys time ms) - k\n\nfn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        || noted (k + %d) -> a%d\n", i, i; printf "        a0"; for (i = 1; i < n; i++) printf " + a%d", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
waiting() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        || k * %d -> a%d\n", i + 2, i; for (i = 0; i < n; i++) printf "        echo %d\n", i; printf "        a0"; for (i = 1; i < n; i++) printf " + a%d", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# Lists of one item joined, and calls each in the one before.
joined() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => [Int]\n      run k =\n        [k]"; for (i = 0; i < n; i++) printf " :: [k + %d]", i; printf "\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
applied() { awk -v n="$1" 'BEGIN { printf "fn :: grown [Int] => [Int]\n      grown xs =  xs :: [1]\n\nfn :: run Int => [Int]\n      run k =\n        "; for (i = 0; i < n; i++) printf "grown ("; printf "[k]"; for (i = 0; i < n; i++) printf ")"; printf "\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
# Texts of one length, no two the same: as values, and as the heads of clauses.
constants() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => [String]\n      run k =\n        ["; for (i = 0; i < n; i++) printf "%s\"w%d\"", (i ? ", " : ""), 100000 + i; printf "]\n\n" }'; printf "$ends"'(list len (run (list len (cli args))))\n'; }
words() { awk -v n="$1" 'BEGIN { printf "fn :: told String => Int\n"; for (i = 0; i < n; i++) printf "      told \"w%d\" =  %d\n", 100000 + i, i; printf "      told s =  str len s\n\n" }'; printf "$ends"'(told "w100001")\n'; }
# A value of two parts, and one that may be none, each choice after the first giving on the one before or one made of its parts: each is given on through the
# joins after it, and none is made (FINDINGS E1218).
handings() { awk -v n="$1" 'BEGIN { printf "type Pair = left: Int, right: Int\n\nfn :: run Int => Int\n      run k =\n        p0 = Pair k 1\n"; for (i = 1; i <= n; i++) printf "        p%d =\n          | k %% %d == 0 => p%d\n          | otherwise => Pair (right p%d) ((left p%d) + %d)\n", i, i + 1, i - 1, i - 1, i - 1, i; printf "        (left p%d) + (right p%d)\n\n", n, n }'; printf "$ends"'(run (list len (cli args)))\n'; }
maybes() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        p0 =\n          | k > 5 => Some k\n          | otherwise => Nothing\n"; for (i = 1; i <= n; i++) printf "        p%d =\n          | k %% %d == 0 => p%d\n          | otherwise => p%d ->\n            | Some x => Some (x + %d)\n            | Nothing => Some %d\n", i, i + 1, i - 1, i - 1, i, i; printf "        p%d ->\n          | Some x => x\n          | Nothing => 0\n\n", n }'; printf "$ends"'(run (list len (cli args)))\n'; }
# What stage 8 settles on its one table of statements (FINDINGS E1245): a value only handed on through n joins; n values built one inside another and taken apart
# again; n function values each applied in the next; n ways that each build a constructor of their own, and the choice on it after them; and n choices one inside
# another, each on a value that is known only when the call that gives it was opened and the choice around it had been read.
given_on() { awk -v n="$1" 'BEGIN { printf "type Pair = left: Int, right: Int\n\nfn :: run Int => Int\n      run k =\n        q = Pair 1 k\n        p0 = Pair k 1\n"; for (i = 1; i <= n; i++) printf "        p%d =\n          | k %% %d == 0 => p%d\n          | otherwise => q\n", i, i + 1, i - 1; printf "        (left p%d) + (right p%d)\n\n", n, n }'; printf "$ends"'(run (list len (cli args)))\n'; }
folded() { awk -v n="$1" 'BEGIN { printf "type Nest = End Int | In Nest Int\n\nfn :: under Nest => Nest\n      under (In x _) =  x\n      under (End a) =  End a\n\nfn :: run Int => Int\n      run k =\n        x0 = End k\n"; for (i = 1; i <= n; i++) printf "        x%d = In x%d (k + %d)\n", i, i - 1, i; printf "        y0 = x%d\n", n; for (i = 1; i <= n; i++) printf "        y%d = under y%d\n", i, i - 1; printf "        y%d ->\n          | End a => a\n          | In _ b => b\n\n", n }'; printf "$ends"'(run (list len (cli args)))\n'; }
composed() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        f0 = (x => x + k)\n"; for (i = 1; i <= n; i++) printf "        f%d = (x => (f%d x) * %d)\n", i, i - 1, i + 1; printf "        f%d k\n\n", n }'; printf "$ends"'(run (list len (cli args)))\n'; }
sorted_out() { awk -v n="$1" 'BEGIN { printf "type Many = C0 Int"; for (i = 1; i < n; i++) printf " | C%d Int", i; printf "\n\nfn :: run Int => Int\n      run k =\n        t =\n"; for (i = 1; i < n; i++) printf "          | k == %d => C%d (k * %d)\n", i, i, i + 1; printf "          | otherwise => C0 k\n        t ->\n"; for (i = 0; i < n; i++) printf "          | C%d a => a + %d\n", i, i; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
known_after() { awk -v n="$1" 'BEGIN { printf "fn :: shown (Maybe Int) => Maybe Int\n      shown (Some x) =  Some (x + 1)\n      shown Nothing =  Nothing\n\nfn :: run (Maybe Int) Int => Int\n      run m k =\n"; for (i = 0; i < n; i++) { p = 8 + 4 * i; printf "%" p "sv%d = shown m\n%" p "sv%d ->\n%" (p + 2) "s| Some a%d =>\n", "", i, "", i, "", i }; printf "%" (8 + 4 * n) "sk", ""; for (i = 0; i < n; i++) printf " + a%d", i; printf "\n"; for (i = n - 1; i >= 0; i--) printf "%" (10 + 4 * i) "s| Nothing => %d\n", "", i; printf "\n" }'; printf "$ends"'(run (Some 1) (list len (cli args)))\n'; }
# One choice gives n values built in view or n that nobody knows built, and each is looked into after it: the jump asks one choice for each, one after another (E1219).
unknowns() { awk -v n="$1" 'BEGIN { printf "fn :: run"; for (i = 0; i < n; i++) printf " (Maybe Int)"; printf " Int => Int\n      run"; for (i = 0; i < n; i++) printf " a%d", i; printf " k =\n        b0"; for (i = 1; i < n; i++) printf ", b%d", i; printf " =\n          | k %% 2 == 0 => (Some k"; for (i = 1; i < n; i++) printf ", Some (k + %d)", i; printf ")\n          | otherwise => (a0"; for (i = 1; i < n; i++) printf ", a%d", i; printf ")\n"; for (i = 0; i < n; i++) printf "        c%d = b%d ->\n          | Some x => x + %d\n          | Nothing => %d\n", i, i, i, i + 3; printf "        c0"; for (i = 1; i < n; i++) printf " + c%d", i; printf "\n\nfn :: given Int => Maybe Int\n      given k =\n        | k > 3 => Some k\n        | otherwise => Nothing\n\nfn :: main => ()\n      main =\n        n = list len (cli args)\n        echo (run"; for (i = 0; i < n; i++) printf " (given %d)", i; printf " n)\n" }'; }
choices() { awk -v n="$1" 'BEGIN { printf "fn :: run (Maybe Int) Int => Int\n      run m k =\n"; for (i = 1; i <= n; i++) printf "        a%d = m ->\n          | Some x => x + %s\n          | Nothing => %d\n", i, (i > 1 ? "a" (i - 1) : "k"), i; printf "        a%d\n\n", n }'; printf "$ends"'(run (Some 1) (list len (cli args)))\n'; }
# n choices, each with a condition that computes a `||` line of its own on some of its ways, and all the lines read at the end: the code after each choice is written
# once, whatever ways lead to it, and copied for them only as far as it fits (06, *A join is written once*; 16 R27).
lines_held() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        a%d = k %% %d ->\n          | 0 => 1\n          | 1 and b%d > 3 => 2\n          | otherwise => 3\n", i, i + 2, i; printf "        a0 + b0"; for (i = 1; i < n; i++) printf " + a%d + b%d", i, i; printf "\n\n"; for (i = 0; i < n; i++) printf "        || k * %d -> b%d\n", i + 3, i; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n statements that each read a `||` line of their own, and one in four a line that reads the one before it: the places of the lines, what the
# code does to what they touch, and the joins after them are found in walks of the function, never one for each line (05, the place of each `||` line).
lines_placed() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        s0 = k\n"; for (i = 1; i <= n; i++) printf "        s%d = s%d * 3 + b%d%s\n", i, i - 1, i, (i % 4 ? "" : " + d" i); printf "        s%d\n\n        || k + 1 -> d0\n", n; for (i = 1; i <= n; i++) { printf "        || k * %d -> b%d\n", i + 2, i; if (i % 4 == 0) printf "        || d%d + 1 -> d%d\n", i - 4, i }; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n choices one inside another, each on a line of its own, and every line read again after them.
lines_nested() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        r = "; for (i = 0; i < n; i++) printf "(b%d > %d and (", i, i; printf "(k > 1)"; for (i = 0; i < n; i++) printf " != False))"; printf "\n        | r => b0"; for (i = 1; i < n; i++) printf " + b%d", i; printf "\n        | otherwise => b0\n\n"; for (i = 0; i < n; i++) printf "        || k * %d -> b%d\n", i + 3, i; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n choices one inside another, each of which changes a name of its own, and every name read again after them.
muts_nested() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        mut b%d = %d\n", i, i; printf "        r =\n"; for (i = 0; i < n; i++) printf "%" (10 + 2 * i) "s| k > %d =>\n%" (12 + 2 * i) "sb%d = k * %d\n", "", i, "", i, i + 3; printf "%" (12 + 2 * (n - 1)) "s1\n", ""; for (i = n - 1; i >= 0; i--) printf "%" (10 + 2 * i) "s| otherwise => %d\n", "", i; printf "        r + b0"; for (i = 1; i < n; i++) printf " + b%d", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n texts made above n choices one inside another, read in the innermost and nowhere after: each way out lets all of them go (FINDINGS E1265).
held_nested() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        a%d = \"n{k + %d}\"\n", i, i; for (i = 0; i < n; i++) printf "%" (8 + 2 * i) "s| k > %d =>\n", "", i; printf "%" (8 + 2 * n) "s(str len a0)", ""; for (i = 1; i < n; i++) printf " + (str len a%d)", i; printf "\n"; for (i = n - 1; i >= 0; i--) printf "%" (8 + 2 * i) "s| otherwise => %d\n", "", i; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n choices one inside another, the innermost of which reads n lines, all read again after them.
lines_deep() { awk -v n="$1" 'BEGIN { all = "b0"; for (i = 1; i < n; i++) all = all " + b" i; printf "fn :: run Int => Int\n      run k =\n        r =\n"; for (i = 0; i < n; i++) printf "%" (10 + 2 * i) "s| k > %d =>\n", "", i; printf "%" (10 + 2 * n) "s%s\n", "", all; for (i = n - 1; i >= 0; i--) printf "%" (10 + 2 * i) "s| otherwise => %d\n", "", i; printf "        r + %s\n\n", all; for (i = 0; i < n; i++) printf "        || k * %d -> b%d\n", i + 3, i; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n choices that each compute a line on one way, and a chain of n lines, the first of which reads all those and none of which is read.
lines_behind() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 0; i < n; i++) printf "        a%d = k %% %d ->\n          | 0 => 1\n          | 1 and b%d > 3 => 2\n          | otherwise => 3\n", i, i + 2, i; printf "        a0"; for (i = 1; i < n; i++) printf " + a%d", i; printf "\n\n"; for (i = 0; i < n; i++) printf "        || k * %d -> b%d\n", i + 3, i; printf "        || b0"; for (i = 1; i < n; i++) printf " + b%d", i; printf " -> c0\n"; for (i = 1; i < n; i++) printf "        || c%d + 1 -> c%d\n", i - 1, i; printf "\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
changes() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n        mut t = k\n"; for (i = 1; i <= n; i++) printf "        t = t * 3 + %d\n", i; printf "        t\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
generics() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "type T%d = N%d Int\n\nfn :: put%d Int => [T%d]\n      put%d k =  doubled (N%d k)\n\n", i, i, i, i, i, i; printf "fn :: doubled A => [A]\n      doubled x =  [x, x]\n\nfn :: run Int => Int\n      run k =  0"; for (i = 0; i < n; i++) printf " + (list len (put%d k))", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions written for any type, each asking the next, the last of which calls a name declared for two types: two copies of each, and what stands
# above a copy is n long at the end of the row.
copied_row() { awk -v n="$1" 'BEGIN { printf "fn :: after Int => Int\n      after k =  k + 1\n\nfn :: after String => String\n      after s =  s + \".\"\n\nfn :: row0 T => T\n      row0 x =  after x\n\n"; for (i = 1; i < n; i++) printf "fn :: row%d T => T\n      row%d x =  row%d x\n\n", i, i, i - 1 }'; printf "$ends"'(str join [int to str (row%d 1), row%d "a"] " ")\n' "$(($1 - 1))" "$(($1 - 1))"; }
# n functions, each written with a guard: many short lines that begin with one.
guarded() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: way%d Int => Int\n      way%d k =\n        | k > 3 => k\n        | otherwise => 7\n\n", i, i }'; printf "$ends"'(way1 7)\n'; }
comments() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "-- line %d says what the next one says\n", i; printf "\n" }'; printf "$ends"'1\n'; }

# n functions that each apply values they find in a list, and n values of so many arguments (FINDINGS E771).
applications() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: put%d [(Int => Int)] Int => Int\n      put%d (f:_) k =  f (k + %d)\n      put%d [] k =  k\n\n", i, i, i, i; printf "fn :: run Int => Int\n      run k =  0"; for (i = 0; i < n; i++) printf " + (put%d [(x => x * k + %d)] k)", i, i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# A row of functions, as many as n doubles from 1: each gives the next one of two functions that hold the one
# it was given, so the copies double with each function (16 R7, FR-COMP-047 AC-8: the cost follows the copies).
givers() { awk -v n="$1" 'BEGIN { m = 0; for (c = 1; c < n; c *= 2) m++; for (i = 0; i < m; i++) printf "fn :: lev%d (Int => Int) Int => Int\n      lev%d f k =\n        | k %% 2 == 0 => lev%d (x => (f x) + %d) (k / 2)\n        | otherwise => lev%d (x => (f x) * %d) (k / 2)\n\n", i, i, i + 1, i + 1, i + 1, i + 2; printf "fn :: lev%d (Int => Int) Int => Int\n      lev%d f k =  f k\n\nfn :: run Int => Int\n      run k =  lev0 (x => x + k) k\n\n", m, m }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions in a row, each too large to be opened where it is called, that give the next one function around
# what they were given: a copy for each.
wrapped() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: wrap%d (Int => Int) Int => Int\n      wrap%d f k =\n        g = (x => (f x) + %d)\n        | k > %d => wrap%d g (k - (f %d))\n        | otherwise => (wrap%d g (k + 1)) * (f k) + (k * k) %% (k + %d) - (k * %d) / (k + 7) + (k * %d) %% 31\n\n", i, i, i, i, i + 1, i, i + 1, i + 3, i + 5, i + 9; printf "fn :: wrap%d (Int => Int) Int => Int\n      wrap%d f k =  f k\n\nfn :: run Int => Int\n      run k =  wrap0 (x => x + k) k\n\n", n, n }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions in a row that hand on what they are given, and four callers that each give the first a function.
handers() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: hand%d (Int => Int) Int => Int\n      hand%d f k =\n        | k > %d => hand%d f (k - (f %d))\n        | otherwise => (hand%d f (k + 1)) * (f k) + (k * k) %% (k + %d) - (k * %d) / (k + 7) + (k * %d) %% 31\n\n", i, i, i, i + 1, i, i + 1, i + 3, i + 5, i + 9; printf "fn :: hand%d (Int => Int) Int => Int\n      hand%d f k =  f k\n\nfn :: run Int => Int\n      run k =  0", n, n; for (i = 0; i < 4; i++) printf " + (hand0 (x => x * k + %d) k)", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions in a row that hand on two functions, the first of which comes back to the one that calls the row: each copy
# joins that cycle, and asks for the next.
circles() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: hand%d (Int => Int) (Int => Int) Int => Int\n      hand%d f g k =\n        | k > %d => hand%d f g (k - (f %d))\n        | otherwise => (hand%d f g (k + 1)) * (g k) + (k * k) %% (k + %d) - (k * %d) / (k + 7) + (k * %d) %% 31\n\n", i, i, i, i + 1, i, i + 1, i + 3, i + 5, i + 9; printf "fn :: hand%d (Int => Int) (Int => Int) Int => Int\n      hand%d f g k =  (f k) + (g k)\n\nfn :: run Int => Int\n      run k =\n        | k < 1 => 0\n        | otherwise => hand0 (x => run (x / 2)) (x => x + k) k\n\n", n, n }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions in a row given one function, each of which has it from a pair another function gives back: known only
# once that call is opened and the pair taken apart.
handed() { awk -v n="$1" 'BEGIN { printf "fn :: paired (Int => Int) Int => (Int => Int) Int\n      paired f k =  (f, k + 1)\n\n"; for (i = 0; i < n; i++) printf "fn :: pass%d (Int => Int) Int => Int\n      pass%d f k =\n        g, m = paired f k\n        | k > %d => pass%d g (m - (g %d))\n        | otherwise => (pass%d g (m + 1)) * (g k) + (k * m) %% (k + %d) - (k * %d) / (k + 7) + (m * %d) %% 31\n\n", i, i, i, i + 1, i, i + 1, i + 3, i + 5, i + 9; printf "fn :: pass%d (Int => Int) Int => Int\n      pass%d f k =  f k\n\nfn :: run Int => Int\n      run k =  pass0 (x => x * k + 3) k\n\n", n, n }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n cycles of three functions, each gone only when what the one before gives is known: its call is opened then, the
# condition is known, and the call that closed the cycle is not reached.
cycles() { awk -v n="$1" 'BEGIN { printf "fn :: ring0 Int => Int\n      ring0 _ =  0\n\n"; for (i = 1; i <= n; i++) printf "fn :: ring%d Int => Int\n      ring%d k =\n        | (ring%d k) > 0 => turn%d (k - 1)\n        | otherwise => 0\n\nfn :: turn%d Int => Int\n      turn%d k =  (back%d (k + 1)) + (k * %d) %% 29\n\nfn :: back%d Int => Int\n      back%d k =  (ring%d k) + (k * %d) %% 31\n\n", i, i, i - 1, i, i, i, i, i + 5, i, i, i, i + 3; printf "fn :: run Int => Int\n      run k =  (ring%d k) + k\n\n", n }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions that each lead to a cycle that stays, and are on one with it until what the one before gives is known.
leads() { awk -v n="$1" 'BEGIN { printf "fn :: lead0 Int => Int Int\n      lead0 k =  (0, k)\n\n"; for (i = 1; i <= n; i++) printf "fn :: lead%d Int => Int Int\n      lead%d k =  (0, spin%d k)\n\nfn :: spin%d Int => Int\n      spin%d k =\n        a, b = lead%d k\n        | a > 0 =>\n          c, d = lead%d b\n          c + d\n        | k > 100 => b\n        | otherwise => spin%d (k + 1 + b %% %d)\n\n", i, i, i, i, i, i - 1, i, i, i + 2; printf "fn :: run Int => Int\n      run k =\n        a, b = lead%d k\n        a + b\n\n", n }'; printf "$ends"'(run (list len (cli args)))\n'; }
# One function that names n functions of its cycle, each of which leaves it only when a call is opened.
hub() { awk -v n="$1" 'BEGIN { printf "fn :: none Int => Int\n      none _ =  0\n\nfn :: asked Int => Int\n      asked k =  k"; for (i = 0; i < n; i++) printf " + (help%d k)", i; printf "\n\n"; for (i = 0; i < n; i++) printf "fn :: help%d Int => Int\n      help%d k =\n        | (none k) > 0 => asked (k - %d)\n        | otherwise => (k * %d) %% 31\n\n", i, i, i + 1, i + 3; printf "fn :: run Int => Int\n      run k =  asked k\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions in a row, each of which reads one item of a list at its last use and gives the range it holds on to the next, the last to the
# first: the walk of the range goes over each once, and what one gives on is asked of the next once.
takers() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: taker%d [String] Int Int => Int\n      taker%d xs i acc =\n        | i >= list len xs => acc\n        | otherwise => taker%d xs (i + 1) (acc + %d * (str len (xs[i])))\n\n", i, i, (i + 1) % n, i + 1 }'; printf "$ends"'(taker0 (["a", "b"] map (x => x + "c")) 0 0)\n'; }
# n functions in a chain, each of which goes over one list and then gives the next another whole, that nothing reads after: a turn of the
# lists gone over whole reads the functions the turn before wrote, not those that stood before it.
givers_on() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) { printf "fn :: hand%d [String] [String] Int Int => Int\n      hand%d xs ys i acc =\n        | i >= list len xs => ", i, i; if (i + 1 < n) printf "acc + (hand%d ys [\"n{acc}\"] 0 %d)", i + 1, i; else printf "acc + (list len ys)"; printf "\n        | otherwise => hand%d xs ys (i + 1) (acc + %d * (str len (xs[i])))\n\n", i, i + 1 } }'; printf "$ends"'(hand0 (["a", "b"] map (x => x + "c")) (["d"] map (x => x + "c")) 0 0)\n'; }
# One function that calls n functions, each of which goes over the same list from its first item to its last: what is asked of a function's calls
# is asked of those of it, not of all its callers make.
overs() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: over%d [String] Int Int => Int\n      over%d xs i acc =\n        | i >= list len xs => acc\n        | otherwise => over%d xs (i + 1) (acc + %d * (str len (xs[i])))\n\n", i, i, i, i + 1; printf "fn :: run Int => Int\n      run k =\n        xs = [\"a{k}\", \"b\"]\n        k"; for (i = 0; i < n; i++) printf " + (over%d xs 0 %d)", i, i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# n functions that each do the items of a list by pieces: where the handle of each range goes is followed through the calls once for the program,
# and not once for each function that offers one.
offers() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: work%d Int => Int\n      work%d x =  x * %d + 1\n\nfn :: spread%d Int => Int\n      spread%d k =  list len ([k, %d] ||map (x => work%d x))\n\n", i, i, i + 2, i, i, i, i; printf "fn :: run Int => Int\n      run k =  k"; for (i = 0; i < n; i++) printf " + (spread%d k)", i; printf "\n\n" }'; printf "$ends"'(run (list len (cli args)))\n'; }
# A list written with n tuples: the types of its items are met by one constraint, which each of the n unknowns in them wakes (FINDINGS E940).
tuples() { awk -v n="$1" 'BEGIN { printf "fn :: main => ()\n      main =  echo (list len ["; for (i = 0; i < n; i++) printf "%s(%d, \"t%d\")", (i > 0 ? ", " : ""), i, i % 100; printf "])\n" }'; }
# One cycle of n functions that comes apart one at a time: each names the next only until what the one before gives
# is known.
peels() { awk -v n="$1" 'BEGIN { printf "fn :: peel0 Int => Int\n      peel0 _ =  0\n\n"; for (i = 1; i <= n; i++) printf "fn :: peel%d Int => Int\n      peel%d k =\n        | (peel%d k) > 0 => peel%d (k - 1)\n        | otherwise => 0\n\n", i, i, i - 1, i + 1; printf "fn :: peel%d Int => Int\n      peel%d k =  (peel%d k) + k\n\nfn :: run Int => Int\n      run k =  peel%d k\n\n", n + 1, n + 1, n, n + 1 }'; printf "$ends"'(run (list len (cli args)))\n'; }
# A ring of n functions round which two facts go (FR-COMP-047 point 11): the one that writes the element of a tensor each of them is given, and gives
# back the list they are all given, stands last in the order they are written, or first. Only the functions that read what grew are asked again.
ringed() { ring_of "$1" up; }
ringed_back() { ring_of "$1" down; }
ring_of() { awk -v n="$1" -v way="$2" 'BEGIN { for (i = 0; i < n; i++) { to = (way == "up") ? (i + 1) % n : (i + n - 1) % n; last = (way == "up") ? n - 1 : 0; printf "fn :: ring%d Tensor[Int * 4] [Int] Int => [Int]\n      ring%d t xs k =\n", i, i; if (i == last) printf "        | k > 100000 => xs\n        | otherwise =>\n          t_(0) = k\n          ring%d t xs (k - 1)\n\n", to; else printf "        | k <= 0 => []\n        | otherwise => ring%d t xs (k - 1)\n\n", to } printf "fn :: main => ()\n      main =  echo (list len (ring1 (Tensor[Int * 4]) [1, 2] (list len (cli args))))\n" }'; }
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

# No `main`: what a library offers are the roots, and each function has the code of all the others.
twins() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: twin%d Int => [Int]\n      twin%d k =  [k, k + 1]\n\n", i, i }'; }

# A loop whose every round reads n places of one tensor, each a number further than its index: n facts of one place, told apart by what each
# says of it.
offsets() { awk -v n="$1" 'BEGIN { printf "fn :: over Tensor[Int] Int Int Int => Int\n      over t n i acc =\n        | i + %d >= n => acc\n        | otherwise => over t n (i + 1) (acc", n; for (i = 0; i < n; i++) printf " + (t[i + %d])", i; printf ")\n\n" }'; printf "$ends"'(over (Tensor[Int * 9000] with 1) 9000 0 0)\n'; }

# A chain of n operations of the processor, each the next with its operands turned, the last with code of its own on x64, and a loop that does the
# first: which copy of each a program needs is asked once for each.
chosen() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "arch :: mix%d Tensor[U64 * 2] Tensor[U64 * 2] => Tensor[U64 * 2]\n        mix%d a b =  mix%d b a\n\n", i, i, i + 1; printf "arch :: mix%d Tensor[U64 * 2] Tensor[U64 * 2] => Tensor[U64 * 2]\n        mix%d a b =  a_i xor b_i\n        mix%d a b on x64 =  cpu aesenc a b\n\nfn :: over Tensor[U64 * 2] Int => Tensor[U64 * 2]\n      over s k =\n        | k <= 0 => s\n        | otherwise => over (mix0 s s) (k - 1)\n\n", n, n, n }'; printf "$ends"'(over (group u64 [1, 2]) (list len (cli args)))\n'; }

# n functions whose names share their first ten words, and one function whose name has n words (FINDINGS E808): what reads a
# name looks at each of its words once, whatever the others share with it.
shared() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: take the long way round by the old stone t%d Int => Int\n      take the long way round by the old stone t%d k =  k + %d\n\n", i, i, i }'; printf "$ends"'(take the long way round by the old stone t1 7)\n'; }
spelled() { awk -v n="$1" 'BEGIN { name = "say"; for (i = 1; i < n; i++) name = name " w" i; printf "fn :: %s Int => Int\n      %s k =  k + 1\n\nfn :: main => ()\n      main =  echo (%s 7)\n", name, name, name }'; }
# A tensor of texts of n axes, made, written and read at one place (FINDINGS E811, E813): each axis is asked once.
axes() { awk -v n="$1" 'BEGIN { z = "1"; p = "k"; for (i = 1; i < n; i++) { z = z " * 1"; p = p ", k" } printf "fn :: run Int => String\n      run k =\n        t = Tensor[String * %s] with \"a\"\n        t_(%s) = \"b\"\n        t_(%s)\n\n", z, p, p }'; printf "$ends"'(run (str to int "0"))\n'; }
# n sums, each beside its entry, with n values alive from the first to the last (FINDINGS E807).
sums() { awk -v n="$1" 'BEGIN { printf "fn :: run Int => Int\n      run k =\n"; for (i = 1; i <= n; i++) printf "        a%d = k + %d\n", i, i; printf "        a1"; for (i = 2; i <= n; i++) printf " * a%d", i; printf "\n\n" }'; printf "$ends"'(run (str to int "3"))\n'; }

# n values, each made of the one before in its block (FINDINGS E816): a place made from a place costs one node, whatever
# number of them stand before it.
remade() { awk -v n="$1" 'BEGIN { printf "type Bag = bg_n: Int, bg_s: String\n\nfn :: run Bag Int => Int\n      run r0 k =\n"; for (i = 1; i <= n; i++) printf "        r%d = r%d with bg_n = (bg_n r%d) + k\n", i, i - 1, i - 1; printf "        bg_n r%d\n\n", n }'; printf "$ends"'(run (Bag 1 "a") (list len (cli args)))\n'; }

# n variables that each hold the tensor the next one holds, the last one set last, read by a `||` line of a block after them that sets none: what the last is given
# reaches them against the order they are written in.
variables() { awk -v n="$1" 'BEGIN { printf "fn :: run Tensor[Int * 8] Tensor[Int * 8] => Int\n      run t u =\n"; for (i = 0; i < n; i++) printf "        mut x%d = t\n", i; for (i = 0; i < n - 1; i++) printf "        x%d = x%d\n", i, i + 1; printf "        x%d = u\n        r =\n          a + b\n            || tensor sum x0 -> a\n            || tensor sum u -> b\n        r\n\n", n - 1 }'; printf "$ends"'(run (Tensor[Int * 8] with (list len (cli args))) (Tensor[Int * 8] with 2))\n'; }
# A list given on through n steps, each with a function written there: the value the first step gives stands in what each of the others gives its function.
stepped() { awk -v n="$1" 'BEGIN { printf "type Cell = mut held: Int\n\nfn :: run [Int] => [Int]\n      run xs =\n        xs"; for (i = 0; i < n; i++) printf "\n          -> map (x => x + %d)", i; printf "\n\n" }'; printf "$ends"'(list len (run [1, 2]))\n'; }
# n modules that each see one of forty names; n names two modules declare, one of them the section that reads them; and n modules that each see n names two
# others declare. The names of a program are held once, and a module holds which modules it sees (04, 3c).
seen_by() { awk -v n="$1" 'BEGIN { printf "module :: store\n\n"; for (i = 0; i < 40; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  k + %d\n\n", i, i, i; for (i = 0; i < n; i++) printf "module :: part%d\n\nimport store\n\nfn :: asked%d Int => Int\n      asked%d k =  pick f%d k\n\n", i, i, i, i % 40; printf "module :: main\n\nimport part0\n\n" }'; printf "$ends"'(asked0 (list len (cli args)))\n'; }
hidden() { awk -v n="$1" 'BEGIN { printf "module :: store\n\n"; for (i = 0; i < n; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  k\n\n", i, i; printf "module :: main\n\nimport store\n\n"; for (i = 0; i < n; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  k + 1\n\n", i, i }'; printf "$ends"'(pick f0 (list len (cli args)))\n'; }
seen_apart() { awk -v n="$1" 'BEGIN { for (m = 0; m < 2; m++) { printf "module :: store%d\n\n", m; for (i = 0; i < n; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  k + %d\n\n", i, i, m }; for (i = 0; i < n; i++) printf "module :: part%d\n\nimport store0\nimport store1\n\nfn :: asked%d Int => Int\n      asked%d k =  k + %d\n\n", i, i, i, i; printf "module :: main\n\nimport part0\n\n" }'; printf "$ends"'(asked0 (list len (cli args)))\n'; }
# Types of one module, each with an alias in another: an alias names its type and the constructor of the type's name.
aliases() { awk -v n="$1" 'BEGIN { printf "module :: boxes\n\n"; for (i = 0; i < n; i++) printf "type T%d = f%d: Int\n", i, i; printf "\nmodule :: main\n\nimport boxes\n\n"; for (i = 0; i < n; i++) printf "type U%d = boxes.T%d\n", i, i; printf "\n" }'; printf "$ends"'(boxes.f0 (U0 (list len (cli args))))\n'; }
# n lines of one function, or n functions of one line, each a call whose operand is of no type it takes: what was said is asked for before more is said.
unfit() { printf 'fn :: run Int => Int\n      run k =\n'; awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "        a%d = str len (k + %d)\n", i, i }'; printf '        a0\n\n'"$ends"'(run (list len (cli args)))\n'; }
unfit_each() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  str len (k + %d)\n\n", i, i, i }'; printf "$ends"'(pick f0 (list len (cli args)))\n'; }
# A function that calls itself and goes on after the call, with n values alive across it and n calls of a small function: the room of its level is found once, and each call
# is judged by itself (16 R23).
rooms() { awk -v n="$1" 'BEGIN { printf "fn :: small Int => Int\n      small x =  (x * 3) + 1\n\nfn :: deep Int => Int\n      deep 0 =  0\n      deep k =\n"; for (i = 0; i < n; i++) printf "        a%d = small (k + %d)\n", i, i; printf "        s0 = deep (k - 1)\n"; for (i = 0; i < n; i++) printf "        s%d = s%d + a%d\n", i + 1, i, i; printf "        s%d\n\n", n }'; printf "$ends"'(deep (list len (cli args)))\n'; }
strayed() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  pick gone k\n\n", i, i }'; printf "$ends"'(pick f0 (list len (cli args)))\n'; }
apart() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "module :: part%d\n\nfn :: pick f%d Int => Int\n      pick f%d k =  k\n\n", i, i, i; printf "module :: main\n\nimport part0\nimport part1\n\n"; for (i = 0; i < n; i++) printf "fn :: asked%d Int => Int\n      asked%d k =  pick gone k\n\n", i, i }'; printf "$ends"'(asked0 (list len (cli args)))\n'; }
both() { awk -v n="$1" 'BEGIN { for (m = 0; m < 2; m++) { printf "module :: part%d\n\n", m; for (i = 0; i < n; i++) printf "fn :: pick f%d Int => Int\n      pick f%d k =  k\n\n", i, i }; printf "module :: main\n\nimport part0\nimport part1\n\n"; for (i = 0; i < n; i++) printf "fn :: asked%d Int => Int\n      asked%d k =  pick gone k\n\n", i, i }'; printf "$ends"'(asked0 (list len (cli args)))\n'; }
missing() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: f%d Int => Int\n      f%d k =  gone thing k\n\n", i, i }'; printf "$ends"'(f0 (list len (cli args)))\n'; }

# n functions in a cycle, each given a value of five constructors by the one before, after some work every way needs: the copies of each are past twice its size, so each has its parameter left
# whole, and the cycle is asked again (16 R6).
left_whole() { awk -v n="$1" 'BEGIN { printf "type Held = Wa Int | Wb Int | Wc Int | Wd Int | We Int\n\n"; for (i = 0; i < n; i++) { j = (i + 1) % n; printf "fn :: step%d Held Int => Int\n      step%d h k =\n        a0 = k * %d + 7\n", i, i, i + 3; for (s = 1; s < 14; s++) printf "        a%d = (a%d xor k) * %d + %d\n", s, s - 1, s + 2, s; printf "        h ->\n          | Wa x => step%d (Wb (x + a13)) (k - 1)\n          | Wb x => step%d (Wc (x + a13)) (k - 1)\n          | Wc x => step%d (Wd (x + a13)) (k - 1)\n          | Wd x => step%d (We (x + a13)) (k - 1)\n          | We x and k > 0 => step%d (Wa (x + a13)) (k - 1)\n          | We x => x + a13\n\n", j, j, j, j, j }; }'; printf "$ends"'(step0 (Wa (list len (cli args))) 9)\n'; }

# n functions in a cycle, each of which is past twice its size only because of what the one before asks once its parameter is left whole: the tuple the last makes is known all along the row, and a
# function that takes its first value whole hands the tuple on in each of its ways. So one parameter leaves each time the cycle is asked, and what is asked again is who calls that function (16 R6).
left_along() { awk -v n="$1" 'BEGIN { printf "type Way = Wa Int | Wb Int | Wc Int\n\n"; for (i = 0; i < n; i++) { j = (i + 1) % n; last = (i == n - 1); printf "fn :: step%d Way (Int, Int) Int => Int\n      step%d h t k =\n        a, b = t\n        c = (k xor a) + b\n        h ->\n", i, i; for (w = 0; w < 2; w++) { v = w ? "b" : "a"; o = w ? "Wa" : "Wb"; printf "          | W%s x =>\n            %s0 = (x xor c) * %d\n", v, v, i + 3; for (s = 1; s < 12; s++) printf "            %s%d = (%s%d xor k) + %s%d * %d\n", v, s, v, s - 1, v, s - 1, s + 2; if (w == 1) printf "            | k == 0 => b11\n            | otherwise => step%d (%s b11) t (k - 1)\n", j, o; else if (last) printf "            | k > 90 => step%d (%s a11) (k, c) (k - 1)\n            | k > 80 => step%d (Wc a11) t (k - 1)\n            | otherwise => step%d (Wa a11) t (k - 1)\n", j, o, j, j; else printf "            step%d (%s a11) t (k - 1)\n", j, o } if (i == 0) { printf "          | Wc x =>\n            d0 = (x xor c) * 5\n"; for (s = 1; s < 12; s++) printf "            d%d = (d%d xor k) + d%d * %d\n", s, s - 1, s - 1, s + 2; printf "            d11\n\n" } else printf "          | Wc x => x + c\n\n" } }'; printf "$ends"'(step0 (Wa (list len (cli args))) (2, 3) 9)\n'; }

# shape N of each at the size its runs start from.
sizes="offsets:50 chosen:50 remade:300 shared:250 spelled:200 axes:25 sums:200 clauses:1000 constructors:200 unions:200 levels:50 declarations:200 fields:100 parameters:50 parts:50 turns:100 holders:50 eithers:50 loops:100 tensors:100 reads:200 values:250 functions:100 texts:500 reals:500 guards:250 ways:250 closings:50 nested:15 joined:500 applied:500 constants:1000 words:500 choices:100 ringed:100 ringed_back:100 handings:50 maybes:50 given_on:50 folded:100 composed:100 sorted_out:100 known_after:10 unknowns:25 lines_held:25 lines_placed:100 lines_nested:50 muts_nested:50 held_nested:50 changes:500 rooms:100 left_whole:20 left_along:20 generics:100 copied_row:100 twins:500 types:250 applications:250 givers:256 wrapped:32 handers:32 circles:32 handed:64 cycles:64 leads:64 hub:250 peels:250 takers:200 givers_on:100 overs:200 offers:25 tuples:1000 guarded:1000 variables:200 stepped:100 seen_by:400 hidden:400 seen_apart:200 aliases:500 comments:4000 chained:250 clocked:250 waiting:250"

each() { exec $under "$ridgunc" dump --stage "$stage" "$tmp/s$1.ridgun"; }

# The rule of growth changes no name of the script that asks, but `grown`: each name its file gives a value to is
# given one here, and holds it after.
cost_of() { echo $(($1 * 1000)); }
names_kept() (
  names=$(grep -oE '(^|[ ;(])[a-z_][a-z0-9_]*=|for [a-z_]+ in' "$repo/tests/runtime/growth.sh" | sed 's/^for //; s/ in$//; s/[ ;(=]//g' | sort -u | grep -vx grown)
  for name in $names; do case $name in name|names) ;; *) eval "$name=kept" ;; esac; done
  grows cost_of 100 1000 4 || exit 1
  for name in $names; do case $name in name|names) ;; *) eval "[ \"\$$name\" = kept ]" || { echo "$name"; exit 1; } ;; esac; done
)
if changed=$(names_kept); then echo "ok    the rule of growth keeps its names to itself"
else echo "FAIL  the rule of growth keeps its names to itself: ${changed:-a line did not pass}"; failed=1; fi

# Every stage of a shape at n, 2n and 4n: `asked`, the stages under the rule; `quiet`, those under the floor; `over`,
# those over it, with their counts; `lost`, a stage that gave no measure; `again`, the counts of a stage that was over
# at a smaller size (`doubted`), said whether it holds here or not.
judged() {
  over=""; asked=""; quiet=""; lost=""; again=""; b1=0; b2=0; b4=0
  for k in 1 2 4; do $1 $(($2 * k)) > "$tmp/s$(($2 * k)).ridgun"; done
  refused=$(timeout 120 "$ridgunc" check "$tmp/s$2.ridgun" 2>&1) || { lost=2; over="; the program is refused: $(printf '%s' "$refused" | head -c 300)"; return; }
  for stage in $stages; do
    c1=$(instructions each "$2"); c2=$(instructions each $((2 * $2))); c4=$(instructions each $((4 * $2)))
    case "$c1$c2$c4" in ''|*[!0-9]*) lost=$stage; over="$over; stage $stage gave no measure ($c1, $c2, $c4)"; break ;; esac
    case $stage in 10*) b1=$l1; b2=$l2; b4=$l4 ;; esac
    s1=$((c2 - b2 - c1 + b1)); s2=$((c4 - b4 - c2 + b2))
    counts="$((c1 - b1)) of its own at $2, $((c2 - b2)) at $((2 * $2)), $((c4 - b4)) at $((4 * $2)), a second step $(awk -v a="$s1" -v b="$s2" 'BEGIN { if (a > 0) printf "%.2f", b / a; else printf "none" }') times the first"
    case " $doubted " in *" $stage "*) again="$again; stage $stage: $counts" ;; esac
    if [ -n "$only" ] && [ "$stage" != "$only" ]; then :
    elif [ "$s1" -lt "$floor" ] && [ "$s2" -lt $((24 * floor / 10)) ]; then quiet="$quiet $stage"
    elif [ $((10 * s2)) -lt $((24 * s1)) ]; then asked="$asked $stage"
    else over="$over; stage $stage: $counts"; doubted="$doubted $stage"; fi
    b1=$c1; b2=$c2; b4=$c4
    if [ "$stage" = 9 ]; then l1=$c1; l2=$c2; l4=$c4; fi
  done
  rm -f "$tmp"/s*.ridgun
}

[ -z "$only" ] || [ $# -gt 0 ] || set -- $(printf '%s\n' $sizes | sed 's/:.*//')
for pair in $sizes; do
  shape=${pair%:*}; n=${pair#*:}
  [ $# -eq 0 ] || case " $* " in *" $shape "*) ;; *) continue ;; esac
  said=""; judge=0; doubted=""; raised=0; size=$n
  while :; do
    judged "$shape" "$size"
    if [ -z "$over$asked$only" ] && [ "$raised" -lt 6 ]; then raised=$((raised + 1)); size=$((2 * size)); continue; fi
    judge=$((judge + 1))
    said="$said, from $size:"
    if [ -z "$over" ]; then said="$said every stage as the program (judged:$asked; under the floor:$quiet)$again"; break; fi
    said="$said${over#;}"
    [ -z "$lost" ] && [ "$judge" -lt 3 ] || break
    size=$((2 * size))
  done
  [ -n "$over$asked$only" ] || { over=none; said=", from $size: no stage stands above the floor, so nothing is judged"; }
  # A shape that held at a larger size than its own is no plain line: it says so with the counts of each size, and
  # the gate names it in its report.
  if [ -z "$over" ] && [ "$judge" -gt 1 ]; then echo "ok    growth: $shape, asked $judge times$said"
  elif [ -z "$over" ]; then echo "ok    growth: $shape$said"
  else echo "FAIL  growth: $shape$said"; failed=1; fi
done

# Two shapes that are measured and not judged: what they cost is over the rule, said so in 05 (the place of each `||` line, its cost), and their
# counts are kept in FINDINGS (E1227). A shape that is refused, or gives no measure, fails.
for pair in lines_deep:25 lines_behind:25; do
  shape=${pair%:*}; n=${pair#*:}; doubted=""
  [ $# -eq 0 ] || case " $* " in *" $shape "*) ;; *) continue ;; esac
  judged "$shape" "$n"
  if [ -n "$lost" ]; then echo "FAIL  growth: $shape, from $n:${over#;}"; failed=1
  else echo "seen  growth: $shape, from $n:${over:- no stage over the rule} (as the program:$asked; under the floor:$quiet)"; fi
done

# A program refused: every use of the name, and every operand of no type its call takes, is said, and the status is 1.
checked() { exec $under "$ridgunc" check "$tmp/m$1.ridgun"; }
refused_cost() { "$shape" "$1" > "$tmp/m$1.ridgun"; run_status=1; instructions checked "$1"; }
for shape in missing strayed apart both unfit unfit_each; do
  [ $# -eq 0 ] || case " $* " in *" $shape "*) ;; *) continue ;; esac
  case $shape in unfit*) fault="no declaration of this name takes"; what="operands of no type the call takes" ;;
    *) fault="no name of the scope reads from '[a-z]*' here"; what="uses of a name that is not there" ;; esac
  "$shape" 1000 > "$tmp/m1000.ridgun"
  said=$(timeout 120 "$ridgunc" check "$tmp/m1000.ridgun" 2>&1 | grep -c "$fault")
  if [ "$said" -ne 1000 ]; then echo "FAIL  growth: $shape, 1000 $what: $said errors"; failed=1
  elif grows refused_cost 1000 500000000; then echo "ok    growth: $shape, $what: $grown"
  else echo "FAIL  growth: $shape, $what: $grown"; failed=1; fi
  rm -f "$tmp"/m*.ridgun
done

# What strict mode asks beside, of a list written with n tuples: which parts of a node are written inside it is asked once for the node (FINDINGS E1181).
strictly() { tuples "$1" > "$tmp/t$1.ridgun"; exec $under "$ridgunc" check --strict "$tmp/t$1.ridgun"; }
if [ $# -eq 0 ] || case " $* " in *" strictly "*) true ;; *) false ;; esac; then
  if grows "instructions strictly" 4000 "$floor"; then echo "ok    growth: strict mode, a list written with n tuples: $grown"
  else echo "FAIL  growth: strict mode, a list written with n tuples: $grown"; failed=1; fi
  rm -f "$tmp"/t*.ridgun
fi

# The rows of functions: with four times the copies, the run up to stage 8 costs less than five times the
# instructions and less than five times the peak of memory (FR-COMP-047 AC-8).
stage=8
row_of() { $shape "$1" > "$tmp/s$1.ridgun"; each "$1"; }
rounds_of() { $shape "$1" > "$tmp/s$1.ridgun"; "$ridgunc" steps "$tmp/s$1.ridgun" 2>/dev/null | sed -n 's/^copies made: .*; \([0-9]*\) rounds, .*/\1/p'; }
copies_of() { $shape "$1" > "$tmp/s$1.ridgun"; "$ridgunc" steps "$tmp/s$1.ridgun" 2>/dev/null | sed -n 's/^copies made: \([0-9]*\) for a function given, .*/\1/p'; }
# What stage 8 costs of the shape at n and at 4n, of the things named.
fourfold() {
  for cost in instructions peak_kb; do
    few=$($cost row_of "$n"); many=$($cost row_of $((4 * n)))
    if [ "${few:-0}" -gt 0 ] && [ "${many:-0}" -gt 0 ] && [ "$many" -lt $((5 * few)) ]; then echo "ok    growth: $shape, 4 times the $1: $cost $few, then $many, under 5 times"
    else echo "FAIL  growth: $shape, 4 times the $1: $cost ${few:-none}, then ${many:-none}, not under 5 times"; failed=1; fi
  done
  rm -f "$tmp"/s*.ridgun
}
for pair in givers:256 wrapped:64 handers:64 circles:64 handed:256 cycles:256 leads:128 hub:250 peels:250 offers:25; do
  shape=${pair%:*}; n=${pair#*:}
  [ $# -eq 0 ] || case " $* " in *" $shape "*) ;; *) continue ;; esac
  # The rounds of `open all` are as many whatever the row is long: one walk of the queue makes its copies.
  few=$(rounds_of "$n"); many=$(rounds_of $((4 * n)))
  if [ "${few:-0}" -gt 0 ] && [ "${many:-0}" -gt 0 ] && [ "$many" -le "$few" ]; then echo "ok    growth: $shape, 4 times the copies: $few rounds, then $many"
  else echo "FAIL  growth: $shape, 4 times the copies: ${few:-no} rounds, then ${many:-none}"; failed=1; fi
  # A function is copied for a value once it is known whole, not for each part of it known so far.
  few=$(copies_of "$n"); many=$(copies_of $((4 * n)))
  if [ -n "$few" ] && [ -n "$many" ] && [ "$many" -le $((5 * few)) ]; then echo "ok    growth: $shape, 4 times the row: $few copies for a function given, then $many"
  else echo "FAIL  growth: $shape, 4 times the row: ${few:-no} copies for a function given, then ${many:-none}, over 5 times"; failed=1; fi
  fourfold copies
done
# 16 functions in a row, whose copies double with each (`givers` of 65536), built with the memory of a small machine: it is built, with copies up to
# that memory and calls from there on; `steps` names what was left, and the program gives what it says (16 R7, FINDINGS E1231).
if [ $# -eq 0 ] || case " $* " in *" crowded "*) true ;; *) false ;; esac; then
  givers 65536 > "$tmp/r.ridgun"
  small() { ( ulimit -v 1000000; timeout 60 "$ridgunc" "$@" 2>&1 ); }
  given() { awk -v k="$1" 'BEGIN { v = k; for (i = 0; i < 16; i++) { if (k % 2 == 0) v += i + 1; else v *= i + 2; k = int(k / 2) } print v }'; }
  said=$(small build "$tmp/r.ridgun" -o "$tmp/r" --quiet); rc=$?
  if [ $rc -ne 0 ]; then echo "FAIL  growth: crowded, 16 functions whose copies double: status $rc, $said"; failed=1
  else
    wrong=""
    # The first of the arguments of a program is its own name, so with k words after it the row is given k + 1.
    for k in 0 1 5 10; do got=$(timeout 10 "$tmp/r" $(seq "$k") 2>&1); must=$(given "$((k + 1))"); [ "$got" = "$must" ] || wrong="$wrong; of $k it prints '$got', not $must"; done
    if [ -z "$wrong" ]; then echo "ok    growth: crowded, 16 functions whose copies double are built and give what they say"
    else echo "FAIL  growth: crowded, 16 functions whose copies double$wrong"; failed=1; fi
  fi
  small steps "$tmp/r.ridgun" > "$tmp/r.steps"; made=$(sed -n 's/^copies made: \([0-9]*\) for a function given.*/\1/p' "$tmp/r.steps"); left=$(grep -c '^not copied: .* for .*: the copies reached the [0-9]* MB' "$tmp/r.steps")
  if [ "${made:-0}" -gt 0 ] && [ "${left:-0}" -gt 0 ]; then echo "ok    growth: crowded, $made copies made and $left left, each named"
  else echo "FAIL  growth: crowded, ${made:-no} copies made and ${left:-none} left: $(tail -n 3 "$tmp/r.steps")"; failed=1; fi
  rm -f "$tmp"/r*
fi
# And the lines of `||`, 500 and 2 000 in one function, which every stage up to 8 reads (FINDINGS E1168).
for pair in chained:500 clocked:500 waiting:500; do
  shape=${pair%:*}; n=${pair#*:}
  [ $# -eq 0 ] || case " $* " in *" $shape "*) ;; *) continue ;; esac
  fourfold lines
done

# `ridgunc operations` of n functions that each call the next one (FINDINGS E810): each is named once, each call read once.
operations() { awk -v n="$1" 'BEGIN { for (i = 0; i < n; i++) printf "fn :: op%d Int => Int\n      op%d k =  op%d (k + %d)\n\n", i, i, i + 1, i; printf "fn :: op%d Int => Int\n      op%d k =  k\n\n", n, n }' > "$tmp/o$1.ridgun"; exec $under "$ridgunc" operations --called "$tmp/o$1.ridgun"; }
if [ $# -eq 0 ] || case " $* " in *" operations "*) true ;; *) false ;; esac; then
  if grows "instructions operations" 500 "$floor"; then echo "ok    growth: the operations of n functions that call one another: $grown"
  else echo "FAIL  growth: the operations of n functions that call one another: $grown"; failed=1; fi
fi

# The table of what a round knows, by itself: n facts of one place at n offsets, each put in and asked for (FINDINGS E1068). The shape `offsets`
# asks the same of a whole program and does not show it: reading a place costs so much beside it that a walk of the facts is a fifth of the
# stage at 800 places, and grows with the rest.
known() { exec $under "$tmp/facts" "$1"; }
if [ $# -eq 0 ] || case " $* " in *" facts "*) true ;; *) false ;; esac; then
  if ! said=$("$ridgunc" build "$repo/src/test/ridgun/facts of one place.ridgun" -o "$tmp/facts" --quiet 2>&1); then echo "FAIL  growth: the program of facts is refused: $said"; failed=1
  elif said=$(timeout 60 "$tmp/facts" 1000 2>&1); [ "$said" != 1000 ]; then echo "FAIL  growth: of 1000 facts of one place $said are found"; failed=1
  elif grows "instructions known" 1000 4000000; then echo "ok    growth: facts, n of one place each at its own offset: $grown"
  else echo "FAIL  growth: facts, n of one place each at its own offset: $grown"; failed=1; fi
fi

forms="field_after count_after count_before both_ways of_a_pair by_a_function in_two_records by_a_fold"
ran() { exec $under "$tmp/lists" "$form" "$1"; }
cat > "$tmp/lists.ridgun" <<'END'
type Row = rw_items: [Int], rw_open: Bool
type Around = ar_row: Row, ar_seen: Int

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

fn :: longer [Int] Int => [Int]
      longer xs x =
        | x < 0 => xs
        | otherwise => xs :: [x]

fn :: by a function Row Int => Row
      by a function r x =
        more = longer (rw_items r) x
        | x % 2 == 0 => Row more True
        | otherwise => Row more (not (rw_open r))

fn :: in two records Around Int => Around
      in two records a x =
        more = (rw_items (ar_row a)) :: [x]
        | x % 2 == 0 => Around (Row more True) (ar_seen a)
        | otherwise => Around (Row more (rw_open (ar_row a))) ((ar_seen a) + 1)

-- The list goes through a fold inside the fold that makes it.
fn :: by a fold Row Int => Row
      by a fold r x =  r with rw_items = [x] fold (acc y => acc :: [y + x]) (rw_items r)

-- A fold of a function the build does not know, which no form calls: it changes none of them (FINDINGS E771).
fn :: total by [A] (A => Int) => Int
      total by xs key =  xs fold (m x => m + (key x)) 0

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
        | "by_a_function" => told (xs fold (acc x => by a function acc x) (Row [] False))
        | "by_a_fold" => told (xs fold (acc x => by a fold acc x) (Row [] False))
        | "any_function" => list len ([(x => x + 1), (x => x * (list len xs))] map (k => total by xs k))
        | "in_two_records" => told (ar_row (xs fold (acc x => in two records acc x) (Around (Row [] False) 0)))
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
  said=$("$ridgunc" build "$tmp/lists.ridgun" -o "$tmp/lists" --quiet 2>&1) || { echo "FAIL  growth: the program of lists is refused: $(printf '%s' "$said")"; failed=1; wanted=""; }
fi
for form in $wanted; do
  # What it prints is asked at a small size, so a form that did nothing is not taken for one that grows well.
  said=$(timeout 10 "$tmp/lists" "$form" 10 2>&1)
  case $said in ''|0|*[!0-9]*) echo "FAIL  growth: a list made longer, $form: 10 rounds print '$said'"; failed=1; continue ;; esac
  if grows "instructions ran" 20000 500000; then echo "ok    growth: a list made longer, $form: $grown"
  else echo "FAIL  growth: a list made longer, $form: $grown"; failed=1; fi
done
# A list of n pairs compared with itself n times, in a function of any type, in one it is handed on to, and where its type is known
# (FINDINGS E940): two values with no real are equal when they are the same, so a comparison ends at the block both share.
cat > "$tmp/alike.ridgun" <<'END'
fn :: alike A A => Bool
      alike a b =  a == b

fn :: handed A A => Bool
      handed a b =  alike (a, 1) (b, 1)

fn :: compared String [(Int, String)] => Bool
      compared who xs =  who ->
        | "any" => alike xs xs
        | "handed" => handed xs xs
        | otherwise => xs == xs

fn :: told String [(Int, String)] Int Int => Int
      told _ _ 0 acc =  acc
      told who xs k acc =  (compared who xs) ->
        | True => told who xs (k - 1) (acc + 1)
        | False => told who xs (k - 1) acc

fn :: rows Int [(Int, String)] => [(Int, String)]
      rows 0 acc =  acc
      rows n acc =  rows (n - 1) (acc :: [(n, "t{n}")])

fn :: main => ()
      main =  (cli args) ->
        | (_:(who:(n:_))) => echo (told who (rows (str to int n) []) (str to int n) 0)
        | otherwise => echo 0
END
wanted=""
for who in any handed known; do
  if [ $# -eq 0 ]; then wanted="$wanted $who"; else case " $* " in *" $who "*) wanted="$wanted $who" ;; esac; fi
done
if [ -n "$wanted" ]; then
  said=$("$ridgunc" build "$tmp/alike.ridgun" -o "$tmp/alike" --quiet 2>&1) || { echo "FAIL  growth: the program that compares is refused: $(printf '%s' "$said")"; failed=1; wanted=""; }
fi
met() { exec $under "$tmp/alike" "$who" "$1"; }
for who in $wanted; do
  said=$(timeout 10 "$tmp/alike" "$who" 10 2>&1)
  [ "$said" = 10 ] || { echo "FAIL  growth: a list compared with itself, its type $who: 10 rounds print '$said'"; failed=1; continue; }
  if grows "instructions met" 20000 500000; then echo "ok    growth: a list compared with itself as often as it is long, its type $who: $grown"
  else echo "FAIL  growth: a list compared with itself as often as it is long, its type $who: $grown"; failed=1; fi
done
# A tensor of n by n texts whose n rows are read, each written at one place and let go (FINDINGS E813): a row is a tensor of its
# own, so the peak is that of the tensor and one row, and the whole costs what its elements do.
cat > "$tmp/rows.ridgun" <<'END'
fn :: rows read Tensor[String * r * c] Int Int => Int
      rows read _ 0 acc =  acc
      rows read t k acc =
        row = t[k - 1]
        row_(0) = "written"
        rows read t (k - 1) (acc + (str len row_(0)) + (str len t_(k - 1, 0)))

-- The first k rows of a tensor of n by n texts, read.
fn :: table read Int Int => Int
      table read n k =
        t = Tensor[String * n * n] with "a"
        rows read t k 0

fn :: main => ()
      main =  (cli args) ->
        | (_:("made":(n:_))) => echo (table read (str to int n) 1)
        | (_:(_:(n:_))) => echo (table read (str to int n) (str to int n))
        | otherwise => echo 0
END
made() { exec $under "$tmp/rows" made "$1"; }
read_all() { exec $under "$tmp/rows" read "$1"; }
if [ $# -eq 0 ] || case " $* " in *" rows "*) true ;; *) false ;; esac; then
  said=$("$ridgunc" build "$tmp/rows.ridgun" -o "$tmp/rows" --quiet 2>&1) || said="refused: $said"
  [ -x "$tmp/rows" ] && said=$(timeout 10 "$tmp/rows" read 10 2>&1)
  if [ "$said" = 80 ]; then
    one=$(peak_kb made 1000); all=$(peak_kb read_all 1000)
    if [ "${one:-0}" -gt 0 ] && [ "${all:-0}" -gt 0 ] && [ "$all" -lt $((one + 1024)) ]; then echo "ok    growth: a tensor of 1000 by 1000 texts peaks at $one KB with one row read, at $all with all"
    else echo "FAIL  growth: a tensor of 1000 by 1000 texts peaks at ${one:-none} KB with one row read, at ${all:-none} with all, 1024 KB more or over"; failed=1; fi
    few=$(instructions read_all 500); many=$(instructions read_all 1000)
    if [ "${few:-0}" -gt 0 ] && [ "${many:-0}" -gt 0 ] && [ $((10 * many)) -lt $((48 * few)) ]; then echo "ok    growth: 4 times the elements read by rows: $few instructions, then $many"
    else echo "FAIL  growth: 4 times the elements read by rows: ${few:-none} instructions, then ${many:-none}, not under 4.8 times"; failed=1; fi
  else echo "FAIL  growth: ten rows read and written print '$(printf '%s' "$said")', not 80"; failed=1; fi
fi

[ "$failed" -eq 0 ] && echo "ok    every stage grows as the program in each of its shapes, and each list in place"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
