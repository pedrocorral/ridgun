#!/bin/sh
# The check before a compiler is installed.
#   sh tests/gate.sh <work folder>
# It builds the compiler three times from the sources as they are (the installed one builds
# k1, k1 builds k2, k2 builds k3), and asks:
#   1. fixed point: k2 and k3 are the same file;
#   2. `stable` builds with k2;
#   3. the module cases hold (tests/runtime/run-modules.sh), with the bundle cases;
#   4. a program with the crypto library as a dependency keeps its processor operations and
#      its speed (tests/runtime/run-dependents.sh);
#   5. every acceptance case prints the same when all but `main` is a library in .stable/deps
#      (tests/runtime/run-cases-as-dependency.sh);
#      every case, as the program it is, prints the same on the encoder's target and on wasm32, and
#      those the line above leaves out (an exit status, an import) on LLVM's too
#      (run-cases-alone.sh; up to 2026-12-22 no line ran them, and a wait of an agent on wasm32
#      never ended with nobody to see it);
#      every case that must not build stops with its error (tests/runtime/run-build-errors.sh,
#      FINDINGS A101: up to 1.1.33 no step of the gate built them);
#   6. the command line of ridgunc (tests/runtime/run-cli.sh) and the build tool on a new
#      project (tests/runtime/run-stable.sh).
#   7. every `arch ::` case gives its output with the variant of this machine and with the
#      portable definition (tests/runtime/run-arch-functions.sh). It was only in the long
#      suites up to 1.0.81, and a failure there was seen after the install. And a wide turn
#      of a loop over rows runs the `by n` variant (tests/runtime/run-arch-wide-turns.sh). The
#      variant of each processor is the one that runs (run-arch-variants.sh), and SHA-256 and AES
#      take at most what FR-COMP-034 AC-2 and AC-4 allow (run-arch-speed.sh).
#      A function that does one loop and calls itself is taken as that loop done n times,
#      with new names and with writes in place (tests/runtime/run-repeated-steps.sh).
#      A million texts and small objects kept stay under the bounds of the step of FR-VM-004
#      that is installed (tests/runtime/run-memory-of-texts.sh).
#   8. the groups no gate ran up to 1.1.39: `ridgunc struct` (run-struct.sh), the levels of fused
#      loops (run-fuse-levels.sh), `sys hasenv` (run-hasenv.sh), the count of aspects (run-check-aspects.sh), the prompt of
#      `stable` (run-stable-history.sh) and the threads (run-threads.sh). One of them failed from
#      1.1.37 to 1.1.39 and nobody saw it (FINDINGS A126); together they take about 2 minutes.
#   9. every group of tests/runtime is run by this gate: a new group that is not added here
#      makes the gate fail.
#  10. the colouring of the editors (tests/editors/run-editors.sh, RIDGUN_EDITORS_STRICT=1): the
#      built-ins of the registry are in both scanners, and the two scanners read every source of
#      the compiler alike. It read a list and a folder the compiler had moved, and a built-in was
#      missing from both scanners, with no gate to see it (FINDINGS B37).
#  11. the reader of names of stage 4 (run-reader.sh), reading every source of the suites, so with
#      an hour: it was in no line of this gate up to 1.1.68.107 (FINDINGS E148).
#  12. the types of stage 5 (run-types.sh): the T of small programs against their goldens, its
#      diagnostics, every case that builds typed with no diagnostic, and the growth of a list
#      literal and of a function of many clauses (FINDINGS E272).
#  13. the checks of stage 6 (run-checks.sh): the rules of strict mode and the checks of T on small
#      programs, every case that wants a build error getting its first wanted line from stage 6,
#      every case that builds said nothing of, and the growth of a program of many functions
#      (FINDINGS E289).
#  14. the lowering of stage 7 (run-lowering.sh): the M of small programs, every case that builds
#      lowered with no fault of M, and the growth of a program of many choices (FINDINGS E296).
#  15. the optimiser of stage 8 (run-optimise.sh): the M stage 8 gives for small programs, every
#      case that builds optimised with no fault of M or of its holders, and the growth of a program
#      of many choices (FINDINGS E299 to E303).
#  16. the layout of stage 9 (run-lir.sh): the L of small programs, every case that builds laid out
#      with no fault of M or of L, and the growth of a program of many choices (FINDINGS E309 to
#      E317).
#  17. the table of what runs before an install, by what a change touches (tests/before-install.txt): every
#      group is in it. The groups it gives for a change run before the compiler is installed, this gate after.
# It writes one line for each in <work folder>/gate.txt and ends with GATE-PASS or GATE-FAIL.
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
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-modules.sh > "$V/modules.txt" 2>&1
rc=$?; echo "modules rc $rc : $(tail -1 "$V/modules.txt")" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-dependents.sh > "$V/dependents.txt" 2>&1
rc=$?; echo "dependents rc $rc : $(tail -1 "$V/dependents.txt")" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 LOGS=$V/asdep-logs timeout "$(room 1500)" sh tests/runtime/run-cases-as-dependency.sh > "$V/asdep.txt" 2>&1
rc=$?; echo "cases as a dependency rc $rc : $(tail -1 "$V/asdep.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 LOGS=$V/alone-logs timeout "$(room 3000)" sh tests/runtime/run-cases-alone.sh > "$V/alone.txt" 2>&1
rc=$?; echo "cases alone rc $rc : $(tail -1 "$V/alone.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 900)" sh tests/runtime/run-build-errors.sh > "$V/builderrors.txt" 2>&1
rc=$?; echo "cases that must not build rc $rc : $(tail -1 "$V/builderrors.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-cli.sh > "$V/cli.txt" 2>&1
rc=$?; echo "command line rc $rc : $(tail -1 "$V/cli.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 1500)" sh tests/runtime/run-build-time.sh > "$V/buildtime.txt" 2>&1
rc=$?; echo "build time rc $rc : $(tail -1 "$V/buildtime.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 1500)" sh tests/runtime/run-lowering-size.sh > "$V/loweringsize.txt" 2>&1
rc=$?; echo "lowering size rc $rc : $(tail -1 "$V/loweringsize.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 1500)" sh tests/runtime/run-parse-time.sh > "$V/parsetime.txt" 2>&1
rc=$?; echo "parse time rc $rc : $(tail -1 "$V/parsetime.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 1500 sh tests/runtime/run-arch-functions.sh > "$V/archfn.txt" 2>&1
rc=$?; echo "arch functions rc $rc : $(tail -1 "$V/archfn.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-arch-wide-turns.sh > "$V/archwide.txt" 2>&1
rc=$?; echo "arch wide turns rc $rc : $(tail -1 "$V/archwide.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-arch-variants.sh > "$V/archvariants.txt" 2>&1
rc=$?; echo "arch variants rc $rc : $(tail -1 "$V/archvariants.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-arch-speed.sh > "$V/archspeed.txt" 2>&1
rc=$?; echo "arch speed rc $rc : $(tail -1 "$V/archspeed.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-repeated-steps.sh > "$V/repeated.txt" 2>&1
rc=$?; echo "repeated steps rc $rc : $(tail -1 "$V/repeated.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 1500 sh tests/runtime/run-memory-of-texts.sh > "$V/textmem.txt" 2>&1
rc=$?; echo "memory of texts rc $rc : $(tail -1 "$V/textmem.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
mkdir -p "$V/so"; bash tests/toolchain/so_refuses_arch_and_idem_errors.sh "$V/k2" "$V/so" > "$V/so.txt" 2>&1
if [ "$(tr '\n' ' ' < "$V/so.txt")" = "IDEM_OK ARCH_OK PLAIN_OK " ]; then echo "shared library checks rc 0" >> "$ST"; else echo "shared library checks rc 1 : $(tr '\n' ' ' < "$V/so.txt" | cut -c1-80)" >> "$ST"; ok=0; fi
timeout 300 sh tests/runtime/run-ratchets.sh > "$V/ratchets.txt" 2>&1
rc=$?; echo "ratchets rc $rc : $(grep -c '^FAIL' "$V/ratchets.txt") over their line" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 1500)" sh tests/runtime/run-module-names.sh > "$V/modnames.txt" 2>&1
rc=$?; echo "module names rc $rc : $(tail -1 "$V/modnames.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 1500)" sh tests/runtime/run-type-values.sh > "$V/typevalues.txt" 2>&1
rc=$?; echo "type values rc $rc : $(tail -1 "$V/typevalues.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout "$(room 1500)" sh tests/runtime/run-desugar-scale.sh > "$V/desugar.txt" 2>&1
rc=$?; echo "rewrites of a library rc $rc : $(tail -1 "$V/desugar.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 timeout 900 sh tests/runtime/run-pattern-forms.sh > "$V/patforms.txt" 2>&1
rc=$?; echo "pattern forms rc $rc : $(tail -1 "$V/patforms.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUNC=$V/k2 STABLE=$V/stable timeout "$(room 1500)" sh tests/runtime/run-stable.sh > "$V/stabletool.txt" 2>&1
rc=$?; echo "build tool rc $rc : $(tail -1 "$V/stabletool.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
for g in design-form memory-rights instruction-counts places struct fuse-levels hasenv check-aspects threads processors block-cost live-blocks examples driver common lint lexer layout parser print dump formatter strict core files declare scope sigs units; do
  RIDGUNC=$V/k2 STABLE=$V/stable timeout "$(room 900)" sh "tests/runtime/run-$g.sh" > "$V/$g.txt" 2>&1
  rc=$?; echo "$g rc $rc : $(tail -1 "$V/$g.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
