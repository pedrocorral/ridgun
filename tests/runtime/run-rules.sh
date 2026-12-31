#!/bin/sh
# @seconds 5400
# @part RIDGUN_RULES_EVERY
# @tests TS-COMP-047
# aspect: result
# A unit that holds whether its rule is there or not says nothing. rules.txt holds the rules of stage 8 (docs/compiler/design/16-optimizations.md), each with the way it is left out
# and the checks that must fail then. The sources are copied, every rule of the table asks the environment whether it stands, and each unit file is built once with that copy; then
#   result: every check named holds with all the rules there, and fails with the one rule it is named beside left out.
# One build for all: with a build for each rule the script would take hours, and with several rules left out in one build a check could fail for a rule that is not its own.
# Not covered here: whether the program built without a rule runs wrong or only slower; the cases of tests/cases say what a program gives.
# Run from the repository root:  sh tests/runtime/run-rules.sh     RIDGUNC=/path/to/ridgunc
#   RIDGUN_RULES_EVERY=1 judges nothing: it prints beside each rule every check that fails without it, to find the checks of a rule just written.
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
here=$PWD/tests/runtime
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/rules.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
rules() { RIDGUNC=$ridgunc python3 -I "$here/rules.py" "$@"; }

mkdir "$tmp/tree" "$tmp/built" && cp -r src build.ridgun "$tmp/tree/" || exit 1
rules write "$tmp/tree" || exit 1
rules units > "$tmp/units"
while read -r unit; do
  (cd "$tmp/tree" && RIDGUN_NO_CACHE=1 timeout -k 10 900 "$ridgunc" build "src/test/ridgun/test $unit.ridgun" -o "$tmp/built/$unit.x" --quiet) > "$tmp/said" 2>&1 < /dev/null ||
    { echo "FAIL  the unit $unit does not build with the rules asked for:"; cat "$tmp/said"; exit 1; }
done < "$tmp/units"
if [ -n "${RIDGUN_RULES_EVERY:-}" ]; then rules every "$tmp/tree" "$tmp/built"; exit; fi
rules judge "$tmp/tree" "$tmp/built" || exit 1
echo "all rules hold: each is seen by a check"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
