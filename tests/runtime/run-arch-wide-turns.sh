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

# A turn asks before it starts what the build cannot know inside the round (16 R18): the rows of
# the turn inside the sizes of the tensors read and written, a table of a look-up of bytes of 256
# or more. When that does not hold, or a step of the row can stop all the same (a read at a place
# the data of the row gives), the run stops where one row a turn stops, with the same message, with or
# without the variant.
cat > stops.ridgun <<'EOF'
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

fn :: part rows Tensor[U32 * n * 4] Tensor[U32 * 10 * 4] Tensor[U32 * 4] Tensor[Int * 10] Int Int => Tensor[U32 * n * 4]
      part rows out src k d at left =
        | left <= 0 => out
        | otherwise =>
          share = d_(d_(at))
          out_(at,) = mark src_(at,) k src share at
          part rows out src k d (at + 1) (left - 1)

fn :: fill Tensor[U32] Int => Tensor[U32]
      fill t r =
        | r >= 10 => t
        | otherwise =>
          t_(r, 0) = r
          t_(r, 1) = r
          t_(r, 2) = r
          t_(r, 3) = r
          fill t (r + 1)

fn :: parts Tensor[Int] Int => Tensor[Int]
      parts d r =
        | r >= 10 => d
        | r == 5 =>
          d_(r) = 99
          parts d (r + 1)
        | otherwise =>
          d_(r) = r
          parts d (r + 1)

fn :: first given [String] => String
      first given (_:x:_) =  x
      first given _ =  ""

fn :: main => ()
      main =
        src = fill (Tensor[U32 * 10 * 4]) 0
        k = group u32 [1, 2, 3, 4]
        which = first given (cli args)
        | which == "sizes" =>
          out = mark rows (Tensor[U32 * 8 * 4]) src k 0 0 10
          echo out_(0, 0)
        | otherwise =>
          out = part rows (Tensor[U32 * 10 * 4]) src k (parts (Tensor[Int * 10]) 0) 0 10
          echo out_(0, 0)
EOF
cat > looks.ridgun <<'EOF'
arch :: tag Tensor[U8 * 16] => Tensor[U8 * 16]
        tag s =  s_i xor 0
        tag s on x64 by 4 =  s_i xor 1
        tag s on x64 =  s_i xor 2

arch :: looked Tensor[U8 * 16] Tensor[U8 * SIZE] => Tensor[U8 * 16]
        looked s box =
          t = box_(s_i)
          t

fn :: look rows Tensor[U8 * n * 16] Tensor[U8 * 10 * 16] Tensor[U8] Int Int => Tensor[U8 * n * 16]
      look rows out src box at left =
        | left <= 0 => out
        | otherwise =>
          out_(at,) = tag (looked src_(at,) box)
          look rows out src box (at + 1) (left - 1)

fn :: bytes Tensor[U8] Int Int => Tensor[U8]
      bytes t i n =
        | i >= n => t
        | otherwise =>
          t_(i) = i
          bytes t (i + 1) n

fn :: rows of bytes Tensor[U8] Int => Tensor[U8]
      rows of bytes t r =
        | r >= 10 => t
        | otherwise =>
          t_(r, 0) = r * 20
          t_(r, 15) = r
          rows of bytes t (r + 1)

fn :: main => ()
      main =
        src = rows of bytes (Tensor[U8 * 10 * 16]) 0
        box = bytes (Tensor[U8 * SIZE]) 0 SIZE
        out = look rows (Tensor[U8 * 10 * 16]) src box 0 10
        echo out_(0, 0) out_(9, 0) out_(9, 15)
EOF

stop_same() {
  # $1: the program, $2: its argument, $3: what the case is
  RIDGUN_CPU=2 timeout 60 ./$1 $2 > p.out 2> p.err; prc=$?
  timeout 60 ./$1 $2 > v.out 2> v.err; vrc=$?
  if [ "$prc" -ne 0 ] && [ -s p.err ] && [ "$prc" -eq "$vrc" ] && cmp -s p.err v.err && cmp -s p.out v.out; then ok "$3: the stop of one row a turn, with and without the variant"; else bad "$3: portable rc $prc '$(head -c 200 p.err)', variant rc $vrc '$(head -c 200 v.err)'"; fi
}
if timeout 300 "$ridgunc" build stops.ridgun -o stops --quiet > sbuild.txt 2>&1; then
  stop_same stops sizes "a write past the rows of a tensor of 8 rows, which the entry of the round refuses"
  stop_same stops parts "a read at a place the data of row 5 of 10 gives, past the tensor, a step of the row done row after row"
  if timeout 300 "$ridgunc" dump --stage 8 stops.ridgun > stops8.txt 2>&1 && grep -q "fn mark rows _ _ _ _ _ _/for 0:1/bounded/row" stops8.txt && ! grep -q "fn mark rows _ _ _ _ _ _/for 0:1/checked/row" stops8.txt && grep -q ": lanes 16 u32 = lanes each add \[" stops8.txt; then ok "the round of two sizes takes its turns in the copy that knows its bounds (16 R19), and in the one that checks them goes one row a turn"; else bad "the round of two sizes: $(grep -c 'lanes 16 u32' stops8.txt) wide lines, its rounds: $(grep '^fn mark rows' stops8.txt | cut -d' ' -f2-20 | head -8 | tr '\n' ';')"; fi
else bad "the program of stops does not build: $(head -c 300 sbuild.txt)"; fi
sed 's/SIZE/256/g' looks.ridgun > looks256.ridgun
sed 's/SIZE/16/g' looks.ridgun > looks16.ridgun
if timeout 300 "$ridgunc" build looks256.ridgun -o looks256 --quiet > lbuild.txt 2>&1 && timeout 300 "$ridgunc" build looks16.ridgun -o looks16 --quiet >> lbuild.txt 2>&1; then
  if timeout 300 "$ridgunc" dump --stage 8 looks256.ridgun > looks8.txt 2>&1 && grep -q ": lanes 64 u8 = lanes looked \[" looks8.txt; then ok "the look-ups of the portable body take the turn on the bytes of four rows, the table asked to hold 256"; else bad "the look-ups have no turn of four rows: $(grep 'lanes looked' looks8.txt | head -2)"; fi
  timeout 60 ./looks256 > l256.txt 2>&1
  if [ "$(cat l256.txt)" = "1 182 11" ]; then ok "a table of 256: every row looked up, the rows of four with the by 4 variant"; else bad "a table of 256 printed '$(cat l256.txt)', not '1 182 11'"; fi
  stop_same looks16 "" "a table of 16 given to the look-ups"
else bad "the program of looks does not build: $(head -c 300 lbuild.txt)"; fi

cd /
[ "$failed" -eq 0 ] && echo "a wide turn runs the variant made for it"
exit "$failed"
