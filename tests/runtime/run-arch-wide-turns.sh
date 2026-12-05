#!/bin/sh
# @tests TS-COMP-034
# aspect: result, targets, neighbours, errors
# A loop over the rows of a table takes several rows a turn and runs the `by n` variant of
# its operations (FR-COMP-034 point 6, ADR-0017 "As built (1.0.84)"). This checks that the
# variant really runs, which no test did: the cases compare the result with the portable
# definition, and a variant that is never taken gives the right result too. (So the libs
# had a `by 4` variant of AES that never ran in their counter loop, and a time measured
# here for it was the time of the one-block variant: FR-COMP-034, "Facts checked".)
# How: an operation whose three definitions give three different results on purpose, the
# only way to see from outside which one ran:
#   portable             the value
#   `on x64 by 4`        the value + 1 000 000   (names no instruction: every x64 has it)
#   `on x64`             the value + 2 000 000
# The loop has what a counter mode has and what made a loop go one row at a time up to
# 1.0.83: a group that stays (`k`) and a number that goes up with the row (`base + at`). The
# operation also reads a row of a table by a number it is given, the row of the loop.
#   1. ten rows: rows 0 to 7 are two turns of four (+ 1 000 000), rows 8 and 9 one at a time
#      (+ 2 000 000), each with the value of its own row;
#   2. RIDGUN_CPU=2: every row is the portable value;
#   3. a loop whose group goes round (each row needs the one before) stays one row at a
#      time: every row + 2 000 000.
# Run from the repository root:  sh tests/runtime/run-arch-wide-turns.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
case $(uname -m) in x86_64) ;; *) echo "skip  wide turns: the marker variants are for x64"; exit 0 ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/archwide.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
failed=0
ok() { echo "ok    wide turns: $1"; }
bad() { echo "FAIL  wide turns: $1"; failed=1; }

cat > wide.ridgun <<'EOF'
arch :: mark Tensor[U32 * 4] Tensor[U32 * 4] Tensor[U32 * 10 * 4] Int Int => Tensor[U32 * 4]
        mark a k t n r =
          row = t_(r,)
          ((a_i + k_i) + row_i) + n
        mark a k t n r on x64 by 4 =
          row = t_(r,)
          (((a_i + k_i) + row_i) + n) + 1000000
        mark a k t n r on x64 =
          row = t_(r,)
          (((a_i + k_i) + row_i) + n) + 2000000

fn :: mark rows Tensor[U32 * n * 4] Tensor[U32 * 10 * 4] Tensor[U32 * 4] Int Int Int => Tensor[U32 * n * 4]
      mark rows out src k base at left =
        | left <= 0 => out
        | otherwise =>
          out_(at,) = mark src_(at,) k src (base + at) at
          mark rows out src k base (at + 1) (left - 1)

-- the group goes round: row r needs what row r - 1 gave
fn :: chain rows Tensor[U32 * n * 4] Tensor[U32 * 10 * 4] Tensor[U32 * 4] Int Int => Tensor[U32 * n * 4]
      chain rows out src acc at left =
        | left <= 0 => out
        | otherwise =>
          next = mark src_(at,) acc src 0 at
          out_(at,) = next
          chain rows out src next (at + 1) (left - 1)

fn :: fill Tensor[U32] Int => Tensor[U32]
      fill t r =
        | r >= 10 => t
        | otherwise =>
          t_(r, 0) = (r * 10) + 1
          t_(r, 1) = (r * 10) + 2
          t_(r, 2) = (r * 10) + 3
          t_(r, 3) = (r * 10) + 4
          fill t (r + 1)

fn :: show Tensor[U32] Int => ()
      show t r =
        | r >= 10 => ()
        | otherwise =>
          echo t_(r, 0) t_(r, 3)
          show t (r + 1)

fn :: main => ()
      main =
        src = fill (Tensor[U32 * 10 * 4]) 0
        k = group u32 [100, 200, 300, 400]
        out = mark rows (Tensor[U32 * 10 * 4]) src k 7 0 10
        show out 0
        echo "chain"
        z = group u32 [0, 0, 0, 0]
        ch = chain rows (Tensor[U32 * 10 * 4]) src z 0 10
        echo ch_(0, 0) ch_(1, 0) ch_(9, 0)
EOF
# row r, column c (0 or 3): two times the element, the element of k, base + r
want_rows() { awk -v t4="$1" -v t1="$2" 'BEGIN { for (r = 0; r < 10; r++) { tag = (r < 8) ? t4 : t1; print 2 * (r * 10 + 1) + 100 + 7 + r + tag, 2 * (r * 10 + 4) + 400 + 7 + r + tag } }'; }
# the chain: row r, column 0, is the sum of two times the elements up to r, plus the tags
want_chain() { awk -v tag="$1" 'BEGIN { s = 0; for (r = 0; r < 10; r++) { s = s + 2 * (r * 10 + 1) + tag; if (r == 0) a = s; if (r == 1) b = s; if (r == 9) c = s } print a, b, c }'; }

if ! timeout 300 "$ridgunc" build wide.ridgun -o wide --quiet > build.txt 2>&1; then bad "the program does not build: $(head -c 300 build.txt)"; echo "the variant of a wide turn is not checked"; exit 1; fi

timeout 60 ./wide > got.txt 2>&1
sed -n '1,10p' got.txt > got_rows.txt
want_rows 1000000 2000000 > want_rows.txt
if cmp -s got_rows.txt want_rows.txt; then ok "eight rows in turns of four run the by 4 variant, the last two the variant of one row, each with its own row and number"; else bad "the rows of the loop with a group that stays and a number that goes up:"; paste got_rows.txt want_rows.txt | head -12; fi
if [ "$(sed -n '12p' got.txt)" = "$(want_chain 2000000)" ]; then ok "a loop whose group goes round takes one row at a time"; else bad "the chain printed '$(sed -n '12p' got.txt)', not '$(want_chain 2000000)'"; fi

RIDGUN_CPU=2 timeout 60 ./wide > gotp.txt 2>&1
sed -n '1,10p' gotp.txt > gotp_rows.txt
want_rows 0 0 > wantp_rows.txt
if cmp -s gotp_rows.txt wantp_rows.txt && [ "$(sed -n '12p' gotp.txt)" = "$(want_chain 0)" ]; then ok "with RIDGUN_CPU=2 every row is the portable value"; else bad "the portable rows:"; paste gotp_rows.txt wantp_rows.txt | head -12; sed -n '12p' gotp.txt; fi

cd /
[ "$failed" -eq 0 ] && echo "a wide turn runs the variant made for it"
exit "$failed"
