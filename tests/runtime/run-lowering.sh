#!/bin/sh
# @seconds 3600
# @tests TS-COMP-069
# aspect: result, errors, context, neighbours, speed, memory
# Stage 7, the lowering of T to M (middle/lower, design 06 and 13), through `ridgunc dump --stage 7`,
# which prints each unit of M, then the diagnostics of every stage up to 6 and the faults the
# verifier of M finds:
#   result:     clauses are one decision tree whose arms are joins; a guard that fails goes on to
#               the line below; a call in the last place is a tail call, and so is a call whose
#               value is given back at once (16 R1, which the verifier checks); `||` lines are grouped by
#               their data, a group of several run by one call of the runtime with a lambda for each
#               line; a line that only some ways use is computed on those ways, and the code after them is
#               written once for each set of lines the ways come with, and says how often; a quota is entered, its body bound, left; a lambda takes the locals it reads
#               first; a pattern of a `Let` takes the value apart before the rest; a record made
#               again keeps the parts it reads, in the order of its fields with those an expansion
#               adds; an `idem` function has its wrapper, an `arch` function a unit for its variant;
#               a function value is given as many arguments as its type has: given fewer, it is a
#               function value of the rest (a unit that waits for them); given more, its result
#               is applied to the rest; a type with no parameter is given none;
#   errors:     a program stage 5 refuses is said once with status 1, and the lowering adds nothing;
#   context:    a `mut` local set in the arms of a choice reaches the code after it through the join;
#               a call that is not the last is bound, never a tail call;
#   neighbours: every case of tests/cases that builds gives M with no fault and status 0;
#   speed, memory: a program of n functions, each a choice over a type of three constructors that
#               calls the next, n = 1 000, 2 000 and 4 000: the instructions and the peak of the
#               dump grow as n or n log n (FR-COMP-047 points 11 to 13).
# Not covered here: targets (M is the same for every target; stage 9 and the back end read them).
# Run from the repository root:  sh tests/runtime/run-lowering.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/lowering.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    lowering: $1"; }
bad() { echo "FAIL  lowering: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"
. "$repo/tests/runtime/every-case.sh"

# dumped <file>: M and the diagnostics of a source, then its status.
dumped() { (ulimit -v 3000000; timeout 30 "$ridgunc" dump --stage 7 "$1" 2>&1; echo "rc=$?"); }

. "$repo/tests/runtime/shown.sh"

cat > "$tmp/shapes.ridgun" <<'PYEND'
type Shape = Circle Real | Square Real | Dot

fn :: area Shape => Real
      area (Circle r) =  r * r * 3.0
      area (Square s) =  s * s
      area Dot =  0.0

fn :: sign Int => Int
      sign n =
        | n < 0 => 0 - 1
        | n == 0 => 0
        | otherwise => 1

fn :: pick Int Bool => Int
      pick n flag =
        mut total = n
        flag ->
          | True =>
            total = total + 1
            echo "up"
          | False =>
            total = total - 1
            echo "down"
        total * 2

fn :: last Int => Int
      last n =  pick n True

fn :: main => ()
      main =
        echo (area (Square 2.0)) (sign 5) (last 4)
PYEND
shows "clauses are one decision tree whose arms are joins" "$tmp/shapes.ridgun" \
  'switch l0 \(Circle => \(let l0\.Circle\.0: real = part 0 tested l0; jump arm[0-9]+\.0 \[l0\.Circle\.0\]\) Square => ' \
  'Dot => \(jump arm[0-9]+\.2 \[\]\)\)'
shows "a guard that fails goes on to the line below" "$tmp/shapes.ridgun" \
  'switch n[0-9]+ \(true => \(jump arm[0-9]+\.0 \[\]\) else => \(let n[0-9]+: bool = prim Int_Int_== \[l[0-9]+ 0\]; switch'
shows "a call in the last place is a tail call" "$tmp/shapes.ridgun" 'tail pick _ _ \[l1 true\]'
shows "context: a mut local set in the arms reaches the code after the choice" "$tmp/shapes.ridgun" \
  'join exit[0-9]+\(j[0-9]+\.l[0-9]+: int\) = \(let n[0-9]+: int = prim Int_Int_\* \[j[0-9]+\.l[0-9]+ 2\]' \
  'jump exit[0-9]+ \[n[0-9]+\]'
shows "context: a call that is not the last is bound" "$tmp/shapes.ridgun" 'let n[0-9]+: int = call sign _ \[5\]'
shows "a call whose value is given back at once is a tail call" tests/cases/names/pipe_into_local_vs_record_field_and_unary_fn.ridgun \
  '^fn run local target _ \(l0: int\) int = join arm0\.0\(l1: int\) = \(tail bump _ \[l1\]\)' '!= call [^;]*; ret '

cat > "$tmp/par.ridgun" <<'PYEND'
fn :: summed Int => Int
      summed 0 =  0
      summed n =  n + (summed (n - 1))

fn :: main => ()
      main =
        || summed b -> c
        || summed 3 -> a
        || summed 4 -> b
        t = with timeout 100 do (summed 9)
        echo a c t
PYEND
shows "par lines run by their data, a group of several given as a list to prp lines (16 R15)" "$tmp/par.ridgun" \
  'let lines\(n[0-9]+\): own = list \[line\(n[0-9]+\) line\(n[0-9]+\)\]; let results\(n[0-9]+\): counted = call prp lines _ \[lines\(n[0-9]+\)\]; let tuple\(n[0-9]+\): counted = call entry183 \[results\(n[0-9]+\)\]; let gave\(n[0-9]+\): int = part 0 tuple tuple\(n[0-9]+\); let gave\(n[0-9]+\): int = part 1 tuple tuple\(n[0-9]+\); let n[0-9]+: int = call summed _ \[gave\(n[0-9]+\)\]' \
  '^fn main/line[0-9]+ \(\) int = tail summed _ \[3\]$' '^fn main/line[0-9]+ \(\) int = tail summed _ \[4\]$'
cat > "$tmp/ways.ridgun" <<'PYEND'
fn :: picked Int Int => Int
      picked n m =
        k = n ->
          | 0 => 1
          | 1 and a > 3 => 2
          | otherwise => 3
        k + a

        || m * 3 -> a

fn :: main => ()
      main =  echo "{picked 0 2} {picked 1 2} {picked 5 2}"
PYEND
shows "a || line is computed on the ways that use it, before the condition that asks it, and the code after the choice is written with it and without (06)" "$tmp/ways.ridgun" \
  'join with4\(exit8\)\(n8: int with4\(exit8\)\.l4: int\) = \(let n[0-9]+: int = prim Int_Int_\+ (takes [0-9]+ )?\[n8 with4\(exit8\)\.l4\]' \
  'join exit8\(n8: int\) = \(let n4: int = prim Int_Int_\* \[l3 3\]' \
  '1 => \(let n4: int = prim Int_Int_\* \[l3 3\]; let n[0-9]+: bool = prim Int_Int_> \[n4 3\]' 'join arm8\.0\(\) = \(jump exit8 \[1\]\)' \
  '^  picked _ _: the code after exit8 is written 2 times$' '!the code after arm8\.0 is written'
shows "code after a choice that no || line reaches is written once" "$tmp/shapes.ridgun" '!is written [0-9]+ times'
shows "a quota is entered, its body bound, left" "$tmp/par.ridgun" \
  'let s[0-9]+\.0: unit = call entry84 \[100\]; let n[0-9]+: int = call summed _ \[9\]; let n[0-9]+: int = call entry85 \[100 n[0-9]+\]'

cat > "$tmp/lambda.ridgun" <<'PYEND'
fn :: main => ()
      main =
        k = 10
        add = (x => x + k)
        echo (add 1)
        a, b = (3, 4)
        echo (a + b)
PYEND
shows "a lambda takes the locals it reads first" "$tmp/lambda.ridgun" \
  'closure main/lambda[0-9]+ \[10\]' '^fn main/lambda[0-9]+ \(l0: int l1: int\) int = let n[0-9]+: int = prim Int_Int_\+ (takes [0-9]+ )?\[l1 l0\]; ret n[0-9]+$'
shows "a pattern of a Let takes the value apart before the rest" "$tmp/lambda.ridgun" \
  'join bind[0-9]+\(l[0-9]+: int l[0-9]+: int\) = .* in let n[0-9]+\.0: int = part 0 tuple n[0-9]+; let n[0-9]+\.1: int = part 1 tuple n[0-9]+; jump bind[0-9]+'
shows "a record made again keeps its parts in the order of its fields and expansions" tests/cases/adts/expand_record.ridgun \
  'let [a-z][0-9]+\.ServerConfig\.2: bool = part 2 n[0-9]+; let [a-z][0-9]+\.ServerConfig\.0: counted = part 0 n[0-9]+; let n[0-9]+: own = make ServerConfig \[[a-z][0-9]+\.ServerConfig\.0 8443 [a-z][0-9]+\.ServerConfig\.2 200\]' \
  'part 3 l[0-9]+'
applied=tests/cases/functions/a_function_value_given_fewer_or_more_arguments_than_its_type_waits_or_goes_on.ridgun
shows "a function value given fewer arguments than its type has is a function value of the rest" "$applied" \
  'let n[0-9]+: counted = closure main/lambda[0-9]+ \[n[0-9]+ 10\]; let n[0-9]+: int = call value n[0-9]+ \[5\]' \
  '^fn main/lambda[0-9]+ \(s[0-9]+\.0: counted s[0-9]+\.1: int s[0-9]+\.2: int\) int = tail value s[0-9]+\.0 \[s[0-9]+\.1 s[0-9]+\.2\]$'
shows "a function value given more arguments than its type has is applied to its own, its result to the rest" "$applied" \
  'let s[0-9]+\.1: counted = call value n[0-9]+ \[3\]; let n[0-9]+: int = call value s[0-9]+\.1 \[4\]' \
  'let n[0-9]+: int = call value n[0-9]+ \[\]' '!call value n[0-9]+ \[3 4\]'
shows "an idem function has its wrapper, an arch function a unit for its variant, which takes and gives its group as lanes (A189)" tests/cases/strict/arch_and_idem_functions_pass_strict_mode.ridgun \
  '^fn squares \(\) own = let s[0-9]+\.1: counted = closure squares/code \[\]; let s[0-9]+\.0: bool = call entry158 \[s[0-9]+\.1\]; switch s[0-9]+\.0 \(true => \(tail entry160 \[\]\)' \
  'call squares/code \[\]; tail entry159 \[s[0-9]+\.2\]' '^fn squares/code \(\) own = ' '^fn twice _/variant0 \(in\(l0\): lanes 4 u32\) lanes 4 u32 = '

# errors: a program stage 5 refuses.
printf 'fn :: main => ()\n      main =  echo (1 + "a")\n' > "$tmp/e.ridgun"
out=$(dumped "$tmp/e.ridgun")
n=$(printf '%s\n' "$out" | grep -c 'error at')
if [ "$n" -eq 1 ] && printf '%s\n' "$out" | tail -1 | grep -qx 'rc=1' && ! printf '%s\n' "$out" | grep -q 'internal error'; then ok "a program stage 5 refuses is said once, status 1"; else bad "refused program: $n diagnostics, $(printf '%s\n' "$out" | tail -1); $(printf '%s\n' "$out" | grep 'error')"; fi

# neighbours: every case that builds.
every_case 3000000 7 '^fn ' builds
if [ -z "$faults" ]; then ok "the $n cases that build give M with no fault"; else bad "cases whose M has a fault:$faults"; fi

# speed and memory
choices_of() {
  awk -v n="$1" 'BEGIN { printf "type Tri = One Int | Two Int Int | Three\n\n"; for (i = 0; i < n; i++) { printf "fn :: f%d Tri => Int\n      f%d (One a) =  a + %d\n      f%d (Two a b) =  a + b\n      f%d Three =  f%d (One %d)\n\n", i, i, i, i, i, (i + 1) % n, i } printf "fn :: main => ()\n      main =  echo (f0 Three)\n" }'
}
choices_of 1000 > "$tmp/once.ridgun"
out=$(dumped "$tmp/once.ridgun")
if printf '%s\n' "$out" | tail -1 | grep -qx 'rc=0' && ! printf '%s\n' "$out" | grep -q 'internal error'; then ok "choices_of 1 000: M with no fault"; else bad "choices_of 1 000: $(printf '%s\n' "$out" | grep -v '^fn ')"; fi
each() { choices_of "$1" > "$tmp/each.ridgun"; exec $under "$ridgunc" dump --stage 7 "$tmp/each.ridgun"; }
if grows "instructions each" 1000 2000000000; then ok "choices_of instructions: $grown"; else bad "choices_of speed, in instructions: $grown"; fi
if grows "peak_kb each" 1000 4096 4; then ok "choices_of peak in KB: $grown"; else bad "choices_of memory, in KB: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    the lowering of stage 7"
exit $failed
