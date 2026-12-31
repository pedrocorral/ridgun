#!/bin/sh
# @seconds 1500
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
#   - `stable format` writes the print of S, in the columns of FR-TOOL-001 §2 and §3 (1.1.68.90,
#     FINDINGS E126), and a second run changes nothing; it keeps a body line
#     that starts like a clause head in the body (FINDINGS E26); a file that does not read is left
#     as it is, its diagnostics said, and the run ends with status 1 (1.1.68.58);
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
# A group that cannot run is "not run", never a pass: status 77, and its last line says why and how many
# checks nobody made.
if [ ! -x "$stable" ]; then echo "not run: there is no stable to ask, $(grep -c 'then ok "' "$0") checks"; exit 77; fi
repo=$PWD
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/stable.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
# `stable` starts the `ridgunc` of the PATH: the one this group was given is copied there, and RIDGUNC, which goes before the PATH, is
# taken away, so that a check says which it means
unset RIDGUNC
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
if [ -n "$want" ] && grep -q "^stable $want " ver.txt; then ok "the version is the one of build.ridgun ($want)"; else bad "the version is not the one of build.ridgun ('$want'): $(cat ver.txt)"; fi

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

# neighbours (E1120): a source written while the build runs is not in what was built, so the next run builds again
mkdir -p "$tmp/slow"
printf '#!/bin/sh\n"%s" "$@"; s=$?\n[ "$1" = build ] && [ -f %s/slow/once ] && { rm %s/slow/once; echo "-- while it runs" >> %s/demo/src/main/ridgun/demo/main.ridgun; }\nexit $s\n' "$(command -v ridgunc)" "$tmp" "$tmp" "$tmp" > "$tmp/slow/ridgunc"
chmod +x "$tmp/slow/ridgunc"; : > "$tmp/slow/once"; echo "-- another" >> src/main/ridgun/demo/main.ridgun
RIDGUNC="$tmp/slow/ridgunc" PATH="$tmp/slow:$PATH" timeout 300 stable build > slow.txt 2>&1
timeout 300 stable run 2>&1 | plain > run3.txt
if [ ! -f "$tmp/slow/once" ] && grep -q "Building native executable" run3.txt; then ok "a source written while a build runs is built by the next run"; else bad "a source written while a build ran was taken for built"; cat slow.txt run3.txt; fi

# context (E1186): the compiler is found on the PATH, and one put in its place builds again: `stable` alone in its folder, so that none is beside it
mkdir -p "$tmp/alone" "$tmp/onpath"; cp "$stable" "$tmp/alone/stable"
printf '#!/bin/sh\nexec "%s/bin/ridgunc" "$@"\n' "$tmp" > "$tmp/onpath/ridgunc"; chmod +x "$tmp/onpath/ridgunc"
by_path() { PATH="$tmp/onpath:$PATH" timeout 300 "$tmp/alone/stable" run 2>&1 | plain > "$1"; }
by_path path1.txt; by_path path2.txt; echo "# another" >> "$tmp/onpath/ridgunc"; by_path path3.txt
if grep -q "Hello from demo" path2.txt && ! grep -q "Building native" path2.txt && grep -q "Building native" path3.txt; then ok "another compiler put on the PATH builds again"; else bad "a program built by another compiler of the PATH was taken for current, or built with no change"; cat path1.txt path2.txt path3.txt; fi

# boundaries (E1185): a project made in a folder given with others above it is named as its own folder; a path that names nothing is refused
(cd "$tmp" && timeout 120 stable new up/there > deepnew.txt 2>&1; cd up/there 2>/dev/null && timeout 300 stable run 2>&1 | plain) > there.txt
(cd "$tmp" && timeout 60 stable new up/..) > nameless.txt 2>&1; rc=$?
if grep -q "Hello from there" there.txt && [ -f "$tmp/up/there/src/main/ridgun/there/main.ridgun" ] && [ "$rc" -eq 1 ] && grep -q "Usage: stable new" nameless.txt; then ok "a new project is named as its folder"; else bad "a new project in a folder below others: status $rc"; cat there.txt nameless.txt; fi

# errors: a source two folders down with a type error is seen by `stable check`
mkdir -p src/main/ridgun/a
printf 'fn :: near bad Int => Int\n      near bad n =  n + "x"\n' > src/main/ridgun/a/near.ridgun
timeout 300 stable check 2>&1 | plain > check.txt
if grep -q "a/near.ridgun: error" check.txt; then ok "stable check reports a source with a type error"; else bad "stable check did not report a/near.ridgun"; cat check.txt; fi
rm -rf src/main/ridgun/a

