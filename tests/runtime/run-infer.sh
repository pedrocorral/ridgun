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
#   - speed: the check of a program with n functions, each with alternatives inside a lambda, grows
#     about linearly: 1600 functions take less than 3 times the check of 800 (the walk is once per
#     function and once per lifted function; measured 2026-12-08: 128 and 245 ms with 1.1.24,
#     393 and 1 435 ms with 1.1.23, whose ordering of the lifted functions was quadratic);
#   - memory: the build of the 1600 stays under 1 GB of peak resident memory.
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

# ── targets ─────────────────────────────────────────────────
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --strict --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test infer" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

# ── memory ──────────────────────────────────────────────────
if [ -x "$tmp/t-x86_64-linux" ]; then
  "$tmp/t-x86_64-linux" > /dev/null 2>&1 &
  pid=$!
  top=0
  while kill -0 "$pid" 2> /dev/null; do
    v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
    case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    sleep 0.002
  done
  wait "$pid"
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
check_ms() {
  mkdir -p "$tmp/n$1"
  gen "$1" > "$tmp/n$1/main.ridgun"
  (cd "$tmp/n$1" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o p --quiet --timings 2>&1 | grep 'typecheck' | grep -o '[0-9]* ms' | grep -o '[0-9]*')
}
t4=$(check_ms 800); t8=$(check_ms 1600)
case "$t4$t8" in ''|*[!0-9]*) bad "no time of the check (800: $t4, 1600: $t8)" ;;
  *) if [ "$t8" -lt $((3 * t4 + 30)) ]; then ok "the check of 1600 functions with lifted alternatives: $t8 ms, of 800: $t4 ms"; else bad "the check grows faster than linear: 800 $t4 ms, 1600 $t8 ms"; fi ;;
esac
(cd "$tmp/n1600" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o p2 --quiet > /dev/null 2>&1) &
pid=$!
top=0
while kill -0 "$pid" 2> /dev/null; do
  for p in $pid $(pgrep -P "$pid" 2> /dev/null); do
    v=$(awk '/VmHWM/{print $2}' "/proc/$p/status" 2> /dev/null)
    case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
  done
  sleep 0.02
done
wait "$pid"
if [ "$top" -gt 0 ] && [ "$top" -le 1048576 ]; then ok "the build of 1600 functions with lifted alternatives: peak $top KB (at most 1048576)"; else bad "the build of 1600: peak $top KB (at most 1048576)"; fi
out=$(timeout 30 "$tmp/n1600/p2" 2>&1)
[ "$out" = "[z, n0]" ] && ok "the 1600 run" || bad "the 1600 printed: $out"

[ "$failed" -eq 0 ] && echo "the module infer holds"
exit $failed
