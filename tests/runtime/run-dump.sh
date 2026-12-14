#!/bin/sh
# @tests TS-COMP-059
# aspect: result, errors, neighbours, speed, memory, context
# `ridgunc dump --stage N FILE` (01 §7, T1; 08 step 1f): the file read to stage N and printed by
# the printer of its type, then its diagnostics, sorted, once.
#   result:    stage 2 prints S, each node followed by the bytes of its span, then the places of
#              the comments;
#   errors:    a file with a fault prints its tree and the diagnostic at its line and column, with
#              status 1; a stage that has no dump is refused with the stages that have one, and a
#              line without its stage or file is refused, each with status 2;
#   neighbours: a file with no comment prints the line of the comments empty;
#   speed:     n lines of items are dumped in time that grows as n: 20 000 lines take less than 3
#              times 10 000, plus 300 ms; 10 000 lines more give as many items more;
#   memory:    the peak resident memory of 20 000 lines is less than 2.5 times that of 10 000;
#   context:   every source of the reader of step 1 (front/read) is dumped with status 0.
# Run from the repository root:  sh tests/runtime/run-dump.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/dump.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    dump: $1"; }
bad() { echo "FAIL  dump: $1"; failed=1; }
ms() { echo $(( $(date +%s%N) / 1000000 )); }

# result
printf 't x =  f x[1]\n-- c\n' > "$tmp/a.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 2 a.ridgun 2>&1); rc=$?
want='{(t@0-1 x@2-3)@0-3 = (f@7-8 x@9-10@[(#1@11-12)@11-12]@9-13)@7-13}@0-13
-- comments @14-18'
if [ "$rc" -eq 0 ] && [ "$got" = "$want" ]; then ok "stage 2 prints S with the place of each node and of each comment"; else bad "stage 2 of a clause with an index and a comment: status $rc, got '$got'"; fi

# neighbours
printf 't =  1\n' > "$tmp/n.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 2 n.ridgun 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ "$got" = '{(t@0-1)@0-1 = (#1@5-6)@5-6}@0-6
-- comments' ]; then ok "a file with no comment prints the line of the comments empty"; else bad "a file with no comment: status $rc, got '$got'"; fi

# errors
printf 't =  (a\n' > "$tmp/b.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 2 b.ridgun 2>&1); rc=$?
case $got in *'syntax error at b.ridgun:1:8: `)` is missing'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 1 ] && [ "$said" -eq 1 ]; then ok "a file with a fault prints the diagnostic at its line and column, with status 1"; else bad "a group never closed: status $rc, got '$got'"; fi
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 9 a.ridgun 2>&1); rc=$?
case $got in *'stage 9 has no dump; the stages that have one: 2'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 2 ] && [ "$said" -eq 1 ]; then ok "a stage with no dump is refused with the stages that have one, status 2"; else bad "stage 9: status $rc, got '$got'"; fi
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump a.ridgun 2>&1); rc=$?
case $got in *'ridgunc dump --stage <n> <file.ridgun>'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 2 ] && [ "$said" -eq 1 ]; then ok "a line without its stage is refused with the form of the command, status 2"; else bad "no stage: status $rc, got '$got'"; fi

# context
n=0; bads=""
for f in src/main/ridgun/lib/front/read/*.ridgun; do
  n=$((n + 1))
  timeout 60 "$ridgunc" dump --stage 2 "$f" > "$tmp/ctx.txt" 2>&1 || bads="$bads $f"
done
if [ "$n" -gt 0 ] && [ -z "$bads" ]; then ok "the $n sources of front/read are dumped with status 0"; else bad "sources of front/read dumped with a fault:$bads"; fi

# speed and memory: n lines, five to an item.
lines() {
  awk -v n="$1" 'BEGIN { for (i = 1; i <= n / 5; i++) {
    print "-- item " i
    print "fn :: f" i " Int => Int"
    print "      f" i " x ="
    print "        y = x + " i
    print "        \"v{y} w\" + (g y)" } }' > "$tmp/l$1.ridgun"
}
items() { grep -o '{fn::' | wc -l; }
for k in 10000 20000 30000; do lines $k; done
t0=$(ms); a=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l10000.ridgun" | items); t1=$(ms)
b=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l20000.ridgun" | items); t2=$(ms)
c=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l30000.ridgun" | items)
small=$((t1 - t0)); large=$((t2 - t1))
if [ "$a" -gt 0 ] && [ $((c - b)) -eq $((b - a)) ] && [ "$b" -gt "$a" ] && [ "$large" -lt $((3 * small + 300)) ]; then ok "lines: 20 000 take $large ms, 10 000 take $small ms ($a, $b and $c items)"; else bad "speed: 10 000 gave $a items in $small ms, 20 000 gave $b in $large ms, 30 000 gave $c (at most 3 times plus 300 ms; growing by one step)"; fi
peak() {
  "$ridgunc" dump --stage 2 "$tmp/l$1.ridgun" > /dev/null 2>&1 &
  pid=$!; top=0
  while kill -0 "$pid" 2> /dev/null; do
    v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
    case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    sleep 0.01
  done
  wait "$pid"; echo "$top"
}
p2=$(peak 10000); p4=$(peak 20000)
if [ "$p2" -gt 0 ] && [ $((2 * p4)) -lt $((5 * p2)) ]; then ok "lines: the peak of 20 000 is $p4 KB, of 10 000 $p2 KB"; else bad "memory: the peak of 20 000 is $p4 KB, of 10 000 $p2 KB (at most 2.5 times)"; fi

[ "$failed" -eq 0 ] && echo "ok    ridgunc dump prints a file read to a stage by the printer of its type"
exit $failed
