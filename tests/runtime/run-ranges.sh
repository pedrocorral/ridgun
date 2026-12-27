#!/bin/sh
# @seconds 300
# @tests TS-COMP-047
# aspect: result, speed, errors, neighbours
# The ranges of parallel work alone (tests/runtime/ranges.c says what of them): the runtime built of the sources of the tree and linked with that one file, so that a
# fault of it is seen with no compiler and no program between. Held to one processor, to two and with all of them. The runtime is a copy with fourteen calls
# put in: two beside the reading of the ranges in `rg_none_awake`, by which the file holds the last thread to sleep between its two readings; and two in
# `rg_worker_main`, when a look has ended with nothing and before the sleep, by which it holds a worker there; and one in `rg_rc_dec`, after
# the reading of a count, by which it holds a thread there; one before a worker called gives way and says that it looks, one after it has said so; one where a thread started with a turn begins; one when a worker has read how many have nothing to do, and two about the step by which it ends; and three in `ranges.ll`: when the last take
# is off the list of its range, when its thread has let the lock go, and at each turn of the look at the end of a range. R8 to R17 run once more, each on a
# runtime with what it is there for left out, and must fail.
# Run from the repository root:  sh tests/runtime/run-ranges.sh      ends with 77 when cc is not here
set -u
ulimit -v 6000000
. tests/runtime/at_rest.sh
command -v cc > /dev/null 2>&1 || { echo "not run  ranges: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r src/main/runtime "$tmp/runtime"
awk '/^define void @rg_none_awake\(/ { on = 1 }
  on && /call i1 @rg_places_on_offer/ { print "  call void @unit_before()"; print; print "  call void @unit_after()"; put++; next }
  on && /^}/ { on = 0 }
  /^define void @rg_worker_main\(/ { works = 1 }
  works && /%e = cmpxchg ptr %stp, i32 6, i32 1/ { print "  call void @unit_looked()"; looked++ }
  works && /^comes:/ { print; print "  call void @unit_answers()"; answers++; next }
  works && /%cok = extractvalue/ { print; print "  %unit_said = zext i1 %cok to i64"; print "  %unit_looking = load atomic i64, ptr @rg_looking seq_cst, align 8"
                                   print "  call void @unit_says(i64 %unit_said, i64 %unit_looking, ptr %stp)"; says++; next }
  works && /^starts:/ { print; print "  call void @unit_starts(ptr %stp)"; starts++; next }
  works && /%lv = cmpxchg ptr %stp, i32 1, i32 0/ { print "  call void @unit_ends(i64 2, ptr %stp)"; ends++ }
  works && /%many = icmp sgt i64 %ni, %most/ { print "  call void @unit_counted(i64 %ni, i64 %most)"; counted++ }
  works && /call void @rg_heap_leave\(\)/ { print "  call void @unit_ends(i64 1, ptr %stp)"; ends++ }
  works && /@rg_idle_wait\(i64 %sta, i64 1, i64 -1\)/ { print "  call void @unit_sleeps()"; sleeps++ }
  works && /^}/ { works = 0 }
  { print }
  END { print "declare extern_weak void @unit_before()"; print "declare extern_weak void @unit_after()"; print "declare extern_weak void @unit_looked()"; print "declare extern_weak void @unit_sleeps()"
        print "declare extern_weak void @unit_answers()"; print "declare extern_weak void @unit_ends(i64, ptr)"; print "declare extern_weak void @unit_counted(i64, i64)"
        print "declare extern_weak void @unit_says(i64, i64, ptr)"
        print "declare extern_weak void @unit_starts(ptr)"
        if (put != 1 || starts != 1 || looked != 1 || sleeps != 1 || answers != 1 || says != 1 || ends != 2 || counted != 1) exit 1 }' src/main/runtime/core/agents.ll > "$tmp/runtime/core/agents.ll" || {
  echo "FAIL  a thread goes to sleep otherwise than this test knows"; exit 1; }
awk '/^define i64 @rg_rc_dec\(/ { on = 1 }
  { print }
  on && /%c = load atomic i64, ptr %p/ { print "  call void @unit_count_read(i64 %a)"; read++; on = 0 }
  END { print "declare extern_weak void @unit_count_read(i64)"; if (read != 1) exit 1 }' src/main/runtime/core/threads.ll > "$tmp/runtime/core/threads.ll" || {
  echo "FAIL  a count goes down otherwise than this test knows"; exit 1; }
