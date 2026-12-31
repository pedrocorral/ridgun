#!/bin/sh
# @tests TS-COMP-083
# aspect: result, errors, neighbours, context
# An install is of a binary: tests/checked.sh writes down which bytes a check ran on and how it ended, and tests/may-install.sh lets a compiler be installed only
# when every check asked for ran on its very bytes and no line of it fails that no row names. The record of 1.1.68.188, which was installed with eleven checks that had run on an
# earlier build, is refused. No compiler is run.
# Run from the repository root:  sh tests/runtime/run-install-record.sh
set -u
failed=0
ok() { echo "ok    install record: $1"; }
bad() { echo "FAIL  install record: $1"; failed=1; }
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
echo installed > "$tmp/new"; echo earlier > "$tmp/old"
new=$(sha256sum "$tmp/new" | cut -c1-64); old=$(sha256sum "$tmp/old" | cut -c1-64)
none=$tmp/none; : > "$none"
# Two files that ask for few groups: a page, which asks for those of every change, and a test of the table.
every=$(echo docs/a.md | sh tests/before-install.sh | sed -n 's/^groups//p'); all="left$every until 9.0: they are not what is asked here"
mkdir "$tmp/installed"; INSTALLED=$tmp/installed; export INSTALLED; version=1.0
echo docs/a.md > "$tmp/page"; changed=$tmp/page
# asked STATUS WHAT TEXT RECORD ASKED KNOWN: the answer has that status and that text, the groups of every change left
asked() {
  { cat "$5"; echo "$all"; } > "$tmp/list"
  out=$(sh tests/may-install.sh "$version" "$tmp/new" "$4" "$tmp/list" "$6" "$changed" 2>&1); r=$?
  if [ "$r" -eq "$1" ] && printf '%s\n' "$out" | grep -qF -- "$3"; then ok "$2"; else bad "$2: status $r, not $1, or no '$3' in: $out"; fi
}
# The record of 1.1.68.188, with the bytes of two small files in the place of its two compilers.
kept=tests/installed/1.1.68.188.txt; list=tests/installed/1.1.68.188.asked
last=$(sed -n 's/^check \([^ ]*\) units .*/\1/p' "$kept"); first=$(sed -n 's/^check \([^ ]*\) heap .*/\1/p' "$kept")
sed "s/$last/$new/; s/$first/$old/" "$kept" > "$tmp/was"
asked 1 "the record of 1.1.68.188 is refused" "may not be installed" "$tmp/was" "$list" tests/known-to-fail.txt
n=$(sh tests/may-install.sh "$version" "$tmp/new" "$tmp/was" "$list" tests/known-to-fail.txt "$tmp/page" | grep -c "ran on another binary only")
[ "$n" -eq 11 ] && ok "eleven of its checks had run on another build only" || bad "$n of its checks are said to have run on another build only, not 11"
{ for c in $(sed '/^#/d' "$list"); do echo "check $new $c 0 1 -"; done; } > "$tmp/held"
asked 0 "with every check held on the same bytes it is let through" "none open" "$tmp/held" "$list" "$none"
sed "s/^check $new heap /check $old heap /" "$tmp/held" > "$tmp/other"
asked 1 "one check on other bytes refuses" "heap ran on another binary only" "$tmp/other" "$list" "$none"
grep -v " heap " "$tmp/held" > "$tmp/less"
asked 1 "one check that never ran refuses" "heap never ran" "$tmp/less" "$list" "$none"
# Lines that fail, known and not known.
echo 'E893 one FAIL this breaks$' > "$tmp/known"; echo one > "$tmp/one"
cut() { printf '%s\n' "check $new one $1 1 -"; shift; for l in "$@"; do echo "fails $new one $l"; done; }
run() { cut "$@"; echo "ended $new one $# $(($# - 1))"; }
run 1 "FAIL that breaks" > "$tmp/r"; asked 1 "a line that fails and no row names refuses" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/known"
run 1 "FAIL this breaks" > "$tmp/r"; asked 0 "a line a row names is let through and said to be open" "installed with these open: E893" "$tmp/r" "$tmp/one" "$tmp/known"
{ cat "$tmp/one"; echo "$all"; } > "$tmp/list"
[ "$(sh tests/may-install.sh "$version" "$tmp/new" "$tmp/r" "$tmp/list" "$tmp/known" "$tmp/page" | head -n 1)" = "OPEN     E893, one: FAIL this breaks" ] && ok "the open lines are said first" || bad "the open lines are not said first"
run 1 "FAIL this breaks" "FAIL that breaks" > "$tmp/r"; asked 1 "a known line lets no other through beside it" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/known"
cut 1 "FAIL this breaks" > "$tmp/r"; asked 1 "a run cut off after a known line refuses" "did not mark its end" "$tmp/r" "$tmp/one" "$tmp/known"
run 0 "FAIL that breaks" > "$tmp/r"; asked 1 "a line that fails under a status of 0 refuses" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/known"
run 1 > "$tmp/r"; asked 1 "a check that ends with 1 and says no line refuses" "says no line that fails" "$tmp/r" "$tmp/one" "$tmp/known"
run 124 "FAIL this breaks" > "$tmp/r"; asked 1 "a check that did not come to its end refuses, whatever it said" "ended with 124" "$tmp/r" "$tmp/one" "$tmp/known"
{ run 1 "FAIL that breaks"; run 0; } > "$tmp/r"; asked 0 "the last run counts: held after it failed" "none open" "$tmp/r" "$tmp/one" "$none"
{ run 0; run 1 "FAIL that breaks"; } > "$tmp/r"; asked 1 "the last run counts: failed after it held" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$none"
run 0 > "$tmp/r"; echo 'E0 one FAIL this$' > "$tmp/k2"; asked 1 "a known line whose row is not in FINDINGS refuses" "has no row in FINDINGS" "$tmp/r" "$tmp/one" "$tmp/k2"
# A known line says the whole of the line that fails (FINDINGS E1058).
run 1 "FAIL this breaks, and that" > "$tmp/r"; asked 1 "a known line lets by no other failure said at its end" "REFUSED  one: FAIL this breaks, and that" "$tmp/r" "$tmp/one" "$tmp/known"
run 0 > "$tmp/r"; echo 'E893 one FAIL this' > "$tmp/k2"; asked 1 "a known line with no end refuses" "does not say how the line ends" "$tmp/r" "$tmp/one" "$tmp/k2"
for any in '.*' '.+'; do printf 'E893 one FAIL this%s$\n' "$any" > "$tmp/k2"; asked 1 "a known line of which a part may be anything ($any) refuses" "leaves a part of the line to be anything" "$tmp/r" "$tmp/one" "$tmp/k2"; done
# A check whose own script ends at a line that is known: it is let by as one that stops, and said so.
echo 'E893 one stops FAIL this breaks$' > "$tmp/k3"; said="E893, one stops at its line that fails: what it asks after it did not run"
cut 1 "FAIL this breaks" > "$tmp/r"; asked 0 "a check known to stop at its line is let through, and what did not run is said" "$said" "$tmp/r" "$tmp/one" "$tmp/k3"
cut 1 "FAIL that breaks" > "$tmp/r"; asked 1 "one that stops at another line refuses" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/k3"
cut 1 "FAIL that breaks" "FAIL this breaks" > "$tmp/r"; asked 1 "one that fails in another line before it stops refuses" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/k3"
cut 1 "FAIL this breaks" "FAIL that breaks" > "$tmp/r"; asked 1 "one that goes on after it refuses" "did not mark its end" "$tmp/r" "$tmp/one" "$tmp/k3"
cut 124 "FAIL this breaks" > "$tmp/r"; asked 1 "one whose time ran out refuses, whatever its line" "ended with 124" "$tmp/r" "$tmp/one" "$tmp/k3"
echo 'E893 one stops FAIL this' > "$tmp/k2"; asked 1 "its known line says how it ends too" "does not say how the line ends" "$tmp/r" "$tmp/one" "$tmp/k2"
[ "$(echo tests/runtime/run-cases-alone.sh | sh tests/before-install.sh | sed -n 's/^groups//p' | tr ' ' '\n' | grep -cx cases-alone)" -eq 1 ] && ok "the script of a group asks for its group" || bad "the script of a group does not ask for its group"
# What the table asks for the files a version changes (FINDINGS E1014).
run 0 > "$tmp/r"; echo tests/checked.sh > "$tmp/path"; changed=$tmp/path
asked 1 "a group the table gives for the change, neither asked nor left, refuses" "the change asks for install-record" "$tmp/r" "$tmp/one" "$none"
printf 'one\nleft install-record until 2.0: the gate runs it\n' > "$tmp/l"; asked 0 "one left with its reason and the version that pays lets through" "none open" "$tmp/r" "$tmp/l" "$none"
printf 'one\nleft install-record until 2.0:\n' > "$tmp/l"; asked 1 "one left with no reason refuses" "names none, no version that pays or no reason" "$tmp/r" "$tmp/l" "$none"
printf 'one\nleft install-record: the gate runs it\n' > "$tmp/l"; asked 1 "one left with no version that pays refuses" "names none, no version that pays or no reason" "$tmp/r" "$tmp/l" "$none"
printf 'one\nleft install-record until 1.0: later\n' > "$tmp/l"; asked 1 "one left until the version that is installed refuses" "what is left until 1.0 is due" "$tmp/r" "$tmp/l" "$none"
printf 'one\nleft install-record until 0.10: later\n' > "$tmp/l"; asked 1 "one left until a version before it refuses" "what is left until 0.10 is due" "$tmp/r" "$tmp/l" "$none"
# What an earlier version left is paid by the version it names, and by the first one after it where that one is not there.
printf 'one\nleft install-record until 2.0: the gate runs it\n' > "$tmp/l"; printf 'one\nleft heap points until 1.0: the gate\n' > "$tmp/installed/0.9.asked"
asked 1 "a group left until this version and not asked refuses" "points was left until 1.0 and is not asked" "$tmp/r" "$tmp/l" "$none"
version=1.1; asked 1 "and so does the version after, when that one was not installed" "heap was left until 1.0 and is not asked" "$tmp/r" "$tmp/l" "$none"
cp "$tmp/l" "$tmp/installed/1.0.asked"; asked 0 "once it was installed nothing is owed" "none open" "$tmp/r" "$tmp/l" "$none"
rm "$tmp/installed/1.0.asked"; version=0.9.5; asked 0 "before that version it is not due" "none open" "$tmp/r" "$tmp/l" "$none"
version=1.0; rm "$tmp/installed/0.9.asked"
printf 'one\ninstall-record\n' > "$tmp/l"; asked 1 "one asked that never ran refuses" "install-record never ran" "$tmp/r" "$tmp/l" "$none"
echo src/main/ridgun/lib/middle/opt/stretches.ridgun > "$tmp/path"; asked 1 "a change of a pass of stage 8 asks how it grows" "the change asks for growth" "$tmp/r" "$tmp/one" "$none"
echo src/main/ridgun/lib/back/runtime/entries.ridgun > "$tmp/path"; asked 1 "a change of any source of the compiler asks for its own check --strict" "the change asks for strict" "$tmp/r" "$tmp/one" "$none"
changed=$tmp/page
# A list of what is known that is to hold none.
printf '# known\nE893 K2 back/lir: a\nE893 K9 driver: b\n' > tests/none-of.txt; trap 'rm -rf "$tmp" tests/none-of.txt' EXIT
listed() { printf 'one\n%s\n' "$1" > "$tmp/l"; }
listed 'none tests/none-of.txt ^E[0-9]+ K2 '; asked 1 "a list that is to hold none and holds one refuses" "tests/none-of.txt still holds 1 of" "$tmp/r" "$tmp/l" "$none"
listed 'none tests/none-of.txt ^E[0-9]+ K5 '; asked 0 "a list that holds none of them lets through, whatever else it holds" "held     none in tests/none-of.txt" "$tmp/r" "$tmp/l" "$none"
listed 'none tests/nowhere.txt .'; asked 1 "a list that is not there refuses" "there is no tests/nowhere.txt" "$tmp/r" "$tmp/l" "$none"
listed 'none tests/none-of.txt'; asked 1 "a line that says no text refuses" "names no list or no text" "$tmp/r" "$tmp/l" "$none"
echo "# nothing" > "$tmp/no"; asked 1 "a list that asks for no check refuses" "no check is asked for" "$tmp/r" "$tmp/no" "$none"
# What a check writes down. A check marks its end by one line, and what it said is counted by who reads it: a run that ends without the mark did not come to its end (FINDINGS E1264).
marks='echo "${0##*/}" > "$RIDGUN_ENDED"'
wrote() { printf '%s\n' "$3" > "$tmp/check.sh"; sh tests/checked.sh "$tmp/log" "$2" "$tmp/new" sh "$tmp/check.sh" > "$tmp/out" 2>&1; r=$?; [ "$r" -eq "$1" ] && grep -q "^check $new $2 $1 " "$tmp/log" || { bad "$2: status $r, not $1, or its line is not in the record: $(cat "$tmp/log")"; return 1; }; }
wrote 3 breaks 'echo "ok one"; echo "FAIL two"; echo "  [FAIL] three"; echo "all FAIL lines: 2"; exit 3' && { [ "$(grep -c "^fails $new breaks " "$tmp/log")" -eq 2 ] && ok "the status of a check is kept, with each line that fails" || bad "the lines that fail: $(cat "$tmp/log")"; }
[ "$(grep -c "" "$tmp/log.logs/breaks.txt")" -eq 4 ] && grep -q "all FAIL lines: 2" "$tmp/out" && ok "its whole output is kept and goes on" || bad "its output: $(cat "$tmp/out")"
# ended YES|NO NAME WHAT: whether the record says that the check came to its end
ended() { if grep -q "^ended $new $2 " "$tmp/log"; then in=YES; else in=NO; fi; [ "$in" = "$1" ] && ok "$3" || bad "$3: $(cat "$tmp/log")"; }
wrote 1 ends "echo 'ok one'; echo 'FAIL two'; $marks; exit 1" && { grep -qx "ended $new ends 2 1" "$tmp/log" && ok "a red check that marked its end came to it, with its lines counted" || bad "its lines are not counted in the record: $(cat "$tmp/log")"; }
wrote 0 holds "echo 'ok one'; $marks" && { grep -q "^fails $new holds " "$tmp/log" && bad "a check that holds has a line that fails" || ended YES holds "a green one has no line that fails, and came to its end"; }
wrote 1 stops "echo 'FAIL two'; exit 1; $marks" && ended NO stops "a check that stops at a line that fails did not"
wrote 95 leaves "echo 'ok one'; exit 0; $marks" && ended NO leaves "one that leaves with 0 in the middle fails" && grep -q "^fails $new leaves FAIL  leaves: it ended with 0 and did not come to its end$" "$tmp/log" || bad "one that leaves with 0 in the middle is not said"
wrote 143 killed "echo 'ok one'; kill -TERM \$\$; $marks" && ended NO killed "one stopped by a signal did not come to its end"
printf '%s\n' "echo 'ok one'; sleep 30; $marks" > "$tmp/check.sh"; sh tests/checked.sh "$tmp/log" late "$tmp/new" timeout 1 sh "$tmp/check.sh" > /dev/null 2>&1; r=$?
[ "$r" -eq 124 ] && ended NO late "one cut off by its time did not" || bad "one cut off by its time: status $r"
wrote 1 says "echo 'FAIL two'; $marks" && ended YES says "one that says a line that fails is red, whatever status it gives"
printf '%s\n' "$marks" > "$tmp/inner.sh"; wrote 95 lends "sh '$tmp/inner.sh'; exit 0" && ended NO lends "the mark of a script it runs is not its own"
wrote 0 again "echo 'ok one'; $marks" && wrote 95 again "exit 0" && [ "$(grep -c "^ended $new again " "$tmp/log")" -eq 1 ] && ok "nor is that of the run before it" || bad "the mark of an earlier run is taken: $(cat "$tmp/log")"
# The name of a group stands for the whole of it (FINDINGS E1094): a small group beside a copy of the script that writes the record.
mkdir -p "$tmp/tree/tests/runtime" "$tmp/tree/tests/editors" && cp tests/checked.sh "$tmp/tree/tests/"
printf '#!/bin/sh\n# @part PIECE\necho "ok    one"\n%s\n' "$marks" > "$tmp/tree/tests/runtime/run-small.sh"; cp "$tmp/tree/tests/runtime/run-small.sh" "$tmp/tree/tests/editors/run-editors.sh"
# named STATUS WHAT NAME COMMAND...: the check of that name ends so, and is in the record only when it ended with 0
named() {
  want=$1; what=$2; name=$3; shift 3; rm -f "$tmp/part"
  said=$(cd "$tmp/tree" && sh tests/checked.sh "$tmp/part" "$name" "$tmp/new" "$@" 2>&1); r=$?
  if [ -s "$tmp/part" ]; then in=0; else in=97; fi
  if [ "$r" -eq "$want" ] && [ "$in" -eq "$want" ]; then ok "$what"; else bad "$what: status $r, not $want, and the record holds: $(cat "$tmp/part" 2> /dev/null); it says: $said"; fi
}
named 0 "a group run whole takes its name" small timeout 60 env OTHER=1 sh tests/runtime/run-small.sh
named 0 "and so does that of the editors" editors sh tests/editors/run-editors.sh
named 97 "a group run on what is given after it does not" small sh tests/runtime/run-small.sh one
named 97 "nor one told in its command to run a part" small env PIECE=one sh tests/runtime/run-small.sh
PIECE=one; export PIECE; named 97 "nor one told so by what is set round it" small sh tests/runtime/run-small.sh; unset PIECE
named 97 "nor another script under its name" small sh -c 'echo "ok    one"'
named 97 "nor another one for the editors" editors sh tests/runtime/run-small.sh
named 0 "a part under a name of its own is written" small-one env PIECE=one sh tests/runtime/run-small.sh
{ run 0; cat "$tmp/part"; } > "$tmp/r"; printf 'one\nsmall\n' > "$tmp/l"; asked 1 "and an install that asks for the group does not find it there" "small never ran" "$tmp/r" "$tmp/l" "$none"
printf 'one\nsmall-one\n' > "$tmp/l"; asked 0 "nor takes one name for the other" "none open" "$tmp/r" "$tmp/l" "$none"
# A group that compares times, on a machine whose clocks are a file here: the group says in `beside` what others use in each of its runs, in hundredths of a
# processor, and in `ends` how each ends. The check is the script itself, that file in the place of the clocks, and no wait between two looks.
mkdir -p "$tmp/clocks/bin" "$tmp/clocks/tests/runtime"; clocks=$tmp/clocks
sed "s#/proc/stat#$clocks/stat#" tests/checked.sh > "$clocks/tests/checked.sh"
printf '#!/bin/sh\nexit 0\n' > "$clocks/bin/sleep"; chmod +x "$clocks/bin/sleep"
cat > "$clocks/tests/runtime/run-timed.sh" <<'G'
#!/bin/sh
n=$(cat runs); echo $((n + 1)) > runs
beside=$(sed -n "$((n + 1))p" beside); ends=$(sed -n "$((n + 1))p" ends)
/bin/sleep 1.1
awk -v t="$(getconf CLK_TCK)" -v b="${beside:-0}" '{print $1, $2 + int(3 * b * t / 100), 0, 0, 0, 0, 0, 0, 0}' stat > stat.new && mv stat.new stat
[ "${ends:-0}" -eq 0 ] && echo "ok    run $((n + 1))" || echo "FAIL  run $((n + 1))"
echo "${0##*/}" > "$RIDGUN_ENDED"
exit "${ends:-0}"
G
sed -i '1a # @clocked' "$clocks/tests/runtime/run-timed.sh"  # not in the text above: the script would say it of itself
timed() {  # timed STATUS WHAT BESIDE ENDS RUNS VOID: the status, how many times it ran, and how many of those the record says are void
  echo 0 > "$clocks/runs"; echo "cpu 0 0 0 0 0 0 0 0" > "$clocks/stat"; rm -f "$clocks/record"
  printf '%s\n' $3 > "$clocks/beside"; printf '%s\n' $4 > "$clocks/ends"
  said=$(cd "$clocks" && PATH=$clocks/bin:$PATH sh tests/checked.sh "$clocks/record" timed "$tmp/new" sh tests/runtime/run-timed.sh 2>&1); r=$?
  ran=$(cat "$clocks/runs"); v=$(grep -c "^void $new timed " "$clocks/record"); c=$(grep -c "^check $new timed $1 " "$clocks/record")
  if [ "$r" -eq "$1" ] && [ "$ran" -eq "$5" ] && [ "$v" -eq "$6" ] && [ "$c" -eq 1 ]; then ok "$2"; else bad "$2: status $r, not $1; $ran runs, not $5; $v void, not $6; $said"; fi
}
timed 0 "a group of times that held on a quiet machine counts" "10" "0" 1 0
timed 1 "and so does one that failed there: it is red, and not run again" "10 10" "1 0" 1 0
timed 0 "one that failed with a program beside it is void, and the run after it counts" "300 10" "1 0" 2 1
timed 1 "one that held with a program beside it is void too, and the run after it counts" "300 10" "0 1" 2 1
timed 96 "a group that never had the machine fails: no run of it is taken" "300 300 300 300 300 300 300 300 300 300 300 300 300" "0" 12 12
sed -i '/^# @clocked$/d' "$clocks/tests/runtime/run-timed.sh"
timed 1 "a group that compares no times is run once, whatever runs beside it" "300 10" "1 0" 1 0
for g in processors arch-speed arch-wide-turns; do
  if [ "$(grep -c '^# @clocked$' "tests/runtime/run-$g.sh")" -eq 1 ]; then ok "$g is run by its clocks"; else bad "$g compares times and does not say it"; fi
