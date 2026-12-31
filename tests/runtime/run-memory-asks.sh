#!/bin/sh
# @tests TS-VM-005
# aspect: memory, speed, targets
# How many times a program asks the system for memory, counted on wasm32, where the host of tests/wasm sees each ask (RIDGUN_ASKS):
#   - a list built item by item to 4n items asks at most twice more than to n: a value that grows asks as the logarithm of
#     its size, whatever the host does to grow (one that copies all it holds at each ask makes the square of any other rule);
#   - three maps of it that are kept ask at most three times more than none, at both sizes: once for each result.
# Why a count: the instructions of a program do not hold what the system takes to give new memory, and its time changes with
# the pages the system has at hand (FINDINGS E893). The rule is of the memory manager, the same on every target; here it is seen.
# Run from the repository root:  sh tests/runtime/run-memory-asks.sh      ends with 77 when wasm2c or cc is not here
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
command -v wasm2c > /dev/null 2>&1 && command -v cc > /dev/null 2>&1 || { echo "not run  memory asks: wasm2c or cc is not here"; exit 77; }
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" && tmp=$(mktemp -d "$base/asks.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

# asks <n> <maps>: the asks of a program that builds a list of n numbers and keeps that many maps of it, its result checked
asks() {
  { cat << 'SHEND'
fn :: plus one Int => Int
      plus one x =  x + 1

fn :: upto Int Int [Int] => [Int]
      upto i n acc =
        | i >= n    => acc
        | otherwise => upto (i + 1) n (acc :: [i])

fn :: total [Int] Int => Int
      total [] acc =  acc
      total (x:rest) acc =  total rest (acc + x)

SHEND
    echo "fn :: main => ()"; echo "      main ="; echo "        xs = upto 0 $1 []"
    sum="(total xs 0)"
    for k in a b c; do [ "$2" -gt 0 ] || break; echo "        $k = xs map plus one"; sum="$sum + (total $k 0)"; done
    echo "        echo ($sum)"
  } > "$tmp/main.ridgun"
  (cd "$tmp" && RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build main.ridgun -o p.wasm --target wasm32 --quiet) > "$tmp/log" 2>&1 && timeout 300 sh tests/wasm/host-build.sh "$tmp/p.wasm" "$tmp/p" >> "$tmp/log" 2>&1 || { echo "no-build"; return; }
  rm -f "$tmp/asks"
  got=$(RIDGUN_ASKS=$tmp/asks timeout 60 "$tmp/p" 2>&1)
  want=$(awk -v n="$1" -v m="$2" 'BEGIN { s = n * (n - 1) / 2; printf "%.0f", s + m * (s + n) }')
  [ "$got" = "$want" ] && [ -s "$tmp/asks" ] && wc -l < "$tmp/asks" || echo "wrong"
}

# within <what> <asks> <those of the smaller> <how many more at most>
within() {
  if [ "$2" -le $(($3 + $4)) ] 2> /dev/null && [ "$3" -gt 0 ] 2> /dev/null; then echo "ok    memory asks, $1: $2, and $3 (at most $4 more)"
  else echo "FAIL  memory asks, $1: $2, and $3 (at most $4 more)"; failed=1; fi
}

small=$(asks 200000 0); large=$(asks 800000 0)
within "a list built item by item to 800 000 and to 200 000" "$large" "$small" 2
within "three maps kept of 200 000 items, and none" "$(asks 200000 3)" "$small" 3
within "three maps kept of 800 000 items, and none" "$(asks 800000 3)" "$large" 3
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
