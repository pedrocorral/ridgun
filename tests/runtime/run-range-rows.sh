#!/bin/sh
# @tests TS-COMP-079
# aspect: result, memory, context, targets
# What the rows of the registry say of a range of items, asked of the functions of the runtime themselves (range-rows.ll): on
# Linux x86-64 ROUNDS times (default 5), since a race that shows once in a few runs is found by repetition; and in the runtime of
# wasm32, where one thread runs, so the parts that ask for two are said not to be asked.
# Run from the repository root: sh tests/runtime/run-range-rows.sh [rounds]
set -eu
rounds=${1:-5}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ulimit -v 6000000
rt=src/main/runtime
sh "$rt/build-linux.sh" x86_64 "$tmp/rt.o" >/dev/null
cat tests/runtime/told.ll tests/runtime/range-rows.ll > "$tmp/rows.ll"
llc -O2 -filetype=obj "$tmp/rows.ll" -o "$tmp/rows.o"
ld -T tests/runtime/program.lds "$tmp/rows.o" "$tmp/rt.o" -o "$tmp/rows"
i=1
while [ "$i" -le "$rounds" ]; do
  out=$(timeout 120 "$tmp/rows" 2>&1) || { echo "round $i failed:"; echo "$out"; exit 1; }
  i=$((i + 1))
done
echo "$out"
echo "$rounds rounds passed on x86_64-linux"
# The compiler writes the place of the program in the table and where the heap starts; here the program does, before the runtime
# starts (a constructor, which wasm-ld calls at each way in).
cat > "$tmp/begin.ll" <<'LL'
@rg_wasm_main_code = external global i64, align 8
declare i64 @rg_program_main()
declare i64 @rg_wasm_run()
; The name the compiler gives the entry of a module, which the host of the tests calls.
define i64 @ridgun_main() {
  %r = call i64 @rg_wasm_run()
  ret i64 %r
}
@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @place, ptr null }]
define internal void @place() {
  store volatile i64 ptrtoint (ptr @rg_program_main to i64), ptr @rg_wasm_main_code, align 8
  ret void
}
LL
# The code of a function value takes its operands as every function of wasm32 does: that target has no convention of tail calls of its own.
sed -i 's/^define tailcc /define /' "$tmp/rows.ll"
llvm-link "$rt"/core/*.ll "$rt"/pal/wasm32.ll "$tmp/rows.ll" "$tmp/begin.ll" -o "$tmp/all.bc" 2>/dev/null
opt -O2 -mtriple=wasm32-unknown-unknown "$tmp/all.bc" -o "$tmp/all.opt.bc"
llc -O2 -mtriple=wasm32-unknown-unknown -mattr=+tail-call -filetype=obj "$tmp/all.opt.bc" -o "$tmp/all.o"
wasm-ld --no-entry --stack-first -z stack-size=8388608 --export=_start --export=ridgun_main --export-table --growable-table "$tmp/all.o" -o "$tmp/rows.wasm"
sh tests/wasm/host-build.sh "$tmp/rows.wasm" "$tmp/rows.wasm.x"
out=$(timeout 120 "$tmp/rows.wasm.x" 2>&1) || { echo "failed on wasm32:"; echo "$out"; exit 1; }
echo "$out"
case $out in *"all passed"*) echo "passed on wasm32" ;; *) echo "wasm32 did not come to its end"; exit 1 ;; esac
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
