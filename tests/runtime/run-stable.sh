#!/bin/sh
# @tests TS-COMP-034
# @tests TS-TOOL-001
# @tests TS-TOOL-002
# @tests TS-TOOL-007
# aspect: result, errors, neighbours, speed, memory
# The build tool on a project made with `stable new`:
#   - `stable run` after `stable build` runs what was built: `stable build` writes the stamp
#     of the sources (up to 1.0.64 only `stable run` did, and the first run built again);
#   - `stable check` reports a source with a type error;
#   - `stable test` asks for a test of each `arch ::` function with a variant: a call in the
#     code of a test file, not a name in a comment, in a text or inside a longer name;
#   - the second run of the suites gets RIDGUN_CPU=2 (it is started without a shell);
#   - the test binaries go to the `target dir` of build.ridgun (up to 1.0.67 always to target/);
#   - a build.ridgun with `idem ::` headers is read, and `stable add` changes its one
#     `dependencies` (it added a second one); without a declaration it writes one, with real
#     line ends (it wrote the two characters `\n`);
#   - the help lists every command and flag; `--target` with nothing after it says so;
#   - `stable format` leaves `arch ::` and `idem ::` declarations as the project writes them and
#     puts their clauses back under the name (it moved them to column 0);
#   - `stable format` writes alternatives on the parameters of a clause as clauses where nothing can
#     change (FR-COMP-038 Alternatives 12);
#   - `stable format` keeps a body line that starts like a clause head in the body (since 1.1.37,
#     FINDINGS E26);
#   - `stable add` of a package already there keeps one, and a task of two words takes the words typed
#     after its name;
#   - every value comes from `ridgunc values` (FR-TOOL-007, TS-TOOL-007): values on the next line, a
#     task under `op ::` with quotes and braces, the bytes of a value, `stable add` changing only the
#     bytes of the list, a value that is code and a file that does not parse stopping stable;
#     `ridgunc values` on `parser.ridgun` of the compiler in bounded time and memory.
# Run from the repository root:  sh tests/runtime/run-stable.sh
#   RIDGUNC=/path/to/ridgunc  STABLE=/path/to/stable
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
stable=${STABLE:-$PWD/bin/stable}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
case $stable in /*) ;; *) stable=$PWD/$stable ;; esac
repo=$PWD
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/stable.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
# `stable` starts the `ridgunc` of the PATH
mkdir -p "$tmp/bin"
cp "$ridgunc" "$tmp/bin/ridgunc"
cp "$stable" "$tmp/bin/stable"
PATH=$tmp/bin:$PATH; export PATH
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
cd "$tmp" || exit 1
failed=0
ok() { echo "ok    stable: $1"; }
bad() { echo "FAIL  stable: $1"; failed=1; }
plain() { sed 's/\x1b\[[0-9;]*m//g'; }

# result, neighbours: stable says the version of the toolchain, the one of build.ridgun, as ridgunc does
# (tests/runtime/run-cli.sh); up to 1.1.55 its main wrote 1.1.28 by hand, from 1.1.28 on (FINDINGS A163)
want=$(sed -n 's/^ *project version = *"\(.*\)"$/\1/p' "$repo/build.ridgun" 2>/dev/null | head -1)
timeout 60 stable --version 2>&1 | plain > ver.txt
if [ -n "$want" ] && grep -q "^stable $want " ver.txt; then ok "the version is the one of build.ridgun ($want)"; else bad "the version is not the one of build.ridgun ('$want'): $(head -c 200 ver.txt)"; fi

timeout 120 stable new demo > new.txt 2>&1 || { echo "FAIL  stable: 'stable new demo' failed"; cat new.txt; exit 1; }
cd demo || exit 1

# result: build, then run without a second build
timeout 300 stable build 2>&1 | plain > build.txt
timeout 300 stable run 2>&1 | plain > run.txt
if grep -q "Built native executable" build.txt && grep -q "Hello from demo" run.txt && ! grep -q "Building native executable" run.txt; then
  ok "stable run after stable build runs what was built"
else
  bad "stable run after stable build built again, or did not run"; cat run.txt
fi
echo "-- a change" >> src/main/ridgun/demo/main.ridgun
timeout 300 stable run 2>&1 | plain > run2.txt
if grep -q "Building native executable" run2.txt && grep -q "Hello from demo" run2.txt; then
  ok "stable run after a change of the sources builds again"
else
  bad "stable run after a change did not build again"; cat run2.txt
fi

# errors: a source two folders down with a type error is seen by `stable check`
mkdir -p src/main/ridgun/a
printf 'fn :: near bad Int => Int\n      near bad n =  n + "x"\n' > src/main/ridgun/a/near.ridgun
timeout 300 stable check 2>&1 | plain > check.txt
if grep -q "a/near.ridgun: error" check.txt; then ok "stable check reports a source with a type error"; else bad "stable check did not report a/near.ridgun"; cat check.txt; fi
rm -rf src/main/ridgun/a

# neighbours: an arch function with a variant needs a test file that calls it
mkdir -p src/main/ridgun/lib
cat > src/main/ridgun/lib/groups.ridgun <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a        =  a_i + a_i
        twice a on x64 =  a_i shl 1
EOF
asks() { grep -q "processor operation 'twice' has a variant and no test calls it" "$1"; }
timeout 300 stable test 2>&1 | plain > t1.txt
if asks t1.txt; then ok "an arch function with a variant and no test stops stable test"; else bad "no test was asked for the arch function"; tail -5 t1.txt; fi
# errors: the name in a comment, in a text, or inside the longer name of another function is
# not a call (docs/compiler/FINDINGS.md A27: each of the three passed up to 1.0.69)
printf -- '-- twice is tested below\nfn :: main => ()\n      main =  echo 1 -- twice t\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2a.txt
if asks t2a.txt; then ok "the name of the operation in a comment is not its test"; else bad "a name in a comment was taken as a test"; tail -5 t2a.txt; fi
printf 'fn :: main => ()\n      main =  echo "twice gives the double"\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2b.txt
if asks t2b.txt; then ok "the name of the operation in a text is not its test"; else bad "a name in a text was taken as a test"; tail -5 t2b.txt; fi
printf 'fn :: twice more Int => Int\n      twice more n =  n + n + n\n\nfn :: main => ()\n      main =  echo (twice more 2) (untwice 3)\n\nfn :: untwice Int => Int\n      untwice n =  n\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2c.txt
if asks t2c.txt; then ok "the name inside the longer name of another function is not its test"; else bad "a longer name was taken as a test"; tail -5 t2c.txt; fi
# result: a call inside the braces of a text is a call; `{{twice}}` is the text "{twice}", not one
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo "the double is {twice t}"\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2e.txt
if ! asks t2e.txt; then ok "a call inside the braces of a text is its test"; else bad "a call inside the braces of a text was not taken as a test"; tail -5 t2e.txt; fi
printf 'fn :: main => ()\n      main =  echo "write {{twice t}} to call it"\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2f.txt
if asks t2f.txt; then ok "the name between doubled braces of a text is not its test"; else bad "a name between doubled braces was taken as a test"; tail -5 t2f.txt; fi
# errors: a text in single quotes is a text, and the name of an `op ::` is a longer name
# (docs/compiler/FINDINGS.md A42: both passed as a call up to 1.0.82)
printf "fn :: main => ()\n      main =  echo 'call twice t here, or {twice t}'\n" > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2g.txt
if asks t2g.txt; then ok "the name of the operation in a text in single quotes is not its test"; else bad "a name in a text in single quotes was taken as a test"; tail -5 t2g.txt; fi
printf 'op :: do Int twice over Int => Int\n      do a twice over b =  a + b\n\nfn :: main => ()\n      main =  echo (do 1 twice over 2)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2h.txt
if asks t2h.txt; then ok "the name inside the name of an op function is not its test"; else bad "the name of an op function was taken as a test"; tail -5 t2h.txt; fi
# result: after a text in single quotes on the same line, a call is still a call
printf "import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo 'the double:' (twice t)\n" > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2i.txt
if ! asks t2i.txt; then ok "a call after a text in single quotes is its test"; else bad "a call after a text in single quotes was not taken as a test"; tail -5 t2i.txt; fi
# speed: the test files are read once, whatever their size: 40 000 lines with texts and comments
# and no call are refused in less than 5 s (the code of each such line is read character by character)
awk 'BEGIN { print "fn :: main => ()"; print "      main ="; for (i = 0; i < 20000; i++) { print "        echo \"line " i " of the suite, twice as long\" -- twice"; print "        -- a comment about twice, line " i } }' > "src/test/ridgun/test groups.ridgun"
t0=$(date +%s%N)
timeout 60 stable test 2>&1 | plain > t2d.txt
ms=$(( ($(date +%s%N) - t0) / 1000000 ))
if asks t2d.txt && [ "$ms" -lt 5000 ]; then ok "test files of 40 000 lines are read in time ($ms ms)"; else bad "40 000 lines of tests took $ms ms, or the missing test was not asked for"; tail -3 t2d.txt; fi
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (twice t)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3.txt
if ! asks t3.txt; then ok "a call of the operation in a test file is its test"; else bad "a real call was not taken as a test"; tail -5 t3.txt; fi

# result: the project has a variant, so each suite runs twice; the second run sees RIDGUN_CPU=2
printf 'fn :: main => ()\n      main =  echo ("cpu variable: " + (sys getenv "RIDGUN_CPU"))\n' > "src/test/ridgun/test cpu.ridgun"
timeout 300 stable test 2>&1 | plain > t4.txt
if grep -q "^cpu variable: 2$" t4.txt; then ok "the second run of a suite gets RIDGUN_CPU=2"; else bad "the second run did not get RIDGUN_CPU=2"; tail -8 t4.txt; fi

# errors: the help lists what the code accepts; `--target` alone says what is missing
timeout 120 stable help 2>&1 | plain > help.txt
miss=""
for w in "new [--lib | -l]" "build --target <arch>" "build all-targets" "format | fmt" "version | -v | --version" "help | -h | --help" "exit | quit | q"; do
  grep -qF -- "$w" help.txt || miss="$miss [$w]"
done
if [ -z "$miss" ]; then ok "the help lists every command and flag"; else bad "the help does not list:$miss"; fi
timeout 120 stable build --target > bt1.txt 2>&1; rc1=$?
timeout 120 stable build demo --target > bt2.txt 2>&1; rc2=$?
if [ "$rc1" -ne 0 ] && [ "$rc2" -ne 0 ] && grep -q "target is missing after --target" bt1.txt && grep -q "target is missing after --target" bt2.txt; then
  ok "stable build --target with nothing after it says that the target is missing"
else
  bad "stable build --target alone: status $rc1 and $rc2"; plain < bt1.txt | tail -2; plain < bt2.txt | tail -2
fi

# neighbours: a project with another `target dir` and `idem ::` headers in build.ridgun
cd "$tmp" || exit 1
timeout 120 stable new other > new2.txt 2>&1 || { echo "FAIL  stable: 'stable new other' failed"; cat new2.txt; exit 1; }
cd other || exit 1
cat > build.ridgun <<'EOF'
idem :: project name => String
        project name =  "other"

fn :: main entry => String
      main entry =  "src/main/ridgun/other/main.ridgun"

idem :: target dir => String
        target dir =  "out"

idem :: dependencies => [String]
        dependencies =  []
EOF
rm -rf target
timeout 300 stable test 2>&1 | plain > t.txt
if grep -q "Passed 1/1" t.txt && [ -d out ] && [ ! -e target ]; then ok "the test binaries go to the target dir of build.ridgun"; else bad "stable test did not use the target dir of build.ridgun"; tail -4 t.txt; ls -a; fi
timeout 120 stable info 2>&1 | plain > info.txt
if grep -q "Project Name : other" info.txt && grep -q "Target Dir   : out/" info.txt; then ok "a build.ridgun with idem headers is read"; else bad "a build.ridgun with idem headers was not read"; cat info.txt; fi
# `stable add` takes a package of omni.lock: a library file here
echo "-- a library" > "$tmp/gadget.ridgunlib"
printf 'fn :: locked packages => [String]\n      locked packages =  ["gadget|p|gadget|1.0.0|d|%s"]\n' "$tmp/gadget.ridgunlib" > omni.lock
timeout 120 stable add gadget 2>&1 | plain > add.txt
if [ "$(grep -c '^ *dependencies =  ' build.ridgun)" -eq 1 ] && grep -q '^        dependencies =  \["gadget"\]$' build.ridgun && ! grep -qF '\n' build.ridgun; then
  ok "stable add changes the dependencies of an idem header"
else
  bad "stable add did not change the one dependencies clause"; cat add.txt; tail -4 build.ridgun
fi
grep -v "dependencies" build.ridgun > b.txt && mv b.txt build.ridgun
timeout 120 stable add gadget 2>&1 | plain > add2.txt
timeout 120 stable deps 2>&1 | plain > deps.txt
if grep -q '^fn :: dependencies => \[String\]$' build.ridgun && grep -q '^      dependencies =  \["gadget"\]$' build.ridgun && ! grep -qF '\n' build.ridgun && grep -q "gadget -> " deps.txt; then
  ok "stable add writes the declaration a build.ridgun lacks, and stable deps reads it"
else
  bad "stable add did not write a dependencies declaration that can be read"; cat add2.txt; tail -4 build.ridgun; cat deps.txt
fi
# neighbours: a package added again is not written twice (`list contains`, 1.1.32: the alias
# `list str contains` left libs); result: a task of two words takes the words typed after its name
# (`list drop`, the same change)
timeout 120 stable add gadget 2>&1 | plain > add3.txt
if [ "$(grep -c 'gadget' build.ridgun)" -eq 1 ]; then ok "stable add of a package already there keeps one"; else bad "stable add wrote a package twice"; cat add3.txt; tail -4 build.ridgun; fi
printf '\nfn :: task say hello => String\n      task say hello =  "echo said"\n' >> build.ridgun
timeout 120 stable say hello there 2>&1 | plain > say.txt
if grep -q "said there" say.txt; then ok "a task of two words takes the words after its name"; else bad "a task of two words did not take the words after its name"; cat say.txt; fi

# E33 (FR-TOOL-007, ADR-0038): stable reads a build file through `ridgunc values`, the parser of the
# compiler, and never by its lines. Up to 1.1.44 it took the line that started with a name for its
# value, and a value written on the line after its name was taken for missing. The build.ridgun of
# the project comes back at the end: the cases after these need it.
cp build.ridgun "$tmp/build.before"
# result: values on the line after their names (AC-1); a task under `op ::` with its command on the
# next line, with doubled braces, quotes and a backslash, runs the command Ridgun reads in it (AC-5)
cat > build.ridgun <<'EOF'
fn :: project name => String
      project name =
        "other"

fn :: target dir => String
      target dir =
        "out2"

fn :: dependencies => [String]
      dependencies =
        ["one",  "two"]  -- kept

op :: task quoted => String
      task quoted =
        "printf '%s|%s\n' \"a{{b}}\" 'c\\d'"
EOF
timeout 120 stable info 2>&1 | plain > info2.txt
if grep -q "Project Name : other" info2.txt && grep -q "Target Dir   : out2/" info2.txt; then ok "values on the line after their names are read"; else bad "values on the line after their names were not read"; cat info2.txt; fi
timeout 120 stable tasks 2>&1 | plain > tasks2.txt
timeout 120 stable quoted 2>&1 | plain > quoted.txt
if grep -q "quoted" tasks2.txt && grep -qxF 'a{b}|c\d' quoted.txt; then ok "a task under op with doubled braces, quotes and a backslash on the next line runs the command Ridgun reads"; else bad "a task under op on the next line was not listed or ran another command"; cat tasks2.txt quoted.txt; fi
# result: `ridgunc values` gives each value with the bytes it takes in the file, and writes no file
# but the one after `-o` (AC-2)
ls -A > "$tmp/ls1.txt"
timeout 60 ridgunc values build.ridgun > "$tmp/values.txt" 2>&1
ls -A > "$tmp/ls2.txt"
span=$(grep ' project name = "other"$' "$tmp/values.txt" | cut -d' ' -f1)
from=${span%-*}; to=${span#*-}
if [ -n "$span" ] && [ "$(tail -c +$((from + 1)) build.ridgun | head -c $((to - from)))" = '"other"' ] && [ "$(wc -l < "$tmp/values.txt")" -eq 4 ] && cmp -s "$tmp/ls1.txt" "$tmp/ls2.txt"; then ok "ridgunc values gives each value with its bytes and writes no file"; else bad "ridgunc values did not give the bytes of each value, or wrote a file"; cat "$tmp/values.txt"; diff "$tmp/ls1.txt" "$tmp/ls2.txt"; fi
timeout 60 ridgunc values build.ridgun -o "$tmp/values2.txt" > "$tmp/values2.out" 2>&1
if cmp -s "$tmp/values.txt" "$tmp/values2.txt" && [ ! -s "$tmp/values2.out" ]; then ok "ridgunc values -o writes the same lines to its file only"; else bad "ridgunc values -o wrote other lines or printed them"; cat "$tmp/values2.out"; diff "$tmp/values.txt" "$tmp/values2.txt"; fi
# neighbours: `stable add` changes the bytes of the list the parser read, on the line after its
# name, and nothing else (AC-3); the file of values stable reads is removed
timeout 120 stable add gadget 2>&1 | plain > add4.txt
cat > add4.want <<'EOF'
fn :: project name => String
      project name =
        "other"

fn :: target dir => String
      target dir =
        "out2"

fn :: dependencies => [String]
      dependencies =
        ["one", "two", "gadget"]  -- kept

op :: task quoted => String
      task quoted =
        "printf '%s|%s\n' \"a{{b}}\" 'c\\d'"
EOF
if cmp -s build.ridgun add4.want; then ok "stable add changes only the bytes of the list of dependencies"; else bad "stable add changed more than the list of dependencies"; cat add4.txt; diff add4.want build.ridgun; fi
if ls -A .stable | grep -q '^values'; then bad "stable left its file of values in .stable"; ls -A .stable; else ok "stable leaves no file of values behind"; fi
# errors: a value stable needs that is code stops it with its place (AC-4); a file that does not
# parse stops it with the error of the parser (AC-7)
printf '\nfn :: task braced => String\n      task braced =  "a{b}"\n' >> build.ridgun
timeout 120 stable tasks > code.txt 2>&1; st=$?
if [ "$st" -ne 0 ] && plain < code.txt | grep -q "build.ridgun:18:22: the value of 'task braced' is not a literal"; then ok "a task that is code stops stable with its place"; else bad "a task that is code did not stop stable with its place (status $st)"; cat code.txt; fi
printf 'fn :: project name => String\n      project name =  "a" + "b"\n' > build.ridgun
timeout 120 stable info > code2.txt 2>&1; st=$?
if [ "$st" -ne 0 ] && plain < code2.txt | grep -q "build.ridgun:2:23: the value of 'project name' is not a literal"; then ok "a project name that is code stops stable with its place"; else bad "a project name that is code did not stop stable (status $st)"; cat code2.txt; fi
printf 'fn :: project name => String\n      project name =  "other"\n\ndependencies [String]\n' > build.ridgun
timeout 120 stable info > parse.txt 2>&1; st=$?
if [ "$st" -ne 0 ] && plain < parse.txt | grep -q '^\[ridgunc values\] Error: at build.ridgun:4:' && plain < parse.txt | grep -q 'build.ridgun cannot be read'; then ok "a build.ridgun that does not parse stops stable with the error of the parser"; else bad "a build.ridgun that does not parse did not stop stable (status $st)"; cat parse.txt; fi
cp "$tmp/build.before" build.ridgun
# speed, memory: `ridgunc values` on a large file, `parser.ridgun` of the compiler (10 000 lines, 24
# values), in at most 5 s and 512 MB of peak memory (375 ms and 90 MB measured on 2026-12-11)
start=$(date +%s%N)
ridgunc values "$repo/src/main/ridgun/lib/front/read/parser.ridgun" > "$tmp/pvalues.txt" 2>&1 &
pid=$!
top=0
while kill -0 "$pid" 2> /dev/null; do
  v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
  case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
  sleep 0.02
done
wait "$pid"; rc=$?
ms=$(( ($(date +%s%N) - start) / 1000000 ))
if [ "$rc" -eq 0 ] && grep -q '^[0-9]*-[0-9]* no otherwise message = "' "$tmp/pvalues.txt"; then ok "ridgunc values reads parser.ridgun"; else bad "ridgunc values did not read parser.ridgun (status $rc)"; head -5 "$tmp/pvalues.txt"; fi
if [ "$ms" -le 5000 ]; then ok "ridgunc values on parser.ridgun in $ms ms (at most 5000)"; else bad "ridgunc values on parser.ridgun took $ms ms (at most 5000)"; fi
if [ "$top" -gt 0 ] && [ "$top" -le 524288 ]; then ok "ridgunc values on parser.ridgun with $top KB of peak memory (at most 524288)"; else bad "ridgunc values on parser.ridgun: peak memory $top KB (at most 524288)"; fi

# result: the formatter and `arch ::` / `idem ::`; a pipe in a body is not a `where` binding
cat > fmt.want <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a        =  a_i + a_i
        twice a on x64 =  a_i shl 1

arch :: mix Tensor[U32 * 4] Tensor[U32 * 4] => Tensor[U32 * 4]
        mix a b =
          t = a_i + b_i
          t_i rotl 7
        mix a b on x64 by 4 =
          cpu sha256msg1 a b
        mix a b on x64 =
          cpu sha256msg1 a b

idem :: binomial Int Int => Int
        binomial n k =
          | k == 0 => 1
          | k == n => 1
          | otherwise => (binomial (n - 1) (k - 1)) + (binomial (n - 1) k)

idem :: greeting String => String
        greeting name =
          echo "greeting {name}"
          "hello " + name

fn :: total [Int] => Int
      total xs    =
        xs -> map (x => x * 2) -> sum
EOF
cp fmt.want fmt.ridgun
timeout 120 stable format fmt.ridgun > fmt1.txt 2>&1
if cmp -s fmt.ridgun fmt.want; then ok "stable format leaves arch and idem declarations as they are written"; else bad "stable format changed arch and idem declarations"; diff fmt.want fmt.ridgun | head -8; fi
# every line of the declarations flush left, or three columns too far right
sed 's/^        //' fmt.want > fmt.ridgun
timeout 120 stable format fmt.ridgun > fmt2.txt 2>&1
sed 's/^        /           /' fmt.want > fmt3.ridgun
timeout 120 stable format fmt3.ridgun > fmt3.txt 2>&1
if cmp -s fmt.ridgun fmt.want && cmp -s fmt3.ridgun fmt.want; then ok "stable format puts the clauses of arch and idem under the name"; else bad "stable format did not put the clauses of arch and idem back"; diff fmt.want fmt.ridgun | head -8; diff fmt.want fmt3.ridgun | head -8; fi

# result: a line of the body that starts with the first word of the function and flows into
# alternatives (`get value k ->` in `get int`) is not a clause; alternatives are two columns deeper than the
# line that ends with `->` (FR-COMP-038 "Pattern alternatives" 10; libs, 2026-12-05)
cat > fmtarms.ridgun <<'EOF'
fn :: get int Int Int => Int
      get int k fallback =
        get value k ->
          | Some n    => n
          | otherwise => fallback

fn :: look Int => Int
      look k =
        lookup k ->
        | Some n => n
        | otherwise => 0
EOF
cat > fmtarms.want <<'EOF'
fn :: get int Int Int      => Int
      get int k   fallback =
        get value k ->
          | Some n    => n
          | otherwise => fallback

fn :: look Int => Int
      look k   =
        lookup k ->
          | Some n => n
          | otherwise => 0
EOF
timeout 120 stable format fmtarms.ridgun > fmtarms1.txt 2>&1
cp fmtarms.want fmtarms2.ridgun
timeout 120 stable format fmtarms2.ridgun > fmtarms2.txt 2>&1
if cmp -s fmtarms.ridgun fmtarms.want && cmp -s fmtarms2.ridgun fmtarms.want; then ok "stable format keeps a body line that flows into alternatives in the body, and puts the alternatives two columns in"; else bad "stable format took a body line for a clause or put the alternatives at the wrong column"; diff fmtarms.want fmtarms.ridgun | head -8; fi

# result: a line right of the clause heads is in a body, as the lexer reads it, even when it starts like
# a head (FINDINGS E26): `config = 5`, a local of `config`, stays as it is written (up to 1.1.36 it was
# written as a head, `config =  5`).
cat > fmtlocal.ridgun <<'RIDGUN_FMTLOCAL'
fn :: config => Int
      config =
        config = 5
        config + 1
RIDGUN_FMTLOCAL
cp fmtlocal.ridgun fmtlocal.want
timeout 120 stable format fmtlocal.ridgun > fmtlocal.txt 2>&1
if cmp -s fmtlocal.ridgun fmtlocal.want; then ok "stable format keeps a body line that starts like a head in the body"; else bad "stable format read a body line as a head: $(diff fmtlocal.want fmtlocal.ridgun | tr '\n' ' ')"; fi

# result: `|.` is not part of the language from 1.1.11 (FR-COMP-041), so `stable format` drops every one
# (at the end of the line, a comment kept), after `otherwise` and after alternatives that end on a
# constructor; alternatives written at the column of their `->` (read up to 1.1.10) move two columns in;
# a guard line that ends with `=>` opens a block (its guards two columns in)
cat > fmtdot.ridgun <<'EOF'
fn :: code String Bool => Int
      code method cached =
        | method == "GET" =>
          | cached => 304
          | otherwise => 200 |.
        | method == "POST" => 201
        | otherwise => 405

fn :: kind (Maybe Int) Int => String
      kind m k =  m ->
        | Some n =>
          k ->
          | 0 => "zero"
          | otherwise => "some" |.   -- inner alternatives end here
        | Nothing => "none"

fn :: main => ()
      main =
        label =
          (Some 3) ->
          | Nothing => "empty"
          | Some _ => "full" |.
        echo label (code "GET" True) (kind Nothing 0)
EOF
cat > fmtdot.want <<'EOF'
fn :: code String Bool   => Int
      code method cached =
        | method == "GET" =>
          | cached => 304
          | otherwise => 200
        | method == "POST" => 201
        | otherwise => 405

fn :: kind (Maybe Int) Int => String
      kind m           k   =  m ->
        | Some n =>
          k ->
            | 0 => "zero"
            | otherwise => "some" -- inner alternatives end here
        | Nothing => "none"

fn :: main => ()
      main =
        label =
          (Some 3) ->
            | Nothing => "empty"
            | Some _ => "full"
        echo label (code "GET" True) (kind Nothing 0)
EOF
timeout 120 stable format fmtdot.ridgun > fmtdot1.txt 2>&1
cp fmtdot.want fmtdot2.ridgun
timeout 120 stable format fmtdot2.ridgun > fmtdot2.txt 2>&1
if cmp -s fmtdot.ridgun fmtdot.want && cmp -s fmtdot2.ridgun fmtdot.want; then ok "stable format drops every |., moves alternatives written at the column of their -> two columns in, and indents nested guards"; else bad "stable format kept a |., left alternatives at the column of their ->, or indented nested guards wrong"; diff fmtdot.want fmtdot.ridgun | head -8; fi

# result, neighbours: an alternative on one line that takes every value, a name (`| hit => hit`) or a tuple of
# names and `_` (`| (a, _) => a`), ends its alternatives as `otherwise` does; `stable format` drops the `|.`
# after it, alone on the next line or at the end of the line; the next line keeps its column further left.
# A guard on a name (`| done => n`) keeps its block: its `otherwise` stays at its column. A second run
# changes nothing (FR-COMP-038 Alternatives 13, 1.1.9). errors: the text before the format, with its `|.`,
# does not build with 1.1.11 (FR-COMP-041); the formatted text builds and gives the values
cat > fmttotal.ridgun <<'EOF'
fn :: find Int [Int] => Int
      find k xs =  (look k xs) ->
        | Some v =>
          v ->
          | 0 => 100
          | hit => hit
          |.
        | Nothing => -1

fn :: pick (Int, Int) Int => Int
      pick p k =  k ->
        | 0 =>
          p ->
          | (0, b) => b
          | (a, _) => a |.
        | m => m

fn :: flag Bool Int => Int
      flag done n =
        | done => n
        | otherwise => 0

fn :: look Int [Int] => Maybe Int
      look k [] =  Nothing
      look k (x:xs) =
        | x == k => Some (x * 10)
        | otherwise => look k xs

fn :: main => ()
      main =  echo (find 3 [1, 2, 3]) (find 9 [1]) (pick (0, 4) 0) (pick (6, 4) 0) (pick (0, 4) 2) (flag True 2) (flag False 2)
EOF
cat > fmttotal.want <<'EOF'
fn :: find Int [Int] => Int
      find k   xs    =  (look k xs) ->
        | Some v =>
          v ->
            | 0 => 100
            | hit => hit
        | Nothing => -1

fn :: pick (Int, Int) Int => Int
      pick p          k   =  k ->
        | 0 =>
          p ->
            | (0, b) => b
            | (a, _) => a
        | m => m

fn :: flag Bool Int => Int
      flag done n   =
        | done => n
        | otherwise => 0

fn :: look Int [Int]  => Maybe Int
      look k   []     =  Nothing
      look k   (x:xs) =
        | x == k => Some (x * 10)
        | otherwise => look k xs

fn :: main => ()
      main =  echo (find 3 [1, 2, 3]) (find 9 [1]) (pick (0, 4) 0) (pick (6, 4) 0) (pick (0, 4) 2) (flag True 2) (flag False 2)
EOF
cp fmttotal.ridgun fmttotal0.ridgun
timeout 120 stable format fmttotal.ridgun > fmttotal1.txt 2>&1
cp fmttotal.want fmttotal2.ridgun
timeout 120 stable format fmttotal2.ridgun > fmttotal2.txt 2>&1
timeout 120 ridgunc build fmttotal0.ridgun -o fmttotal0 > fmttotal3.txt 2>&1
timeout 120 ridgunc build fmttotal.ridgun -o fmttotal > fmttotal4.txt 2>&1
if cmp -s fmttotal.ridgun fmttotal.want && cmp -s fmttotal2.ridgun fmttotal.want && [ ! -x fmttotal0 ] && grep -q 'is not part of the language' fmttotal3.txt && [ -x fmttotal ] && [ "$(timeout 20 ./fmttotal)" = "30 -1 4 6 2 2 0" ]; then ok "stable format drops the |. after an alternative that takes every value and keeps a guard on a name; the text with |. does not build, the formatted one gives the values"; else bad "stable format kept a |., moved a line, the text with |. built, or the program changed"; diff fmttotal.want fmttotal.ridgun | head -8; cat fmttotal3.txt fmttotal4.txt | head -4; fi

# result, neighbours: a result written at the column of its `| cond =>` line or left of it (read up to
# 1.1.10, an error from 1.1.11: FR-COMP-041 point 7) moves two columns past that line with the lines of
# its block, and the next `| otherwise =>` stays where it was; a line that ends with two closers
# (`|. |.`) loses both. A second run changes nothing and the formatted program builds and runs.
cat > fmtlift.ridgun <<'EOF'
fn :: split Int Int => Int
      split idx acc =
        | idx >= 10 => acc
        | idx % 2 == 0 =>
      split (idx + 1) (acc + idx)
        | otherwise =>
          split (idx + 1) acc

fn :: cell Int => Int
      cell idx =
        | idx < 4 =>
          | idx < 2 =>
            | idx == 0 => 10
            | otherwise => 11
          | otherwise => 12 |. |.
        | otherwise => 13

fn :: blocks Int Int => Int
      blocks off total =
        | off >= total => off
        | off < 5 =>
          a = off + 1
          b = a * 2
      blocks b total
        | otherwise =>
          blocks (off + 1) total

fn :: main => ()
      main =  echo (split 0 0) (cell 0) (cell 3) (cell 9) (blocks 0 10)
EOF
cat > fmtlift.want <<'EOF'
fn :: split Int Int => Int
      split idx acc =
        | idx >= 10 => acc
        | idx % 2 == 0 =>
          split (idx + 1) (acc + idx)
        | otherwise =>
          split (idx + 1) acc

fn :: cell Int => Int
      cell idx =
        | idx < 4 =>
          | idx < 2 =>
            | idx == 0 => 10
            | otherwise => 11
          | otherwise => 12
        | otherwise => 13

fn :: blocks Int Int   => Int
      blocks off total =
        | off >= total => off
        | off < 5 =>
          a = off + 1
          b = a * 2
          blocks b total
        | otherwise =>
          blocks (off + 1) total

fn :: main => ()
      main =  echo (split 0 0) (cell 0) (cell 3) (cell 9) (blocks 0 10)
EOF
timeout 120 stable format fmtlift.ridgun > fmtlift1.txt 2>&1
cp fmtlift.want fmtlift2.ridgun
timeout 120 stable format fmtlift2.ridgun > fmtlift2.txt 2>&1
timeout 120 ridgunc build fmtlift.ridgun -o fmtlift > fmtlift3.txt 2>&1
if cmp -s fmtlift.ridgun fmtlift.want && cmp -s fmtlift2.ridgun fmtlift.want && [ -x fmtlift ] && [ "$(timeout 20 ./fmtlift)" = "20 10 12 13 10" ]; then ok "stable format moves a result written left of its => with its lines, moves the last line of a block written left of it, and drops two closers on one line"; else bad "stable format left a result or a block line left of its block, moved the next option, kept a closer, or the program changed"; diff fmtlift.want fmtlift.ridgun | head -8; head -4 fmtlift3.txt; fi

# result: a text whose braces hold a text with an escaped quote (`{list nth or xs 9 "q\"uote"}`,
# FR-COMP-039) ends where the lexer says; up to 1.1.10 `stable format` took the rest of the file as
# one line and added a blank line at the end on every run (FR-TOOL-001, 1.1.11)
cp "$repo/tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun" fmtbraces.ridgun
timeout 120 stable format fmtbraces.ridgun > fmtbraces1.txt 2>&1
cp fmtbraces.ridgun fmtbraces2.ridgun
timeout 120 stable format fmtbraces2.ridgun > fmtbraces2.txt 2>&1
if cmp -s fmtbraces.ridgun fmtbraces2.ridgun && cmp -s fmtbraces.ridgun "$repo/tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun"; then ok "stable format leaves a text with a text in its braces as it is, and a second run changes nothing"; else bad "stable format changed a text with a text in its braces, or a second run changed it"; diff "$repo/tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun" fmtbraces2.ridgun | head -6; fi

# result: alternatives on a tuple of the parameters that can be written as clauses are written as those
# clauses (FR-COMP-038 Alternatives 12, 1.1.5): with guards where alternatives share a pattern, a constructor in
# parentheses, a `_` whose parameter the result uses written as the parameter, a result below its
# alternative moved with its blank line, the comments kept; and alternatives that cannot be clauses stay alternatives (a
# result that uses a parameter its pattern replaced, a condition followed by `otherwise`, a tuple
# that is not only parameters, a last alternative that does not take every value). A second run changes
# nothing, the program gives the same output before and after, and the result builds with --strict.
cat > fmtparam.ridgun <<'EOF'
fn :: walk Int Int Int => Int
      walk n acc k =  (n, acc, k) ->
        | (0, a, _) => a
        | (m, a, j) and j > 3 => walk (m - 1) (a + 2) 0
        | (m, a, j) => walk (m - 1) (a + 1) (j + 1)

fn :: size (Maybe Int) Int => String
      size m d =  (m, d) ->   -- the clause
        | (Some v, _) => "{v}"   -- a value
-- before the last
        | (_, x) => "none"

fn :: name Int Int => String
      name n k =  (n, k) ->
        | (0, _) =>
          m = k * 2

          "zero {m}"
        | otherwise => "n {n}"

fn :: bump Int Int => String
      bump n k =  (n, k) ->
        | (0, j) => "kept {n + j}"
        | otherwise => "kept {k}"

fn :: both Int Int => String
      both n k =  (n, k) ->
        | (0, j) and j > 0 => "yes"
        | otherwise => "no"

fn :: shift Int Int => String
      shift n k =  (n + 1, k) ->
        | (1, _) => "one"
        | otherwise => "other"

fn :: split Int Int => String
      split n k =  (n, k) ->
        | (0, j) => "a"
        | (1, j) => "b"

fn :: main => ()
      main =
        echo (walk 10 0 0) (size (Some 4) 0) (size Nothing 1) (name 0 3) (name 4 1)
        echo (bump 0 2) (bump 1 7) (both 0 1) (both 0 0) (shift 0 0) (split 1 1)
EOF
cat > fmtparam.want <<'EOF'
fn :: walk Int Int Int => Int
      walk 0   a   _   =  a
      walk m   a   j   =
        | j > 3 => walk (m - 1) (a + 2) 0
        | otherwise => walk (m - 1) (a + 1) (j + 1)

fn :: size (Maybe Int) Int => String
      -- the clause
      size (Some v)    _   =  "{v}" -- a value
-- before the last
      size _           x   =  "none"

fn :: name Int Int => String
      name 0   k   =
        m = k * 2

        "zero {m}"
      name n   _   =  "n {n}"

fn :: bump Int Int => String
      bump n   k   =  (n, k) ->
        | (0, j) => "kept {n + j}"
        | otherwise => "kept {k}"

fn :: both Int Int => String
      both n   k   =  (n, k) ->
        | (0, j) and j > 0 => "yes"
        | otherwise => "no"

fn :: shift Int Int => String
      shift n   k   =  (n + 1, k) ->
        | (1, _) => "one"
        | otherwise => "other"

fn :: split Int Int => String
      split n   k   =  (n, k) ->
        | (0, j) => "a"
        | (1, j) => "b"

fn :: main => ()
      main =
        echo (walk 10 0 0) (size (Some 4) 0) (size Nothing 1) (name 0 3) (name 4 1)
        echo (bump 0 2) (bump 1 7) (both 0 1) (both 0 0) (shift 0 0) (split 1 1)
EOF
cp fmtparam.ridgun fmtparam0.ridgun
timeout 120 stable format fmtparam.ridgun > fmtparam1.txt 2>&1
cp fmtparam.want fmtparam2.ridgun
timeout 120 stable format fmtparam2.ridgun > fmtparam2.txt 2>&1
if cmp -s fmtparam.ridgun fmtparam.want && cmp -s fmtparam2.ridgun fmtparam.want; then ok "stable format writes alternatives on the parameters as clauses where nothing can change, and leaves the others"; else bad "stable format wrote alternatives on the parameters wrong, or changed alternatives it must leave"; diff fmtparam.want fmtparam.ridgun | head -12; fi
timeout 120 ridgunc build fmtparam0.ridgun -o fmtparam0 > fmtparam3.txt 2>&1
timeout 120 ridgunc build --strict fmtparam.ridgun -o fmtparam > fmtparam4.txt 2>&1
if [ -x fmtparam0 ] && [ -x fmtparam ] && [ "$(timeout 20 ./fmtparam0)" = "$(timeout 20 ./fmtparam)" ]; then ok "the clauses stable format writes give what the alternatives gave, and build with --strict"; else bad "the clauses stable format writes do not build with --strict or give another output"; cat fmtparam4.txt | head -4; fi

# neighbours: the parts of the formatter that 1.1.8 joined with alternatives (the reading of a
# clause head, of an alternative and of its condition; FR-COMP-038 AC 17) write what 1.1.7 wrote:
# guards stay, alternatives with a condition become guards, `otherwise` that uses the parameters
# becomes a clause, and alternatives on one value stay
cat > fmtjoin.ridgun <<'EOF'
fn :: clamp Int Int Int => Int
      clamp lo hi n =
        | n < lo => lo
        | n > hi => hi
        | otherwise => n

fn :: walk Int Int => Int
      walk n acc =  (n, acc) ->
        | (0, a) => a
        | (m, a) and m > 100 => walk (m - 2) (a + 2)
        | (m, a) => walk (m - 1) (a + 1)

fn :: pair sum Int Int => Int
      pair sum a b =  (a, b) ->
        | (0, y) => y
        | (x, 0) => x
        | otherwise => a + b

fn :: label Int => String
      label n =  n ->
        | 0 => "zero"
        | otherwise => "many"

fn :: main => ()
      main =  echo (clamp 0 9 12) (walk 104 0) (pair sum 0 5) (pair sum 3 4) (label 0)
EOF
cat > fmtjoin.want <<'EOF'
fn :: clamp Int Int Int => Int
      clamp lo  hi  n   =
        | n < lo => lo
        | n > hi => hi
        | otherwise => n

fn :: walk Int Int => Int
      walk 0   a   =  a
      walk m   a   =
        | m > 100 => walk (m - 2) (a + 2)
        | otherwise => walk (m - 1) (a + 1)

fn :: pair sum Int Int => Int
      pair sum 0   y   =  y
      pair sum x   0   =  x
      pair sum a   b   =  a + b

fn :: label Int => String
      label n   =  n ->
        | 0 => "zero"
        | otherwise => "many"

fn :: main => ()
      main =  echo (clamp 0 9 12) (walk 104 0) (pair sum 0 5) (pair sum 3 4) (label 0)
EOF
cp fmtjoin.ridgun fmtjoin0.ridgun
timeout 120 stable format fmtjoin.ridgun > fmtjoin1.txt 2>&1
timeout 120 ridgunc build fmtjoin0.ridgun -o fmtjoin0 > fmtjoin2.txt 2>&1
timeout 120 ridgunc build fmtjoin.ridgun -o fmtjoin > fmtjoin3.txt 2>&1
if cmp -s fmtjoin.ridgun fmtjoin.want && [ -x fmtjoin0 ] && [ -x fmtjoin ] && [ "$(timeout 20 ./fmtjoin0)" = "$(timeout 20 ./fmtjoin)" ]; then ok "stable format writes clause heads, conditions and otherwise as before, and the program gives the same output"; else bad "stable format wrote clause heads, conditions or otherwise in another way, or the program changed"; diff fmtjoin.want fmtjoin.ridgun | head -12; fi

cd /
[ "$failed" -eq 0 ] && echo "the build tool holds"
exit "$failed"