# result, errors: a source four folders down is checked, built into the program that imports it, formatted, and its
# test run from as deep (FR-TOOL-008 AC-1)
mkdir -p src/main/ridgun/lib/p/q/r src/test/ridgun/p/q/r
cp src/main/ridgun/demo/main.ridgun "$tmp/main.before"
printf 'fn :: far off => Int\n      far off   =   41\n' > src/main/ridgun/lib/p/q/r/deep.ridgun
printf 'import p/q/r/deep\n\nfn :: main => ()\n      main =  echo "deep {far off + 1}"\n' > src/main/ridgun/demo/main.ridgun
printf 'import p/q/r/deep\n\nfn :: main => ()\n      main =  echo "tested {far off}"\n' > "src/test/ridgun/p/q/r/test deep.ridgun"
timeout 300 stable check 2>&1 | plain > deep1.txt
timeout 300 stable run 2>&1 | plain > deep2.txt
timeout 300 stable test 2>&1 | plain > deep3.txt
timeout 300 stable format 2>&1 | plain > deep4.txt
if grep -q "lib/p/q/r/deep.ridgun" deep1.txt && grep -q "^deep 42$" deep2.txt && grep -q "^tested 41$" deep3.txt && grep -q "lib/p/q/r/deep.ridgun (formatted)" deep4.txt && grep -q '^      far off =  41$' src/main/ridgun/lib/p/q/r/deep.ridgun; then
  ok "a source four folders down is checked, built, tested and formatted"
else bad "a source four folders down was not reached: $(cat deep1.txt; cat deep2.txt; cat deep3.txt; cat deep4.txt)"; fi
rm -rf src/main/ridgun/lib/p src/test/ridgun/p; cp "$tmp/main.before" src/main/ridgun/demo/main.ridgun

# neighbours: an arch function with a variant needs a test file that calls it
mkdir -p src/main/ridgun/lib
cat > src/main/ridgun/lib/groups.ridgun <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a        =  a_i + a_i
        twice a on x64 =  a_i shl 1
EOF
asks() { grep -q "processor operation 'twice' has a variant and no test calls it" "$1"; }
timeout 300 stable test 2>&1 | plain > t1.txt
if asks t1.txt; then ok "an arch function with a variant and no test stops stable test"; else bad "no test was asked for the arch function"; cat t1.txt; fi
# errors: the name in a comment, in a text, or inside the longer name of another function is
# not a call (docs/compiler/FINDINGS.md A27: each of the three passed up to 1.0.69)
printf -- '-- twice is tested below\nfn :: main => ()\n      main =  echo 1 -- twice t\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2a.txt
if asks t2a.txt; then ok "the name of the operation in a comment is not its test"; else bad "a name in a comment was taken as a test"; cat t2a.txt; fi
printf 'fn :: main => ()\n      main =  echo "twice gives the double"\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2b.txt
if asks t2b.txt; then ok "the name of the operation in a text is not its test"; else bad "a name in a text was taken as a test"; cat t2b.txt; fi
printf 'fn :: twice more Int => Int\n      twice more n =  n + n + n\n\nfn :: main => ()\n      main =  echo (twice more 2) (untwice 3)\n\nfn :: untwice Int => Int\n      untwice n =  n\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2c.txt
if asks t2c.txt; then ok "the name inside the longer name of another function is not its test"; else bad "a longer name was taken as a test"; cat t2c.txt; fi
# result: a call inside the braces of a text is a call; `{{twice}}` is the text "{twice}", not one
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo "the double is {twice t}"\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2e.txt
if ! asks t2e.txt; then ok "a call inside the braces of a text is its test"; else bad "a call inside the braces of a text was not taken as a test"; cat t2e.txt; fi
printf 'fn :: main => ()\n      main =  echo "write {{twice t}} to call it"\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2f.txt
if asks t2f.txt; then ok "the name between doubled braces of a text is not its test"; else bad "a name between doubled braces was taken as a test"; cat t2f.txt; fi
# errors: a text in single quotes is a text, and the name of an `op ::` is a longer name
# (docs/compiler/FINDINGS.md A42: both passed as a call up to 1.0.82)
printf "fn :: main => ()\n      main =  echo 'call twice t here, or {twice t}'\n" > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2g.txt
if asks t2g.txt; then ok "the name of the operation in a text in single quotes is not its test"; else bad "a name in a text in single quotes was taken as a test"; cat t2g.txt; fi
printf 'op :: laid Int twice over Int => Int\n      laid a twice over b =  a + b\n\nfn :: main => ()\n      main =  echo (laid 1 twice over 2)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2h.txt
if asks t2h.txt; then ok "the name inside the name of an op function is not its test"; else bad "the name of an op function was taken as a test"; cat t2h.txt; fi
# result: after a text in single quotes on the same line, a call is still a call
printf "import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo 'the double:' (twice t)\n" > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t2i.txt
if ! asks t2i.txt; then ok "a call after a text in single quotes is its test"; else bad "a call after a text in single quotes was not taken as a test"; cat t2i.txt; fi
# speed: the test files are read once, whatever their size: 40 000 lines with texts and comments
# and no call are refused in less than 5 s (the code of each such line is read character by character)
awk 'BEGIN { print "fn :: main => ()"; print "      main ="; for (i = 0; i < 20000; i++) { print "        echo \"line " i " of the suite, twice as long\" -- twice"; print "        -- a comment about twice, line " i } }' > "src/test/ridgun/test groups.ridgun"
t0=$(date +%s%N)
timeout 60 stable test 2>&1 | plain > t2d.txt
ms=$(( ($(date +%s%N) - t0) / 1000000 ))
if asks t2d.txt && [ "$ms" -lt 5000 ]; then ok "test files of 40 000 lines are read in time ($ms ms)"; else bad "40 000 lines of tests took $ms ms, or the missing test was not asked for"; cat t2d.txt; fi
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (twice t)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3.txt
if ! asks t3.txt; then ok "a call of the operation in a test file is its test"; else bad "a real call was not taken as a test"; cat t3.txt; fi

