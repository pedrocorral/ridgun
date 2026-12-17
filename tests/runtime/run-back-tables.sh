#!/bin/sh
# @tests TS-COMP-052
# aspect: result, errors, neighbours, targets, speed, memory
# The fixed tables of the back ends (src/test/ridgun/test back tables.ridgun): the x86-64 jump
# table of the IR runtime, the globals of the WebAssembly runtime, the syscall sites of the Windows
# image; and every entry of the runtime the WebAssembly encoder names, read here from its source
# (`rt call acc "…"`, `rt call "…"`, `rt slot "…"`), is exported by the runtime module. What does
# not change from one program to another is proved here, and no build checks it again (08 step 0.2b).
# A section of the WebAssembly module built from n items has the bytes it must have, and costs
# instructions and peak memory that grow as n (tests/runtime/growth.sh: at n, 2n and 4n, the second
# step under 2.4 times the first).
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

names=$(grep -o '\(rt call acc\|rt call\|rt slot\) "[a-z_0-9]*"' "$repo/src/main/ridgun/lib/back/gen/wasm.ridgun" | sed 's/.*"\(.*\)"/\1/' | sort -u)
count=$(echo "$names" | grep -c .)
# shellcheck disable=SC2086
missing=$(timeout 60 "$tmp/t" exports $names 2>&1)
if [ "$count" -ge 40 ] && [ -z "$missing" ]; then ok "the $count entries of the runtime the WebAssembly encoder names are exported"; else bad "WebAssembly: $count names read, not exported: $missing"; fi

one=$(timeout 60 "$tmp/t" exports no_such_entry start 2>&1)
if [ "$one" = "no_such_entry" ]; then ok "a name the module does not export is named, and only it"; else bad "the exports mode gave '$one'"; fi

# 100 000 items: the numbers below 128 take one byte, those below 16 384 two, the others three
# (127 + 2 x 16 256 + 3 x 83 617 = 283 490); the vector adds its count (3 bytes), the section its id
# and its size (1 and 3 bytes): 283 497.
. "$repo/tests/runtime/growth.sh"
each() { exec $under "$tmp/t" section "$1"; }
sec=$(timeout 60 "$tmp/t" section 100000 2>&1)
if [ "$sec" = "283497" ]; then ok "a section of 100 000 items has its 283 497 bytes"; else bad "a section of 100 000 items gave '$sec', not 283497"; fi
if grows "instructions each" 50000 10000000; then ok "a section of n items, instructions: $grown"; else bad "speed of a section of n items, in instructions: $grown"; fi
if grows "peak_kb each" 100000 4096 4; then ok "a section of n items, peak in KB: $grown"; else bad "memory of a section of n items, in KB: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    the tables of the back ends hold"
exit $failed
