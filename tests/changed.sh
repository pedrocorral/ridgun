#!/bin/sh
# What a version changes of the tests themselves, run on the compiler that is to be installed: the unit files, or the cases, among the paths given on standard input.
#   sh tests/changed.sh units COMPILER < changed       from the root of the repository
#   sh tests/changed.sh cases COMPILER < changed
# units: each changed src/test/ridgun/test *.ridgun is built for x86_64-linux and run: it ends with status 0, says something, and says no failure. One that asks for
#   arguments is left to the group that gives them.
# cases: each changed case, and each case a line of tests/known-to-fail.txt names for this check, whether it changed or not. One that must not build is refused with its texts,
#   each in a line of its own and in their order, and no internal error after them. Any other is built and run on x86_64-linux, x86_64-elf and wasm32, on the first with each
#   set of instructions this machine has (RIDGUN_CPU 3 is AVX2, 2 is SSE; pal/linux.ll), and prints what it promises, ends as it promises and leaves no block alive.
# A case runs once: what a time decides is asked again by the gate, by most of three runs. A failure says the lines that differ, `<` promised and `>` given, on its
# one line, for a line known to fail is known by all it says (tests/may-install.sh, FINDINGS E1058).
# Not a group of the gate, which runs every unit file and every case: this is what is asked before the install, some minutes and not hours. tests/checked.sh writes it down
# as `changed-units` or `changed-cases`.
set -u
ulimit -v 6000000
if [ $# -ne 2 ]; then echo "usage: sh tests/changed.sh units|cases <compiler> < <changed paths>"; exit 2; fi
what=$1; ridgunc=$2
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/changed.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
repo=$PWD; log=$tmp/log; : > "$log"
RIDGUN_NO_CACHE=1; export RIDGUN_NO_CACHE
say() { echo "$1" | tee -a "$log"; }
sort -u > "$tmp/changed"

unit() {
  k=$(basename "$1" .ridgun)
  if grep -q 'echo "usage: ' "$1"; then echo "left  $k: it asks for arguments, and its group gives them"; return; fi
  if ! timeout 600 "$ridgunc" build "$1" -o "$tmp/unit" --quiet > "$tmp/out" 2>&1; then say "FAIL  $k does not build: $(cat "$tmp/out" | tr '\n' ' ')"; return; fi
  RIDGUNC=$ridgunc timeout 900 "$tmp/unit" > "$tmp/out" 2>&1 < /dev/null; st=$?
  n=$(grep -c 'FAIL' "$tmp/out")
  if [ "$st" -eq 0 ] && [ -s "$tmp/out" ] && [ "$n" -eq 0 ]; then say "ok    $k"
  else say "FAIL  $k ended with $st, $(wc -l < "$tmp/out") lines, $n of a failure: $(grep 'FAIL' "$tmp/out" | tr '\n' '|')"; fi
  rm -f "$tmp/unit"
}

# a case that must not build
refused() {
  n=$(basename "$1" .ridgun); d=$tmp/case; rm -rf "$d"; mkdir "$d"; cp "$1" "$d/main.ridgun"; sed -n 's/^-- expect-build-error:[ ]*//p' "$1" > "$d/wants"
  strict=--strict; ! grep -q -- '-- no-strict' "$1" || strict=
  (cd "$d" && timeout 120 "$ridgunc" build $strict main.ridgun -o p > out 2>&1); st=$?
  lacks=$(awk -v wants="$d/wants" 'BEGIN { while ((getline l < wants) > 0) if (l != "") want[++n] = l } k < n && index($0, want[k + 1]) { k++ } END { if (k < n) print want[k + 1] }' "$d/out")
  if [ "$st" -ne 0 ] && [ "$st" -ne 124 ] && [ -z "$lacks" ] && ! grep -q 'internal error of the compiler' "$d/out"; then say "ok $n refused"
  else say "FAIL $n refused rc=$st, without '$lacks': $(cat "$d/out" | tr '\n' ' ')"; fi
}

# a case on one target, with each set of instructions
ran() {
  n=$(basename "$1" .ridgun); t=$2; d=$tmp/case; rm -rf "$d"; mkdir -p "$d/target"; cp "$1" "$d/main.ridgun"
  awk 'on && !/^--(   |$)/ { exit } on { print } /^-- expect-output:/ { on = 1 }' "$1" | sed -e 's/^--   //' -e 's/^--$//' > "$d/want"
  ends=$(sed -n 's/^-- expect-exit: *//p' "$1" | head -n 1); ends=${ends:-0}
  only=$(sed -n 's/^-- targets: *//p' "$1" | head -n 1)
  case " ${only:-$t} " in *" $t "*) ;; *" llvm "*) [ "$t" = x86_64-linux ] || { echo "left $n $t: its targets are $only"; return; } ;; *) echo "left $n $t: its targets are $only"; return ;; esac
  if [ "$t" = wasm32 ] && grep -qE '^-- needs-(threads|network|processes|host-system)' "$1"; then echo "left $n wasm32: it needs what the target lacks"; return; fi
  if ! (cd "$d" && timeout 300 "$ridgunc" build main.ridgun -o p --target "$t" --quiet > out 2>&1); then say "FAIL $n $t: not built: $(cat "$d/out" | tr '\n' ' ')"; return; fi
  if [ "$t" = wasm32 ]; then mv "$d/p" "$d/p.wasm"; timeout 300 sh tests/wasm/host-build.sh "$d/p.wasm" "$d/p" > "$d/out" 2>&1 || { say "FAIL $n wasm32: no host: $(cat "$d/out" | tr '\n' ' ')"; return; }; fi
  sets=machine; has=
  if [ "$t" = x86_64-linux ]; then has=" (SSE)"
    if grep -qm1 '^flags.* avx512vl' /proc/cpuinfo; then has=" (AVX-512)"; sets="machine 3 2"; elif grep -qm1 '^flags.* avx2' /proc/cpuinfo; then has=" (AVX2)"; sets="machine 2"; fi
  fi
  for s in $sets; do
    case $s in machine) c="machine$has"; cpu= ;; 3) c=AVX2; cpu=RIDGUN_CPU=3 ;; 2) c=SSE; cpu=RIDGUN_CPU=2 ;; esac
    (cd "$d" && ulimit -v 5000000 && exec env -u RIDGUN_CPU RIDGUN_LIVE=1 $cpu timeout 100 ./p) > "$d/got" 2>&1 < /dev/null; st=$?
    sh tests/measures.sh "$d/got" "$n ($t, $c)" "$tmp/measures"
    if cmp -s "$d/want" "$d/got" && [ "$st" -eq "$ends" ]; then say "ok $n $t $c"
    else say "FAIL $n $t $c rc=$st: $(diff "$d/want" "$d/got" | grep '^[<>\\]' | tr '\n' ' ')"; fi
  done
}

