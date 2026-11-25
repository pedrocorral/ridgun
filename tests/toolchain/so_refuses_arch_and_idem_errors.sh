#!/usr/bin/env bash
# @tests TS-COMP-034
# @tests TS-COMP-035
# Toolchain check for docs/compiler/FINDINGS.md A10: `ridgunc build --so` stops on the errors of
# `arch ::` and `idem ::` declarations that `ridgunc build` stops on, and still makes a library
# from a source without them.
# Usage: so_refuses_arch_and_idem_errors.sh <ridgunc binary> <work dir>
# Prints IDEM_OK, ARCH_OK and PLAIN_OK: a word that is missing is a broken rule.
set -e
R="$1"; O="$2/sochecks"
rm -rf "$O"; mkdir -p "$O"; cd "$O"
printf 'idem :: table (Agent Int Int) => [Int]\n        table ag =  [1, 2]\n\nfn :: double Int => Int\n      double n =  n * 2\n' > idem.ridgun
printf 'arch :: count Tensor[U32 * 4] Int => Int\n        count a n =  n + 1\n\nfn :: double Int => Int\n      double n =  n * 2\n' > arch.ridgun
printf 'fn :: double Int => Int\n      double n =  n * 2\n' > plain.ridgun
! "$R" build --so idem.ridgun -o idem.dylib --target x86_64-macos > out1.txt 2>&1
grep -q "idem function 'table': a parameter of type" out1.txt && [ ! -e idem.dylib ] && echo IDEM_OK
! "$R" build --so arch.ridgun -o arch.dylib --target x86_64-macos > out2.txt 2>&1
grep -q "processor operation 'count': a parameter is a group" out2.txt && [ ! -e arch.dylib ] && echo ARCH_OK
"$R" build --so plain.ridgun -o plain.dylib --target x86_64-macos > out3.txt 2>&1
[ -s plain.dylib ] && echo PLAIN_OK
