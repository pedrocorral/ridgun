#!/bin/sh
# @seconds 900
# @tests TS-COMP-047
# aspect: speed, memory, result, targets
# Each point of FR-COMP-047 that promises a program something, at sizes that double (its AC-9): the work written as the point
# says, beside the same work written by hand, in one program, for LLVM and for the encoder.
#   result:  the two forms of a pair print one number;
#   speed:   the instructions of a form grow as its rounds (growth.sh). Where the requirement gives a bound against the work by
#            hand, a round takes at most that: a tenth more for a known function (AC-4), three tenths between ways to write a step (AC-11);
#   blocks:  the blocks made and the counts moved in a run of 4 000 rounds are those of a run of 1 000, where the point says that a
#            round makes or moves none. They are counted by the runtime: the program is linked by LLVM's way with a copy of it that counts at
#            the one place a block is made and the two where a count moves;
#   memory:  the peak at four times the rounds is at most 256 KB over the peak at n; where a list or a text is made as long
#            as the rounds, it is at most a tenth over that of the form by hand.
#   point 1: two functions of 40 parameters that call each other last, beside one that calls itself;
#   point 2: a list and a text made longer as the first argument, inside a constructor and bound to a name, beside the last argument;
#   point 3: a record with a number, a pair and a record, each part read once and the record made again of others;
#   point 4: a record, a pair and a constructor made again of all their parts, beside the value handed on;
#   point 5: a pair and a record built by a small function and only taken apart, beside the values themselves;
#   point 6: a function of the user given a lambda that captures two locals, beside the round that does its work;
#   point 7: a list read through a name in a function, beside its length asked in place;
#   point 9: two functions of 12 parameters and 40 locals that call each other last, read a field of a record and give it to a small function;
#   point 14: a step on two tensors with the counter first and the stop as a guard, with it last and the stop as a clause, and in place;
#   point 16: an element, a row, a column, every element of a table and of three dimensions written in a function, seen by a second name.
#   point 17: values some ways of a choice compute and a later choice asks for, beside each way written out: at most its 5 in 100 more (AC-15 and AC-16 are cases of perf);
# Point 15 is run-processors.sh; points 8 and 10 to 13 are of the compiler and of every program (TS-COMP-047 names their groups).
# Run from the repository root:  sh tests/runtime/run-points.sh [form...]    RIDGUNC=/path/to/ridgunc
# `--program FILE TABLE` writes the program and the table of its forms, and runs nothing (tests/peaks.sh).
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/points.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
. "$repo/tests/runtime/growth.sh"

# NAME, the function it calls last: forty numbers, the first the rounds left, the others handed on one place further.
forty() { awk -v f="$1" -v g="$2" 'BEGIN {
  printf "fn :: %s", f; for (i = 0; i < 40; i++) printf " Int"; printf " => Int\n      %s", f; for (i = 0; i < 40; i++) printf " p%d", i
  printf " =\n        | p0 <= 0 => p1 * 3 + p2\n        | otherwise => %s (p0 - 1)", g; for (i = 2; i < 40; i++) printf " p%d", i; printf " (p1 + 1)\n\n" }'; }
# NAME, the function it calls last: twelve parameters, of which one is a record, and forty locals; what a round adds is 1.
twelve() { awk -v f="$1" -v g="$2" 'BEGIN {
  printf "fn :: %s Bag Int Int", f; for (i = 5; i <= 13; i++) printf " Int"; printf " => Int\n      %s b n acc", f; for (i = 5; i <= 13; i++) printf " p%d", i
  printf " =\n"; for (i = 1; i <= 40; i++) if (i == 1) printf "        l1 = p5 + n\n"; else printf "        l%d = l%d + p%d\n", i, i - 1, 5 + i % 9
  printf "        | n == 0 => acc\n        | otherwise => %s b (n - 1) (acc + (bg_count b) + (count of bag b) + l40 - n - 41)", g; for (i = 5; i <= 13; i++) printf " p%d", i; printf "\n\n" }'; }
