#!/bin/sh
# @tests TS-COMP-072
# aspect: result, errors, context, targets
# No memory of a built program can be both written and run (FR-COMP-049):
#   parts    the parts each file declares (the compiler; `stable` when STABLE names it; one program of
#            each group of cases, built by LLVM and by the encoder of the compiler): code never written,
#            constants never written nor run, data never run, a stack that is not run
#   writes   a write to a constant and one to the code stop the program there, with the message of a
#            fault and a status that is not 0; a write to a word of data goes through
#   memory   the memory of a running program with threads: no line of its map is written and run
#   linker   a build prints nothing, and no option of the compiler silences the linker
#   RIDGUNC=<compiler> [STABLE=<stable>] sh tests/runtime/run-memory-rights.sh
cd "$(dirname "$0")/../.." || exit 2
ridgunc=${RIDGUNC:-bin/ridgunc}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ulimit -v 6000000
bad=0
# a `stable` named and not there was not built, which its own line of the gate says
if [ -n "${STABLE:-}" ] && [ ! -f "$STABLE" ]; then echo "not run: the parts of stable, which was not built"; STABLE=; fi
ok() { echo "PASS $1"; }
no() { echo "FAIL $1"; bad=1; }
cat > "$tmp/parts.py" <<'PY'
import struct, sys
for path in sys.argv[1:]:
    b = open(path, 'rb').read()
    off, = struct.unpack_from('<Q', b, 32)
    size, count = struct.unpack_from('<HH', b, 54)
    heads = [struct.unpack_from('<IIQQQQQQ', b, off + k * size) for k in range(count)]
    loads = [h for h in heads if h[0] == 1]
    stacks = [h[1] for h in heads if h[0] == 0x6474e551]
    faults = []
    if any(h[1] & 3 == 3 for h in loads): faults.append('a part is written and run')
    if [h[1] for h in loads if h[1] & 1] != [5]: faults.append('the code is not one part, read and run')
    if [h[1] for h in loads if not h[1] & 1] != [4, 6]: faults.append('constants and data are not a part each, read, and read and written')
    if stacks != [6]: faults.append('the stack is not said to be read and written, never run')
    if any(h[2] % 4096 != h[3] % 4096 for h in loads): faults.append('a part is not at its place of a page')
    pages = [set(range(h[3] // 4096, (h[3] + h[6] + 4095) // 4096)) for h in loads]
    if any(pages[i] & pages[j] for i in range(len(pages)) for j in range(i)): faults.append('two parts share a page')
    print(('FAIL' if faults else 'PASS') + ' parts ' + path.split('/')[-1] + ''.join(': ' + f for f in faults))
PY
# one program of each group of cases that gives an output and names no library, both back ends
programs() {
  for g in tests/cases/*/; do
    f=$(grep -l '^-- expect-output:' "$g"*.ridgun 2>/dev/null | while read -r c; do grep -q '^import\|^-- targets:\|^-- min-cpu' "$c" || { echo "$c"; break; }; done)
    [ -n "$f" ] && echo "$f"
  done
}
programs > "$tmp/list"
xargs -a "$tmp/list" -P "${RIDGUN_JOBS:-3}" -I{} sh -c '
  n=$(basename "$(dirname "$1")")
  timeout 60 "$2" build "$1" -o "$3/$n.llvm" --quiet > "$3/$n.llvm.said" 2>&1
  timeout 60 "$2" build "$1" -o "$3/$n.encoder" --target x86_64-elf --quiet > "$3/$n.encoder.said" 2>&1' sh {} "$ridgunc" "$tmp"
built=$(ls "$tmp"/*.llvm "$tmp"/*.encoder 2>/dev/null)
[ "$(printf '%s\n' "$built" | wc -l)" -ge 40 ] || no "programs: only $(printf '%s\n' "$built" | wc -l) of the groups were built"
# shellcheck disable=SC2086
python3 -I "$tmp/parts.py" "$ridgunc" ${STABLE:+"$STABLE"} $built > "$tmp/parts.txt" || bad=1
cat "$tmp/parts.txt"
grep -q '^FAIL' "$tmp/parts.txt" && bad=1
said=$(cat "$tmp"/*.said)
if [ -z "$said" ]; then ok "linker: the builds print nothing"; else no "linker: a build prints: $(printf '%s\n' "$said" | head -3)"; fi
if grep -rn 'no-warn' src/main/ridgun --include=*.ridgun | grep -v x86rt > "$tmp/quiet"; then no "linker: an option silences it: $(head -1 "$tmp/quiet")"; else ok "linker: no option silences it"; fi
# a byte written where a program may not
sh src/main/runtime/build-linux-x86_64.sh "$tmp/rt.o" > /dev/null && llc -O2 -filetype=obj tests/runtime/rights.ll -o "$tmp/rights.o" || no "writes: the program is not built"
written() { ld -T tests/runtime/program.lds --defsym="rights_place=$1" "$tmp/rights.o" "$tmp/rt.o" -o "$tmp/rights" && timeout 20 "$tmp/rights" > "$tmp/out" 2>&1; echo $?; }
for place in rights_constant rg_program_main; do
  status=$(written $place 2>/dev/null)
  if [ "$status" != 0 ] && ! grep -q '^written' "$tmp/out" && grep -q 'no right to it' "$tmp/out"; then ok "writes $place: stopped, status $status"; else no "writes $place: status $status, $(head -c 200 "$tmp/out")"; fi
done
status=$(written rights_data 2>/dev/null)
if [ "$status" = 0 ] && grep -q '^written' "$tmp/out"; then ok "writes rights_data: goes through"; else no "writes rights_data: status $status, $(head -c 200 "$tmp/out")"; fi
# the memory of a running program with threads
cat > "$tmp/threads.ridgun" <<'R'
fn :: held Int => Int
      held n =
        sys sleep ms 200 -> ()
        n

fn :: main => ()
      main =
        || held 1 -> a
        || held 2 -> b
        || held 3 -> c
        m = read file "/proc/self/maps"
        echo (a + b + c)
        echo m
R
if timeout 60 "$ridgunc" build "$tmp/threads.ridgun" -o "$tmp/threads" --quiet > "$tmp/out" 2>&1 && timeout 20 "$tmp/threads" > "$tmp/maps" 2>&1; then
  if grep -q ' rw-p ' "$tmp/maps" && ! grep -q '^[0-9a-f-]* .wx' "$tmp/maps"; then ok "memory: $(grep -c '^[0-9a-f]*-' "$tmp/maps") lines, none written and run"; else no "memory: $(grep '^[0-9a-f-]* .wx' "$tmp/maps" | head -3)"; fi
else
  no "memory: $(head -c 300 "$tmp/out")"
fi
exit $bad