# neighbours: an operation of another module with the same words is another operation, and calling it is no test
# of this one; a call by the word of the module, and the operation given as a value, are its tests
printf 'module :: others\n\nfn :: twice Int => Int\n      twice n =  n + n\n\nmodule :: root\n\nfn :: main => ()\n      main =  echo (others.twice 2)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3a.txt
if asks t3a.txt; then ok "a function of another module with the words of the operation is not its test"; else bad "a function of another module was taken as a test"; cat t3a.txt; fi
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (groups.twice t)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3b.txt
if ! asks t3b.txt; then ok "a call by the word of its module is its test"; else bad "a call by the word of the module was not taken as a test"; cat t3b.txt; fi
printf 'import groups\n\nfn :: on both (Tensor[U32 * 4] => Tensor[U32 * 4]) Tensor[U32 * 4] => Tensor[U32 * 4]\n      on both f t =  f (f t)\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (on both (twice) t)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3c.txt
if ! asks t3c.txt; then ok "the operation given as a value is its test"; else bad "the operation given as a value was not taken as a test"; cat t3c.txt; fi

# neighbours: an operation whose signature is on two lines is one too, and a call by the word of its module its test
# (FR-TOOL-008 AC-2)
cp src/main/ridgun/lib/groups.ridgun "$tmp/groups.before"
printf 'arch :: twice Tensor[U32 *\n                     4] => Tensor[U32 * 4]\n        twice a        =  a_i + a_i\n        twice a on x64 =  a_i shl 1\n' > src/main/ridgun/lib/groups.ridgun
printf 'fn :: main => ()\n      main =  echo 1\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3d.txt
printf 'import groups\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (groups.twice t)\n' > "src/test/ridgun/test groups.ridgun"
timeout 300 stable test 2>&1 | plain > t3e.txt
if asks t3d.txt && ! asks t3e.txt; then ok "an operation with its signature on two lines is asked for its test, and a call by its module is one"; else bad "an operation with its signature on two lines: $(cat t3d.txt; cat t3e.txt)"; fi
cp "$tmp/groups.before" src/main/ridgun/lib/groups.ridgun
# context: the answers of the compiler are taken away once read
if ls -A .stable | grep -qE '^(modules|operations|format|values)'; then bad "stable left an answer of the compiler in .stable: $(ls -A .stable)"; else ok "stable leaves no answer of the compiler behind"; fi

