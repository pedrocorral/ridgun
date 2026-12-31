#!/bin/sh
# @tests TS-COMP-024
# @tests TS-COMP-005
# aspect: targets, speed, memory, result
# The forms of a pattern as nodes with a field for each part (`PatTensor`, `PatAs`, `PatRank`,
# FINDINGS E40), the shared cons node named by a number (E42) and `otherwise` as a word of a name
# (E41), on the targets and at a size where a copy would show.
#   targets: the cases of the three findings print what they expect on LLVM and on the pure x86-64
#            encoder;
#   speed:   a clause that gives back the list it took apart (`rot (a:as) n = rot ([a] :: as) ...`)
#            is called 20 000 times on a list of 200 000 numbers in under 2 s: the node is shared,
#            not built again (a copy each call would be 4 000 000 000 elements);
#   memory:  the same program stays under 64 MB at its peak;
#   result:  it prints the length and the head of the list it gives back.
# Run from the repository root:  sh tests/runtime/run-pattern-forms.sh
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
root=$PWD
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/patforms.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
. "$root/tests/runtime/growth.sh"

# expected <case>: the lines after `-- expect-output:`, without the comment and its indent.
expected() { awk '/^-- expect-output:/{p=1;next} p&&/^-- /{sub(/^--   /,"");sub(/^-- /,"");print;next} p{exit}' "$1"; }

for c in tests/cases/lists/two_lists_given_back_whole_in_one_clause_keep_each_its_own_name.ridgun \
         tests/cases/names/a_name_with_the_word_otherwise_is_read_as_its_name.ridgun \
         tests/cases/functions/a_name_for_the_whole_list_is_seen_by_a_lambda_inside.ridgun; do
  want=$(expected "$c")
  for target in x86_64-linux x86_64-elf; do
    exe=$tmp/$(basename "$c" .ridgun)-$target
    if RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$root/$c" -o "$exe" --target "$target" --quiet > "$exe.log" 2>&1; then
      got=$(timeout 60 "$exe" 2>&1)
    else
      got="(build failed: $(head -c 200 "$exe.log"))"
    fi
    if [ "$got" = "$want" ]; then
      echo "ok    pattern forms, targets: $(basename "$c") on $target"
    else
      echo "FAIL  pattern forms, targets: $(basename "$c") on $target printed '$got'"; failed=1
    fi
  done
done

cat > "$tmp/rot.ridgun" <<'SRC'
fn :: rot [Int] Int => [Int]
      rot [] _ =  []
      rot (a:as) 0 =  [a] :: as
      rot (a:as) n =  rot ([a] :: as) (n - 1)

fn :: upto Int Int [Int] => [Int]
      upto i n acc =
        | i >= n => acc
        | otherwise => upto (i + 1) n (acc :: [i])

fn :: head of [Int] => Int
      head of [] =  0 - 1
      head of (a:_) =  a

fn :: main => ()
      main =
        xs = upto 0 200000 []
        ys = rot xs 20000
        echo (list len ys)
        echo (head of ys)
SRC
if RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build "$tmp/rot.ridgun" -o "$tmp/rot" --quiet > "$tmp/rot.log" 2>&1; then
  start=$(date +%s%N)
  "$tmp/rot" > "$tmp/rot.out" 2>&1; rc=$?
  ms=$(( ($(date +%s%N) - start) / 1000000 ))
  out=$(tr '\n' ' ' < "$tmp/rot.out")
  if [ "$rc" -eq 0 ] && [ "$out" = "200000 0 " ]; then echo "ok    pattern forms, result: the list given back has 200000 numbers from 0"; else echo "FAIL  pattern forms, result: rc $rc, printed '$out'"; failed=1; fi
  if [ "$ms" -le 2000 ]; then echo "ok    pattern forms, speed: 20000 calls on 200000 numbers in $ms ms"; else echo "FAIL  pattern forms, speed: $ms ms, over 2000 ms (the node is copied)"; failed=1; fi
  # the peak is the one the system counted: a run of 15 ms is over before a look at it from outside
  rot() { exec $under "$tmp/rot"; }
  top=$(peak_kb rot 0)
  case $top in
    ''|*[!0-9]*) echo "FAIL  pattern forms, memory: the peak was not read: $top"; failed=1 ;;
    *) if [ "$top" -le 65536 ]; then echo "ok    pattern forms, memory: peak $top KB"; else echo "FAIL  pattern forms, memory: peak $top KB, over 65536 KB"; failed=1; fi ;;
  esac
else
  echo "FAIL  pattern forms: the program of the rebuilt list does not build: $(cat "$tmp/rot.log")"; failed=1
fi

cd /
[ "$failed" -eq 0 ] && echo "the forms of a pattern hold on the targets, and a list given back as it came is not copied"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
