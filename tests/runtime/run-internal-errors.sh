#!/bin/sh
# aspect: errors, result
# A fault of the compiler itself is found by the verifier of its stage and said as an internal
# error that names the stage and the function, never passed on as a program that may run wrong:
#   - result: a function of L whose `Leave` names the `Block` around it has no fault;
#   - errors: a `Leave` to a label no `Block` around it has is a fault of L, said with the name of
#     the function (`verify l`, back/lir/lir).
# No source program can ask for it (that is the point), so a small program that has the verifier
# as a module gives it a function of L written by hand.
# Not covered: the status 70 with which the driver stops on such a fault (driver/pipeline), which
# no source reaches.
# Run from the repository root:  sh tests/runtime/run-internal-errors.sh
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
root=$PWD
probe="$root/src/test/ridgun/zz internal errors probe.ridgun"
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/internal.XXXXXX") || exit 1
trap 'rm -rf "$tmp"; rm -f "$probe"' EXIT
# the probe sits beside the unit tests for the time of the run: that is where a program
# finds the modules of the compiler
cat > "$probe" <<'EOF'
import common.map
import common.id
import common.span
import common.diag
import middle.lower.mir
import back.lir.lir

fn :: main => ()
      main =  probe (list nth or (cli args) 1 "")

fn :: leaving Int => LFn
      leaving k =  LFn (FnLink (OfSym (Sym 5))) 0 0 MapEmpty MapEmpty [Block (LLabel 1) [Leave (LLabel k)], Return (Imm 1)] Nothing

fn :: faults of Int => [Diag]
      faults of k =  l faults (s => "ghost fn") (s => Span (File 0) 0 0) (leaving k) (verify l (e => Nothing) (leaving k))

fn :: probe String => ()
      probe "known" =  echo (list len (faults of 1))
      probe "ghost" =  echo (str join ((faults of 9) map (d => diag_text d)) "|")
      probe _ =  echo "?"
EOF
failed=0
if ! timeout 600 "$ridgunc" build "$probe" -o "$tmp/probe" --quiet > "$tmp/build.log" 2>&1; then
  echo "FAIL  internal errors: the probe does not build"; head -c 400 "$tmp/build.log"; echo
  exit 1
fi
out=$(timeout 20 "$tmp/probe" known 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ "$out" = 0 ]; then echo "ok    internal errors: a Leave to the Block around it is no fault"; else echo "FAIL  internal errors: a Leave to its Block: status $rc, '$out'"; failed=1; fi
out=$(timeout 20 "$tmp/probe" ghost 2>&1); rc=$?
case $out in
  *"L of 'ghost fn'"*) said=1 ;;
  *) said=0 ;;
esac
if [ "$rc" -eq 0 ] && [ "$said" -eq 1 ]; then echo "ok    internal errors: a Leave to a label no Block has is a fault of L, naming the function"; else echo "FAIL  internal errors: a Leave to no Block: status $rc, '$out'"; failed=1; fi
[ "$failed" -eq 0 ] && echo "internal errors are said"
exit "$failed"
