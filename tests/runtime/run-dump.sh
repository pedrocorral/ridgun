#!/bin/sh
# @tests TS-COMP-059
# aspect: result, errors, neighbours, speed, memory, context
# `ridgunc dump --stage N FILE` (01 §7, T1; 08 step 1f): the file read to stage N and printed by
# the printer of its type, then its diagnostics, sorted, once.
#   result:    stage 2 prints S, each node followed by the bytes of its span, then the places of
#              the comments; stage 3b prints the rows of every file the entry reaches, one a line
#              with its number, module, owner, facts, body, what is written, its section and its
#              place, then the sections with their imports and exports; stage 3c prints the scope
#              of each section, its tiers and the words of its modules; stage 3d prints the
#              signature of each row of the files, its template, its types, the type of a part;
#              stage 4 prints N, the function of each row of a function: its parameters, its
#              clauses as the arms of one match, its locals and nodes numbered, and the verifier of
#              N finds no fault in any function of the files, the prelude's included;
#   errors:    a file with a fault prints its tree and the diagnostic at its line and column, with
#              status 1; a stage that has no dump is refused with the stages that have one, and a
#              line without its stage or file is refused, each with status 2; at stage 4 a name
#              no scope reads is said at its place, the function printed with an error node there,
#              status 1;
#   neighbours: a file with no comment prints the line of the comments empty; at stage 3b the rows
#              of the built-ins come first, row 0 their module, then those of the prelude (file 0);
#              a type declared twice at stage 3b is said with a note at the first, status 1, and a
#              file that is not there is refused with status 2; a row of a type holds its form,
#              `Tensor` and `Tensor_GPU` of the registry shaped, a `type Tensor` of the program plain;
#              the numbers and the forms of the constructors the runtime is built with
#              (src/main/runtime/core/repr.ll) are, byte for byte, those the compiler writes a
#              program with (`dump --stage repr`);
#   speed:     n lines of items are dumped (stage 2, 3b, 4) in time that grows as n, from n = 4 000
#              (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second step under 2.4
#              times the first); 10 000 lines more give as many items more; one body that grows,
#              by the same rule: a list of n tuples of a number, a text and a list of two numbers
#              at stages 5 and 8, and a function of n literal clauses at stage 6 (FINDINGS E475,
#              E476: walks that copied what they gathered); a body of n lets, each inside the one
#              before, a tree as deep as it is long, at stages 5 and 8 (the walk family, 09 §2:
#              FINDINGS E498);
#   memory:    the peak resident memory, by the same rule, from n = 20 000 (runs of seconds, where a
#              structure that grows by doubling leaves even steps), read when the run ends;
#   context:   every source of the reader of step 1 (front/read) is dumped with status 0, and every
#              source of front/meaning at stage 3b.
# Run from the repository root:  sh tests/runtime/run-dump.sh     RIDGUNC=/path/to/ridgunc
set -u
ulimit -v 6000000
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/dump.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0
ok() { echo "ok    dump: $1"; }
bad() { echo "FAIL  dump: $1"; failed=1; }
. "$PWD/tests/runtime/growth.sh"

# result
printf 't x =  f x[1]\n-- c\n' > "$tmp/a.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 2 a.ridgun 2>&1); rc=$?
want='{(t@0-1 x@2-3)@0-3 = (f@7-8 x@9-10@[(#1@11-12)@11-12]@9-13)@7-13}@0-13
-- comments @14-18'
if [ "$rc" -eq 0 ] && [ "$got" = "$want" ]; then ok "stage 2 prints S with the place of each node and of each comment"; else bad "stage 2 of a clause with an index and a comment: status $rc, got '$got'"; fi

