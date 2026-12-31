#!/bin/sh
# @clocked
# @tests TS-COMP-009, TS-COMP-047
# aspect: speed, context, targets
# A program held to one processor and to two, by the back ends of threads (design 16 R15: one thread at work for each
# processor the process may use, the first of the program counted, and a thread for each turn of an agent whatever else
# runs). Two things are asked, each on one processor and on two.
#   The turns of agents: a step starts while the thread that sent its message waits, in a sleep, in a read, in a call of the
#   system the program names, and for another program; while it only asks, never asleep, whether the reply is there (`try
#   receive`); while it computes, and the step computes as long; while a step of another agent asks so; and while the steps
#   of four agents do, more than there are processors. What the step says comes before what the first thread says after it:
#   the first thread waits for a time longer than a step takes to start, or for the reply of the very step that speaks.
#   The time: `||map` of one addition over 800 000 numbers, each result let go before the next, takes at most 1.1 times
#   `map` (FR-COMP-047 point 15), on one processor and on two. The two take turns in one run, so what else the machine does
#   falls on both. The middle of thirty is taken: with a thread more than there are processors the least time is good and
#   the middle is not (FINDINGS E829).
#   The same on a table, where it lies: along its rows by an operation on a group, along them by a function of the program, and
#   on each element: 65 536 rows and 262 144, on one processor, two, four and
#   eight. A row takes less than a nanosecond there, so what a
#   piece asks between two rows is seen (FINDINGS E896, E897). The making of a piece is some thousand instructions whatever the
#   table: a table of a few thousand rows is not asked.
#   The sharing: `||map` whose pieces cost, on two processors, four and eight. With W the time of `map` for the same work on
#   one of them while each of the others does the same (so all run at the speed a full machine gives), the middle of
#   the rounds is at most 1.1 times W / n, and besides it n - 1 times 50 microseconds: the workers are woken one after another,
#   and that is what a wake costs (core/agents.ll `rg_look_ns`). Of the n, what other programs used of them while this one ran
#   is taken off, for it had no more: the time each processor was at work, less the time this program was, and both are said.
#   On a machine that does nothing else that is n. What the program itself left idle is not taken off. Fewer cores than
#   that: said, and not asked.
#   The light ranges: 200 000 of `||map` over eight numbers, one addition each, on two processors, four and eight, against the
#   same on one, seven runs of each by turns, the middle: at most 1.1 times. No piece of them is worth a take, so no more
#   processors may make them slower (FINDINGS E898). One run of each comes first and is not counted.
#   The pieces that cost after light ones: four pieces of some 25 ms, each round after 2 000 ranges of eight light pieces whose work the
#   compiler does not know, on eight processors: the middle of twelve rounds is at most 1.5 times one piece done alone. A thread that began a
#   piece with others left that no worker could see took twice (FINDINGS E951).
#   The light pieces nothing weighs, over 8 numbers 200 000 times and over 100 000 once, by `map` and by `||map`, on one processor, two, four and
#   eight, the middle of nine rounds: a function that calls itself to a depth the run alone knows, at most 1.1 times and 100 ns a call; a function held in a
#   record, which of two is known in the run alone, at most 1.1 times, 100 ns a call and 10 ns a place, as whether it waits is asked of nobody (FR-COMP-047
#   point 15 and AC-12; FINDINGS E952).
#   The pieces that wait, on one processor: `||map` over eight numbers of a piece that sleeps 20 ms takes at most 1.5 times one piece; and `||` lines, two, three
#   and five, of which one waits for what a later one sends, all end, whether it waits for the reply of a step that waits or asks in a loop and sleeps between.
#   And a piece and a line that wait for a connection which the piece or the line after them makes.
#   A thread that waits holds no processor, so each place left must lie where another thread takes it before the first is begun (16 R15).
#   The word a thread reads to know that a processor is free, in the table: as many atomic reads in the text for LLVM after `opt` as before it. A plain read may
#   be taken out of the round, which then never asks again (FINDINGS E935, E956).
#   The groups of `||` lines, 400 000 times two and three lines that each call themselves to a depth the run alone knows, beside the same steps in plain lines, on one
#   processor, two and every one there is: the middle of eleven rounds is at most 1.05 times (FR-COMP-047 point 17; 16 R15; FINDINGS E1156); and so 1 000 000 groups of two lines of some 50 ns.
#   What a lighter group costs beside its lines is a fixed count, which run-instruction-counts.sh asks. And two lines that each
#   take some 20 ms, alone and after a second of light groups, on two: at most 1.1 times one of them.
#   And groups between the two, of some 5, 15, 30 and 70 us of work in three lines and a fourth that reads two of them, on four processors, eight and sixteen: at most 1.05
#   times the same steps in plain lines, and at 30 us at most half of them. There a line is long enough to be taken and short enough that what a take asks of the system is
#   seen: a barrier stops every thread, and the system serves those of a program one at a time (FINDINGS E1291).
#   And groups of a line that costs and four that read it, each of the four some 1.7, 5, 10 and 25 us and the first four times that, on the same processors: at most 1.05 times the same steps in
#   plain lines, and at 25 us at most 0.8. Whoever comes while the first runs finds nothing that may begin; when it ends, what the four do is shared at once, however long it ran.
#   And 1 000 000 groups of two lines of five steps inside a line whose neighbour runs for long, on 2, 4 and 8 processors, first where the thread that began does them and then where the one that came does:
#   at most 1.05 times the same groups with no line beside them. Whoever does a line comes to nobody meanwhile, so nobody pays for its look; what a group costs by itself is asked above.
#   And one group of sixteen lines of some 5 ms on sixteen processors: at most twice one of them.
#   What a thread runs while it waits for a piece (three processors): the first thread waits for a piece a worker took, while a
#   piece of another thread lies on offer that waits for the message the first sends after its group. It must not run that
#   piece on top of its own wait: the message would never be sent (FINDINGS E841). In both orders of the two lines.
#   The offers of a range nobody helps with, on one processor: `||map` over 1 000 and over 1 000 000 numbers offers none, as no processor is free
#   for its places; and when a place may wait, which none does here, the range is offered whole and once, whatever its length (16 R15), so the lock of the ranges is
#   taken for it twice and not for each place. On two processors, one of them free, 1 000 light places are within one stretch and are not offered, and
#   1 000 000 are. tests/runtime/offers.ll counts them, put before `rg_range_offered` as the program is linked.
# Run from the repository root:  sh tests/runtime/run-processors.sh   RIDGUNC=/path
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/processors.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
bad() { echo "FAIL  $1"; failed=1; }

