#!/bin/sh
# @tests TS-COMP-034
# @tests TS-TOOL-001
# @tests TS-TOOL-007
# @tests TS-TOOL-008
# @tests TS-COMP-053
# aspect: errors, result, targets, neighbours, speed, context
# The command line of ridgunc: what it does with a word it does not know, and where its flags
# may stand.
#   - an unknown target stops the build with a message and status 1 (up to 1.0.64 it gave an
#     x86-64 ELF without a word);
#   - an unknown command says so and ends with status 2 (it printed the help with status 0);
#   - `--timings`, `--strict` and `--quiet` may stand anywhere, alone or together (`--timings`
#     before the file was read as the file);
#   - `--timings` ends with the peak resident memory of the compiler alone: of a build for the
#     pure x86-64 encoder, which starts no other program, the peak the kernel gives for the run,
#     within what the kernel's counters of each processor may hold back (computed from the
#     machine); of a build with LLVM, no more than the peak of the run and of LLVM;
#   - the targets a project builds for give a file: x86_64-linux, x86_64-elf, wasm32;
#   - a program that did not change is not built again: the second build is a copy of the
#     first (1.0.76), a change in an imported module, `--timings` and RIDGUN_NO_CACHE are real
#     builds, and a build that fails is never kept.
#   - `modules`, `operations` and `format`, what `stable` asks (FR-TOOL-008): their lines, `-o`, a file that does
#     not read and a folder that is not there.
# Run from the repository root:  sh tests/runtime/run-cli.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/cli.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
cat > main.ridgun <<'EOF'
fn :: main => ()
      main =  echo "built"
EOF
failed=0
ok() { echo "ok    cli: $1"; }
bad() { echo "FAIL  cli: $1"; failed=1; }

# errors
timeout 120 "$ridgunc" build main.ridgun -o x --target nosuchmachine > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "unknown target 'nosuchmachine'" out.txt && [ ! -e x ]; then ok "an unknown target stops the build"; else bad "unknown target: status $rc, $(cat out.txt)"; fi
timeout 120 "$ridgunc" bild main.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 2 ] && grep -q "unknown command 'bild'" out.txt; then ok "an unknown command ends with status 2"; else bad "unknown command: status $rc, $(cat out.txt)"; fi
timeout 120 "$ridgunc" > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && grep -q "^Usage:" out.txt; then ok "no command prints the help"; else bad "no command: status $rc"; fi
# errors, result: the words of build are read in any order, and a word that is no option stops
# the line with status 2 (FINDINGS A108: up to 1.1.33 each order was a clause of its own, and a
# word not foreseen was taken for the file to build)
timeout 120 "$ridgunc" build --stirct main.ridgun -o x > out.txt 2>&1; rc=$?
if [ "$rc" -eq 2 ] && grep -q "unknown option '--stirct'" out.txt && [ ! -e x ]; then ok "an unknown option of build ends with status 2"; else bad "unknown option: status $rc, $(cat out.txt)"; fi
timeout 120 "$ridgunc" build main.ridgun other.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 2 ] && grep -q "two files to build" out.txt; then ok "two files to build end with status 2"; else bad "two files: status $rc, $(cat out.txt)"; fi
rm -f ord; timeout 120 "$ridgunc" build -o ord --quiet main.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ -x ord ]; then ok "-o before the file builds"; else bad "-o before the file: status $rc, $(cat out.txt)"; fi
rm -f ord; timeout 120 "$ridgunc" build --quiet main.ridgun -o ord --target x86_64-linux > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ -x ord ]; then ok "--target after -o builds"; else bad "--target after -o: status $rc, $(cat out.txt)"; fi
# context: a program whose name ends like the source of ridgunc is a program (up to 1.1.33
# `ridgunc run myridgunc.ridgun` printed the help)
cp main.ridgun myridgunc.ridgun
timeout 120 "$ridgunc" run myridgunc.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && ! grep -q "^Usage:" out.txt && [ -s out.txt ]; then ok "a program named myridgunc.ridgun runs"; else bad "myridgunc.ridgun: status $rc, $(cat out.txt)"; fi

# context, result: the words after the file of `run` are the program's, an option of ridgunc among them too; before it they are ridgunc's
printf 'fn :: main => ()\n      main =  echo (list drop (cli args) 1)\n' > told.ridgun
timeout 120 "$ridgunc" run told.ridgun a --quiet b --timings --strict > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ "$(tail -n 1 out.txt)" = "[a, --quiet, b, --timings, --strict]" ]; then ok "the words after the file of run are the program's"; else bad "run with words: status $rc, $(cat out.txt)"; fi
timeout 120 "$ridgunc" --timings run told.ridgun a > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && grep -q "ridgunc timings" out.txt && grep -qx "\[a\]" out.txt; then ok "an option before the file of run is ridgunc's"; else bad "--timings run: status $rc, $(cat out.txt)"; fi