printf 'module :: shapes\ntype Shape = Circle Real | Square Real\nfn :: area Shape => Real\n      area (Circle r) =  r * r\n      area (Square s) =  s * s\n' > "$tmp/shapes.ridgun"
printf 'import shapes\ntype Pair = Pair Int Int\nfn :: main => ()\n      main =  echo "{area (Circle 1.0)}"\n' > "$tmp/m.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3b m.ridgun 2>&1); rc=$?
mine=$(printf '%s\n' "$got" | grep ' @[12]:')
m=$(printf '%s\n' "$mine" | sed -n 's/^#\([0-9]*\) module main .*/\1/p'); m=${m:-0}; t=$((m + 1)); s=$((m + 4)); h=$((m + 5))
c=$(printf '%s\n' "$mine" | sed -n 's/^#[0-9]* module main .* section \([0-9]*\) .*/\1/p'); c=${c:-0}; d=$((c + 2))
want="#$m module main in main#$m section $c @1:0-0
#$t type Pair in main#$m section $c @1:14-38
#$((m + 2)) ctor Pair in main#$m of Pair#$t parts 2 section $c @1:26-38
#$((m + 3)) fn main in main#$m items 1 section $c @1:39-96
#$s module shapes in shapes#$s section $((c + 1)) @2:0-0
#$h type Shape in shapes#$s section $d @2:17-55
#$((m + 6)) ctor Circle in shapes#$s of Shape#$h parts 1 section $d @2:30-41
#$((m + 7)) ctor Square in shapes#$s of Shape#$h parts 1 section $d @2:44-55
#$((m + 8)) fn area _ in shapes#$s items 1 section $d @2:56-142"
secs=$(printf '%s\n' "$got" | grep '^section [0-9]* @[12] ')
wsecs="section $c @1 in main#$m import shapes @0
section $((c + 1)) @2 in shapes#$s
section $d @2 in shapes#$s lined"
if [ "$rc" -eq 0 ] && [ "$mine" = "$want" ] && [ "$secs" = "$wsecs" ]; then ok "stage 3b prints the rows of the entry and of the file it imports, each with its section and its place, then the sections with their imports"; else bad "stage 3b of two files: status $rc, got '$mine' '$secs'"; fi

scopes=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3c m.ridgun 2>&1); rc=$?
mine=$(printf '%s\n' "$scopes" | grep "^scope $c: ")
case $mine in "scope $c: own main#$m; direct shapes#$s; exported ; builtin #0, prelude#"*"; words main=main#$m, shapes=shapes#$s") said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 0 ] && [ "$said" -eq 1 ]; then ok "stage 3c prints the scope of each section: its tiers and the words of its modules"; else bad "stage 3c of two files: status $rc, got '$mine'"; fi

signed=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3d m.ridgun 2>&1); rc=$?
mine=$(printf '%s\n' "$signed" | awk -v m="$m" '{ n = substr($1, 2) + 0 } substr($1, 1, 1) == "#" && n >= m')
want="#$t Pair: => Pair
#$((m + 2)) Pair _ _: Int Int => Pair of Pair#$t
#$((m + 3)) main: => ()
#$h Shape: => Shape
#$((m + 6)) Circle _: Real => Shape of Shape#$h
#$((m + 7)) Square _: Real => Shape of Shape#$h
#$((m + 8)) area _: Shape => Real"
if [ "$rc" -eq 0 ] && [ "$mine" = "$want" ]; then ok "stage 3d prints the signature of each row of the files: its template with a hole for each parameter, its types, the type of each part"; else bad "stage 3d of two files: status $rc, got '$mine'"; fi