# The processors this process may use, one of each core, the cores the machine leaves free first: by how long each was idle, with
# its siblings, in half a second. A program held to a processor another one fills gets half of it, and its time says nothing of
# the program.
cores=$(python3 -I - <<'P'
import os, time
def idle():
    rows = (l.split() for l in open("/proc/stat") if l.startswith("cpu") and l[3].isdigit())
    return {int(r[0][3:]): int(r[4]) + int(r[5]) for r in rows}
def numbers(text):
    out = []
    for part in text.strip().split(","):
        a, _, b = part.partition("-"); out += range(int(a), int(b or a) + 1)
    return out
mine = sorted(os.sched_getaffinity(0)); core = {}
for c in mine:
    try: core[c] = numbers(open("/sys/devices/system/cpu/cpu%d/topology/thread_siblings_list" % c).read())
    except OSError: core[c] = [c]
a = idle(); time.sleep(0.5); b = idle()
firsts = [c for c in mine if c == min(x for x in core[c] if x in mine)]
print(" ".join(str(c) for c in sorted(firsts, key=lambda c: (-min(b.get(x, 0) - a.get(x, 0) for x in core[c]), c))))
P
) || exit 1
# the first n of them, as taskset reads them
first() { echo "$cores" | cut -d' ' -f"1-$1" | tr ' ' ','; }
one=$(first 1)
two=$(first 2)
three=$(first 3)
# n processors: the freest cores where there are as many, or else the first of all it may use
some() { if [ "$(echo "$cores" | wc -w)" -ge "$1" ]; then first "$1"; else echo "$every" | cut -d, -f"1-$1"; fi; }

# held.py CPUS OUT COMMAND...: runs the command on those processors, its output in OUT, and prints how many of them other programs
# used while it ran, in thousandths of a processor
cat > "$tmp/held.py" <<'P'
import os, resource, subprocess, sys, time
cpus = [int(c) for c in sys.argv[1].split(",")]; hz = os.sysconf("SC_CLK_TCK")
def busy():
    rows = (l.split() for l in open("/proc/stat") if l.startswith("cpu") and l[3].isdigit())
    return sum(sum(int(r[k]) for k in (1, 2, 3, 6, 7, 8)) for r in rows if int(r[0][3:]) in cpus) / hz
b = busy(); t = time.monotonic()
with open(sys.argv[2], "w") as out:
    status = subprocess.run(sys.argv[3:], stdout=out, timeout=120, preexec_fn=lambda: os.sched_setaffinity(0, cpus)).returncode
t = time.monotonic() - t; b = busy() - b
own = resource.getrusage(resource.RUSAGE_CHILDREN)
print(max(0, round(1000 * (b - own.ru_utime - own.ru_stime) / t)))
sys.exit(status)
P

cat > "$tmp/waits.ridgun" <<'R'
idem :: steps => SinkAgent Int Int
        steps =  agent sink told 0

fn :: told Int Int => Int
      told n x =
        echo "step"
        n + x

fn :: answered Int => Int
      answered x =
        echo "step"
        x + 1

idem :: answers => Agent Int Int ()
        answers =  agent answered

-- Its step asks another agent and never sleeps until the answer is there.
idem :: asks => Agent Int Int ()
        asks =  agent asked

fn :: asked Int => Int
      asked x =
        polled (send x to answers)
        x

fn :: long Int Int => Int
      long n x =
        echo "step"
        busy until ((sys time ms) + 400)
        n + x

fn :: busy until Int => ()
      busy until end =
        | (sys time ms) >= end => ()
        | otherwise => busy until end

fn :: polled (Reply Int) => ()
      polled r =  (try receive from r) ->
        | Some _ => ()
        | Nothing => polled r

-- What the first thread does until the step has spoken.
fn :: waits String => ()
      waits "sleep" =
        send 1 to steps
        sys sleep ms 400
      waits "read" =
        send 1 to steps
        sys read fd 0 32 -> ()
      waits "poll" =
        polled (send 1 to answers)
      waits "step" =
        polled (send 1 to asks)
      waits "four" =
        a = agent asked
        b = agent asked
        c = agent asked
        d = agent asked
        e = send 1 to a
        f = send 2 to b
        g = send 3 to c
        h = send 4 to d
        polled e
        polled f
        polled g
        polled h
      waits "long" =
        s = agent sink long 0
        send 1 to steps
        send 1 to s
        busy until ((sys time ms) + 400)
      waits "call" =
        send 1 to steps
        sys call 7 0 0 400 -> ()
      waits _ =
        send 1 to steps
        sys exec "/bin/sleep" ["0.4"] [] -> ()

fn :: main => ()
      main =
        waits (list nth of (cli args))
        echo "main"

fn :: list nth of [String] => String
      list nth of (_:w:_) =  w
      list nth of _ =  ""
R
cat > "$tmp/maps.ridgun" <<'R'
fn :: plus one Int => Int
      plus one x =  x + 1

fn :: upto Int Int [Int] => [Int]
      upto i n acc =
        | i >= n    => acc
        | otherwise => upto (i + 1) n (acc :: [i])

fn :: rounds [Int] Int => ()
      rounds _ 0 =  ()
      rounds xs k =
        t0 = sys time ns
        a = xs map plus one
        t1 = sys time ns
        echo "seq {t1 - t0} {a[7]}"
        t2 = sys time ns
        b = xs ||map plus one
        t3 = sys time ns
        echo "par {t3 - t2} {b[7]}"
        rounds xs (k - 1)

fn :: main => ()
      main =  rounds (upto 0 800000 []) 30
R

cat > "$tmp/rows.ridgun" <<'R'
arch :: mark Tensor[U8 * 16] Tensor[U8 * 16] => Tensor[U8 * 16]
        mark a k =  a_i xor k_i

fn :: turned Tensor[U8 * 16] Tensor[U8 * 16] => Tensor[U8 * 16]
      turned a k =  a_i xor k_i

fn :: flipped Int => Int
      flipped x =  x xor 7

-- The table by `map` and then by `||map`, by an operation on a group, by a function on a row, and by one on an element.
fn :: one way String Tensor[U8 * n * 16] Tensor[U8 * 16] => Tensor[U8 * n * 16]
      one way "group" t k =  t_(, arg) map (g => mark g k) in place
      one way "row" t k =  t_(, arg) map (g => turned g k) in place
      one way _ t _ =  t map flipped in place

fn :: many ways String Tensor[U8 * n * 16] Tensor[U8 * 16] => Tensor[U8 * n * 16]
      many ways "group" t k =  t_(, arg) ||map (g => mark g k) in place
      many ways "row" t k =  t_(, arg) ||map (g => turned g k) in place
      many ways _ t _ =  t ||map flipped in place

fn :: rounds String Tensor[U8 * n * 16] Tensor[U8 * 16] Int => ()
      rounds _ _ _ 0 =  ()
      rounds how t k left =
        t0 = sys time ns
        a = one way how t k
        t1 = sys time ns
        echo "seq {t1 - t0} {a_(7, 0)}"
        t2 = sys time ns
        b = many ways how a k
        t3 = sys time ns
        echo "par {t3 - t2} {b_(7, 0)}"
        rounds how b k (left - 1)

