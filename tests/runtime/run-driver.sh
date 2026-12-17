#!/bin/sh
# @tests TS-COMP-004
# aspect: result, errors, context, targets, speed, memory, neighbours
# The driver (src/main/ridgun/lib/driver, 08 step 0): it runs the stages, writes what they give,
# runs the outside tools and keeps the cache of executables.
#   result:     the unit checks of driver/ (src/test/ridgun/test driver.ridgun) pass, and a program
#               built through the driver prints what it must;
#   targets:    both on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf), and on each
#               two builds of one program, by two processes, are the same bytes (STONE law 5; up to
#               1.1.68.52 the LLVM build had the name of its file of IR, with the number of the
#               process, in the program: FINDINGS E75);
#   errors:     an unknown target and a program without `main` stop the build with their message;
#   context:    RIDGUN_KEEP_IR keeps the IR as one file; RIDGUN_RUNTIME=old builds on the old blob;
#               a library bundle (`build --lib`) is written by the driver;
#   speed:      the second build of a program that did not change is a copy from the cache: under
#               half the time of the first; the IR the LLVM back end writes for a program of n
#               functions of one name (`ir` mode of the unit checks) grows by the same text for each
#               n more, and its instructions grow as n (tests/runtime/growth.sh: at n, 2n and 4n);
#   memory:     the build of the unit checks stays under 1.25 GB of peak resident memory (857 MB on 2026-12-13: it imports the LLVM back end);
#               the peak of the `ir` mode grows as n;
#   neighbours: a copy from the cache is the same file as the build it copies.
# Run from the repository root:  sh tests/runtime/run-driver.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/driver.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    driver: $1"; }
bad() { echo "FAIL  driver: $1"; failed=1; }
src="$repo/src/test/ridgun/test driver.ridgun"
ms() { echo $(( $(date +%s%N) / 1000000 )); }

# ── result, targets ───────────────────────────────────────────
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test driver" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done
cd "$tmp" || exit 1
printf 'fn :: twice Int => Int\n      twice n =  n * 2\n\nfn :: main => ()\n      main =  echo (twice 21)\n' > hello.ridgun
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build hello.ridgun -o "h-$target" --quiet --target "$target" > "h-$target.log" 2>&1
  out=$(timeout 30 "./h-$target" 2>&1)
  if [ "$out" = "42" ]; then ok "a program built through the driver prints 42 ($target)"; else bad "a program ($target): $(head -c 300 "h-$target.log") $out"; fi
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build hello.ridgun -o "h2-$target" --quiet --target "$target" > "h2-$target.log" 2>&1
  if [ -s "h-$target" ] && cmp -s "h-$target" "h2-$target"; then ok "two builds of one program are the same bytes ($target)"; else bad "two builds of one program ($target): $(cmp "h-$target" "h2-$target" 2>&1 | head -c 200)"; fi
done

# ── errors ────────────────────────────────────────────────────
RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build hello.ridgun -o nowhere --target nowhere > nowhere.log 2>&1; rc=$?
if [ "$rc" -ne 0 ] && grep -q "unknown target 'nowhere'" nowhere.log && [ ! -e nowhere ]; then ok "an unknown target stops the build and is named"; else bad "unknown target: rc $rc, $(head -c 300 nowhere.log)"; fi
printf 'fn :: twice Int => Int\n      twice n =  n * 2\n' > nomain.ridgun
RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build nomain.ridgun -o nomain > nomain.log 2>&1; rc=$?
if [ "$rc" -ne 0 ] && grep -q "the program has no \`main\`" nomain.log && [ ! -e nomain ]; then ok "a program without main stops the build"; else bad "no main: rc $rc, $(head -c 300 nomain.log)"; fi

