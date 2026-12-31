#!/bin/sh
# @tests TS-VM-002
# aspect: result, neighbours, context
# The limits a program sets and what the system refuses it (tests/runtime/limits.c says what is asked), of the runtime of the tree alone; and a file whose second read the
# system refuses, on a copy of the runtime that reads by a function of the test.
# Run from the repository root:  sh tests/runtime/run-limits.sh      ends with 77 when cc is not here
set -u
ulimit -v 6000000
command -v cc > /dev/null 2>&1 || { echo "not run  limits: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
made() {  # made <folder of the runtime> <the program> [an option of cc]
  sh "$1/build-linux.sh" x86_64 "$tmp/rt.o" > "$tmp/log" 2>&1
  [ -s "$tmp/rt.o" ] || { echo "FAIL  the runtime is not built"; cat "$tmp/log"; exit 1; }
  cc -O2 -Wall -Werror -ffreestanding -fno-stack-protector -fPIC -mno-sse ${3:-} -c tests/runtime/limits.c -o "$tmp/limits.o" || { echo "FAIL  limits.c is not built"; exit 1; }
  ld -T tests/runtime/program.lds "$tmp/limits.o" "$tmp/rt.o" -o "$tmp/$2.out" || { echo "FAIL  not linked"; exit 1; }
  rm "$tmp/rt.o"
}
failed=0
made src/main/runtime limits
timeout 60 "$tmp/limits.out"; said=$?
[ "$said" -eq 0 ] || { echo "FAIL  limits: ended with $said"; failed=1; }
cp -r src/main/runtime "$tmp/short"
awk '/^define / { on = /@rg_idle_read\(/ } on && /@__rg_pal_read\(/ { sub(/@__rg_pal_read/, "@unit_read"); read++ } { print } END { print "declare i64 @unit_read(i64, i64, i64)"; exit read != 1 }' \
  src/main/runtime/core/threads.ll > "$tmp/short/core/threads.ll" || { echo "FAIL  a file is read otherwise than this test knows"; exit 1; }
made "$tmp/short" short -DSHORT
out=$(timeout 60 "$tmp/short.out" 2>&1); said=$?
want="runtime error: a file could not be read to its end: the system refused it, by error 5"
if [ "$said" -eq 1 ] && [ "$out" = "$want" ]; then echo "ok    a file the system refuses after its first bytes ends the program: $out"
else echo "FAIL  a file refused after its first bytes: status $said"; echo "  wanted: $want"; echo "  got:    $out"; failed=1; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
