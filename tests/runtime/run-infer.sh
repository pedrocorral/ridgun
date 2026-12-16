#!/bin/sh
# @tests TS-COMP-042
# aspect: targets, memory, context, speed
# The module `infer` (ADR-0029 step 1) beside its unit checks (src/test/ridgun/test infer.ridgun):
#   - targets: the unit checks pass when built for LLVM and for the pure x86-64 encoder;
#   - memory: their run, with a chain of 2 001 unknowns made one, stays under 64 MB of peak resident
#     memory (6.5 MB on 2026-12-08, 1.1.23);
#   - context: `infer` is an ordinary module: its names reach a program only through `import infer`
#     (a program that calls `empty solution` without the import does not build).
# The walk of bodies (ADR-0029 step 2, 1.1.24):
#   - targets: a program whose alternatives and lambdas take their types from the walk prints the same
#     on LLVM and on the pure x86-64 encoder;
#   - speed: `ridgunc check` of a program with n functions, each with alternatives inside a lambda,
#     grows as n or n log n from n = 400 (tests/runtime/growth.sh: the instructions at n, 2n and 4n,
#     the second step under 2.4 times the first): the walk is once per function and once per lifted
#     function (1.1.23 ordered the lifted functions by a walk of the square: 393 and 1 435 ms for 800
#     and 1600, 128 and 245 ms with 1.1.24);
#   - memory: the peak resident memory of the same check, by the same rule from n = 800; the compiler
#     stays under 1 GB of peak resident memory in the build of 1600 (its own peak, --timings).
# The scopes of the checker (ADR-0018 note of 1.1.50, FINDINGS A144):
#   - speed: n declared types named by one function: `ridgunc check` grows as n or n log n from
#     n = 400, by the same rule;
#   - memory: the peak of the same check, by the same rule from n = 800; the compiler stays under 1 GB
#     of peak resident memory in the build of the 1600 types (its own peak); it prints its sum.
# Run from the repository root:  sh tests/runtime/run-infer.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/infer.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    infer: $1"; }
bad() { echo "FAIL  infer: $1"; failed=1; }
src="$repo/src/test/ridgun/test infer.ridgun"
. "$repo/tests/runtime/growth.sh"

# ── targets ─────────────────────────────────────────────────
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --strict --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test infer" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

# ── memory ──────────────────────────────────────────────────
# The run of the unit checks, under the counter that `under` names (growth.sh).
unit_run() { exec $under "$tmp/t-x86_64-linux"; }
if [ -x "$tmp/t-x86_64-linux" ]; then
  top=$(peak_kb unit_run 0)
  case $top in ''|*[!0-9]*) top=0 ;; esac
  if [ "$top" -gt 0 ] && [ "$top" -le 65536 ]; then ok "peak memory $top KB (at most 65536)"; else bad "peak memory $top KB (at most 65536)"; fi
else
  bad "no build to measure"
fi

# ── context ─────────────────────────────────────────────────
mkdir -p "$tmp/ctx"
printf 'fn :: main => ()\n      main =  echo (solution errors empty solution)\n' > "$tmp/ctx/main.ridgun"
(cd "$tmp/ctx" && timeout 120 "$ridgunc" build main.ridgun -o p --quiet > build.log 2>&1)
if [ ! -x "$tmp/ctx/p" ] && grep -q "undefined function 'solution'" "$tmp/ctx/build.log"; then ok "without import infer its names are not seen"; else bad "a program without the import: $(head -c 300 "$tmp/ctx/build.log")"; fi


# ── the walk: targets ───────────────────────────────────────
mkdir -p "$tmp/walk"
printf 'fn :: label (Int => String) Int => String\n      label f n =  f n\n\nfn :: describe (Maybe Int) => String\n      describe m =  m ->\n        | Some n  => label (| 0 => "zero" | k => "many") n\n        | Nothing => "none"\n\nfn :: main => ()\n      main =  echo (describe (Some 0)) (describe (Some 5)) (describe Nothing) ([1, 2] map (x => x -> | 1 => "a" | otherwise => "b"))\n' > "$tmp/walk/main.ridgun"
for target in x86_64-linux x86_64-elf; do
  (cd "$tmp/walk" && RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build main.ridgun -o "p-$target" --quiet --target "$target" > "b-$target.log" 2>&1)
  out=$(timeout 30 "$tmp/walk/p-$target" 2>&1)
  if [ "$out" = "zero many none [a, b]" ]; then ok "the walk gives the types of alternatives and lambdas ($target)"; else bad "the walk ($target): $(head -c 300 "$tmp/walk/b-$target.log") $out"; fi