called() { awk -v f="$1" 'BEGIN { printf "        | \"%s\" => %s n", f, f; for (i = 1; i < 40; i++) printf " %d", i; printf "\n" }'; }
{ forty turning tossing; forty tossing turning; forty alone alone; twelve wide wider; twelve wider wide; cat <<'END'
type Inner = in_left: Int, in_right: Int
type Bag = bg_count: Int, bg_pair: (Int, Int), bg_inner: Inner
type Held = Held [Int] Int
type Written = Written String Int
type Shape = Dot Int Int | Line Int

fn :: count of bag Bag => Int
      count of bag (Bag c _ _) =  c

fn :: list first [Int] Int Int => Int
      list first xs k n =
        | k >= n => list len xs
        | otherwise => list first (xs :: [k]) (k + 1) n

fn :: list inside Held Int => Int
      list inside (Held xs k) n =
        | k >= n => list len xs
        | otherwise => list inside (Held (xs :: [k]) (k + 1)) n

fn :: list named [Int] Int Int => Int
      list named xs k n =
        | k >= n => list len xs
        | otherwise =>
          more = xs :: [k]
          list named more (k + 1) n

fn :: list handed Int Int [Int] => Int
      list handed k n xs =
        | k >= n => list len xs
        | otherwise => list handed (k + 1) n (xs :: [k])

fn :: text first String Int Int => Int
      text first s k n =
        | k >= n => str len s
        | otherwise => text first (s + "abc") (k + 1) n

fn :: text inside Written Int => Int
      text inside (Written s k) n =
        | k >= n => str len s
        | otherwise => text inside (Written (s + "abc") (k + 1)) n

fn :: text named String Int Int => Int
      text named s k n =
        | k >= n => str len s
        | otherwise =>
          more = s + "abc"
          text named more (k + 1) n

fn :: text handed Int Int String => Int
      text handed k n s =
        | k >= n => str len s
        | otherwise => text handed (k + 1) n (s + "abc")

fn :: parts taken Int Bag => Int
      parts taken n b =
        c = bg_count b
        x, y = bg_pair b
        i = bg_inner b
        | n == 0 => c + x * 2 + y * 3 + (in_left i) * 5 + (in_right i) * 7
        | otherwise => parts taken (n - 1) (Bag ((c * 31 + x) % 1000003) (y, x) (Inner (in_right i) (in_left i)))

fn :: bag again Int Bag Int => Int
      bag again n b acc =
        c = bg_count b
        p = bg_pair b
        i = bg_inner b
        | n == 0 => acc
        | otherwise => bag again (n - 1) (Bag c p i) ((acc * 31 + c + n) % 1000003)

fn :: bag handed Int Bag Int => Int
      bag handed n b acc =
        c = bg_count b
        | n == 0 => acc
        | otherwise => bag handed (n - 1) b ((acc * 31 + c + n) % 1000003)

fn :: pair again Int (Int, Int) Int => Int
      pair again n (a, b) acc =
        | n == 0 => acc
        | otherwise => pair again (n - 1) (a, b) ((acc * 31 + a + b) % 1000003)

fn :: pair handed Int (Int, Int) Int => Int
      pair handed n p acc =
        a, b = p
        | n == 0 => acc
        | otherwise => pair handed (n - 1) p ((acc * 31 + a + b) % 1000003)

fn :: shape again Int Shape Int => Int
      shape again n (Dot a b) acc =
        | n == 0 => acc
        | otherwise => shape again (n - 1) (Dot a b) ((acc * 31 + a + b) % 1000003)
      shape again n (Line a) acc =
        | n == 0 => acc
        | otherwise => shape again (n - 1) (Line a) ((acc * 31 + a) % 1000003)

fn :: shape handed Int Shape Int => Int
      shape handed n s acc =
        k = s ->
          | Dot a b => a + b
          | Line a => a
        | n == 0 => acc
        | otherwise => shape handed (n - 1) s ((acc * 31 + k) % 1000003)

fn :: swapped Int Int => (Int, Int)
      swapped a b =  (b, a + 1)

fn :: inner of Int Int => Inner
      inner of a b =  Inner (a + b) (a + 2)

fn :: pair apart Int Int Int => Int
      pair apart n a b =
        x, y = swapped a b
        | n == 0 => a * 3 + b
        | otherwise => pair apart (n - 1) (x % 1000003) (y % 1000003)

fn :: pair spared Int Int Int => Int
      pair spared n a b =
        | n == 0 => a * 3 + b
        | otherwise => pair spared (n - 1) (b % 1000003) ((a + 1) % 1000003)

fn :: record apart Int Int Int => Int
      record apart n a b =
        i = inner of a b
        | n == 0 => a * 3 + b
        | otherwise => record apart (n - 1) ((in_left i) % 1000003) ((in_right i) % 1000003)

fn :: record spared Int Int Int => Int
      record spared n a b =
        | n == 0 => a * 3 + b
        | otherwise => record spared (n - 1) ((a + b) % 1000003) ((a + 2) % 1000003)

fn :: turned by (Int Int => Int) Int Int => Int
      turned by f n acc =
        | n == 0 => acc
        | otherwise => turned by f (n - 1) (f acc n)

fn :: captured Int Int Int => Int
      captured a b n =  turned by (acc k => (acc * a + k + b) % 1000003) n 1

fn :: written out Int Int Int Int => Int
      written out a b n acc =
        | n == 0 => acc
        | otherwise => written out a b (n - 1) ((acc * a + n + b) % 1000003)

fn :: length of [Int] => Int
      length of xs =
        ys = xs
        list len ys

fn :: read through [Int] Int Int => Int
      read through xs n acc =
        | n == 0 => acc
        | otherwise => read through xs (n - 1) ((acc * 31 + (length of xs) + n) % 1000003)

fn :: read there [Int] Int Int => Int
      read there xs n acc =
        | n == 0 => acc
        | otherwise => read there xs (n - 1) ((acc * 31 + (list len xs) + n) % 1000003)

fn :: step first Int Tensor[U32 * 64] Tensor[U32 * 64] => Int
      step first k a b =
        | k <= 0 => a_(3) + b_(5)
        | otherwise =>
          a1 = a_i + b_i
          b1 = b_i xor a1_i
          step first (k - 1) a1 b1

fn :: step last Tensor[U32 * 64] Tensor[U32 * 64] Int => Int
      step last a b 0 =  a_(3) + b_(5)
      step last a b k =
        a1 = a_i + b_i
        b1 = b_i xor a1_i
        step last a1 b1 (k - 1)

fn :: step there Tensor[U32 * 64] Tensor[U32 * 64] Int => Int
      step there a b k =
        | k <= 0 => a_(3) + b_(5)
        | otherwise =>
          a_i = a_i + b_i
          b_i = b_i xor a_i
          step there a b (k - 1)

fn :: elements written Tensor[Int * 8] Int => ()
      elements written t n =
        | n == 0 => ()
        | otherwise =>
          t_(n % 8) = t_(n % 8) + n
          elements written t (n - 1)

fn :: tables written Tensor[Int * 4 * 8] Tensor[Int * 2 * 4 * 8] Int => ()
      tables written w c n =
        | n == 0 => ()
        | otherwise =>
          w_ij = (w_ij + 1) % 1009
          c_ijk = (c_ijk + 3) % 1013
          tables written w c (n - 1)

fn :: lines written Tensor[Int * 4 * 8] Tensor[Int * 8] Tensor[Int * 4] Int => ()
      lines written w r c n =
        | n == 0 => ()
        | otherwise =>
          w_(n % 4,) = r
          w_(,n % 8) = c
          lines written w r c (n - 1)

fn :: elements seen Int => Int
      elements seen n =
        t = Tensor[Int * 8] with 0
        u = t
        elements written t n
        (tensor sum u) - n * (n + 1) / 2 + n

fn :: tables seen Int => Int
      tables seen n =
        w = Tensor[Int * 4 * 8] with 0
        c = Tensor[Int * 2 * 4 * 8] with 0
        v = w
        d = c
        tables written w c n
        v_(3, 7) + d_(1, 3, 7) - (n % 1009) - ((3 * n) % 1013) + n

-- the last round writes the row 1 with threes and then the column 1 with fives
fn :: lines seen Int => Int
      lines seen n =
        w = Tensor[Int * 4 * 8] with 0
        v = w
        lines written w (Tensor[Int * 8] with 3) (Tensor[Int * 4] with 5) n
        v_(1, 0) + v_(2, 1) - 8 + n

-- each round holds the list once more
fn :: held again [Int] Int [[Int]] => Int
      held again xs n all =
        | n == 0 => list len all
        | otherwise => held again xs (n - 1) (all :: [xs])

-- Values that some ways of a choice compute and that a second choice asks for, and the four ways written out.
fn :: lines after Int Int => Int
      lines after n acc =
        first =
          | n % 3 == 0 => twice
          | otherwise => 5
        | n <= 0 => acc
        | n % 2 == 0 => lines after (n - 1) ((first + twice) % 1000003)
        | otherwise => lines after (n - 1) ((first + mixed) % 1000003)

        || acc * 2 + n -> twice
        || acc xor n -> mixed

fn :: ways apart Int Int => Int
      ways apart n acc =
        | n <= 0 => acc
        | n % 3 == 0 =>
          twice = acc * 2 + n
          | n % 2 == 0 => ways apart (n - 1) ((twice + twice) % 1000003)
          | otherwise => ways apart (n - 1) ((twice + (acc xor n)) % 1000003)
        | n % 2 == 0 => ways apart (n - 1) ((5 + acc * 2 + n) % 1000003)
        | otherwise => ways apart (n - 1) ((5 + (acc xor n)) % 1000003)

fn :: small bag => Bag
      small bag =  Bag 1 (2, 3) (Inner 4 5)

fn :: words of Int => Tensor[U32 * 64]
      words of k =
        t = Tensor[U32 * 64] with 1
        t_(k) = 7
        t

fn :: run form String Int => Int
      run form form n =  form ->
END
called turning; called alone; cat <<'END'
        | "list_first" => list first [] 0 n
        | "list_inside" => list inside (Held [] 0) n
        | "list_named" => list named [] 0 n
        | "list_handed" => list handed 0 n []
        | "text_first" => text first "" 0 n
        | "text_inside" => text inside (Written "" 0) n
        | "text_named" => text named "" 0 n
        | "text_handed" => text handed 0 n ""
        | "parts_taken" => parts taken n (small bag)
        | "bag_again" => bag again n (small bag) 1
        | "bag_handed" => bag handed n (small bag) 1
        | "pair_again" => pair again n (n, 3) 1
        | "pair_handed" => pair handed n (n, 3) 1
        | "shape_again" => shape again n (Dot n 3) 1
        | "shape_handed" => shape handed n (Dot n 3) 1
        | "pair_apart" => pair apart n 1 2
        | "pair_spared" => pair spared n 1 2
        | "record_apart" => record apart n 1 2
        | "record_spared" => record spared n 1 2
        | "captured" => captured 31 7 n
        | "written_out" => written out 31 7 n 1
        | "read_through" => read through [n, 2, 3] n 1
        | "read_there" => read there [n, 2, 3] n 1
        | "step_first" => step first n (words of 3) (words of 5)
        | "step_last" => step last (words of 3) (words of 5) n
        | "step_there" => step there (words of 3) (words of 5) n
        | "elements_seen" => elements seen n
        | "tables_seen" => tables seen n
        | "lines_after" => lines after n 1
        | "ways_apart" => ways apart n 1
        | "wide" => wide (small bag) n 0 1 1 1 1 1 1 1 1 1
        | "lines_seen" => lines seen n
        | "held_again" => held again [n, 2, 3] n []
        | otherwise => 0

fn :: main => ()
      main =  (cli args) ->
        | (_:(form:(n:_))) => echo (run form form (str to int n))
        | otherwise => echo 0
END
} > "$tmp/points.ridgun"

