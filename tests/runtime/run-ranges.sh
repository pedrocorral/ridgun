#!/bin/sh
# @seconds 300
# @tests TS-COMP-047
# aspect: result, speed, errors, neighbours
# The ranges and the turns of parallel work alone (tests/runtime/ranges.c says what of them): the runtime built of the sources of the tree and linked with that one file, so that a
# fault of it is seen with no compiler and no program between. Held to one processor, to two and with all of them. The runtime is a copy with calls put in, by which the file holds a
# thread between two of its steps. In `agents.ll`: beside the reading of the ranges in `rg_none_awake`; in `rg_worker_main` when a look has ended with nothing, after the step by
# which the worker is counted no more, before the sleep, and where a worker has slept for its grace; in `rg_work_ended` after the step by which a turn has ended; in `rg_worker_comes` before a worker is woken; in `rg_start`
# before the turn lies in the queue and after. In `ranges.ll`: in `rg_places_taken` when places are set apart for a worker, before it is at work, and where nothing was found; in `rg_range_offered` before the range is offered and after; when the last take is off the list of its
# range, when its thread has let the lock go, and at each turn of the look at the end of a range. In `rg_rc_dec` after the reading of a count. R8 to R23 run once more, each
# alone: on the runtime as it is, where it must hold, and on one with what it is there for left out, or two steps of it turned, where it must fail.
# Run from the repository root:  sh tests/runtime/run-ranges.sh      ends with 77 when cc is not here
set -u
ulimit -v 6000000
. tests/runtime/at_rest.sh
command -v cc > /dev/null 2>&1 || { echo "not run  ranges: cc is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r src/main/runtime "$tmp/runtime"
awk '/^define / { on = $0; sub(/^[^@]*@/, "", on); sub(/\(.*/, "", on) }
  on == "rg_none_awake" && /call i1 @rg_places_on_offer/ { print "  call void @unit_before()"; print; print "  call void @unit_after()"; put++; next }
  on == "rg_worker_main" && /call void @rg_pool_moved\(i64 1\)/ { print; print "  call void @unit_left()"; left++; next }
  on == "rg_work_ended" && /atomicrmw sub ptr @rg_jobs_active/ { print; print "  call void @unit_turn_ended()"; turns++; next }
  on == "rg_worker_main" && /@rg_idle_first\(i64 0, i64 %wa, i64 0, i64 %grace,/ { print "  call void @unit_sleeps()"; sleeps++ }
  on == "rg_start" && /call void @rg_turn_put\(/ { print "  call void @unit_offers(i64 1)"; print; print "  call void @unit_offers(i64 2)"; offers++; next }
  { print }
  on == "rg_worker_main" && /^rest:/ { print "  call void @unit_looked()"; looked++ }
  on == "rg_worker_main" && /^past:/ { print "  call void @unit_grace(i64 %me)"; graces++ }
  on == "rg_worker_comes" && /^entry:/ { print "  call void @unit_comes()"; comes++ }
  END { print "declare extern_weak void @unit_before()"; print "declare extern_weak void @unit_after()"; print "declare extern_weak void @unit_looked()"; print "declare extern_weak void @unit_left()"
        print "declare extern_weak void @unit_sleeps()"; print "declare extern_weak void @unit_grace(i64)"; print "declare extern_weak void @unit_comes()"
        print "declare extern_weak void @unit_offers(i64)"; print "declare extern_weak void @unit_turn_ended()"
        if (turns != 1 || put != 1 || left != 1 || sleeps != 1 || offers != 1 || looked != 1 || graces != 1 || comes != 1) exit 1 }' src/main/runtime/core/agents.ll > "$tmp/runtime/core/agents.ll" || {
  echo "FAIL  a worker looks, is called or sleeps otherwise than this test knows"; exit 1; }
awk '/^define i64 @rg_rc_dec\(/ { on = 1 }
  { print }
  on && /%c = load atomic i64, ptr %p/ { print "  call void @unit_count_read(i64 %a)"; read++; on = 0 }
  END { print "declare extern_weak void @unit_count_read(i64)"; if (read != 1) exit 1 }' src/main/runtime/core/threads.ll > "$tmp/runtime/core/threads.ll" || {
  echo "FAIL  a count goes down otherwise than this test knows"; exit 1; }
awk '/^define / { on = $0; sub(/^[^@]*@/, "", on); sub(/\(.*/, "", on) }
  on == "rg_places_taken" && /call i1 @rg_look_takes_places\(\)/ { print "  call void @unit_claims()"; claims++ }
  on == "rg_takes_awaited" && /call void @__rg_pal_yield\(\)/ { print "  call void @unit_end_looks()"; turns++ }
  on == "rg_range_offered" && /call void @rg_range_linked\(/ { linked = 1 }
  on == "rg_range_offered" && /call void @rg_places_shown\(/ { print "  call void @unit_offers(i64 2)"; offers++ }
  { print }
  on == "rg_places_taken" && /^no:/ { print "  call void @unit_nothing(i64 %counted)"; nothing++ }
  on == "rg_range_offered" && /^entry:/ { print "  call void @unit_offers(i64 1)"; offers++ }
  on == "rg_take_ended" && /call void @rg_put_seen\(i64 %from, i64 %older\)/ { print "  call void @unit_take_off()"; off++ }
  on == "rg_take_ended" && /call void @rg_unlock\(i64 %lock\)/ { print "  call void @unit_take_let()"; let++ }
  END { print "declare extern_weak void @unit_claims()"; print "declare extern_weak void @unit_nothing(i64)"; print "declare extern_weak void @unit_end_looks()"; print "declare extern_weak void @unit_take_off()"; print "declare extern_weak void @unit_take_let()"; print "declare extern_weak void @unit_offers(i64)"
        if (claims != 1 || nothing != 1 || turns != 1 || offers != 2 || !linked || off != 1 || let != 1) exit 1 }' src/main/runtime/core/ranges.ll > "$tmp/runtime/core/ranges.ll" || {
  echo "FAIL  a range is offered or ends otherwise than this test knows"; exit 1; }
counts_seen "$tmp/runtime/core/agents.ll" || { echo "FAIL  a word of the threads stands otherwise than this test knows"; exit 1; }
at_rest_made "$tmp/at_rest.o" || { echo "FAIL  at_rest.c is not built"; exit 1; }
made() {  # made <folder of the runtime> <part of the file, 0 for all> <the program>
  sh "$1/build-linux.sh" x86_64 "$tmp/rt.o" > "$tmp/log" 2>&1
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
  python3 -I tests/runtime/within.py 90 --words "$counts" "$@" "$tmp/ranges"; said=$?
  [ "$said" -eq 0 ] || { echo "FAIL  ranges, $what: ended with $said"; failed=1; }
}
allowed=$(sed -n 's/^Cpus_allowed_list:[[:space:]]*//p' /proc/self/status | tr ',' '\n' | awk -F- '{ for (i = $1; i <= (NF > 1 ? $2 : $1); i++) print i }')
one=$(echo "$allowed" | sed -n 1p); two=$(echo "$allowed" | sed -n 2p)
held "all processors" env
held "one processor" taskset -c "$one"
[ -z "$two" ] || held "two processors" taskset -c "$one,$two"
# Each part from R8 on, on a runtime with the one thing left out that it is there for: it must fail, or it proves nothing. On two processors, where R11, R15, R17 and R19 are seen
held_alone=" "
broken() {  # broken <part> <what is left out> <file of the runtime> <the awk that leaves it out, which ends with 1 when it is not there> [<another file> <its awk>]
  part=$1; out=$2; shift 2
  # A part that fails alone on the sound runtime fails for another reason than the one it is asked for, and shows nothing
  case $held_alone in *" $part "*) ;; *)
    made "$tmp/runtime" "$part" "$tmp/alone"; held_alone="$held_alone$part "
    timeout 90 taskset -c "$one,$two" "$tmp/alone" > "$tmp/said" 2>&1 || { echo "FAIL  R$part alone does not hold with nothing left out:"; cat "$tmp/said"; failed=1; };;
  esac
  rm -rf "$tmp/broken"; cp -r "$tmp/runtime" "$tmp/broken"
  while [ $# -gt 0 ]; do
    awk "/^define / { on = \$0; sub(/^[^@]*@/, \"\", on); sub(/\\(.*/, \"\", on) } $2" "$tmp/runtime/core/$1" > "$tmp/broken/core/$1" || { echo "FAIL  R$part: $out stands otherwise than this test knows"; failed=1; return; }
    shift 2
  done
  made "$tmp/broken" "$part" "$tmp/without"
  timeout 90 taskset -c "$one,$two" "$tmp/without" > "$tmp/said" 2>&1
  if grep -q "^FAIL  R$part " "$tmp/said"; then echo "ok    R$part fails without $out: $(grep "^FAIL  R$part " "$tmp/said" | sed 's/^FAIL  //')"; else echo "FAIL  R$part does not see that this is left out: $out:"; cat "$tmp/said"; failed=1; fi
}
if [ -n "$two" ]; then
  broken 8 "the last reading of the offers after a look" agents.ll 'on == "rg_worker_main" && /^rest:/ { rests = 1 }
    rests && /call void @rg_(turns_called|places_offered)\(\)/ { n++; next }
    { print }
    END { exit n != 2 }'
  broken 8 "the order of who stops looking: the word, then the offers" agents.ll 'on == "rg_worker_main" && /call void @rg_pool_moved\(i64 1\)/ { print "  call void @rg_turns_called()"; swap = 1; n++; next }
    swap && /call void @rg_turns_called\(\)/ { print "  call void @rg_pool_moved(i64 1)"; swap = 0; n++; next }
    { print }
    END { exit n != 2 }'
  broken 9 "the locked way of a count with two holders" threads.ll 'on == "rg_rc_dec" && /%sole = icmp eq i64 %c, 1/ { print "  %sole = icmp ne i64 %c, 0"; n++; next }
    { print }
    END { exit n != 1 }'
  broken 10 "the word of the thread of a range in its own record" ranges.ll 'on == "rg_take_ended" && /%none = and i1 %newest, %oldest/ { print "  %some = call i64 @rg_ld(i64 %la)"; print "  %none = icmp eq i64 %some, 0"; n++; next }
    { print }
    END { exit n != 1 }'
  broken 11 "the processor a thread lets go when it looks at the end of its range" agents.ll 'on == "rg_pool_work_to_end" && /ret i64 %d/ { print "  ret i64 0"; n++; next }
    on == "rg_end_sleeps" && /%d = sub i64 0, %e/ { print "  %d = call i64 @rg_pool_free_one()"; n++; next }
    { print }
    END { exit n != 2 }'
  # The word is read before the offer is written, and what it said then decides
  broken 12 "the order of who offers a range: the offer, then the word" ranges.ll 'on == "rg_places_shown" && /call void @rg_places_offered\(\)/ { print "  %se = call i1 @unit_word_said()"; print "  br i1 %se, label %calls, label %leaves"; print "calls:"; print
      print "  br label %leaves"; print "leaves:"; n++; next }
    { print }
    on == "rg_range_offered" && /^entry:/ { print "  call void @unit_word_read()"; n++ }
    END { print "declare void @unit_word_read()"; print "declare i1 @unit_word_said()"; exit n != 2 }' agents.ll '{ print }
    END { print "@unit_word = internal global i64 0"; print "define void @unit_word_read() {"; print "  %w = call i64 @rg_pool_now()"; print "  store i64 %w, ptr @unit_word"; print "  ret void"; print "}"
      print "define i1 @unit_word_said() {"; print "  %w = load i64, ptr @unit_word"; print "  %s = call i1 @rg_none_looks(i64 %w)"; print "  ret i1 %s"; print "}" }'
  broken 12 "the order of who starts a turn: the turn, then the word" agents.ll 'on == "rg_start" && /call void @unit_offers\(i64 1\)/ { print "  %we = call i64 @rg_pool_now()"; print "  %le = call i64 @rg_pool_looks(i64 %we)"; n++ }
    on == "rg_start" && /call void @rg_worker_called\(\)/ { print "  %te = call i64 @rg_turns_waiting()"; print "  %fe = icmp slt i64 %le, %te"; print "  br i1 %fe, label %calls, label %leaves"; print "calls:"; print
      print "  br label %leaves"; print "leaves:"; n++; next }
    { print }
    END { exit n != 2 }'
  broken 13 "the lock around the question how many are parked" agents.ll 'on == "rg_worker_main" && /call void @unit_grace\(i64 %me\)/ { print "  %had = call i64 @rg_records_count(ptr @rg_parked)"; print "  %limit = call i64 @rg_runs_at_once()"
      print "  %crowd = icmp sgt i64 %had, %limit"; print "  %keeps = select i1 %crowd, i64 0, i64 %had"; n++ }
    on == "rg_worker_main" && /@rg_records_leave\(.*i64 %most\)/ { sub(/i64 %most\)/, "i64 %keeps)"); n++ }
    { print }
    END { exit n != 2 }'
  broken 14 "how many stay" agents.ll 'on == "rg_worker_main" && /@rg_records_leave\(.*i64 %most\)/ { sub(/i64 %most\)/, "i64 0)"); n++ }
    { print }
    END { exit n != 1 }'
  broken 15 "the question whether a processor is free" agents.ll 'on == "rg_look_takes_places" && /%free = icmp sgt i64 %w, 0/ { sub(/i64 %w/, "i64 1"); n++ }
    { print }
    END { exit n != 1 }'
  broken 16 "the step out of the count of who takes a turn" agents.ll 'on == "rg_work_awaited" && /%d1 = call i64 @rg_pool_look_to_work\(\)/ { print "  %one = call i64 @rg_pool_free_one()"; print "  %d1 = sub i64 0, %one"; n++; next }
    { print }
    END { exit n != 1 }'
  broken 17 "the count raised by who calls, before it wakes" agents.ll '(on == "rg_places_called" || on == "rg_turns_called") && /@rg_pool_moved_from\(i64 %w, i64 -1\)/ { sub(/i64 -1\)/, "i64 0)"); n++ }
    { print }
    (on == "rg_places_called" || on == "rg_turns_called") && /call void @rg_worker_comes\(\)/ { print "  call void @rg_pool_moved(i64 -1)"; n++ }
    END { exit n != 4 }'
  broken 18 "the call for a turn when no processor is left" agents.ll 'on == "rg_turn_calls" && /%fewer = icmp slt i64 %l, %t/ { print "  %more = icmp slt i64 %l, %t"; print "  %room = call i1 @rg_none_looks(i64 %w)"; print "  %fewer = and i1 %more, %room"; n++; next }
    { print }
    END { exit n != 1 }'
  broken 20 "the order of who takes: the places, then the step to work" ranges.ll 'on == "rg_places_taken" && /^locked:/ { print "locked:"; print "  %early = mul i64 %counted, -1099511627775"; print "  %e0 = atomicrmw add ptr @rg_pool, i64 %early seq_cst"; n++; next }
    on == "rg_places_taken" && /%may = call i1 @rg_look_takes_places\(\)/ { print "  %may = icmp eq i64 0, 0"; n++; next }
    on == "rg_places_taken" && /^no:/ { print; print "  %was = phi i64 [ 0, %entry ], [ 1099511627775, %none ]"; n++; next }
    { print }
    on == "rg_places_taken" && /call void @unit_nothing/ { print "  %again = mul i64 %counted, %was"; print "  %a0 = atomicrmw add ptr @rg_pool, i64 %again seq_cst"; n++ }
    END { print "@rg_pool = external global i64"; exit n != 4 }'
  broken 20 "the lock held from where places are set apart until they are given back" ranges.ll 'on == "rg_places_taken" && /call void @unit_claims\(\)/ { print "  call void @rg_unlock(i64 %lock)"; print; print "  call void @rg_lock(i64 %lock)"; n++; next }
    { print }
    END { exit n != 1 }'
  broken 19 "the processor held for the time of a watch" agents.ll 'on == "rg_places_watched" && /call void @__rg_pal_spin\(\)/ { sub(/spin/, "yield"); n++ }
    { print }
    END { exit n != 1 }'
  broken 21 "the question whether the places still lie there" agents.ll 'on == "rg_places_called" && /%any = call i1 @rg_places_on_offer\(i64 %taken\)/ { print "  %any = icmp eq i64 0, 0"; n++; next }
    { print }
    END { exit n != 1 }'
  broken 22 "that a ring is a call" ranges.ll 'on == "rg_places_shown" && /call void @rg_bell_rung/ { print; print "  call void @rg_places_called(i64 0)"; n++; next }
    { print }
    END { print "declare void @rg_places_called(i64)"; exit n != 1 }'
  broken 23 "the one step that says whether the last turn ended and whether somebody waits" agents.ll 'on == "rg_work_ended" && /%last = icmp eq i64 %o, 3/ { print "  %left = icmp ult i64 %o, 4"
      print "  %later = load atomic i64, ptr @rg_jobs_active seq_cst, align 8"; print "  %b = and i64 %later, 1"; print "  %waits = icmp ne i64 %b, 0"; print "  %last = and i1 %left, %waits"; n++; next }
    { print }
    END { exit n != 1 }'
