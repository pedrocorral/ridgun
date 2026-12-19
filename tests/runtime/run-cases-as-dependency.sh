#!/bin/sh
# @tests TS-COMP-006
# aspect: context, errors
# Every acceptance case, taken the way a project takes a library: everything but `main` goes
# into a bundle in .stable/deps (`module :: caselib`), and `main` imports it. The program must
# print what the case promises, as it does when all is in one file.
# Why: a feature tested only in the file of the program says nothing about the same feature
# in a library. The functions of a bundle go through a pruning and a module check that the
# functions of the program do not (1.0.47 to 1.0.58: `arch ::` and `idem ::` of a bundle lost
# their variants, and no test saw it).
# Run from the repository root:
#   sh tests/runtime/run-cases-as-dependency.sh              every group
#   sh tests/runtime/run-cases-as-dependency.sh tensors      some groups
#   RIDGUNC=/path/to/ridgunc  LOGS=/some/dir
# A case is taken when it promises an output and has no import, no module of its own, no
# promised exit status and no libraries. A case whose only function is `main` is left out.
# Every process has a bound of memory and of time. The work folder is in the cache folder of
# the user and is removed at the end; the log of each failure stays in LOGS, with the status of the
# program and all it wrote, output and errors: a case passes when it prints what it promises and
# ends with status 0 (a log with the output alone said nothing of a program stopped by the time
# bound or by a signal, FINDINGS E481).
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
logs=${LOGS:-$base/cases-as-dependency-logs}
mkdir -p "$base" "$logs" || exit 1
tmp=$(mktemp -d "$base/asdep.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
root=$PWD
if [ $# -eq 0 ]; then set -- $(ls tests/cases); fi
passed=0; failed=0; skipped=0
for g in "$@"; do
  for src in "$root"/tests/cases/"$g"/*.ridgun; do
    [ -f "$src" ] || continue
    name=$g/$(basename "$src" .ridgun)
    if ! grep -q '^-- expect-output:' "$src" || grep -q '^-- expect-build-error\|^-- expect-exit\|^-- uses-libs\|^-- kind\|^import \|^module ::\|^export ' "$src"; then
      skipped=$((skipped + 1)); continue
    fi
    # `-- targets: …` (tests/run.ridgun, `named target`): a case runs only on the targets it names;
    # built here by LLVM when it names `llvm` or names none, else by the encoder when it names
    # x86_64-elf, else left out (wasm32 alone is run by tests/run.ridgun --wasm)
    targets=$(sed -n '/^[^-]/q; s/^-- targets: *//p' "$src")
    tflag=
    case " $targets " in
      "  "|*" llvm "*) ;;
      *" x86_64-elf "*) tflag="--target x86_64-elf" ;;
      *) skipped=$((skipped + 1)); continue ;;
    esac
    w=$tmp/case; rm -rf "$w"; mkdir -p "$w/.stable/deps" "$w/target"
    # the lines of `main` (from `fn :: main` to the next line that starts in column 1) and the rest
    awk -v lib="$w/lib.txt" -v main="$w/main.txt" '
      /^fn :: main( |$)/ { inmain = 1; print > main; next }
      inmain && /^[^ \t]/ { inmain = 0 }
      inmain { print > main; next }
      { print > lib }' "$src"
    if [ ! -s "$w/main.txt" ] || ! grep -q '^\(fn\|op\|type\|idem\|arch\) ' "$w/lib.txt" 2> /dev/null; then
      skipped=$((skipped + 1)); continue
    fi
    # a mut field is written only by the functions of its module (FR-COMP-037): a `main` that
    # writes one (`s.f = e`) is refused once the type is in another module, as it must be
    if grep -q '^[[:space:]]*[a-z_0-9]*\.[a-z_0-9]* = ' "$w/main.txt"; then
      skipped=$((skipped + 1)); continue
    fi
    { echo "module :: caselib"; echo; grep -v '^-- ' "$w/lib.txt"; } > "$w/.stable/deps/caselib.ridgunlib"
    { echo "import caselib"; echo; cat "$w/main.txt"; } > "$w/main.ridgun"
    sed -n '/^-- expect-output:/,/^$/p' "$src" | sed -e '1d' -e '/^$/d' -e '/^-- [a-z-]*:/,$d' -e 's/^--   //' -e 's/^--$//' > "$w/want"
    log=$logs/$(echo "$name" | tr '/' '_').log
    if ! (cd "$w" && timeout 120 "$ridgunc" build main.ridgun -o prog $tflag --quiet > build.log 2>&1); then
      failed=$((failed + 1))
      echo "FAIL  $name: does not build as a dependency"
      head -c 600 "$w/build.log"; echo
      cp "$w/build.log" "$log"
      continue
    fi
    (cd "$w" && timeout 30 ./prog > got 2>&1); st=$?
    if cmp -s "$w/want" "$w/got" && [ "$st" -eq 0 ]; then
      passed=$((passed + 1))
    else
      failed=$((failed + 1))
      echo "FAIL  $name: prints another text as a dependency, or ends with status $st (124: the 30 s ran out; over 128: a signal)"
      diff "$w/want" "$w/got" | head -8
      { echo "--- status"; echo "$st"; echo "--- want"; cat "$w/want"; echo "--- got (output and errors)"; cat "$w/got"; } > "$log"
    fi
  done
done
echo "$passed cases hold as a dependency, $failed fail, $skipped left out (logs: $logs)"
[ "$failed" -eq 0 ]
