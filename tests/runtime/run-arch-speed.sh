#!/bin/sh
# @clocked
# @tests TS-COMP-034
# aspect: speed, result, targets
# FR-COMP-034 AC-2 and AC-4 (FINDINGS E486, ASSUMPTIONS A184): SHA-256 of 4 000 bytes and AES-256 in
# counter mode over a page of 4 096 bytes, written with the instructions of the processor in `arch`
# functions, each take at most twice the time OpenSSL takes for the same bytes on this machine
# (`openssl speed`). The values are checked first.
#   result:  the digest of 4 000 bytes 'a' is that of `openssl dgst -sha256`; the first and the last
#            block of the key stream of a page are those of `openssl enc -aes-256-ctr` over zeros;
#   speed:   the time of one hash and of one page: the difference of a run of R and a run of 1 over
#            R - 1, R chosen from a first run of 200 so that the long run lasts about a second;
#            against the bytes a second `openssl speed -seconds 1` gives;
#   targets: LLVM on x86-64 Linux, where the variants run (run-arch-variants.sh builds and runs the
#            targets that run the portable definition);
#   portable (ASSUMPTIONS A186, FINDINGS E501, E502): the same two programs run on their portable
#            definitions (RIDGUN_CPU=2) take no more time than the same programs built by the
#            compiler of the branch main (`main:bin/ridgunc`, before the rewrite) take in the same
#            run, both with the values of OpenSSL: seven turns, each program once in each and the
#            first of a turn the last of the next, and the middle of the seven of each (E1022: by one
#            run of each it failed at 1.4 % what seven turns show 5 % faster); the portable definition of four rounds of SHA
#            (`sha rounds`, its rounds opened in it) calls the runtime only to make the two groups
#            it gives back (a tensor of its size, its shape a block made and freed around it) and
#            the pair that holds them: none in a round (read from its LLVM code, RIDGUN_KEEP_IR).
# A time above a bound is said with its measure, and the bound is not widened.
# Not covered: other sizes; the variants of several groups (FINDINGS E500); the calls of a round on
# the encoder and wasm32 (run-arch-variants.sh runs their values; their code is the same L).
set -u
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
RIDGUNC=${RIDGUNC:-$ROOT/bin/ridgunc}
CASE=$ROOT/tests/cases/tensors/arch_sha256_matches_fips_180_4.ridgun
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
ulimit -v 4000000
fail=0

now() { date +%s%N; }

# The nanoseconds of one run of $1 with argument $2.
run_ns() {
  t0=$(now)
  timeout 300 "$1" "$2" > "$W/run.out" 2>&1 || { echo "FAIL  speed: $1 $2 stopped: $(cat "$W/run.out")" >&2; return 1; }
  t1=$(now)
  echo $((t1 - t0))
}

# The nanoseconds of one repetition of program $1: runs of 1, 200 and R.
per_rep() {
  one=$(run_ns "$1" 1) || return 1
  few=$(run_ns "$1" 200) || return 1
  est=$(( (few - one) / 199 ))
  [ "$est" -gt 0 ] || est=1
  reps=$(( 1000000000 / est ))
  [ "$reps" -ge 200 ] || reps=200
  [ "$reps" -le 2000000 ] || reps=2000000
  many=$(run_ns "$1" "$reps") || return 1
  one=$(run_ns "$1" 1) || return 1
  echo $(( (many - one) / (reps - 1) ))
}

# The nanoseconds OpenSSL takes for $2 bytes of $1 (`openssl speed -mr`: bytes a second).
openssl_ns() {
  rate=$(timeout 60 openssl speed -mr -seconds 1 -bytes "$2" $1 2>/dev/null | sed -n 's/^+F:[0-9]*:[^:]*:\([0-9.]*\)$/\1/p' | tail -1)
  [ -n "$rate" ] || { echo "FAIL  speed: openssl speed $1 gave no rate" >&2; return 1; }
  awk -v r="$rate" -v b="$2" 'BEGIN { printf "%d\n", b * 1e9 / r }'
}

judge() {
  what=$1; ours=$2; theirs=$3
  if [ $((ours)) -le $((2 * theirs)) ]; then
    echo "ok    speed: $what: $ours ns, OpenSSL $theirs ns (at most twice)"
  else
    echo "FAIL  speed: $what: $ours ns, OpenSSL $theirs ns: more than twice (FINDINGS E486 says where the time goes)"
    fail=1
  fi
}

