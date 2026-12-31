#!/bin/sh
# @tests TS-VM-005
# aspect: speed, memory
# What a small block costs a thread does not depend on how much the thread holds (FR-COMP-047 points 9, 12 and 13; FINDINGS
# E844). Instructions, and no clock: tests/runtime/counted.py counts every thread of the program on one processor.
#   freed by another   a thread makes texts of 2 600 bytes, each a block of 4 096, the largest a run holds, and another frees
#                      them, 10 000 a round, while the first holds 8 000 such texts (32 runs of the allocator) and then
#                      128 000 (some 500): the instructions of a text, between 20 rounds and 60. What is held is read after the
#                      last round, else it is let go before the first;
#   made and kept      the instructions of a text a thread makes and keeps, from 8 000 kept to 16 000 and from 64 000 to
#                      128 000: the list that holds them grows once in each;
#   made in gaps       of 8 000 texts and of 128 000 one in five is kept, so every run has free blocks and none is free: the
#                      instructions of a text made after, which takes the free blocks run by run, between an eighth as many
#                      as were made first and five eighths.
#   a turn beside      an agent answers 2 000 and 12 000 messages while the steps of 20 others sleep, and then of 500: the
#                      instructions of a message, between the two. A thread is found by what it has, not among all there are (E848).
#   a message kept     95 messages and then 4 095 wait in the mailbox of an agent, as many as the room of its queue holds, and its
#                      step sends it one more for each it takes: the instructions of a message, between 2 000 and 12 000.
#                      A queue that moved what waits whenever one place was free took four times as many.
# Each count is the least of three. The larger may take 2 instructions a text more than the smaller, which is what the
# counts of the same program differ by, and no more: a look over every run of the thread, one for each run it fills, reads
# some 470 headers more for its 255 texts. A message may take a fifth more beside 500 threads than beside 20: a worker looks
# for work for a time and not for a count, so its instructions are not the same each run; a look over the threads reads 480 more.
# Run from the repository root:  sh tests/runtime/run-block-cost.sh        RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/blockcost.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
cat > main.ridgun <<'RIDGUN_BLOCKS'
fn :: texts String Int [String] => [String]
      texts base n acc =
        | n <= 0 => acc
        | otherwise => texts base (n - 1) (acc :: [base + "{n % 10}"])

fn :: grown Int String => String
      grown 0 s =  s
      grown k s =  grown (k - 1) (s + s)

fn :: lengths [String] => Int
      lengths xs =  xs fold (acc s => acc + (str len s)) 0

fn :: rounds (Agent [String] Int) String Int Int => Int
      rounds _ _ 0 acc =  acc
      rounds a base n acc =
        read = ask (texts base 10000 []) to a
        rounds a base (n - 1) (acc + read)

fn :: asked [String] => Int Int Int
      asked (_:k:n:g:_) =  (str to int k, str to int n, str to int g)
      asked _ =  (0, 0, 0)

fn :: main => ()
      main =
        base = str slice (grown 12 "x") 0 2599
        kept, n, gaps = asked (cli args)
        held = (texts base kept []) filter (s => gaps == 0 or (str char at s 2599) < 50)
        more = texts base gaps []
        a = agent lengths
        got = (rounds a base n 0) / 26000000
        echo got (((lengths held) + (lengths more)) / 2600)
RIDGUN_BLOCKS

cat > turns.ridgun <<'RIDGUN_TURNS'
fn :: slow Int => Int
      slow n =
        sys sleep ms 2500 -> ()
        n

fn :: taker (Reply Int) Int => Int
      taker r m =  (receive from r) + m

fn :: added Int Int => Int
      added s n =  s + n

fn :: upto Int [Int] => [Int]
      upto n acc =
        | n <= 0 => acc
        | otherwise => upto (n - 1) (acc :: [n])

fn :: asks (Agent Int Int) Int Int => Int
      asks _ 0 got =  got
      asks a n _ =  asks a (n - 1) (ask n to a)

fn :: asked [String] => Int Int
      asked (_:k:n:_) =  (str to int k, str to int n)
      asked _ =  (0, 0)

fn :: main => ()
      main =
        others, n = asked (cli args)
        one = send 1 to (agent slow)
        rs = (upto others []) map (k => send k to (agent (taker one)))
        sys sleep ms 500 -> ()
        a = agent added 0
        got = asks a n 0
        echo n others (list len rs)
RIDGUN_TURNS

cat > waits.ridgun <<'RIDGUN_WAITS'
idem :: counter => SinkAgent Int Int
        counter =  agent sink tick (-1)

fn :: tick Int Int => Int
      tick left m =
        | left < 0 => filled (m / 10000000) (m % 10000000)
        | left == 0 => 0
        | otherwise => again left

fn :: filled Int Int => Int
      filled waiting rounds =
        sends waiting
        rounds

fn :: sends Int => ()
      sends k =
        | k <= 0 => ()
        | otherwise => sends beside k

fn :: sends beside Int => ()
      sends beside k =
        send 1 to counter
        sends (k - 1)

