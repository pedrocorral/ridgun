#!/bin/sh
# @tests TS-COMP-034
# An `arch ::` function (FR-COMP-034) has a portable definition and variants on
# the instructions of a processor. The case suite runs the variant this machine
# has. This builds the cases and runs each twice: as it is, and with
# RIDGUN_CPU=2, which makes every operation take its portable definition. Both
# must print what the case promises.
# What a case promises: the lines `--   <text>` that follow `-- expect-output:`. Another
# header after them (`-- max-rss-mb:`, `-- expect-exit:`) is not output: up to 1.0.81 it was
# taken as a line the program must print, and a case with such a header failed here while
# its program was right.
# Every process has a bound of memory and of time; the work folder is in the cache folder of
# the user, not in /tmp (memory on many systems), and is removed at the end.
# Run from the repository root: sh tests/runtime/run-arch-functions.sh
# aspect: targets, result
set -eu
ulimit -v 6000000
ridgunc=${RIDGUNC:-bin/ridgunc}
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base"
tmp=$(mktemp -d "$base/archfn.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
failed=0
for src in tests/cases/tensors/arch_*.ridgun; do
  case=$(basename "$src" .ridgun)
  grep -q '^-- expect-output:' "$src" || continue
  awk '/^-- expect-output:/ { on = 1; next } on && /^--   / { print substr($0, 6); next } { on = 0 }' "$src" > "$tmp/want"
  timeout 600 "$ridgunc" build "$src" -o "$tmp/prog" --quiet
  for mode in processor portable; do
    if [ "$mode" = portable ]; then RIDGUN_CPU=2 timeout 120 "$tmp/prog" > "$tmp/got" 2>&1 || true; else timeout 120 "$tmp/prog" > "$tmp/got" 2>&1 || true; fi
    if cmp -s "$tmp/want" "$tmp/got"; then
      echo "ok    $case ($mode)"
    else
      echo "FAIL  $case ($mode)"
      diff "$tmp/want" "$tmp/got" | head -20
      failed=1
    fi
  done
done
[ "$failed" -eq 0 ] && echo "every arch function gives the promised output on both paths"
exit "$failed"
