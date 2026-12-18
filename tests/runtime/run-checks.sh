#!/bin/sh
# @tests TS-COMP-068
# aspect: result, errors, context, neighbours, speed, memory
# Stage 6, the checks of T and the rules of strict mode (front/check, design 06 and 12), through
# `ridgunc dump --stage 6s` (`--stage 6` for a case marked `-- no-strict`), which prints T, then the
# diagnostics of every stage up to 6:
#   errors:     small programs, each said once at its place with status 1: a line that drops the
#               value it gives in strict mode, named by the function it calls, with its module when
#               it is of another (FR-COMP-040 point 3); a guard block whose only line is the
#               otherwise arm (FR-COMP-038); reading and showing the elements of a tensor written
#               `Tensor` (FR-COMP-020 point 7);
#   result:     the cases of a `mut` name used after `send` (FR-COMP-009 point 7, ADR-0041) and of
#               `send a b to` and `ask a b to`, which pack the values in one message (FR-COMP-009
#               point 2), give no diagnostic, status 0;
#   context:    the same dropped value outside strict mode (`--stage 6`) is not said;
#   neighbours: every case of tests/cases that wants a build error gets its first wanted line,
#               the file named main.ridgun; every case that builds gives no diagnostic, but those
#               tests/runtime/declare-decided.txt holds and those this suite lists as open;
#   speed, memory: a program of n functions, each a line that drops a value, n = 1 000, 2 000 and
#               4 000: the instructions and the peak of the dump grow as n or n log n
#               (FR-COMP-047 points 11 to 13).
# Not covered here: targets (stage 6 reads no target; the build is covered by its own suites).
# Run from the repository root:  sh tests/runtime/run-checks.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/checks.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    checks: $1"; }
bad() { echo "FAIL  checks: $1"; failed=1; }
. "$repo/tests/runtime/growth.sh"

# dumped <stage> <file>: T and the diagnostics of a source, then its status.
dumped() { (ulimit -v 2000000; timeout 30 "$ridgunc" dump --stage "$1" "$2" 2>&1; echo "rc=$?"); }

# stage of <file>: 6s, or 6 for a case marked `-- no-strict`.
stage_of() { if grep -q -- '-- no-strict' "$1"; then echo 6; else echo 6s; fi; }

# refused <name> <stage> <source> <diagnostic> <count>: said that many times, status 1.
refused() {
  printf '%s' "$3" > "$tmp/r.ridgun"
  out=$(dumped "$2" "$tmp/r.ridgun")
  n=$(echo "$out" | grep -cF "$4")
  if [ "$n" -eq "$5" ] && echo "$out" | tail -1 | grep -qx 'rc=1'; then ok "$1"; else bad "$1: '$4' said $n times, $(echo "$out" | tail -1); $(echo "$out" | grep 'error at' | head -c 400)"; fi
}

# clean <name> <stage> <source>: no diagnostic, status 0.
clean() {
  printf '%s' "$3" > "$tmp/c.ridgun"
  out=$(dumped "$2" "$tmp/c.ridgun")
  if echo "$out" | tail -1 | grep -qx 'rc=0'; then ok "$1"; else bad "$1: $(echo "$out" | grep -v '^fn ' | head -c 400)"; fi
}

dropping='fn :: save String => String
      save s =
        echo s
        s

fn :: main => ()
      main =
        save "a"
        echo 1
'

refused "a dropped value in strict mode, said once" 6s "$dropping" 'strict mode: the line that calls `save` drops the value it gives (String)' 1
clean "the same dropped value outside strict mode" 6 "$dropping"

refused "a guard block of one otherwise arm, said once" 6s 'fn :: lone Int => Int
      lone n =
        | otherwise => n + 1

fn :: main => ()
      main =  echo (lone 1)
' 'a guard block whose only line is `| otherwise => e` always gives e' 1

refused "an element of a tensor written Tensor, read" 6s 'fn :: first Tensor => Int
      first t =  t_(0)