# errors: every command refuses in one form, `[ridgunc <command>] Error: <why>`, on one line: with
# status 1 what it was given to read, with status 2 a line that cannot be read
refuses() { # refuses <status> <text> <words of the line>...
  want=$1; why=$2; shift 2
  timeout 120 "$ridgunc" "$@" > out.txt 2>&1; rc=$?
  if [ "$rc" -eq "$want" ] && [ "$(wc -l < out.txt)" -eq 1 ] && grep -qF "[ridgunc $1] Error: $why" out.txt; then ok "refused with status $want: $*"; else bad "$*: status $rc, $(cat out.txt)"; fi
}
: > empty.ridgun
refuses 1 "empty or missing source file: gone.ridgun" check gone.ridgun
refuses 1 "empty or missing source file: empty.ridgun" check empty.ridgun
refuses 1 "empty or missing source file: gone.ridgun" struct gone.ridgun
refuses 1 "--part needs a prefix" struct main.ridgun --part
refuses 1 "no file given" struct
refuses 1 "no file given" values
refuses 1 "no file 'gone.ridgun'" values gone.ridgun
refuses 2 "stage nine has no dump; the stages that have one: " dump --stage nine main.ridgun
refuses 2 "the file is not there" dump --stage 2 gone.ridgun
refuses 2 "ridgunc dump --stage <n> <file.ridgun>" dump main.ridgun
refuses 2 "ridgunc lint --root <dir> [--design <file>] <file.ridgun>..." lint main.ridgun
refuses 1 "empty or missing source file: gone.txt" lint --root . --design gone.txt main.ridgun
printf 'knot front/read\n' > said.txt
refuses 1 "said.txt: this line declares nothing of the design: knot front/read" lint --root . --design said.txt main.ridgun
refuses 2 "give the file to build" build
refuses 2 "give the file to build" build -o x
refuses 2 "--lib and --so are two kinds of library" build --lib --so main.ridgun
refuses 2 "'-o' needs the name of the file to write" build main.ridgun -o
refuses 2 "'--target' needs the name of a target" build main.ridgun --target
# result: `values` writes a text as a literal the reader reads back: each escape, a brace doubled
lit='"a\\b \"c\" \n\t\r {{d}} \\n"'
printf 'fn :: mark => String\n      mark =  %s\n' "$lit" > vals.ridgun
timeout 120 "$ridgunc" values vals.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ "$(sed -n 's/^[0-9]*-[0-9]* mark = //p' out.txt)" = "$lit" ]; then ok "values writes a text by its escapes, as it was written"; else bad "values of a text with escapes: status $rc, $(cat out.txt)"; fi
# errors, targets: a file that cannot be written whole is said and gives status 1: a folder that is not
# there, and a device that takes no byte, as a full disk does
ln -sf /dev/full full
unwritten() { # unwritten <file> <what the system says of it> <words of the line>...
  file=$1; reason=$2; shift 2
  RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" "$@" > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 1 ] && grep -qF "Error: the file '$file' could not be written: $reason" out.txt; then ok "a file not written is said, with the reason: $*"; else bad "$*: status $rc, $(cat out.txt)"; fi
}
gone='No such file or directory (error 2)'; nospace='No space left on device (error 28)'
for target in x86_64-elf wasm32; do
  unwritten gone/x "$gone" build --target $target main.ridgun -o gone/x
  unwritten full "$nospace" build --target $target main.ridgun -o full
done
ln -sf /dev/full full.ridgunlib
unwritten full.ridgunlib "$nospace" build --lib main.ridgun -o full
unwritten full "$nospace" values vals.ridgun -o full
rm -f full full.ridgunlib
# errors: a file `format` cannot put another beside, for its folder takes none, stays as it was and the reason is said
if [ "$(id -u)" -ne 0 ]; then
  mkdir -p shut; printf 'fn :: main => ()\n  main = echo "x"\n' > shut/f.ridgun; cp shut/f.ridgun was.txt; chmod 555 shut
  timeout 120 "$ridgunc" format shut/f.ridgun > out.txt 2>&1; rc=$?; chmod 755 shut
  if [ "$rc" -eq 1 ] && grep -qF "could not be written: " out.txt && grep -qF "(error 13)" out.txt && cmp -s shut/f.ridgun was.txt; then ok "a file that cannot be replaced stays, and why is said"
  else bad "format in a folder that takes no file: status $rc, $(cat out.txt)"; fi
else echo "left  a folder that takes no file: this user writes everywhere"; fi
# result: a word given twice in the same sense is one word
rm -f lib.ridgunlib; timeout 120 "$ridgunc" build --lib --lib main.ridgun -o lib.ridgunlib --quiet > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ -s lib.ridgunlib ]; then ok "--lib twice is --lib"; else bad "--lib twice: status $rc, $(cat out.txt)"; fi

# errors: `check` stops on what stops the build (up to 1.0.80 it passed a processor operation
# with a parameter the build refuses, and an `idem ::` function the build refuses)
cat > badop.ridgun <<'EOF'
arch :: wide sum Tensor[Real * 2] Tensor[Real * 2] => Tensor[Real * 2]
        wide sum a b =  a_i + b_i

fn :: main => ()
      main =  echo "x"
EOF
timeout 120 "$ridgunc" check badop.ridgun > chk.txt 2>&1; rcc=$?
timeout 120 "$ridgunc" build badop.ridgun -o badop --quiet > bld.txt 2>&1; rcb=$?
if [ "$rcc" -eq 1 ] && [ "$rcb" -eq 1 ] && grep -q "processor operation 'wide sum': a parameter is a group" chk.txt && grep -q "processor operation 'wide sum': a parameter is a group" bld.txt && [ ! -e badop ]; then ok "check stops on a processor operation the build refuses, with the same message"; else bad "check and build of a wrong processor operation: status $rcc and $rcb, $(cat chk.txt)"; fi
# the same for an `idem ::` function: the build of an executable, the build of a shared
# object and `check` take these errors from one place (`program build errors`, 1.0.82)
cat > badidem.ridgun <<'EOF'
idem :: table (Agent Int Int) => [Int]
        table ag =  [1, 2]

fn :: main => ()
      main =  echo "x"
EOF
timeout 120 "$ridgunc" check badidem.ridgun > chk.txt 2>&1; rcc=$?
timeout 120 "$ridgunc" build badidem.ridgun -o badidem --quiet > bld.txt 2>&1; rcb=$?
timeout 120 "$ridgunc" build --so badidem.ridgun -o badidem.so --quiet > so.txt 2>&1; rcs=$?
if [ "$rcc" -eq 1 ] && [ "$rcb" -eq 1 ] && [ "$rcs" -ne 0 ] && grep -q "idem function 'table': a parameter of type" chk.txt && grep -q "idem function 'table': a parameter of type" bld.txt && grep -q "idem function 'table': a parameter of type" so.txt && [ ! -e badidem ] && [ ! -e badidem.so ]; then ok "check, build and build --so stop on an idem function with the same message"; else bad "idem error: check $rcc, build $rcb, build --so $rcs: $(cat chk.txt) / $(cat so.txt)"; fi
timeout 120 "$ridgunc" check main.ridgun > chk.txt 2>&1; rcc=$?
if [ "$rcc" -eq 0 ] && grep -q "0 error" chk.txt; then ok "check passes a program the build takes"; else bad "check of a right program: status $rcc, $(cat chk.txt)"; fi

