#!/bin/sh
# @seconds 2400
# @tests TS-COMP-083
# aspect: neighbours, errors, result
# What the compiler reads in each program is what the version before read. The text of stage 6s (names, types and what stands in each hole, before anything is made
# faster) of every acceptance case, of every unit file, of the compiler and of `stable`, by this compiler and by the one before it, is the same to the byte, or a line of
# tests/installed/<version>.texts says why it is not:
#   <path from the root> <row of docs/compiler/FINDINGS.md>: <why>
# Why: the suite asks each program for its output, and a valid program that no case holds is asked by nobody. On 2026-12-28 this comparison found valid programs refused
# that no group had. So three things are told apart. A program the one before took and this one refuses fails, and so does one both take with another text, and one both
# refuse in other words, unless a line says why. A program the one before refuses and this one takes needs no line: its own case says what it must do. A line whose
# program reads the same as before fails too, for a cause that has no effect is no cause.
# Run from the repository root:
#   sh tests/runtime/run-stage-texts.sh [FILE...]
#   RIDGUNC=/path/to/ridgunc  BEFORE=/path/to/the/one/before  TEXTS=/a/file/of/lines
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/stage-texts.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
# The compiler before this one: the one given, or the last that git holds and is another.
before=${BEFORE:-}
if [ -z "$before" ]; then
  for c in $(git log -5 --format=%h -- bin/ridgunc 2> /dev/null); do
    git cat-file blob "$c:bin/ridgunc" > "$tmp/before" 2> /dev/null || continue
    if ! cmp -s "$tmp/before" "$ridgunc"; then chmod +x "$tmp/before"; before=$tmp/before; break; fi
  done
fi
[ -n "$before" ] && [ -x "$before" ] || { echo "FAIL  stage texts: there is no compiler before this one to compare with"; exit 1; }
version=$("$ridgunc" --version | grep -oE '[0-9]+(\.[0-9]+)+' | head -n 1)
said=${TEXTS:-tests/installed/$version.texts}
: > "$tmp/said"; [ ! -f "$said" ] || grep -v '^#' "$said" | grep -v '^ *$' > "$tmp/said"
grep -vE '^[^ ].*\.ridgun E[0-9]+: *[^ ]' "$tmp/said" > "$tmp/bare"
failed=0; same=0; taken=0; why=0
bad() { echo "FAIL  stage texts: $1"; failed=$((failed + 1)); }
while IFS= read -r line; do bad "a line of $said names no program, no row or no reason: $line"; done < "$tmp/bare"
while IFS= read -r line; do
  row=$(printf '%s\n' "$line" | sed -nE 's/^.*\.ridgun (E[0-9]+): .*/\1/p')
  [ -z "$row" ] || grep -q "^| $row |" docs/compiler/FINDINGS.md || bad "$said names $row, which is no row of FINDINGS"
done < "$tmp/said"
# The answers themselves first, by two compilers that are no compilers: each prints a file beside the program, `<program>.before` or `<program>.now`, and ends with
# the status on its first line. With no program given the whole is asked, and these before it.
if [ $# -eq 0 ]; then
  mkdir "$tmp/tried"; t=$tmp/tried
  for w in before now; do printf '#!/bin/sh\n[ "$1" != --version ] || { echo 0.0; exit 0; }\nfor f; do :; done\nsed 1d "$f.%s"\nexit "$(head -n 1 "$f.%s")"\n' "$w" "$w" > "$t/$w"; chmod +x "$t/$w"; done
  # answer STATUS WHAT TEXT BEFORE NOW LINE: the whole answer for one program that the two read so, with that line in the file of reasons
  answer() {
    : > "$t/p.ridgun"; printf "$4" > "$t/p.ridgun.before"; printf "$5" > "$t/p.ridgun.now"; printf '%s\n' "$6" > "$t/lines"
    out=$(RIDGUNC=$t/now BEFORE=$t/before TEXTS=$t/lines sh "$0" "$t/p.ridgun" 2>&1); r=$?
    if [ "$r" -eq "$1" ] && printf '%s\n' "$out" | grep -qF -- "$3"; then echo "ok    stage texts: $2"; else bad "$2: status $r, not $1, or no '$3' in: $out"; fi
  }
  answer 0 "the same text holds" "1 the same" '0\na' '0\na' ''
  answer 1 "another text with no reason fails" "no line of" '0\na' '0\nb' ''
  answer 0 "another text with its reason holds" "1 with a reason" '0\na' '0\nb' "$t/p.ridgun E1: a rule changed"
  answer 1 "a program taken before and refused now fails" "was taken and is refused" '0\na' '1\nno' ''
  answer 0 "one refused before and taken now holds" "1 taken now" '1\nno' '0\na' ''
  answer 1 "one refused in other words fails" "no line of" '1\nno' '1\nnot so' ''
  answer 1 "one this compiler dies on fails, whatever is said of it" "ended with 70" '0\na' '70\na' "$t/p.ridgun E1: a rule changed"
  answer 1 "a reason for a text that did not change fails" "reads as it did before" '0\na' '0\na' "$t/p.ridgun E1: a rule changed"
  answer 1 "a reason with no row fails" "names no program, no row or no reason" '0\na' '0\nb' "$t/p.ridgun a rule changed"
  answer 1 "a reason of a row that is not there fails" "which is no row of FINDINGS" '0\na' '0\nb' "$t/p.ridgun E999999: a rule changed"
fi
if [ $# -eq 0 ]; then { find tests/cases src/test/ridgun -name '*.ridgun' | LC_ALL=C sort; echo src/main/ridgun/ridgunc/main.ridgun; echo src/main/ridgun/stable/main.ridgun; } > "$tmp/files"; else printf '%s\n' "$@" > "$tmp/files"; fi
# read COMPILER FILE OUT: the text of the program, or what is said of it, in OUT; its status is 0 when the program is taken
text() { RIDGUN_NO_CACHE=1 timeout 300 "$1" dump --stage 6s "$2" > "$3" 2>&1; }
# the reason a line gives for a program, or nothing
reason() { awk -v p="$1 E" 'index($0, p) == 1 { print substr($0, length(p)); exit }' "$tmp/said"; }
while IFS= read -r f; do
  text "$before" "$f" "$tmp/a"; a=$?
  text "$ridgunc" "$f" "$tmp/b"; b=$?
  because=$(reason "$f")
  if [ "$b" -gt 1 ]; then bad "$f: this compiler ended with $b on it: $(cat "$tmp/b")"; continue; fi
  if [ "$a" -eq "$b" ] && cmp -s "$tmp/a" "$tmp/b"; then
    same=$((same + 1)); [ -z "$because" ] || bad "$f reads as it did before, and $said gives a reason for another text: $because"
  elif [ "$a" -ne 0 ] && [ "$b" -eq 0 ]; then taken=$((taken + 1)); echo "taken now, refused before: $f"
  elif [ -n "$because" ]; then why=$((why + 1)); echo "ok    another text, $because: $f"
  elif [ "$a" -eq 0 ] && [ "$b" -ne 0 ]; then bad "$f was taken and is refused: $(cat "$tmp/b")"
  else
    bad "$f gives another text, and no line of $said says why; the lines that differ:"
    diff "$tmp/a" "$tmp/b"
  fi
done < "$tmp/files"
n=$(wc -l < "$tmp/files")
echo "$n programs read by the compiler before and by this one: $same the same, $taken taken now, $why with a reason, $failed failures"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
[ "$n" -gt 0 ] && [ "$failed" -eq 0 ]
