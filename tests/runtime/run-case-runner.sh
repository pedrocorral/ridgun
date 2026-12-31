#!/bin/sh
# @seconds 60
# @tests TS-COMP-047
# aspect: result, errors, memory, speed
# What tests/run_case.sh says of a program is what the program did, and what the two groups that run every case say of one that fails is which lines differ.
# Programs of the system stand for the cases; no compiler.
#   result, errors: the output, the status, 128 + N for a program that signal N ended, 124 for one that runs past its time, and that one is gone;
#   memory:         60 MB taken by a program that ends at once are seen in each of 10 runs; what starts it is under 4 MB, the least bound of a case;
#   speed:          the processor time is that of the program;
#   errors:         a case that fails says every line that differs, one decided by three runs those of each run that did not hold, and one that holds though
#                   a run did not says that run (tests/differs.sh, tests/most.sh). A line known to fail is known by all it says (FINDINGS E1097).
# Run from the repository root:  sh tests/runtime/run-case-runner.sh
set -u
repo=$PWD
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/runner.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    case runner: $1"; }
bad() { echo "FAIL  case runner: $1"; failed=1; }
# program NAME: standard input is its text; ran NAME SECONDS: runs it, and leaves status, peak (KB), cpu (ms, its own and the system's for it) and out
program() { cat > "$tmp/$1"; chmod +x "$tmp/$1"; }
ran() {
  rm -f "$tmp/out" "$tmp/time" "$tmp/rss"
  RIDGUN_CASE="$1" bash "$repo/tests/run_case.sh" "$tmp" "$2" "$tmp/out" "$tmp/time" "$tmp/rss" "./$1" > "$tmp/said" 2>&1; status=$?
  peak=$(cat "$tmp/rss" 2> /dev/null); cpu=$(awk '{ print $1 + $2 }' "$tmp/time" 2> /dev/null); out=$(cat "$tmp/out" 2> /dev/null)
}
python=$(command -v python3) || { echo "FAIL  case runner: no python3"; exit 1; }

program well <<'END'
#!/bin/sh
echo "said $RIDGUN_LIVE"
END
ran well 10
if [ "$status" = 0 ] && [ "$out" = "said 1" ]; then ok "a program that ends well: its output and status 0"; else bad "a program that ends well: status $status, output '$out', $(cat "$tmp/said")"; fi
if [ "${peak:-0}" -gt 0 ] && [ "$peak" -lt 4096 ]; then ok "a shell and what starts it take $peak KB, under the 4 MB that the least bound allows"; else bad "a shell takes '$peak' KB, 4096 or more"; fi

program seven <<'END'
#!/bin/sh
echo before; exit 7
END
ran seven 10
if [ "$status" = 7 ] && [ "$out" = before ]; then ok "status 7 is said as 7"; else bad "status 7: said $status, output '$out'"; fi

for signal in 9 11; do
  printf '#!/bin/sh\nkill -%s $$\n' "$signal" | program killed
  ran killed 10
  if [ "$status" = $((128 + signal)) ]; then ok "signal $signal is said as $status"; else bad "signal $signal: said $status, not $((128 + signal))"; fi
done

# One that ends when it is asked to, and one that does not listen
program slow <<'END'
#!/bin/sh
echo $$ > pid; exec sleep 30
END
printf "#!%s -I\nimport os, signal, time\nsignal.signal(signal.SIGTERM, signal.SIG_IGN)\nopen('pid', 'w').write(str(os.getpid()))\ntime.sleep(30)\n" "$python" | program deaf
for name in slow deaf; do
  rm -f "$tmp/pid"; ran "$name" 1; pid=$(cat "$tmp/pid" 2> /dev/null)
  if [ "$status" = 124 ] && [ -n "$pid" ] && ! kill -0 "$pid" 2> /dev/null; then ok "$name, past its time: 124, and it is gone"
  else bad "$name, past its time: status $status, process '$pid' $(kill -0 "$pid" 2> /dev/null && echo "still there")"; fi
done

printf "#!%s -I\nimport os\nx = b'1' * (60 << 20)\nos._exit(0)\n" "$python" | program last
least=
for k in 1 2 3 4 5 6 7 8 9 10; do ran last 10; [ -n "$least" ] && [ "${peak:-0}" -ge "$least" ] || least=${peak:-0}; done
if [ "$least" -ge 61440 ]; then ok "60 MB taken just before the end are seen in 10 runs of 10: $least KB or more"; else bad "60 MB taken just before the end: $least KB in one run of 10"; fi

