#!/bin/sh
# @seconds 3000
# @part TARGETS
# @tests TS-COMP-026
# aspect: result, errors, targets, context
# Every case that builds, as the program it is, on the targets no other group runs it on:
#   x86_64-elf    the encoder of the compiler
#   wasm32        the WebAssembly writer, run by the host of tests/wasm (needs wasm2c and cc)
#   x86_64-linux  only the cases run-cases-as-dependency.sh leaves out: those that promise an exit
#                 status, have an import, a module or an export (up to 2026-12-22 no group of the gate ran them)
# It asks what the case prints, its exit status and, of one that comes to its end, that no block is left alive (RIDGUN_LIVE). The limits of time and memory of a header are asked
# by run-cases-as-dependency.sh on x86_64-linux, whose bounds they are. A line `measure: ` is taken out of what the case prints and
# kept, with the target, in the log of measures (RIDGUN_MEASURES, else measures.txt in LOGS).
# A bound a case holds its own time to is decided by what gives the same answer twice, never by one run: on wasm32, where a
# program has one thread, the case runs a second time with a clock that counts its instructions (RIDGUN_COUNT, tests/wasm/wasi-host.c),
# and that run decides; on the others by most of three runs, which for one bound is the middle time (tests/most.sh).
# The case is built as tests/run.ridgun builds it, alone and as main.ridgun: a program that stops says
# the file and the line of its source, and the text the case promises names that file.
# A case that is not run is said with its reason and counted; a target that cannot be run here is
# "not run", never a pass.
#   RIDGUNC=<compiler> sh tests/runtime/run-cases-alone.sh [CASE...]      default: every case
#   RIDGUN_JOBS (default 4) cases side by side; LOGS: a folder for the outputs that differ
#   TARGETS (default the three); LIMIT (default 120): the seconds one run of a case may take
cd "$(dirname "$0")/../.." || exit 2
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
logs=${LOGS:-$base/cases-alone-logs}
mkdir -p "$base" "$logs" || exit 2

if [ "${1:-}" = "--one" ]; then # --one TARGET CASE
  t=$2; f=$PWD/$3; name=$(printf '%s\n' "$3" | sed 's|^tests/cases/||;s|\.ridgun$||')
  tmp=$(mktemp -d "$base/alone.XXXXXX") || exit 2
  trap 'rm -rf "$tmp"' EXIT
  no() { echo "FAIL  $t $name: $1"; { echo "$1"; echo "--- want"; cat "$tmp/want"; echo "--- got"; cat "$tmp/got"; } > "$logs/$t.$(printf '%s\n' "$name" | tr '/' '_').log" 2> /dev/null; exit 0; }
  # the lines after `-- expect-output:` up to the first that is no line of output (`--   text` or `--`)
  awk 'on && !/^--(   |$)/ { exit } on { print } /^-- expect-output:/ { on = 1 }' "$f" | sed -e 's/^--   //' -e 's/^--$//' > "$tmp/want"
  ! grep -qE '^-- expect-output: +[^ ]' "$f" || no "its header has a text on the line of expect-output, where no reader looks for it"
  want=$(sed -n 's/^-- expect-exit: *//p' "$f" | head -1); want=${want:-0}
  cp "$f" "$tmp/main.ridgun"
  (cd "$tmp" && ulimit -v 6000000 && timeout 120 "$ridgunc" build main.ridgun -o p --target "$t" --quiet) > "$tmp/got" 2>&1 || no "does not build"
  if [ "$t" = wasm32 ]; then
    mv "$tmp/p" "$tmp/p.wasm"; timeout 300 sh tests/wasm/host-build.sh "$tmp/p.wasm" "$tmp/p" > "$tmp/got" 2>&1 || no "the host does not build it"
  fi
  mkdir "$tmp/target" # where a case writes its files, as in run-cases-as-dependency.sh
  # one run, with a name for its measures: what it prints in got, its status in st
  run() { (cd "$tmp" && ulimit -v 5000000 && RIDGUN_LIVE=1 timeout "${LIMIT:-120}" ./p) > "$tmp/got" 2>&1 < /dev/null; st=$?; sh tests/measures.sh "$tmp/got" "$name ($1)" "${RIDGUN_MEASURES:-$logs/measures.txt}"; }
  held() { [ "$st" -eq "$want" ] && sh tests/differs.sh "$tmp/want" "$tmp/got"; }
  run "$t, alone"
  if grep -q '"measure: ' "$f" && [ "$st" -eq "$want" ]; then
    if [ "$t" = wasm32 ] && ! grep -qE 'sys sleep|from timeout|with timeout' "$f"; then
      RIDGUN_COUNT=1; export RIDGUN_COUNT; run "$t, instructions"; unset RIDGUN_COUNT
      [ "$st" -ne 125 ] || no "the processor gives no count of instructions here"
    else
      . tests/most.sh; most=yes; most_of_three held run "$t, alone" || most=no
      [ "$st" -eq "$want" ] || no "ends with status $st, not $want"
      [ "$most" = yes ] || no "prints another text in most of three runs$most_told"
      echo "ok $t $name${most_told:+, and one run of three prints another text$most_told}"; exit 0
    fi
  fi
  [ "$st" -eq "$want" ] || no "ends with status $st, not $want (124: the time ran out; over 128: a signal)"
  grep -q '^-- expect-output:' "$f" && { other=$(sh tests/differs.sh "$tmp/want" "$tmp/got") || no "prints another text: $other"; }
  echo "ok $t $name"; exit 0
