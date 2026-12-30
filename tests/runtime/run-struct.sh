#!/bin/sh
# @tests TS-TOOL-005
# aspect: result, errors, context, targets, speed, memory, neighbours
# `ridgunc struct <file>` prints the file with its functions in an order of definition and
# writes nothing (FR-TOOL-005):
#   - result: a fixture with a chain, two branches, shared functions, a `(x => …)`, a cycle
#     no root reaches, a comment above a function, a head and a tail gives the expected text;
#     `main.ridgun` of ridgunc gives `is ridgunc script`, `strip script prefix`,
#     `strip runner args` in that order; the file is the same after every run;
#   - errors: a `module ::` after a function, two `module ::` lines, a missing file and no file
#     end with status 1 and a message, and print no code; `--part` with a prefix that names
#     nothing, and `--part` without a prefix, end with status 1;
#   - context: in a program that imports a module of its folder, only the functions of the
#     file are printed and ordered; the output builds in strict mode; a file of a module in a
#     folder with one `module ::` above its functions is ordered, the line stays above them,
#     and the program builds and runs the same with it (since 1.1.16);
#   - result of `--part` (since 1.1.16): the part, the helper only it calls, its interface
#     with the caller, the function it uses from outside; a name in a comment or in a text is
#     not a call; `p a` as two words takes the same part; `--part round` (the rounds of stage 8) on the whole compiler
#     in at most 60 s;
#   - targets: the output of the fixture builds and gives the same output as the fixture on
#     LLVM and on the pure x86-64 encoder;
#   - speed and memory: `parser.ridgun` of the compiler in at most 10 s and 1 GB of peak
#     resident memory, with the same lines as the file;
#   - neighbours: a text in `'…'` spanning lines with `fn ::` at column 0 stays whole, a
#     function declared twice moves as one, an `op ::` takes its place by its calls; a local
#     named as a function is not a call of it (since 1.1.37, FINDINGS E27);
#   - the blocks read from S (since 1.1.68.59): the unit checks of src/test/ridgun/test
#     structure.ridgun (the head, the tail, the comments above and below an item, a clause at the
#     first column, the place of a signature, the faults of `module ::`), built for LLVM and for the
#     x86-64 encoder; n lines of functions cut into blocks, n = 10 000, 20 000 and 40 000: the
#     blocks grow by one step, the instructions and the peak as n (tests/runtime/growth.sh);
#   - errors: a file that does not read is not ordered: its diagnostics and status 1.
# Not covered here: the order of a file of another module than its program's (each file is
# ordered with the calls of its program, which N gives by the places of the signatures, ASSUMPTIONS A40).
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
. "$repo/tests/runtime/growth.sh"

# ── the blocks read from S: the unit checks, on both targets, and their growth ──
for target in x86_64-linux x86_64-elf; do
  (cd "$repo" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build "src/test/ridgun/test structure.ridgun" -o "$tmp/u-$target" --quiet --target "$target") > "u-$target.log" 2>&1
  out=$(timeout 60 "./u-$target" 2>&1)
  if [ "$out" = "[PASS] test structure" ]; then ok "the unit checks of the blocks pass ($target)"; else bad "the unit checks of the blocks ($target): $(cat "u-$target.log") $out"; fi
done
u=$tmp/u-x86_64-linux
if [ -x "$u" ]; then
  a=$(timeout 120 "$u" 10000 2>&1); b=$(timeout 120 "$u" 20000 2>&1); c=$(timeout 120 "$u" 30000 2>&1)
  if [ "$a" -gt 0 ] 2> /dev/null && [ "$b" -gt "$a" ] && [ $((c - b)) -eq $((b - a)) ]; then ok "blocks: $a, $b and $c at 10 000, 20 000 and 30 000 lines"; else bad "blocks: 10 000 gave '$a', 20 000 '$b', 30 000 '$c'"; fi
  each() { exec $under "$u" "$1"; }
  if grows "instructions each" 10000 500000000; then ok "blocks, instructions: $grown"; else bad "blocks, speed in instructions: $grown"; fi
  if grows "peak_kb each" 20000 4096 4; then ok "blocks, peak in KB: $grown"; else bad "blocks, memory in KB: $grown"; fi
fi

