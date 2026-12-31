#!/bin/sh
# @tests TS-COMP-034
# aspect: result, errors, context, targets, speed, memory, neighbours
# The variants of an `arch` function are chosen at start by the features of the processor
# (FR-COMP-034 points 2, 4, 8 and 9; FINDINGS E486, which this checks: up to the build after
# commit 23 every call ran the portable definition, and a variant that named an instruction would
# have stopped, the runtime having only a stub for it). An operation whose definitions give
# different results on purpose shows from outside which one ran:
#   portable              the value
#   `on arm64`            the value + 3 000 000   (another processor)
#   `on x64 by 4`         the value + 1 000 000   (several groups at once: the loop of point 6, E500)
#   `on x64`              the value + 2 000 000   (names no instruction: needs only that variants run)
#   result:          the `on x64` variant runs: + 2 000 000 on each element;
#   targets:         RIDGUN_CPU=2 runs the portable definition (point 4), RIDGUN_CPU=3 the variant,
#                    which needs no feature of a level above 3 (A185); the programs built by the
#                    encoder (--target x86_64-elf) and for wasm32 (tests/wasm/build-case.sh) run it
#                    too (points 8 and AC-6); arm64 is not built (TASK-0096, set aside by the owner);
#                    a variant that names
#                    `cpu aesenc` reaches LLVM as the intrinsic called on vectors of its lanes
#                    (ASSUMPTIONS A186), declared once, no entry of the runtime for it, with the
#                    feature `+aes` told to the variant, and the portable definition under its own
#                    symbol;
#   neighbours:      the `on arm64` and `on x64 by 4` variants never run on x64; a function with no
#                    variant beside the operation gives its own value;
#   errors, context: an operand of an instruction of another size does not build (point 9); the
#                    message names the operation, the operand, the bytes and lanes, and is held by
#                    the variant ("variant 1 of the function 'mix'");
#   result (16 R18): the round `marks` calls the operation, so it has a copy for each set of features
#                    (`rg_p_u<set>.…`, its round `rg_p_ru<set>.…`), chosen before the round by the
#                    words of features read in the record of the thread (no call), the variant of the set
#                    in each copy: the lines under each RIDGUN_CPU are those of the variant chosen;
#   targets (16 R18): a copy is entered only after the features of its own set were asked: two copies of one
#                    body were once made one, and a processor without AVX-512 then ran the copy told it
#                    (FINDINGS E1107); read in the code, as this machine has every set;
#   speed, memory:   n calls of the operation: the instructions grow as n (tests/runtime/growth.sh):
#                    the features are found once and a call reads one word; the IR calls the word of
#                    features (`rg_cpu_word`) only in the functions of the choices (`.choose`), which
#                    the start calls before `main`, so that a call of the operation calls nothing of
#                    the runtime (06: chosen once at start; FINDINGS E504); the peak at 8 000 000
#                    calls is within 2 MB of the peak at 2 000 000: each group a call makes is freed.
# Not covered here: the bits of an instruction against the portable definition (the FIPS cases of
# tests/runtime/run-arch-functions.sh, run on both paths); a processor without AES-NI (the choice
# then takes the portable definition, which this machine cannot show).
# Run from the repository root:  sh tests/runtime/run-arch-variants.sh   RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
case $(uname -m) in x86_64) ;; *) echo "skip  arch variants: the marker variants are for x64"; exit 0 ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/archvar.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
. "$repo/tests/runtime/growth.sh"
failed=0
ok() { echo "ok    arch variants: $1"; }
bad() { echo "FAIL  arch variants: $1"; failed=1; }

# Each call of a copy for a set, by a function told no feature, that does not follow the question of that set's last mask.
unasked() { awk '/^define / { told = /target-features/; last = ""; name = $0 } told { next } /= and i64 %/ { last = $NF } /call [a-z]* *i64 @rg_p_u[0-9]+x[0-9x_]+\./ { s = $0; sub(/.*@rg_p_u/, "", s); sub(/\..*/, "", s); set = s; sub(/.*x/, "", s); if (s != last) print "set " set " after mask " last } /call [a-z]* *i64 @rg_p_u[0-9]+x/ { met++ } END { if (!met) print "no call of a copy" }' "$1"; }

