#!/bin/sh
# @tests TS-COMP-047
# aspect: context, errors, neighbours
# The names of the design and those of the code (docs/compiler/design/09-composition.md §9, K6, K7 and K8), by tests/runtime/design_names.py,
# with the known differences held by tests/runtime/known.py:
#   context:    each function of the compose.ridgun of a stage is in the tree of its design file, each leaf that a file of joins calls, of
#               its stage or of another, has its contract, each leaf with a contract is called in a unit, and each name of the design is one that stands there;
#   errors:     a tree of files of its own, right first, then broken in one place at a time: each breach is said by its rule and its name;
#               the same for the list of the known differences (tests/known-names.txt), which only grows shorter;
#   neighbours: a parameter with the name of a leaf is no call of it; a line of the design that cannot be read is said and not passed over.
# Reads text only, and the history of the list; no compiler. Run from the repository root:  sh tests/runtime/run-design-names.sh
set -u
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests; mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/names.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0; here=$PWD/tests/runtime
stages=$(grep -oE '\("[a-z]+/[a-z]+", \[' "$here/design_names.py" | cut -d '"' -f 2); [ -n "$stages" ] || exit 1  # the folders of the stages, as that script has them
kinds=$(python3 -I "$here/design_names.py" --kinds); [ -n "$kinds" ] || exit 1  # the sides a difference can be of
names() { found=$(timeout 60 python3 -I "$here/design_names.py" "$1") || return 2; printf '%s\n' "$found" | timeout 60 python3 -I "$here/known.py" "$1" tests/known-names.txt $kinds 2>&1; }  # names ROOT
small() {  # a stage of one combiner and two leaves, with their unit, the other stages empty
  rm -rf "$tmp/t"; for p in $stages; do mkdir -p "$tmp/t/src/main/ridgun/lib/$p"; : > "$tmp/t/src/main/ridgun/lib/$p/compose.ridgun"; done
  mkdir -p "$tmp/t/docs/compiler/design"; for f in 10-compose-names 11-compose-types 12-compose-checks 13-compose-middle 15-compose-front; do : > "$tmp/t/docs/compiler/design/$f.md"; done
  code=$tmp/t/src/main/ridgun/lib/back/lir; doc=$tmp/t/docs/compiler/design/14-compose-back.md
  printf 'import back.lir.layout\n\nfn :: to words [Int] => [Int]\n      to words xs =  sizes of (kept xs)\n\nfn :: kept [Int] => [Int]\n      kept width =  width\n' > "$code/compose.ridgun"
  printf 'fn :: sizes of [Int] => [Int]\n      sizes of xs =  xs\n\nfn :: width [Int] => Int\n      width xs =  1\n' > "$code/layout.ridgun"
  printf '## 4. The tree\n```\nto words                 line\n├─ kept                  choose\n└─ sizes of      L\n```\n| Leaf | Takes |\n|---|---|\n| `sizes of` | a list |\n' > "$doc"
  unit=$tmp/t/src/test/ridgun/first.ridgun; mkdir -p "$tmp/t/src/test/ridgun"; rm -f "$tmp/t/src/test/ridgun/"*
  printf 'import back.lir.layout\n\nfn :: main => ()\n      main =  echo (sizes of (kept [1]))\n' > "$unit"
  printf '| E1 | here | what | open |\n' > "$tmp/t/docs/compiler/FINDINGS.md"
}
asked() {  # asked <what> <the line expected, or nothing>
  got=$(names "$tmp/t"); rc=$?
  if [ -z "$2" ] && [ "$rc" -eq 0 ]; then echo "ok    design names: $1"
  elif [ -n "$2" ] && [ "$rc" -eq 1 ] && [ "$(printf '%s\n' "$got" | grep -cF -- "$2")" -eq 1 ] && [ "$(printf '%s\n' "$got" | grep -c .)" -eq 1 ]; then echo "ok    design names: $1"
  else echo "FAIL  design names: $1: status $rc, expected '$2', got: $got"; failed=1; fi
}
small; asked "a stage that is as its design says passes; a parameter named as a leaf is no call" ""
small; printf '## 4. The trees\n```\nto words                 line: kept → sizes of L\nkept                     choose\n```\n| Leaf | Takes |\n|---|---|\n| `sizes of` | a list |\n' > "$doc"; asked "a tree of joins with nothing drawn under them is read" ""
small; printf '\n**Inside the leaf**:\n```\nkept                     line\n└─ held                  choose\n```\n' >> "$doc"; asked "what is drawn inside a leaf is no tree of joins" ""
sed -i '/^\*\*Inside/d' "$doc"; asked "and the same block without that line is one" 'K8  design 14-compose-back.md:13: `held`'
small; printf '## 4. The tree\n```\nto words                 line\n   kept                  choose: sizes of L\n```\n| Leaf | Takes |\n|---|---|\n| `sizes of` (`layout`) | a list |\n' > "$doc"; asked "a tree drawn by its depth alone, and a leaf with the file of the stage it stands in" ""
sed -i 's/(`layout`)/(`words`)/' "$doc"; asked "a leaf that is not in the file its row names" 'K6  design 14-compose-back.md:8: `sizes of` is not in words'
small; sed -i 's/^├─ kept/   kept/' "$doc"; got=$(names "$tmp/t"); case $got in *'a line with no branch of its own: kept'*) echo "ok    design names: a line with no branch among those that have one is said" ;; *) echo "FAIL  design names: a line with no branch passed: $got"; failed=1 ;; esac
small; sed -i '/^├─ kept/d' "$doc"; asked "a combiner with no place in the tree" 'K8  code   back/lir/compose.ridgun:6: `kept`'
small; sed -i 's/^├─ kept .*/&\n├─ laid out              line/' "$doc"; asked "a name of the tree that nobody wrote" 'K8  design 14-compose-back.md:5: `laid out`'
small; sed -i '/^| `sizes of`/d' "$doc"; asked "a leaf with no contract" 'K6  code   back/lir/layout.ridgun:1: `sizes of`'
small; sed -i 's/sizes of (kept \[1\])/kept [1]/' "$unit"; asked "a leaf with a contract that no unit calls" 'K7  code   back/lir/layout.ridgun:1: `sizes of`'
small; sed -i 's/sizes of (kept/layout.sizes of (kept/' "$unit"; asked "a leaf called with its module is called" ""
small; sed -i 's/layout/other/' "$unit"; asked "a unit that calls the name and does not import its file calls another" 'K7  code   back/lir/layout.ridgun:1: `sizes of`'
small; printf 'fn :: sizes of [Int] => [Int]\n      sizes of xs =  xs\n' >> "$unit"; asked "a unit with a function of its own of that name calls its own" 'K7  code   back/lir/layout.ridgun:1: `sizes of`'
over() {  # over <the body>: the joins of another stage, which call what stands in the files of this one
  small; far=$tmp/t/src/main/ridgun/lib/middle/opt/compose.ridgun; printf 'import back.lir.layout\n\nfn :: passed over [Int] => Int\n      passed over xs =  %s\n' "$1" > "$far"
  plan=$tmp/t/docs/compiler/design/13-compose-middle.md; printf '## 4. The tree\n```\npassed over              line: width L\n```\n| Leaf | Takes |\n|---|---|\n' > "$plan"
}
over "width xs"; asked "a leaf with no contract that the joins of another stage call" 'K6  code   back/lir/layout.ridgun:4: `width`'
echo '| `width` | a list |' >> "$doc"; asked "and one with a contract in its own stage that no unit calls" 'K7  code   back/lir/layout.ridgun:4: `width`'
sed -i 's/=  echo (/=  echo ((width [2]) + /' "$unit"; asked "and one that a unit calls" ""
over "width xs"; echo '| `width` (`back/lir/layout`) | a list |' >> "$plan"; asked "a contract written where it is called is one when it gives the file with its folder" 'K7  code   back/lir/layout.ridgun:4: `width`'
over "width told xs"; printf '\nfn :: width told [Int] => Int\n      width told xs =  2\n' >> "$far"; sed -i 's/^passed over .*/&\nwidth told               line/' "$plan"; asked "a name that begins that of a function of its own is no call" ""
small; printf 'module :: far\nfn :: kept [Int] => [Int]\n      kept xs =  sizes of xs\nfn :: far off [Int] => [Int]\n      far off xs =  xs\n' > "$code/far.ridgun"; sed -i 's/=  width$/=  far off width/' "$code/compose.ridgun"; asked "a name of a file compose.ridgun does not import is no call" ""
small; printf "\nfn :: text held => String\n      text held =  'a library\nfn :: kept two [Int] => [Int]\n      kept two xs =  xs\n'\n" >> "$code/layout.ridgun"; sed -i 's/(kept xs)/(kept two xs)/; s/^fn :: kept /fn :: kept one /; s/^      kept width/      kept one width/' "$code/compose.ridgun"; sed -i 's/^├─ kept  /├─ kept one  /' "$doc"; asked "a function written in a text of several lines is none of the file" ""
small; sed -i '/^| `sizes of`/d' "$doc"; printf '\n**Files of types of `back/lir`:** `layout`.\n' >> "$doc"; asked "a function of a file of types that the joins call is no leaf, and has no contract" ""
small; printf '\n**Files of types of `back/lir`:** `layout`.\n' >> "$doc"; asked "and one that has a contract" 'K4  design 14-compose-back.md:11: `layout` is called a file of types, and `sizes of` of it has a contract'
small; echo '| `sizes put` | a list |' >> "$doc"; asked "a contract of a leaf that is not there" 'K6  design 14-compose-back.md:10: `sizes put`'
small; echo '| `one rule` … `last rule` | a list |' >> "$doc"; got=$(names "$tmp/t"); case $got in *'UNREAD  14-compose-back.md:10'*) echo "ok    design names: a row that names what it does not write is said" ;; *) echo "FAIL  design names: a row that cannot be read passed: $got"; failed=1 ;; esac
# the list of the known ones, each with its row, in a repository of its own: a difference it holds passes, a function moved among the leaves is the same line,
# a line that is no difference any more is refused, and so is a list made longer
list=$tmp/t/tests/known-names.txt; keep() { git -C "$tmp/t" add -A && git -C "$tmp/t" -c user.name=t -c user.email=t@localhost -c core.hooksPath=/dev/null commit -qm "$1"; }
small; mkdir -p "$tmp/t/tests"; git -C "$tmp/t" init -q; sed -i '/^├─ kept/d' "$doc"; printf '# asked: %s\nE1 code back/lir: kept\n' "$kinds" > "$list"; keep first
asked "a difference of the list passes" ""
printf 'import back.lir.layout\n\nfn :: to words [Int] => [Int]\n      to words xs =  sizes of (kept xs)\n' > "$code/compose.ridgun"; printf '\nfn :: kept [Int] => [Int]\n      kept width =  width\n' >> "$code/layout.ridgun"
asked "a function moved among the leaves with no contract is the same line" ""
sed -i 's/^E1 /E2 /' "$list"; asked "a known line whose row is not in FINDINGS" 'NO ROW  code back/lir: kept: E2 is no row of FINDINGS'; sed -i 's/^E2 /E1 /' "$list"
echo '| `kept` | a list |' >> "$doc"; asked "a line of the list that is no difference any more" 'GONE    code back/lir: kept'
printf '# asked: %s\n' "$kinds" > "$list"; keep second; asked "the list without it" ""
sed -i '/^| `kept`/d' "$doc"; printf '# asked: %s\nE1 code back/lir: kept\n' "$kinds" > "$list"; asked "a list made longer, not committed" 'LONGER  code back/lir: kept: the file as it stands has it'
keep third; printf '# asked: %s\n' "$kinds" > "$list"; echo '| `kept` | a list |' >> "$doc"; keep fourth; asked "a list made longer by a commit and shortened by the next" 'LONGER  code back/lir: kept: '
# a kind first asked by a later version brings its lines with it, once; the list and the check ask the same kinds
small; mkdir -p "$tmp/t/tests"; git -C "$tmp/t" init -q; few=$(printf '%s\n' $kinds | grep -vx code | tr '\n' ' '); printf '# asked: %s\n' "$few" > "$list"; keep first
asked "a list that does not ask a kind the check asks" "KINDS   tests/known-names.txt asks"
sed -i '/^├─ kept/d' "$doc"; printf '# asked: %s\nE1 code back/lir: kept\n' "$kinds" > "$list"; asked "a kind the list first asks brings what it finds" ""
keep second; printf '# asked: %s\n' "$few" > "$list"; keep third; printf '# asked: %s\nE1 code back/lir: kept\n' "$kinds" > "$list"; asked "a kind that was asked before brings nothing" 'LONGER  code back/lir: kept: the file as it stands has it'
printf '# asked: %s\nE1 code back/lir: kept\n' "$few" > "$list"; got=$(names "$tmp/t"); case $got in *'NO KIND code back/lir: kept'*) echo "ok    design names: a line of a kind the list does not ask is said" ;; *) echo "FAIL  design names: a line of a kind the list does not ask passed: $got"; failed=1 ;; esac
found='code a: x\twords\ncode a: z\twords\nmore a: y\twords\n'; printf '# a head\n# asked: code\nE1 code a: x\nE1 code a: gone\n' > "$list"
got=$(printf "$found" | python3 -I "$here/known.py" "$tmp/t" tests/known-names.txt --write code=E1 more=E2 | tr '\n' '|')
if [ "$got" = '# a head|# asked: code more|E1 code a: x|E2 more a: y|' ]; then echo "ok    design names: a list written anew keeps what is still found, and of a kind it did not ask all that is found"; else echo "FAIL  design names: a list written anew: $got"; failed=1; fi
# the findings of the lint as the same script reads them
got=$(printf 'breaks rule K5 at src/main/ridgun/lib/front/read/compose.ridgun:3:1: `a b`, `c` call one another\nbreaks rule K3 at /x/src/main/ridgun/lib/front/read/low.ridgun:1:1: `low` is a leaf and calls `top`, which\nbreaks rule K9 at src/main/ridgun/ridgunc/main.ridgun:9:1: `take` takes, by `value`\nbreaks rule D8 at src/main/ridgun/lib/a.ridgun:1:1: a text\n' | python3 -I "$here/lint_known.py" | cut -f1 | tr '\n' '|')
if [ "$got" = 'K5 front/read: a b|K5 front/read: c|K3 front/read: low calls top|K9 ridgunc: take|' ]; then echo "ok    design names: the findings of the lint, each by its rule, its folder and its functions"; else echo "FAIL  design names: the findings of the lint: $got"; failed=1; fi
names "$PWD" || { echo "FAIL  design names: the design and the code differ in the names above"; failed=1; }
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit $failed