printf "#!%s -I\nimport time\nwhile time.process_time() < 0.5: pass\n" "$python" | program busy
ran busy 10
if [ "${cpu:-0}" -ge 500 ] && [ "$cpu" -lt 2000 ]; then ok "half a second of work is said as $cpu ms"; else bad "half a second of work is said as '$cpu' ms: $(cat "$tmp/time")"; fi

# The two groups in a tree of their own with one case, and a compiler that is none: the program it gives prints at its k-th run what the k-th file of `runs` holds.
tree=$tmp/tree; mkdir -p "$tree/tests/runtime" "$tree/tests/cases/said"
for f in differs.sh most.sh measures.sh run_case.sh runtime/run-cases-alone.sh runtime/run-cases-as-dependency.sh; do cp "$repo/tests/$f" "$tree/tests/$f"; done
cat > "$tree/compiler" <<'END'
#!/bin/sh
while [ $# -gt 0 ]; do [ "$1" != -o ] || out=$2; shift; done
printf '#!/bin/sh\nd=%s\nk=$(($(cat $d/count) + 1)); echo $k > $d/count; cat $d/runs/$k; [ ! -f $d/ends/$k ] || exit $(cat $d/ends/$k)\n' "$SAID" > "$out"; chmod +x "$out"
END
chmod +x "$tree/compiler"
# told GROUP WANTED WHAT: the group on that tree, whose lines that begin with ok or FAIL are WANTED, and it marks its end (tests/checked.sh); and the case was run, for the group counts one that holds or none
told() {
  echo 0 > "$tree/count"; rm -f "$tmp/ended"; case $1 in cases-alone) set -- "$1" "$2" "$3" tests/cases/said/one.ridgun ;; *) set -- "$1" "$2" "$3" said ;; esac
  (cd "$tree" && TARGETS=x86_64-elf SAID=$tree RIDGUNC=$tree/compiler LOGS=$tree/logs RIDGUN_JOBS=1 RIDGUN_ENDED=$tmp/ended sh "tests/runtime/run-$1.sh" "$4") > "$tmp/said" 2>&1; rc=$?
  got=$(grep -E '^(ok|FAIL)' "$tmp/said"); fails=$(printf '%s\n' "$2" | grep -c '^FAIL')
  if [ "$got" = "$2" ] && [ "$rc" -eq "$fails" ] && [ "$(cat "$tmp/ended")" = "run-$1.sh" ] && grep -qE "^$((1 - fails)) (of 1 runs of a case|cases hold as a dependency)" "$tmp/said"; then ok "$1: $3"; else bad "$1: $3: status $rc, $(cat "$tmp/said")"; fi
}
# runs TEXT...: what the program prints at each run
runs() { rm -rf "$tree/runs" "$tree/ends"; mkdir "$tree/runs" "$tree/ends"; k=0; for text in "$@"; do k=$((k + 1)); printf "$text" > "$tree/runs/$k"; done; }
# the case: `same` is a result and `time` what a time decides; with no measure in it one run decides, with one most of three
written() { { echo "-- expect-output:"; echo "--   same: True"; echo "--   time: ok"; echo; echo "fn :: one Int => Int"; echo "      one x =  x"; echo; echo "fn :: main => ()"; echo "      main =  echo \"$1\""; } > "$tree/tests/cases/said/one.ridgun"; }
good='same: True\ntime: ok\n'; slow='same: True\ntime: 9 ns\n'; wrong='same: False\ntime: ok\n'
over='< time: ok > time: 9 ns'; other='< same: True > same: False'
for group in cases-alone cases-as-dependency; do
  case $group in cases-alone) fail='FAIL  x86_64-elf said/one: '; held='ok x86_64-elf said/one, ' ;; *) fail='FAIL  said/one, as a dependency: '; held='ok    said/one, as a dependency, ' ;; esac
  written "no time in it"
  runs "$good"; told $group "" "one that prints what it promises has no line"
  runs 'same: False\ntime: 9 ns\n'; told $group "${fail}prints another text: < same: True < time: ok > same: False > time: 9 ns" "every line that differs is said"
  written "measure: a time"
  runs "$good" "$good"; told $group "" "one whose first two runs hold has no line"
  runs "$slow" "$slow"; told $group "${fail}prints another text in most of three runs: $over: $over" "of two runs that do not hold each is said"
  runs "$wrong" "$slow"; told $group "${fail}prints another text in most of three runs: $other: $over" "a result that was wrong in the first run is said beside the time of the second"
  runs "$slow" "$good" "$good"; told $group "${held}and one run of three prints another text: $over" "one that holds in two runs of three says the other"
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