# Point; the form; the same work by hand (- when none); what a round of the form may take of its instructions, in hundredths (0 when no bound is given); and
# what no round may make or move: blocks, counts, both, or - .
cat > "$tmp/table" <<'END'
1 turning alone 0 both
2 list_first list_handed 0 -
2 list_inside list_handed 0 -
2 list_named list_handed 0 -
2 text_first text_handed 0 -
2 text_inside text_handed 0 -
2 text_named text_handed 0 -
3 parts_taken - 0 both
4 bag_again bag_handed 0 both
4 pair_again pair_handed 0 both
4 shape_again shape_handed 0 both
5 pair_apart pair_spared 0 both
5 record_apart record_spared 0 both
6 captured written_out 110 both
7 read_through read_there 0 counts
9 wide - 0 both
14 step_first step_there 130 blocks
14 step_last step_there 130 blocks
14 step_there step_last 130 blocks
16 elements_seen - 0 blocks
16 tables_seen - 0 blocks
16 lines_seen - 0 blocks
17 lines_after ways_apart 105 both
END
if [ "${1:-}" = --program ]; then cp "$tmp/points.ridgun" "$2" && cp "$tmp/table" "$3"; exit; fi

# The copy of the runtime that counts, linked with the objects of the program in the place of the runtime of the compiler.
cp -r src/main/runtime "$tmp/runtime"
awk '{ print }
  /^define i64 @rg_alloc\(i64 %n\)/ { made = 1 }
  made && /^entry:/ { print "  call void @unit_block()"; put++; made = 0 }
  END { print "@unit_seen = global [2 x i64] zeroinitializer"
        print "define void @unit_block() {\n  %o = atomicrmw add ptr @unit_seen, i64 1 monotonic\n  ret void\n}"
        print "define void @unit_count() {\n  %o = atomicrmw add ptr getelementptr (i64, ptr @unit_seen, i64 1), i64 1 monotonic\n  ret void\n}"
        exit put != 1 }' src/main/runtime/core/heap.ll > "$tmp/runtime/core/heap.ll" || { echo "FAIL  points: a block is made otherwise than this test knows"; exit 1; }
