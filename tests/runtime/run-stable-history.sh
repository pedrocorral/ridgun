#!/bin/sh
# @tests TS-TOOL-006
# aspect: result, errors, context, targets, speed, memory, neighbours
# The prompt of `stable` on a terminal (FR-TOOL-006): the arrows walk the history and move the
# cursor, Backspace, Delete, Home, End, Ctrl-A, Ctrl-E and Ctrl-D edit the line, and the state of
# the terminal is the same after the session, after Ctrl-C and inside a command.
# A terminal is made with `script` (util-linux); the keys are written into it with short pauses.
# Each line is checked through the message of an unknown command, `Unknown command: '<line>'`,
# which shows the exact line stable read.
#   result      editing keys and the walk up and down the history give the expected lines
#   errors      Ctrl-C ends with 130; sequences stable does not know (F5, Ctrl-Right) and Tab are ignored
#   context     input from a pipe and output to a file read the line as before, byte by byte
#   targets     stable built from the sources on LLVM (x86_64-linux) and on the pure encoder (x86_64-elf)
#   speed       a pasted line of 1000 characters is read in less than 10 s
#   memory      after 520 lines the history keeps the last 500
#   neighbours  a task of build.ridgun sees the terminal as it was; the history goes on after it
# Run from the repository root:  sh tests/runtime/run-stable-history.sh
#   STABLE=/path/to/stable  RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
root=$PWD
stable=${STABLE:-$PWD/bin/stable}
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $stable in /*) ;; *) stable=$PWD/$stable ;; esac
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
# A group that cannot run is "not run", never a pass: status 77, and its last line says why and how many
# checks nobody made.
if [ ! -x "$stable" ]; then echo "not run: there is no stable to ask, $(grep -c 'then ok "' "$0") checks"; exit 77; fi
command -v script > /dev/null 2>&1 || { echo "FAIL  history: 'script' (util-linux) is needed to make a terminal"; exit 1; }
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/history.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
failed=0
ok() { echo "ok    history: $1"; }
bad() { echo "FAIL  history: $1"; failed=1; }
E=$(printf '\033')
UP="$E[A"; DOWN="$E[B"; RIGHT="$E[C"; LEFT="$E[D"; HOME="$E[H"; END="$E[F"; DEL="$E[3~"

# pty <binary> <name>: runs <binary> on a terminal with standard input as the keys; writes
# <name>.out (what the terminal showed), <name>.status, <name>.before and <name>.after (stty -g).
pty() {
  timeout 60 script -qfec "sh -c 'stty -g > $2.before; $1; echo \$? > $2.status; stty -g > $2.after'" /dev/null > "$2.out" 2>&1
}
# The keys of one line, then a pause for the command to run.
keys() { printf '%s' "$1"; sleep 0.3; }
unknown() { grep -c "Unknown command: '$2'" "$1.out"; }
restored() { [ -s "$1.before" ] && cmp -s "$1.before" "$1.after"; }

CR=$(printf '\r')
# result: one session of edits and history; also the session of `targets`
edits() {
  sleep 0.5
  keys "abd${LEFT}c${RIGHT}e$CR"                       # abcde
  keys "xyzz$(printf '\177')${HOME}w${END}!$CR"            # wxyz!
  keys "pqrs$(printf '\010')${HOME}${DEL}$(printf '\004')$CR" # r
  keys "mn$(printf '\001')k$(printf '\005')o$CR"          # kmno
  keys "zzz${UP}${UP}${UP}${UP}${UP}${UP}${DOWN}${DOWN}${DOWN}${DOWN}${DOWN}1$CR" # up to abcde and past it, back down to zzz: zzz1
  keys "${UP}${UP}${UP}$CR"                             # [zzz1 kmno r]: r
  keys "ñé$(printf '\177')a${LEFT}${LEFT}x$CR"           # xña
  keys "exit$CR"
  sleep 0.3
}
check_edits() {
  n=$1
  if [ "$(cat "$n.status" 2>/dev/null)" = 0 ] && grep -q "Exiting stable." "$n.out"; then ok "$n: exit ends with 0"; else bad "$n: exit did not end with 0"; fi
  for line in abcde 'wxyz!' kmno zzz1 'xña'; do
    if [ "$(unknown "$n" "$line")" = 1 ]; then ok "$n: the line '$line'"; else bad "$n: the line '$line' was not read"; fi
  done
  if [ "$(unknown "$n" r)" = 2 ]; then ok "$n: Delete, Ctrl-D, and up three times give 'r' twice"; else bad "$n: 'r' was not read twice"; fi
  if restored "$n"; then ok "$n: the terminal is as before"; else bad "$n: the terminal changed"; fi
}
edits | pty "$stable" edits
check_edits edits
if grep -q "$E\[K" edits.out && ! grep -q '\^\[\[A' edits.out; then ok "the line is drawn again, no ^[[A is shown"; else bad "the escape signs of the arrows are shown"; fi

# errors: unknown sequences and Tab are ignored; Ctrl-C ends with 130 and the terminal as before
errs() {
  sleep 0.5
  keys "a${E}[15~b${E}[1;5C	c$CR"
  keys "half$(printf '\003')"
  sleep 0.3
}
errs | pty "$stable" errs
if [ "$(unknown errs abc)" = 1 ]; then ok "F5, Ctrl-Right and Tab are ignored"; else bad "an unknown key changed the line"; grep Unknown errs.out; fi
if [ "$(cat errs.status 2>/dev/null)" = 130 ] && grep -q '\^C' errs.out && restored errs; then ok "Ctrl-C ends with 130 and the terminal as before"; else bad "Ctrl-C: status $(cat errs.status 2>/dev/null), terminal restored: $(restored errs && echo yes || echo no)"; fi
eof() { sleep 0.5; printf '\004'; sleep 0.3; }
eof | pty "$stable" eof
if [ "$(cat eof.status 2>/dev/null)" = 0 ] && restored eof; then ok "Ctrl-D on an empty line ends with 0 and the terminal as before"; else bad "Ctrl-D on an empty line: status $(cat eof.status 2>/dev/null)"; fi

# context: not a terminal, the line is read byte by byte as before (the escape bytes stay in it)
printf 'ab\033[Acd\nexit\n' | timeout 20 "$stable" > pipe.out 2>&1
st=$?
if [ $st = 0 ] && grep -q "Unknown command: 'ab${E}\[Acd'" pipe.out && ! grep -q "$E\[K" pipe.out; then ok "input from a pipe: the line as it came, nothing drawn"; else bad "input from a pipe changed (status $st)"; cat -A pipe.out | tail -3; fi
printf 'ab' | timeout 20 "$stable" > pipe2.out 2>&1
if grep -q "Unknown command: 'ab'" pipe2.out; then ok "input from a pipe without a last newline: the line is still read"; else bad "the last line without a newline was lost"; fi
tofile() { sleep 0.5; keys "q1$CR"; keys "exit$CR"; }
tofile | pty "$stable > tofile.txt" tofile
if grep -q "Unknown command: 'q1'" tofile.txt && ! grep -q "$E\[K" tofile.txt && restored tofile; then ok "output to a file: nothing drawn, the line read"; else bad "output to a file: the editor drew into the file"; fi

# targets: stable built from the sources on both x86-64 back ends gives the same session
for target in x86_64-linux x86_64-elf; do
  if timeout 600 "$ridgunc" build --strict --target "$target" "$root/src/main/ridgun/stable/main.ridgun" -o "stable-$target" --quiet > "build-$target.log" 2>&1; then
    edits | pty "./stable-$target" "edits-$target"
    check_edits "edits-$target"
  else
    bad "stable does not build for $target"; cat "build-$target.log"
  fi
  rm -f "stable-$target"
done

# speed: a pasted line of 1000 characters
long=$(printf '%01000d' 0 | tr 0 a)
paste() { sleep 0.5; printf '%s\r' "$long"; sleep 0.3; keys "exit$CR"; }
t0=$(date +%s%N)
paste | pty "$stable" paste
t1=$(date +%s%N)
ms=$(( (t1 - t0) / 1000000 ))
if [ "$(unknown paste "$long")" = 1 ] && [ $ms -lt 10000 ]; then ok "a line of 1000 characters is read whole in $ms ms"; else bad "a line of 1000 characters: $ms ms, read: $(unknown paste "$long")"; fi

# memory: 520 lines, then 530 times up: the oldest line kept is c21
many() {
  sleep 0.5
  i=1; while [ $i -le 520 ]; do printf 'c%d\r' $i; i=$((i + 1)); done
  sleep 3
  i=1; while [ $i -le 530 ]; do printf '%s' "$UP"; i=$((i + 1)); done
  printf '\r'; sleep 1; keys "exit$CR"
}
many | pty "$stable" many
if [ "$(unknown many c21)" = 2 ] && [ "$(cat many.status 2>/dev/null)" = 0 ]; then ok "the history keeps the last 500 lines"; else bad "the history after 520 lines: c21 read $(unknown many c21) times, status $(cat many.status 2>/dev/null)"; fi

# neighbours: a task runs with the terminal as it was, and the history goes on after it
mkdir proj && cd proj || exit 1
cat > build.ridgun <<'RIDGUN_BUILD'
fn :: project name => String
      project name =  "hist"

fn :: task ttycheck => String
      task ttycheck =  "stty -g >> tty_in_task.txt"
RIDGUN_BUILD
task() { sleep 0.5; keys "ttycheck$CR"; sleep 0.5; keys "${UP}$CR"; sleep 0.5; keys "exit$CR"; }
task | pty "$stable" task
if [ "$(wc -l < tty_in_task.txt 2>/dev/null)" = 2 ] && [ "$(sort -u tty_in_task.txt)" = "$(cat task.before)" ]; then ok "a task sees the terminal as before, and up runs it again"; else bad "a task saw another terminal state, or up did not run it again"; cat tty_in_task.txt task.before 2>/dev/null; fi
cd .. || exit 1

if [ $failed = 0 ]; then echo "history: all passed"; else echo "history: FAILED"; fi
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
