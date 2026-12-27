#!/bin/sh
# @tests TS-VM-005
# aspect: memory, speed, result, neighbours
# The memory manager alone (tests/runtime/heap.c says what of it): built of the sources of the tree and linked with that one file, so that a fault
# of it is seen with no compiler and no program between. Each part runs at two sizes or more.
# Run from the repository root:  sh tests/runtime/run-heap.sh      ends with 77 when cc is not here
set -u
ulimit -v 6000000
command -v cc > /dev/null 2>&1 || { echo "not run  heap: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sh src/main/runtime/build-linux.sh x86_64 "$tmp/rt.o" > /dev/null || { echo "FAIL  the runtime is not built"; exit 1; }
cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse -c tests/runtime/heap.c -o "$tmp/heap.o" || { echo "FAIL  heap.c is not built"; exit 1; }
ld -T tests/runtime/program.lds "$tmp/heap.o" "$tmp/rt.o" -o "$tmp/heap" || { echo "FAIL  not linked"; exit 1; }
timeout 120 "$tmp/heap"; said=$?
[ "$said" -eq 0 ] && echo "all heap checks passed" || echo "FAIL  heap: ended with $said"
exit "$said"
