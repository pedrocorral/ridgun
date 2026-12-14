#!/bin/sh
# @tests TS-COMP-056
# aspect: result, errors, neighbours, targets, speed, memory, context
# Stage 1b of the reading (front/read/layout, 04 and 08 step 1): the tokens of one file with the
# made tokens of one off-side rule, beside its unit checks (src/test/ridgun/test layout.ridgun):
#   result, errors, neighbours: the unit checks pass (clauses, blocks, lists of options, groups,
#            lines that go on, the breaks before a close, tabs; the faults of FR-COMP-048 AC-1, AC-2,
#            AC-3, AC-5 and of FR-COMP-041 points 7 and 9);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   the comparison run (08 step 1, FR-COMP-048 AC-6): every source of the compiler and of the
#            suites lays out with no diagnostic, but the cases that must not build
#            (`expect-build-error`);
#   context: the libraries of .stable/deps, the path other projects get them by, are part of the
#            comparison run; the unit checks hold a program with agents;
#   speed:   n lines nested four deep are laid out in time that grows as n: 20 000 lines take less
#            than 3 times 10 000, plus 300 ms;
#   memory:  the peak resident memory of 20 000 lines is less than 2.5 times that of 10 000.
# Run from the repository root:  sh tests/runtime/run-layout.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/layout.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    layout: $1"; }
bad() { echo "FAIL  layout: $1"; failed=1; }
src="$repo/src/test/ridgun/test layout.ridgun"
ms() { echo $(( $(date +%s%N) / 1000000 )); }

for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "$src" -o "$tmp/t-$target" --quiet --target "$target" > "$tmp/$target.log" 2>&1
  out=$(timeout 60 "$tmp/t-$target" 2>&1)
  if [ "$out" = "[PASS] test layout" ]; then ok "the unit checks pass ($target)"; else bad "the unit checks ($target): $(head -c 300 "$tmp/$target.log") $out"; fi
done

t=$tmp/t-x86_64-linux
if [ -x "$t" ]; then
  # The comparison run: the sources that must build, in groups of 100 paths.
  { find src tests -name '*.ridgun'; find .stable/deps -maxdepth 1 -name '*.ridgunlib'; echo build.ridgun; } | sort | while IFS= read -r f; do
    grep -q 'expect-build-error' "$f" || printf '%s\0' "$f"
  done > "$tmp/files"
  count=$(tr -cd '\0' < "$tmp/files" | wc -c)
  xargs -0 -n 100 timeout 300 "$t" files < "$tmp/files" > "$tmp/cmp.txt" 2>&1
  faults=$(grep -v 'fault(s)$' "$tmp/cmp.txt" | wc -l)
  groups=$(grep -c 'fault(s)$' "$tmp/cmp.txt")
  if [ "$count" -gt 0 ] && [ "$faults" -eq 0 ] && [ "$groups" -eq $(( (count + 99) / 100 )) ]; then ok "the $count sources that must build lay out with no diagnostic"; else bad "the comparison run: $faults line(s) break the rule in $count sources ($groups groups read): $(grep -v 'fault(s)$' "$tmp/cmp.txt" | head -5)"; fi

  # The tokens grow as the lines: 10 000 lines more give as many tokens more, at 10 000 and at
  # 20 000 (a file that has a line has tokens of its own, as the close of its last level).
  t0=$(ms); a=$(timeout 120 "$t" 10000 2>&1); t1=$(ms); b=$(timeout 120 "$t" 20000 2>&1); t2=$(ms)
  c=$(timeout 120 "$t" 30000 2>&1)
  small=$((t1 - t0)); large=$((t2 - t1))
  case $a in ''|*[!0-9]*) a=0 ;; esac
  case $b in ''|*[!0-9]*) b=0 ;; esac
  case $c in ''|*[!0-9]*) c=0 ;; esac
  if [ "$a" -gt 0 ] && [ "$b" -gt "$a" ] && [ $((c - b)) -eq $((b - a)) ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "20 000 lines take $large ms, 10 000 take $small ms ($a, $b and $c tokens at 10 000, 20 000 and 30 000)"; else bad "speed: 10 000 lines gave '$a' tokens in $small ms, 20 000 gave '$b' in $large ms, 30 000 gave '$c' (at most 3 times plus 300 ms; the tokens grow as the lines)"; fi
  peak() {
    "$t" "$1" > /dev/null 2>&1 &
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
  p2=$(peak 10000); p4=$(peak 20000)
  if [ "$p2" -gt 0 ] && [ $((2 * p4)) -lt $((5 * p2)) ]; then ok "the peak of 20 000 lines is $p4 KB, of 10 000 $p2 KB"; else bad "memory: the peak of 20 000 lines is $p4 KB, of 10 000 $p2 KB (at most 2.5 times)"; fi
else
  bad "no build to measure"
fi

[ "$failed" -eq 0 ] && echo "ok    the layout places every line by one off-side rule in one pass"
exit $failed
