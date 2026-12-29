#!/bin/sh
# @seconds 1500
# @tests TS-COMP-006
# aspect: context, errors
# Every acceptance case, taken the way a project takes a library: everything but `main` goes
# into a bundle in .stable/deps (`module :: caselib`), and `main` imports it. The program must
# print what the case promises, as it does when all is in one file.
# Why: a feature tested only in the file of the program says nothing about the same feature
# in a library. The functions of a bundle go through a pruning and a module check that the
# functions of the program do not (1.0.47 to 1.0.58: `arch ::` and `idem ::` of a bundle lost
# their variants, and no test saw it).
# Run from the repository root:
#   sh tests/runtime/run-cases-as-dependency.sh              every group
#   sh tests/runtime/run-cases-as-dependency.sh tensors      some groups
#   RIDGUNC=/path/to/ridgunc  LOGS=/some/dir
# A case that times itself, and a limit a header writes (`-- max-ms:`, `-- max-cpu-ms:`, on LLVM;
# `-- max-rss-mb:`), is measured here too, and the measure kept with its bound and its margin
# (tests/measures.sh) in MEASURES. A case that times itself holds when it holds in most of three runs, which for one bound is the
# middle time (tests/most.sh). A limit of the header is for the whole of a run, builds of other
# groups beside it, and so it is wide: over it the run is taken again, three at most, and the least is judged.
# A case is taken when it promises an output and has no import, no module of its own, no
# promised exit status and no libraries. A case whose only function is `main` is left out.
# Every process has a bound of memory and of time. The work folder is in the cache folder of
# the user and is removed at the end; the log of each failure stays in LOGS, with the status of the
# program and all it wrote, output and errors: a case passes when it prints what it promises and
# ends with status 0 (a log with the output alone said nothing of a program stopped by the time
# bound or by a signal, FINDINGS E481).
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
logs=${LOGS:-$base/cases-as-dependency-logs}
RIDGUN_MEASURES=${RIDGUN_MEASURES:-$logs/measures.txt}; export RIDGUN_MEASURES
mkdir -p "$base" "$logs" || exit 1
tmp=$(mktemp -d "$base/asdep.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
root=$PWD
. "$root/tests/most.sh"
# The cases in parts side by side, half as many as RIDGUN_JOBS and three at most (a case builds and
# runs alone, in a folder of its own part); each part says its failures and its counts, added here.
parts=$(( ${RIDGUN_JOBS:-4} / 2 )); [ "$parts" -ge 1 ] || parts=1; [ "$parts" -le 3 ] || parts=3
if [ -z "${PART:-}" ]; then
  : > "$RIDGUN_MEASURES"; : > "$logs/left-out.txt"; k=0
  while [ "$k" -lt "$parts" ]; do PART=$k PARTS=$parts LOGS=$logs sh "$0" "$@" > "$tmp/part.$k" 2>&1 & k=$((k + 1)); done
  wait
  cat "$tmp"/part.* | grep -v '^part: '
  echo "left out, by reason (names: $logs/left-out.txt):"
  cut -d'|' -f1 "$logs/left-out.txt" | sort | uniq -c | sort -rn
  echo "timed cases and limits measured: $(wc -l < "$RIDGUN_MEASURES") lines in $RIDGUN_MEASURES"
  ended=$(cat "$tmp"/part.* | grep -c '^part: ')
  [ "$ended" -eq "$parts" ] || echo "FAIL  $((parts - ended)) of $parts parts did not reach their end"
  # its lines are those that fail: that all parts came to their end is what the last one says (tests/checked.sh)
  fails=$(cat "$tmp"/part.* | grep -cE '^[[:space:]]*\[?FAIL'); lines=$(cat "$tmp"/part.* | grep -cE '^[[:space:]]*\[?(ok|FAIL)')
  [ "$ended" -ne "$parts" ] || trap 'rm -rf "$tmp"; echo "ended: $lines lines, $fails fail"' EXIT
  cat "$tmp"/part.* | awk -v l="$logs" '/^part: /{ p += $2; f += $3; s += $4 } END { printf "%d cases hold as a dependency, %d fail, %d left out (logs: %s)\n", p, f, s, l; exit f > 0 }' && [ "$ended" -eq "$parts" ]
  exit $?
fi
n=0
if [ $# -eq 0 ]; then set -- $(ls tests/cases); fi
passed=0; failed=0; skipped=0; reasons=$tmp/reasons; : > "$reasons"
# A case left out, with its reason: the count of each is said at the end, and the names are in LOGS.
left_out() { skipped=$((skipped + 1)); echo "$1|$name" >> "$reasons"; }
# Why the header or the first lines of a case leave it out: the first that holds.
why_not() {
  if grep -q '^-- expect-build-error' "$1"; then echo "must not build (run-build-errors.sh runs it)"
  elif grep -q '^-- expect-exit' "$1"; then echo "promises an exit status"
  elif grep -q '^-- uses-libs' "$1"; then echo "uses the libraries of the project"
  elif grep -q '^-- kind' "$1"; then echo "is of a kind of its own"
  elif grep -q '^import ' "$1"; then echo "has an import"
  elif grep -q '^module ::' "$1"; then echo "has a module of its own"
  elif grep -q '^export ' "$1"; then echo "has an export"
  elif ! grep -q '^-- expect-output:' "$1"; then echo "promises no output"
  fi
}
# One run of the program: its output in got, its status in st, its wall time, CPU and peak memory.
run_once() {
  t0=$(date +%s%N)
  RIDGUN_CASE="$name (as a dependency)" bash "$root/tests/run_case.sh" "$w" "$secs" "$w/got" "$w/time" "$w/rss" ./prog; st=$?
  ms=$(( ($(date +%s%N) - t0) / 1000000 ))
  read -r u s < "$w/time"; cpu=$((u + s)); read -r rss < "$w/rss"
}
least() { if [ "$1" -lt "$2" ]; then echo "$1"; else echo "$2"; fi; }
limit() { sed -n '/^[^-]/q; s/^-- '"$1"': *\([0-9]*\).*/\1/p' "$src" | head -1; }
# The limits of the header held to what was measured: sets `over` to what is past its bound.
limits_held() {
  over=
  if [ -z "$tflag" ]; then
    if [ -n "$max_ms" ]; then sh "$root/tests/measures.sh" limit "$name (as a dependency)" "wall time" "$ms" "$max_ms" ms; [ "$ms" -le "$max_ms" ] || over="$over took $ms ms, limit $max_ms ms;"; fi
    if [ -n "$max_cpu" ]; then sh "$root/tests/measures.sh" limit "$name (as a dependency)" "CPU" "$cpu" "$max_cpu" ms; [ "$cpu" -le "$max_cpu" ] || over="$over used $cpu ms of CPU, limit $max_cpu ms;"; fi
  fi
  if [ -n "$max_rss" ]; then sh "$root/tests/measures.sh" limit "$name (as a dependency)" "peak memory" "$rss" $((max_rss * 1024)) KB; [ "$rss" -le $((max_rss * 1024)) ] || over="$over peak memory $rss KB, limit $((max_rss * 1024)) KB;"; fi
}
for g in "$@"; do
  for src in "$root"/tests/cases/"$g"/*.ridgun; do
    [ -f "$src" ] || continue
    n=$((n + 1)); [ $((n % PARTS)) -eq "$PART" ] || continue
    name=$g/$(basename "$src" .ridgun)
    why=$(why_not "$src")
    if [ -n "$why" ]; then left_out "$why"; continue; fi
    # `-- targets: …` (tests/run.ridgun, `named target`): a case runs only on the targets it names;
    # built here by LLVM when it names `llvm` or names none, else by the encoder when it names
    # x86_64-elf, else left out (wasm32 alone is run by tests/run.ridgun --wasm)
    targets=$(sed -n '/^[^-]/q; s/^-- targets: *//p' "$src")
    tflag=
    case " $targets " in
      "  "|*" llvm "*) ;;
      *" x86_64-elf "*) tflag="--target x86_64-elf" ;;
      *) left_out "runs only on wasm32"; continue ;;
    esac
    w=$tmp/case; rm -rf "$w"; mkdir -p "$w/.stable/deps" "$w/target"
    # the lines of `main` (from `fn :: main` to the next line that starts in column 1) and the rest
    awk -v lib="$w/lib.txt" -v main="$w/main.txt" '
      /^fn :: main( |$)/ { inmain = 1; print > main; next }
      inmain && /^[^ \t]/ { inmain = 0 }
      inmain { print > main; next }
      { print > lib }' "$src"
    if [ ! -s "$w/main.txt" ] || ! grep -q '^\(fn\|op\|type\|idem\|arch\) ' "$w/lib.txt" 2> /dev/null; then
      left_out "has no function but main"; continue
    fi
    # a mut field is written only by the functions of its module (FR-COMP-037): a `main` that
    # writes one (`s.f = e`) is refused once the type is in another module, as it must be
    if grep -q '^[[:space:]]*[a-z_0-9]*\.[a-z_0-9]* = ' "$w/main.txt"; then
      left_out "its main writes a mut field, which only the module of the type may"; continue
    fi
    { echo "module :: caselib"; echo; grep -v '^-- ' "$w/lib.txt"; } > "$w/.stable/deps/caselib.ridgunlib"
    { echo "import caselib"; echo; cat "$w/main.txt"; } > "$w/main.ridgun"
    # the lines after `-- expect-output:` up to the first that is no line of output (`--   text` or `--`)
    awk 'on && !/^--(   |$)/ { exit } on { print } /^-- expect-output:/ { on = 1 }' "$src" | sed -e 's/^--   //' -e 's/^--$//' > "$w/want"
    log=$logs/$(printf '%s\n' "$name" | tr '/' '_').log
    if ! (cd "$w" && timeout 120 "$ridgunc" build main.ridgun -o prog $tflag --quiet > build.log 2>&1); then
      failed=$((failed + 1))
      echo "FAIL  $name: does not build as a dependency"
      head -c 600 "$w/build.log"; echo
      cp "$w/build.log" "$log"
      continue
    fi
    max_ms=$(limit max-ms); max_cpu=$(limit max-cpu-ms); max_rss=$(limit max-rss-mb)
    # a case may run as long as its header lets it, and 30 s where that says less or nothing
    secs=30; [ -n "$max_ms" ] && [ $((max_ms / 1000)) -gt 30 ] && secs=$((max_ms / 1000))
    run_once; b_ms=$ms; b_cpu=$cpu; b_rss=$rss; tries=1
    timed=; { grep -q '"measure: ' "$src" || grep -q "time ns" "$src"; } && [ "$st" -eq 0 ] && timed=1
    while [ "$tries" -lt 3 ] && [ -z "$timed" ] && { { [ -n "$max_ms" ] && [ "$b_ms" -gt "$max_ms" ]; } || { [ -n "$max_cpu" ] && [ "$b_cpu" -gt "$max_cpu" ]; }; }; do
      run_once; tries=$((tries + 1)); b_ms=$(least "$ms" "$b_ms"); b_cpu=$(least "$cpu" "$b_cpu"); [ "$rss" -gt "$b_rss" ] && b_rss=$rss
    done
    told=
    if [ -n "$timed" ]; then
      again() { run_once; b_ms=$(least "$ms" "$b_ms"); b_cpu=$(least "$cpu" "$b_cpu"); [ "$rss" -gt "$b_rss" ] && b_rss=$rss; }
      held() { [ "$st" -eq 0 ] && sh "$root/tests/differs.sh" "$w/want" "$w/got"; }
      if most_of_three held again; then told=$most_told; cp "$w/want" "$w/got"; st=0; fi
    fi
    ms=$b_ms; cpu=$b_cpu; rss=$b_rss; limits_held
    # each thing that is wrong is said by itself: a line known to fail for its memory lets no other text by
    wrong=; other=$(sh "$root/tests/differs.sh" "$w/want" "$w/got") || if [ -n "$timed" ]; then wrong="; prints another text in most of three runs$most_told"; else wrong="; prints another text: $other"; fi
    [ "$st" -eq 0 ] || wrong="$wrong; ends with status $st (124: the $secs s ran out; over 128: a signal)"
    [ -z "$over" ] || wrong="$wrong; over its limits:$over"
    if [ -z "$wrong" ]; then
      passed=$((passed + 1)); [ -z "$told" ] || echo "ok    $name, as a dependency, and one run of three prints another text$told"
    else
      failed=$((failed + 1))
      echo "FAIL  $name, as a dependency: ${wrong#; }"
      { echo "--- status"; echo "$st"; echo "--- want"; cat "$w/want"; echo "--- got (output and errors)"; cat "$w/got"; } > "$log"
    fi
  done
done
cat "$reasons" >> "$logs/left-out.txt"
echo "part: $passed $failed $skipped"
[ "$failed" -eq 0 ]
