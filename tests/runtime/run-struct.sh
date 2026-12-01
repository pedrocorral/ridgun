#!/bin/sh
# @tests TS-TOOL-005
# aspect: result, errors, context, targets, speed, memory, neighbours
# `ridgunc struct <file>` prints the file with its functions in an order of definition and
# writes nothing (FR-TOOL-005):
#   - result: a fixture with a chain, two branches, shared functions, a `(x => …)`, a cycle
#     no root reaches, a comment above a function, a head and a tail gives the expected text;
#     `main.ridgun` of ridgunc gives `is ridgunc script`, `strip script prefix`,
#     `strip runner args` in that order; the file is the same after every run;
#   - errors: a file with `module ::`, a missing file and no file end with status 1 and a
#     message, and print no code;
#   - context: in a program that imports a module of its folder, only the functions of the
#     file are printed and ordered; the output builds in strict mode;
#   - targets: the output of the fixture builds and gives the same output as the fixture on
#     LLVM and on the pure x86-64 encoder;
#   - speed and memory: `parser.ridgun` of the compiler in at most 10 s and 1 GB of peak
#     resident memory, with the same lines as the file;
#   - neighbours: a text in `'…'` spanning lines with `fn ::` at column 0 stays whole, a
#     function declared twice moves as one, an `op ::` takes its place by its calls.
# Run from the repository root:  sh tests/runtime/run-struct.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/struct.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
failed=0
ok() { echo "ok    struct: $1"; }
bad() { echo "FAIL  struct: $1"; failed=1; }

# ── result ──────────────────────────────────────────────────
cat > order.ridgun <<'RIDGUN_ORDER'
-- fixture: the head of the file
-- second line of the head

type Shape = Circle Int | Square Int

fn :: main => ()
      main =
        echo (int to str (total 3))
        echo (describe (Circle 2))

-- total: uses step and helper
fn :: total Int => Int
      total n =  (step n) + (helper n)

fn :: describe Shape => String
      describe (Circle r) =  "circle " + (int to str (helper r))
      describe (Square s) =  "square"

fn :: step Int => Int
      step n =  sum ints (map (x => (leaf x) + n) [1, 2])

fn :: helper Int => Int
      helper n =  leaf n

fn :: leaf Int => Int
      leaf n =  n * 2

fn :: sum ints [Int] => Int
      sum ints []     =  0
      sum ints (x:xs) =  x + (sum ints xs)

fn :: is even Int => Bool
      is even 0 =  True
      is even n =  is odd (n - 1)

fn :: is odd Int => Bool
      is odd 0 =  False
      is odd n =  is even (n - 1)
-- trailing comment
RIDGUN_ORDER
cat > order.expected <<'RIDGUN_EXPECTED'
-- fixture: the head of the file
-- second line of the head

type Shape = Circle Int | Square Int

fn :: leaf Int => Int
      leaf n =  n * 2

fn :: helper Int => Int
      helper n =  leaf n

fn :: sum ints [Int] => Int
      sum ints []     =  0
      sum ints (x:xs) =  x + (sum ints xs)

fn :: step Int => Int
      step n =  sum ints (map (x => (leaf x) + n) [1, 2])

-- total: uses step and helper
fn :: total Int => Int
      total n =  (step n) + (helper n)

fn :: describe Shape => String
      describe (Circle r) =  "circle " + (int to str (helper r))
      describe (Square s) =  "square"

fn :: main => ()
      main =
        echo (int to str (total 3))
        echo (describe (Circle 2))

fn :: is odd Int => Bool
      is odd 0 =  False
      is odd n =  is even (n - 1)

fn :: is even Int => Bool
      is even 0 =  True
      is even n =  is odd (n - 1)

-- trailing comment
RIDGUN_EXPECTED
before=$(md5sum < order.ridgun)
timeout 60 "$ridgunc" struct order.ridgun > order.out 2>&1; rc=$?
if [ "$rc" -eq 0 ] && cmp -s order.out order.expected; then ok "the fixture gives the expected order (shared functions before the first branch)"; else bad "fixture: status $rc, diff: $(diff order.expected order.out | head -20)"; fi
if [ "$(md5sum < order.ridgun)" = "$before" ]; then ok "the file is the same after struct"; else bad "struct changed the file"; fi
timeout 60 "$ridgunc" struct "$repo/src/main/ridgun/ridgunc/main.ridgun" > main.out 2>&1; rc=$?
a=$(grep -n "^fn :: is ridgunc script " main.out | cut -d: -f1)
b=$(grep -n "^fn :: strip script prefix " main.out | cut -d: -f1)
c=$(grep -n "^fn :: strip runner args " main.out | cut -d: -f1)
if [ "$rc" -eq 0 ] && [ -n "$a" ] && [ -n "$b" ] && [ -n "$c" ] && [ "$a" -lt "$b" ] && [ "$b" -lt "$c" ]; then ok "main.ridgun: is ridgunc script, strip script prefix, strip runner args"; else bad "main.ridgun: status $rc, lines $a $b $c"; fi

# ── errors ──────────────────────────────────────────────────
cat > modules.ridgun <<'RIDGUN_MODULES'
module :: shapes

fn :: area Int => Int
      area n =  n * n

fn :: main => ()
      main =  echo (int to str (area 3))
