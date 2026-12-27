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
# asked STATUS WHAT TEXT RECORD ASKED KNOWN: the answer has that status and that text
asked() {
  out=$(sh tests/may-install.sh "$tmp/new" "$4" "$5" "$6" 2>&1); r=$?
  if [ "$r" -eq "$1" ] && printf '%s\n' "$out" | grep -qF -- "$3"; then ok "$2"; else bad "$2: status $r, not $1, or no '$3' in: $out"; fi
}
# The record of 1.1.68.188, with the bytes of two small files in the place of its two compilers.
kept=tests/installed/1.1.68.188.txt; list=tests/installed/1.1.68.188.asked
last=$(sed -n 's/^check \([^ ]*\) units .*/\1/p' "$kept"); first=$(sed -n 's/^check \([^ ]*\) heap .*/\1/p' "$kept")
sed "s/$last/$new/; s/$first/$old/" "$kept" > "$tmp/was"
asked 1 "the record of 1.1.68.188 is refused" "may not be installed" "$tmp/was" "$list" tests/known-to-fail.txt
n=$(sh tests/may-install.sh "$tmp/new" "$tmp/was" "$list" tests/known-to-fail.txt | grep -c "ran on another binary only")
[ "$n" -eq 11 ] && ok "eleven of its checks had run on another build only" || bad "$n of its checks are said to have run on another build only, not 11"
{ for c in $(sed '/^#/d' "$list"); do echo "check $new $c 0 1 -"; done; } > "$tmp/held"
asked 0 "with every check held on the same bytes it is let through" "none open" "$tmp/held" "$list" "$none"
sed "s/^check $new heap /check $old heap /" "$tmp/held" > "$tmp/other"
asked 1 "one check on other bytes refuses" "heap ran on another binary only" "$tmp/other" "$list" "$none"
grep -v " heap " "$tmp/held" > "$tmp/less"
asked 1 "one check that never ran refuses" "heap never ran" "$tmp/less" "$list" "$none"
# Lines that fail, known and not known.
echo "E893 one FAIL this " > "$tmp/known"; echo one > "$tmp/one"
cut() { printf '%s\n' "check $new one $1 1 -"; shift; for l in "$@"; do echo "fails $new one $l"; done; }
run() { cut "$@"; echo "ended $new one $# $(($# - 1))"; }
run 1 "FAIL that breaks" > "$tmp/r"; asked 1 "a line that fails and no row names refuses" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/known"
run 1 "FAIL this breaks" > "$tmp/r"; asked 0 "a line a row names is let through and said to be open" "installed with these open: E893" "$tmp/r" "$tmp/one" "$tmp/known"
[ "$(sh tests/may-install.sh "$tmp/new" "$tmp/r" "$tmp/one" "$tmp/known" | head -n 1)" = "OPEN     E893, one: FAIL this breaks" ] && ok "the open lines are said first" || bad "the open lines are not said first"
run 1 "FAIL this breaks" "FAIL that breaks" > "$tmp/r"; asked 1 "a known line lets no other through beside it" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/known"
cut 1 "FAIL this breaks" > "$tmp/r"; asked 1 "a run cut off after a known line refuses" "does not say how many lines it ran" "$tmp/r" "$tmp/one" "$tmp/known"
run 0 "FAIL that breaks" > "$tmp/r"; asked 1 "a line that fails under a status of 0 refuses" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$tmp/known"
run 1 > "$tmp/r"; asked 1 "a check that ends with 1 and says no line refuses" "says no line that fails" "$tmp/r" "$tmp/one" "$tmp/known"
run 124 "FAIL this breaks" > "$tmp/r"; asked 1 "a check that did not come to its end refuses, whatever it said" "ended with 124" "$tmp/r" "$tmp/one" "$tmp/known"
{ run 1 "FAIL that breaks"; run 0; } > "$tmp/r"; asked 0 "the last run counts: held after it failed" "none open" "$tmp/r" "$tmp/one" "$none"
{ run 0; run 1 "FAIL that breaks"; } > "$tmp/r"; asked 1 "the last run counts: failed after it held" "REFUSED  one: FAIL that breaks" "$tmp/r" "$tmp/one" "$none"
run 0 > "$tmp/r"; echo "E0 one FAIL this" > "$tmp/k2"; asked 1 "a known line whose row is not in FINDINGS refuses" "has no row in FINDINGS" "$tmp/r" "$tmp/one" "$tmp/k2"
echo "# nothing" > "$tmp/no"; asked 1 "a list that asks for no check refuses" "no check is asked for" "$tmp/r" "$tmp/no" "$none"
# What a check writes down.
wrote() { sh tests/checked.sh "$tmp/log" "$2" "$tmp/new" sh -c "$3" > "$tmp/out" 2>&1; r=$?; [ "$r" -eq "$1" ] && grep -q "^check $new $2 $1 " "$tmp/log" || { bad "$2: status $r, not $1, or its line is not in the record: $(cat "$tmp/log")"; return 1; }; }
wrote 3 breaks 'echo "ok one"; echo "FAIL two"; echo "  [FAIL] three"; echo "all FAIL lines: 2"; exit 3' && { [ "$(grep -c "^fails $new breaks " "$tmp/log")" -eq 2 ] && ok "the status of a check is kept, with each line that fails" || bad "the lines that fail: $(cat "$tmp/log")"; }
[ "$(grep -c "" "$tmp/log.logs/breaks.txt")" -eq 4 ] && grep -q "all FAIL lines: 2" "$tmp/out" && ok "its whole output is kept and goes on" || bad "its output: $(cat "$tmp/out")"
wrote 1 ends 'echo "ok one"; echo "FAIL two"; echo "ended: 2 lines, 1 fail"; exit 1' && { grep -qx "ended $new ends 2 1" "$tmp/log" && ok "a check that says how many lines it ran came to its end" || bad "its last line is not in the record: $(cat "$tmp/log")"; }
wrote 1 miscounts 'echo "ok one"; echo "FAIL two"; echo "FAIL three"; echo "ended: 2 lines, 1 fail"; exit 1' && { grep -q "^ended $new miscounts " "$tmp/log" && bad "a last line whose counts are not those of its lines is taken" || ok "a last line whose counts are not those of its lines is not taken"; }
wrote 1 stops 'echo "FAIL two"; exit 1; echo "ended: 1 lines, 1 fail"' && { grep -q "^ended $new stops " "$tmp/log" && bad "a check cut off is taken for one that ended" || ok "a check cut off before its last line has none"; }
wrote 0 holds 'echo "ok one"' && { grep -q "^fails $new holds " "$tmp/log" && bad "a check that holds has a line that fails" || ok "a check that holds has no line that fails"; }
sh tests/checked.sh "$tmp/log" changed "$tmp/new" sh -c "echo more >> '$tmp/new'" > /dev/null 2>&1; r=$?
[ "$r" -eq 99 ] && grep -q "^check $new changed 99 " "$tmp/log" && ok "a binary that changes while it is checked fails the check" || bad "a binary that changes while it is checked: status $r"
sh tests/checked.sh "$tmp/log" absent "$tmp/nowhere" true > /dev/null 2>&1; r=$?
[ "$r" -eq 98 ] && ok "a binary that is not there fails the check" || bad "a binary that is not there: status $r"
[ "$failed" -eq 0 ] && echo "an install is of the bytes that were checked"
exit "$failed"
