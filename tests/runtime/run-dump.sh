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
#   speed:     n lines of items are dumped in time that grows as n, from n = 4 000
#              (tests/runtime/growth.sh: the instructions at n, 2n and 3n, the second step under 1.2
#              times the first); 10 000 lines more give as many items more;
#   memory:    the peak resident memory, by the same rule, from n = 20 000 (runs of seconds, where a
#              structure that grows by doubling leaves even steps), read when the run ends;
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
. "$PWD/tests/runtime/growth.sh"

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
a=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l10000.ridgun" | items)
b=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l20000.ridgun" | items)
c=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l30000.ridgun" | items)
if [ "$a" -gt 0 ] && [ $((c - b)) -eq $((b - a)) ] && [ "$b" -gt "$a" ]; then ok "lines: $a, $b and $c items at 10 000, 20 000 and 30 000"; else bad "result: 10 000 gave $a items, 20 000 gave $b, 30 000 gave $c (growing by one step)"; fi
each() { exec $under "$ridgunc" dump --stage 2 "$tmp/l$1.ridgun"; }
for k in 4000 8000 12000 40000 60000; do lines $k; done
if grows "instructions each" 4000 500000000; then ok "lines, instructions: $grown"; else bad "speed of lines, in instructions: $grown"; fi
if grows "peak_kb each" 20000 4096; then ok "lines, peak in KB: $grown"; else bad "memory of lines, in KB: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    ridgunc dump prints a file read to a stage by the printer of its type"
exit $failed