fi
# The steps of a group of lines, in every order (group_steps.py): right as they are written, and wrong without the barrier of who takes, so that the model is known to see that fault.
if command -v python3 > /dev/null 2>&1; then
  for w in "2 1 1 -" "3 1 1 2:0" "3 1 1 1:0" "4 1 1 1:0,2:0" "3 1 2 -"; do
    timeout 60 python3 -I tests/runtime/group_steps.py $w || { echo "FAIL  the steps of a group: $w"; failed=1; }
  done
  for w in "3 1 1 2:0 no-barrier" "3 1 1 2:0 no-fence" "2 2 1 - early" "3 1 2 - no-anew"; do
    if timeout 60 python3 -I tests/runtime/group_steps.py $w > /dev/null; then echo "FAIL  the steps of a group are not found wrong: $w"; failed=1; fi
  done
  # That nothing of a thread can begin is written and taken back: no line that may begin stays hidden, and one does in some order when a step is left out.
  for w in ends offers; do timeout 60 python3 -I tests/runtime/hidden_steps.py $w || { echo "FAIL  what is written of the groups of a thread: $w"; failed=1; }; done
  for w in "ends no-mark" "ends no-again" "ends no-fence" "ends mark-first" "offers count-first"; do
    if timeout 60 python3 -I tests/runtime/hidden_steps.py $w > /dev/null; then echo "FAIL  what is written of the groups of a thread with $w is not found wrong"; failed=1; fi
  done
  # Who is called for a group on offer: somebody in every order, and nobody in some without the barrier before the offers are read.
  for w in waits found watched parks takes; do
    timeout 60 python3 -I tests/runtime/called_steps.py $w || { echo "FAIL  who is called for a group on offer: $w"; failed=1; }
    if timeout 60 python3 -I tests/runtime/called_steps.py $w no-barrier > /dev/null; then echo "FAIL  who is called for a group without a barrier is not found wrong: $w"; failed=1; fi
  done
  # A thread leaves the list of those with something on offer by its own hand: taken off by who looks, its group is lost in some order.
  timeout 60 python3 -I tests/runtime/listed_steps.py || { echo "FAIL  who leaves the list of the threads with offers"; failed=1; }
  if timeout 60 python3 -I tests/runtime/listed_steps.py taken-off > /dev/null; then echo "FAIL  a thread taken off the list by another is not found wrong"; failed=1; fi
  # A thread that waits for a line always goes on, and sleeps for ever in some order when a step of it is left out.
  timeout 60 python3 -I tests/runtime/waiting_steps.py || { echo "FAIL  a thread that waits for a line"; failed=1; }
  timeout 60 python3 -I tests/runtime/waiting_steps.py leaves || { echo "FAIL  a thread that waits for a line while one that looked leaves"; failed=1; }
  if timeout 60 python3 -I tests/runtime/waiting_steps.py leaves no-own > /dev/null; then echo "FAIL  a thread that waits for a line, with no fence of who ends it, is not found wrong"; failed=1; fi
  for w in no-barrier no-fence no-again; do
    if timeout 60 python3 -I tests/runtime/waiting_steps.py $w > /dev/null; then echo "FAIL  a thread that waits for a line with $w is not found wrong"; failed=1; fi
  done
fi
[ "$failed" -eq 0 ] && echo "all checks of ranges passed"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
