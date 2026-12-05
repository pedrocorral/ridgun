#!/bin/sh
# @tests TS-VM-004
# aspect: errors, context, neighbours, result
# The images that keep the old hand-built runtime (the blob: Windows, macOS and the ELF image with
# RIDGUN_RUNTIME=old) make and read a text in the old form, three blocks. Two routines of the
# encoder read a text: `str char at` and the sort by text keys. Each exists in two forms
# (ADR-0022, step B): this script builds a program that uses both, with the blob, and compares
# what it prints with what the LLVM back end prints. A routine of the wrong form would give other
# bytes or stop.
# Run from the repository root:  sh tests/runtime/run-texts-in-the-old-runtime.sh   RIDGUNC=/path
set -u
ulimit -v 8000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
case $(uname -m) in x86_64) ;; *) echo "skip  texts in the old runtime: x86-64 only"; exit 0 ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/oldrt.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
cat > t.ridgun <<'SRC'
fn :: grow Int String => String
      grow k acc =
        | k == 0 => acc
        | otherwise => grow (k - 1) (acc + acc)

fn :: report String => ()
      report s =
        n = str len s
        echo "length" n "bytes first, last, at the length, at -1, far past:" (str char at s 0) (str char at s (n - 1)) (str char at s n) (str char at s (0 - 1)) (str char at s (n + 100))

fn :: main => ()
      main =
        big = grow 12 "0123456789abcdef"
        report ""
        report "a"
        report (str slice big 0 7)
        report (str slice big 0 64)
        report (str slice big 0 5000)
        echo (sort by texts [1, 2, 3, 4, 5, 6] ["pear", "apple", "fig", "", "apple pie", "applesauce and more than eight bytes"])
        echo (sort by texts [1, 2, 3] [(str slice big 0 40), (str slice big 3 43), (str slice big 0 41)])
        echo ((str slice big 0 20) == (str slice big 16 36)) ((str slice big 0 20) == (str slice big 1 21)) (str len (big + "x"))
SRC
if ! timeout 300 "$ridgunc" build t.ridgun -o t_llvm > b1.txt 2>&1; then echo "FAIL  texts in the old runtime: the program does not build with LLVM"; head -3 b1.txt; exit 1; fi
if ! RIDGUN_RUNTIME=old timeout 300 "$ridgunc" build t.ridgun -o t_old --target x86_64-elf > b2.txt 2>&1; then echo "FAIL  texts in the old runtime: the program does not build with the old runtime"; head -3 b2.txt; exit 1; fi
timeout 60 ./t_llvm > want.txt 2>&1; wrc=$?
timeout 60 ./t_old > got.txt 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "FAIL  texts in the old runtime: exit status $wrc with LLVM, $grc with the old runtime"; exit 1; fi
if [ "$(wc -l < want.txt)" -ne 8 ]; then echo "FAIL  texts in the old runtime: the program printed $(wc -l < want.txt) lines with LLVM, not 8"; exit 1; fi
if cmp -s want.txt got.txt; then echo "ok    texts in the old runtime: str char at and sort by texts print what LLVM prints"; exit 0; fi
echo "FAIL  texts in the old runtime: the old runtime printed other text than LLVM"; diff want.txt got.txt | head -6; exit 1
