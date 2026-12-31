#!/bin/sh
# @tests TS-COMP-086
# aspect: result, neighbours
# The names of a program in its file, for a tool that measures it or shows its state (`nm`, `perf report`): a program by each generator of
# machine code for x86-64.
#   result:     every function and every datum of the runtime the program reaches is in the file under its name, with the kind and the bytes the
#               object of the runtime gives it; what it does not reach is not there (07, a program holds the sections it reaches): this one
#               starts no program and makes no folder; the functions of the program are there; from the first function to the last no byte of the code is outside one, but fewer than 128
#               between two (the start of a line of the cache, and the words of marks before the code of a function value); each name lies in
#               its section.
#   neighbours: no part the system loads reaches the names, and the program without them ends the same.
# Run from the repository root:  RIDGUN=<ridgunc> sh tests/runtime/run-image-names.sh      ends with 77 when nm or readelf is not here
set -u
ulimit -v 6000000
ridgunc=$(readlink -f "${RIDGUN:-bin/ridgunc}")
for t in nm readelf; do command -v $t > /dev/null 2>&1 || { echo "not run  the names of an image: $t is not here"; exit 77; }; done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/p.ridgun" <<'P'
type Shape = Round Int | Square Int

fn :: area Shape => Int
      area (Round r) =  3 * r * r
      area (Square s) =  s * s

fn :: main => ()
      main =
        k = list len (cli args)
        echo "{[Round 2, Square 3] map (s => (area s) + k)}"
P
sh src/main/runtime/build-linux.sh x86_64 "$tmp/rt.o" > /dev/null || { echo "FAIL  the runtime is not built"; exit 1; }
failed=0
fault() { echo "FAIL  $1"; failed=1; }
# A name is said with its bytes and its kind: `t` for all of code, `d` for the rest, as the link lays data of an object by what it is.
named() { nm -S --defined-only "$1" | awk 'NF == 4 { k = tolower($3); print $4, $2, k == "t" ? "code" : "data" }' | sort; }
named "$tmp/rt.o" > "$tmp/runtime.names"
[ "$(wc -l < "$tmp/runtime.names")" -gt 100 ] || fault "the object of the runtime names $(wc -l < "$tmp/runtime.names") things: too few to ask anything"
for target in x86_64-linux x86_64-elf; do
  if ! RIDGUN_NO_CACHE=1 timeout 120 "$ridgunc" build "$tmp/p.ridgun" --target "$target" -o "$tmp/p" --quiet > "$tmp/told" 2>&1; then fault "$target: not built"; cat "$tmp/told"; continue; fi
  said=$("$tmp/p" one)
  named "$tmp/p" > "$tmp/names"
  # Of the names of the file, those the runtime has too, and of these the ones it has otherwise.
  awk 'NR == FNR { of[$1] = 1; next } $1 in of' "$tmp/runtime.names" "$tmp/names" > "$tmp/held"
  comm -13 "$tmp/runtime.names" "$tmp/held" > "$tmp/other"
  echo "$target: $(wc -l < "$tmp/names") names with bytes, $(wc -l < "$tmp/held") of the $(wc -l < "$tmp/runtime.names") of the runtime, $(grep -c '^rg_p_' "$tmp/names") functions of the program"
  [ -s "$tmp/other" ] && { fault "$target: $(wc -l < "$tmp/other") names of the runtime are in the program with another kind or other bytes:"; cat "$tmp/other"; }
  grep -q "^_start " "$tmp/names" || fault "$target: the start of the program has no name in its file"
  for name in rg_sys_execve rg_sys_mkdir; do
    grep -q "^$name " "$tmp/runtime.names" || fault "the runtime has no $name: name here another function this program does not use"
    grep -q "^$name " "$tmp/names" && fault "$target: the program holds $name, which nothing in it reaches"
  done
  [ "$(grep -c '^rg_p_' "$tmp/names")" -ge 1 ] || fault "$target: no function of the program is named"
  # The section of the code, then every function by its address: `from` is where the code named so far ends.
  readelf -SW "$tmp/p" | sed 's/^ *\[ *//; s/\]//' > "$tmp/sections"
  nm -n -S --defined-only "$tmp/p" > "$tmp/by_place"
  python3 -I - "$tmp/sections" "$tmp/by_place" "$target" <<'C' || failed=1
import sys
sections, names, target = sys.argv[1:]
held = {}
for l in open(sections):
    f = l.split()
    if len(f) > 6 and f[1].startswith('.') and f[0].isdigit(): held[f[1]] = (int(f[3], 16), int(f[5], 16))
bad = 0
def fault(why):
    global bad
    bad = 1; print("FAIL ", target + ":", why)
for s in ('.text', '.rodata', '.data', '.bss', '.symtab', '.strtab', '.shstrtab'):
    if s not in held: fault("no section " + s)
if bad: sys.exit(1)
code = []
for l in open(names):
    f = l.split()
    if len(f) != 4: continue
    at, size, kind = int(f[0], 16), int(f[1], 16), f[2].lower()
    s = {'t': '.text', 'r': '.rodata', 'd': '.data', 'b': '.bss'}.get(kind)
    if s is None: fault("%s is of the kind %s" % (f[3], f[2])); continue
    start, n = held[s]
    if at < start or at + size > start + n: fault("%s, %d bytes at %x, is not in %s" % (f[3], size, at, s))
    if kind == 't': code.append((at, size, f[3]))
start, n = held['.text']
reached, before, widest = start, 'the start of the code', 0
for at, size, name in sorted(code):
    if at - reached >= 128: fault("%d bytes of code between %s and %s have no name" % (at - reached, before, name))
    widest = max(widest, at - reached)
    if at + size > reached: reached, before = at + size, name
if start + n - reached >= 128: fault("%d bytes of code after %s have no name" % (start + n - reached, before))
print("%s: %d functions over %d bytes of code; the widest gap between two is %d" % (target, len(code), n, max(widest, start + n - reached)))
sys.exit(bad)
C
  # The end in the file of the last part the system loads; the program cut there still runs.
  end=$(readelf -lW "$tmp/p" | awk '$1 == "LOAD" { print $2, $5 }' | while read -r at size; do echo $((at + size)); done | sort -n | tail -n 1)
  from=$(python3 -I -c 'import sys
print(min(int(f[4], 16) for f in (l.split() for l in open(sys.argv[1])) if len(f) > 6 and f[1] in (".symtab", ".strtab", ".shstrtab")))' "$tmp/sections")
  [ "$from" -ge "$end" ] || fault "$target: the names start at byte $from, inside what the system loads, which ends at $end"
  head -c "$end" "$tmp/p" > "$tmp/cut"; chmod +x "$tmp/cut"
  [ "$("$tmp/cut" one)" = "$said" ] && [ -n "$said" ] || fault "$target: without its names the program says something else"
done
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