awk '{ print }
  /^define (void|i64) @rg_rc_(inc|dec)\(i64 %a\)/ { moved = 1 }
  moved && /^entry:/ { print "  call void @unit_count()"; put++; moved = 0 }
  END { print "declare void @unit_count()"; exit put != 2 }' src/main/runtime/core/threads.ll > "$tmp/runtime/core/threads.ll" || { echo "FAIL  points: a count moves otherwise than this test knows"; exit 1; }
awk '{ print }
  /^define void @rg_work_settle\(\)/ { ends = 1 }
  ends && /^entry:/ { print "  %unit = call i64 @__rg_pal_write(i64 2, i64 ptrtoint (ptr @unit_seen to i64), i64 16)"; put++; ends = 0 }
  /^declare i64 @__rg_pal_write\(/ { known = 1 }
  END { if (!known) print "declare i64 @__rg_pal_write(i64, i64, i64)"; print "@unit_seen = external global [2 x i64]"; exit put != 1 }' src/main/runtime/core/agents.ll > "$tmp/runtime/core/agents.ll" || {
  echo "FAIL  points: a program ends otherwise than this test knows"; exit 1; }
sh "$tmp/runtime/build-linux.sh" x86_64 "$tmp/counting.o" > "$tmp/log" 2>&1
[ -s "$tmp/counting.o" ] || { echo "FAIL  points: the runtime that counts is not built: $(cat "$tmp/log")"; exit 1; }
. tests/runtime/objects-kept.sh
if ! objects_kept "$tmp/points.ridgun" "$tmp/parts" > "$tmp/log" 2>&1; then
  echo "FAIL  points: the program is refused: $(cat "$tmp/log")"; exit 1
