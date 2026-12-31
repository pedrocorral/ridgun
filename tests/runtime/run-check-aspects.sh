#!/bin/sh
# aspect: result, errors
# tests/check-aspects.sh counts the lines whose content changes, not the lines that move
# (since 1.1.13). In a throwaway clone of this repository:
#   1. a function moved to the end of its file, and blank lines added, count 0 lines: the check passes;
#   2. one line of the same function changed counts 2 lines (the old and the new) and asks for 2 aspects:
#      the check fails and says so;
#   3. a test file with `-- aspect: result, errors` next to that change lets it pass.
# Usage: sh tests/runtime/run-check-aspects.sh
set -u
here=$(cd "$(dirname "$0")/../.." && pwd)
work=/home/claude/.cache/ridgun-tests/check-aspects
rm -rf "/home/claude/.cache/ridgun-tests/check-aspects"
mkdir -p "$work" || exit 2
git -c safe.directory='*' clone -q --local --no-hardlinks "$here" "$work/repo" || exit 2
cd "$work/repo" || exit 2
cp "$here/tests/check-aspects.sh" tests/check-aspects.sh
f=src/main/ridgun/lib/common/names.ridgun
fails=0
say() { echo "$1"; case $1 in FAIL*) fails=$((fails + 1)) ;; esac; }

# 1. move the first function block to the end of the file, and add blank lines
start=$(grep -n '^fn :: ' "$f" | head -1 | cut -d: -f1)
end=$(awk -v s="$start" 'NR > s && /^(fn|op|type) / { print NR - 1; exit }' "$f")
sed -n "${start},${end}p" "$f" > "$work/block"
sed "${start},${end}d" "$f" > "$work/rest"
{ cat "$work/rest"; printf '\n\n'; cat "$work/block"; } > "$f"
out=$(sh tests/check-aspects.sh HEAD)
case $out in
  *"0 lines of the compiler changed"*"ok    aspects"*) say "ok    a moved function and blank lines count 0 lines" ;;
  *) say "FAIL  a moved function and blank lines: $out" ;;
esac

# 2. change one line of the moved function
line=$(grep -n '^fn :: ' "$f" | tail -1 | cut -d: -f1)
line=$((line + 1))
sed -i "${line}s/\$/ /; ${line}s/ \$/  -- changed/" "$f"
out=$(sh tests/check-aspects.sh HEAD)
case $out in
  *"2 lines of the compiler changed"*"asks for tests on 2 different aspects and has 0"*) say "ok    one changed line counts 2 lines and the check fails" ;;
  *) say "FAIL  one changed line: $out" ;;
esac

# 3. a test with two aspects lets it pass
printf -- '-- aspect: result, errors\nfn :: main => ()\n      main =  echo 1\n' > tests/cases/aspects_probe.ridgun
out=$(sh tests/check-aspects.sh HEAD)
case $out in
  *"ok    aspects"*) say "ok    a test with two aspects lets the change pass" ;;
  *) say "FAIL  with a test of two aspects: $out" ;;
esac

cd / && rm -rf "/home/claude/.cache/ridgun-tests/check-aspects"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$fails" -eq 0 ] && echo "the count of aspects holds" && exit 0
exit 1