# result: the project has a variant, so each suite runs twice; the second run sees RIDGUN_CPU=2
printf 'fn :: main => ()\n      main =  echo ("cpu variable: " + (sys getenv "RIDGUN_CPU"))\n' > "src/test/ridgun/test cpu.ridgun"
timeout 300 stable test 2>&1 | plain > t4.txt
if grep -q "^cpu variable: 2$" t4.txt; then ok "the second run of a suite gets RIDGUN_CPU=2"; else bad "the second run did not get RIDGUN_CPU=2"; cat t4.txt; fi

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
if grep -q "Passed 1/1" t.txt && [ -d out ] && [ ! -e target ]; then ok "the test binaries go to the target dir of build.ridgun"; else bad "stable test did not use the target dir of build.ridgun"; cat t.txt; ls -a; fi
# context, neighbours: the tests of folders below the test folder run too, two of one name each with
# its own result; a file whose name is no test's is not run
mkdir -p src/test/ridgun/crypto/hash src/test/ridgun/net
printf 'fn :: main => ()\n      main =  echo "one of crypto"\n' > "src/test/ridgun/crypto/hash/test same.ridgun"
printf 'fn :: main => ()\n      main =  echo "one of net"\n' > "src/test/ridgun/net/test same.ridgun"
printf 'fn :: main => ()\n      main =  sys exit 1\n' > src/test/ridgun/net/helper.ridgun
timeout 300 stable test 2>&1 | plain > t5.txt
if grep -q "Passed 3/3" t5.txt && grep -q "one of crypto" t5.txt && grep -q "one of net" t5.txt; then ok "the tests of every folder below the test folder run"; else bad "a test in a folder below the test folder did not run"; cat t5.txt; fi
rm -rf src/test/ridgun/crypto src/test/ridgun/net
timeout 120 stable info 2>&1 | plain > info.txt
if grep -q "Project Name : other" info.txt && grep -q "Target Dir   : out/" info.txt; then ok "a build.ridgun with idem headers is read"; else bad "a build.ridgun with idem headers was not read"; cat info.txt; fi
# `stable add` takes a package of omni.lock: a library file here
echo "-- a library" > "$tmp/gadget.ridgunlib"
printf 'fn :: locked packages => [String]\n      locked packages =  ["gadget|p|gadget|1.0.0|d|%s"]\n' "$tmp/gadget.ridgunlib" > omni.lock
timeout 120 stable add gadget 2>&1 | plain > add.txt
if [ "$(grep -c '^ *dependencies =  ' build.ridgun)" -eq 1 ] && grep -q '^        dependencies =  \["gadget"\]$' build.ridgun && ! grep -qF '\n' build.ridgun; then
  ok "stable add changes the dependencies of an idem header"
else
  bad "stable add did not change the one dependencies clause"; cat add.txt; cat build.ridgun
fi
grep -v "dependencies" build.ridgun > b.txt && mv b.txt build.ridgun
timeout 120 stable add gadget 2>&1 | plain > add2.txt
timeout 120 stable deps 2>&1 | plain > deps.txt
if grep -q '^fn :: dependencies => \[String\]$' build.ridgun && grep -q '^      dependencies =  \["gadget"\]$' build.ridgun && ! grep -qF '\n' build.ridgun && grep -q "gadget -> " deps.txt; then
  ok "stable add writes the declaration a build.ridgun lacks, and stable deps reads it"
else
  bad "stable add did not write a dependencies declaration that can be read"; cat add2.txt; cat build.ridgun; cat deps.txt
fi
# speed (E1184, FR-TOOL-007 point 3): a command asks the compiler once for the values of each file, however many packages there are
mkdir -p "$tmp/asked"; echo "-- a library" > "$tmp/widget.ridgunlib"
printf '#!/bin/sh\necho "$1 $2" >> "%s/asked/log"\nexec "%s/bin/ridgunc" "$@"\n' "$tmp" "$tmp" > "$tmp/asked/ridgunc"; chmod +x "$tmp/asked/ridgunc"
cp omni.lock "$tmp/lock.before"; cp build.ridgun "$tmp/one.before"
printf 'fn :: locked packages => [String]\n      locked packages =  ["gadget|p|gadget|1.0.0|d|%s", "widget|p|widget|1.0.0|d|%s"]\n' "$tmp/gadget.ridgunlib" "$tmp/widget.ridgunlib" > omni.lock
RIDGUNC="$tmp/asked/ridgunc" timeout 120 stable add widget > asked1.txt 2>&1; mv "$tmp/asked/log" "$tmp/asked/add"
RIDGUNC="$tmp/asked/ridgunc" timeout 120 stable deps 2>&1 | plain > asked2.txt; mv "$tmp/asked/log" "$tmp/asked/deps"
if grep -q "gadget -> " asked2.txt && grep -q "widget -> " asked2.txt && [ -z "$(sort "$tmp/asked/add" | uniq -d)$(sort "$tmp/asked/deps" | uniq -d)" ] && [ "$(wc -l < "$tmp/asked/deps")" -eq 2 ]; then ok "a command asks once for the values of each file"; else bad "a command asked more than once for the values of a file"; cat asked1.txt asked2.txt "$tmp/asked/add" "$tmp/asked/deps"; fi
mv "$tmp/lock.before" omni.lock; mv "$tmp/one.before" build.ridgun
# neighbours: a package added again is not written twice (`list contains`, 1.1.32: the alias
# `list str contains` left libs); result: a task of two words takes the words typed after its name
# (`list drop`, the same change)
timeout 120 stable add gadget 2>&1 | plain > add3.txt
if [ "$(grep -c 'gadget' build.ridgun)" -eq 1 ]; then ok "stable add of a package already there keeps one"; else bad "stable add wrote a package twice"; cat add3.txt; cat build.ridgun; fi
printf '\nfn :: task say hello => String\n      task say hello =  "echo said"\n' >> build.ridgun
timeout 120 stable say hello there 2>&1 | plain > say.txt
if grep -q "said there" say.txt; then ok "a task of two words takes the words after its name"; else bad "a task of two words did not take the words after its name"; cat say.txt; fi
# boundaries (E1121): a word typed after a task is one word, whatever is in it
timeout 120 stable say hello 'a  b; echo two' '$HOME' 2>&1 | plain > say2.txt
if grep -qxF 'said a  b; echo two $HOME' say2.txt; then ok "a word after a task reaches it as it was typed"; else bad "a word after a task was read by the shell"; cat say2.txt; fi
# neighbours (E1154): a command that takes no word after it (a loop, a choice, a group) runs where no word is typed, and gives its status; ten words
# typed after a task each have their place
cat >> build.ridgun <<'EOF'