# errors, result: `ridgunc steps` (FR-COMP-036 point 8, FR-COMP-047 point 14). A file that is not
# there is an error with status 1; a program in which no function calls itself says so with status
# 0; every function of the file that calls itself has a line, reached from `main` or not. (That the lines say what the build does: run-repeated-steps.sh.)
timeout 120 "$ridgunc" steps no_such_file.ridgun > st.txt 2>&1; rcs=$?
if [ "$rcs" -eq 1 ] && grep -q "\[ridgunc steps\] Error: empty or missing source file: no_such_file.ridgun" st.txt; then ok "steps says a missing file and gives status 1"; else bad "steps of a missing file: status $rcs, $(cat st.txt)"; fi
timeout 120 "$ridgunc" steps > st.txt 2>&1; rcs=$?
if [ "$rcs" -eq 1 ] && grep -q "no file given: ridgunc steps <file.ridgun>" st.txt; then ok "steps with no file says what it takes"; else bad "steps with no file: status $rcs, $(cat st.txt)"; fi
timeout 120 "$ridgunc" steps main.ridgun > st.txt 2>&1; rcs=$?
if [ "$rcs" -eq 0 ] && grep -q "no function calls itself" st.txt && grep -q "^copies made: [0-9]* for a function given, [0-9]* for the form of a region, [0-9]* for a kind, [0-9]* for a value lent; [0-9]* rounds, [0-9]* walks of a function, [0-9]* asked of the graph, at most [0-9]* on a cycle$" st.txt; then ok "steps says when no function of a program calls itself, and how many copies the build made"; else bad "steps of a program with no step: status $rcs, $(cat st.txt)"; fi
cat > stepfn.ridgun <<'EOF2'
fn :: twice Tensor[U32 * n] Tensor[U32 * n] Int => ()
      twice a b k =
        | k <= 0 => ()
        | otherwise =>
          a_i = a_i + b_i
          twice a b (k - 1)

fn :: grow_all twice Tensor[Real * n] Int => ()
      grow_all twice a k =
        | k <= 0 => ()
        | otherwise =>
          a_i = a_i * 0.5
          grow_all twice a (k - 1)

fn :: clocked Tensor[U32 * n] Int => Tensor[U32 * n]
      clocked a k =
        | k <= 0 => a
        | otherwise =>
          b = a_i + (sys time ns)
          clocked b (k - 1)

fn :: main => ()
      main =  echo "x"
EOF2
timeout 120 "$ridgunc" steps stepfn.ridgun > st.txt 2>&1; rcs=$?
# A round is taken when it pays nothing beyond its own work (docs/compiler/design/16, `round costs`):
# the clock read at each element is its own work, so `clocked` is taken (ASSUMPTIONS A178).
if [ "$rcs" -eq 0 ] && grep -q "^twice: taken$" st.txt && grep -q "^clocked: taken$" st.txt && grep -q "^grow_all twice: taken$" st.txt && [ "$(grep -vc "^copies made: " st.txt)" -eq 3 ]; then ok "steps has one line for each step, with its name as written: taken, or not taken and what to change"; else bad "steps of a program with two steps: status $rcs, $(cat st.txt)"; fi

# result: the version names the processor ridgunc runs on (it said x86_64 on every machine)
case $(uname -m) in aarch64|arm64) cpu=aarch64 ;; *) cpu=x86_64 ;; esac
timeout 120 "$ridgunc" version > out.txt 2>&1
if grep -q ", $cpu-" out.txt; then ok "the version names the processor of this machine ($cpu)"; else bad "the version does not name $cpu: $(cat out.txt)"; fi
# result, neighbours: the version ridgunc says is the version of the project (build.ridgun); up to
# 1.1.32 three steps were committed without raising it, and nothing said so.
want=$(sed -n 's/^ *project version = *"\(.*\)"$/\1/p' "$OLDPWD/build.ridgun" 2>/dev/null | head -1)
if [ -n "$want" ] && grep -q "^ridgunc $want " out.txt; then ok "the version is the one of build.ridgun ($want)"; else bad "the version is not the one of build.ridgun ('$want'): $(cat out.txt)"; fi

# result: the flags anywhere
for form in "build --timings main.ridgun -o t1" "build main.ridgun --timings -o t1" "build main.ridgun -o t1 --timings"; do
  rm -f t1
  timeout 300 "$ridgunc" $form > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 0 ] && [ -x t1 ] && grep -q "ridgunc timings" out.txt && [ "$(./t1)" = built ]; then ok "'$form' builds and prints the times"; else bad "'$form': status $rc, $(cat out.txt)"; fi
done