case $what in
  units)
    while IFS= read -r f; do case $f in src/test/ridgun/test\ *.ridgun) [ ! -f "$f" ] || unit "$f" ;; esac; done < "$tmp/changed" ;;
  cases)
    { grep '^tests/cases/.*\.ridgun$' "$tmp/changed"; sed -nE 's/^[^#][^ ]* changed-cases FAIL ([^ ]*) .*/\1/p' tests/known-to-fail.txt | while read -r n; do find tests/cases -name "$n.ridgun"; done; } | sort -u > "$tmp/cases"
    while IFS= read -r f; do
      [ -f "$f" ] || continue
      if grep -q '^-- uses-libs' "$f"; then echo "left $(basename "$f" .ridgun): it uses the libraries of the project"
      elif grep -q '^-- expect-build-error' "$f"; then refused "$f"
      else for t in x86_64-linux x86_64-elf wasm32; do ran "$f" "$t"; done; fi
    done < "$tmp/cases" ;;
  *) echo "FAIL  tests/changed.sh knows units and cases, not $what"; exit 2 ;;
esac
cd "$repo" || exit 1
lines=$(grep -c '' "$log"); fails=$(grep -c '^FAIL' "$log")
if [ "$lines" -eq 0 ]; then echo "FAIL  none of the paths given is of the $what"; lines=1; fails=1; fi
echo "ended: $lines lines, $fails fail"
[ "$fails" -eq 0 ]