printf 'type Opt = Nope | Has Int\n\nfn :: probe Opt Int => Int\n      probe Nope n =  n\n      probe (Has x) n =  x + n\n\nfn :: twice Int => Int\n      twice n =\n        a = n + 1\n        (x => x + a) n\n' > "$tmp/f4.ridgun"
n4=$(cd "$tmp" && timeout 60 "$ridgunc" dump --stage 4 f4.ridgun 2>&1)
mine=$(printf '%s\n' "$n4" | grep '^fn \(probe\|twice\) ' | sed 's/[#@][0-9-]*//g')
want='fn probe _ _ (l0 l1) locals 5 = (match [ (var l0)^1 (var l1)^2] (arm (Nope) l2 => (var l2)^3) (arm (Has l3) l4 => (call _ + _ (var l3)^5 (var l4)^6)^4))^0
fn twice _ (l0) locals 4 = (match [ (var l0)^1] (arm l1 => (let l2 (call _ + _ (var l1)^4 (lit 1)^5)^3 (apply (lambda l3 (call _ + _ (var l3)^9 (var l2)^10)^8)^7 (var l1)^11)^6)^2))^0'
if [ "$mine" = "$want" ]; then ok "stage 4 prints the function of each row of a function: its parameters, its clauses as the arms of one match, its locals and nodes numbered in the order of the walk"; else bad "stage 4 of two functions: got '$mine'"; fi
nfn=$(printf '%s\n' "$n4" | grep -c '^fn ')
nv=$(printf '%s\n' "$n4" | grep -c 'is used where no binding\|is bound twice in the function\|is not one of the [0-9]* locals\|is not a row of the table\|node number [0-9]* is given twice\|the node numbers are not 0 to n - 1')
if [ "$nfn" -gt 2 ] && [ "$nv" -eq 0 ]; then ok "stage 4: the verifier of N finds no fault in the $nfn functions of the file and of the prelude"; else bad "stage 4: $nv faults of the verifier in $nfn functions"; fi

