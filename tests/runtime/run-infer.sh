#!/bin/sh
# @tests TS-COMP-042
# aspect: targets, memory, context
# The module `infer` (ADR-0029 step 1) beside its unit checks (src/test/ridgun/test infer.ridgun):
#   - targets: the unit checks pass when built for LLVM and for the pure x86-64 encoder;
#   - memory: their run, with a chain of 2 001 unknowns made one, stays under 64 MB of peak resident
#     memory (6.5 MB on 2026-12-08, 1.1.23);
#   - context: `infer` is an ordinary module: its names reach a program only through `import infer`
#     (a program that calls `empty solution` without the import does not build).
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

[ "$failed" -eq 0 ] && echo "the module infer holds"
exit $failed