done

# ── the walk: speed and memory ──────────────────────────────
# n functions, each with alternatives inside a lambda given to map.
gen() {
  i=0
  while [ "$i" -lt "$1" ]; do
    printf 'fn :: f%d [Int] => [String]\n      f%d xs =  xs map (x => x -> | 0 => "z" | k => "n%d")\n\n' "$i" "$i" "$i"
    i=$((i + 1))
  done
  printf 'fn :: main => ()\n      main =  echo (f0 [0, 1])\n'
}
# The check of n of them, under the counter that `under` names (growth.sh).
walk_each() { [ -d "$tmp/n$1" ] || { mkdir -p "$tmp/n$1" && gen "$1" > "$tmp/n$1/main.ridgun"; }; cd "$tmp/n$1" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check main.ridgun; }
# The build of the 1600, under the counter of memory.
walk_build() { cd "$tmp/n1600" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" build main.ridgun -o p2 --quiet; }
if grows "instructions walk_each" 400 500000000; then ok "the check of functions with lifted alternatives, instructions: $grown"; else bad "the check of functions with lifted alternatives, instructions: $grown"; fi
if grows "peak_kb walk_each" 800 4096 4; then ok "the check of functions with lifted alternatives, peak in KB: $grown"; else bad "the check of functions with lifted alternatives, peak in KB: $grown"; fi
top=$(self_kb walk_build 1600)
case $top in ''|*[!0-9]*) top=0 ;; esac
if [ "$top" -gt 0 ] && [ "$top" -le 1048576 ]; then ok "the build of 1600 functions with lifted alternatives: peak $top KB (at most 1048576)"; else bad "the build of 1600: peak $top KB (at most 1048576)"; fi
out=$(timeout 30 "$tmp/n1600/p2" 2>&1)
[ "$out" = "[z, n0]" ] && ok "the 1600 run" || bad "the 1600 printed: $out"

# ── the scopes of the checker: speed and memory (ADR-0018 note of 1.1.50, FINDINGS A144) ──
# n declared types, each matched by one function, and one function that names them all: the
# signatures of the names a function uses and its locals are maps by name, so the check grows about
# linearly. Up to 1.1.49 they were lists that each lookup walked (2026-12-12: 800 types 363 ms,
# 1600 types 1 416 ms; with 1.1.50, 130 and 283 ms).
gen_types() {
  i=1
  while [ "$i" -le "$1" ]; do
    printf 'type T%d = A%d Int | B%d\n\nfn :: f%d T%d => Int\n      f%d (A%d x) =  x + %d\n      f%d B%d =  0\n\n' "$i" "$i" "$i" "$i" "$i" "$i" "$i" "$i" "$i" "$i"
    i=$((i + 1))
  done
  printf 'fn :: total => Int\n      total =  0'
  i=1
  while [ "$i" -le "$1" ]; do printf ' + (f%d (A%d 1))' "$i" "$i"; i=$((i + 1)); done
  printf '\n\nfn :: main => ()\n      main =  echo total\n'
}
types_each() { [ -d "$tmp/types$1" ] || { mkdir -p "$tmp/types$1" && gen_types "$1" > "$tmp/types$1/main.ridgun"; }; cd "$tmp/types$1" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check main.ridgun; }
types_build() { cd "$tmp/types1600" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" build main.ridgun -o p --quiet; }
if grows "instructions types_each" 400 500000000; then ok "the check of declared types named by one function, instructions: $grown"; else bad "the check of declared types named by one function, instructions: $grown"; fi
if grows "peak_kb types_each" 800 4096 4; then ok "the check of declared types named by one function, peak in KB: $grown"; else bad "the check of declared types named by one function, peak in KB: $grown"; fi
top=$(self_kb types_build 1600)
case $top in ''|*[!0-9]*) top=0 ;; esac
if [ "$top" -gt 0 ] && [ "$top" -le 1048576 ]; then ok "the build of 1600 declared types: peak $top KB (at most 1048576)"; else bad "the build of 1600 declared types: peak $top KB (at most 1048576)"; fi
out=$(timeout 30 "$tmp/types1600/p" 2>&1)
[ "$out" = "1282400" ] && ok "the program of 1600 declared types prints 1282400" || bad "the program of 1600 declared types printed: $out"

[ "$failed" -eq 0 ] && echo "the module infer holds"
exit $failed