# neighbours
first=$(printf '%s\n' "$got" | sed -n 1p); prel=$(printf '%s\n' "$got" | grep -m1 ' @0:' | grep -v ' in #0 ')
if [ "$first" = "#0 module  in #0 section 0 @0:0-0" ] && [ -z "$prel" ]; then ok "stage 3b prints the rows of the built-ins first, row 0 their module"; else bad "stage 3b: the first row is '$first', a row of the prelude stands before the built-ins: '$prel'"; fi
printf 'type Tw = Aa\ntype Un = Bb\ntype Tw = Cc\n' > "$tmp/twice.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3b twice.ridgun 2>&1); rc=$?
case $got in *"twice.ridgun:3:1"*"the type 'Tw' is declared twice in this module"*"note at twice.ridgun:1:1"*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 1 ] && [ "$said" -eq 1 ] && [ "$(printf '%s\n' "$got" | grep -c ' @1:')" -eq 5 ]; then ok "stage 3b says a type declared twice at the second, with a note at the first, and makes no row of it; status 1"; else bad "a type declared twice at stage 3b: status $rc, got '$(printf '%s\n' "$got" | grep -v ' @0:')'"; fi
printf 'type Tensor = Tensor [Real]\nfn :: main => ()\n      main =  ()\n' > "$tmp/own.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3b own.ridgun 2>&1); rc=$?
shaped=$(printf '%s\n' "$got" | grep -c ' in #0 spelled Tensor\(_GPU\)\? shaped '); mine=$(printf '%s\n' "$got" | grep ' type Tensor in main#' | grep -c shaped)
if [ "$rc" -eq 0 ] && [ "$shaped" -eq 2 ] && [ "$mine" -eq 0 ]; then ok "stage 3b writes the form in the row: Tensor and Tensor_GPU of the registry shaped, a type Tensor of the program plain"; else bad "the form of the rows at stage 3b: $shaped shaped rows of the registry, $mine of the program, status $rc"; fi
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3b none.ridgun 2>&1); rc=$?
if [ "$rc" -eq 2 ] && [ "$got" = "[ridgunc dump] Error: the file is not there" ]; then ok "a file that is not there is refused, status 2"; else bad "a file that is not there: status $rc, got '$got'"; fi
printf 't =  1\n' > "$tmp/n.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 2 n.ridgun 2>&1); rc=$?
if [ "$rc" -eq 0 ] && [ "$got" = '{(t@0-1)@0-1 = (#1@5-6)@5-6}@0-6
-- comments' ]; then ok "a file with no comment prints the line of the comments empty"; else bad "a file with no comment: status $rc, got '$got'"; fi

# errors
printf 't =  (a\n' > "$tmp/b.ridgun"
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 2 b.ridgun 2>&1); rc=$?
# FR-COMP-041 point 10: a group the line leaves open is said at its opener, with what came.
case $got in *"syntax error at b.ridgun:1:6: the '(' is not closed: the line ends before its ')'"*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 1 ] && [ "$said" -eq 1 ]; then ok "a file with a fault prints the diagnostic at its line and column, with status 1"; else bad "a group never closed: status $rc, got '$got'"; fi
# No name of the scope reads from `nothere` on, so the words from it are one error node, not an
# application of one (FINDINGS E488).
printf 'fn :: lost Int => Int\n      lost n =  nothere n\n' > "$tmp/e4.ridgun"
got=$(cd "$tmp" && timeout 60 "$ridgunc" dump --stage 4 e4.ridgun 2>&1); rc=$?
mine=$(printf '%s\n' "$got" | grep '^fn lost' | sed 's/[#@][0-9-]*//g')
case $got in *"visibility error at e4.ridgun:2:17: no name of the scope reads from 'nothere' here"*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 1 ] && [ "$said" -eq 1 ] && [ "$mine" = 'fn lost _ (l0) locals 2 = (match [ (var l0)^1] (arm l1 => (error)^2))^0' ]; then ok "stage 4 says a name no scope reads at its place and prints the function with an error node there, status 1"; else bad "a name no scope reads at stage 4: status $rc, got '$mine' $(printf '%s\n' "$got" | grep -v '^fn ' | grep -v 'builders of 04')"; fi
# Stage 3 has no dump of its own (its parts 3b, 3c and 3d have); every stage from 4 to 10 has one
# (FINDINGS E488: the check asked for stage 9 after stage 9 had its dump).
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump --stage 3 a.ridgun 2>&1); rc=$?
case $got in *'stage 3 has no dump; the stages that have one: 2, 3b, 3c, 3d, 4'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 2 ] && [ "$said" -eq 1 ]; then ok "a stage with no dump is refused with the stages that have one, status 2"; else bad "stage 3: status $rc, got '$got'"; fi
got=$(cd "$tmp" && timeout 20 "$ridgunc" dump a.ridgun 2>&1); rc=$?
case $got in *'ridgunc dump --stage <n> <file.ridgun>'*) said=1 ;; *) said=0 ;; esac
if [ "$rc" -eq 2 ] && [ "$said" -eq 1 ]; then ok "a line without its stage is refused with the form of the command, status 2"; else bad "no stage: status $rc, got '$got'"; fi

