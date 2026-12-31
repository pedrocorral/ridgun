#!/bin/sh
# @seconds 1500
# @tests TS-VM-004, TS-COMP-047
# aspect: memory, targets, result
# What a text and a small object cost in memory (FR-VM-004 AC-2 to AC-5). Each case of
# tests/cases/perf that keeps a million texts or small objects is built with the LLVM back
# end and with the pure x86-64 encoder, run, and its peak resident memory (the VmHWM that
# tests/run_case.sh reads) is compared with the bound of THIS file. The output of each run
# is compared with the `-- expect-output:` lines of its case.
#
# Why here and not in the `-- max-rss-mb:` line of the case: the runner checks that line on
# every back end, and the peak of a WebAssembly program does not follow the allocator (its
# linear memory is plain heap memory that grows with `realloc`: 166 MB for a million texts
# of 4 bytes on 1.0.96 and on 1.0.97, with 5 MB steps of growth under it). FR-VM-004 AC-9
# asks AC-2 and AC-4 of the first two back ends only. The line of each case keeps a bound
# that holds on the three (it says "nothing got worse than 1.0.96"); the bounds here are the
# promise of each step.
#
# The bounds, in MB: the column "After steps A and B" (1.0.98) of the table "Bounds" of
# docs/tests/functional/vm/TS-VM-004-the-memory-a-text-costs.md. The small objects keep the
# bounds of step A (they are not texts).
# Run from the repository root:  sh tests/runtime/run-memory-of-texts.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
repo=$PWD
case $(uname -m) in x86_64) ;; *) echo "skip  memory of texts: the peaks are those of x86-64"; exit 0 ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/textmem.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
fail=0
n=0

# the lines of `-- expect-output:`, without the comment marker
expected() {
  awk '/^-- expect-output:/ { f = 1; next } f && /^--   / { sub(/^--   /, ""); print; next } f { exit }' "$1"
}

check() { # check <case name> <bound in MB>
  name=$1; bound=$2; src="$repo/tests/cases/perf/$name.ridgun"
  expected "$src" > "want_$name.txt"
  for target in "" "--target x86_64-elf"; do
    tag=${target:+x86}; tag=${tag:-llvm}
    exe="$tmp/p_${name}_$tag"
    if ! timeout 300 "$ridgunc" build "$src" -o "$exe" $target > "build_$name.txt" 2>&1; then
      echo "FAIL  memory of texts: $name does not build with $tag"; sed 's/^/      /' "build_$name.txt"; fail=1; continue
    fi
    bash "$repo/tests/run_case.sh" "$tmp" 300 "out_$name.txt" "time_$name.txt" "rss_$name.txt" "$exe"
    rc=$?
    kb=$(cat "rss_$name.txt" 2> /dev/null)
    mb=$(( (kb + 1023) / 1024 ))
    n=$((n + 1))
    if [ "$rc" -ne 0 ]; then
      echo "FAIL  memory of texts: $name ($tag) ended with status $rc"; fail=1
    elif ! cmp -s "out_$name.txt" "want_$name.txt"; then
      echo "FAIL  memory of texts: $name ($tag) printed '$(cat "out_$name.txt")', not what its case says"; fail=1
    elif [ "$kb" -gt $((bound * 1024)) ]; then
      echo "FAIL  memory of texts: $name ($tag) peak $mb MB ($kb kB), bound $bound MB"; fail=1
    else
      echo "ok    memory of texts: $name ($tag) peak $mb MB, bound $bound MB"
    fi
  done
}

check a_million_texts_of_4_bytes_kept 77
check a_million_texts_of_16_bytes_kept 77
check a_million_texts_of_64_bytes_kept 125
check a_million_texts_of_200_bytes_kept 285
check a_million_tuples_of_two_numbers_kept 150
check a_million_records_of_two_fields_kept 198
check a_million_lists_of_two_numbers_kept 150
check a_million_texts_made_and_dropped_five_rounds_leave_nothing 90

if [ "$fail" -eq 0 ]; then echo "$n runs of a million texts and small objects: every peak is under its bound"; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $fail
