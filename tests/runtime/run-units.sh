#!/bin/sh
# @tests TS-COMP-005
# @tests TS-COMP-013
# @tests TS-COMP-030
# @tests TS-COMP-031
# @tests TS-VM-001
# aspect: result, targets
# The unit tests of src/test/ridgun whose checks are the whole test and that no other group runs
# (FINDINGS E208): each is built and run, and gives its last line with status 0. The table below
# is the only list: a file, then the line it ends with.
#   result:   test basics (functions, patterns, recursion of the test library), test names (the
#             map from a name to a value), test operator matrix (each operator on each type, on
#             both back ends), test strings (the builtins of texts), test wasm (the writer of a
#             WebAssembly module, from its bytes), test wasm backend (programs built for wasm32,
#             validated and run through wasm2c, and the builtins the target refuses), test list
#             rebuild (a clause that puts back the list it took apart gives the matched list, and
#             one that builds another list, or binds a name of the pattern again, keeps `::`),
#             test lib and plugins (library bundles built and imported, and the commands of
#             `stable`: new projects, dependencies, format, check, test, tasks and plugins), test
#             parallel and tensors (parallel maps, agents and channels, tensors of rows and
#             columns, regions; two agents that wait on pipes overlap), test core language
#             (types, operators of several words, variadic parameters, agents and sinks, the drops
#             of lists a branch chooses, and the compiler under test checking the file itself),
#             test cross platform targets (Mach-O and PE headers, the triples of LLVM, immediates
#             and sizes of ARM64, the slots of its runtime, a build for arm64-windows and one for
#             x86_64-windows);
#   targets:  each built for LLVM (x86_64-linux) and for the x86-64 encoder (x86_64-elf).
# Each runs from the root of the repository (test wasm backend runs tests/wasm/run-wasm.sh and
# writes under target/, which git ignores) with RIDGUNC naming the compiler under test, which test
# operator matrix builds its rows with; test lib and plugins also runs the `stable` STABLE names
# (bin/stable when it is not set), and writes under target/test_lib_work.
# A failed check of the test library stops the program with a status that is not 0: the status
# and the last line together say that every check ran and held.
# Run from the repository root:  sh tests/runtime/run-units.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/units.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    units: $1"; }
bad() { echo "FAIL  units: $1"; failed=1; }

cat > "$tmp/table.txt" << 'TABLE'
test basics	=== All basic tests passed ===
test names	[PASS] test names
test operator matrix	=== operator matrix: 373 rows hold on both backends ===
test strings	=== All string tests passed ===
test list rebuild	[PASS] test list rebuild
test lib and plugins	=== All library compilation, stable plugin & PAL timeout tests passed ===
test parallel and tensors	=== All parallel & tensor tests passed ===
test core language	=== All core language tests passed ===
test cross platform targets	=== All Cross-Platform Target Codegen Tests Passed! ===
test wasm	test wasm: done
test wasm backend	test wasm backend: done
TABLE

while IFS='	' read -r unit last; do
  for target in x86_64-linux x86_64-elf; do
    k=$(echo "$unit-$target" | tr ' ' '_')
    RIDGUN_NO_CACHE=1 timeout 900 "$ridgunc" build "src/test/ridgun/$unit.ridgun" -o "$tmp/$k" --quiet --target "$target" > "$tmp/$k.log" 2>&1
    if [ ! -x "$tmp/$k" ]; then bad "$unit ($target) does not build: $(head -c 300 "$tmp/$k.log")"; continue; fi
    out=$(RIDGUNC=$ridgunc timeout 600 "$tmp/$k" 2>&1); rc=$?
    end=$(printf '%s\n' "$out" | tail -1)
    if [ "$rc" -eq 0 ] && [ "$end" = "$last" ]; then ok "$unit ($target): $last"; else bad "$unit ($target): status $rc, last line '$end', not '$last': $(printf '%s\n' "$out" | grep -v '^ *\[ok\]' | tail -5 | tr '\n' ' ' | head -c 400)"; fi
  done
done < "$tmp/table.txt"

[ "$failed" -eq 0 ] && echo "ok    the units no other group runs hold"
exit $failed
