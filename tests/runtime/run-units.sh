#!/bin/sh
# @tests TS-COMP-005
# @tests TS-COMP-013
# @tests TS-COMP-030
# @tests TS-COMP-031
# @tests TS-COMP-047
# @tests TS-VM-001
# aspect: result, targets
# The unit tests of src/test/ridgun whose checks are the whole test and that no other group runs
# (FINDINGS E208): each is built and run, and gives its last line with status 0. The table below
# is the only list: a file, then the line it ends with.
#   result:   test basics (functions, patterns, recursion of the test library), test names (the
#             map from a name to a value), test operator matrix (each operator on each type, on
#             both back ends), test strings (the builtins of texts), test llvm codegen (the text of
#             LLVM IR each statement of L gives), test encoder (the bytes of x86-64 instructions,
#             labels, the link of objects and the ELF file), test homes (the register or the word of the
#             frame each slot takes, what breaks one, and the moves done at once), test settled (what the
#             words of a function are worth: statements of L in, statements out), test statements (the table stage 8 settles a
#             function by, read anew after each step), test wasm (the writer of a WebAssembly
#             module, from its bytes), test wasm backend (programs built for wasm32, validated and
#             run through wasm2c, and the builtins the target refuses), test lib and plugins
#             (library bundles built and imported, and the commands of `stable`: new projects,
#             dependencies, format, check, test, tasks and plugins), test parallel and tensors
#             (parallel maps, agents and their replies, tensors of rows and columns, regions; two agents
#             that wait on pipes overlap), test core language (types, operators of several words,
#             variadic parameters, agents and sinks, the drops of lists a branch chooses, and the
#             compiler under test checking the file itself), test prelude (every function of the
#             prelude read, typed and checked: a build reads only those its program reaches),
#             test checked leaves (the leaves of stages 5 and 6, each on a
#             node, a constraint or a function of a small program),
#             test laid leaves (the leaves of stage 9, each from a
#             statement of M to the words of L),
#             test laid steps (the steps of stage 9 that its joins call,
#             each from a right-hand side of M to the words of L),
#             test linked (the numbers of the names of an object, what layout
#             reads of a constructor, what a program starts from),
#             test lowered leaves (the leaves of stage 7, each from a
#             node of T to a body of M),
#             test lowered steps (the steps of stage 7 that its joins
#             call, each on a node of a small program),
#             test placed lines (the place of each `||` line, what is said
#             of one with more than one moment, the depth of a call),
#             test matching (the decision tree of a choice, run on values beside the
#             rows it is made of),
#             test ordered (the order of places, labels, atoms and heads),
#             test key sets (the set in which what two sets share is met once),
#             test backward walk (what is read after each point of a body);
#   targets:  each built for LLVM (x86_64-linux) and for the x86-64 encoder (x86_64-elf).
# Each runs from the root of the repository (test wasm backend runs tests/wasm/run-wasm.sh and
# writes under target/, which git ignores) with RIDGUNC naming the compiler under test, which test
# operator matrix builds its rows with; test lib and plugins also runs the `stable` STABLE names
# (bin/stable when it is not set), and writes under target/test_lib_work; test strings writes a
# file into target/, which this script makes first, as a fresh checkout has none.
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
test llvm codegen	[PASS] test llvm codegen
test encoder	[PASS] test encoder
test lib and plugins	=== All library compilation, stable plugin & PAL timeout tests passed ===
test parallel and tensors	=== All parallel & tensor tests passed ===
test core language	=== All core language tests passed ===
test wasm	test wasm: done
test wasm backend	test wasm backend: done
test types and checks	[PASS] test types and checks
test lowering	[PASS] test lowering
test optimiser	[PASS] test optimiser
test laid words	[PASS] test laid words
test homes	[PASS] test homes
test settled	[PASS] test settled
test statements	[PASS] test statements
test prelude	[PASS] test prelude
test file values	[PASS] test file values
test checked leaves	[PASS] test checked leaves
test laid leaves	[PASS] test laid leaves
test laid steps	[PASS] test laid steps
test linked	[PASS] test linked
test lowered leaves	[PASS] test lowered leaves
test lowered steps	[PASS] test lowered steps
test matching	[PASS] test matching
test ordered	[PASS] test ordered
test key sets	[PASS] test key sets
test backward walk	[PASS] test backward walk
test placed lines	[PASS] test placed lines
TABLE

mkdir -p target
while IFS='	' read -r unit last; do
  for target in x86_64-linux x86_64-elf; do
    k=$(echo "$unit-$target" | tr ' ' '_')
    RIDGUN_NO_CACHE=1 timeout 900 "$ridgunc" build "src/test/ridgun/$unit.ridgun" -o "$tmp/$k" --quiet --target "$target" > "$tmp/$k.log" 2>&1
    if [ ! -x "$tmp/$k" ]; then bad "$unit ($target) does not build: $(cat "$tmp/$k.log")"; continue; fi
    out=$(RIDGUNC=$ridgunc timeout 600 "$tmp/$k" 2>&1); rc=$?
    end=$(printf '%s\n' "$out" | tail -1)
    if [ "$rc" -eq 0 ] && [ "$end" = "$last" ]; then ok "$unit ($target): $last"; else bad "$unit ($target): status $rc, last line '$end', not '$last': $(printf '%s\n' "$out" | grep -v '^ *\[ok\]' | tail -5 | tr '\n' ' ')"; fi
  done
done < "$tmp/table.txt"

[ "$failed" -eq 0 ] && echo "ok    the units no other group runs hold"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