command -v openssl > /dev/null || { echo "FAIL  speed: no openssl on this machine: the bounds of AC-2 and AC-4 are its times"; exit 1; }

# ── SHA-256 of 4 000 bytes (AC-2) ──
sed -n '/^fn :: main => ()$/q;p' "$CASE" > "$W/sha.ridgun"
cat >> "$W/sha.ridgun" << 'SHAMAIN'
fn :: letters Int String => String
      letters n acc =
        | n <= 0 => acc
        | otherwise => letters (n - 1) (acc + "a")

-- The blocks of the message absorbed r times, each time from the state the last left.
fn :: absorbed Tensor[U32 * 4] Tensor[U32 * 4] Tensor[U8 * n * 64] Tensor[U32 * 16 * 4] Int Int => Tensor[U32 * 4] Tensor[U32 * 4]
      absorbed a e msg k rows r =
        | r <= 0 => (a, e)
        | otherwise =>
          a1, e1 = sha absorb a e msg k 0 rows
          absorbed a1 e1 msg k rows (r - 1)

fn :: main => ()
      main =
        k = sha constants
        r = str to int (list nth or (cli args) 1 "1")
        msg = letters 4000 ""
        echo (digest hex (absorbed (group4 0x6a09e667 0xbb67ae85 0x3c6ef372 0xa54ff53a) (group4 0x510e527f 0x9b05688c 0x1f83d9ab 0x5be0cd19) (sha padded msg) k (((str len msg) + 9 + 63) / 64) r))
SHAMAIN

# ── AES-256 in counter mode over a page (AC-4) ──
cat > "$W/aes.ridgun" << 'AESPROG'
arch :: aes round Tensor[U8 * 16] Tensor[U8 * 16] Tensor[U8 * 256] => Tensor[U8 * 16]
        aes round s k box =
          t = box_(s_i)
          r = group pick t [0, 5, 10, 15, 4, 9, 14, 3, 8, 13, 2, 7, 12, 1, 6, 11]
          a1 = group pick r [1, 2, 3, 0, 5, 6, 7, 4, 9, 10, 11, 8, 13, 14, 15, 12]
          a2 = group pick r [2, 3, 0, 1, 6, 7, 4, 5, 10, 11, 8, 9, 14, 15, 12, 13]
          a3 = group pick r [3, 0, 1, 2, 7, 4, 5, 6, 11, 8, 9, 10, 15, 12, 13, 14]
          x0 = (r_i shl 1) xor ((r_i shr 7) * 27)
          x1 = (a1_i shl 1) xor ((a1_i shr 7) * 27)
          m = ((x0_i xor x1_i) xor a1_i) xor (a2_i xor a3_i)
          m_i xor k_i
        aes round s k box on x64 =
          group as u8 (cpu aesenc (group as u64 s) (group as u64 k))

arch :: aes last round Tensor[U8 * 16] Tensor[U8 * 16] Tensor[U8 * 256] => Tensor[U8 * 16]
        aes last round s k box =
          t = box_(s_i)
          r = group pick t [0, 5, 10, 15, 4, 9, 14, 3, 8, 13, 2, 7, 12, 1, 6, 11]
          r_i xor k_i
        aes last round s k box on x64 =
          group as u8 (cpu aesenclast (group as u64 s) (group as u64 k))

arch :: aes encrypt block Tensor[U8 * 16] Tensor[U8 * 15 * 16] Tensor[U8 * 256] => Tensor[U8 * 16]
        aes encrypt block p keys box =
          k0 = keys_(0,)
          s0 = p_i xor k0_i
          s1 = aes round s0 keys_(1,) box
          s2 = aes round s1 keys_(2,) box
          s3 = aes round s2 keys_(3,) box
          s4 = aes round s3 keys_(4,) box
          s5 = aes round s4 keys_(5,) box
          s6 = aes round s5 keys_(6,) box
          s7 = aes round s6 keys_(7,) box
          s8 = aes round s7 keys_(8,) box
          s9 = aes round s8 keys_(9,) box
          s10 = aes round s9 keys_(10,) box
          s11 = aes round s10 keys_(11,) box
          s12 = aes round s11 keys_(12,) box
          s13 = aes round s12 keys_(13,) box
          aes last round s13 keys_(14,) box

-- The S-box of AES, computed (FIPS 197 §5.1.1).
fn :: rotl8 Int Int => Int
      rotl8 x n =  ((x shl n) or (x shr (8 - n))) and 255

