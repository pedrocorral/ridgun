#!/bin/sh
# @seconds 2400
# @tests TS-COMP-047
# aspect: result
# A unit that holds whether its rule is there or not says nothing. Each rule below is left out, or turned, in a copy of the sources; the unit file is built with that copy, and the
# checks named beside the rule must fail. Several rules are left out in one build when no check named rests on two of them.
#   result:   16 R19, the entry of a round: what a copy says already is not asked again, a line that merely gives a value keeps an entry one, an entry hands its own parameters on, and
#             who may call the round is asked of what its facts say; 16 R21, a range is taken from its first item; 06 own step 5, which of the blocks that wait go on; 16 R18,
#             the places of a round that an advice is given in.
# Not covered here: the bounds and facts R19 asks, the rest of R21, the rest of R18, and R2, R4 to R7, R12, R13, R15 to R17 and R20 of 16: no unit of theirs has been seen to fail without its rule.
# Run from the repository root:  sh tests/runtime/run-rules.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/rules.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
opt=src/main/ridgun/lib/middle/opt
fresh() { rm -rf "$tmp/tree"; mkdir -p "$tmp/tree"; cp -r src build.ridgun "$tmp/tree/" || exit 1; : > "$tmp/asked"; }
# left <what is left out> <file of stage 8> <the text of the rule, on one line> <what stands there instead> <a check that must fail>...
left() {
  what=$1; file=$tmp/tree/$opt/$2; rule=$3; now=$4; shift 4
  rule=$rule now=$now awk 'BEGIN { rule = ENVIRON["rule"]; now = ENVIRON["now"] }
    { at = index($0, rule); if (at) { n++; $0 = substr($0, 1, at - 1) now substr($0, at + length(rule)) } print }
    END { exit n != 1 }' "$file" > "$tmp/changed" || { echo "FAIL  the rule stands otherwise than this test knows: $what"; failed=1; return; }
  cp "$tmp/changed" "$file"
  for check in "$@"; do printf '%s\t%s\n' "$check" "$what" >> "$tmp/asked"; done
}
# fails <unit file>: it is built of the tree and run, and each check asked for fails
fails() {
  (cd "$tmp/tree" && timeout 900 "$ridgunc" build "src/test/ridgun/test $1.ridgun" -o "$tmp/unit" --quiet) > "$tmp/build" 2>&1 || { echo "FAIL  test $1 is not built with a rule left out:"; cat "$tmp/build"; failed=1; return; }
  RIDGUNC=$ridgunc timeout 900 "$tmp/unit" > "$tmp/said" 2>&1
  while IFS="$(printf '\t')" read -r check what; do
    if grep -F "FAIL" "$tmp/said" | grep -qF "$check"; then echo "ok    \"$check\" fails without: $what"
    else echo "FAIL  \"$check\" holds without: $what"; failed=1; fi
  done < "$tmp/asked"
  rm -f "$tmp/unit"
}

fresh
left "a line that merely gives a value keeps an entry one" bounding.ridgun '| Let _ t r _ and merely gives r t => []' '| Let _ t r _ and merely gives r t and False => []' \
  "the entry of a round whose range says all it needs asks nothing" "one that moves another number by three asks how many rounds are left"
left "a range is taken from its first item" taking.ridgun 'whole and (spot given fl go (tb_low bounds)) == (Some (Spot Nothing 0))' 'whole and ((spot given fl go (tb_low bounds)) == (Some (Spot Nothing 0)) or True)' "one from the second item"
fails taking

fresh
left "what no copy says is asked" bounding.ridgun 'left = (entry facts g) filter (k => asks k)' 'left = (entry facts g) filter (k => asks k and False)' "one that moves another number by three asks how many rounds are left"
fails taking

fresh
left "what a copy says is not asked again" bounding.ridgun 'left = (entry facts g) filter (k => asks k)' 'left = (entry facts g) filter (k => asks k or True)' \
  "an entry whose round knows no more than its copy says is the call of the round"
left "a call that says less than the round knows is refused beside another" callgraph.ridgun 'and (conditions left (mfn_known g) f xs) != []' 'and (conditions left (mfn_known g) f xs) != [] and False' \
  "one whose range ends elsewhere says one of the two only" "a value made of the round says nothing of what it is given"
left "a value made of a function says less only where that function knows something" callgraph.ridgun '| Nothing => knows asked f' '| Nothing => True' "a function that knows nothing may be made a value of by any rounds"
left "of blocks alike the one given last goes on" counts.ridgun 'key map row put acc k (list take xs n)' 'key map row put acc k (list drop xs ((list len xs) - n))' "each value made takes a block of its own number of parts, the last given of them"
fails optimiser

fresh
left "a value made of a function that knows something is refused whatever its maker knows" callgraph.ridgun '| Nothing => knows asked f' '| Nothing => (knows asked f) and (entry facts f) != (entry facts g)' "one that knows something may not, though they know the same"
left "an entry hands its own parameters on" bounding.ridgun '| TailCall (Declared m) xs and xs == own => [Some m]' '| TailCall (Declared m) xs and (xs == own or True) => [Some m]' "one that calls something first, hands its parameters on in another order"
left "what a function owns says the numbers it lies between are words" callgraph.ridgun '| Some x => is said said x' '| Some x => is said said x and False' \
  "two functions that own the items between the two numbers they give say both words" "each condition is said or not by itself"
left "a line that may stop does more than give a value" turns.ridgun '((row scalar k) != Nothing and not (row stops k t))' '((row scalar k) != Nothing and not (row stops k t and False))' "a sum giving a word does nothing else"
left "how a value is made is kept only while a block of its size is wanted" counts.ridgun '| (Some _, Some mn) => g with bkg_made' '| (_, Some mn) => g with bkg_made' "how a value is made is kept only while a block of its size is wanted"
left "the parameters of a join wait in the order of their columns" counts.ridgun '(list reverse params) fold (acc qk => block waiting' 'params fold (acc qk => block waiting' "of two blocks a join gets, the one every jump gives goes on where one value is left"
left "a place that no advice is given in is asked before every stretch" stretches.ridgun 'filter (l => moment read (line_rhs l))' 'filter (l => moment read (line_rhs l) or True)' "of the places of a round only the one its advice is given in may go unasked, and no number may"
fails optimiser
exit $failed