fn :: number [String] => Int
      number (_:a:_) =  str to int a
      number _ =  0

fn :: way asked [String] => String
      way asked (_:_:w:_) =  w
      way asked _ =  ""

fn :: main => ()
      main =
        rows = number (cli args)
        rounds (way asked (cli args)) (Tensor[U8 * rows * 16] with 9) (Tensor[U8 * 16] with 7) 31
R

cat > "$tmp/costs.ridgun" <<'R'
fn :: worked Int Int Int => Int
      worked 0 _ acc =  acc
      worked k x acc =  worked (k - 1) x ((acc * 3 + x) % 1000003)

fn :: upto Int Int [Int] => [Int]
      upto i n acc =
        | i >= n    => acc
        | otherwise => upto (i + 1) n (acc :: [i])

fn :: made [String] [Int] => [Int]
      made (_:"map":_) xs =  xs map (x => worked 600 x 1)
      made _ xs =  xs ||map (x => worked 600 x 1)

fn :: rounds [String] [Int] Int => ()
      rounds _ _ 0 =  ()
      rounds how xs k =
        t0 = sys time ns
        a = made how xs
        t1 = sys time ns
        echo "took {t1 - t0} {a[7]}"
        rounds how xs (k - 1)

-- Rounds enough for half a second of work on eight processors: the system counts what others use in hundredths of a second.
fn :: how many [String] => Int
      how many (_:"map":_) =  9
      how many _ =  61

fn :: main => ()
      main =  rounds (cli args) (upto 0 20000 []) (how many (cli args))
R

cat > "$tmp/light.ridgun" <<'R'
fn :: rounds Int [Int] Int => Int
      rounds 0 _  acc =  acc
      rounds n xs acc =  rounds (n - 1) xs (acc + ((xs ||map (x => x + n)) fold (a b => a + b) 0))

fn :: main => ()
      main =
        t0 = sys time ns
        total = rounds 200000 [1, 2, 3, 4, 5, 6, 7, 8] 0
        t1 = sys time ns
        echo "took {t1 - t0} {total}"
R

cat > "$tmp/weighed.ridgun" <<'R'
type Told = tl_does: (Int => Int)

fn :: numbers Int [Int] => [Int]
      numbers 0 acc =  acc
      numbers n acc =  numbers (n - 1) (acc :: [n])

fn :: worked Int Int Int => Int
      worked 0 _ acc =  acc
      worked k x acc =  worked (k - 1) x ((acc * 3 + x) % 1000003)

-- a function no build can weigh: which of the two is in the record is known in the run alone
fn :: told Int => Told
      told 0 =  Told (x => worked 1 x 7)
      told _ =  Told (x => worked 2 x 7)

fn :: in turn Int Told [Int] Int => Int
      in turn 0 _ _ acc =  acc
      in turn n t xs acc =  in turn (n - 1) t xs (acc + (xs map (tl_does t))[0])

fn :: shared Int Told [Int] Int => Int
      shared 0 _ _ acc =  acc
      shared n t xs acc =  shared (n - 1) t xs (acc + (xs ||map (tl_does t))[0])

fn :: rounds Int Int Told [Int] => ()
      rounds 0 _ _ _ =  ()
      rounds k n t xs =
        t0 = sys time ns
        a = in turn n t xs 0
        t1 = sys time ns
        b = shared n t xs 0
        t2 = sys time ns
        echo "seq {t1 - t0} {a}"
        echo "par {t2 - t1} {b}"
        rounds (k - 1) n t xs

fn :: asked Int => Int
      asked i =  str to int ((cli args)[i])

fn :: main => ()
      main =  rounds 9 (asked 1) (told (list len (cli args))) (numbers (asked 2) [])
R
sed 's/^fn :: main => ()$/-- the depth is the number of the arguments\nfn :: deep Int Int => Int\n      deep k x =  worked k x 7\n\n&/
  s/^fn :: in turn Int Told/fn :: in turn Int Int/; s/^fn :: shared Int Told/fn :: shared Int Int/; s/^fn :: rounds Int Int Told/fn :: rounds Int Int Int/
  s/(tl_does t)/(x => deep t x)/; s/(told (list len (cli args)))/((list len (cli args)) - 2)/' "$tmp/weighed.ridgun" > "$tmp/deep.ridgun"
grep -q 'map (x => deep t x)' "$tmp/deep.ridgun" || bad "the function whose depth the run knows was not written"
cat > "$tmp/slept.ridgun" <<'R'
fn :: slept Int => Int
      slept n =
        sys sleep ms 20
        n * 2

fn :: timed Int => ()
      timed 0 =  ()
      timed k =
        t0 = sys time ns
        a = slept 1
        t1 = sys time ns
        ys = [1, 2, 3, 4, 5, 6, 7, 8] ||map (n => slept n)
        t2 = sys time ns
        echo "seq {t1 - t0} {a}"
        echo "par {t2 - t1} {ys fold (x y => x + y) 0}"
        timed (k - 1)

fn :: main => ()
      main =  timed 9
R
cat > "$tmp/lines.ridgun" <<'R'
fn :: opened Int Int => Int
      opened s m =  s + m

-- n, once the gate has let that many through
fn :: open for (Agent Int Int Int) Int => Int
      open for gate n =
        | (agent state gate) >= n => n
        | otherwise => asked again gate n

fn :: asked again (Agent Int Int Int) Int => Int
      asked again gate n =
        sys sleep ms 1 -> ()
        open for gate n

-- n more let through
fn :: more let through (Agent Int Int Int) Int => Int
      more let through gate n =
        ask n to gate -> ()
        n

-- as `open for`, by the reply of a step that waits, or here
fn :: passed String (Agent Int Int Int) Int => Int
      passed "reply" gate n =  receive from (send n to (agent (open for gate)))
      passed _ gate n =  open for gate n

fn :: gates => Agent Int Int Int
      gates =  agent opened 0

fn :: two lines String => Int
      two lines how =
        gate = gates
        || passed how gate 1 -> a
        || more let through gate 1 -> b
        a * 10 + b

fn :: three lines String => Int
      three lines how =
        gate = gates
        || passed how gate 2 -> a
        || passed how gate 2 -> b
        || more let through gate 2 -> c
        a * 100 + b * 10 + c

fn :: five lines String => Int
      five lines how =
        gate = gates
        || passed how gate 0 -> a
        || passed how gate 1 -> b
        || more let through gate 1 -> c
        || passed how gate 3 -> d
        || more let through gate 2 -> e
        a * 10000 + b * 1000 + c * 100 + d * 10 + e

