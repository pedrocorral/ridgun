#!/bin/sh
# A processor operation (FR-COMP-034) has a portable definition and variants on
# the instructions of a processor. The case suite runs the variant this machine
# has. This builds the cases and runs each twice: as it is, and with
# RIDGUN_CPU=2, which makes every operation take its portable definition. Both
# must print what the case promises.
# Run from the repository root: sh tests/runtime/run-cpu-ops.sh
set -eu
ridgunc=${RIDGUNC:-bin/ridgunc}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0
for src in tests/cases/tensors/cpu_op_*.ridgun; do
  case=$(basename "$src" .ridgun)
  grep -q '^-- expect-output:' "$src" || continue
  sed -n '/^-- expect-output:/,/^$/p' "$src" | sed -e '1d' -e '/^$/d' -e 's/^--   //' > "$tmp/want"
  "$ridgunc" build "$src" -o "$tmp/prog" --quiet
  for mode in processor portable; do
    if [ "$mode" = portable ]; then RIDGUN_CPU=2 "$tmp/prog" > "$tmp/got" 2>&1 || true; else "$tmp/prog" > "$tmp/got" 2>&1 || true; fi
    if cmp -s "$tmp/want" "$tmp/got"; then
      echo "ok    $case ($mode)"
    else
      echo "FAIL  $case ($mode)"
      diff "$tmp/want" "$tmp/got" | head -20
      failed=1
    fi
  done
done
[ "$failed" -eq 0 ] && echo "every processor operation gives the promised output on both paths"
exit "$failed"
