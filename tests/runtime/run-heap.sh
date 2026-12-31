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
cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse -c tests/runtime/heap.c -o "$tmp/heap.o" || { echo "FAIL  heap.c is not built"; exit 1; }
# Copies of the runtime, with a place where H5 holds a thread that hands a block over: in `rg_remote_push`, after the word of the owner is read. In the second a thread that
# finds the word moved does not ask again whether the owner rests: H5 must fail on it, or it proves nothing
made() {  # made <folder> <1 for the runtime as it is, 0 for the one that asks once>
  cp -r src/main/runtime "$tmp/$1"
  awk -v whole="$2" '/^define / { on = /@rg_remote_push\(/ }
    on && !whole && /%left = phi i1/ { gsub(/\[ [^,]*,/, "[ false,"); print; once++; next }
    { print }
    on && /%old = load atomic i64, ptr %hp/ { print "  call void @unit_pushes()"; read++ }
    END { print "declare void @unit_pushes()"; exit read != 1 || once != 1 - whole }' src/main/runtime/core/heap.ll > "$tmp/$1/core/heap.ll" || { echo "FAIL  a block is handed over otherwise than this test knows"; exit 1; }
  sh "$tmp/$1/build-linux.sh" x86_64 "$tmp/rt.o" > "$tmp/log" 2>&1
  [ -s "$tmp/rt.o" ] || { echo "FAIL  the runtime is not built"; cat "$tmp/log"; exit 1; }
  ld -T tests/runtime/program.lds "$tmp/heap.o" "$tmp/rt.o" -o "$tmp/$1.out" || { echo "FAIL  not linked"; exit 1; }
  rm "$tmp/rt.o"
}
made heap 1; made once 0
timeout 120 "$tmp/heap.out"; said=$?
broken=$(timeout 120 "$tmp/once.out" 2>&1)
case $broken in
  *"FAIL  H5 pages"*) echo "ok    H5 fails when whether the owner rests is asked once: $(echo "$broken" | grep "^FAIL" | sed 's/^FAIL  //')";;
  *) echo "FAIL  H5 does not see that whether the owner rests is asked once:"; echo "$broken"; said=1;;
esac
[ "$said" -eq 0 ] && echo "all heap checks passed" || echo "FAIL  heap: ended with $said"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$said"
