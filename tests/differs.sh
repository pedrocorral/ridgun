#!/bin/sh
# What a program printed against what it promises, on one line: every line that differs, `<` promised and `>` printed. Nothing, and status 0, when the two are the same to the byte.
#   sh tests/differs.sh WANT GOT
# A line known to fail is known by all it says (tests/may-install.sh, FINDINGS E1058), so no line that differs is left out.
cmp -s "$1" "$2" && exit 0
diff -a "$1" "$2" | grep -a '^[<>\\]' | tr '\n' ' ' | sed 's/ $//'
echo
exit 1