fn :: rounds String Int => ()
      rounds _ 0 =  ()
      rounds how k =
        echo (two lines how) (three lines how) (five lines how)
        rounds how (k - 1)

fn :: main => ()
      main =  rounds ((cli args)[1]) 20
R
cat > "$tmp/met.ridgun" <<'R'
-- piece 0 waits for a connection, and piece 1, which begins after it on the one processor, makes it
fn :: end of Int Int Int => Int
      end of l at 0 =  net accept l 3000
      end of _ at _ =  net connect "127.0.0.1" at 1000

fn :: joined Int => Int
      joined h =
        | h < 0 => 0
        | otherwise =>
          sys close h -> ()
          1

fn :: met Int => Int
      met port =
        l = net listen "127.0.0.1" port 8
        at = net local port l
        ends = [0, 1] ||map (k => end of l at k)
        both = (ends map (h => joined h)) fold (a b => a + b) 0
        sys close l -> ()
        both

-- the same by two lines: the first asks for what an agent accepts, and the second for what another connects
fn :: accepted Int Int => Int
      accepted l _ =  net accept l 3000

fn :: connected Int Int => Int
      connected at _ =  net connect "127.0.0.1" at 1000

fn :: met by lines Int => Int
      met by lines port =
        l = net listen "127.0.0.1" port 8
        at = net local port l
        waits = agent (accepted l)
        comes = agent (connected at)
        || receive from (send 0 to waits) -> a
        || receive from (send 0 to comes) -> b
        both = (joined a) + (joined b)
        sys close l -> ()
        both

fn :: rounds Int => ()
      rounds 0 =  ()
      rounds k =
        echo (met 0) (met by lines 0)
        rounds (k - 1)

fn :: main => ()
      main =  rounds 20
R
cat > "$tmp/after.ridgun" <<'R'
fn :: worked Int Int Int => Int
      worked 0 _ acc =  acc
      worked k x acc =  worked (k - 1) x ((acc * 3 + x) % 1000003)

fn :: small Int [Int] Int => Int
      small 0 _ acc =  acc
      small n xs acc =  small (n - 1) xs (acc + ((xs ||map (x => worked 1 x n)) fold (a b => a + b) 0))

fn :: rounds Int Int => Int
      rounds 0 acc =  acc
      rounds n acc =
        s = small 2000 [1, 2, 3, 4, 5, 6, 7, 8] 0
        t0 = sys time ns
        r = ([1, 2, 3, 4] ||map (x => worked 6000000 x s)) fold (a b => a + b) 0
        t1 = sys time ns
        echo "took {t1 - t0} round"
        rounds (n - 1) (acc + r)

fn :: main => ()
      main =
        t0 = sys time ns
        one = worked 6000000 1 5
        t1 = sys time ns
        echo "alone {t1 - t0} {one}"
        echo (rounds 12 0)
R

# The middle of the rounds of a run of `costs`.
cat > "$tmp/grouped.ridgun" <<'R'
fn :: down Int Int => Int
      down 0 acc =  acc
      down k acc =  down (k - 1) ((acc * 3 + k) % 1000003)

fn :: two lines Int Int => Int
      two lines k acc =
        || down k acc -> a
        || down k (acc + 1) -> b
        a + b

fn :: two steps Int Int => Int
      two steps k acc =
        a = down k acc
        b = down k (acc + 1)
        a + b

fn :: three lines Int Int => Int
      three lines k acc =
        || down k acc -> a
        || down k (acc + 1) -> b
        || down k (acc + a) -> c
        a + b + c

fn :: three steps Int Int => Int
      three steps k acc =
        a = down k acc
        b = down k (acc + 1)
        c = down k (acc + a)
        a + b + c

fn :: short lined Int Int Int => Int
      short lined 0 k acc =  acc
      short lined n k acc =  short lined (n - 1) k (two lines k acc)

fn :: short stepped Int Int Int => Int
      short stepped 0 k acc =  acc
      short stepped n k acc =  short stepped (n - 1) k (two steps k acc)

fn :: lined Int Int Int => Int
      lined 0 k acc =  acc
      lined n k acc =  lined (n - 1) k ((two lines k acc) + (three lines k acc) % 1000003)

fn :: stepped Int Int Int => Int
      stepped 0 k acc =  acc
      stepped n k acc =  stepped (n - 1) k ((two steps k acc) + (three steps k acc) % 1000003)

fn :: timed Int Int => ()
      timed 0 k =  ()
      timed r k =
        t0 = sys time ns
        a = stepped 400000 k 1
        t1 = sys time ns
        b = lined 400000 k 1
        t2 = sys time ns
        c = short stepped 1000000 (k - 53) 1
        t3 = sys time ns
        d = short lined 1000000 (k - 53) 1
        t4 = sys time ns
        echo "seq {t1 - t0} {a}"
        echo "par {t2 - t1} {b}"
        echo "shortseq {t3 - t2} {c}"
        echo "shortpar {t4 - t3} {d}"
        timed (r - 1) k

fn :: heavy Int Int => ()
      heavy 0 k =  ()
      heavy r k =
        t0 = sys time ns
        a = down (k * 200000) 1
        t1 = sys time ns
        b = two lines (k * 200000) 1
        t2 = sys time ns
        light = lined 1000000 k 1
        t3 = sys time ns
        c = two lines (k * 200000) 1
        t4 = sys time ns
        echo "one {t1 - t0} {a}"
        echo "first {t2 - t1} {b}"
        echo "after {t4 - t3} {c + light}"
        heavy (r - 1) k

fn :: main => ()
      main =
        k = 63 + (list len (cli args))
        | (list len (cli args)) == 1 => timed 11 k
        | otherwise => heavy 7 k
R
cat > "$tmp/between.ridgun" <<'R'
fn :: spun Int Int => Int
      spun 0 acc =  acc
      spun k acc =  spun (k - 1) ((acc * 31 + k) % 1000003)

fn :: grouped Int Int => Int
      grouped n seed =
        || spun n seed -> a
        || spun (n + 3) (seed + 1) -> b
        || spun n (seed + 2) -> c
        || spun 5 (a + b) -> d
        (a * 7 + b * 5 + c * 3 + d) % 1000003

fn :: plain Int Int => Int
      plain n seed =
        a = spun n seed
        b = spun (n + 3) (seed + 1)
        c = spun n (seed + 2)
        d = spun 5 (a + b)
        (a * 7 + b * 5 + c * 3 + d) % 1000003

fn :: many Bool Int Int Int => Int
      many _ _ 0 acc =  acc
      many True n k acc =  many True n (k - 1) (acc + (grouped n k))
      many False n k acc =  many False n (k - 1) (acc + (plain n k))

