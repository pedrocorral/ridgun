#!/bin/sh
# aspect: errors, result, neighbours, context
# What the compiler tells its user is not made less than it was unless a row of FINDINGS says why (FINDINGS E1096).
#   errors:     a message that says no longer what a test asked of it, whole or in part, is refused, and the test that asks is named;
#   result:     the messages of this version beside those of the version before, and the tests of both;
#   neighbours: a message made of named parts of any size, of what a function gives or of what a call gives a function says what it said, and says less when one small part is gone, however many
#               functions hand it on; one that comes round to its own function is read in part, and that is said; so does one
#               with a number in the place of a hole; one that says more is let by;
#   context:    a test made to ask for less with the message is found, as the test of the version before still asked; so is a line of tests/changed-texts.txt that is of another version.
# The version before is the last one in git whose number is not that of these sources. No compiler is run.
# Not covered here: a message no test asks for, and whether what is said is right.
# Run from the repository root:  sh tests/runtime/run-asked-texts.sh
set -u
here=$PWD/tests/runtime
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    asked texts: $1"; }
bad() { echo "FAIL  asked texts: $1"; failed=1; }

# Small trees first, by which the rule shows what it refuses.
tree() { mkdir -p "$tmp/$1/src/main/ridgun" "$tmp/$1/src/test" "$tmp/$1/tests/cases" "$tmp/$1/docs/compiler"; : > "$tmp/$1/tests/changed-texts.txt"; printf '# rows\n| E1 | a | b | c |\n' > "$tmp/$1/docs/compiler/FINDINGS.md"; printf '%s\n' "$2" > "$tmp/$1/src/main/ridgun/a.ridgun"; printf -- '-- expect-build-error: %s\n' "${3:-}" > "$tmp/$1/tests/cases/a.ridgun"; }
whole='a type goes in a signature, and a value goes here'
tree was "      said =  \"a word: $whole\"" 'a type goes in a signature'
# judged STATUS WHAT TEXT: the small tree `now` beside `was`
judged() { out=$(python3 -I "$here/asked_texts.py" "$tmp/was" "$tmp/now" 2>&1); r=$?; if [ "$r" -eq "$1" ] && printf '%s\n' "$out" | grep -qF -- "$3"; then ok "$2"; else bad "$2: status $r, not $1, or no '$3' in: $out"; fi; rm -r "$tmp/now"; }
tree now "      said =  \"a word: $whole\"" 'a type goes in a signature'; judged 0 "a message that says what it said is let by" "0 said no more"
tree now "      said =  \"a word: $whole, or there\"" 'a type goes in a signature'; judged 0 "and so is one that says more" "0 said no more"
# made WHAT STATUS TEXT LINE…: the message of `was` written by these lines, asked for whole
made() { what=$1; status=$2; wanted=$3; shift 3; tree now "$(printf '%s\n' "$@")" "$whole"; judged "$status" "$what" "$wanted"; }
tree was "      said =  \"a word: $whole\"" "$whole"
made "and one made of named parts, each shorter than a word asked for" 0 "0 said no more" 'fn :: said => String' '      said =' '        a = "a type goes "' '        b = "in a sign"' '        c = "ature, and a "' '        "a word: " + a + b + c + "value goes here"'
made "and one that lacks a small part of them refuses" 1 "tests/cases/a.ridgun:1 asks for it" 'fn :: said => String' '      said =' '        a = "a type goes "' '        b = "in a sign"' '        c = "ature, and a "' '        "a word: " + a + c + "value goes here"'
made "a name given twice is the last it was given before the message" 0 "0 said no more" 'fn :: said => String' '      said =' '        a = "a type goes in a signature"' '        first = "a word: {a}, and a "' '        a = "value goes here"' '        first + a'
made "a part another function gives is read there" 0 "0 said no more" 'fn :: said => String' '      said =  "a word: " + (where it goes) + "and a value goes here"' 'fn :: where it goes => String' '      where it goes =  "a type goes in a signature, "'
made "a part a call gives its function is read in it" 0 "0 said no more" 'fn :: said => String' '      said =  goes "type" "signature"' 'fn :: goes String String => String' '      goes a b =  "a word: a {a} goes in a {b}, and a value goes here"'
made "and so is one it gives a function named in the same body" 0 "0 said no more" 'fn :: said => String' '      said =' '        goes = (a => "a {a} goes ")' '        "a word: " + (goes "type") + "in a signature, and a " + "value goes here"'
made "a function of two clauses gives a hole, and what is in it is not said" 1 "tests/cases/a.ridgun:1 asks for it" 'fn :: said Int => String' '      said n =  "a word: a type goes in " + (place n) + " and a value goes here"' 'fn :: place Int => String' '      place 0 =  "a signature,"' '      place _ =  "a body,"'
# eight functions, one inside another, and the last gives the text
nest() { what=$1; status=$2; wanted=$3; last=$4; set -- 'fn :: said => String' '      said =  "a word: " + one'; for p in 'one two' 'two three' 'three four' 'four five' 'five six' 'six seven' 'seven eight'; do set -- "$@" "fn :: ${p% *} => String" "      ${p% *} =  ${p#* }"; done; made "$what" "$status" "$wanted" "$@" 'fn :: eight => String' "      eight =  \"$last\""; }
nest "a part eight functions hand on is read" 0 "0 said no more" "$whole"
nest "and one made shorter behind them refuses" 1 "tests/cases/a.ridgun:1 asks for it" "a type goes in a body"
made "a function given what it gave does not come round" 0 "0 said no more" 'fn :: said => String' '      said =  "a word: " + (goes (goes "a type"))' 'fn :: goes String => String' '      goes a =  a + after' 'fn :: after => String' '      after =  " goes in a signature, and a value goes here"'
made "a message that comes round to its own function is read in part, and it is said" 1 "is read in part: goes calls itself" 'fn :: said => String' '      said =  "a word: a type goes " + (goes "in")' 'fn :: goes String => String' '      goes a =  a + (goes a)'
tree was "      said =  \"a word: $whole\"" 'a type goes in a signature'
tree now '      said =  "a word: this is a type"' 'a type goes in a signature'; judged 1 "a message made shorter than a test asks refuses" "tests/cases/a.ridgun:1 asks for it"
tree now '      said =  "a word: this is a type"' 'this is a type'; judged 1 "and so it does when the test was made to ask for less with it" "asked for it in the version before"
tree now '      said =  "a word: this is a type"' 'this is a type'; echo 'E1 a type goes in a signature' > "$tmp/now/tests/changed-texts.txt"; judged 0 "one a row says why is let by, and said" "E1 says why"
tree now '      said =  "a word: this is a type"' 'this is a type'; echo 'E2 a type goes in a signature' > "$tmp/now/tests/changed-texts.txt"; judged 1 "a row that is not there says nothing" "is no row of FINDINGS"
tree now "      said =  \"a word: $whole\"" 'a type goes in a signature'; echo 'E1 a type goes in a signature' > "$tmp/now/tests/changed-texts.txt"; judged 1 "a line that speaks of nothing that changed refuses" "which no test asked for or a message still says"

# This version beside the one before.
number() { sed -n 's/^.*"\([0-9][0-9]*\(\.[0-9][0-9]*\)\{2,\}\)".*$/\1/p' | head -n 1; }
file=src/main/ridgun/lib/common/version.ridgun; now=$(number < "$file"); before=
for c in $(git log -40 --format=%H -- "$file" 2> /dev/null); do
  v=$(git show "$c:$file" 2> /dev/null | number)
  if [ -n "$v" ] && [ "$v" != "$now" ]; then before=$c; break; fi
done
if [ -z "$before" ]; then bad "git holds no version before $now"
elif mkdir "$tmp/before" && git archive "$before" src tests > "$tmp/before.tar" && tar -x -C "$tmp/before" -f "$tmp/before.tar"; then
  echo "beside $v"
  python3 -I "$here/asked_texts.py" "$tmp/before" "$PWD" || failed=1
else bad "the version before, $v, was not read"; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
