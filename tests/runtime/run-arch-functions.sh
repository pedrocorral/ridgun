#!/bin/sh
# @seconds 1500
# @tests TS-COMP-034
# An `arch ::` function (FR-COMP-034) has a portable definition and variants on
# the instructions of a processor. The case suite runs the variant this machine
# has. This builds each case for the three targets and runs each build:
#   x86-64 by LLVM and x86-64 by the encoder (--target x86_64-elf), each twice: as it
#   is, and with RIDGUN_CPU=2, which makes every operation take its portable
#   definition;
#   wasm32 (tests/wasm/build-case.sh), which has no variant: the portable definition.
# Every run must print what the case promises. An operation takes and gives its groups
# as lanes on every target (ASSUMPTIONS A189): a vector in LLVM, a block of one word for
# each lane in the encoder and wasm32, so each target is a path of its own to check.
# What a case promises: the lines `--   <text>` that follow `-- expect-output:`. Another
# header after them (`-- max-rss-mb:`, `-- expect-exit:`) is not output: up to 1.0.81 it was
# taken as a line the program must print, and a case with such a header failed here while
# its program was right.
# The measures a timed case prints are taken out first (tests/measures.sh), as in every other runner.
# Every process has a bound of memory and of time; the work folder is in the cache folder of
# the user, not in /tmp (memory on many systems), and is removed at the end.
# Run from the repository root: sh tests/runtime/run-arch-functions.sh
# aspect: targets, result
set -eu
ulimit -v 6000000
ridgunc=${RIDGUNC:-bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base"
tmp=$(mktemp -d "$base/archfn.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
failed=0
# One run of the program $1 for the case $2 on the path $3, compared with what it promises.
compared() {
  if [ "$3" = "${3%portable)}" ]; then timeout 120 "$1" > "$tmp/got" 2>&1 && status=0 || status=$?; else RIDGUN_CPU=2 timeout 120 "$1" > "$tmp/got" 2>&1 && status=0 || status=$?; fi
  sh tests/measures.sh "$tmp/got" "$2 $3"
  if [ "$status" -eq "$ends" ] && cmp -s "$tmp/want" "$tmp/got"; then
    echo "ok    $2 $3"
  else
    echo "FAIL  $2 $3: status $status, not $ends"
    diff "$tmp/want" "$tmp/got" || true
    failed=1
  fi
}
for src in tests/cases/tensors/arch_*.ridgun; do
  case=$(basename "$src" .ridgun)
  grep -q '^-- expect-output:' "$src" || continue
  awk '/^-- expect-output:/ { on = 1; next } on && /^--   / { print substr($0, 6); next } { on = 0 }' "$src" > "$tmp/want"
  ends=$(sed -n 's/^-- expect-exit: *//p' "$src"); ends=${ends:-0}
  if timeout 600 "$ridgunc" build "$src" -o "$tmp/llvm" --quiet > "$tmp/build.txt" 2>&1; then
    compared "$tmp/llvm" "$case" "(llvm, processor)"
    compared "$tmp/llvm" "$case" "(llvm, portable)"
  else
    echo "FAIL  $case (llvm): the build failed: $(cat "$tmp/build.txt")"; failed=1
  fi
  if timeout 600 "$ridgunc" build "$src" -o "$tmp/elf" --quiet --target x86_64-elf > "$tmp/build.txt" 2>&1; then
    compared "$tmp/elf" "$case" "(encoder, processor)"
    compared "$tmp/elf" "$case" "(encoder, portable)"
  else
    echo "FAIL  $case (encoder): the build failed: $(cat "$tmp/build.txt")"; failed=1
  fi
  if timeout 600 sh tests/wasm/build-case.sh "$ridgunc" "$tmp/wasm" "$src" --quiet > "$tmp/build.txt" 2>&1; then
    compared "$tmp/wasm" "$case" "(wasm32)"
  else
    echo "FAIL  $case (wasm32): the build failed: $(cat "$tmp/build.txt")"; failed=1
  fi
  rm -f "$tmp/llvm" "$tmp/elf" "$tmp/wasm" "$tmp/wasm.wasm"
done
[ "$failed" -eq 0 ] && echo "every arch function gives the promised output on the three targets and on both paths"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