fi

targets=${TARGETS:-x86_64-linux x86_64-elf wasm32}
if [ "${targets#*wasm32}" != "$targets" ] && { ! command -v wasm2c > /dev/null 2>&1 || ! command -v cc > /dev/null 2>&1; }; then targets=${targets%wasm32}; echo "not run  wasm32: wasm2c or cc is not here"; nowasm=1; fi
list=$(mktemp "$base/alone.XXXXXX") || exit 2
trap 'rm -f "$list" "$list.out" "$list.left"' EXIT
: > "$list"; : > "$list.left"
[ $# -gt 0 ] || set -- tests/cases/*/*.ridgun
for f in "$@"; do
  # why a case is on no target of this group
  if grep -q '^-- expect-build-error' "$f"; then echo "must not build (run-build-errors.sh)|$f" >> "$list.left"; continue
  elif grep -q '^-- uses-libs' "$f"; then echo "uses the libraries of the project|$f" >> "$list.left"; continue
  elif grep -q '^-- kind' "$f"; then echo "is a proposal, not a case yet|$f" >> "$list.left"; continue
  fi
  only=$(sed -n 's/^-- targets: *//p' "$f" | head -1)
  for t in $targets; do
    case " ${only:-$t} " in *" $t "*) ;; *) echo "its header names other targets than $t|$f" >> "$list.left"; continue ;; esac
    # what wasm32 does not have is said by the header (FR-COMP-026, AC4)
    needs=$(sed -n 's/^-- needs-\(network\|threads\|processes\|host-system\).*/\1/p' "$f" | head -1)
    if [ "$t" = wasm32 ] && [ -n "$needs" ]; then echo "not run on wasm32: needs $needs|$f" >> "$list.left"; continue; fi
    if [ "$t" = x86_64-linux ] && ! grep -q '^-- expect-exit\|^import \|^module ::\|^export ' "$f" && grep -q '^-- expect-output:' "$f"; then continue; fi
    echo "$t $f" >> "$list"
  done
done
RIDGUNC=$ridgunc LOGS=$logs xargs -a "$list" -P "${RIDGUN_JOBS:-4}" -L 1 sh tests/runtime/run-cases-alone.sh --one > "$list.out" 2>&1
# said: a case that fails, and one that holds though one of its three runs did not, each with the lines that differ
said='^FAIL|^ok .*, and one run of three prints another text'
grep -E "$said" "$list.out"
echo "left out, by reason:"; cut -d'|' -f1 "$list.left" | sort | uniq -c | sort -rn
for t in $targets; do echo "$t: $(grep -c "^ok $t " "$list.out") hold, $(grep -c "^FAIL  $t " "$list.out") fail"; done
runs=$(wc -l < "$list"); held=$(grep -c '^ok ' "$list.out"); fails=$(grep -c '^FAIL' "$list.out")
[ $((held + fails)) -eq "$runs" ] || echo "FAIL  $((runs - held - fails)) of $runs runs did not reach their end"
echo "$held of $runs runs of a case as a program hold, $fails fail${nowasm:+, wasm32 not run}"
# that every run came to its end is what the last line says (tests/checked.sh)
[ $((held + fails)) -ne "$runs" ] || echo "ended: $(grep -cE "$said" "$list.out") lines, $fails fail"
[ "$held" -eq "$runs" ] || exit 1
[ -z "${nowasm:-}" ] || exit 77
