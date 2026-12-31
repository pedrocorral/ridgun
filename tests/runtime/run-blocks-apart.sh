#!/bin/sh
# @tests TS-COMP-031
# aspect: speed, result, neighbours
# What the build knows of two blocks is not asked again when the program runs (FR-COMP-031 point 16, design 16 R9): a loop over the elements of
# tensors is written for several lanes by LLVM, and it begins with a test that two blocks are apart only where they may be one.
#   speed:      a loop that makes two tensors; one that writes over a tensor at its last use and reads another; one that writes over a tensor it
#               alone reads: each is written for several lanes, with no such test.
#   neighbours: a function that writes one of two tensors it is given, which may be one, keeps the test.
#   result:     each program gives its values, at a size under a register and at one over it.
# The text is asked, and not a time: a test of two addresses is some instructions a loop, lost in what the machine does beside it.
# Run from the repository root:  RIDGUN=<ridgunc> sh tests/runtime/run-blocks-apart.sh      ends with 77 when opt is not here
set -u
ulimit -v 6000000
ridgunc=$(readlink -f "${RIDGUN:-bin/ridgunc}")
real=$(command -v opt) || { echo "not run  blocks apart: opt is not here"; exit 77; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# The tool the build calls, and beside its work the same work written as text, one file for each call.
mkdir "$tmp/told"
python3 -I - "$tmp/told/opt" "$real" <<'P'
import sys
where, real = sys.argv[1:]
open(where, 'w').write('''#!/usr/bin/python3 -I
import os, subprocess, sys, tempfile
asked = sys.argv[1:]
kept = [w for i, w in enumerate(asked) if w != '-o' and (i == 0 or asked[i - 1] != '-o')]
f, name = tempfile.mkstemp(suffix='.ll', dir=os.environ['WRITTEN'])
os.close(f)
if subprocess.run([%r] + kept + ['-S', '-o', name]).returncode: sys.exit(1)
os.execv(%r, [%r] + asked)
''' % (real, real, real))
P
chmod +x "$tmp/told/opt"
failed=0
# asked <name> <tests: none or some> <values expected>: the program of that name, built, run and read.
asked() {
  mkdir "$tmp/$1.text"
  if ! PATH="$tmp/told:$PATH" WRITTEN="$tmp/$1.text" RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build "$tmp/$1.ridgun" -o "$tmp/$1" --quiet > "$tmp/$1.said" 2>&1; then
    echo "FAIL  blocks apart, $1: not built"; cat "$tmp/$1.said"; failed=1; return
  fi
  got="$("$tmp/$1" 3) | $("$tmp/$1" 1000)"
  [ "$got" = "$3" ] || { echo "FAIL  blocks apart, $1: values $got, expected $3"; failed=1; }
  lanes=$(cat "$tmp/$1.text"/*.ll | grep -c '^vector\.body[a-z0-9.]*:')
  tests=$(cat "$tmp/$1.text"/*.ll | grep -c '^vector\.memcheck[a-z0-9.]*:')
  if [ "$lanes" -lt 1 ]; then echo "FAIL  blocks apart, $1: no loop is written for several lanes"; failed=1; return; fi
  case $2 in none) [ "$tests" -eq 0 ] ;; some) [ "$tests" -ge 1 ] ;; esac || { echo "FAIL  blocks apart, $1: $lanes loops of several lanes, $tests tests at run time that two blocks are apart, expected $2"; failed=1; return; }
  echo "ok    blocks apart, $1: $lanes loops of several lanes, $tests tests at run time that two blocks are apart"
}
number='fn :: number [String] => Int
      number (_:a:_) =  str to int a
      number _ =  64
'
cat > "$tmp/two_made.ridgun" <<P
$number
fn :: both Tensor[Int * n] Tensor[Int * n] => Tensor[Int * n] Tensor[Int * n]
      both a b =
        s = a_i + b_i
        d = a_i - b_i
        (s, d)

fn :: main => ()
      main =
        n = number (cli args)
        a = Tensor[Int * n] with 5
        b = Tensor[Int * n] with 2
        s, d = both a b
        echo (s_(0)) (d_(n - 1)) (a_(0)) (b_(0))
P
cat > "$tmp/over_the_last.ridgun" <<P
$number
fn :: raised Int Tensor[Int * n] Tensor[Int * n] => Tensor[Int * n]
      raised k a b =
        | k == 0 => a
        | otherwise => raised (k - 1) (a_i * 2 + b_i) b

fn :: main => ()
      main =
        n = number (cli args)
        a = Tensor[Int * n] with 5
        b = Tensor[Int * n] with 2
        c = raised 3 a b
        echo (c_(0)) (c_(n - 1)) (b_(0))
P
cat > "$tmp/over_its_own.ridgun" <<P
$number
fn :: raised Int Tensor[Int * n] => Tensor[Int * n]
      raised k a =
        | k == 0 => a
        | otherwise => raised (k - 1) (a_i * 2 + a_i)

fn :: main => ()
      main =
        n = number (cli args)
        a = Tensor[Int * n] with 5
        c = raised 3 a
        echo (c_(0)) (c_(n - 1))
P
cat > "$tmp/perhaps_one.ridgun" <<P
$number
fn :: added to Tensor[Int * n] Tensor[Int * n] => ()
      added to a b =
        b_i = a_i + b_i

fn :: main => ()
      main =
        n = number (cli args)
        a = Tensor[Int * n] with 5
        b = Tensor[Int * n] with 2
        added to a b
        added to b b
        echo (a_(0)) (b_(0)) (b_(n - 1))
P
asked two_made none "7 3 5 2 | 7 3 5 2"
asked over_the_last none "54 54 2 | 54 54 2"
asked over_its_own none "135 135 | 135 135"
asked perhaps_one some "5 14 14 | 5 14 14"
[ $failed -eq 0 ] && echo "all blocks the build knows apart are asked nothing"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
