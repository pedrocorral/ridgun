#!/bin/sh
# @tests TS-COMP-052
# aspect: result, targets
# The encoder of x86-64 writes no comparison with zero after an operation that has told whether its word is zero (back/gen/x86, `test left`). Each
# operation, in the bytes the encoder writes, is run with the comparison and without it on 361 pairs of words: zero, one, the highest bit alone and
# words whose lower half is zero among what they leave. Run from the repository root: sh tests/runtime/run-told-zero.sh
set -eu
ulimit -v 6000000
ridgunc=${RIDGUNC:-bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
tmp=$(mktemp -d "${TMPDIR:-/tmp}/told.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
timeout 600 "$ridgunc" build src/test/ridgun/told.ridgun -o "$tmp/told" --quiet > "$tmp/build.txt" 2>&1 || { echo "FAIL  told.ridgun does not build:"; cat "$tmp/build.txt"; exit 1; }
timeout 60 "$tmp/told" > "$tmp/lines.txt" || { echo "FAIL  told.ridgun ended with status $?:"; cat "$tmp/lines.txt"; exit 1; }
timeout 60 python3 -I tests/runtime/told.py "$tmp/lines.txt" || exit 1
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