# result, context: the peak of the compiler alone. The kernel's peak of a run (`busybox time -v`,
# wait4) is that of the compiler and of the programs it starts; for the pure x86-64 encoder they are
# one process, so the two agree; with LLVM the compiler's is at most the run's. The kernel keeps
# the resident pages of a process in one counter for each processor and adds each into the total
# in batches of max(32, 2 x processors) pages, so its reading for `/proc/self/status` (VmHWM) and
# its reading for wait4 may be apart by that batch times the processors: the bound is computed from
# the machine (`getconf`), both ways for the encoder alone, one way with LLVM. Ten runs of one build
# on 16 processors were 128 to 512 KB apart, in steps of 32 pages (FINDINGS E479).
peak_line() { sed -n 's/^\[ridgunc timings\] peak resident memory: \([0-9]*\) KB$/\1/p' "$1" | tail -1; }
cpus=$(getconf _NPROCESSORS_ONLN); page_kb=$(( $(getconf PAGESIZE) / 1024 ))
batch=$(( 2 * cpus > 32 ? 2 * cpus : 32 ))
apart=$(( batch * cpus * page_kb ))
if command -v busybox > /dev/null 2>&1; then
  for t in x86_64-elf x86_64-linux; do
    busybox time -v env RIDGUN_NO_CACHE=1 timeout 300 "$ridgunc" build main.ridgun -o t4 --timings --target "$t" > out.txt 2> time.txt
    self=$(peak_line out.txt); tree=$(sed -n 's/.*Maximum resident set size (kbytes): *\([0-9]*\).*/\1/p' time.txt | tail -1)
    last=$(grep '^\[ridgunc timings\]' out.txt | tail -1)
    case $t in x86_64-elf) near=$(( self - tree <= apart && tree - self <= apart )) ;; *) near=$(( self - tree <= apart )) ;; esac
    if [ -n "$self" ] && [ "$self" -gt 0 ] && [ -n "$tree" ] && [ "$near" -eq 1 ] && [ "$last" = "[ridgunc timings] peak resident memory: $self KB" ]; then
      ok "--timings ends with the peak of the compiler alone ($t): $self KB, the run $tree KB"
    else
      bad "--timings, the peak of the compiler ($t): '$self' KB, the run '$tree' KB, last line '$last'"
    fi
  done
else
  bad "--timings, the peak of the compiler: busybox is not installed, nothing to compare with"
fi
timeout 300 "$ridgunc" build main.ridgun -o t4 > out.txt 2>&1
if [ -z "$(peak_line out.txt)" ]; then ok "without --timings no peak is printed"; else bad "a build without --timings printed the peak"; fi

# neighbours: the three flags together
rm -f t2
timeout 300 "$ridgunc" --strict build --quiet --timings main.ridgun -o t2 > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ -x t2 ] && grep -q "ridgunc timings" out.txt && ! grep -q "Native executable created" out.txt; then ok "--strict, --quiet and --timings together"; else bad "three flags: status $rc, $(cat out.txt)"; fi

# targets
for t in x86_64-linux x86_64-elf; do
  rm -f t3
  timeout 300 "$ridgunc" build main.ridgun -o t3 --target "$t" --quiet > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 0 ] && [ "$(./t3 2>&1)" = built ]; then ok "target $t builds and runs"; else bad "target $t: status $rc, $(cat out.txt)"; fi
done
rm -f t4.wasm
timeout 300 "$ridgunc" build main.ridgun -o t4.wasm --target wasm32 --quiet > out.txt 2>&1; rc=$?
if [ "$rc" -eq 0 ] && [ "$(head -c 4 t4.wasm | od -An -c | tr -d ' ')" = '\0asm' ]; then ok "target wasm32 gives a WebAssembly module"; else bad "target wasm32: status $rc, $(cat out.txt)"; fi

# errors, targets, context: a call the target lacks is said at its place (ADR-0035 rule 3,
# ASSUMPTIONS A148): a call of `net` in a lambda on wasm32 is held by the function the lambda is
# written in, and the build writes nothing; the check of a variant, in `check` and in
# `build --so`, is held by the variant at its clause. Up to 1.1.47 they had no place, and the first
# named `__rg_lambda_0`.
cat > netl.ridgun <<'EOF'
fn :: dial all [Int] => [Int]
      dial all ports =
        ports map (p => net connect "127.0.0.1" p 1000)

fn :: main => ()
      main =  echo (dial all [9])
EOF
rm -f netl.wasm
timeout 300 "$ridgunc" build netl.ridgun -o netl.wasm --target wasm32 --quiet > out.txt 2>&1; rc=$?
if [ "$rc" -ne 0 ] && [ ! -e netl.wasm ] && grep -q "type error at netl.ridgun:3:[0-9]* in function 'dial all': 'net connect' is not available for the target wasm32: WASI preview 1 has no sockets" out.txt; then ok "net in a lambda on wasm32 is said at the call, held by the function the lambda is written in"; else bad "net in a lambda on wasm32: status $rc, $(cat out.txt)"; fi
cat > by8.ridgun <<'EOF'
arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a             =  a_i + a_i
        twice a on x64 by 8 =  a_i shl 1

fn :: main => ()
      main =  echo (twice (Tensor[U32 * 4] with 21))
EOF
timeout 300 "$ridgunc" check by8.ridgun > out.txt 2>&1; rc=$?
if [ "$rc" -ne 0 ] && grep -q "type error at by8.ridgun:3:9 in variant 1 of the function 'twice': processor operation 'twice': a variant takes 1, 2 or 4 groups at once, not 8" out.txt; then ok "check says the check of a variant at its clause"; else bad "check of a variant: status $rc, $(cat out.txt)"; fi
rm -f by8.so
timeout 300 "$ridgunc" build by8.ridgun --so -o by8.so > out.txt 2>&1; rc=$?
if [ "$rc" -ne 0 ] && [ ! -e by8.so ] && grep -q "type error at by8.ridgun:3:9 in variant 1 of the function 'twice': processor operation 'twice': a variant takes 1, 2 or 4" out.txt; then ok "build --so says the check of a variant at its clause"; else bad "build --so of a variant: status $rc, $(cat out.txt)"; fi

# ── A program that did not change is not built again (Vonkeep, item 5) ──
# speed, result, context, errors. The cache of this test is a folder of its own.
XDG_CACHE_HOME=$tmp/cache; export XDG_CACHE_HOME
mkdir -p cachetest && cd cachetest || exit 1
cat > lib.ridgun <<'EOF'
fn :: answer Int => Int
      answer n =  n + 1
