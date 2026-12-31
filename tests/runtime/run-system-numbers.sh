#!/bin/sh
# @tests TS-COMP-052, TS-COMP-082
# aspect: result, errors, neighbours
# The numbers the runtime calls Linux by, one table for each processor (`rg_nr_NAME`, src/main/runtime/pal/linux-x86_64.ll and linux-arm64.ll), against the headers of
# the system: those of x86-64, and those every processor that came later shares, which are the ones of ARM64.
#   result:     each number is the one the header gives the call of that name;
#   errors:     a name the header does not have is said, and so is a table that is not found;
#   neighbours: both processors have the same names, each once; a number written in the assembly of a file, which can read no function, has its
#               name beside it and is the one the header gives that name.
# Not covered: the bits of `open` and the words of a file's answer, which the headers of ARM64 alone say and this machine does not have.
# Run from the repository root:  sh tests/runtime/run-system-numbers.sh      ends with 77 when cc or a header is not here
set -u
command -v cc > /dev/null 2>&1 || { echo "not run  system numbers: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0
rt=src/main/runtime/pal
checked() {  # checked <processor> <the lines before the names: the header and what it is asked for> <how the assembly puts a number, as a pattern> <the mark of a comment there>
  sed -n 's/^define i64 @rg_nr_\([a-z0-9_]*\)() alwaysinline { ret i64 \([0-9]*\) }$/\1 \2/p' "$rt/linux-$1.ll" > "$tmp/$1.table"
  [ -s "$tmp/$1.table" ] || { echo "FAIL  $1: no table of numbers in linux-$1.ll"; failed=1; return; }
  { printf '%b' "$2"; awk '{ print "row " $1 "_ __NR_" $1 }' "$tmp/$1.table"; } > "$tmp/$1.c"
  cc -E -P "$tmp/$1.c" > "$tmp/$1.read" 2> "$tmp/$1.log" || { echo "not run  system numbers of $1: a header is not here"; cat "$tmp/$1.log"; exit 77; }
  awk '$1 == "row" { sub(/_$/, "", $2); $1 = ""; sub(/^ /, ""); print }' "$tmp/$1.read" > "$tmp/$1.header"
  if diff "$tmp/$1.table" "$tmp/$1.header" > "$tmp/$1.diff"; then echo "ok    $1: $(grep -c . "$tmp/$1.table") numbers are those of the header"
  else echo "FAIL  $1: the table (<) and the header (>)"; cat "$tmp/$1.diff"; failed=1; fi
  # the assembly: a name beside each number
  grep '^module asm' "$rt/linux-$1.ll" | grep "$3" > "$tmp/$1.asm"
  sed -n "s/.*$3 $4 \([a-z0-9_]*\)\"\$/\2 \1/p" "$tmp/$1.asm" > "$tmp/$1.written"
  [ -s "$tmp/$1.written" ] && [ "$(grep -c . "$tmp/$1.asm")" = "$(grep -c . "$tmp/$1.written")" ] || { echo "FAIL  $1: a number in the assembly has no name beside it"; cat "$tmp/$1.asm"; failed=1; }
  { printf '%b' "$2"; awk '{ print "row " $1 "_ __NR_" $1 }' "$tmp/$1.written"; } > "$tmp/$1.c"
  cc -E -P "$tmp/$1.c" | awk '$1 == "row" { sub(/_$/, "", $2); $1 = ""; sub(/^ /, ""); print }' > "$tmp/$1.header"
  if diff "$tmp/$1.written" "$tmp/$1.header" > "$tmp/$1.diff"; then echo "ok    $1: $(grep -c . "$tmp/$1.written") numbers in the assembly are those of the header"
  else echo "FAIL  $1: the assembly (<) and the header (>)"; cat "$tmp/$1.diff"; failed=1; fi
}
checked x86_64 '#include <asm/unistd_64.h>\n' 'mov \$\([0-9][0-9]*\), %eax' '#'
checked arm64 '#define __ARCH_WANT_RENAMEAT\n#define __ARCH_WANT_NEW_STAT\n#define __ARCH_WANT_SET_GET_RLIMIT\n#include <asm-generic/unistd.h>\n' 'mov x8, #\([0-9][0-9]*\)' '\/\/'
cut -d' ' -f1 "$tmp/x86_64.table" > "$tmp/x86_64.names"; cut -d' ' -f1 "$tmp/arm64.table" > "$tmp/arm64.names"
if diff "$tmp/x86_64.names" "$tmp/arm64.names" > "$tmp/names" && [ -z "$(sort "$tmp/x86_64.names" | uniq -d)" ]; then echo "ok    both processors have the same names, each once"
else echo "FAIL  the names of x86-64 (<) and of ARM64 (>)"; cat "$tmp/names"; sort "$tmp/x86_64.names" | uniq -d; failed=1; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
