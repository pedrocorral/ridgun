#!/usr/bin/env bash
# @tests TS-COMP-034
# @tests TS-COMP-035
# Toolchain check for docs/compiler/FINDINGS.md A10: `ridgunc build --so` stops on the errors of
# `arch ::` and `idem ::` declarations that `ridgunc build` stops on, before anything of the target,
# and a source without them reaches the rule of the target.
# Usage: so_refuses_arch_and_idem_errors.sh <ridgunc binary> <work dir>
# Prints IDEM_OK, ARCH_OK and PLAIN_OK: a word that is missing is a broken rule.
# The target is x86_64-linux. Only Mach-O and PE make a shared library (ADR-0016), and neither is in
# the table of targets until its runtime is built the one way (docs/compiler/design/07-back.md, the
# targets): each says "not supported yet". So the plain source shows the rule of the target the
# table holds: x86_64-linux makes no shared object and names ADR-0016, and no file is written. When
# PE is in the table, the plain source is built for it again and the library is asked for.
set -e
R="$1"; O="$2/sochecks"
rm -rf "$O"; mkdir -p "$O"; cd "$O"
printf 'idem :: table (Agent Int Int) => [Int]\n        table ag =  [1, 2]\n\nfn :: double Int => Int\n      double n =  n * 2\n' > idem.ridgun
printf 'arch :: count Tensor[U32 * 4] Int => Int\n        count a n =  n + 1\n\nfn :: double Int => Int\n      double n =  n * 2\n' > arch.ridgun
printf 'fn :: double Int => Int\n      double n =  n * 2\n' > plain.ridgun
! "$R" build --so idem.ridgun -o idem.so --target x86_64-linux > out1.txt 2>&1
grep -q "idem function 'table': a parameter of type" out1.txt && [ ! -e idem.so ] && echo IDEM_OK
! "$R" build --so arch.ridgun -o arch.so --target x86_64-linux > out2.txt 2>&1
grep -q "processor operation 'count': a parameter is a group" out2.txt && [ ! -e arch.so ] && echo ARCH_OK
! "$R" build --so plain.ridgun -o plain.so --target x86_64-linux > out3.txt 2>&1
grep -q "shared libraries for x86_64-linux are not supported (ADR-0016)" out3.txt && [ ! -e plain.so ] && echo PLAIN_OK