fn :: timed Int Int Int => ()
      timed 0 n k =  ()
      timed r n k =
        t0 = sys time ns
        a = many False n k 0
        t1 = sys time ns
        b = many True n k 0
        t2 = sys time ns
        echo "seq{n} {(t1 - t0) / k} {a}"
        echo "par{n} {(t2 - t1) / k} {b}"
        timed (r - 1) n k

fn :: main => ()
      main =
        timed 9 400 4000
        timed 9 1000 2000
        timed 9 2000 1000
        timed 9 5000 400
R
cat > "$tmp/behind.ridgun" <<'R'
fn :: spun Int Int => Int
      spun 0 acc =  acc
      spun k acc =  spun (k - 1) ((acc * 31 + k) % 1000003)

fn :: grouped Int Int => Int
      grouped n seed =
        || spun (4 * n) seed -> h
        || spun n h -> a
        || spun n (h + 1) -> b
        || spun n (h + 2) -> c
        || spun n (h + 3) -> d
        (a * 7 + b * 5 + c * 3 + d) % 1000003

fn :: plain Int Int => Int
      plain n seed =
        h = spun (4 * n) seed
        a = spun n h
        b = spun n (h + 1)
        c = spun n (h + 2)
        d = spun n (h + 3)
        (a * 7 + b * 5 + c * 3 + d) % 1000003

fn :: many Bool Int Int Int => Int
      many _ _ 0 acc =  acc
      many True n k acc =  many True n (k - 1) (acc + (grouped n k))
      many False n k acc =  many False n (k - 1) (acc + (plain n k))

fn :: timed Int Int Int => ()
      timed 0 n k =  ()
      timed r n k =
        t0 = sys time ns
        a = many False n k 0
        t1 = sys time ns
        b = many True n k 0
        t2 = sys time ns
        echo "seq{n} {(t1 - t0) / k} {a}"
        echo "par{n} {(t2 - t1) / k} {b}"
        timed (r - 1) n k

fn :: main => ()
      main =
        timed 9 400 2000
        timed 9 1000 1000
        timed 9 2000 500
        timed 9 5000 200
R
cat > "$tmp/beside.ridgun" <<'R'
fn :: spun Int Int => Int
      spun 0 acc =  acc
      spun k acc =  spun (k - 1) ((acc * 31 + k) % 1000003)

fn :: grouped Int => Int
      grouped seed =
        || spun 5 seed -> a
        || spun 5 (seed + 1) -> b
        (a * 7 + b) % 1000003

fn :: many Int Int => Int
      many 0 acc =  acc
      many k acc =  many (k - 1) ((acc + (grouped k)) % 1000003)

fn :: clocked Int => Int Int
      clocked k =
        t0 = sys time ns
        v = many k 0
        t1 = sys time ns
        (v, t1 - t0)

fn :: own Int => Int Int Int
      own k =
        || clocked k -> v, t
        || spun 60000000 k -> h
        (v, t, h)

fn :: others Int => Int Int Int
      others k =
        || spun 60000000 k -> h
        || clocked k -> v, t
        (v, t, h)

fn :: timed Int Int => ()
      timed 0 k =  ()
      timed r k =
        a, ta = clocked k
        b, tb, _ = own k
        c, tc, _ = others k
        echo "alone {ta} {a}"
        echo "own {tb} {b}"
        echo "other {tc} {c}"
        timed (r - 1) k

fn :: main => ()
      main =  timed 7 1000000
R
{ cat <<'R'
fn :: spun Int Int => Int
      spun 0 acc =  acc
      spun k acc =  spun (k - 1) ((acc * 31 + k) % 1000003)

fn :: wide Int Int => Int
      wide n seed =
R
  i=0; while [ $i -lt 16 ]; do echo "        || spun (n + $i) (seed + $i) -> v$i"; i=$((i + 1)); done
  cat <<'R'
        (v0 + v1 + v2 + v3 + v4 + v5 + v6 + v7) + (v8 + v9 + v10 + v11 + v12 + v13 + v14 + v15)

fn :: timed Int Int => ()
      timed 0 n =  ()
      timed r n =
        t0 = sys time ns
        a = spun n r
        t1 = sys time ns
        b = wide n r
        t2 = sys time ns
        echo "one {t1 - t0} {a}"
        echo "all {t2 - t1} {b}"
        timed (r - 1) n

fn :: main => ()
      main =  timed 9 1000000
R
} > "$tmp/wide.ridgun"
middle() { sed -n 's/^took \([0-9]*\) .*/\1/p' "$1" | sort -n | awk '{ v[NR] = $1 } END { if (NR) print v[int((NR + 1) / 2)] }'; }

cat > "$tmp/outside.ridgun" <<'R'
-- held to three processors: the piece `far` is offered while three threads run, so no worker takes it before the first thread waits
fn :: spun Int Int => Int
      spun end n =
        | sys time ms >= end => n
        | otherwise => spun end n

fn :: opened Int Int => Int
      opened s m =  s + m

fn :: far (Agent Int Int Int) Int => Int
      far gate n =
        | (agent state gate) > 0 => n
        | otherwise => again far gate n

fn :: again far (Agent Int Int Int) Int => Int
      again far gate n =
        sys sleep ms 5 -> ()
        far gate n

fn :: beside (Agent Int Int Int) Int => Int
      beside gate start =
        begun = spun (start + 100) 0
        || spun (start + 700) 1 -> a
        || far gate 2 -> b
        a + b + begun

fn :: other (Agent Int Int Int) Int => Int
      other gate start =  beside gate start

fn :: main => ()
      main =
        start = sys time ms
        gate = agent opened 0
        r = send start to (agent (other gate))
        ends = [500, 250] ||map (k => spun (start + k) (5000 / k))
        s = ask 1 to gate
        echo (ends[0] + ends[1]) s (receive from r)
R
cat > "$tmp/outsideb.ridgun" <<'R'
-- held to three processors: the piece `far` is offered while three threads run, so no worker takes it before the first thread waits
fn :: spun Int Int => Int
      spun end n =
        | sys time ms >= end => n
        | otherwise => spun end n

fn :: opened Int Int => Int
      opened s m =  s + m

fn :: far (Agent Int Int Int) Int => Int
      far gate n =
        | (agent state gate) > 0 => n
        | otherwise => again far gate n

fn :: again far (Agent Int Int Int) Int => Int
      again far gate n =
        sys sleep ms 5 -> ()
        far gate n

fn :: beside (Agent Int Int Int) Int => Int
      beside gate start =
        begun = spun (start + 100) 0
        || far gate 2 -> b
        || spun (start + 700) 1 -> a
        a + b + begun

fn :: other (Agent Int Int Int) Int => Int
      other gate start =  beside gate start