fi
ld -T tests/runtime/program.lds "$tmp"/parts/*.o "$tmp/counting.o" -o "$tmp/seen" > "$tmp/log" 2>&1 || { echo "FAIL  points: the runtime that counts does not link: $(cat "$tmp/log")"; exit 1; }
# seen <form> <rounds>: the blocks made and the counts moved in that run
seen() { timeout 10 "$tmp/seen" "$1" "$2" 2>&1 > /dev/null | od -An -t d8 | awk 'NF == 2 { print $1, $2 }'; }
if [ $# -eq 0 ]; then
  while read -r point form other most none; do
    few=$(seen "$form" 1000); many=$(seen "$form" 4000)
    case $none in -) continue ;; blocks) a=${few% *}; b=${many% *} ;; counts) a=${few#* }; b=${many#* } ;; *) a=$few; b=$many ;; esac
    if [ -n "$few" ] && [ "$a" = "$b" ]; then echo "ok    points: point $point, $form: $none the same with 1000 and 4000 rounds ($few)"
    else echo "FAIL  points: point $point, $form: blocks made and counts moved $few with 1000 rounds and $many with 4000, no round may add to $none"; failed=1; fi
  done < "$tmp/table"
  # The counter sees what it is there for: a round that makes a list longer and holds another once more
  few=$(seen held_again 1000); many=$(seen held_again 4000)
  if [ "${many% *}" -gt "${few% *}" ] && [ "${many#* }" -ge $((${few#* } + 3000)) ]; then echo "ok    points: a list held once more each round is seen: $few, then $many"
  else echo "FAIL  points: a list held once more each round is not seen: $few, then $many"; failed=1; fi
fi

ran() { exec $under "$tmp/points-$target" "$form" "$1"; }
peak() { exact_kb ran "$1"; }
bad() { echo "FAIL  points: point $point, $form ($target): $1"; failed=1; }
n=20000
for target in $back_ends; do
  if ! RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/points.ridgun" -o "$tmp/points-$target" --quiet --target "$target" > "$tmp/built" 2>&1; then
    echo "FAIL  points: the program is refused ($target): $(cat "$tmp/built")"; failed=1; continue
  fi
  while read -r point form other most none; do
    [ $# -eq 0 ] || case " $* " in *" $form "*) ;; *) continue ;; esac
    before=$failed
    said=$(timeout 10 "$tmp/points-$target" "$form" 1000 2>&1)
    want=1000; [ "$other" = - ] || want=$(timeout 10 "$tmp/points-$target" "$other" 1000 2>&1)
    [ "$form" = parts_taken ] && want=$(awk 'BEGIN { c = 1; x = 2; y = 3; l = 4; r = 5; for (k = 0; k < 1000; k++) { c = (c * 31 + x) % 1000003; t = x; x = y; y = t; t = l; l = r; r = t } print c + 2 * x + 3 * y + 5 * l + 7 * r }')
    [ "$said" = "$want" ] || { bad "1000 rounds print '$said', and by hand '$want'"; continue; }
    if grows "instructions ran" "$n" 100000; then steps=$grown; else bad "$grown"; continue; fi
    few=$(instructions ran "$n"); many=$(instructions ran $((4 * n)))
    small=$(peak "$n"); large=$(peak $((4 * n)))
    case $few$many$small$large in ''|*[!0-9]*) bad "a run gave no measure: $few, $many, $small, $large"; continue ;; esac
    round="$(awk -v a="$few" -v b="$many" -v n="$n" 'BEGIN { printf "%.1f", (b - a) / (3 * n) }')"; said="$round instructions a round"; allowed=$((small + 256))
    if [ "$other" != - ] && { [ "$most" -gt 0 ] || [ "$point" = 2 ]; }; then
      mine=$form; form=$other; few2=$(instructions ran "$n"); many2=$(instructions ran $((4 * n))); large2=$(peak $((4 * n))); form=$mine
      case $few2$many2$large2 in ''|*[!0-9]*) bad "the form by hand gave no measure: $few2, $many2, $large2"; continue ;; esac
      said="$said, by hand $(awk -v a="$few2" -v b="$many2" -v n="$n" 'BEGIN { printf "%.1f", (b - a) / (3 * n) }')"
      [ "$most" -eq 0 ] || [ $((100 * (many - few))) -le $((most * (many2 - few2))) ] || bad "$said: over $most hundredths of it"
      [ "$point" != 2 ] || allowed=$((large2 + large2 / 10))
    fi
    [ "$large" -le "$allowed" ] || bad "the peak is $small KB at $n rounds and $large at $((4 * n)), over $allowed"
    [ "$failed" -ne "$before" ] || echo "ok    points: point $point, $form ($target): $said; peak $small KB, then $large; $steps"
  done < "$tmp/table"
done
[ "$failed" -eq 0 ] && echo "ok    each point holds at sizes that double, on both back ends"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