cat > "$tmp/marks.ridgun" <<'EOF'
arch :: mark Tensor[U32 * 4] Int => Tensor[U32 * 4]
        mark a n =  a_i + n
        mark a n on arm64 =  (a_i + n) + 3000000
        mark a n on x64 by 4 =  (a_i + n) + 1000000
        mark a n on x64 =  (a_i + n) + 2000000

fn :: plain Tensor[U32 * 4] => Tensor[U32 * 4]
      plain a =  a_i + 1

fn :: marks Tensor[U32 * 4] Int Int => Int
      marks k left acc =
        | left <= 0 => acc
        | otherwise =>
          m = mark k left
          marks k (left - 1) (acc + m_(0))

fn :: shown => ()
      shown =
        k = group u32 [1, 2, 3, 4]
        m = mark k 10
        echo m_(0) m_(3)
        p = plain k
        echo p_(0) p_(3)

fn :: main => ()
      main =  (cli args) ->
        | (_:n:_) => echo (marks (group u32 [1, 2, 3, 4]) (str to int n) 0)
        | otherwise => shown
EOF

cd "$tmp" || exit 1
if RIDGUN_KEEP_IR="$tmp/marks.ll" timeout 300 "$ridgunc" build marks.ridgun -o marks --quiet > build.txt 2>&1; then
  outside=$(awk '/^define / { f = $0 } /call i64 @rg_cpu_word\(/ && f !~ /\.choose\(\)/ { print f }' marks.ll | head -3)
  if [ -z "$outside" ] && grep -q '\.choose()' marks.ll && awk '/^define i64 @rg_program_main\(/ { on = 1 } on && /call i64 @.*\.choose\(\)/ { found = 1 } on && /^}/ { on = 0 } END { exit !found }' marks.ll; then
    ok "the word of features is read only by the choices, which the start makes before main: a call of the operation calls nothing of the runtime"
  else
    bad "a function other than a choice reads the word of features, or the start makes no choice: '$outside'"
  fi
  if grep -Eq '^define [a-z]* *i64 @rg_p_r?u[0-9x_]*\.' marks.ll && awk '/^define / { rec = 0; calls = 0 } /addrspace\(257\)/ { rec = 1 } /call [a-z]* *i64 @rg_p_u[0-9x_]*\./ { calls = 1 } /^}/ { if (rec && calls) found = 1 } END { exit !found }' marks.ll; then
    ok "the round that calls the operation has a copy for each set of features, chosen before the round on the words of features read in the record of the thread, with no call (16 R18, R9)"
  else
    bad "the IR of the markers has no copy of the round, or its choice reads no word of the record"
  fi
  loose=$(unasked marks.ll)
  if [ -z "$loose" ]; then ok "each copy for a set of features is entered only after that set was asked"; else bad "a copy is entered without its set asked: $loose"; fi
  got=$(timeout 60 ./marks 2>&1)
  want="2000011 2000014
2 5"
  if [ "$got" = "$want" ]; then ok "the x64 variant runs, the arm64 and by 4 variants do not, and a function beside it gives its own value"; else bad "the variant run printed '$got', not '$want'"; fi
  got=$(RIDGUN_CPU=2 timeout 60 ./marks 2>&1)
  want="11 14
2 5"
  if [ "$got" = "$want" ]; then ok "with RIDGUN_CPU=2 the portable definition runs"; else bad "with RIDGUN_CPU=2 the run printed '$got', not '$want'"; fi
  got=$(RIDGUN_CPU=3 timeout 60 ./marks 2>&1)
  want="2000011 2000014