EOF
awk 'BEGIN { print "import lib"; print ""; for (i = 0; i < 400; i++) { print "fn :: step s" i " Int => Int"; print "      step s" i " x =  x + " i; print "" } print "fn :: main => ()"; print "      main =  echo (answer (step s399 1))" }' > prog.ridgun
ms() { s=$(date +%s%N); "$@" > out.txt 2>&1; rc=$?; echo $(( ($(date +%s%N) - s) / 1000000 )); return $rc; }
t1=$(ms timeout 300 "$ridgunc" build prog.ridgun -o p1 --quiet)
t2=$(ms timeout 300 "$ridgunc" build prog.ridgun -o p2 --quiet)
if [ -x p2 ] && cmp -s p1 p2 && [ "$(./p2)" = "401" ] && [ "$t2" -lt 400 ] && [ "$t2" -lt "$t1" ]; then ok "the second build of a program that did not change is a copy ($t1 ms, then $t2 ms)"; else bad "second build: $t1 ms then $t2 ms, or the copy differs"; fi
# context: a change in a module the program imports is a new build with the new answer
sed -i 's/n + 1/n + 2/' lib.ridgun
timeout 300 "$ridgunc" build prog.ridgun -o p3 --quiet > out.txt 2>&1
if [ "$(./p3)" = "402" ]; then ok "a change in an imported module builds the program again"; else bad "after the change of the module the program printed '$(./p3 2>&1)'"; fi
# context: --timings and RIDGUN_NO_CACHE are real builds
timeout 300 "$ridgunc" build prog.ridgun -o p4 --quiet --timings > out.txt 2>&1
if grep -q "timings\] stages 1 to 5:" out.txt; then ok "--timings is a real build"; else bad "--timings printed no phase: $(cat out.txt)"; fi
t5=$(RIDGUN_NO_CACHE=1 ms timeout 300 "$ridgunc" build prog.ridgun -o p5 --quiet)
if [ -x p5 ] && [ "$t5" -gt "$t2" ]; then ok "RIDGUN_NO_CACHE is a real build ($t5 ms)"; else bad "RIDGUN_NO_CACHE: $t5 ms"; fi
# errors: a build that fails leaves nothing in the cache; the corrected program builds
sed -i 's/n + 2/n + "x"/' lib.ridgun
timeout 300 "$ridgunc" build prog.ridgun -o p6 --quiet > out.txt 2>&1; rc1=$?
timeout 300 "$ridgunc" build prog.ridgun -o p6 --quiet > out.txt 2>&1; rc2=$?
sed -i 's/n + "x"/n + 3/' lib.ridgun
timeout 300 "$ridgunc" build prog.ridgun -o p7 --quiet > out.txt 2>&1
if [ "$rc1" -ne 0 ] && [ "$rc2" -ne 0 ] && [ ! -e p6 ] && [ "$(./p7)" = "403" ]; then ok "a build with an error is an error each time, and is not kept"; else bad "error build: status $rc1 and $rc2"; fi
# neighbours: another target of the same program is another build
timeout 300 "$ridgunc" build prog.ridgun -o p8.wasm --target wasm32 --quiet > out.txt 2>&1
if [ "$(head -c 4 p8.wasm | od -An -c | tr -d ' ')" = '\0asm' ]; then ok "another target of the same program is its own build"; else bad "the wasm32 build of the cached program is not a WebAssembly module"; fi

# errors, targets: the ARM64 back end reaches a slot as sp + 8 * slot, the 12-bit offset of ADD, so
# a function of more than 512 values stops the build and is named (ADR-0032 rule 7; FINDINGS A76;
# up to 1.1.30 it gave a library whose function read other slots); one of 300 builds. The library
# has no `main` with `echo`: the ARM64 runtime has no `echo` yet, and a library that exports one is
# refused (FINDINGS A98).
wide() { { echo "fn :: wide Int => Int"; echo "      wide x ="; i=1; while [ $i -le $1 ]; do echo "        v$i = x + $i"; i=$((i + 1)); done; printf "        v1"; i=2; while [ $i -le $1 ]; do printf " + v$i"; i=$((i + 1)); done; echo; } > wide.ridgun; }
# A target the table names and has not built yet on the line of stages (design 07; 08, open point
# 3: each is completed the one way, and none builds that may run wrong) is refused with "is not
# supported yet": its checks are not run, and say so.
unbuilt() { grep -q "the target '$1' is not supported yet" "$2"; }
wide 600
timeout 300 "$ridgunc" build --so wide.ridgun -o wide.dll --target arm64-windows > arm.txt 2>&1; rc=$?
if unbuilt arm64-windows arm.txt; then echo "not run: ARM64 slots (arm64-windows is not built yet)"; elif [ "$rc" -eq 1 ] && grep -q "the function 'wide' keeps 603 values; the ARM64 back end reaches 512" arm.txt && [ ! -e wide.dll ]; then ok "a function of too many values for ARM64 stops the build"; else bad "ARM64 slots: status $rc, $(cat arm.txt)"; fi
wide 300
timeout 300 "$ridgunc" build --so wide.ridgun -o wide.dll --target arm64-windows > arm.txt 2>&1; rc=$?
if unbuilt arm64-windows arm.txt; then echo "not run: ARM64 300 values (arm64-windows is not built yet)"; elif [ "$rc" -eq 0 ] && [ -s wide.dll ]; then ok "a function of 300 values builds for ARM64"; else bad "ARM64 300 values: status $rc, $(cat arm.txt)"; fi
# targets, result: `sys os` and `sys arch` say the target the program was built for, read from the
# one description of the targets (ADR-0032 rule 4; FINDINGS A77: up to 1.1.30 wasm32 answered
# Linux and X86_64); a constructor written in the program keeps its own value. The PE builds of
# the same program give a file. errors: a macOS build, executable or library, stops and names the
# SHA-256 of the pages it cannot write (ADR-0032 rule 7, backend-inventory row 27; up to 1.1.30 the
# signature held one digest of a fixed text in every page slot).
cat > os.ridgun <<'OS'
fn :: os name SysOs => String
      os name Linux   =  "linux"
      os name MacOS   =  "macos"
      os name Windows =  "windows"
      os name Wasi    =  "wasi"