# ── errors: a file that does not read ──
printf 'fn :: a => Int\n      a =  (1\n\nfn :: main => ()\n      main =  echo (int to str a)\n' > noread.ridgun
timeout 60 "$ridgunc" struct noread.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "noread.ridgun:" out.txt && ! grep -q "^fn ::" out.txt; then ok "a file that does not read: its diagnostics and status 1"; else bad "a file that does not read: status $rc, $(cat out.txt)"; fi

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
      step n =  sum ints ([1, 2] map (x => (leaf x) + n))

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
      step n =  sum ints ([1, 2] map (x => (leaf x) + n))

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
if [ "$rc" -eq 0 ] && cmp -s order.out order.expected; then ok "the fixture gives the expected order (shared functions before the first branch)"; else bad "fixture: status $rc, diff: $(diff order.expected order.out)"; fi
if [ "$(md5sum < order.ridgun)" = "$before" ]; then ok "the file is the same after struct"; else bad "struct changed the file"; fi
timeout 60 "$ridgunc" struct "$repo/src/main/ridgun/lib/driver/commandline.ridgun" > main.out 2>&1; rc=$?
a=$(grep -n "^fn :: is ridgunc script " main.out | cut -d: -f1)
b=$(grep -n "^fn :: strip script prefix " main.out | cut -d: -f1)
c=$(grep -n "^fn :: strip runner args " main.out | cut -d: -f1)
if [ "$rc" -eq 0 ] && [ -n "$a" ] && [ -n "$b" ] && [ -n "$c" ] && [ "$a" -lt "$b" ] && [ "$b" -lt "$c" ]; then ok "commandline.ridgun: is ridgunc script, strip script prefix, strip runner args"; else bad "commandline.ridgun: status $rc, lines $a $b $c"; fi

# ── errors: a `module ::` after a function, or two of them ──
cat > modules.ridgun <<'RIDGUN_MODULES'
fn :: area Int => Int
      area n =  n * n

module :: shapes

fn :: main => ()
      main =  echo (int to str (area 3))
RIDGUN_MODULES
before=$(md5sum < modules.ridgun)
timeout 60 "$ridgunc" struct modules.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "module ::" out.txt && ! grep -q "^fn ::" out.txt && [ "$(md5sum < modules.ridgun)" = "$before" ]; then ok "a module :: after a function ends with status 1 and prints no code"; else bad "module after a function: status $rc, $(cat out.txt)"; fi
printf 'module :: a\n\nfn :: one => Int\n      one =  1\n\nmodule :: b\n\nfn :: main => ()\n      main =  echo (int to str one)\n' > twomods.ridgun
timeout 60 "$ridgunc" struct twomods.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "module ::" out.txt && ! grep -q "^fn ::" out.txt; then ok "two module :: lines end with status 1"; else bad "two modules: status $rc, $(cat out.txt)"; fi

# ── context: one `module ::` above the functions (a file of a module in several files) ──
mkdir -p mods/shapes
cat > mods/shapes/area.ridgun <<'RIDGUN_SHAPES'
-- a file of the module shapes
module :: shapes

fn :: area Int => Int
      area n =  side n * side n

fn :: side Int => Int
      side n =  n + 1
RIDGUN_SHAPES
cat > mods/app.ridgun <<'RIDGUN_SHAPES_APP'
import shapes.area

fn :: main => ()
      main =  echo (int to str (area 3))
RIDGUN_SHAPES_APP
timeout 60 "$ridgunc" struct mods/shapes/area.ridgun > shapes.out 2>&1; rc=$?
mline=$(grep -n "^module :: shapes" shapes.out | cut -d: -f1)
s=$(grep -n "^fn :: side " shapes.out | cut -d: -f1); a=$(grep -n "^fn :: area " shapes.out | cut -d: -f1)
if [ "$rc" -eq 0 ] && [ -n "$mline" ] && [ -n "$s" ] && [ -n "$a" ] && [ "$mline" -lt "$s" ] && [ "$s" -lt "$a" ]; then ok "a file with one module :: above its functions is ordered; the line stays above them"; else bad "module file: status $rc, $(cat shapes.out)"; fi
RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build mods/app.ridgun -o mods/app1 --quiet > m1.log 2>&1
cp shapes.out mods/shapes/area.ridgun
RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build mods/app.ridgun -o mods/app2 --quiet > m2.log 2>&1
if [ "$(timeout 30 ./mods/app1)" = "16" ] && [ "$(timeout 30 ./mods/app2)" = "16" ]; then ok "the ordered module file builds and gives the same output"; else bad "ordered module file: $(cat m1.log) $(cat m2.log)"; fi
timeout 60 "$ridgunc" struct nosuchfile.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "empty or missing source file" out.txt; then ok "a missing file ends with status 1"; else bad "missing file: status $rc, $(cat out.txt)"; fi
timeout 60 "$ridgunc" struct > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "no file given" out.txt; then ok "no file ends with status 1"; else bad "no file: status $rc, $(cat out.txt)"; fi