fn :: main => ()
      main =
        start = sys time ms
        gate = agent opened 0
        r = send start to (agent (other gate))
        ends = [250, 500] ||map (k => spun (start + k) (5000 / k))
        s = ask 1 to gate
        echo (ends[0] + ends[1]) s (receive from r)
R

cat > "$tmp/ranged.ridgun" <<'R'
fn :: upto Int Int [Int] => [Int]
      upto i n acc =
        | i >= n    => acc
        | otherwise => upto (i + 1) n (acc :: [i])

fn :: long as [String] => Int
      long as (_:n:_) =  str to int n
      long as _ =  0

fn :: main => ()
      main =
        xs = upto 0 (long as (cli args)) []
        ys = xs ||map (x => x + 1)
        echo (list len ys)
R
cat > "$tmp/waited.ridgun" <<'R'
fn :: raised Int => Int
      raised x =
        | x < 0 => slept x
        | otherwise => x + 1

fn :: slept Int => Int
      slept x =
        sys sleep ms 1 -> ()
        x

fn :: long as [String] => Int
      long as (_:n:_) =  str to int n
      long as _ =  0

fn :: main => ()
      main =
        n = long as (cli args)
        t = Tensor[Int * n] with 7
        t ||map raised in place -> ()
        echo ((tensor sum t) / 8)
