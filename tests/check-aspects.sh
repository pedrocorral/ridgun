#!/bin/sh
# A change to the compiler needs tests on several different aspects, in number proportional
# to its size (rule of the owner, 2026-11-22). This check counts both and fails when the
# tests are too few. It is a step of the `compiler` policy of aix: `aix check` runs it and
# `aix task done` does not close a task while it fails.
#   sh tests/check-aspects.sh            the work not yet in a commit, against HEAD
#   sh tests/check-aspects.sh <commit>   everything since that commit, with the work not yet in one
#
# The size: lines added and removed in the sources of the compiler, of `stable` and of the
# runtime (files generated from the runtime are not counted).
# The aspects: each test file that the change adds or edits says which aspects it measures
# in a header line, `-- aspect: context, speed` in a case or a unit test, `# aspect: context`
# in a script. The seven aspects:
#   result      it gives what it must
#   errors      a wrong use stops the build with its message
#   context     the same from a library in .stable/deps, in a program with agents, in strict mode
#   targets     LLVM, pure x86-64, WebAssembly, the portable path
#   speed       a bound of time, measured where a project runs it
#   memory      no growth, no leak, a large input
#   neighbours  together with the features next to it
# How many are asked:   1 to 20 lines: 2      21 to 200 lines: 4      over 200 lines: all 7
# A change of tests or documents only (0 lines) passes.
set -u
cd "$(dirname "$0")/.." || exit 2
base=${1:-HEAD}
known="result errors context targets speed memory neighbours"

is_source() {
  case $1 in
    src/main/ridgun/lib/x86rt.ridgun|src/main/ridgun/lib/x86flat.ridgun|src/main/ridgun/lib/wasmrt.ridgun|src/main/ridgun/lib/llvminl.ridgun) return 1 ;;
    src/main/ridgun/*.ridgun|src/main/runtime/*.ll|src/main/runtime/*.sh) return 0 ;;
  esac
  return 1
}
is_test() {
  case $1 in
    tests/cases/*.ridgun|tests/runtime/*.sh|src/test/ridgun/*.ridgun) return 0 ;;
  esac
  return 1
}

lines=0
tmp=$(mktemp) || exit 2
trap 'rm -f "$tmp" "$tmp.files"' EXIT
git diff --numstat "$base" -- src/main > "$tmp" 2> /dev/null || { echo "FAIL  aspects: '$base' is not a commit"; exit 2; }
while read -r add del path; do
  [ "$add" = "-" ] && continue
  if is_source "$path"; then lines=$((lines + add + del)); fi
done < "$tmp"

{ git diff --name-only --diff-filter=AMR "$base" -- tests src/test; git ls-files --others --exclude-standard -- tests src/test; } | sort -u > "$tmp.files"
found=""
unmarked=""
ntests=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  is_test "$f" || continue
  ntests=$((ntests + 1))
  marks=$(sed -n 's/^\(--\|#\) aspect: *//p' "$f" | tr ',' ' ')
  if [ -z "$marks" ]; then unmarked="$unmarked $f"; continue; fi
  for m in $marks; do
    case " $known " in
      *" $m "*) case " $found " in *" $m "*) ;; *) found="$found $m" ;; esac ;;
      *) echo "FAIL  aspects: $f names the aspect '$m'; the aspects are: $known"; exit 1 ;;
    esac
  done
done < "$tmp.files"
count=$(echo $found | wc -w)

if [ "$lines" -eq 0 ]; then need=0
elif [ "$lines" -le 20 ]; then need=2
elif [ "$lines" -le 200 ]; then need=4
else need=7
fi

echo "aspects: $lines lines of the compiler changed since $base; $ntests test files added or edited; aspects measured ($count):${found:- none}; asked: $need"
[ -n "$unmarked" ] && echo "  test files without an aspect line:$unmarked"
if [ "$count" -ge "$need" ]; then
  echo "ok    aspects"
  exit 0
fi
missing=""
for k in $known; do case " $found " in *" $k "*) ;; *) missing="$missing $k" ;; esac; done
echo "FAIL  aspects: a change of $lines lines asks for tests on $need different aspects and has $count. Not measured:$missing"
exit 1