done
# The order of the gate, from its own line, on three groups of which the second in the order of the names compares times.
mkdir -p "$tmp/order/tests/runtime"; for g in a b c; do echo "#!/bin/sh" > "$tmp/order/tests/runtime/run-$g.sh"; done; echo "# @clocked" >> "$tmp/order/tests/runtime/run-b.sh"
line=$(grep '^for f in .*tests/runtime/run-.*; do$' tests/gate.sh)
order=$(cd "$tmp/order" && eval "$line basename \"\$f\" .sh; done" | paste -sd' ' -)
[ "$order" = "run-a run-c run-b" ] && ok "the gate asks every group once, those that compare times last" || bad "the order of the gate is: $order"
sh tests/checked.sh "$tmp/log" changed "$tmp/new" sh -c "echo more >> '$tmp/new'" > /dev/null 2>&1; r=$?
[ "$r" -eq 99 ] && grep -q "^check $new changed 99 " "$tmp/log" && ok "a binary that changes while it is checked fails the check" || bad "a binary that changes while it is checked: status $r"
sh tests/checked.sh "$tmp/log" absent "$tmp/nowhere" true > /dev/null 2>&1; r=$?
[ "$r" -eq 98 ] && ok "a binary that is not there fails the check" || bad "a binary that is not there: status $r"
n=$(grep -v '^#' tests/gate.sh | grep -c 'run-editors.sh\|sh "$f"$'); m=$(grep -c '^ *group .*\(run-editors.sh\|sh "$f"\)$' tests/gate.sh)
[ "$n" -eq 2 ] && [ "$m" -eq 2 ] && ok "the gate writes each group down as a check of the bytes it built" || bad "the gate runs $n kinds of group and writes $m of them down"
# The rows left open (tests/open-rows.py), on a small history: one commit of the design that names E7, and one of another file that names E8.
git init -q "$tmp/repo" && mkdir -p "$tmp/repo/docs/compiler/design"
committed() { git -C "$tmp/repo" add -A && git -C "$tmp/repo" -c user.name=test -c user.email=test -c commit.gpgsign=false commit -q -m "$1" && git -C "$tmp/repo" rev-parse HEAD; }
echo later > "$tmp/repo/docs/compiler/design/a.md"; design=$(committed "E7 waits"); echo later > "$tmp/repo/b.md"; other=$(committed "E8 waits")
printf '| # | Where | What | State |\n| E5 | a | b | **Closed in 1.0.** Open before |\n| E6 | a | b | Open. |\n| E7 | a | b | Written, not run |\n| E8 | a | b | Open. |\n| E9 | a | b | **Closed on 2026-01-01.** |\n' > "$tmp/rows"
said='# owner 2026-01-02: "yes, with E6 and E8"'
left() {  # left STATUS WHAT TEXT LINE...: the lines that let rows by
  status=$1 what=$2 text=$3; shift 3; printf '%s\n' "$@" > "$tmp/let"
  out=$(python3 -I tests/open-rows.py "$tmp/rows" "$tmp/let" "$tmp/repo" 2>&1); r=$?
  if [ "$r" -eq "$status" ] && printf '%s\n' "$out" | grep -qF -- "$text"; then ok "$what"; else bad "$what: status $r, not $status, or no '$text' in: $out"; fi
}
left 0 "open rows let by the design and by words of the owner" "5 rows, 3 open, 3 let by" "$said" "E6 owner 2026-01-02: later" "E7 design $design: later" "E8 owner 2026-01-02: later"
left 1 "an open row with no line refuses" "E8 is open and nothing lets it wait" "$said" "E6 owner 2026-01-02: later" "E7 design $design: later"
left 1 "a day of which no words are quoted refuses" "no words of the owner of 2026-01-03 are quoted" "$said" "E6 owner 2026-01-03: later" "E7 design $design: later" "E8 owner 2026-01-02: later"
left 1 "a commit that is not of the design refuses" "is no commit of the design" "$said" "E6 owner 2026-01-02: later" "E7 design $design: later" "E8 design $other: later"
left 1 "a commit of the design that names another row refuses" "does not name the row" "$said" "E6 design $design: later" "E7 design $design: later" "E8 owner 2026-01-02: later"
left 1 "a line for a row that is closed refuses" "E9 is not open" "$said" "E6 owner 2026-01-02: later" "E7 design $design: later" "E8 owner 2026-01-02: later" "E9 owner 2026-01-02: later"
left 1 "a line in no form refuses" "a line that lets no row by" "$said" "E6: later" "E7 design $design: later" "E8 owner 2026-01-02: later"
# A text laid over the head brings back nothing a commit took away (tests/gone-back.py, FINDINGS E1201).
h=$tmp/history; mkdir -p "$h/tests" "$tmp/text/tests"; git init -q "$h"
kept() { git -C "$h" add -A && git -C "$h" -c user.name=a -c user.email=a@b commit -q -m "$1"; }
echo first > "$h/tests/changed"; echo gone > "$h/tests/deleted"; echo one > "$h/tests/same"; kept one
echo second > "$h/tests/changed"; rm "$h/tests/deleted"; kept two
back() {  # STATUS WHAT TEXT [LINE OF WHAT IS MEANT]
  printf '%s\n' "${4:-}" > "$tmp/meant"; out=$(python3 -I tests/gone-back.py "$h" "$tmp/text" "$tmp/meant" 2>&1); r=$?
  if [ "$r" -eq "$1" ] && printf '%s\n' "$out" | grep -qF -- "$3"; then ok "$2"; else bad "$2: status $r, not $1, or no '$3' in: $out"; fi
}
echo third > "$tmp/text/tests/changed"; echo one > "$tmp/text/tests/same"; echo new > "$tmp/text/tests/added"
back 0 "a text that goes on from the head is let through" "none undoes a commit unsaid"
echo first > "$tmp/text/tests/changed"
back 1 "a file with the bytes it had before a commit changed it refuses" "BACK tests/changed: it has the bytes it had"
back 0 "one that is said to go back, and why, is let through" "meant tests/changed: the change was wrong" "tests/changed the change was wrong"
echo third > "$tmp/text/tests/changed"; echo other > "$tmp/text/tests/deleted"
back 1 "a file a commit deleted refuses, whatever it holds" "BACK tests/deleted: a commit deleted it"
rm "$tmp/text/tests/deleted"
back 1 "a line for a file that does not go back refuses" "tests/changed: it is said to go back and does not" "tests/changed the change was wrong"
[ "$failed" -eq 0 ] && echo "an install is of the bytes that were checked"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