fn :: task each => String
      task each =  "for f in a b; do echo \"at $f\"; done"

fn :: task chosen => String
      task chosen =  "if [ -d src ]; then echo there; fi"

fn :: task apart => String
      task apart =  "(echo inside; exit 7)"
EOF
timeout 120 stable each 2>&1 | plain > each.txt; timeout 120 stable chosen 2>&1 | plain >> each.txt; timeout 120 stable apart > apart.txt 2>&1; st=$?
if grep -qxF 'at a' each.txt && grep -qxF 'at b' each.txt && grep -qxF 'there' each.txt && plain < apart.txt | grep -qxF 'inside' && [ "$st" -eq 7 ]; then ok "a task that is a loop, a choice or a group runs, and gives its status"; else bad "a task that is a loop, a choice or a group: status $st"; cat each.txt apart.txt; fi
timeout 120 stable say hello 1 2 3 4 5 6 7 8 9 'ten 10' 2>&1 | plain > say10.txt
if grep -qxF 'said 1 2 3 4 5 6 7 8 9 ten 10' say10.txt; then ok "ten words typed after a task each reach it"; else bad "ten words after a task did not each reach it"; cat say10.txt; fi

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
if [ "$st" -ne 0 ] && plain < parse.txt | grep -q '^syntax error at build.ridgun:4:' && plain < parse.txt | grep -q 'build.ridgun cannot be read'; then ok "a build.ridgun that does not parse stops stable with the error of the parser"; else bad "a build.ridgun that does not parse did not stop stable (status $st)"; cat parse.txt; fi
cp "$tmp/build.before" build.ridgun
# speed, memory: `ridgunc values` on a large file, `builtins.ridgun` of the compiler (1 200 lines,
# the tables of the built-ins), in at most 5 s and 512 MB of peak memory
start=$(date +%s%N)
ridgunc values "$repo/src/main/ridgun/lib/common/builtins.ridgun" > "$tmp/pvalues.txt" 2>&1 &
pid=$!
top=0
while kill -0 "$pid" 2> /dev/null; do
  v=$(awk '/VmHWM/{print $2}' "/proc/$pid/status" 2> /dev/null)
  case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
  sleep 0.02
done
wait "$pid"; rc=$?
ms=$(( ($(date +%s%N) - start) / 1000000 ))
if [ "$rc" -eq 0 ] && grep -q '^[0-9]*-[0-9]* contraction word = "@"' "$tmp/pvalues.txt"; then ok "ridgunc values reads builtins.ridgun"; else bad "ridgunc values did not read builtins.ridgun (status $rc)"; cat "$tmp/pvalues.txt"; fi
if [ "$ms" -le 5000 ]; then ok "ridgunc values on builtins.ridgun in $ms ms (at most 5000)"; else bad "ridgunc values on builtins.ridgun took $ms ms (at most 5000)"; fi
if [ "$top" -gt 0 ] && [ "$top" -le 524288 ]; then ok "ridgunc values on builtins.ridgun with $top KB of peak memory (at most 524288)"; else bad "ridgunc values on builtins.ridgun: peak memory $top KB (at most 524288)"; fi

# result: `stable format` is the print of S (04, what the tools read): one space between two atoms
# that do not touch, a clause at 6 (8 under `arch ::` and `idem ::`), a block two columns right of
# its line, and the columns of FR-TOOL-001 §2 and §3: each slot of a signature and each cell of a
# clause head that matches it at one column, `=` under `=>`; a clause that does not match (the
# variant `on x64`) keeps one space. A second run changes nothing.
cat > fmt.ridgun <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a        =  a_i + a_i
        twice a on x64 =  a_i shl 1

