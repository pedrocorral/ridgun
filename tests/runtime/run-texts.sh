#!/bin/sh
# @tests TS-COMP-011
# aspect: result, neighbours
# The comparison of two texts alone (tests/runtime/texts.c says what of it): the runtime of the tree linked with that one file.
# Run from the repository root:  sh tests/runtime/run-texts.sh      ends with 77 when cc is not here
set -u
ulimit -v 6000000
command -v cc > /dev/null 2>&1 || { echo "not run  texts: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sh src/main/runtime/build-linux.sh x86_64 "$tmp/rt.o" > /dev/null || { echo "FAIL  the runtime is not built"; exit 1; }
cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse -c tests/runtime/texts.c -o "$tmp/texts.o" || { echo "FAIL  texts.c is not built"; exit 1; }
ld -T tests/runtime/program.lds "$tmp/texts.o" "$tmp/rt.o" -o "$tmp/texts" || { echo "FAIL  not linked"; exit 1; }
timeout 60 "$tmp/texts"; said=$?
[ "$said" -eq 0 ] && echo "all text checks passed" || echo "FAIL  texts: ended with $said"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$said"
