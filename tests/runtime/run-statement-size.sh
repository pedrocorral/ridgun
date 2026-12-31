#!/bin/sh
# @seconds 900
# @tests TS-COMP-047
# aspect: result, memory, targets
# What one statement of M takes, asked of the compiler itself, the largest program there is here (docs/compiler/design/16, R7 and R27): the
# bytes of code by each generator, and the memory of the build. Stage 8 decides with those figures how many copies fit in the memory of a
# build and in the instruction cache, so a figure under the measure lets a build pass its memory, and one far over it leaves copies out that
# would pay. The code is that of the statements the program has when stage 8 ends; the memory, what any build asks and
# what each statement adds, of the most the program had while that stage opened its calls (`copies fit`): asked of the compiler, whose functions are long, and of a row of
# short ones that copies make many. It is the address space of the process, the strictest of the bounds a build is given. Each figure is held between the measure and a quarter more. The code of a program of one line, which is the runtime, is taken off.
# Run from the repository root:  sh tests/runtime/run-statement-size.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_NO_CACHE=1; export RIDGUN_NO_CACHE
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/statement.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
whole=src/main/ridgun/ridgunc/main.ridgun
row='src/test/ridgun/copies doubling.ridgun'
printf 'fn :: main => ()\n      main =  echo 1\n' > "$tmp/one.ridgun"

if ! timeout 600 "$ridgunc" build "$repo/src/test/ridgun/statements counted.ridgun" -o "$tmp/counted" --quiet > "$tmp/said" 2>&1; then
  echo "FAIL  statement size: the program that counts is refused: $(cat "$tmp/said")"; exit 1
fi
# counted WORD: the number the program that counts gives after a word, of the program it was asked last.
counted() { sed -n "s/^$1 \([0-9]*\)\$/\1/p" "$tmp/figures"; }
timeout 600 "$tmp/counted" "$row" > "$tmp/figures" 2>&1; row_held=$(counted held)
timeout 600 "$tmp/counted" "$whole" > "$tmp/figures" 2>&1; n=$(counted statements); whole_held=$(counted held)
if [ "${n:-0}" -eq 0 ] || [ "${whole_held:-0}" -eq 0 ] || [ "${row_held:-0}" -eq 0 ]; then echo "FAIL  statement size: the statements are not counted: $(cat "$tmp/figures")"; exit 1; fi

# near NAME FIGURE TOTAL: whether what the figures say of a program is not under what was measured, and not over it by more than a quarter.
near() {
  if [ "${2:-0}" -le 0 ] || [ "$3" -le 0 ]; then echo "FAIL  statement size: $1: no figure or no measure: '$2', '$3'"; failed=1
  elif [ "$2" -ge "$3" ] && [ "$(($2 * 4))" -le "$(($3 * 5))" ]; then echo "ok    statement size: $1: $2 bytes by the figures, $3 measured"
  else echo "FAIL  statement size: $1: $2 bytes by the figures and $3 measured: they are under it, or over it by more than a quarter"; failed=1; fi
}

# A program built: the bytes of its code, and in `most` the most address space its build had, in KB, read every 20 ms until it ends (it only grows).
code_of() {
  most=$(timeout 900 python3 -I -c 'import subprocess, sys, time
p = subprocess.Popen(sys.argv[1:], stdout=subprocess.DEVNULL)
most = 0
while p.poll() is None:
    with open("/proc/%d/status" % p.pid) as said:
        most = max([most] + [int(l.split()[1]) for l in said if l.startswith("VmPeak:")])
    time.sleep(0.02)
print(most)
sys.exit(p.returncode)' "$ridgunc" build "$1" --target "$2" -o "$tmp/out" --quiet 2> "$tmp/said") || { echo "FAIL  statement size: $1 for $2 is refused: $(cat "$tmp/said")"; failed=1; return 1; }
  bytes=$(python3 -I tests/runtime/code_bytes.py "$tmp/out")
}

whole_most=0; row_most=0
for target in x86_64-linux x86_64-elf wasm32; do
  code_of "$tmp/one.ridgun" "$target" || continue
  alone=$bytes
  code_of "$row" "$target" || continue
  [ "$most" -le "$row_most" ] || row_most=$most
  code_of "$whole" "$target" || continue
  [ "$most" -le "$whole_most" ] || whole_most=$most
  near "the code of the compiler, $target" "$(($(counted "$target") * n))" "$((bytes - alone))"
done
each=$(counted memory); any=$(counted build)
near "the memory of the build of the compiler, on the target that takes most" "$((any + each * whole_held))" "$((whole_most * 1024))"
near "the memory of the build of a row of short functions, on the target that takes most" "$((any + each * row_held))" "$((row_most * 1024))"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