# ── targets: the output builds and does what the file does ──
mkdir -p built && cp order.out built/order.ridgun
for target in x86_64-linux x86_64-elf; do
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build order.ridgun -o "orig-$target" --target "$target" --quiet > b1.log 2>&1
  RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build built/order.ridgun -o "new-$target" --target "$target" --quiet > b2.log 2>&1
  if [ -x "orig-$target" ] && [ -x "new-$target" ] && [ "$(timeout 30 "./orig-$target")" = "$(timeout 30 "./new-$target")" ] && [ "$(timeout 30 "./new-$target" | head -1)" = "18" ]; then ok "the output builds and gives the same output ($target)"; else bad "build of the output ($target): $(cat b1.log) $(cat b2.log)"; fi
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
if [ "$rc" -eq 0 ] && ! grep -q "twice Int" ctx.out && [ -n "$q" ] && [ -n "$m" ] && [ "$q" -lt "$m" ] && [ "$(head -1 ctx.out)" = "import helpers" ]; then ok "only the functions of the file are printed; the import stays first"; else bad "imported module: status $rc, $(cat ctx.out)"; fi
cp ctx.out ctx/app2.ridgun
RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build ctx/app2.ridgun -o ctx/app2 --strict --quiet > ctx.log 2>&1
if [ "$(timeout 30 ./ctx/app2)" = "20" ]; then ok "the output builds in strict mode and runs"; else bad "strict build of the output: $(cat ctx.log)"; fi

# ── neighbours: texts over lines, a function declared twice (each declaration on constructors of
# its own, FR-COMP-005 point 3), op ──
cat > near.ridgun <<'RIDGUN_NEAR'
fn :: main => ()
      main =  echo (banner + (int to str (2 plus 3)))

fn :: banner => String
      banner =  'first line
fn :: fake => Int
last '

op :: Int plus Int => Int
      a plus b =  (a + b) + (bit of True) - (bit of False) - 1

fn :: bit of Bool => Int
      bit of True =  1

fn :: bit of Bool => Int
      bit of False =  0
RIDGUN_NEAR
cat > near.expected <<'RIDGUN_NEAR_EXPECTED'
fn :: banner => String
      banner =  'first line
fn :: fake => Int
last '

fn :: bit of Bool => Int
      bit of True =  1

fn :: bit of Bool => Int
      bit of False =  0

op :: Int plus Int => Int
      a plus b =  (a + b) + (bit of True) - (bit of False) - 1

fn :: main => ()
      main =  echo (banner + (int to str (2 plus 3)))
RIDGUN_NEAR_EXPECTED
timeout 60 "$ridgunc" struct near.ridgun > near.out 2>&1; rc=$?
if [ "$rc" -eq 0 ] && cmp -s near.out near.expected; then ok "a text over lines stays whole, a function declared twice moves as one, op :: is ordered"; else bad "neighbours: status $rc, diff: $(diff near.expected near.out)"; fi

# ── neighbours: a local named as a function is refused, as every command refuses it (FR-COMP-050) ──
cat > local.ridgun <<'RIDGUN_LOCAL'
fn :: main => ()
      main =  echo (other 3)

fn :: other Int => Int
      other n =
        count = n + 1
        count * 2

fn :: count Int => Int
      count n =  n + 1
RIDGUN_LOCAL
timeout 60 "$ridgunc" struct local.ridgun > local.out 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "local.ridgun:6:9: 'count' is already a function" local.out; then ok "a local named as a function is refused at its place"; else bad "local named as a function: status $rc, $(cat local.out)"; fi

