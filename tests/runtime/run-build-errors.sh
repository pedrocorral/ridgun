#!/bin/sh
# Every case of tests/cases that must not build is built, and its error is read.
#   RIDGUNC=/path/to/ridgunc sh tests/runtime/run-build-errors.sh
# aspect: errors, result, neighbours
# A case with `-- expect-build-error: <text>` passes when the build stops and its output holds
# <text>, as tests/run.ridgun asks (`check build error result`); one with several, when each is in a
# line of its own, in the order they are written: the order in which the build says them. The other runners of the gate
# leave these cases out (run-cases-as-dependency.sh runs the cases that print), so up to 1.1.33
# a fix that let such a program build again passed the gate (FINDINGS A101: the examples of
# RG-130 were not cases, and its second part passed the gate of 1.1.33).
# One with `-- expect-errors: N` passes when, besides, the build says N errors of the program and no more: what a fault leaves behind is not said again.
# The case is built as tests/run.ridgun builds it: alone, as main.ridgun, with --strict unless
# it says `-- no-strict`. An internal error after the error of the program is a failure: the
# compiler says the fault at its cause and nothing the fault leaves behind (law 5 of STONE.md).
# One line for each failure with its reason; the last line counts.
set -u
ridgunc=${RIDGUNC:-bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
jobs=${RIDGUN_JOBS:-8}
work=$(mktemp -d "${TMPDIR:-/tmp}/ridgun-build-errors.XXXXXX")
trap 'rm -rf "$work"' EXIT
grep -l '^-- expect-build-error:' tests/cases/*/*.ridgun > "$work/list"
n=$(wc -l < "$work/list")
# one case: prints "PASS <case>" or "FAIL <case>: <reason>"
cat > "$work/one.sh" <<'ONE'
src=$1; ridgunc=$2; work=$3
d=$(mktemp -d "$work/c.XXXXXX")
cp "$src" "$d/main.ridgun"
sed -n 's/^-- expect-build-error:[ ]*//p' "$src" > "$d/wants"
want=$(head -1 "$d/wants")
sflag=--strict
if grep -q -- '-- no-strict' "$src"; then sflag=; fi
(cd "$d" && ulimit -v 6000000 && timeout 120 "$ridgunc" build $sflag main.ridgun -o case > out.txt 2>&1)
rc=$?
errors=$(grep -c "^[a-z ]* error at main\.ridgun:" "$d/out.txt"); most=$(sed -n 's/^-- expect-errors:[ ]*//p' "$src")
# the first of the texts that no line holds after the line of the one before it
lacks=$(awk -v wants="$d/wants" 'BEGIN { while ((getline l < wants) > 0) if (l != "") want[++n] = l } k < n && index($0, want[k + 1]) { k++ } END { if (k < n) print want[k + 1] }' "$d/out.txt")
if [ "$rc" -eq 0 ] && [ -e "$d/case" ]; then
  echo "FAIL $src: built, but the build had to fail with: $want"
elif [ "$rc" -eq 124 ]; then
  echo "FAIL $src: the build did not end in 120 s"
elif [ -n "$lacks" ]; then
  echo "FAIL $src: the build failed, but without '$lacks' in its place: $(cat "$d/out.txt" | tr '\n' ' ')"
elif [ -n "$most" ] && [ "$errors" != "$most" ]; then
  echo "FAIL $src: the build says $errors errors, not $most: $(cat "$d/out.txt" | tr '\n' ' ')"
elif grep -q 'internal error of the compiler' "$d/out.txt"; then
  echo "FAIL $src: the error of the program is followed by an internal error: $(grep -m1 'internal error of the compiler' "$d/out.txt")"
else
  echo "PASS $src"
fi
rm -rf "$d"
ONE
xargs -P "$jobs" -I{} sh "$work/one.sh" {} "$ridgunc" "$work" < "$work/list" > "$work/results"
grep '^FAIL ' "$work/results"
passed=$(grep -c '^PASS ' "$work/results")
echo "$n build-error cases: $passed passed"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$passed" -eq "$n" ]
