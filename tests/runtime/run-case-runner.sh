#!/bin/sh
# @seconds 60
# @tests TS-COMP-047
# aspect: result, errors, memory, speed
# What tests/run_case.sh says of a program is what the program did. Programs of the system stand for the cases; no compiler.
#   result, errors: the output, the status, 128 + N for a program that signal N ended, 124 for one that runs past its time, and that one is gone;
#   memory:         60 MB taken by a program that ends at once are seen in each of 10 runs; what starts it is under 4 MB, the least bound of a case;
#   speed:          the processor time is that of the program.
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
exit "$failed"