fn :: main => ()
      main =
        echo (os name (sys os)) (sys arch)
        echo Linux X86_64
OS
for t in x86_64-linux x86_64-elf; do
  rm -f os.bin; timeout 300 "$ridgunc" build os.ridgun -o os.bin --target $t --quiet > out.txt 2>&1
  if [ "$(timeout 20 ./os.bin | tr '\n' ' ')" = "linux X86_64 Linux X86_64 " ]; then ok "sys os and sys arch on $t"; else bad "sys os on $t: $(cat out.txt)"; fi
done
if command -v wasm2c > /dev/null; then
  rm -f os.bin; timeout 600 sh "$repo/tests/wasm/build-case.sh" "$ridgunc" os.bin os.ridgun --quiet > out.txt 2>&1
  if [ "$(timeout 20 ./os.bin | tr '\n' ' ')" = "wasi Wasm32 Linux X86_64 " ]; then ok "sys os and sys arch on wasm32"; else bad "sys os on wasm32: $(tail -c 200 out.txt)"; fi
else echo "not run: sys os on wasm32 (no wasm2c)"; fi
rm -f os.bin; timeout 300 "$ridgunc" build os.ridgun -o os.bin --target x86_64-windows --quiet > out.txt 2>&1
if unbuilt x86_64-windows out.txt; then echo "not run: x86_64-windows (not built yet)"; elif [ -s os.bin ]; then ok "the x86_64-windows build gives a file"; else bad "x86_64-windows: $(cat out.txt)"; fi
# errors, targets: the ARM64 runtime has no `echo` and no texts yet (TASK-0096): a program that
# uses them stops the build, which names them (FINDINGS A98: up to 1.1.33 the build gave a file
# that ran and printed nothing); the library of integer functions above builds.
for t in arm64-windows arm64-linux; do
  rm -f os.bin; timeout 300 "$ridgunc" build os.ridgun -o os.bin --target $t > out.txt 2>&1; rc=$?
  if unbuilt $t out.txt; then echo "not run: $t (not built yet)"; elif [ "$rc" -eq 1 ] && grep -q "the ARM64 runtime does not have .*echo" out.txt && [ ! -e os.bin ]; then ok "a $t build of a program that prints stops and names echo"; else bad "$t: status $rc, $(cat out.txt)"; fi
done
for t in x86_64-macos arm64-macos; do
  rm -f os.bin; timeout 300 "$ridgunc" build os.ridgun -o os.bin --target $t > out.txt 2>&1; rc=$?
  if unbuilt $t out.txt; then echo "not run: $t (not built yet)"; elif [ "$rc" -eq 1 ] && grep -q "needs a code signature with the SHA-256 of each page" out.txt && [ ! -e os.bin ]; then ok "a $t build stops and names the page hashes"; else bad "$t: status $rc, $(cat out.txt)"; fi
  rm -f os.dylib; timeout 300 "$ridgunc" build --so os.ridgun -o os.dylib --target $t > out.txt 2>&1; rc=$?
  if unbuilt $t out.txt; then echo "not run: $t library (not built yet)"; elif [ "$rc" -eq 1 ] && grep -q "needs a code signature with the SHA-256 of each page" out.txt && [ ! -e os.dylib ]; then ok "a $t library stops and names the page hashes"; else bad "$t library: status $rc, $(cat out.txt)"; fi
done
# context: every row of the registry run by an entry of the runtime (`ByEntry`, builtins.ridgun)
# has its symbol defined by the runtime, and not only by a weak stand-in (ASSUMPTIONS A150): the
# symbol is `rg_` and the name of the row, a character that is no letter, digit or `_` written
# `x` and its two hex digits (`entry symbol`, back/runtime/entries.ridgun). So the table and the
# runtime's exports agree (ADR-0032 rule 1).
missing=""; n=0
for row in $(sed 's/Builtin "/\n&/g' "$repo/src/main/ridgun/lib/common/builtins.ridgun" | grep '^Builtin "[^"]*".* ByEntry' | sed 's/^Builtin "\([^"]*\)".*/\1/'); do
  n=$((n + 1))
  sym=$(printf '%s\n' "$row" | awk 'BEGIN { for (k = 0; k < 256; k++) ord[sprintf("%c", k)] = k } { s = "rg_"; for (i = 1; i <= length($0); i++) { c = substr($0, i, 1); if (c ~ /[A-Za-z0-9_]/) s = s c; else s = s sprintf("x%02x", ord[c]) } print s }')
  grep -rhE "^define [^@]*@$sym\(" "$repo/src/main/runtime" --include=*.ll 2> /dev/null | grep -qv ' weak ' || missing="$missing $sym"