R
. tests/runtime/objects-kept.sh
llc -O2 -filetype=obj tests/runtime/offers.ll -o "$tmp/offers.o" || exit 1
sh src/main/runtime/build-linux.sh x86_64 "$tmp/rt.o" > "$tmp/log" 2>&1
[ -s "$tmp/rt.o" ] || { echo "FAIL  the runtime is not built: $(cat "$tmp/log")"; exit 1; }
for p in ranged waited; do
if objects_kept "$tmp/$p.ridgun" "$tmp/parts-$p" > "$tmp/log" 2>&1 && ld -T tests/runtime/program.lds --wrap=rg_range_offered "$tmp/parts-$p"/*.o "$tmp/rt.o" "$tmp/offers.o" -o "$tmp/$p" >> "$tmp/log" 2>&1; then
  case $p in ranged) want=0; what="cost and do not wait" ;; *) want=1; what="may wait" ;; esac
  for n in 1000 1000000; do
    got=$(timeout 30 taskset -c "$one" "$tmp/$p" "$n" 2> "$tmp/letters"); st=$?; offers=$(wc -c < "$tmp/letters")
    if [ "$st" -eq 0 ] && [ "$got" = "$n" ] && [ "$offers" -eq "$want" ]; then echo "ok    a range of $n places that $what, nobody beside: offered $offers times"
    else bad "a range of $n places that $what, nobody beside: status $st, offered $offers times and not $want, said $(printf %s "$got")"; fi
  done
else bad "the range with its offers counted ($p) does not build: $(cat "$tmp/log")"; fi
done
if [ "$two" != "$one" ] && [ -x "$tmp/ranged" ]; then
  for n in 1000 1000000; do
    got=$(timeout 30 taskset -c "$two" "$tmp/ranged" "$n" 2> "$tmp/letters"); st=$?; offers=$(wc -c < "$tmp/letters")
    case $n in 1000) held=$([ "$offers" -eq 0 ] && echo yes); what="within one stretch" ;; *) held=$([ "$offers" -ge 1 ] && echo yes); what="longer than a stretch" ;; esac
    if [ "$st" -eq 0 ] && [ "$got" = "$n" ] && [ "$held" = yes ]; then echo "ok    a range of $n light places, $what, a processor free: offered $offers times"
    else bad "a range of $n light places, $what, a processor free: status $st, offered $offers times, said $(printf %s "$got")"; fi
  done
fi

for target in x86_64-linux x86_64-elf; do
  for p in outside outsideb; do
    RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/$p.ridgun" -o "$tmp/$p" --quiet --target "$target" > "$tmp/log" 2>&1 || {
      bad "$p ($target) does not build: $(cat "$tmp/log")"; continue; }
    got=$(timeout 10 taskset -c "$three" "$tmp/$p" 2>&1); st=$?
    if [ "$st" -eq 0 ] && [ "$got" = "30 1 3" ]; then echo "ok    a thread that waits for a piece, $p, $target: it runs nothing from outside it"
    else bad "a thread that waits for a piece, $p, $target: status $st, $(printf %s "$got")"; fi
  done
  for p in waits maps rows costs light weighed deep slept lines met after grouped between behind beside wide; do
    RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/$p.ridgun" -o "$tmp/$p" --quiet --target "$target" > "$tmp/log" 2>&1 || {
      bad "$p ($target) does not build: $(cat "$tmp/log")"; continue 2; }
  done
  for held in "$one" "$two"; do
    n=$(echo "$held" | tr ',' '\n' | grep -c .)
    for w in sleep read call exec poll step four long; do
      case $w in long) want="step step main " ;; four) want="step step step step main " ;; *) want="step main " ;; esac
      got=$({ sleep 0.4; echo x; } | timeout 20 taskset -c "$held" "$tmp/waits" $w 2>&1 | tr '\n' ' ')
      if [ "$got" = "$want" ]; then echo "ok    a step starts whatever its sender does, on $n processors: $w ($target)"
      else bad "$w on $n processors ($target): '$got', not '$want'"; fi
    done
  done
  for held in "$one" "$two"; do
    n=$(echo "$held" | tr ',' '\n' | grep -c .)
    timeout 120 taskset -c "$held" "$tmp/maps" > "$tmp/times"
    for w in seq par; do sed -n "s/^$w \([0-9]*\) 8$/\1/p" "$tmp/times" | sort -n | sed -n 15p > "$tmp/$w"; done
    seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
    case $seq$par in ''|*[!0-9]*) bad "the maps on $n processors ($target) gave no times"; continue ;; esac
    said="\`||map\` on $n processors ($target): $par ns, \`map\` $seq ns, at most 1.1 times"
    if [ $((par * 10)) -le $((seq * 11)) ]; then echo "ok    $said"; else bad "$said"; fi
  done
  for n in 1 2 4 8; do
    if [ "$(echo "$cores" | wc -w)" -lt "$n" ]; then echo "left  $n processors: this machine gives fewer cores"; continue; fi
    for run in "65536 group" "65536 row" "65536 item" "262144 group" "262144 row" "262144 item"; do
      rows=${run% *}; how=${run#* }
      timeout 120 taskset -c "$(first "$n")" "$tmp/rows" "$rows" "$how" > "$tmp/times"
      for w in seq par; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 16p > "$tmp/$w"; done
      seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
      case $seq$par in ''|*[!0-9]*) bad "the maps of $rows rows by $how on $n processors ($target) gave no times"; continue ;; esac
      said="\`||map\` of $rows rows by $how on $n processors ($target): $par ns, \`map\` $seq ns, at most 1.1 times"
      if [ $((par * 10)) -le $((seq * 11)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  done
  for n in 2 4 8; do
    if [ "$(echo "$cores" | wc -w)" -lt "$n" ]; then echo "left  $n processors: this machine gives fewer cores"; continue; fi
    rm -f "$tmp"/alone.*
    for c in $(first "$n" | tr ',' ' '); do timeout 120 taskset -c "$c" "$tmp/costs" map > "$tmp/alone.$c" & done
    wait
    seq=$(for f in "$tmp"/alone.*; do middle "$f"; done | sort -n | tail -1)
    others=$(python3 -I "$tmp/held.py" "$(first "$n")" "$tmp/shared" "$tmp/costs" shared) || { bad "the pieces that cost on $n processors ($target) did not run"; continue; }
    par=$(middle "$tmp/shared")
    case $seq$par in ''|*[!0-9]*) bad "the pieces that cost on $n processors ($target) gave no times"; continue ;; esac
    left=$((n * 1000 - others))
    if [ "$left" -lt 1000 ]; then echo "left  $n processors ($target): other programs used $others thousandths of one"; continue; fi
    most=$((seq * 1100 / left + (n - 1) * 50000))
    said="pieces that cost on $n processors ($target): $par ns, one thread $seq ns, others used $others thousandths of a processor, at most $most ns"
    if [ "$par" -le "$most" ]; then echo "ok    $said"; else bad "$said"; fi
  done
  for n in 1 2 4 8; do
    if [ "$(echo "$cores" | wc -w)" -lt "$n" ]; then echo "left  $n processors: this machine gives fewer cores"; continue; fi
    for asks in "200000 8 weighed 10" "1 100000 weighed 10" "200000 8 deep 0" "1 100000 deep 0"; do
      set -- $asks
      timeout 120 taskset -c "$(first "$n")" "$tmp/$3" "$1" "$2" > "$tmp/times"
      for w in seq par; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w"; done
      seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
      case $seq$par in ''|*[!0-9]*) bad "the light pieces nothing weighs ($3) on $n processors ($target) gave no times"; continue ;; esac
      said="light pieces nothing weighs ($3), ranges and pieces $1 $2, on $n processors ($target): $par ns, \`map\` $seq ns, at most 1.1 times, 100 ns a call and $4 ns a place"
      if [ $((par * 10)) -le $((seq * 11 + 1000 * $1 + 10 * $4 * $1 * $2)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  done
  # A program of another turns on one of the two. The word of the processors free is of this program alone, so a worker is called to that processor and shares it
  # with the thread that called it, or with the other program. No requirement gives a bar for such a load, and this is none: 300 ns a call is a guard, that the
  # runtime whose workers do not give way before they look (440) does not come back, set at what 1.1.68.187 took there by LLVM (267 to 294; FINDINGS E960)
  if [ "$(echo "$cores" | wc -w)" -lt 2 ]; then echo "left  2 processors: this machine gives fewer cores"
  else
    timeout 60 taskset -c "$(first 2 | cut -d, -f2)" sh -c 'while :; do :; done' & other=$!
    timeout 60 taskset -c "$(first 2)" "$tmp/deep" 200000 8 > "$tmp/times"
    kill "$other"; wait "$other" 2> /dev/null
    for w in seq par; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w"; done
    seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
    case $seq$par in ''|*[!0-9]*) bad "the light pieces beside a program of another ($target) gave no times" ;; *)
      said="light pieces nothing weighs, 200000 ranges of 8, on 2 processors of which another program turns on one ($target): $par ns, \`map\` $seq ns, at most 1.1 times and 300 ns a call"
      if [ $((par * 10)) -le $((seq * 11 + 3000 * 200000)) ]; then echo "ok    $said"; else bad "$said"; fi ;; esac
  fi
  every=$(python3 -I -c 'import os; print(",".join(str(c) for c in sorted(os.sched_getaffinity(0))))')
  for held in "$one" "$two" "$every"; do
    n=$(echo "$held" | tr ',' '\n' | grep -c .)
    timeout 120 taskset -c "$held" "$tmp/grouped" > "$tmp/times"
    for size in "" short; do
      for w in seq par; do sed -n "s/^$size$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 6p > "$tmp/$w"; done
      seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
      case $size in short) what="1 000 000 groups of two lines of some 50 ns" ;; *) what="400 000 groups of two lines and of three" ;; esac
      case $seq$par in ''|*[!0-9]*) bad "$what on $n processors ($target) gave no times"; continue ;; esac
      said="$what on $n processors ($target): $par ns, the same steps in plain lines $seq ns, at most 1.05 times"
      if [ $((par * 100)) -le $((seq * 105)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  done
  for n in 4 8 16; do
    held=$(some "$n")
    if [ "$(echo "$held" | tr ',' '\n' | grep -c .)" -lt "$n" ]; then echo "left  groups between the light and the heavy on $n processors: this machine gives fewer"; continue; fi
    timeout 120 taskset -c "$held" "$tmp/between" > "$tmp/times"
    for size in 400 1000 2000 5000; do
      for w in seq par; do sed -n "s/^$w$size \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w"; done
      seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
      case $seq$par in ''|*[!0-9]*) bad "groups of 3 times $size steps on $n processors ($target) gave no times"; continue ;; esac
      most=105; [ "$size" -ne 2000 ] || most=50
      said="groups of 3 times $size steps on $n processors ($target): $par ns, the same steps in plain lines $seq ns, at most $most of 100"
      if [ $((par * 100)) -le $((seq * most)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
    timeout 120 taskset -c "$held" "$tmp/behind" > "$tmp/times"
    for size in 400 1000 2000 5000; do
      for w in seq par; do sed -n "s/^$w$size \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w"; done
      seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
      case $seq$par in ''|*[!0-9]*) bad "groups of four lines of $size steps behind one on $n processors ($target) gave no times"; continue ;; esac
      most=105; [ "$size" -ne 5000 ] || most=80
      said="groups of four lines of $size steps that read one of four times that on $n processors ($target): $par ns, the same steps in plain lines $seq ns, at most $most of 100"
      if [ $((par * 100)) -le $((seq * most)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  done
  for n in 2 4 8; do
    held=$(some "$n")
    if [ "$(echo "$held" | tr ',' '\n' | grep -c .)" -lt "$n" ]; then echo "left  light groups beside a line that runs long on $n processors: this machine gives fewer"; continue; fi
    timeout 180 taskset -c "$held" "$tmp/beside" > "$tmp/times"
    for who in own other; do
      for w in alone "$who"; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 4p > "$tmp/$w.took"; done
      seq=$(cat "$tmp/alone.took"); par=$(cat "$tmp/$who.took")
      case $seq$par in ''|*[!0-9]*) bad "light groups beside a line that runs long, $who, on $n processors ($target) gave no times"; continue ;; esac
      case $who in own) where="in the line of the thread that began" ;; *) where="in the line of the one that came" ;; esac
      said="1 000 000 light groups $where, beside one that runs long, on $n processors ($target): $par ns, the same groups with nothing beside $seq ns, at most 1.05 times"
      if [ $((par * 100)) -le $((seq * 105)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  done
  if [ "$(echo "$every" | tr ',' '\n' | grep -c .)" -lt 16 ]; then echo "left  sixteen lines at once: this machine gives fewer than 16 processors"
  else
    timeout 60 "$tmp/wide" > "$tmp/times"
    for w in one all; do sed -n "s/^$w \([0-9]*\) [0-9-]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w.took"; done
    seq=$(cat "$tmp/one.took"); par=$(cat "$tmp/all.took")
    case $seq$par in ''|*[!0-9]*) bad "sixteen lines at once ($target) gave no times" ;; *)
      said="sixteen lines at once on 16 processors ($target): $par ns, one of them $seq ns, at most twice"
      if [ "$par" -le $((seq * 2)) ]; then echo "ok    $said"; else bad "$said"; fi ;; esac
  fi
  if [ "$(echo "$cores" | wc -w)" -lt 2 ]; then echo "left  2 processors: this machine gives fewer cores"
  else
    timeout 120 taskset -c "$two" "$tmp/grouped" heavy > "$tmp/times"
    for w in one first after; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 4p > "$tmp/$w.took"; done
    whole=$(cat "$tmp/one.took")
    for w in first after; do
      par=$(cat "$tmp/$w.took"); case $w in first) what="alone" ;; *) what="after light groups" ;; esac
      case $whole$par in ''|*[!0-9]*) bad "two lines that cost, $what ($target), gave no times"; continue ;; esac
      said="two lines that cost, $what, on 2 processors ($target): $par ns, one of them $whole ns, at most 1.1 times"
      if [ $((par * 10)) -le $((whole * 11)) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  fi
  timeout 120 taskset -c "$one" "$tmp/slept" > "$tmp/times"
  for w in seq par; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w"; done
  seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
  case $seq$par in ''|*[!0-9]*) bad "the pieces that sleep on one processor ($target) gave no times" ;; *)
    said="eight pieces that sleep 20 ms, on one processor ($target): $par ns, one of them $seq ns, at most 1.5 times"
    if [ $((par * 2)) -le $((seq * 3)) ]; then echo "ok    $said"; else bad "$said"; fi ;; esac
  for how in reply loop; do
    timeout 60 taskset -c "$one" "$tmp/lines" "$how" > "$tmp/times" 2>&1; st=$?
    got=$(sort -u "$tmp/times" | tr '\n' ' '); n=$(wc -l < "$tmp/times")
    # the numbers of the lines: 1 1, 2 2 2, 0 1 1 3 2
    if [ "$st" -eq 0 ] && [ "$n" -eq 20 ] && [ "$got" = "11 222 1132 " ]; then echo "ok    lines that wait for a later one, by $how, on one processor ($target): all end"
    else bad "lines that wait for a later one, by $how, on one processor ($target): status $st, $n rounds, $got"; fi
  done
  timeout 60 taskset -c "$one" "$tmp/met" > "$tmp/times" 2>&1; st=$?
  got=$(sort -u "$tmp/times" | tr '\n' ' '); n=$(wc -l < "$tmp/times")
  if [ "$st" -eq 0 ] && [ "$n" -eq 20 ] && [ "$got" = "2 2 " ]; then echo "ok    a piece and a line that wait for a connection the one after them makes, on one processor ($target): all end"
  else bad "a piece and a line that wait for a connection the one after them makes, on one processor ($target): status $st, $n rounds, $got"; fi
  if [ "$(echo "$cores" | wc -w)" -lt 8 ]; then echo "left  8 processors: this machine gives fewer cores"
  else
    timeout 120 taskset -c "$(first 8)" "$tmp/after" > "$tmp/took"
    apart=$(sed -n 's/^alone \([0-9]*\) .*/\1/p' "$tmp/took"); four=$(middle "$tmp/took")
    case $apart$four in ''|*[!0-9]*) bad "the pieces that cost after light ones ($target) gave no times" ;; *)
      said="four pieces that cost, after light ones, on 8 processors ($target): $four ns, one of them alone $apart ns, at most 1.5 times"
      if [ $((four * 2)) -le $((apart * 3)) ]; then echo "ok    $said"; else bad "$said"; fi ;; esac
  fi
  for n in 1 2 4 8; do : > "$tmp/light.$n"; done
  for run in 0 1 2 3 4 5 6 7; do
    for n in 1 2 4 8; do
      [ "$(echo "$cores" | wc -w)" -lt "$n" ] && continue
      timeout 120 taskset -c "$(first "$n")" "$tmp/light" > "$tmp/took"
      [ "$run" -gt 0 ] && sed -n 's/ 160008000000$/ &/p' "$tmp/took" >> "$tmp/light.$n"
    done
  done
  alone=$(middle "$tmp/light.1")
  for n in 2 4 8; do
    [ -s "$tmp/light.$n" ] || { echo "left  $n processors: this machine gives fewer cores"; continue; }
    par=$(middle "$tmp/light.$n")
    said="200 000 ranges of eight light pieces on $n processors ($target): $par ns, on one $alone ns, at most 1.1 times"
    if [ $((par * 10)) -le $((alone * 11)) ]; then echo "ok    $said"; else bad "$said"; fi
  done