# ── context ───────────────────────────────────────────────────
RIDGUN_NO_CACHE=1 RIDGUN_KEEP_IR="$tmp/kept.ll" timeout 300 "$ridgunc" build hello.ridgun -o kept --quiet > kept.log 2>&1
if grep -q '^define ' kept.ll 2> /dev/null && [ "$(timeout 30 ./kept 2>&1)" = "42" ]; then ok "RIDGUN_KEEP_IR keeps the IR of the build"; else bad "RIDGUN_KEEP_IR: $(head -c 300 kept.log)"; fi
RIDGUN_NO_CACHE=1 RIDGUN_RUNTIME=old timeout 300 "$ridgunc" build hello.ridgun -o old --quiet --target x86_64-elf > old.log 2>&1
if [ "$(timeout 30 ./old 2>&1)" = "42" ] && ! cmp -s old h-x86_64-elf; then ok "RIDGUN_RUNTIME=old builds on the old runtime, another file"; else bad "RIDGUN_RUNTIME=old: $(head -c 300 old.log)"; fi
RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build --lib hello.ridgun -o hello.ridgunlib --quiet > lib.log 2>&1
if [ "$(head -1 hello.ridgunlib 2> /dev/null)" = "-- RIDGUNLIB2" ]; then ok "a library bundle is written"; else bad "build --lib: $(head -c 300 lib.log)"; fi

# ── speed, neighbours: the cache ──────────────────────────────
mkdir -p xdg
t0=$(ms); XDG_CACHE_HOME="$tmp/xdg" timeout 300 "$ridgunc" build hello.ridgun -o first --quiet > first.log 2>&1; t1=$(ms)
XDG_CACHE_HOME="$tmp/xdg" timeout 300 "$ridgunc" build hello.ridgun -o second --quiet > second.log 2>&1; t2=$(ms)
kept=$(find xdg -type f | wc -l)
if [ "$kept" -eq 1 ] && cmp -s first second; then ok "the second build is the file the first kept"; else bad "cache: $kept files kept, $(cmp first second 2>&1 | head -c 200)"; fi
if [ $((t2 - t1)) -lt $(( (t1 - t0) / 2 )) ]; then ok "a copy from the cache takes $((t2 - t1)) ms, the build $((t1 - t0)) ms"; else bad "a copy from the cache takes $((t2 - t1)) ms, not under half of the $((t1 - t0)) ms of the build"; fi

# ── memory ────────────────────────────────────────────────────
RIDGUN_NO_CACHE=1 "$ridgunc" build "$src" -o mem --quiet > mem.log 2>&1 &
pid=$!
top=0
while kill -0 "$pid" 2> /dev/null; do
  v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
  case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
  sleep 0.02
done
wait "$pid"
if [ "$top" -gt 0 ] && [ "$top" -le 1310720 ]; then ok "the build of the unit checks peaks at $top KB (at most 1310720)"; else bad "the build of the unit checks peaks at $top KB (at most 1310720)"; fi

# ── speed, memory: the IR of n functions of one name ──────────
# Up to 1.1.68.135 the k-th function of a name tried k numbers before a free one: n functions of
# one name cost n times n (8 000 took 14 s). The text for 2 000 functions more is the same at each
# step (the numbers of the functions have as many digits from 1 000 to 9 999).
t=$tmp/t-x86_64-elf
if [ -x "$t" ]; then
  a=$(timeout 120 "$t" ir 2000 2>&1); b=$(timeout 120 "$t" ir 4000 2>&1); c=$(timeout 120 "$t" ir 6000 2>&1)
  case "$a$b$c" in *[!0-9]*|'') bad "the IR of 2 000, 4 000 and 6 000 functions gave '$a', '$b' and '$c'" ;;
    *) if [ $((b - a)) -eq $((c - b)) ] && [ $((b - a)) -gt 0 ]; then ok "the IR of 2 000, 4 000 and 6 000 functions of one name grows by the same text: $a, $b and $c"; else bad "the IR of 2 000, 4 000 and 6 000 functions: $a, $b and $c"; fi ;;
  esac
  . "$repo/tests/runtime/growth.sh"
  each() { exec $under "$t" ir "$1"; }
  if grows "instructions each" 2000 50000000; then ok "the IR of n functions of one name, instructions: $grown"; else bad "speed of the IR of n functions of one name, in instructions: $grown"; fi
  if grows "peak_kb each" 4000 4096 4; then ok "the IR of n functions of one name, peak in KB: $grown"; else bad "memory of the IR of n functions of one name, in KB: $grown"; fi
fi

[ "$failed" -eq 0 ] && echo "ok    the driver holds"
exit $failed