fn :: box fill Tensor[U8] Int Int Bool => Tensor[U8]
      box fill box p q first =
        | p == 1 and not first => box
        | otherwise =>
          p1 = (p xor (p shl 1) xor ((p shr 7) * 27)) and 255
          q1 = (q xor (q shl 1)) and 255
          q2 = (q1 xor (q1 shl 2)) and 255
          q3 = (q2 xor (q2 shl 4)) and 255
          q4 = (q3 xor ((q3 shr 7) * 9)) and 255
          box_(p1) = (q4 xor (rotl8 q4 1) xor (rotl8 q4 2) xor (rotl8 q4 3) xor (rotl8 q4 4)) xor 99
          box fill box p1 q4 False

fn :: make box => Tensor[U8]
      make box =
        box = Tensor[U8 * 256]
        box_(0) = 99
        box fill box 1 1 True

fn :: hex digit Int => Int
      hex digit c =
        | c >= 97 => c - 87
        | otherwise => c - 48

fn :: from hex Tensor[U8] String Int Int => Tensor[U8]
      from hex t s i n =
        | i >= n => t
        | otherwise =>
          t_(i) = ((hex digit (str char at s (2 * i))) * 16) + (hex digit (str char at s ((2 * i) + 1)))
          from hex t s (i + 1) n

fn :: to hex Tensor[U8] Int Int String => String
      to hex t i n acc =
        | i >= n => acc
        | otherwise => to hex t (i + 1) n (acc + (str slice "0123456789abcdef" (t_(i) shr 4) ((t_(i) shr 4) + 1)) + (str slice "0123456789abcdef" (t_(i) and 15) ((t_(i) and 15) + 1)))

-- The key schedule of AES-256 (FIPS 197 §5.2, Nk = 8), byte i of word w at keys_(w / 4, (w % 4) * 4 + i).
fn :: key byte Tensor[U8] Int Int => Int
      key byte keys w i =  keys_(w / 4, ((w % 4) * 4) + i)

fn :: expand Tensor[U8] Tensor[U8] Int Int => Tensor[U8]
      expand keys box w rcon =
        | w >= 60 => keys
        | (w % 8) == 0 =>
          keys_(w / 4, (w % 4) * 4) = (key byte keys (w - 8) 0) xor box_(key byte keys (w - 1) 1) xor rcon
          keys_(w / 4, ((w % 4) * 4) + 1) = (key byte keys (w - 8) 1) xor box_(key byte keys (w - 1) 2)
          keys_(w / 4, ((w % 4) * 4) + 2) = (key byte keys (w - 8) 2) xor box_(key byte keys (w - 1) 3)
          keys_(w / 4, ((w % 4) * 4) + 3) = (key byte keys (w - 8) 3) xor box_(key byte keys (w - 1) 0)
          expand keys box (w + 1) ((rcon shl 1) xor ((rcon shr 7) * 283))
        | (w % 8) == 4 =>
          keys_(w / 4, (w % 4) * 4) = (key byte keys (w - 8) 0) xor box_(key byte keys (w - 1) 0)
          keys_(w / 4, ((w % 4) * 4) + 1) = (key byte keys (w - 8) 1) xor box_(key byte keys (w - 1) 1)
          keys_(w / 4, ((w % 4) * 4) + 2) = (key byte keys (w - 8) 2) xor box_(key byte keys (w - 1) 2)
          keys_(w / 4, ((w % 4) * 4) + 3) = (key byte keys (w - 8) 3) xor box_(key byte keys (w - 1) 3)
          expand keys box (w + 1) rcon
        | otherwise =>
          keys_(w / 4, (w % 4) * 4) = (key byte keys (w - 8) 0) xor (key byte keys (w - 1) 0)
          keys_(w / 4, ((w % 4) * 4) + 1) = (key byte keys (w - 8) 1) xor (key byte keys (w - 1) 1)
          keys_(w / 4, ((w % 4) * 4) + 2) = (key byte keys (w - 8) 2) xor (key byte keys (w - 1) 2)
          keys_(w / 4, ((w % 4) * 4) + 3) = (key byte keys (w - 8) 3) xor (key byte keys (w - 1) 3)
          expand keys box (w + 1) rcon

fn :: set first Tensor[U8] Tensor[U8] Int => Tensor[U8]
      set first keys key i =
        | i >= 32 => keys
        | otherwise =>
          keys_(i / 16, i % 16) = key_(i)
          set first keys key (i + 1)