2 5"
  if [ "$got" = "$want" ]; then ok "with RIDGUN_CPU=3 the variant that needs no feature of a level above 3 runs (ASSUMPTIONS A185)"; else bad "with RIDGUN_CPU=3 the run printed '$got', not '$want'"; fi
  each() { exec $under "$tmp/marks" "$1"; }
  if grows "instructions each" 2000000 500000000; then ok "instructions: $grown"; else bad "speed, in instructions: $grown"; fi
  pa=$(peak_kb each 2000000); pc=$(peak_kb each 8000000)
  if [ -n "$pa" ] && [ -n "$pc" ] && [ $((pc - pa)) -lt 2048 ]; then ok "peak $pa KB at 2 000 000 calls and $pc KB at 8 000 000: each group made is freed"; else bad "memory: peak '$pa' KB at 2 000 000 calls and '$pc' KB at 8 000 000 (more than 2 048 KB apart)"; fi
else
  bad "the program of markers does not build: $(cat build.txt)"
fi

if timeout 300 "$ridgunc" build marks.ridgun -o marks-elf --quiet --target x86_64-elf > build-elf.txt 2>&1; then
  got=$(timeout 60 ./marks-elf 2>&1)
  want="11 14
2 5"
  if [ "$got" = "$want" ]; then ok "built by the encoder, the portable definition runs"; else bad "built by the encoder, the run printed '$got', not '$want'"; fi
else
  bad "the program of markers does not build for x86_64-elf: $(cat build-elf.txt)"
fi

if timeout 600 sh "$repo/tests/wasm/build-case.sh" "$ridgunc" marks-wasm marks.ridgun --quiet > build-wasm.txt 2>&1; then
  got=$(timeout 60 ./marks-wasm 2>&1)
  want="11 14
2 5"
  if [ "$got" = "$want" ]; then ok "built for wasm32, the portable definition runs"; else bad "built for wasm32, the run printed '$got', not '$want'"; fi
else
  bad "the program of markers does not build for wasm32: $(cat build-wasm.txt)"
fi

aes=$repo/tests/cases/tensors/arch_aes_block_matches_fips_197.ridgun
if RIDGUN_KEEP_IR="$tmp/aes.ll" timeout 300 "$ridgunc" build "$aes" -o aes --quiet > build-aes.txt 2>&1; then
  if grep -q '= call <2 x i64> @llvm.x86.aesni.aesenc(<2 x i64> %' aes.ll && [ "$(grep -c '^declare <2 x i64> @llvm.x86.aesni.aesenc(' aes.ll)" = 1 ] && ! grep -q 'rg_cpu_aes' aes.ll && grep -q '"target-features"="+aes"' aes.ll && grep -q '\.portable' aes.ll && grep -q '@rg_cpu_word' aes.ll; then
    ok "cpu aesenc reaches LLVM as its intrinsic on vectors, declared once, no entry for it, the variant told +aes, the portable definition under its own symbol, the choice by the words of features"
  else
    bad "the IR of the AES case lacks the intrinsic, the feature, the portable symbol or the choice"
  fi
else
  bad "the AES case does not build: $(cat build-aes.txt)"
fi

cat > "$tmp/short.ridgun" <<'EOF'
arch :: mix Tensor[U32 * 2] Tensor[U32 * 2] => Tensor[U32 * 2]
        mix a b =  a_i xor b_i
        mix a b on x64 =  cpu sha256msg1 a b

fn :: main => ()
      main =  echo (mix (group u32 [1, 2]) (group u32 [3, 4]))
EOF
if timeout 300 "$ridgunc" build short.ridgun -o short --quiet > build-short.txt 2>&1; then
  bad "an instruction given groups of 8 bytes builds"
else
  if grep -q "processor operation 'mix': operand 1 of 'sha256msg1' is a group of 16 bytes (4 lanes of 32 bits), as its result" build-short.txt && grep -q "variant 1 of the function 'mix'" build-short.txt; then
    ok "an operand of an instruction of another size is said, held by its variant"
  else
    bad "the build of groups of 8 bytes said: $(cat build-short.txt)"
  fi
fi

cd "$repo" || exit 1
[ "$failed" -eq 0 ] && echo "the variant of an arch function is chosen by the features of the processor"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
