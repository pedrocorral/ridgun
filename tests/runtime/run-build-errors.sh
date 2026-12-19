#!/bin/sh
# Every case of tests/cases that must not build is built, and its error is read.
#   RIDGUNC=/path/to/ridgunc sh tests/runtime/run-build-errors.sh
# aspect: errors, result, neighbours
# A case with `-- expect-build-error: <text>` passes when the build stops and its output holds
# <text>, as tests/run.ridgun asks (`check build error result`). The other runners of the gate
# leave these cases out (run-cases-as-dependency.sh runs the cases that print), so up to 1.1.33
# a fix that let such a program build again passed the gate (FINDINGS A101: the examples of
# RG-130 were not cases, and its second part passed the gate of 1.1.33).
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
want=$(sed -n 's/^-- expect-build-error:[ ]*//p' "$src" | head -1)
sflag=--strict
if grep -q -- '-- no-strict' "$src"; then sflag=; fi
(cd "$d" && ulimit -v 6000000 && timeout 120 "$ridgunc" build $sflag main.ridgun -o case > out.txt 2>&1)
rc=$?
if [ "$rc" -eq 0 ] && [ -e "$d/case" ]; then
  echo "FAIL $src: built, but the build had to fail with: $want"
elif [ "$rc" -eq 124 ]; then
  echo "FAIL $src: the build did not end in 120 s"
elif [ -n "$want" ] && ! grep -qF -- "$want" "$d/out.txt"; then
  echo "FAIL $src: the build failed, but without '$want': $(tail -3 "$d/out.txt" | tr '\n' ' ' | cut -c1-300)"
elif grep -q 'internal error of the compiler' "$d/out.txt"; then
  echo "FAIL $src: the error of the program is followed by an internal error: $(grep -m1 'internal error of the compiler' "$d/out.txt" | cut -c1-300)"
else
  echo "PASS $src"
fi
rm -rf "$d"
ONE
xargs -P "$jobs" -I{} sh "$work/one.sh" {} "$ridgunc" "$work" < "$work/list" > "$work/results"
grep '^FAIL ' "$work/results"
passed=$(grep -c '^PASS ' "$work/results")
echo "$n build-error cases: $passed passed"
[ "$passed" -eq "$n" ]