# neighbours: an entry of the runtime that has no work for a target stops the program with its own name, as a program writes it
awk '/^@rg_lack_/ { n = $1; sub(/^@/, "", n); v = $0; sub(/^[^"]*"/, "", v); sub(/"$/, "", v); told[n] = v }
  /^define / { name = $0; sub(/^[^@]*@rg_/, "", name); sub(/\(.*/, "", name); gsub(/_/, " ", name) }
  /call void @rg_no_builtin\(/ { k = $0; sub(/.*ptr @/, "", k); sub(/,.*/, "", k); n = $0; sub(/.* /, "", n); sub(/\)/, "", n); many++
    if (told[k] != name || length(name) != n + 0) { print name " says it is " told[k]; wrong++ } }
  END { print many + 0 " told"; exit many == 0 || wrong > 0 }' src/main/runtime/core/entries.ll > "$tmp/told" 2>&1; rc=$?
if [ "$rc" -eq 0 ]; then ok "each entry with no work for a target says its own name: $(tail -n 1 "$tmp/told")"; else bad "entries of the runtime say another name: $(cat "$tmp/told")"; fi
# neighbours: a switch of LLVM takes numbers alone, so the runtime writes those of the kinds of block (`%t`, `%ta`) by hand: these
got=$(sed -n 's/^define i64 @rg_repr_\([a-z]*\)_tag() .*ret i64 \([0-9]*\) }/\1 \2/p' src/main/runtime/core/repr.ll | sort | tr '\n' ' ')
want='closure 6 ctor 4 list 2 number 0 tensor 5 text 1 tuple 3 '
if [ "$got" = "$want" ]; then ok "the kinds of block have the numbers the switches of the runtime are written with"; else bad "the kinds of block are '$got' and the switches of the runtime are written for '$want': $(grep -n 'switch i64 %ta\{0,1\},' src/main/runtime/core/*.ll)"; fi

# neighbours: the table the runtime is built with
printf 'fn :: main => ()\n      main =  echo 1\n' > "$tmp/one.ridgun"
(cd "$tmp" && timeout 60 "$ridgunc" dump --stage repr one.ridgun) > "$tmp/repr.ll" 2> "$tmp/repr.err"; rc=$?
if [ "$rc" -eq 0 ] && first=$(diff src/main/runtime/core/repr.ll "$tmp/repr.ll" 2>&1); then ok "core/repr.ll of the runtime is the table this compiler writes"; else bad "core/repr.ll is not what 'dump --stage repr' writes (status $rc): $(printf '%s' "$first") $(cat "$tmp/repr.err")"; fi

# context
n=0; bads=""
for f in src/main/ridgun/lib/front/read/*.ridgun; do
  n=$((n + 1))
  timeout 60 "$ridgunc" dump --stage 2 "$f" > "$tmp/ctx.txt" 2>&1 || bads="$bads $f"
done
if [ "$n" -gt 0 ] && [ -z "$bads" ]; then ok "the $n sources of front/read are dumped with status 0"; else bad "sources of front/read dumped with a fault:$bads"; fi
n=0; bads=""
for f in src/main/ridgun/lib/front/meaning/*.ridgun; do
  n=$((n + 1))
  timeout 60 "$ridgunc" dump --stage 3b "$f" > "$tmp/ctx.txt" 2>&1 || bads="$bads $f"
done
if [ "$n" -gt 0 ] && [ -z "$bads" ]; then ok "the $n sources of front/meaning are dumped at stage 3b with status 0"; else bad "sources of front/meaning dumped at stage 3b with a fault:$bads"; fi

# speed and memory: n lines, five to an item.
lines() {
  awk -v n="$1" 'BEGIN { print "fn :: g Int => String"; print "      g n =  int to str n"; for (i = 1; i <= n / 5; i++) {
    print "-- item " i
    print "fn :: f" i " Int => String"
    print "      f" i " x ="
    print "        y = x + " i
    print "        \"v{y} w\" + (g y)" } }' > "$tmp/l$1.ridgun"
}
items() { grep -o '{fn::' | wc -l; }
for k in 10000 20000 30000; do lines $k; done
a=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l10000.ridgun" | items)
b=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l20000.ridgun" | items)
c=$(timeout 120 "$ridgunc" dump --stage 2 "$tmp/l30000.ridgun" | items)
if [ "$a" -gt 0 ] && [ $((c - b)) -eq $((b - a)) ] && [ "$b" -gt "$a" ]; then ok "lines: $a, $b and $c items at 10 000, 20 000 and 30 000"; else bad "result: 10 000 gave $a items, 20 000 gave $b, 30 000 gave $c (growing by one step)"; fi
# The input of a size is made where that size is measured, before the run: `grows` asks for sizes
# between the doublings (four a doubling for memory), and a run of a file not there would be the
# measure of a refusal (ASSUMPTIONS A107).
made() { [ -f "$tmp/l$1.ridgun" ] || lines "$1"; }
each() { made "$1"; exec $under "$ridgunc" dump --stage 2 "$tmp/l$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "lines, instructions: $grown"; else bad "speed of lines, in instructions: $grown"; fi
if grows "peak_kb each" 20000 4096 4; then ok "lines, peak in KB: $grown"; else bad "memory of lines, in KB: $grown"; fi
each() { made "$1"; exec $under "$ridgunc" dump --stage 3b "$tmp/l$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 3b, instructions: $grown"; else bad "speed of stage 3b, in instructions: $grown"; fi
if grows "peak_kb each" 20000 4096 4; then ok "stage 3b, peak in KB: $grown"; else bad "memory of stage 3b, in KB: $grown"; fi
each() { made "$1"; exec $under "$ridgunc" dump --stage 4 "$tmp/l$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 4, instructions: $grown"; else bad "speed of stage 4, in instructions: $grown"; fi
if grows "peak_kb each" 20000 4096 4; then ok "stage 4, peak in KB: $grown"; else bad "memory of stage 4, in KB: $grown"; fi
# One body that grows: the walks of stages 5 to 8 over a wide tree and over the arms of one match.
tuples() { awk -v n="$1" 'BEGIN { printf "fn :: main => ()\n      main =\n        xs = ["; for (i = 0; i < n; i++) printf (i ? ", (%d, \"t\", [%d, %d])" : "(%d, \"t\", [%d, %d])"), i, i, i; printf "]\n        echo (list len xs)\n" }' > "$tmp/t$1.ridgun"; }
clauses() { awk -v n="$1" 'BEGIN { printf "fn :: pick Int => Int\n"; for (i = 0; i < n; i++) printf "      pick %d =  %d\n", i, i + 1; printf "      pick k =  k\n\nfn :: main => ()\n      main =  echo (pick 3)\n" }' > "$tmp/c$1.ridgun"; }
each() { [ -f "$tmp/t$1.ridgun" ] || tuples "$1"; exec $under "$ridgunc" dump --stage 5 "$tmp/t$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 5 of a list of n tuples, instructions: $grown"; else bad "speed of stage 5 on a list of n tuples, in instructions: $grown"; fi
each() { [ -f "$tmp/t$1.ridgun" ] || tuples "$1"; exec $under "$ridgunc" dump --stage 8 "$tmp/t$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 8 of a list of n tuples, instructions: $grown"; else bad "speed of stage 8 on a list of n tuples, in instructions: $grown"; fi
each() { [ -f "$tmp/c$1.ridgun" ] || clauses "$1"; exec $under "$ridgunc" dump --stage 6 "$tmp/c$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 6 of n literal clauses, instructions: $grown"; else bad "speed of stage 6 on n literal clauses, in instructions: $grown"; fi
# A deep tree: n lets, each the rest of the one before.
lets() { awk -v n="$1" 'BEGIN { printf "fn :: main => ()\n      main =\n        a0 = 0\n"; for (i = 1; i <= n; i++) printf "        a%d = a%d + %d\n", i, i - 1, i; printf "        echo a%d\n", n }' > "$tmp/d$1.ridgun"; }
each() { [ -f "$tmp/d$1.ridgun" ] || lets "$1"; exec $under "$ridgunc" dump --stage 5 "$tmp/d$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 5 of n lets, instructions: $grown"; else bad "speed of stage 5 on n lets, in instructions: $grown"; fi
each() { [ -f "$tmp/d$1.ridgun" ] || lets "$1"; exec $under "$ridgunc" dump --stage 8 "$tmp/d$1.ridgun"; }
if grows "instructions each" 4000 500000000; then ok "stage 8 of n lets, instructions: $grown"; else bad "speed of stage 8 on n lets, in instructions: $grown"; fi

[ "$failed" -eq 0 ] && echo "ok    ridgunc dump prints a file read to a stage by the printer of its type"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