fn :: main => ()
      main =  echo (first (Tensor[Int * 3] with 1))
' 'reading an element needs the element type of the tensor' 1

refused "a tensor written Tensor, shown" 6s 'fn :: show Tensor => ()
      show t =  echo t

fn :: main => ()
      main =  show (Tensor[Int * 2] with 4)
' 'showing a tensor needs the element type of the tensor' 1

# result: the cases of a `mut` name used after a send, and of values sent as one message.
for f in tests/cases/agents/every_form_of_ask_and_send_reaches_its_agent.ridgun tests/cases/agents/stateless_fifo.ridgun $(grep -l 'FINDINGS E280' tests/cases/agents/*.ridgun); do
  out=$(dumped 6s "$f")
  if echo "$out" | tail -1 | grep -qx 'rc=0'; then ok "$f gives no diagnostic"; else bad "$f: $(echo "$out" | grep -v '^fn ' | head -c 400)"; fi
done

# neighbours: the cases that want a build error, then the cases that build.
open_cases="tests/cases/tensors/an_expression_of_more_than_twenty_tensors_of_other_types_fails.ridgun"
n=0; faults=""
for f in tests/cases/*/*.ridgun; do
  grep -q 'expect-build-error:' "$f" || continue
  case " $open_cases " in *" $f "*) continue ;; esac
  n=$((n + 1))
  want=$(grep -m1 'expect-build-error:' "$f" | sed 's/.*expect-build-error: //')
  got=$(dumped "$(stage_of "$f")" "$f" | grep -v '^fn ' | sed 's#tests/cases/[a-z0-9_-]*/[a-z0-9_]*\.ridgun#main.ridgun#')
  echo "$got" | grep -qF -- "$want" || faults="$faults
$f: wants '$want'; got $(echo "$got" | grep 'error' | head -1 | cut -c1-300)"
done
if [ -z "$faults" ]; then ok "the $n cases that want a build error get it at stage 6"; else bad "cases that do not get their build error:$faults"; fi
n=0; faults=""
for f in tests/cases/*/*.ridgun; do
  grep -q 'expect-build-error' "$f" && continue
  grep -q "^$f	" tests/runtime/declare-decided.txt && continue
  n=$((n + 1))
  out=$(dumped "$(stage_of "$f")" "$f" | grep -v '^fn ')
  echo "$out" | tail -1 | grep -qx 'rc=0' || faults="$faults
$f: $(echo "$out" | head -2 | cut -c1-300)"
done
if [ -z "$faults" ]; then ok "the $n cases that build give no diagnostic at stage 6"; else bad "cases with a diagnostic at stage 6:$faults"; fi

# speed and memory
dropping_of() {
  awk -v n="$1" 'BEGIN { printf "fn :: save Int => Int\n      save k =\n        echo k\n        k + 1\n\n"; for (i = 0; i < n; i++) printf "fn :: f%d => ()\n      f%d =\n        save %d -> ()\n        echo %d\n\n", i, i, i, i; printf "fn :: main => ()\n      main =  f0\n" }'
}
dropping_of 1000 > "$tmp/once.ridgun"
if dumped 6s "$tmp/once.ridgun" | tail -1 | grep -qx 'rc=0'; then ok "dropping_of 1 000: no diagnostic"; else bad "dropping_of 1 000: $(dumped 6s "$tmp/once.ridgun" | grep 'error at' | head -c 300)"; fi
each() { dropping_of "$1" > "$tmp/each.ridgun"; exec $under "$ridgunc" dump --stage 6s "$tmp/each.ridgun"; }
if grows "instructions each" 1000 2000000000; then ok "dropping_of instructions: $grown"; else bad "dropping_of speed, in instructions: $grown"; fi
if grows "peak_kb each" 1000 4096 4; then ok "dropping_of peak in KB: $grown"; else bad "dropping_of memory, in KB: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    the checks of stage 6"
exit $failed
