#!/bin/sh
# aspect: errors, result
# A fault of the compiler itself stops the build and says what it is; it does not go on with
# a number that means nothing.
#   - `known fn id` (compiler.ridgun): a function the compiler names and the program does not
#     have. Up to 1.0.65 the answer was 0 and the program called function 0.
# No source program can ask for it (that is the point), so a small program that has the
# compiler as a module calls the function with a name that is not there.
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
import front.read.parser
import middle.lower.compiler

fn :: main => ()
      main =  probe (list nth or (cli args) 1 "")

fn :: probe String => ()
      probe "known" =  echo (known fn id 7 "there")
      probe "ghost" =  echo (known fn id (0 - 1) "ghost fn")
      probe _ =  echo "?"
EOF
failed=0
if ! timeout 600 "$ridgunc" build "$probe" -o "$tmp/probe" --quiet > "$tmp/build.log" 2>&1; then
  echo "FAIL  internal errors: the probe does not build"; head -c 400 "$tmp/build.log"; echo
  exit 1
fi
out=$(timeout 20 "$tmp/probe" known 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ "$out" = 7 ]; then echo "ok    internal errors: a function that is there gives its number"; else echo "FAIL  internal errors: known function: status $rc, '$out'"; failed=1; fi
out=$(timeout 20 "$tmp/probe" ghost 2>&1); rc=$?
case $out in
  *"internal error: the compiler names the function 'ghost fn'"*) said=1 ;;
  *) said=0 ;;
esac
if [ "$rc" -eq 70 ] && [ "$said" -eq 1 ]; then echo "ok    internal errors: a function that is not there stops with status 70 and its name"; else echo "FAIL  internal errors: missing function: status $rc, '$out'"; failed=1; fi
[ "$failed" -eq 0 ] && echo "internal errors are said"
exit "$failed"