arch :: ctr block Tensor[U8 * 16] Tensor[U8 * 15 * 16] Tensor[U8 * 256] Int => Tensor[U8 * 16]
        ctr block iv keys box n =
          z = group as u32 iv
          c = z_i + n
          b = group as u8 c
          aes encrypt block (group pick two iv b [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 31, 30, 29, 28]) keys box

fn :: ctr rows Tensor[U8 * n * 16] Tensor[U8 * 16] Tensor[U8 * 15 * 16] Tensor[U8 * 256] Int Int Int => Tensor[U8 * n * 16]
      ctr rows out iv keys box ctr at k =
        | k <= 0 => out
        | otherwise =>
          out_(at,) = ctr block iv keys box (ctr + at)
          ctr rows out iv keys box ctr (at + 1) (k - 1)

-- The key stream of a page, made r times into the same tensor.
fn :: pages Tensor[U8 * n * 16] Tensor[U8 * 16] Tensor[U8 * 15 * 16] Tensor[U8 * 256] Int => Tensor[U8 * n * 16]
      pages out iv keys box r =
        | r <= 0 => out
        | otherwise => pages (ctr rows out iv keys box 0 0 256) iv keys box (r - 1)

fn :: main => ()
      main =
        r = str to int (list nth or (cli args) 1 "1")
        box = make box
        key = from hex (Tensor[U8 * 32]) "603deb1015ca71be2b73aef0857d77811f352c073b6108d72d9810a30914dff4" 0 32
        keys = expand (set first (Tensor[U8 * 15 * 16]) key 0) box 8 1
        iv = from hex (Tensor[U8 * 16]) "f0f1f2f3f4f5f6f7f8f9fafb00000000" 0 16
        out = pages (Tensor[U8 * 256 * 16]) iv keys box r
        echo (to hex out_(0,) 0 16 "") (to hex out_(255,) 0 16 "")
AESPROG

for p in sha aes; do
  ( cd "$W" && RIDGUN_NO_CACHE=1 timeout 600 "$RIDGUNC" build "$p.ridgun" -o "$p" --quiet ) > "$W/$p.build" 2>&1 || {
    echo "FAIL  speed: the program of $p does not build: $(cat "$W/$p.build")"; exit 1; }
done

# The values first.
want_sha=$(head -c 4000 /dev/zero | tr '\0' a | openssl dgst -sha256 -r | cut -d' ' -f1)
got_sha=$(timeout 60 "$W/sha" 1 2>&1)
if [ "$got_sha" = "$want_sha" ]; then echo "ok    result: the digest of 4 000 bytes is that of OpenSSL"; else echo "FAIL  result: the digest of 4 000 bytes is '$got_sha', OpenSSL gives '$want_sha'"; fail=1; fi
stream=$(head -c 4096 /dev/zero | openssl enc -aes-256-ctr -K 603deb1015ca71be2b73aef0857d77811f352c073b6108d72d9810a30914dff4 -iv f0f1f2f3f4f5f6f7f8f9fafb00000000 -nosalt | od -An -tx1 -v | tr -d ' \n')
want_aes="$(printf '%s\n' "$stream" | cut -c1-32) $(printf '%s\n' "$stream" | cut -c8161-8192)"
got_aes=$(timeout 60 "$W/aes" 1 2>&1)
if [ "$got_aes" = "$want_aes" ]; then echo "ok    result: the first and the last block of the key stream of a page are those of OpenSSL"; else echo "FAIL  result: the key stream of a page gives '$got_aes', OpenSSL '$want_aes'"; fail=1; fi
[ "$fail" = 0 ] || exit 1

# The times.
ours=$(per_rep "$W/sha") || exit 1
theirs=$(openssl_ns sha256 4000) || exit 1
judge "SHA-256 of 4 000 bytes (AC-2)" "$ours" "$theirs"
ours=$(per_rep "$W/aes") || exit 1
theirs=$(openssl_ns "-evp aes-256-ctr" 4096) || exit 1
judge "AES-256 in counter mode over 4 096 bytes (AC-4)" "$ours" "$theirs"

# ── The portable definitions against the compiler of main (A186, E501, E502) ──
# Once a version is installed the compiler of main is the one asked: it is then judged against the last one of main that is another (FINDINGS E1229).
: > "$W/main.err"
for c in $(git -C "$ROOT" log --format=%H main -- bin/ridgunc 2>> "$W/main.err"); do
  git -C "$ROOT" show "$c:bin/ridgunc" > "$W/main-ridgunc" 2>> "$W/main.err" || break
  cmp -s "$W/main-ridgunc" "$RIDGUNC" || break