RIDGUN_MODULES
before=$(md5sum < modules.ridgun)
timeout 60 "$ridgunc" struct modules.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "module ::" out.txt && ! grep -q "^fn ::" out.txt && [ "$(md5sum < modules.ridgun)" = "$before" ]; then ok "a file with module :: ends with status 1 and prints no code"; else bad "module: status $rc, $(head -c 200 out.txt)"; fi
timeout 60 "$ridgunc" struct nosuchfile.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "empty or missing source file" out.txt; then ok "a missing file ends with status 1"; else bad "missing file: status $rc, $(head -c 200 out.txt)"; fi
timeout 60 "$ridgunc" struct > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "no file given" out.txt; then ok "no file ends with status 1"; else bad "no file: status $rc, $(head -c 200 out.txt)"; fi

# ── targets: the output builds and does what the file does ──
mkdir -p built && cp order.out built/order.ridgun
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build order.ridgun -o "orig-$target" --target "$target" --quiet > b1.log 2>&1
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build built/order.ridgun -o "new-$target" --target "$target" --quiet > b2.log 2>&1
  if [ -x "orig-$target" ] && [ -x "new-$target" ] && [ "$(timeout 30 "./orig-$target")" = "$(timeout 30 "./new-$target")" ] && [ "$(timeout 30 "./new-$target" | head -1)" = "18" ]; then ok "the output builds and gives the same output ($target)"; else bad "build of the output ($target): $(head -c 300 b1.log) $(head -c 300 b2.log)"; fi
done

# ── context: a program that imports a module of its folder ──
mkdir -p ctx
cat > ctx/helpers.ridgun <<'RIDGUN_HELPERS'
fn :: twice Int => Int
      twice n =  n * 2
RIDGUN_HELPERS
cat > ctx/app.ridgun <<'RIDGUN_APP'
import helpers

fn :: main => ()
      main =  echo (int to str (quad 5))

fn :: quad Int => Int
      quad n =  twice (twice n)
RIDGUN_APP
timeout 60 "$ridgunc" struct ctx/app.ridgun > ctx.out 2>&1; rc=$?
q=$(grep -n "^fn :: quad " ctx.out | cut -d: -f1); m=$(grep -n "^fn :: main " ctx.out | cut -d: -f1)
if [ "$rc" -eq 0 ] && ! grep -q "twice Int" ctx.out && [ -n "$q" ] && [ -n "$m" ] && [ "$q" -lt "$m" ] && [ "$(head -1 ctx.out)" = "import helpers" ]; then ok "only the functions of the file are printed; the import stays first"; else bad "imported module: status $rc, $(head -c 300 ctx.out)"; fi
cp ctx.out ctx/app2.ridgun
RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build ctx/app2.ridgun -o ctx/app2 --strict --quiet > ctx.log 2>&1
if [ "$(timeout 30 ./ctx/app2)" = "20" ]; then ok "the output builds in strict mode and runs"; else bad "strict build of the output: $(head -c 300 ctx.log)"; fi

# ── neighbours: texts over lines, a function declared twice, op ──
cat > near.ridgun <<'RIDGUN_NEAR'
fn :: main => ()
      main =  echo (banner + (int to str (2 plus 3)))

fn :: banner => String
      banner =  'first line
fn :: fake => Int
last '

op :: Int plus Int => Int
      a plus b =  (add one (a + b)) - 1

fn :: add one Int => Int
      add one 0 =  1

fn :: add one Int => Int
      add one n =  n + 1
RIDGUN_NEAR
cat > near.expected <<'RIDGUN_NEAR_EXPECTED'
fn :: banner => String
      banner =  'first line
fn :: fake => Int
last '

fn :: add one Int => Int
      add one 0 =  1

fn :: add one Int => Int
      add one n =  n + 1

op :: Int plus Int => Int
      a plus b =  (add one (a + b)) - 1

fn :: main => ()
      main =  echo (banner + (int to str (2 plus 3)))
RIDGUN_NEAR_EXPECTED
timeout 60 "$ridgunc" struct near.ridgun > near.out 2>&1; rc=$?
if [ "$rc" -eq 0 ] && cmp -s near.out near.expected; then ok "a text over lines stays whole, a function declared twice moves as one, op :: is ordered"; else bad "neighbours: status $rc, diff: $(diff near.expected near.out | head -20)"; fi

# ── speed and memory: parser.ridgun ─────────────────────────
src="$repo/src/main/ridgun/lib/parser.ridgun"
start=$(date +%s%N)
"$ridgunc" struct "$src" > parser.out 2> parser.err &
pid=$!
top=0
while kill -0 "$pid" 2> /dev/null; do
  v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
  case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
  sleep 0.05
done
wait "$pid"; rc=$?
ms=$(( ($(date +%s%N) - start) / 1000000 ))
same=no
[ "$(grep -v '^[[:space:]]*$' "$src" | sort | md5sum)" = "$(grep -v '^[[:space:]]*$' parser.out | sort | md5sum)" ] && same=yes
if [ "$rc" -eq 0 ] && [ "$same" = yes ]; then ok "parser.ridgun: the same lines in another order"; else bad "parser.ridgun: status $rc, same lines: $same, $(head -c 200 parser.err)"; fi
if [ "$ms" -le 10000 ]; then ok "parser.ridgun in $ms ms (at most 10000)"; else bad "parser.ridgun took $ms ms (at most 10000)"; fi
if [ "$top" -gt 0 ] && [ "$top" -le 1048576 ]; then ok "parser.ridgun with $top KB of peak memory (at most 1048576)"; else bad "parser.ridgun peak memory $top KB (at most 1048576)"; fi

exit $failed