done
# the table once more, its text for LLVM kept: each read of the word that says somebody is free is still there after `opt`
if RIDGUN_NO_CACHE=1 RIDGUN_KEEP_IR="$tmp/kept.ll" timeout 300 "$ridgunc" build "$tmp/rows.ridgun" -o "$tmp/rows" --quiet --target x86_64-linux > "$tmp/log" 2>&1; then
  (cd "$tmp" && csplit -z -s -f kept.part. kept.ll '/^target datalayout/' '{*}')
  before=$(cat "$tmp"/kept.part.* | grep -c 'load atomic')
  for part in "$tmp"/kept.part.*; do opt -O2 -S "$part" -o "$part.o2" 2>> "$tmp/log" || bad "opt refuses a part of the table: $(tail -n 2 "$tmp/log")"; done
  after=$(cat "$tmp"/kept.part.*.o2 | grep -c 'load atomic')
  said="the word that says somebody is free, read before a stretch or a place: $before atomic reads in the text for LLVM, $after after opt"
  if [ "$before" -gt 0 ] && [ "$after" -ge "$before" ]; then echo "ok    $said"; else bad "$said"; fi
else bad "the table did not build with its text kept"; cat "$tmp/log"; fi
[ "$failed" -eq 0 ] && echo "ok    a program held to few processors loses nothing"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