done
if [ -z "$missing" ] && [ "$n" -gt 0 ]; then ok "the $n rows of the registry run by an entry are defined by the runtime"; else bad "rows of the registry the runtime does not define:$missing ($n rows)"; fi
# errors: an entry the table says keeps the registers of who calls it (` keeps` in the dump of the entries) is defined
# `preserve_mostcc` by the runtime, and no other entry is: two rules for one call have no meaning in LLVM.
printf 'fn :: main => ()\n      main =  echo 1\n' > keeps.ridgun
"$ridgunc" dump --stage entries keeps.ridgun 2> /dev/null | awk '$NF == "keeps" { print $2 }' | sort -u > said.txt
grep -rhoE "^define preserve_mostcc [^@]*@rg_[A-Za-z0-9_]+" "$repo/src/main/runtime" --include=*.ll | sed 's/.*@//' | sort -u > defined.txt
other=$(comm -3 said.txt defined.txt | tr -d '\t' | tr '\n' ' ')
if [ -s said.txt ] && [ -z "$other" ]; then ok "the $(wc -l < said.txt) entries that keep the registers are defined so, and no other"; else bad "the table and the runtime do not agree on which entries keep the registers: $other"; fi
# result, memory: what the runtime does with the holder of each operand of an entry is what the row of the entry says
# (` takes J`, ` stores J`, ` shares J`, ` number J`), read from the bodies of the runtime (takes.py). The code of a program gives or keeps the
# holder by the row, so an entry that differs leaves a value nobody lets go, or lets go of one still read.
"$ridgunc" dump --stage entries keeps.ridgun > table.txt 2> /dev/null
if python3 -I "$repo/tests/runtime/takes.py" table.txt "$repo/src/main/runtime" > takes.txt 2>&1; then ok "the holders the runtime takes are those the table says: $(tail -n 1 takes.txt)"; else bad "the table and the runtime do not agree on who holds an operand: $(cat takes.txt | tr '\n' ';')"; fi
# errors: and it is noticed when a row says nothing of a holder the runtime keeps: of the value a region is written with, which the runtime hands on
# through a function that gives it back, the row left without its word
sed 's/^\([0-9]* rg_region_write .*\) shares 2/\1/' table.txt > silent.txt
if cmp -s table.txt silent.txt; then bad "the row of the write of a region does not say that it shares its value"
elif python3 -I "$repo/tests/runtime/takes.py" silent.txt "$repo/src/main/runtime" > silent.out 2>&1; then bad "a holder the runtime keeps and its row does not say is not noticed"
elif [ "$(grep -c ' shares ' silent.out)" -eq 1 ] && grep -qx 'rg_region_write: the runtime shares \[2\], the row \[\]' silent.out; then ok "a holder the runtime keeps and its row does not say is noticed"
else bad "of a row left without its word: $(cat silent.out)"; fi
# errors: an entry that takes an operand and keeps it in memory of its own, which no value shows, is refused, and one that says it stores it is not
rm -rf hidden; mkdir hidden; cp -r "$repo/src/main/runtime/core" "$repo/src/main/runtime/pal" hidden/
printf '\n@rg_kept_here = internal global i64 0\ndefine i64 @rg_hides(i64 %%v) {\n  %%at = ptrtoint ptr @rg_kept_here to i64\n  call void @rg_st(i64 %%at, i64 %%v)\n  ret i64 0\n}\n' >> hidden/core/value.ll
{ cat table.txt; echo "9999 rg_hides 1 takes 0 gives"; } > takes-it.txt; { cat table.txt; echo "9999 rg_hides 1 stores 0 gives"; } > stores-it.txt
if python3 -I "$repo/tests/runtime/takes.py" takes-it.txt hidden > hidden.out 2>&1; then bad "an operand taken and kept out of sight is not noticed"
elif [ "$(wc -l < hidden.out)" -eq 2 ] && grep -qx 'rg_hides: operand 0 is taken and kept where no value of the program shows it: the row is to store it' hidden.out; then ok "an operand taken and kept out of sight is noticed"
else bad "of an operand taken and kept out of sight: $(cat hidden.out)"; fi
if python3 -I "$repo/tests/runtime/takes.py" stores-it.txt hidden > hidden.out 2>&1; then ok "and one stored there is as its row says"; else bad "of an operand stored out of sight: $(cat hidden.out)"; fi
# errors: an operand is seen through the memory it is put in and read from again; and one handed to a function with no body, or to code reached by an
# address, is said as not known, and never read as one the runtime leaves alone. Each is written in a copy of the runtime, in the sum of a tensor
for lost in "cell|the runtime shares [0], the row []" "unread|operand 0 goes to @rg_unread, which has no body here: nothing is known of its holders" "address|operand 0 goes to %code, which has no body here: nothing is known of its holders"; do
  rm -rf unseen; mkdir unseen; cp -r "$repo/src/main/runtime/core" "$repo/src/main/runtime/pal" unseen/
  case "${lost%%|*}" in
    cell) lines='  %cell = alloca i64, align 8\n  store i64 %t, ptr %cell, align 8\n  %again = load i64, ptr %cell, align 8\n  %more = call i64 @rg_clone(i64 %again)' ;;
    unread) lines='  %more = call i64 @rg_unread(i64 %t)' ;;
    address) lines='  %code = inttoptr i64 %t to ptr\n  %more = call i64 %code(i64 %t)' ;;
  esac
  sed "/^define i64 @rg_tensor_sum(i64 %t) {/a\\
$lines" "$repo/src/main/runtime/core/entries.ll" > unseen/core/entries.ll
  python3 -I "$repo/tests/runtime/takes.py" table.txt unseen > unseen.out 2>&1
  if [ "$(sed '$d' unseen.out)" = "rg_tensor_sum: ${lost#*|}" ]; then ok "an operand that goes on by its ${lost%%|*} is not taken for one left alone"
  else bad "an operand that goes on by its ${lost%%|*}: $(cat unseen.out)"; fi
