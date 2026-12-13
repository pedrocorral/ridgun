#!/bin/sh
# @tests TS-COMP-031
# aspect: result, context, targets, neighbours, speed, memory
# The fused loops have one file in the folder of each phase (ADR-0045, 02; from 1.1.68.26, before in
# lib/middle/opt/fuse/, which made front/ import middle/): front/read/fusetext (the text of a fused
# loop), the reading of fused forms at the end of front/read/rtree/parser, front/meaning/fusing,
# front/check/fusecheck, middle/lower/fuselower. This checks the part is whole and fused programs run:
#   - context: every function whose name starts with `fuse` is defined in those five files and nowhere
#     else of the compiler; each of the four own files is its own module; middle/opt/fuse/ is gone;
#   - neighbours: each file imports the modules of the compiler whose names it uses (ADR-0027 step 2):
#     `fusecheck` imports `typecheck`, `fuselower` imports `compiler`, the parser imports `fusetext`;
#   - result: `ridgunc struct ... --part fuse` on the compiler finds the part, with an interface
#     of at most one function in ten (the bound of ADR-0026);
#   - targets: fused cases print their expected output on LLVM and on the pure x86-64 encoder;
#   - neighbours: a processor operation (`arch ::`) that reads fused code (`cpu fuse`, which
#     stays in compiler.ridgun) gives the cipher text of FIPS 197;
#   - speed and memory: the build of the largest fused case within 5 s and 300 MB of peak
#     resident memory, about ten times what 1.1.18 took on 2026-12-07 (427 ms, 29 MB).
# Run from the repository root:  sh tests/runtime/run-fuse-module.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/fuse-module.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    fuse module: $1"; }
bad() { echo "FAIL  fuse module: $1"; failed=1; }
lib=$repo/src/main/ridgun/lib
cd "$tmp" || exit 1

# ── context ─────────────────────────────────────────────────
homes="front/read/fusetext front/read/rtree/parser front/meaning/fusing front/check/fusecheck middle/lower/fuselower"
files=""; for h in $homes; do files="$files $lib/$h.ridgun"; done
outside=$(grep -rlE --include='*.ridgun' '^(fn|op|arch|idem) :: fuse( |$)' "$lib" "$repo"/src/main/ridgun/ridgunc/main.ridgun 2> /dev/null | while read -r f; do case " $files " in *" $f "*) ;; *) echo "$f" ;; esac; done)
inside=$(cat $files | grep -cE '^(fn|op|arch|idem) :: fuse( |$)')
if [ -z "$outside" ] && [ "$inside" -gt 0 ]; then ok "the $inside functions named fuse are all in the files of the phases"; else bad "functions named fuse outside the files of the phases: $outside (inside: $inside)"; fi
missing=""
for h in fusetext:front/read/fusetext fusing:front/meaning/fusing fusecheck:front/check/fusecheck fuselower:middle/lower/fuselower; do
  grep -qx "module :: ${h%%:*}" "$lib/${h#*:}.ridgun" || missing="$missing ${h#*:}"
done
[ -e "$lib/middle/opt/fuse" ] && missing="$missing middle/opt/fuse-still-there"
if [ -z "$missing" ]; then ok "each phase has its file and module, and middle/opt/fuse/ is gone"; else bad "the files:$missing"; fi

# ── neighbours: the imports of each file ────────────────────
if grep -qx 'import front.check.typecheck' "$lib/front/check/fusecheck.ridgun" && grep -qx 'import middle.lower.compiler' "$lib/middle/lower/fuselower.ridgun" && grep -qx 'import front.read.fusetext' "$lib/front/read/rtree/parser.ridgun"; then ok "fusecheck imports typecheck, fuselower imports compiler, the parser imports fusetext"; else bad "the imports: $(grep -h '^import' $files | sort -u | tr '\n' ' ')"; fi

# ── result: the part is whole and its interface small ───────
timeout 120 "$ridgunc" struct "$repo/src/main/ridgun/ridgunc/main.ridgun" --part fuse > part.out 2>&1
n=$(sed -n 's/^part fuse: \([0-9]*\) functions.*/\1/p' part.out)
i=$(sed -n 's/^interface: \([0-9]*\) functions.*/\1/p' part.out)
if [ -n "$n" ] && [ -n "$i" ] && [ "$n" -gt 0 ] && [ $((i * 10)) -le "$n" ]; then ok "the part has $n functions and an interface of $i (at most one in ten)"; else bad "the part: $(head -c 300 part.out)"; fi

# ── targets and neighbours: fused cases print what they expect ──
expected() { sed -n '/^-- expect-output:/,/^[^-]/p' "$1" | sed -n 's/^--   //p'; }
for c in fused_elementwise_expressions fused_statements_share_one_loop fused_step_repeated_by_its_own_call elementwise_selection_by_index elementwise_write_by_index arch_aes_block_matches_fips_197; do
  src=$repo/tests/cases/tensors/$c.ridgun
  expected "$src" > "$c.expected"
  for target in x86_64-linux x86_64-elf; do
    RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$src" -o "$c-$target" --target "$target" --quiet > "$c-$target.log" 2>&1
    if [ -x "$c-$target" ] && timeout 60 "./$c-$target" > "$c-$target.out" 2>&1 && cmp -s "$c.expected" "$c-$target.out"; then ok "$c ($target)"; else bad "$c ($target): $(head -c 300 "$c-$target.log") $(diff "$c.expected" "$c-$target.out" 2> /dev/null | head -5)"; fi
  done
done

# ── speed and memory: the largest fused case ────────────────
src=$repo/tests/cases/tensors/fused_loop_with_many_tensors_of_two_types.ridgun
start=$(date +%s%N)
RIDGUN_NO_CACHE=1 "$ridgunc" build "$src" -o big --quiet > big.log 2>&1 &
pid=$!
top=0
while kill -0 "$pid" 2> /dev/null; do
  v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
  case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
  sleep 0.05
done
wait "$pid"; rc=$?
ms=$(( ($(date +%s%N) - start) / 1000000 ))
if [ "$rc" -eq 0 ] && [ "$ms" -le 5000 ]; then ok "the largest fused case builds in $ms ms (at most 5000)"; else bad "the largest fused case: status $rc, $ms ms, $(head -c 200 big.log)"; fi
if [ "$top" -gt 0 ] && [ "$top" -le 307200 ]; then ok "with $top KB of peak memory (at most 307200)"; else bad "peak memory $top KB (at most 307200)"; fi

[ "$failed" -eq 0 ] && echo "the module fuse holds"
exit $failed
