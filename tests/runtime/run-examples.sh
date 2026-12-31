#!/bin/sh
# @tests TS-COMP-014
# aspect: result, targets
# What the repository gives a user as an example is a program of today (FINDINGS E882): each file of docs/examples/ builds and prints
# what tests/examples/NAME.txt holds, on both back ends of x86-64.
#   A file with no text of what it prints, a text with no file, and a file that stays out with no reason are failures.
#   tests/examples/left-out.txt names the files that stay out, one a line: the name, then why.
# Each whole program of the pages of the book and of the language (one with its own `main`, tests/runtime/pages.py) passes
# `check`, beside the module `test` a project holds. A piece with no `main` is a part of what the page says and is not tried.
# Run from the repository root:  sh tests/runtime/run-examples.sh        RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/examples.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
fails=0; ran=0
bad() { echo "FAIL  $1"; fails=$((fails + 1)); }
said=$repo/tests/examples; out=$said/left-out.txt
for f in "$repo"/docs/examples/*.ridgun; do
  n=${f##*/}; n=${n%.ridgun}
  why=$(awk -v n="$n" '$1 == n { sub(/^[^ ]+ */, ""); print; exit }' "$out")
  if grep -q "^$n\( \|$\)" "$out"; then
    if [ -n "$why" ]; then echo "left  $n: $why"; else bad "$n stays out with no reason ($out)"; fi
    [ ! -e "$said/$n.txt" ] || bad "$n stays out and has a text of what it prints"
    continue
  fi
  [ -e "$said/$n.txt" ] || { bad "$n has no text of what it prints (tests/examples/$n.txt)"; continue; }
  for t in x86_64-linux x86_64-elf; do
    rm -f "$tmp/p"
    if ! timeout 120 "$ridgunc" build "$f" -o "$tmp/p" --target $t --quiet > "$tmp/log" 2>&1; then
      bad "$n does not build for $t"; sed 's/^/      /' "$tmp/log"; continue
    fi
    (cd "$tmp" && timeout 20 ./p > got 2>&1); rc=$?
    if [ $rc -ne 0 ]; then bad "$n ended with $rc on $t"; sed 's/^/      /' "$tmp/got"
    elif ! diff "$said/$n.txt" "$tmp/got" > "$tmp/diff"; then bad "$n prints another text on $t (< asked, > printed)"; sed 's/^/      /' "$tmp/diff"
    else echo "ok    $n ($t)"; ran=$((ran + 1)); fi
  done
done
for s in "$said"/*.txt; do
  n=${s##*/}; n=${n%.txt}
  [ "$n" = left-out ] || [ -e "$repo/docs/examples/$n.ridgun" ] || bad "tests/examples/$n.txt is of no example"
done
while read -r n _; do [ -z "$n" ] || [ -e "$repo/docs/examples/$n.ridgun" ] || bad "$out names $n, which is no example"; done < "$out"
[ "$ran" -gt 0 ] || bad "no example ran"
mkdir "$tmp/pages"; cp "$repo/src/test/ridgun/test.ridgun" "$tmp/pages/"; pages=0
python3 -I "$repo/tests/runtime/pages.py" "$repo" "$tmp/pages" > "$tmp/list" || bad "the pages were not read"
while read -r n at; do
  if (cd "$tmp/pages" && timeout 60 "$ridgunc" check "$n") > "$tmp/log" 2>&1; then pages=$((pages + 1))
  else bad "the program at $at does not pass check"; sed 's/^/      /' "$tmp/log"; fi
done < "$tmp/list"
[ "$pages" -gt 0 ] || bad "no program of a page was tried"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$fails" -eq 0 ] || { echo "examples: $fails failures"; exit 1; }
echo "examples: $ran runs print what they must, $pages programs of pages pass check"
