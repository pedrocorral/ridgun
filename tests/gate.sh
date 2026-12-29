#!/bin/sh
# The check before a compiler is installed.
#   sh tests/gate.sh <work folder>
# It builds the compiler three times from the sources as they are (the installed one builds
# k1, k1 builds k2, k2 builds k3), and asks:
#   1. fixed point: k2 and k3 are the same file;
#   2. `stable` builds with k2;
#   3. a shared library refuses what it cannot hold (tests/toolchain);
#   4. every group of tests/runtime holds: the files `run-*.sh` there are, each with what it asks written at its top;
#   5. the colouring of the editors holds (tests/editors/run-editors.sh, RIDGUN_EDITORS_STRICT=1);
#   6. every group is in the table of what runs before an install, by what a change touches (tests/before-install.txt).
# It writes one line for each in <work folder>/gate.txt and ends with GATE-PASS or GATE-FAIL. Each group is written down as a check of
# the bytes of k2 (tests/checked.sh) in <work folder>/record.txt, which tests/may-install.sh reads: a version is installed by what ran on it.
# The first line says how much of the gate ran: the groups that hold, fail, did not end in their time
# (rc 124) and could not run (rc 77: the group says why, and how many checks nobody made), by name.
# Exit status 0 only with GATE-PASS. The gate installs nothing: after GATE-PASS, copy k2 and stable of
# that folder to bin/ridgunc and bin/stable and commit them (`git add -f`: bin/ is in .gitignore, the
# two files are tracked).
# Every process has a bound of memory; RIDGUN_JOBS (default 8) bounds the parallel parts.
# Do not edit the compiler sources while it runs.
set -u
# Every program has this bound. The machine may give all the processes of a login one limit together,
# in which the files of a /tmp held in memory count: with less than the bound left, the machine ends a
# program that is in its own, and the check says a fault that is none of the compiler (FINDINGS E675). So
# a gate does not start without that room, and writes its own files beside its work folder, on the disk.
bound=6000000
ulimit -v $bound
RIDGUN_JOBS=${RIDGUN_JOBS:-8}; export RIDGUN_JOBS
# The seconds of a step that runs its parts side by side are written for four parts at a time; with
# fewer, the same work has as many times more, so one part at a time is no failure of the compiler.
room() { [ "$RIDGUN_JOBS" -ge 4 ] && echo "$1" || echo $(( $1 * 4 / RIDGUN_JOBS )); }
cd "$(dirname "$0")/.." || exit 1
if [ $# -ne 1 ]; then echo "usage: sh tests/gate.sh <work folder>"; exit 2; fi
V=$1; mkdir -p "$V" || exit 1
case $V in /*) ;; *) V=$PWD/$V ;; esac
ST=$V/gate.txt; : > "$ST"
# The KB left to this process: the least of what the machine has and what each group it is in leaves,
# not counting the pages of files, which the machine takes back.
left_kb() {
  awk '/^MemAvailable:/ {print $2}' /proc/meminfo
  g=/sys/fs/cgroup$(sed -n 's/^0:://p' /proc/self/cgroup)
  while [ "$g" != /sys/fs/cgroup ] && [ "$g" != / ] && [ "$g" != . ]; do
    most=$(cat "$g/memory.max" 2> /dev/null); used=$(cat "$g/memory.current" 2> /dev/null)
    pages=$(awk '$1 == "inactive_file" || $1 == "active_file" {n += $2} END {printf "%.0f", n}' "$g/memory.stat" 2> /dev/null)
    case $most in ''|max) ;; *) echo $(( (most - used + ${pages:-0}) / 1024 )) ;; esac
    g=$(dirname "$g")
  done
}
left=$(left_kb | sort -n | head -1)
echo "memory: $((left / 1024)) MB left, $((bound / 1024)) for a program" >> "$ST"
if [ "$left" -lt "$bound" ]; then echo "GATE-FAIL: not run, no room for one program" >> "$ST"; cat "$ST"; exit 1; fi
TMPDIR=$V/tmp; export TMPDIR; mkdir -p "$TMPDIR" || exit 1
ok=1
# The measure, the yardstick, the bound and the margin of every timed case and of every limit of a
# header, whether it holds or not (tests/measures.sh).
RIDGUN_MEASURES=$V/measures.txt; export RIDGUN_MEASURES; : > "$RIDGUN_MEASURES"
src_stamp() { find src/main build.ridgun -type f \( -name '*.ridgun' -o -name '*.ll' \) -newer "$1" 2> /dev/null | head -1; }
: > "$V/start.mark"
# What the groups read that is not in git: the bundles of the libraries, which `stable` is built with and
# the readers compare, and the sources of the library of the program that depends on one. A gate runs in a
# worktree of its own, which has neither, so it takes a copy of the bundles the library last made and
# names its sources. A copy and no link: what a group writes in `.stable` stays here. The bundles in the
# `.stable/deps` of the repository are not read: they are those of the last time somebody asked for
# them, and may be written in the language of an older compiler (FINDINGS E555, E700).
home=$(git worktree list --porcelain 2> /dev/null | sed -n '1s/^worktree //p'); home=${home:-$PWD}
LIBS=${LIBS:-$home/../libs}; export LIBS
if [ ! -d .stable/deps ] && [ -d "$LIBS/target/bundles" ]; then mkdir -p .stable && cp -rL "$LIBS/target/bundles" .stable/deps; fi
held=$(find .stable/deps -maxdepth 1 -name '*.ridgunlib' 2> /dev/null | wc -l)
if [ "$held" -gt 0 ] && [ -d "$LIBS" ]; then echo "libraries: $held bundles, $(cat .stable/deps/*.ridgunlib | cksum | cut -d' ' -f1)" >> "$ST"; else echo "libraries: none to read, FAIL" >> "$ST"; ok=0; fi
# RIDGUN_NO_CACHE: each of the three is a real build. With the cache of executables (1.0.76) a
# k2 equal to k1 would give k3 as a copy of k2, and the comparison would prove nothing.
RIDGUN_NO_CACHE=1 timeout 900 bin/ridgunc build src/main/ridgun/ridgunc/main.ridgun -o "$V/k1" --quiet > "$V/k1.log" 2>&1
RIDGUN_NO_CACHE=1 timeout 900 "$V/k1" build src/main/ridgun/ridgunc/main.ridgun -o "$V/k2" --quiet > "$V/k2.log" 2>&1
RIDGUN_NO_CACHE=1 timeout 900 "$V/k2" build src/main/ridgun/ridgunc/main.ridgun -o "$V/k3" --quiet > "$V/k3.log" 2>&1
if [ -s "$V/k2" ] && cmp -s "$V/k2" "$V/k3"; then echo "fixed point OK" >> "$ST"; else echo "fixed point FAIL" >> "$ST"; ok=0; fi
# The size of the compiler against the one installed before it: the last that git holds and is another one. A tenth more
# is over, for code written twice or for every processor where once is enough changes no result and is seen nowhere else.
before=0
for c in $(git log -5 --format=%h -- bin/ridgunc 2> /dev/null); do
  git cat-file blob "$c:bin/ridgunc" > "$V/before" 2> /dev/null || continue
  if ! cmp -s "$V/before" "$V/k2"; then before=$(wc -c < "$V/before"); break; fi
done
rm -f "$V/before"
now=$(cat "$V/k2" 2> /dev/null | wc -c); size=ok
if [ "$before" -eq 0 ] || [ $((now * 10)) -gt $((before * 11)) ]; then size=FAIL; ok=0; fi
echo "size of the compiler $size : $now bytes, $before before" >> "$ST"
timeout 900 "$V/k2" build src/main/ridgun/stable/main.ridgun -o "$V/stable" --quiet > "$V/stable.log" 2>&1
rc=$?; echo "stable build rc $rc" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
mkdir -p "$V/so"; bash tests/toolchain/so_refuses_arch_and_idem_errors.sh "$V/k2" "$V/so" > "$V/so.txt" 2>&1
if [ "$(tr '\n' ' ' < "$V/so.txt")" = "IDEM_OK ARCH_OK PLAIN_OK " ]; then echo "shared library checks rc 0" >> "$ST"; else echo "shared library checks rc 1 : $(tr '\n' ' ' < "$V/so.txt" | cut -c1-80)" >> "$ST"; ok=0; fi
# Every group of tests/runtime, by the files there are: a list beside them is one that falls behind, and a group in no list hides
# its failures for versions (FINDINGS A126, E941). A script says the seconds it may take for four parts at a time (`# @seconds N`);
# one that says none has 900.
# group NAME SECONDS COMMAND...: one group, its output in NAME.txt, its exit in rc
group() {
  name=$1; most=$2; shift 2
  sh tests/checked.sh "$V/record.txt" "$name" "$V/k2" timeout "$most" "$@" > /dev/null 2>&1; rc=$?
  mv "$V/record.txt.logs/$name.txt" "$V/$name.txt" || rc=1
  echo "$name rc $rc : $(tail -1 "$V/$name.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
}
rm -f "$V/record.txt"
# Those that compare times (`# @clocked`) go last: one of them may wait two hours for a machine left alone, and holds back no other.
for f in $(grep -L '^# @clocked$' tests/runtime/run-*.sh) $(grep -l '^# @clocked$' tests/runtime/run-*.sh); do
  g=$(basename "$f" .sh); g=${g#run-}
  most=$(sed -n 's/^# @seconds \([0-9][0-9]*\)$/\1/p' "$f")
  group "$g" "$(room "${most:-900}")" env RIDGUNC="$V/k2" STABLE="$V/stable" LOGS="$V/$g-logs" sh "$f"
done
group editors 2400 env RIDGUN_EDITORS_STRICT=1 sh tests/editors/run-editors.sh
sh tests/before-install.sh --whole > "$V/beforeinstall.txt" 2>&1
rc=$?; echo "before the install rc $rc : $(tail -1 "$V/beforeinstall.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
# The lines of growth whose runs the processor did not count (growth.sh, "no-counter"): named apart,
# by group, from every failure of the compiler; the gate does not pass while one is left.
uncounted=$(grep -l 'no-counter' "$V"/*.txt 2> /dev/null | while read -r f; do printf ' %s (%s)' "$(basename "$f" .txt)" "$(grep -c 'no-counter' "$f")"; done)
if [ -n "$uncounted" ]; then echo "no counter of instructions, lines with no measure:$uncounted" >> "$ST"; ok=0; fi
# The shapes of growth that held only when asked again at a larger size, by name: their counts are in the lines
# of growth.txt.
again=$(sed -n 's/^ok    growth: \([a-z_]*\), asked \([0-9]*\) times.*/\1 (\2)/p' "$V/growth.txt" 2> /dev/null | paste -sd, - | sed 's/,/, /g')
echo "shapes of growth asked again at a larger size: ${again:-none}" >> "$ST"
changed=$(src_stamp "$V/start.mark")
if [ -n "$changed" ]; then echo "sources changed while the gate ran: $changed" >> "$ST"; ok=0; fi
rm -f "$V/k1" "$V/k3"
# The first line: how much of the gate ran.
named() { grep -E "$1" "$ST" | sed 's/ rc [0-9?]* *:* *.*//' | paste -sd, - | sed 's/,/, /g'; }
count() { grep -cE "$1" "$ST"; }
{ echo "groups: $(count ' rc 0( |$)') hold; $(count ' rc ([1-9]|[1-68-9][0-9]|7[0-68-9]|1[013-9][0-9]|12[0-35-9]|\?)( |$)') fail ($(named ' rc ([1-9]|[1-68-9][0-9]|7[0-68-9]|1[013-9][0-9]|12[0-35-9]|\?)( |$)')); $(count ' rc 124( |$)') did not end in their time ($(named ' rc 124( |$)')); $(count ' rc 77( |$)') not run ($(named ' rc 77( |$)'))"
  cat "$ST"; } > "$ST.said" && mv "$ST.said" "$ST"
if [ "$ok" -eq 1 ]; then echo GATE-PASS >> "$ST"; exit 0; fi
echo GATE-FAIL >> "$ST"
exit 1