done
# result, neighbours: `ridgunc modules` gives the sources of a folder at any depth, in the order of their paths; a
# folder whose name starts with a point holds none; a link to a file or to a folder is followed, and one to a folder
# the walk is inside of is not, or it would not end (FR-TOOL-008 AC-1)
mkdir -p proj/a/b/c proj/.stable proj/empty away
for f in proj/z.ridgun proj/a/m.rg proj/a/b/c/deep.ridgun proj/.stable/kept.ridgun away/far.ridgun; do printf 'fn :: one => Int\n      one =  1\n' > $f; done
echo text > proj/a/notes.txt; echo no > proj/a/ridgun
ln -s ../../../away proj/a/b/far; ln -s ../.. proj/a/b/up; ln -s z.ridgun proj/linked.ridgun; ln -s nowhere proj/a/gone.ridgun
timeout 60 "$ridgunc" modules proj > got.txt 2>&1; rc=$?
printf 'a/b/c/deep.ridgun\na/b/far/far.ridgun\na/m.rg\nlinked.ridgun\nz.ridgun\n' > want.txt
if [ "$rc" -eq 0 ] && cmp -s got.txt want.txt; then ok "modules gives the sources of a folder at any depth, each once"; else bad "modules: status $rc, $(diff want.txt got.txt)"; fi
(cd proj/a && timeout 60 "$ridgunc" modules .. ) > got2.txt 2>&1
if cmp -s got2.txt want.txt; then ok "modules of a folder asked from inside it are the same"; else bad "modules from inside: $(diff want.txt got2.txt)"; fi
timeout 60 "$ridgunc" modules -o list.txt proj > out.txt 2>&1; rc=$?
timeout 60 "$ridgunc" modules proj -o list2.txt >> out.txt 2>&1; rc2=$?
if [ "$rc$rc2" = 00 ] && cmp -s list.txt want.txt && cmp -s list2.txt want.txt && [ ! -s out.txt ]; then ok "modules writes its lines to the file after -o only, wherever it stands"; else bad "modules -o: status $rc and $rc2, $(cat out.txt)"; fi
# errors: a folder that is not there, a file in its place, and none given
for w in nofolder main.ridgun ""; do
  timeout 60 "$ridgunc" modules $w > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 1 ] && grep -q '^\[ridgunc modules\] Error: no folder' out.txt; then ok "modules '$w' is refused"; else bad "modules '$w': status $rc, $(cat out.txt)"; fi
done

# result: `ridgunc format` writes a file in the layout of the printer and says what it did to each, in the order they
# were given; a file that does not read is left as it was, the others are written, and the status is 1 (AC-3, AC-5)
printf 'fn :: one => Int\n      one   =   1\n' > f1.ridgun
printf 'fn :: one Int\n  | (\n' > f2.ridgun; cp f2.ridgun f2.want
timeout 60 "$ridgunc" format f1.ridgun > out.txt 2>&1; rc=$?
timeout 60 "$ridgunc" format f1.ridgun >> out.txt 2>&1; rc2=$?
if [ "$rc$rc2" = 00 ] && [ "$(cat out.txt)" = "$(printf 'formatted f1.ridgun\nunchanged f1.ridgun')" ] && grep -q '^      one =  1$' f1.ridgun; then ok "format writes a file once, and says so"; else bad "format: status $rc and $rc2, $(cat out.txt)"; fi
printf 'fn :: one => Int\n      one   =   1\n' > f1.ridgun
timeout 60 "$ridgunc" format f2.ridgun f1.ridgun nofile.ridgun -o done.txt > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && cmp -s f2.ridgun f2.want && [ "$(cat done.txt)" = "$(printf 'unread f2.ridgun\nformatted f1.ridgun\nunread nofile.ridgun')" ] && grep -q 'f2.ridgun:' out.txt && grep -q "no file 'nofile.ridgun'" out.txt; then ok "format leaves a file that does not read, writes the others and ends with status 1"; else bad "format of a file that does not read: status $rc, $(cat out.txt), $(cat done.txt)"; fi
timeout 60 "$ridgunc" format > out.txt 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q '^\[ridgunc format\] Error: no file given' out.txt; then ok "format of nothing is refused"; else bad "format of nothing: status $rc, $(cat out.txt)"; fi

# result: `ridgunc operations` names an operation whose signature is on two lines, none that only a comment writes, and one called by the
# word of its module,
# each with its place, whatever half is asked (AC-2)
cat > ops.ridgun <<'EOF'
module :: ops
-- arch :: gone Tensor[U32 * 4] => Tensor[U32 * 4]
arch :: laid twice Tensor[U32 *
                          4] => Tensor[U32 * 4]
        laid twice a        =  a_i + a_i
        laid twice a on x64 =  a_i shl 1

fn :: plain Int => Int
      plain n =  n + 1
EOF
printf 'import ops\n\nfn :: main => ()\n      main =\n        t = Tensor[U32 * 4] with 21\n        echo (ops.laid twice t) (ops.plain 1)\n' > uses.ridgun
timeout 60 "$ridgunc" operations ops.ridgun uses.ridgun > both.txt 2>&1; rc=$?
timeout 60 "$ridgunc" operations --declared ops.ridgun uses.ridgun > decl.txt 2>&1
timeout 60 "$ridgunc" operations --called ops.ridgun uses.ridgun > call.txt 2>&1
if [ "$rc" -eq 0 ] && [ "$(cut -f1,2 both.txt)" = "$(printf 'declared\tlaid twice\ncalled\tlaid twice')" ] && cut -f3 both.txt | grep -q 'ops.ridgun:3:'; then ok "operations gives those the files declare and those they call, with their places"; else bad "operations: status $rc, $(cat both.txt)"; fi
if [ "$(cat decl.txt call.txt)" = "$(cat both.txt)" ] && [ "$(wc -l < decl.txt)" -eq 1 ]; then ok "each half of operations is the lines of the whole"; else bad "the halves of operations: $(cat decl.txt) and $(cat call.txt)"; fi
for w in --declared --called ""; do
  timeout 60 "$ridgunc" operations $w f2.ridgun -o ops.txt > out.txt 2>&1; rc=$?
  if [ "$rc" -eq 1 ] && [ ! -e ops.txt ] && grep -q 'f2.ridgun:' out.txt; then ok "operations $w of a file that does not read says its errors and writes no file"; else bad "operations $w of a file that does not read: status $rc, $(cat out.txt)"; fi
done
cd ..

cd /
[ "$failed" -eq 0 ] && echo "the command line holds"
exit "$failed"