done
{ [ -s "$W/main-ridgunc" ] && ! cmp -s "$W/main-ridgunc" "$RIDGUNC"; } || { echo "FAIL  portable: no other compiler of main could be read: $(cat "$W/main.err")"; exit 1; }
chmod +x "$W/main-ridgunc"
for p in sha aes; do
  ( cd "$W" && RIDGUN_NO_CACHE=1 timeout 600 "$W/main-ridgunc" build "$p.ridgun" -o "$p.main" --quiet ) > "$W/$p.main.build" 2>&1 || {
    echo "FAIL  portable: the program of $p does not build with the compiler of main: $(cat "$W/$p.main.build")"; exit 1; }
done
RIDGUN_CPU=2
export RIDGUN_CPU
wrong=0
for b in sha sha.main; do
  got=$(timeout 60 "$W/$b" 1 2>&1)
  [ "$got" = "$want_sha" ] || { echo "FAIL  portable: $b gives the digest '$got', OpenSSL '$want_sha'"; wrong=1; }
done
for b in aes aes.main; do
  got=$(timeout 60 "$W/$b" 1 2>&1)
  [ "$got" = "$want_aes" ] || { echo "FAIL  portable: $b gives the key stream '$got', OpenSSL '$want_aes'"; wrong=1; }
done
[ "$wrong" = 0 ] || exit 1
echo "ok    portable: the programs of both compilers give the values of OpenSSL on the portable definitions"
for p in sha aes; do
  : > "$W/$p.turns"; : > "$W/$p.main.turns"
  for t in 1 2 3 4 5 6 7; do
    if [ $((t % 2)) -eq 1 ]; then turn="$p $p.main"; else turn="$p.main $p"; fi
    for b in $turn; do ns=$(per_rep "$W/$b") || exit 1; echo "$ns" >> "$W/$b.turns"; done
  done
  ours=$(sort -n "$W/$p.turns" | sed -n 4p); main=$(sort -n "$W/$p.main.turns" | sed -n 4p)
  said="$p: middle of seven turns $ours ns ($(sort -n "$W/$p.turns" | tr '\n' ' ')), the compiler of main $main ns ($(sort -n "$W/$p.main.turns" | tr '\n' ' '))"
  if [ "$ours" -le "$main" ]; then
    echo "ok    portable: $said"
  else
    echo "FAIL  portable: $said: slower (FINDINGS E502 says where the time goes)"
    fail=1
  fi
done
unset RIDGUN_CPU

# The calls of the runtime in the portable definition of four rounds.
sed -n '/^-- One round of SHA-256/,/^-- The next four words/p' "$CASE" | sed '$d' > "$W/rounds.ridgun"
cat >> "$W/rounds.ridgun" << 'ROUNDSMAIN'
fn :: main => ()
      main =
        g = Tensor[U32 * 4] with 7
        a, e = sha rounds g g g
        echo a_(0) e_(0)
ROUNDSMAIN
( cd "$W" && RIDGUN_KEEP_IR="$W/rounds.ll" RIDGUN_NO_CACHE=1 timeout 600 "$RIDGUNC" build rounds.ridgun -o rounds --quiet ) > "$W/rounds.build" 2>&1 || {
  echo "FAIL  portable: the program of four rounds does not build: $(cat "$W/rounds.build")"; exit 1; }
awk '/^define .*\.portable\(/ { on = 1 } on && /call .*@rg_/ && !/@rg_[pv]_/ { n++; sub(/.*@/, ""); sub(/\(.*/, ""); names = names " " $0 } on && /^}/ { on = 0 } END { print n + 0 ":" names }' "$W/rounds.ll" > "$W/rounds.calls"
names=$(cut -d: -f2 "$W/rounds.calls")
made=$(printf '%s\n' "$names" | tr ' ' '\n' | grep -c '^rg_tensor_zeros_')
other=$(printf '%s\n' "$names" | tr ' ' '\n' | grep -v '^$' | grep -cv '^rg_tensor_zeros_\|^rg_block_new$\|^rg_block_free$')
if [ "$made" -le 2 ] && [ "$other" -eq 0 ]; then
  echo "ok    portable: four rounds of SHA call the runtime only to make the two groups and the pair they give back, none in a round:$names"
else
  echo "FAIL  portable: four rounds of SHA call the runtime for more than the two groups and the pair they give back:$names"
  fail=1
fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $fail
