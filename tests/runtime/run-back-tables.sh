#!/bin/sh
# @tests TS-COMP-052
# aspect: result, errors, neighbours, targets
# The fixed tables of the back ends (src/test/ridgun/test back tables.ridgun): the x86-64 jump
# table of the IR runtime, the globals of the WebAssembly runtime, the syscall sites of the Windows
# image; and every entry of the runtime the WebAssembly encoder names, read here from its source
# (`wasm rt acc "…"`, `wasm rt name "…"`, `rt slot "…"`), is exported by the runtime module. What does
# not change from one program to another is proved here, and no build checks it again (08 step 0.2b).
# Run from the repository root:  sh tests/runtime/run-back-tables.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/backtables.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    back tables: $1"; }
bad() { echo "FAIL  back tables: $1"; failed=1; }
src="$repo/src/test/ridgun/test back tables.ridgun"

RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t" --quiet > "$tmp/build.log" 2>&1
out=$(timeout 120 "$tmp/t" 2>&1)
if [ "$out" = "[PASS] test back tables" ]; then ok "the unit checks pass"; else bad "the unit checks: $(head -c 300 "$tmp/build.log") $out"; fi

names=$(grep -o '\(wasm rt acc\|wasm rt name\|rt slot\) "[a-z_0-9]*"' "$repo/src/main/ridgun/lib/back/gen/wasm.ridgun" | sed 's/.*"\(.*\)"/\1/' | sort -u)
count=$(echo "$names" | grep -c .)
# shellcheck disable=SC2086
missing=$(timeout 60 "$tmp/t" exports $names 2>&1)
if [ "$count" -ge 40 ] && [ -z "$missing" ]; then ok "the $count entries of the runtime the WebAssembly encoder names are exported"; else bad "WebAssembly: $count names read, not exported: $missing"; fi

one=$(timeout 60 "$tmp/t" exports no_such_entry start 2>&1)
if [ "$one" = "no_such_entry" ]; then ok "a name the module does not export is named, and only it"; else bad "the exports mode gave '$one'"; fi

[ "$failed" -eq 0 ] && echo "ok    the tables of the back ends hold"
exit $failed