# ── speed and memory: parser.ridgun ─────────────────────────
src="$repo/src/main/ridgun/lib/front/read/parser.ridgun"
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
if [ "$rc" -eq 0 ] && [ "$same" = yes ]; then ok "parser.ridgun: the same lines in another order"; else bad "parser.ridgun: status $rc, same lines: $same, $(cat parser.err)"; fi
if [ "$ms" -le 10000 ]; then ok "parser.ridgun in $ms ms (at most 10000)"; else bad "parser.ridgun took $ms ms (at most 10000)"; fi
if [ "$top" -gt 0 ] && [ "$top" -le 1048576 ]; then ok "parser.ridgun with $top KB of peak memory (at most 1048576)"; else bad "parser.ridgun peak memory $top KB (at most 1048576)"; fi


# ── the measures of a part (--part, FR-TOOL-005 rule 6) ─────
cat > part.ridgun <<'RIDGUN_PART'
fn :: h Int => Int
      h n =  n + 1

fn :: x Int => Int
      x n =  n * 2

fn :: p a Int => Int
      p a n =  h (x n)

-- p a is named here, in a comment, and in a text: neither is a call
fn :: say => String
      say =  "p a"

fn :: main => ()
      main =  echo (p a 1) (x 2) say
RIDGUN_PART
timeout 60 "$ridgunc" struct part.ridgun --part p > part.out 2>&1; rc=$?
if [ "$rc" -eq 0 ] && grep -qx "part p: 2 functions, 4 lines, 1 joined as helpers" part.out && grep -qx "  p a <- main" part.out && grep -qx "  x" part.out && grep -qx "joined: h" part.out; then ok "--part: the part, the helper that joins it, the interface and what it uses"; else bad "--part: status $rc, $(cat part.out)"; fi
if grep -qx "interface: 1 functions called from outside, 1 calls in" part.out && ! grep -q "say" part.out; then ok "--part: a name in a comment or a text is not a call"; else bad "--part comment or text: $(cat part.out)"; fi
timeout 60 "$ridgunc" struct part.ridgun --part "p a" > part2.out 2>&1
if [ "$(tail -n +2 part.out)" = "$(tail -n +2 part2.out)" ] && grep -q "^part p a: 2 functions" part2.out; then ok "--part: a prefix of two words takes the same part"; else bad "--part with two words: $(diff part.out part2.out)"; fi
timeout 60 "$ridgunc" struct part.ridgun --part q > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "no function of the program" out.txt; then ok "--part with a prefix that names nothing ends with status 1"; else bad "--part q: status $rc, $(cat out.txt)"; fi
# neighbours: helpers in a chain, each called by the one before alone: the last joins as the first does
{ echo 'fn :: p => Int'; echo '      p =  h0'; for i in $(seq 0 398); do echo; echo "fn :: h$i => Int"; echo "      h$i =  h$((i + 1))"; done; printf '\nfn :: h399 => Int\n      h399 =  1\n\nfn :: main => ()\n      main =  echo p\n'; } > chain.ridgun
timeout 60 "$ridgunc" struct chain.ridgun --part p > chain.out 2>&1; rc=$?
if [ "$rc" -eq 0 ] && grep -q "^part p: 401 functions, 802 lines, 400 joined as helpers" chain.out && grep -qx "interface: 1 functions called from outside, 1 calls in" chain.out; then ok "--part: a chain of 400 helpers joins whole"; else bad "--part with a chain of helpers: status $rc, $(cat chain.out)"; fi
timeout 60 "$ridgunc" struct part.ridgun --part > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "needs a prefix" out.txt; then ok "--part without a prefix ends with status 1"; else bad "--part alone: status $rc, $(cat out.txt)"; fi
start=$(date +%s)
timeout 120 "$ridgunc" struct "$repo/src/main/ridgun/ridgunc/main.ridgun" --part round > round.out 2>&1; rc=$?
secs=$(( $(date +%s) - start ))
if [ "$rc" -eq 0 ] && grep -q "^part round: [0-9]* functions" round.out && grep -q "^interface: " round.out && [ "$secs" -le 60 ]; then ok "--part round on the whole compiler in $secs s (at most 60)"; else bad "--part round: status $rc, $secs s, $(cat round.out)"; fi

exit $failed