awk '/^define void @rg_take_ended\(/ { ends = 1 }
  /^define i64 @rg_range_ended\(/ { looks = 1 }
  looks && /call void @__rg_pal_spin\(\)/ { print "  call void @unit_end_looks()"; turns++ }
  { print }
  ends && /call void @rg_put_seen\(i64 %from, i64 %older\)/ { print "  call void @unit_take_off()"; off++ }
  ends && /call void @rg_unlock\(i64 %lock\)/ { print "  call void @unit_take_let()"; let++ }
  /^}/ { ends = 0; looks = 0 }
  END { print "declare extern_weak void @unit_end_looks()"; print "declare extern_weak void @unit_take_off()"; print "declare extern_weak void @unit_take_let()"
        if (turns != 1 || off != 1 || let != 1) exit 1 }' src/main/runtime/core/ranges.ll > "$tmp/runtime/core/ranges.ll" || {
  echo "FAIL  a range ends otherwise than this test knows"; exit 1; }
counts_seen "$tmp/runtime/core/agents.ll" || { echo "FAIL  a count of threads stands otherwise than this test knows"; exit 1; }
at_rest_made "$tmp/at_rest.o" || { echo "FAIL  at_rest.c is not built"; exit 1; }
made() {  # made <folder of the runtime> <part of the file, 0 for all> <the program>
  sh "$1/build-linux-x86_64.sh" "$tmp/rt.o" > "$tmp/log" 2>&1
  [ -s "$tmp/rt.o" ] || { echo "FAIL  the runtime is not built"; cat "$tmp/log"; exit 1; }
  cc -O2 -Wall -Werror -DONLY="$2" -ffreestanding -fno-stack-protector -fPIC -mno-sse -c tests/runtime/ranges.c -o "$tmp/ranges.o" || { echo "FAIL  ranges.c is not built"; exit 1; }
  ld -T tests/runtime/program.lds "$tmp/ranges.o" "$tmp/at_rest.o" "$tmp/rt.o" -o "$3" || { echo "FAIL  not linked"; exit 1; }
  rm "$tmp/rt.o"
}
made "$tmp/runtime" 0 "$tmp/ranges"
failed=0
held() {  # held <text> <command to hold it>
  what=$1; shift
  echo "      $what"
  timeout 90 "$@" "$tmp/ranges"; said=$?
  [ "$said" -eq 0 ] || { echo "FAIL  ranges, $what: ended with $said"; failed=1; }
}
allowed=$(sed -n 's/^Cpus_allowed_list:[[:space:]]*//p' /proc/self/status | tr ',' '\n' | awk -F- '{ for (i = $1; i <= (NF > 1 ? $2 : $1); i++) print i }')
one=$(echo "$allowed" | sed -n 1p); two=$(echo "$allowed" | sed -n 2p)
held "all processors" env
held "one processor" taskset -c "$one"
[ -z "$two" ] || held "two processors" taskset -c "$one,$two"
# R8 to R17 each on a runtime with the one thing left out that it is there for: each must fail, or it proves nothing. On two processors, where R11 is seen
broken() {  # broken <part> <file of the runtime> <what is left out> <the awk that leaves it out, which ends with 1 when it is not there>
  rm -rf "$tmp/broken"; cp -r "$tmp/runtime" "$tmp/broken"
  awk "$4" "$tmp/runtime/core/$2" > "$tmp/broken/core/$2" || { echo "FAIL  R$1: $3 stands otherwise than this test knows"; failed=1; return; }
  made "$tmp/broken" "$1" "$tmp/without"
  timeout 90 taskset -c "$one,$two" "$tmp/without" > "$tmp/said" 2>&1
  if grep -q "^FAIL  R$1 " "$tmp/said"; then echo "ok    R$1 fails without $3: $(grep "^FAIL  R$1 " "$tmp/said" | sed 's/^FAIL  //')"; else echo "FAIL  R$1 does not see that $3 is left out:"; cat "$tmp/said"; failed=1; fi
}
if [ -n "$two" ]; then
  broken 8 agents.ll "the call to a looker as a look ends" '/call void @rg_worker_rests\(i64 %me\)/ { rests = 1 }
    rests && /call void @rg_looker_called\(\)/ { rests = 0; out++; next }
    { print }
    END { exit out != 1 }'
  broken 9 threads.ll "the locked way of a count with two holders" '/^define i64 @rg_rc_dec\(/ { on = 1 }
    on && /%sole = icmp eq i64 %c, 1/ { print "  %sole = icmp ne i64 %c, 0"; out++; on = 0; next }
    { print }
    END { exit out != 1 }'
  broken 10 ranges.ll "the state of the thread of a range in its own record" '/^define void @rg_take_ended\(/ { on = 1 }
    on && /%none = and i1 %newest, %oldest/ { print "  %some = call i64 @rg_ld(i64 %la)"; print "  %none = icmp eq i64 %some, 0"; out++; next }
    { print }
    END { exit out != 1 }'
  broken 11 agents.ll "the run a thread lets go when it looks at the end of its range" '/^define void @rg_end_(looks|runs)\(/ { on = 1 }
    /^define void @rg_end_sleeps\(/ { sleeps = 1 }
    on && sub(/i64 4294967295 seq_cst/, "i64 0 seq_cst") { out++ }
    sleeps && sub(/i64 1 seq_cst/, "i64 4294967296 seq_cst") { out++ }
    /^}/ { on = 0; sleeps = 0 }
    { print }
    END { exit out != 3 }'
  broken 12 agents.ll "the time after which a call has no answer" '/%soon = icmp slt i64 %for, %answer/ { print "  %soon = icmp sge i64 %for, 0"; out++; next }
    { print }
    END { exit out != 1 }'
  broken 13 agents.ll "the count of those with nothing to do lowered before a worker ends" '/%nl = sub i64 %ni, 1/ { sub(/%ni, 1/, "%ni, 0"); out++ }
    /%i4 = atomicrmw add ptr @rg_idle, i64 1/ { sub(/i64 1/, "i64 0"); out++ }
    /call void @rg_region_left\(/ { print "  %i3 = atomicrmw sub ptr @rg_idle, i64 1 seq_cst"; out++ }
    { print }
    END { exit out != 3 }'
  broken 14 agents.ll "the one step from the count a worker saw to one less" '/%ln = cmpxchg ptr @rg_idle, i64 %ni/ { print "  %ln = atomicrmw sub ptr @rg_idle, i64 1 seq_cst"; out++; next }
    /%lnok = extractvalue/ { print "  %lnok = icmp sge i64 %ln, 0"; out++; next }
    { print }
    END { exit out != 2 }'
  broken 15 agents.ll "the count of those that look raised before a worker says so" '/^define .*@rg_look_comes\(/ { comes = 1 }
    comes && /call void @rg_look_begun\(\)/ { comes = 0; out++; next }
    /^define void @rg_worker_main\(/ { works = 1 }
    { print }
    works && /^look:/ { print "  call void @rg_look_begun()"; works = 0; out++ }
    END { exit out != 2 }'
  broken 16 agents.ll "the look as the one way of a worker that said that it looks" '/br i1 %cok, label %look, label %ended/ { sub(/%look/, "%wait"); out++ }
    { print }
    /switch i32 %st, label %rest \[ i32 2, label %comes/ { print "    i32 6, label %look"; out++ }
    END { exit out != 2 }'
  broken 17 threads.ll "what a thread was started for" '/%for = select i1 %seeks, i32 3, i32 4/ { sub(/i32 4/, "i32 3"); out++ }
    { print }
    END { exit out != 1 }'
  broken 17 agents.ll "the count of those with nothing to do lowered as one is given a turn" '/^define internal void @rg_turn_put\(/ { on = 1 }
    on && /%i = atomicrmw sub ptr @rg_idle, i64 1/ { sub(/i64 1/, "i64 0"); out++; on = 0 }
    { print }
    END { exit out != 1 }'
  # Nobody waits for the time in which a call is answered: with ten seconds of it a call holds others back only while the worker called is on its way by its state
  awk '/^define .*@rg_answer_ns\(/ { on = 1 }
    on && /ret i64/ { print "  ret i64 10000000000"; out++; on = 0; next }
    { print }
    END { exit out != 1 }' "$tmp/runtime/core/agents.ll" > "$tmp/agents.ll" || { echo "FAIL  the time of an answer stands otherwise than this test knows"; exit 1; }
  cp "$tmp/agents.ll" "$tmp/runtime/core/agents.ll"
  for part in 8 13; do
    made "$tmp/runtime" $part "$tmp/patient"
    timeout 90 taskset -c "$one,$two" "$tmp/patient" > "$tmp/said" 2>&1
    if grep -q "^ok    R$part " "$tmp/said"; then echo "ok    R$part with ten seconds to answer a call"; else echo "FAIL  R$part with ten seconds to answer a call:"; cat "$tmp/said"; failed=1; fi
  done
  broken 8 agents.ll "the state of the worker last called" '/^define .*@rg_called_comes\(/ { on = 1 }
    on && /switch i32 %s, label %no/ { sub(/label %no/, "label %way"); out++; on = 0 }
    { print }
    END { exit out != 1 }'
fi
[ "$failed" -eq 0 ] && echo "all checks of ranges passed"
exit "$failed"