idem :: binomial Int Int => Int
        binomial n k =
          | k == 0 => 1
          | k == n => 1
          | otherwise => (binomial (n - 1) (k - 1)) + (binomial (n - 1) k)

fn :: total [Int] => Int
      total xs    =
        xs -> map (x => x * 2) -> list len
EOF
cat > fmt.want <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a               =  a_i + a_i
        twice a on x64 =  a_i shl 1

idem :: binomial Int Int => Int
        binomial n   k   =
          | k == 0 => 1
          | k == n => 1
          | otherwise => binomial (n - 1) (k - 1) + binomial (n - 1) k

fn :: total [Int] => Int
      total xs    =
        xs -> map (x => x * 2) -> list len
EOF
timeout 120 stable format fmt.ridgun > fmt1.txt 2>&1; rc1=$?
cp fmt.want fmt2.ridgun
timeout 120 stable format fmt2.ridgun > fmt2.txt 2>&1; rc2=$?
if cmp -s fmt.ridgun fmt.want && cmp -s fmt2.ridgun fmt.want && [ "$rc1" -eq 0 ] && [ "$rc2" -eq 0 ] && grep -q 'already formatted' fmt2.txt; then ok "stable format writes the print of S, and a second run changes nothing"; else bad "stable format: status $rc1 and $rc2: $(diff fmt.want fmt.ridgun | tr '\n' ' ')"; fi

# result: pairs of parentheses that change nothing go (FR-TOOL-001 AC6): the file still passes the strict check, the program built
# from it is byte for byte the one built before, and a second run changes nothing. The pairs that group what the order of the
# operators does not, or an operand of a call, stay; two that open a line together both go, and the line keeps its column (FINDINGS E1210); those in the types of a signature or of a `type` line are not touched; a file
# with a name that does not resolve keeps every pair.
mkdir "$tmp/pairs"; cd "$tmp/pairs" || exit 1
cat > pairs.ridgun <<'EOF'
fn :: area Int Int => Int
      area w h =  ((w) * (h)) + (2 * (w + h))

type Box = Box (Int)

fn :: far (Int) => Bool
      far n =  (n > 10) and (not (n == 20))

fn :: met [Int] Int => Bool
      met ns k =
        m = k + 1
        ((ns map (n => (n + k))) filter (n => n == m)) ->
          | (_:_) => True
          | [] => False

fn :: main => ()
      main =
        ns = [1, 2, 3] -> map (n => (area (n) (n + 1)))
        echo "{(area 2 3)} {(list len ns)} {far 11}"
EOF
cat > pairs.want <<'EOF'
fn :: area Int Int => Int
      area w   h   =  w * h + 2 * (w + h)

type Box = Box (Int)

fn :: far (Int) => Bool
      far n     =  n > 10 and not n == 20

fn :: met [Int] Int => Bool
      met ns    k   =
        m = k + 1
        ns map (n => n + k) filter (n => n == m) ->
          | _:_ => True
          | [] => False

fn :: main => ()
      main =
        ns = [1, 2, 3] -> map (n => area n (n + 1))
        echo "{area 2 3} {list len ns} {far 11}"
EOF
sed 's/far 11/fur 11/' pairs.ridgun > lost.ridgun
timeout 120 ridgunc build pairs.ridgun -o before --strict --quiet > pairs0.txt 2>&1; rc0=$?
timeout 120 ridgunc format pairs.ridgun > pairs1.txt 2>&1; rc1=$?
cp pairs.ridgun pairs.once
timeout 120 ridgunc format pairs.ridgun > pairs2.txt 2>&1; rc2=$?
timeout 120 ridgunc build pairs.ridgun -o after --strict --quiet > pairs3.txt 2>&1; rc3=$?
timeout 120 ridgunc format lost.ridgun > pairs4.txt 2>&1; rc4=$?
if [ "$rc0$rc1$rc2$rc3$rc4" = 00000 ] && cmp -s pairs.once pairs.want && cmp -s pairs.once pairs.ridgun && cmp -s before after; then ok "stable format leaves out the parentheses that change nothing, and the program is the same bytes"; else bad "parentheses that change nothing: status $rc0 $rc1 $rc2 $rc3 $rc4: $(diff pairs.want pairs.once | tr '\n' ' ')$(cat pairs0.txt pairs3.txt)"; fi
if grep -qF '((w) * (h)) + (2 * (w + h))' lost.ridgun; then ok "a file with a name that does not resolve keeps its parentheses"; else bad "a file that does not resolve lost parentheses: $(cat lost.ridgun)"; fi
cd "$tmp/other" || exit 1

