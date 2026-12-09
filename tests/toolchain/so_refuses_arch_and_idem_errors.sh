#!/usr/bin/env bash
# @tests TS-COMP-034
# @tests TS-COMP-035
# Toolchain check for docs/compiler/FINDINGS.md A10: `ridgunc build --so` stops on the errors of
# `arch ::` and `idem ::` declarations that `ridgunc build` stops on, and still makes a library
# from a source without them.
# Usage: so_refuses_arch_and_idem_errors.sh <ridgunc binary> <work dir>
# Prints IDEM_OK, ARCH_OK and PLAIN_OK: a word that is missing is a broken rule.
# The target is x86_64-windows: up to 1.1.30 it was x86_64-macos, which since 1.1.31 stops every
# build (FINDINGS A78, the page hashes of the signature); the rule checked does not depend on it.
set -e
R="$1"; O="$2/sochecks"
rm -rf "$O"; mkdir -p "$O"; cd "$O"
printf 'idem :: table (Agent Int Int) => [Int]\n        table ag =  [1, 2]\n\nfn :: double Int => Int\n      double n =  n * 2\n' > idem.ridgun
printf 'arch :: count Tensor[U32 * 4] Int => Int\n        count a n =  n + 1\n\nfn :: double Int => Int\n      double n =  n * 2\n' > arch.ridgun
printf 'fn :: double Int => Int\n      double n =  n * 2\n' > plain.ridgun
! "$R" build --so idem.ridgun -o idem.dll --target x86_64-windows > out1.txt 2>&1
grep -q "idem function 'table': a parameter of type" out1.txt && [ ! -e idem.dll ] && echo IDEM_OK
! "$R" build --so arch.ridgun -o arch.dll --target x86_64-windows > out2.txt 2>&1
grep -q "processor operation 'count': a parameter is a group" out2.txt && [ ! -e arch.dll ] && echo ARCH_OK
"$R" build --so plain.ridgun -o plain.dll --target x86_64-windows > out3.txt 2>&1
[ -s plain.dll ] && echo PLAIN_OK
