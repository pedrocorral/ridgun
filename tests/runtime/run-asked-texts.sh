#!/bin/sh
# aspect: errors, result, neighbours, context
# What the compiler tells its user is not made less than it was unless a row of FINDINGS says why (FINDINGS E1096).
#   errors:     a message that says no longer what a test asked of it, whole or in part, is refused, and the test that asks is named;
#   result:     the messages of this version beside those of the version before, and the tests of both;
#   neighbours: a message made of two texts says what it said; so does one with a number in the place of a hole; one that says more is let by;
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
tree now '      said =  "a word: a type goes in " + place'; printf '      place =  "a signature, and a value goes here"\n' >> "$tmp/now/src/main/ridgun/a.ridgun"; printf -- '-- expect-build-error: a type goes in a signature\n' > "$tmp/now/tests/cases/a.ridgun"; judged 0 "and one made of two texts" "0 said no more"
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
exit "$failed"