fn :: again Int => Int
      again left =
        send 1 to counter
        left - 1

fn :: asked [String] => Int
      asked (_:k:n:_) =  (str to int k) * 10000000 + (str to int n)
      asked _ =  0

fn :: main => ()
      main =
        send (asked (cli args)) to counter
        echo (agent state counter)
RIDGUN_WAITS

failed=0
# The least of three counts of a program: what it is, what it prints, the program, its arguments.
counted() {
  what=$1; want=$2; shift 2; least=
  for k in 1 2 3; do
    timeout 120 python3 -I "$repo/tests/runtime/counted.py" n.txt "$@" > out.txt 2>&1; st=$?
    [ "$st" -ne 125 ] || { echo "not run: the kernel gives no counter of instructions"; exit 77; }
    if [ "$st" -ne 0 ] || [ "$(cat out.txt)" != "$want" ]; then echo "FAIL  block cost, $target, $what: status $st, $(cat out.txt)"; exit 1; fi
    n=$(cat n.txt); if [ -z "$least" ] || [ "$n" -lt "$least" ]; then least=$n; fi
  done
}
# The messages: $1 threads asleep, $2 messages; and $1 that wait in the mailbox, $2 messages.
turns() { counted "$2 messages beside $1 threads" "$2 $1 $1" "./t-$target" "$1" "$2"; }
waits() { counted "$2 messages where $1 wait" 0 "./w-$target" "$1" "$2"; }
# $1 texts made first, $2 rounds, and $3 texts made in the gaps of those (0: all are kept).
count() {
  kept="$2 $1"; [ "$3" -eq 0 ] || kept="$2 $(($1 / 5 + $3))"
  counted "$1 kept, $2 rounds, $3 in gaps" "$kept" "./p-$target" "$1" "$2" "$3"
}
# The instructions of a text, in hundredths, between two counts of it: FROM TO TEXTS.
each() { echo $(( ($2 - $1) * 100 / $3 )); }
same() { # WHAT SMALL LARGE
  echo "measure: block cost, $target, $1: $3 hundredths of an instruction a text, yardstick $2, bound $(($2 + 200))"
  if [ "$3" -le $(($2 + 200)) ]; then echo "ok    block cost, $target, $1: $2 and $3 hundredths of an instruction a text"
  else echo "FAIL  block cost, $target, $1: a text costs $3 hundredths of an instruction where the thread holds much, $2 where it holds little"; failed=1; fi
}
message() { # WHAT FEW ITS-COST MANY ITS-COST
  echo "measure: block cost, $target, $1: $5 instructions a message, yardstick $3, bound $(($3 * 6 / 5))"
  if [ "$5" -le $(($3 * 6 / 5)) ]; then echo "ok    block cost, $target, $1: $3 and $5 instructions a message"
  else echo "FAIL  block cost, $target, $1: a message costs $5 instructions $4, $3 $2"; failed=1; fi
}
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build main.ridgun -o "p-$target" --quiet --target "$target" > built.txt 2>&1 || { echo "FAIL  block cost, $target: it does not build"; cat built.txt; exit 1; }
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build turns.ridgun -o "t-$target" --quiet --target "$target" > built.txt 2>&1 || { echo "FAIL  block cost, $target: the messages do not build"; cat built.txt; exit 1; }
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build waits.ridgun -o "w-$target" --quiet --target "$target" > built.txt 2>&1 || { echo "FAIL  block cost, $target: the mailbox does not build"; cat built.txt; exit 1; }
  turns 20 2000; a=$least; turns 20 12000; b=$least; turns 500 2000; c=$least; turns 500 12000; d=$least
  message "a turn beside" "where 20 threads sleep" $(((b - a) / 10000)) "where 500 do" $(((d - c) / 10000))
  waits 95 2000; a=$least; waits 95 12000; b=$least; waits 4095 2000; c=$least; waits 4095 12000; d=$least
  message "a message kept" "where 95 wait" $(((b - a) / 10000)) "where 4 095 do" $(((d - c) / 10000))
  count 8000 20 0; f1=$least; count 8000 60 0; f2=$least
  count 128000 20 0; l1=$least; count 128000 60 0; l2=$least
  same "freed by another" "$(each "$f1" "$f2" 400000)" "$(each "$l1" "$l2" 400000)"
  count 8000 0 0; a=$least; count 16000 0 0; b=$least; count 64000 0 0; c=$least; count 128000 0 0; d=$least
  same "made and kept" "$(each "$a" "$b" 8000)" "$(each "$c" "$d" 64000)"
  count 8000 0 1000; a=$least; count 8000 0 5000; b=$least; count 128000 0 16000; c=$least; count 128000 0 80000; d=$least
  same "made in gaps" "$(each "$a" "$b" 4000)" "$(each "$c" "$d" 64000)"
done
[ "$failed" -eq 0 ] && echo "a block costs the same whatever its thread holds, and a message whatever threads sleep and messages wait"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