done
for g in reader types checks lowering optimise lir growth; do
  RIDGUNC=$V/k2 timeout "$(room 3600)" sh "tests/runtime/run-$g.sh" > "$V/$g.txt" 2>&1
  rc=$?; echo "$g rc $rc : $(tail -1 "$V/$g.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
done
RIDGUNC=$V/k2 STABLE=$V/stable timeout 900 sh tests/runtime/run-stable-history.sh > "$V/stablehistory.txt" 2>&1
rc=$?; echo "prompt of stable rc $rc : $(tail -1 "$V/stablehistory.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
RIDGUN_EDITORS_STRICT=1 timeout 2400 sh tests/editors/run-editors.sh > "$V/editors.txt" 2>&1
rc=$?; echo "editors rc $rc : $(tail -1 "$V/editors.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
sh tests/before-install.sh --whole > "$V/beforeinstall.txt" 2>&1
rc=$?; echo "before the install rc $rc : $(tail -1 "$V/beforeinstall.txt" | cut -c1-80)" >> "$ST"; [ "$rc" -eq 0 ] || ok=0
missing=""
for f in tests/runtime/run-*.sh; do
  b=$(basename "$f" .sh); g=${b#run-}
  grep -q "sh tests/runtime/$b.sh" tests/gate.sh || grep -qE "for g in (.* )?$g( |;|$)" tests/gate.sh || missing="$missing $b.sh"
done
if [ -n "$missing" ]; then echo "groups of tests/runtime the gate does not run:$missing" >> "$ST"; ok=0; else echo "every group of tests/runtime is run" >> "$ST"; fi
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