# neighbours: a line right of the clause heads is in a body even when it starts like a head
# (FINDINGS E26); a text whose braces hold a text with an escaped quote (FR-COMP-039) ends where the
# lexer says. Both are in the layout of the print already, so they come back as they are.
cat > fmtlocal.ridgun <<'RIDGUN_FMTLOCAL'
fn :: config => Int
      config =
        config = 5
        config + 1
RIDGUN_FMTLOCAL
cp fmtlocal.ridgun fmtlocal.want
cp "$repo/tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun" fmtbraces.ridgun
timeout 120 stable format fmtlocal.ridgun fmtbraces.ridgun > fmtlocal.txt 2>&1
if cmp -s fmtlocal.ridgun fmtlocal.want && cmp -s fmtbraces.ridgun "$repo/tests/cases/strings/a_text_inside_the_braces_of_a_text_is_read_as_a_text.ridgun"; then ok "stable format keeps a body line that starts like a head, and a text with a text in its braces"; else bad "stable format changed a file in the layout of the print: $(diff fmtlocal.want fmtlocal.ridgun | tr '\n' ' ')"; fi

# errors: a file that does not read is not written: `|.` (not part of the language from 1.1.11,
# FR-COMP-041) and alternatives left of the block of their `->` (point 7). Its diagnostics are said
# with their lines, the other file of the run is formatted, and the status is 1.
printf 'fn :: code Bool => Int\n      code cached =\n        | cached => 304\n        | otherwise => 200 |.\n' > fmtdot.ridgun
printf 'fn :: look Int => Int\n      look k =\n        lookup k ->\n        | Some n => n\n        | otherwise => 0\n' > fmtleft.ridgun
cp fmtdot.ridgun fmtdot.want; cp fmtleft.ridgun fmtleft.want
printf 'fn :: one => Int\n      one   =   1\n' > fmtgood.ridgun
timeout 120 stable format fmtdot.ridgun fmtgood.ridgun fmtleft.ridgun > fmtbad.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && cmp -s fmtdot.ridgun fmtdot.want && cmp -s fmtleft.ridgun fmtleft.want && [ "$(cat fmtgood.ridgun)" = "$(printf 'fn :: one => Int\n      one =  1')" ] && [ "$(grep -c 'it does not read' fmtbad.txt)" -eq 2 ]; then ok "stable format leaves a file that does not read as it is, says why, formats the others, and ends with status 1"; else bad "stable format on files that do not read: status $rc: $(cat fmtbad.txt)"; fi

# errors: a line of a file `stable` reads that is not of its form is refused where it is, with the file, the line and
# what it lacks (law 5): the lock of omni, the links of the developer. No package is read from half a line.
mkdir "$tmp/lines" "$tmp/lines/home" "$tmp/lines/home/.stable"; cd "$tmp/lines" || exit 1
echo "-- a library" > gadget.ridgunlib
printf 'fn :: project name => String\n      project name =  "lines"\n\nfn :: dependencies => [String]\n      dependencies =  ["gadget"]\n' > build.ridgun
good='"gadget|p|gadget|1.0.0|d|gadget.ridgunlib"'
says() { # WORDS WHAT: `stable deps` fails and its text holds the words
  HOME=$tmp/lines/home timeout 60 stable deps > said.txt 2>&1; rc=$?; plain < said.txt > said2.txt
  if [ "$rc" -ne 0 ] && grep -qF "$1" said2.txt; then ok "$2"; else bad "$2: status $rc, $(cat said2.txt)"; fi; }
