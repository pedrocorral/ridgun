#!/bin/sh
# aspect: errors, result
# A fault of the compiler itself stops the build and says what it is; it does not go on with
# a number that means nothing.
#   - a function the lowering names and the program does not have: the table gives -1, the verifier
#     of the native program (`native program faults`, middle/lower/native) finds it, and the driver
#     says it as an internal error with status 70 (`internal errors said`, driver/pipeline). Up to
#     1.0.65 the answer was 0 and the program called function 0; up to 1.1.68.26 the lowering itself
#     printed and ended the process (`known fn id`).
# No source program can ask for it (that is the point), so a small program that has the verifier
# and the driver as modules gives them a native program with such a call.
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
import common.ast
import middle.lower.native
import driver.pipeline

fn :: main => ()
      main =  probe (list nth or (cli args) 1 "")

fn :: calling Int => RNativeProg
      calling fid =  NativeProg 1 2 3 4 (([1, 2, 3, 4] map (f => NativeFn f "added" 0 1 [NReturn])) :: [NativeFn 5 "ghost fn" 0 2 [NCallFn fid 0 0, NReturn]]) ""

fn :: probe String => ()
      probe "known" =  echo (list len (native program faults (calling 5)))
      probe "ghost" =  sys exit (internal errors said (native program faults (calling (0 - 1))))
      probe _ =  echo "?"
EOF
failed=0
if ! timeout 600 "$ridgunc" build "$probe" -o "$tmp/probe" --quiet > "$tmp/build.log" 2>&1; then
  echo "FAIL  internal errors: the probe does not build"; head -c 400 "$tmp/build.log"; echo
  exit 1
fi
out=$(timeout 20 "$tmp/probe" known 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ "$out" = 0 ]; then echo "ok    internal errors: a call of a function that is there is no fault"; else echo "FAIL  internal errors: known function: status $rc, '$out'"; failed=1; fi
out=$(timeout 20 "$tmp/probe" ghost 2>&1); rc=$?
case $out in
  *"[ridgunc] internal error: the function 'ghost fn' has at instruction 0 "*"Please report it"*) said=1 ;;
  *) said=0 ;;
esac
if [ "$rc" -eq 70 ] && [ "$said" -eq 1 ]; then echo "ok    internal errors: a call of a function that is not there stops with status 70, naming the function and the instruction"; else echo "FAIL  internal errors: missing function: status $rc, '$out'"; failed=1; fi
[ "$failed" -eq 0 ] && echo "internal errors are said"
exit "$failed"
