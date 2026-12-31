#!/bin/sh
# @seconds 900
# @tests TS-COMP-083
# aspect: neighbours, result
# A function more in the compiler changes the text of that function and of the one that calls it, and of no other (FINDINGS E1032). The sources of the compiler are
# written to LLVM's text twice, as they are and with one function more in the first of the shared files, so that every number given after it moves; the function is
# called once, where the version is printed. The two texts are compared function by function with those numbers left out (tests/runtime/one_function.py).
# Why: a part of the cache (ADR-0015) is made again when its text changes, and two versions are compared by their texts. What decides an order by a number that a function
# elsewhere moves makes both useless, and no program shows it.
# Run from the repository root:  sh tests/runtime/run-one-function.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/one-function.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
script=$PWD/tests/runtime/one_function.py
for t in as_is one_more; do mkdir "$tmp/$t" && cp -r src "$tmp/$t/" || exit 1; done
python3 -I "$script" add "$tmp/one_more/src/main/ridgun" || exit 1
for t in as_is one_more; do
  (cd "$tmp/$t" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" dump --stage 10 src/main/ridgun/ridgunc/main.ridgun > "$tmp/$t.ll" 2> "$tmp/log") || { echo "FAIL  one function: no text of the tree $t: $(cat "$tmp/log")"; exit 1; }
done
python3 -I "$script" compare "$tmp/as_is.ll" "$tmp/one_more.ll" || exit 1
# a function more whose text is that of another but for the names is one more and not two; and one more of another function of the source is said
python3 -I "$script" twins || exit 1
# and it sees what it is for: a text in which one function more says its statements in another order is refused
python3 -I "$script" moved "$tmp/one_more.ll" "$tmp/moved.ll" || exit 1
if python3 -I "$script" compare "$tmp/as_is.ll" "$tmp/moved.ll" > "$tmp/log" 2>&1; then echo "FAIL  one function: a text with one function in another order is taken for the same"; exit 1; fi
echo "ok    one function: another order in one function is seen"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