lock() { printf 'fn :: locked packages => [String]\n      locked packages =  [%s]\n' "$1" > omni.lock; }
lock '"other|p|other"'; says "omni.lock: the line 'other|p|other' has 3 fields, not 6" "a line of omni.lock cut short is refused with its fields counted"
lock "$good, \"other|p|other|1.0.0|d|o|more\""; says "'other|p|other|1.0.0|d|o|more' has 7 fields, not 6" "a line of omni.lock too long is refused, also beside the one of the package asked"
lock '"gadget|p|gadget||d|gadget.ridgunlib"'; says "has an empty name, version or artifact" "a line of omni.lock with an empty version is refused"
lock '"gadget|||1.0.0||gadget.ridgunlib"'
if HOME=$tmp/lines/home timeout 60 stable deps > said.txt 2>&1 && grep -q "gadget -> " said.txt; then ok "a line of omni.lock with no product, library and digest is read"; else bad "a line of omni.lock with no product, library and digest was not read"; cat said.txt; fi
lock "$good"; printf 'gadget /somewhere\n' > home/.stable/dev-links
says "dev-links: the line 'gadget /somewhere' has 1 fields, not 2" "a developer link with no mark is refused and not passed over"
HOME=$tmp/lines/home timeout 60 stable dev unlink gadget > said.txt 2>&1; rc=$?
if [ "$rc" -ne 0 ] && [ "$(cat home/.stable/dev-links)" = "gadget /somewhere" ]; then ok "a file of links that does not read is not written over"; else bad "a file of links that does not read was written over (status $rc)"; fi
rm -f home/.stable/dev-links
# result, errors: the kinds of a project (FR-COMP-006 point 2): `both` builds the library and the programs; with no kind
# written, sources with a library and no program are a library; another word is refused and builds nothing.
mkdir -p "$tmp/kinds/src/main/ridgun/lib" "$tmp/kinds/src/main/ridgun/kinds"; cd "$tmp/kinds" || exit 1
printf 'module :: kinds\n\nfn :: twice Int => Int\n      twice n =  n * 2\n' > src/main/ridgun/lib/kinds.ridgun
printf 'fn :: main => ()\n      main =  echo "a program"\n' > src/main/ridgun/kinds/main.ridgun
kind() { printf 'fn :: project name => String\n      project name =  "kinds"\n' > build.ridgun; [ -z "$1" ] || printf '\nfn :: project kind => String\n      project kind =  "%s"\n' "$1" >> build.ridgun; rm -rf target; timeout 200 stable build > built.txt 2>&1; rc=$?; made=$(cd target 2>/dev/null && ls | grep -v stamp | tr '\n' ' '); }
kind both; if [ "$rc" -eq 0 ] && [ "$made" = "kinds kinds.ridgunlib " ]; then ok "a project of both kinds builds its library and its program"; else bad "a project of both kinds: status $rc, made '$made'"; cat built.txt; fi
kind app; if [ "$rc" -eq 0 ] && [ "$made" = "kinds " ]; then ok "a project of kind app builds its program"; else bad "a project of kind app: status $rc, made '$made'"; cat built.txt; fi
kind librry; if [ "$rc" -ne 0 ] && [ -z "$made" ] && grep -q "project kind" built.txt; then ok "a kind no project has is refused"; else bad "a kind no project has: status $rc, made '$made'"; cat built.txt; fi
kind ""; if [ "$rc" -eq 0 ] && [ "$made" = "kinds " ]; then ok "a project that names no kind and has a program builds it"; else bad "a project that names no kind: status $rc, made '$made'"; cat built.txt; fi
rm -rf src/main/ridgun/kinds
kind ""; if [ "$rc" -eq 0 ] && [ "$made" = "kinds.ridgunlib " ]; then ok "a project that names no kind and has only a library builds it"; else bad "a project of a library that names no kind: status $rc, made '$made'"; cat built.txt; fi

# result, neighbours: what a path says by its writing (stable/pathnames), asked of the module `stable` is built from: the
# name and the folder of a name alone, of a path with `\`, of one that ends in a mark, of one in the root and of the root.
mkdir "$tmp/written"; cd "$tmp/written" || exit 1
cp "$repo/src/main/ridgun/stable/pathnames.ridgun" .
cat > main.ridgun <<'RIDGUN_WRITTEN'
import pathnames

fn :: said String => ()
      said path =  (parent folder path) ->
        | Some dir => echo "{path}: name '{base name path}', in '{dir}'"
        | Nothing => echo "{path}: name '{base name path}', in no folder"

fn :: main => ()
      main =
        said "gadget"
        said "one/two/gadget"
        said "one\\two\\gadget"
        said "one/two\\gadget"
        said "one/two/"
        said "one\\"
        said "/gadget"
        said "/"
        said ""
RIDGUN_WRITTEN
cat > want.txt <<'RIDGUN_WANT'
gadget: name 'gadget', in no folder
one/two/gadget: name 'gadget', in 'one/two'
one\two\gadget: name 'gadget', in 'one\two'
one/two\gadget: name 'gadget', in 'one/two'
one/two/: name '', in 'one/two'
one\: name '', in 'one'
/gadget: name 'gadget', in '/'
/: name '', in no folder
: name '', in no folder
RIDGUN_WANT
if timeout 120 ridgunc build main.ridgun -o written --quiet > built.txt 2>&1 && timeout 10 ./written > got.txt 2>&1 && cmp -s got.txt want.txt; then ok "the name and the folder of a path are what its writing says, with either mark and with none"; else bad "the name and the folder of a path"; cat built.txt; diff want.txt got.txt; fi

cd /
[ "$failed" -eq 0 ] && echo "the build tool holds"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
