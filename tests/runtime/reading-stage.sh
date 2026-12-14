#!/bin/sh
# The checks of a stage of the reading (04 stages 1b and 2; 08 step 1), for the scripts that name
# it (run-layout.sh, run-parser.sh, run-print.sh): its unit checks (src/test/ridgun/test STAGE.ridgun) built for
# LLVM and for the x86-64 encoder; the comparison run, in which every source of the compiler, of
# the suites and of the libraries of .stable/deps (the path other projects get them by) but the
# cases written not to build goes through the stage with no diagnostic (`files` mode, groups of 100
# paths, every group read; a diagnostic decided in tests/runtime/reading-decided.txt is named, not
# counted); the speed of n lines (the number the program prints for n grows by the
# same step from 10 000 to 20 000 and to 30 000, and 20 000 take less than 3 times 10 000 plus
# 300 ms); the peak memory (20 000 lines less than 2.5 times 10 000).
#   arguments:  the stage; the verb of a source that passes it; the unit the program counts for n;
#               the line said when every check holds; then, for each other mode of the program
#               that takes n (`deep`: a nesting n deep; `walk`: the walk of S over it), the mode
#               and what it measures, timed and weighed the same way.
# Run from the repository root:  sh tests/runtime/reading-stage.sh STAGE VERB UNIT HELD [MODE WHAT]…   RIDGUNC=…
stage=$1 verb=$2 unit=$3 held=$4
shift 4
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/$stage.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    $stage: $1"; }
bad() { echo "FAIL  $stage: $1"; failed=1; }
src="$repo/src/test/ridgun/test $stage.ridgun"
ms() { echo $(( $(date +%s%N) / 1000000 )); }

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test $stage" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  # The comparison run: the sources that must build, in groups of 100 paths.
  { find src tests -name '*.ridgun'; find .stable/deps -maxdepth 1 -name '*.ridgunlib'; echo build.ridgun; } | sort | while IFS= read -r f; do
    grep -q 'expect-build-error' "$f" || printf '%s\0' "$f"
  done > "$tmp/files"
  count=$(tr -cd '\0' < "$tmp/files" | wc -c)
  libs=$(find .stable/deps -maxdepth 1 -name '*.ridgunlib' 2> /dev/null | wc -l)
  if [ "$libs" -gt 0 ]; then ok "the comparison reads the $libs libraries of .stable/deps"; else bad "no library in .stable/deps: the comparison would read none of them"; fi
  xargs -0 -n 100 timeout 300 "$t" files < "$tmp/files" > "$tmp/cmp.txt" 2>&1
  # A diagnostic whose path and line are a row of reading-decided.txt is decided: named, not counted.
  grep -v 'fault(s)$' "$tmp/cmp.txt" | awk -F'\t' -v out="$tmp/decided.txt" '
    NR == FNR { if ($0 !~ /^#/ && $1 != "") why[$1] = $2; next }
    { split($0, f, ":"); k = f[1] ":" f[2]; if (k in why) { n[k]++ } else print }
    END { for (k in n) print k ": " n[k] " diagnostic(s), decided: " why[k] > out }' "$repo/tests/runtime/reading-decided.txt" - > "$tmp/faults.txt"
  [ -s "$tmp/decided.txt" ] && while IFS= read -r line; do ok "$line"; done < "$tmp/decided.txt"
  faults=$(wc -l < "$tmp/faults.txt")
  groups=$(grep -c 'fault(s)$' "$tmp/cmp.txt")
  if [ "$count" -gt 0 ] && [ "$faults" -eq 0 ] && [ "$groups" -eq $(( (count + 99) / 100 )) ]; then ok "the $count sources that must build $verb with no diagnostic but the decided ones"; else bad "the comparison run: $faults line(s) break the rule in $count sources ($groups groups read): $(head -5 "$tmp/faults.txt")"; fi

  # One measure of a mode of the program (`$1`, empty for the plain number n), named `$2`: what it
  # gives for n grows by the same step from 10 000 to 20 000 and to 30 000 (a file that has a line
  # may give a part of its own, as the close of its last level); 20 000 take less than 3 times
  # 10 000 plus 300 ms; the peak of 20 000 is less than 2.5 times that of 10 000.
  run() { if [ -n "$1" ]; then timeout 120 "$t" "$1" "$2"; else timeout 120 "$t" "$2"; fi; }
  peak() {
    if [ -n "$1" ]; then "$t" "$1" "$2" > /dev/null 2>&1 & else "$t" "$2" > /dev/null 2>&1 & fi
    pid=$!
    top=0
    while kill -0 "$pid" 2> /dev/null; do
      v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
      case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
      sleep 0.01
    done
    wait "$pid"
    echo "$top"
  }
  measure() {
    t0=$(ms); a=$(run "$1" 10000 2>&1); t1=$(ms); b=$(run "$1" 20000 2>&1); t2=$(ms)
    c=$(run "$1" 30000 2>&1)
    small=$((t1 - t0)); large=$((t2 - t1))
    case $a in ''|*[!0-9]*) a=0 ;; esac
    case $b in ''|*[!0-9]*) b=0 ;; esac
    case $c in ''|*[!0-9]*) c=0 ;; esac
    if [ "$a" -gt 0 ] && [ "$b" -gt "$a" ] && [ $((c - b)) -eq $((b - a)) ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "$2: 20 000 take $large ms, 10 000 take $small ms ($a, $b and $c at 10 000, 20 000 and 30 000)"; else bad "speed of $2: 10 000 gave '$a' in $small ms, 20 000 gave '$b' in $large ms, 30 000 gave '$c' (at most 3 times plus 300 ms; growing by one step)"; fi
    p2=$(peak "$1" 10000); p4=$(peak "$1" 20000)
    if [ "$p2" -gt 0 ] && [ $((2 * p4)) -lt $((5 * p2)) ]; then ok "$2: the peak of 20 000 is $p4 KB, of 10 000 $p2 KB"; else bad "memory of $2: the peak of 20 000 is $p4 KB, of 10 000 $p2 KB (at most 2.5 times)"; fi
  }
  measure "" "lines ($unit)"
  while [ $# -ge 2 ]; do measure "$1" "$2"; shift 2; done
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    $held"
exit $failed
