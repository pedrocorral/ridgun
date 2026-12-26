#!/bin/sh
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
#   on each element: 65 536 rows and 262 144, on one processor and on eight. A row takes less than a nanosecond there, so what a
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
#   The light pieces nothing weighs: a function held in a record, which of two is known in the run alone, over 8 numbers 200 000 times and over
#   100 000 once, by `map` and by `||map`, on one processor, two, four and eight: the middle of nine rounds is at most 1.1 times and 100 ns a
#   call, the fixed cost FR-COMP-047 gives (point 15 and AC-12; FINDINGS E952).
#   What a thread runs while it waits for a piece (three processors): the first thread waits for a piece a worker took, while a
#   piece of another thread lies on offer that waits for the message the first sends after its group. It must not run that
#   piece on top of its own wait: the message would never be sent (FINDINGS E841). In both orders of the two lines.
#   The offers of a range nobody helps with: `||map` over 1 000 and over 1 000 000 numbers, on one processor, offers at most
#   10 and 20 pieces for the numbers, the halvings of the range, so the lock of the offers is taken that many times and not for each piece
#   (16 R15), and before them the halvings of the pages of the list it makes, a range of their own. A map in place of a tensor makes
#   no block, so its numbers alone are counted, by a function that calls itself, asked about before each. tests/runtime/offers.ll counts them, put before `rg_offer` as the program is linked.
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
        || spun (start + 500) 10 -> q
        || spun (start + 250) 20 -> p
        s = ask 1 to gate
        echo (q + p) s (receive from r)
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
        || spun (start + 250) 20 -> p
        || spun (start + 500) 10 -> q
        s = ask 1 to gate
        echo (q + p) s (receive from r)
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
cat > "$tmp/placed.ridgun" <<'R'
fn :: even from Int => Int
      even from x =
        | x % 2 == 0 => x
        | otherwise => 2 + (even from (x - 1))

fn :: long as [String] => Int
      long as (_:n:_) =  str to int n
      long as _ =  0

fn :: main => ()
      main =
        n = long as (cli args)
        t = Tensor[Int * n] with 7
        t ||map even from in place -> ()
        echo ((tensor sum t) / 8)
R
mkdir -p "$tmp/tools"
ld=$(command -v ld) || exit 1
llc -O2 -filetype=obj tests/runtime/offers.ll -o "$tmp/offers.o" || exit 1
printf '#!/bin/sh\nexec "%s" --wrap=rg_offer "$@" "%s"\n' "$ld" "$tmp/offers.o" > "$tmp/tools/ld"
chmod +x "$tmp/tools/ld"
# the halvings of so many
halvings() { awk -v n="$1" 'BEGIN { for (h = 0; n > 1; h++) n = int((n + 1) / 2); print h }'; }
for p in placed ranged; do
if PATH="$tmp/tools:$PATH" RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/$p.ridgun" -o "$tmp/$p" --quiet --target x86_64-linux > "$tmp/log" 2>&1; then
  for n in 1000 1000000; do
    # the pages of 2 MiB a list of n numbers may lie in: as many as it fills, and one more
    case $p in placed) pages=0 ;; *) pages=$((n * 8 / 2097152 + 2)) ;; esac
    most=$(($(halvings $n) + $(halvings $pages)))
    # an addition to each of 1 000 numbers is known to lie within one stretch, so nothing of it is offered (16 R18)
    case "$p $n" in "ranged 1000") least=0 ;; *) least=1 ;; esac
    got=$(timeout 30 taskset -c "$one" "$tmp/$p" "$n" 2> "$tmp/letters"); st=$?; offers=$(wc -c < "$tmp/letters")
    if [ "$st" -eq 0 ] && [ "$got" = "$n" ] && [ "$offers" -ge "$least" ] && [ "$offers" -le "$most" ]; then echo "ok    a range of $n pieces nobody helps with, and $pages pages of its list: $offers offers, $least at least and $most at most"
    else bad "a range of $n pieces nobody helps with, and $pages pages of its list: status $st, $offers offers, $least at least and $most at most, said $(printf %s "$got")"; fi
  done
else bad "the range with its offers counted ($p) does not build: $(cat "$tmp/log")"; fi
done

for target in x86_64-linux x86_64-elf; do
  for p in outside outsideb; do
    RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/$p.ridgun" -o "$tmp/$p" --quiet --target "$target" > "$tmp/log" 2>&1 || {
      bad "$p ($target) does not build: $(cat "$tmp/log")"; continue; }
    got=$(timeout 10 taskset -c "$three" "$tmp/$p" 2>&1); st=$?
    if [ "$st" -eq 0 ] && [ "$got" = "30 1 3" ]; then echo "ok    a thread that waits for a piece, $p, $target: it runs nothing from outside it"
    else bad "a thread that waits for a piece, $p, $target: status $st, $(printf %s "$got")"; fi
  done
  for p in waits maps rows costs light weighed after; do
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
  for n in 1 8; do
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
    for run in "200000 8" "1 100000"; do
      timeout 120 taskset -c "$(first "$n")" "$tmp/weighed" $run > "$tmp/times"
      for w in seq par; do sed -n "s/^$w \([0-9]*\) [0-9]*$/\1/p" "$tmp/times" | sort -n | sed -n 5p > "$tmp/$w"; done
      seq=$(cat "$tmp/seq"); par=$(cat "$tmp/par")
      case $seq$par in ''|*[!0-9]*) bad "the light pieces nothing weighs on $n processors ($target) gave no times"; continue ;; esac
      said="light pieces nothing weighs, ranges and pieces $run, on $n processors ($target): $par ns, \`map\` $seq ns, at most 1.1 times and 100 ns a call"
      if [ $((par * 10)) -le $((seq * 11 + 1000 * ${run% *})) ]; then echo "ok    $said"; else bad "$said"; fi
    done
  done
  if [ "$(echo "$cores" | wc -w)" -lt 8 ]; then echo "left  8 processors: this machine gives fewer cores"
  else
    timeout 120 taskset -c "$(first 8)" "$tmp/after" > "$tmp/took"
    one=$(sed -n 's/^alone \([0-9]*\) .*/\1/p' "$tmp/took"); four=$(middle "$tmp/took")
    case $one$four in ''|*[!0-9]*) bad "the pieces that cost after light ones ($target) gave no times" ;; *)
      said="four pieces that cost, after light ones, on 8 processors ($target): $four ns, one of them alone $one ns, at most 1.5 times"
      if [ $((four * 2)) -le $((one * 3)) ]; then echo "ok    $said"; else bad "$said"; fi ;; esac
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
[ "$failed" -eq 0 ] && echo "ok    a program held to few processors loses nothing"
exit $failed
