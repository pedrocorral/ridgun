#!/bin/sh
# @tests TS-COMP-032
# @tests TS-COMP-012
# @tests TS-COMP-028
# @tests TS-TOOL-007
# aspect: context, result, errors, neighbours, targets
# Programs of several files: what a module sees of the others (FR-COMP-032).
# The case suite builds one file at a time, so these projects are written here,
# each in its own folder, and built with the compiler under test. A case says
# the output of the program, or a text the build error must have.
# Run from the repository root: sh tests/runtime/run-modules.sh
set -u
ridgunc=${RIDGUNC:-bin/ridgunc}
case "$ridgunc" in /*) ;; *) ridgunc="$PWD/$ridgunc" ;; esac
repo=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0

# new <case>: an empty folder for the case, and the shell is left in it.
new() {
  name=$1
  rm -rf "${tmp:?}/$name"
  mkdir -p "$tmp/$name"
  cd "$tmp/$name" || exit 1
}

# runs <text>: main.ridgun builds and prints exactly <text>.
runs() {
  if ! "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1; then
    echo "FAIL  $name: the build failed"
    cat build.log
    failed=1
    return
  fi
  got=$(./prog 2>&1)
  if [ "$got" = "$1" ]; then
    echo "ok    $name"
  else
    echo "FAIL  $name: printed '$got', expected '$1'"
    failed=1
  fi
}

# refuses <text>: main.ridgun does not build and the error has <text>.
refuses() {
  if "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1; then
    echo "FAIL  $name: it built, and the build should stop"
    failed=1
  elif grep -qF "$1" build.log; then
    echo "ok    $name"
  else
    echo "FAIL  $name: the error does not say '$1'"
    cat build.log
    failed=1
  fi
}

# ── What an import brings ────────────────────────────────────

new import_does_not_bring_what_the_module_imports
cat > inner.ridgun <<'EOF'
fn :: value Int => Int
      value n =  n + 1
EOF
cat > facade.ridgun <<'EOF'
import inner

fn :: wrap Int => Int
      wrap n =  inner value n
EOF
cat > main.ridgun <<'EOF'
import facade

fn :: main => ()
      main =  echo (value 1)
EOF
refuses "'value' is in a module this one does not import"

new export_offers_an_imported_module
cat > inner.ridgun <<'EOF'
fn :: value Int => Int
      value n =  n + 1
EOF
cat > facade.ridgun <<'EOF'
import inner
export inner
EOF
cat > main.ridgun <<'EOF'
import facade

fn :: main => ()
      main =  echo (value 41)
EOF
runs "42"

new export_of_a_module_in_a_folder
mkdir web
cat > web/router.ridgun <<'EOF'
fn :: addon Int => Int
      addon n =  n + 1
EOF
cat > admin.ridgun <<'EOF'
import web/router
export web/router
EOF
cat > main.ridgun <<'EOF'
import admin

fn :: main => ()
      main =  echo (addon 41)
EOF
runs "42"

new one_name_in_two_imported_modules_must_say_the_module
cat > left.ridgun <<'EOF'
type TableDef = TableDef Int
EOF
cat > right.ridgun <<'EOF'
type TableDef = TableDef String
EOF
cat > main.ridgun <<'EOF'
import left
import right

fn :: size of TableDef => Int
      size of (TableDef n) =  n

fn :: main => ()
      main =  echo (size of (TableDef 3))
EOF
refuses "is in more than one of the modules this one uses"

# Two imported modules of one word: the word leads to neither, in either order of the imports, and `as` tells them apart.
two_words_files() {
  mkdir -p left right
  printf 'fn :: high Int => Int\n      high n =  n + 1\n' > left/tall.ridgun
  printf 'fn :: high Int => Int\n      high n =  n + 2\n\ntype Size = Size Int\n' > right/tall.ridgun
}
new a_word_of_two_imported_modules_leads_to_neither
two_words_files
printf 'import left/tall\nimport right/tall\n\nfn :: main => ()\n      main =  echo (tall.high 1)\n' > main.ridgun
refuses "'tall' is more than one of the modules this one uses; import one of them \`as\` a word of its own"

new nor_in_the_other_order_of_the_imports
two_words_files
printf 'import right/tall\nimport left/tall\n\nfn :: main => ()\n      main =  echo (tall.high 1)\n' > main.ridgun
refuses "'tall' is more than one of the modules this one uses"

new nor_with_the_word_apart_from_the_name
two_words_files
printf 'import left/tall\nimport right/tall\n\nfn :: main => ()\n      main =  echo (tall high 1)\n' > main.ridgun
refuses "'tall' is more than one of the modules this one uses"

new nor_in_front_of_a_type
two_words_files
printf 'import left/tall\nimport right/tall\n\nfn :: told tall.Size => Int\n      told _ =  1\n\nfn :: main => ()\n      main =  echo 1\n' > main.ridgun
refuses "'tall' is more than one of the modules this one uses"

new the_bare_name_of_two_modules_of_one_word_says_as
two_words_files
printf 'import left/tall\nimport right/tall\n\nfn :: main => ()\n      main =  echo (high 1)\n' > main.ridgun
refuses "import one of them \`as\` a word of its own"

new two_modules_of_one_word_are_told_apart_by_as
two_words_files
printf 'import left/tall\nimport right/tall as far\n\nfn :: main => ()\n      main =  echo (tall.high 1) (far.high 1)\n' > main.ridgun
runs "2 3"

# The word of an import that is the module's own too is that of the import: its own names need no word.
new an_import_of_the_own_word_is_named_by_it
two_words_files
printf 'import left/tall\n\nfn :: up Int => Int\n      up n =  (tall.high n) * 10\n' > tall.ridgun
printf 'import tall\n\nfn :: main => ()\n      main =  echo (up 1)\n' > main.ridgun
runs "20"

# One module imported twice, by two paths to it, is one: its word leads to it.
new one_module_imported_twice_keeps_its_word
two_words_files
printf 'import left/tall\nimport left.tall\n\nfn :: main => ()\n      main =  echo (tall.high 1)\n' > main.ridgun
runs "2"

# ── Two files of one base name ───────────────────────────────

new two_files_of_one_name_in_two_folders_are_two_modules
mkdir px2 vk
cat > px2/db.ridgun <<'EOF'
module :: mm

fn :: px two Int => Int
      px two n   =  n + 1
EOF
cat > vault.ridgun <<'EOF'
type Sealed = sl_key: String, sl_n: Int

fn :: sealed text Sealed => String
      sealed text s =  sl_key s
EOF
cat > px2/one.ridgun <<'EOF'
module :: mm

import px2/db
import vault

fn :: px text Sealed => String
      px text s      =  sealed text s
EOF
cat > vk/db.ridgun <<'EOF'
module :: vk

type Sealed = Sealed Int

fn :: open Int => Sealed
      open n =  Sealed n
EOF
cat > adapter.ridgun <<'EOF'
import vk/db

fn :: size Int => Int
      size n =  n
EOF
cat > main.ridgun <<'EOF'
import adapter
import px2/one
import vault

fn :: main => ()
      main =  echo (px text (Sealed "k" (px two (adapter size 1))))
EOF
runs "k"

# ── A function and a record field of one name ────────────────

new function_wins_over_a_field_of_a_module_not_imported
cat > aa.ridgun <<'EOF'
module :: aa

type Tok = TkWord String | TkEnd

fn :: tk_name Tok        => String
      tk_name (TkWord w) =  w
      tk_name _          =  ""

fn :: first name [Tok] => String
      first name []    =  ""
      first name (t:_) =  tk_name t
EOF
cat > bb.ridgun <<'EOF'
module :: bb

type Task = tk_name: String, tk_size: Int

fn :: task label Task => String
      task label t    =  tk_name t
EOF
cat > main.ridgun <<'EOF'
import aa
import bb

fn :: main => ()
      main =  echo (first name [TkWord "word"]) (task label (Task "task" 1))
EOF
runs "word task"

new two_words_are_not_a_field_with_an_underscore
cat > ga.ridgun <<'EOF'
module :: ga

type Srv = v_n: Int, v_now: Int, v_name: String

fn :: srv count Srv => Int
      srv count s =  v_n s
EOF
cat > gb.ridgun <<'EOF'
module :: gb

type Big = Big Int

fn :: big one => Big
      big one =  Big 1

fn :: big int Big => Int
      big int (Big n) =  n

fn :: geometric Big Int Int Big Big => Big
      geometric v n i a b =
        | i >= n => v
        | otherwise => geometric v n (i + 1) a b

fn :: list values Big Int => Big
      list values v   n   =  geometric v n 0 big one big one
EOF
cat > main.ridgun <<'EOF'
import ga
import gb

fn :: main => ()
      main =  echo (big int (list values (Big 3) 2)) (srv count (Srv 1 2 "x"))
EOF
runs "3 1"

new words_of_a_name_among_arguments_stay_one_name
cat > ab.ridgun <<'EOF'
module :: ab

type Pool = backend: String, capabilities: Int, workers: [Int], size: Int, next: Int

fn :: new session String Int [Int] => Int
      new session name caps ags =  caps
EOF
cat > va.ridgun <<'EOF'
module :: va

import ab

fn :: vkd capabilities => Int
      vkd capabilities =  7

fn :: vkd pool Int => Pool
      vkd pool sz =
        | sz <= 0   => Pool "vonkeep" vkd capabilities [] 0 0
        | otherwise => Pool "vonkeep" vkd capabilities [sz] sz 0

fn :: vkd pool caps Int => Int
      vkd pool caps sz =  capabilities (vkd pool sz)

fn :: vkd session Int => Int
      vkd session ag =  new session "vonkeep" vkd capabilities [ag]
EOF
cat > main.ridgun <<'EOF'
import va

fn :: capabilities => String
      capabilities =  "mine"

fn :: main => ()
      main =  echo (vkd session 1) (vkd pool caps 2) capabilities
EOF
runs "7 7 mine"

# ── A library bundle that has a name of the prelude ──────────

new bundle_with_a_prelude_name_leaves_the_prelude_whole
mkdir -p .stable/deps
cat > .stable/deps/abstract.ridgunlib <<'EOF'
module :: abstract

fn :: list len [A]    => Int
      list len []     =  0
      list len (_:xs) =  10 + (list len xs)
EOF
cat > main.ridgun <<'EOF'
import abstract

fn :: main => ()
      main =  echo (list len [1, 2, 3])
EOF
runs "30"

# ── `arch ::` and `idem ::` functions of a library bundle ────
# The functions of a bundle that the program does not reach are dropped. The variants of an
# `arch ::` function and the marker of an `idem ::` function are functions no body names: they
# were dropped too, and the program ran the portable definition only (Vonkeep, 2026-11-22:
# SHA-256 of the crypto library 120 to 400 times slower in every project that had it as a
# dependency). The program must print the same and its IR must hold the processor unit.

new bundle_with_arch_and_idem_functions_keeps_their_variants
mkdir -p .stable/deps
cat > .stable/deps/groups.ridgunlib <<'EOF'
module :: groups

arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a        =  a_i + a_i
        twice a on x64 =  a_i shl 1

idem :: squares => [Int]
        squares =
          echo "making the table"
          [1, 4, 9, 16]

fn :: never used Int => Int
      never used n =  n + 1
EOF
cat > main.ridgun <<'EOF'
import groups

fn :: main => ()
      main =
        t = Tensor[U32 * 4] with 21
        echo (twice t)
        echo (list len squares) (list len squares)
EOF
runs "Tensor(shape=[4], data=[42, 42, 42, 42])
making the table
4 4"
if RIDGUN_KEEP_IR="$PWD/prog.ll" "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1 && grep -q '@rg_cpu_word' prog.ll; then
  echo "ok    $name: the choice of the processor variant is in the IR"
else
  echo "FAIL  $name: no choice of the processor variant (@rg_cpu_word) in the IR of a program whose arch function comes from a bundle"
  failed=1
fi

# ── A library function puts back an item the program took off ─
# The list is the program's, the function that puts the item back is the library's: the
# runtime gives the list back without a copy (rg_is_put_back, 1.0.64) and the result is the
# list that was. 60 000 items, 600 put-backs: a copy at each would take seconds.

new bundle_function_puts_an_item_back_on_the_list_of_the_program
mkdir -p .stable/deps
cat > .stable/deps/walker.ridgunlib <<'EOF'
module :: walker

fn :: with first Int [Int] => [Int]
      with first x rest =  [x] :: rest

fn :: total [Int] Int => Int
      total [] n =  n
      total (x:rest) n =  total rest (n + x)
EOF
cat > main.ridgun <<'EOF'
import walker

fn :: make Int [Int] => [Int]
      make n acc =
        | n <= 0 => acc
        | otherwise => make (n - 1) ([n] :: acc)

fn :: walk [Int] Int Int => Int
      walk [] _ n =  n
      walk (x:rest) k n =
        | (k % 100) == 0 => walk (after first (with first x rest)) (k + 1) (n + x)
        | otherwise => walk rest (k + 1) n

fn :: after first [Int] => [Int]
      after first (_:rest) =  rest
      after first [] =  []

fn :: main => ()
      main =
        xs = make 60000 []
        echo (walk xs 0 0) (total xs 0) (total (with first 7 xs) 0)
EOF
runs "17970600 1800030000 1800030007"

# ── The checks of a variant hold for a library too ────────────
# A variant of an `arch ::` function of a bundle, for a processor that is not one, stops the
# build of the program that takes the bundle, with the name of the operation (1.0.66).

new bundle_with_a_variant_for_another_processor_stops_the_build
mkdir -p .stable/deps
cat > .stable/deps/groups.ridgunlib <<'EOF'
module :: groups

arch :: twice Tensor[U32 * 4] => Tensor[U32 * 4]
        twice a         =  a_i + a_i
        twice a on mips =  a_i shl 1
EOF
cat > main.ridgun <<'EOF'
import groups

fn :: main => ()
      main =  echo (twice (Tensor[U32 * 4] with 21))
EOF
refuses "processor operation 'twice': a variant is for x64 or arm64, not for 'mips'"

# ── Fixes of 1.0.68, taken from a library ─────────────────────
# A function of one parameter that gives a function, called with two arguments; two functions
# of ten parameters that call each other in tail position; a record type with a name of one
# letter (since FR-COMP-045 one capital letter is a variable of types, so the record is `Rec`):
# each in a bundle, used by the program.

new bundle_functions_keep_the_fixes_of_1_0_68
mkdir -p .stable/deps
cat > .stable/deps/kit.ridgunlib <<'EOF'
module :: kit

type Rec =
  n: Int

fn :: adder Int => (Int => Int)
      adder a =  (b => a + b)

fn :: ping Int Int Int Int Int Int Int Int Int Int => Int
      ping k a b c d e f g h i =
        | k <= 0 => a + b + c + d + e + f + g + h + i
        | otherwise => pong (k - 1) (a + 1) b c d e f g h i

fn :: pong Int Int Int Int Int Int Int Int Int Int => Int
      pong k a b c d e f g h i =
        | k <= 0 => a + b + c + d + e + f + g + h + i
        | otherwise => ping (k - 1) a (b + 1) c d e f g h i
EOF
cat > main.ridgun <<'EOF'
import kit

fn :: main => ()
      main =  echo (adder 5 10) (ping 1000000 0 0 0 0 0 0 0 0 0) (n (Rec 7))
EOF
runs "15 1000000 7"

# ── Names that two modules declare (docs/compiler/FINDINGS.md B25) ──
# A type, its constructors and its fields declared with the same names in two modules: each
# module works with its own (the fields are in another order in the second one). The names
# that collide are found with a tree since 1.0.69; this case holds what they must give.

new types_constructors_and_fields_of_one_name_in_two_modules_keep_their_own
cat > left.ridgun <<'EOF'
type Shape = Round Int | Flat

type Pair = first: Int, second: Int

fn :: size Shape => Int
      size (Round r) =  r * 2
      size Flat =  0

fn :: area Int => Int
      area n =  size (Round n)

fn :: sum Int Int => Int
      sum a b =  (first (Pair a b)) + (second (Pair a b))
EOF
cat > right.ridgun <<'EOF'
type Shape = Round String | Flat

type Pair = second: Int, first: Int

fn :: text Shape => String
      text (Round s) =  s + "!"
      text Flat =  ""

fn :: name String => String
      name s =  text (Round s)

fn :: diff Int Int => Int
      diff a b =  (first (Pair a b)) - (second (Pair a b))
EOF
cat > main.ridgun <<'EOF'
import left
import right

fn :: main => ()
      main =  echo (left area 3) (right name "x") (left sum 1 2) (right diff 1 5)
EOF
runs "6 x! 3 4"

# ── The fixes of 1.0.69 through a bundle (docs/compiler/FINDINGS.md A12, B26) ──
# A function of one parameter of a bundle, held in a variable of the program and called with
# two arguments; a function of a bundle that takes a list out of a constructor and puts it
# back longer, in a loop of the program of 100 000 steps (each step copied the list).

new bundle_functions_keep_the_fixes_of_1_0_69
mkdir -p .stable/deps
cat > .stable/deps/kit.ridgunlib <<'EOF'
module :: kit

type Acc = Acc Int [Int]

fn :: adder Int => (Int => Int)
      adder a =  (b => a + b)

fn :: add new Acc Int => Acc
      add new (Acc count items) x =
        | x < 0 => Acc count items
        | otherwise => Acc (count + 1) ([x] :: items)

fn :: acc count Acc => Int
      acc count (Acc count _) =  count
EOF
cat > main.ridgun <<'EOF'
import kit

fn :: fill Int Int Acc => Acc
      fill i n acc =
        | i >= n => acc
        | otherwise => fill (i + 1) n (add new acc i)

fn :: main => ()
      main =
        k = adder
        echo (k 5 10) (acc count (fill 0 100000 (Acc 0 [])))
EOF
if timeout 20 "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1 && [ "$(timeout 3 ./prog 2>&1)" = "15 100000" ]; then
  echo "ok    $name"
else
  echo "FAIL  $name: the build failed, or the program did not print '15 100000' in 3 s"
  cat build.log
  failed=1
fi

# ── The additions of 1.0.75 through a bundle (Vonkeep items 7 and 14) ──
# A function of a bundle that reads a list with a pattern, called by the program with a local
# list and with a field of a record of the bundle; the exact text and the bits of a Real, made
# in the bundle and read back in the program.

new bundle_functions_read_lists_and_write_reals
mkdir -p .stable/deps
cat > .stable/deps/kit.ridgunlib <<'EOF'
module :: kit

type Box = b_name: String, b_items: [Int]

fn :: first of [Int] => Int
      first of [] =  0
      first of (x:_) =  x

fn :: tenth text => String
      tenth text =  real to str (0.1 + 0.2)

fn :: tenth bits => Int
      tenth bits =  real to bits 0.1
EOF
cat > main.ridgun <<'EOF'
import kit

fn :: main => ()
      main =
        xs = [4, 5]
        b = Box "k" [7, 8]
        echo (first of xs) xs (first of (b_items b)) (b_items b) (tenth text) ((str to real (tenth text)) == (0.1 + 0.2)) ((real from bits (tenth bits)) == 0.1)
EOF
runs "4 [4, 5] 7 [7, 8] 0.30000000000000004 True True"

# ── Where a name is found ─────────────────────────────────────
# The lookups of the parser that find the module of a name were chains of helpers (a first
# tier, a second tier, a fallback); 1.1.8 joins each into one function with alternatives
# (FR-COMP-038 AC 17). Each case gives what 1.1.7 gave. The order of the search: the module
# itself, the modules it imports, the modules they offer with `export`, the prelude.

# runs both <text>: as runs, and the same program built for wasm32 prints <text> too.
runs_both() {
  runs "$1"
  if sh "$repo/tests/wasm/build-case.sh" "$ridgunc" progw main.ridgun --quiet > buildw.log 2>&1; then
    got=$(./progw 2>&1)
    if [ "$got" = "$1" ]; then echo "ok    $name [wasm32]"; else echo "FAIL  $name [wasm32]: printed '$got', expected '$1'"; failed=1; fi
  else
    echo "FAIL  $name [wasm32]: the build failed"; cat buildw.log; failed=1
  fi
}

new a_name_of_the_module_itself_wins_over_an_imported_one
cat > lib.ridgun <<'EOF'
fn :: twice Int => Int
      twice n =  n * 20
EOF
cat > main.ridgun <<'EOF'
import lib

fn :: twice Int => Int
      twice n =  n * 2

fn :: main => ()
      main =  echo (twice 21)
EOF
runs "42"

new a_directly_imported_name_wins_over_one_offered_by_export
cat > inner.ridgun <<'EOF'
fn :: value Int => Int
      value n =  n + 100
EOF
cat > facade.ridgun <<'EOF'
import inner
export inner
EOF
cat > direct.ridgun <<'EOF'
fn :: value Int => Int
      value n =  n + 1
EOF
cat > main.ridgun <<'EOF'
import facade
import direct

fn :: main => ()
      main =  echo (value 41)
EOF
runs "42"

new functions_constructors_and_fields_through_two_exports
cat > inner.ridgun <<'EOF'
type Size = Small | Big Int

type Box = width: Int, height: Int

fn :: value Size => Int
      value Small =  1
      value (Big n) =  n
EOF
cat > middle.ridgun <<'EOF'
import inner
export inner
EOF
cat > facade.ridgun <<'EOF'
import middle
export middle
EOF
cat > main.ridgun <<'EOF'
import facade

fn :: main => ()
      main =
        b = Box 2 3
        echo (value (Big 41)) (value Small) (width b) (height b)
EOF
runs_both "41 1 2 3"

new a_constructor_of_a_module_not_imported_does_not_build
cat > inner.ridgun <<'EOF'
type Size = Small | Big Int
EOF
cat > facade.ridgun <<'EOF'
import inner

fn :: value Int => Int
      value n =  n
EOF
cat > main.ridgun <<'EOF'
import facade

fn :: main => ()
      main =  echo (facade value 1) (Big 2)
EOF
refuses "'Big' is in a module this one does not import: import that module, or the module you import must offer it with 'export'"

new a_field_of_a_module_not_imported_does_not_build
cat > inner.ridgun <<'EOF'
type Box = width: Int, height: Int

fn :: make box Int => Box
      make box n =  Box n n
EOF
cat > facade.ridgun <<'EOF'
import inner

fn :: box Int => Box
      box n =  make box n
EOF
cat > main.ridgun <<'EOF'
import facade

fn :: main => ()
      main =  echo (width (facade box 3))
EOF
refuses "'width' is in a module this one does not import: import that module, or the module you import must offer it with 'export'"

new names_written_with_their_module_or_its_alias
cat > inner.ridgun <<'EOF'
type Size = Small | Big Int

fn :: value Size => Int
      value Small =  1
      value (Big n) =  n
EOF
cat > main.ridgun <<'EOF'
import inner as i

fn :: main => ()
      main =  echo (i.value (i.Big 7)) (inner.value inner.Small)
EOF
runs "7 1"

# ── A file named like a file of the compiler is an ordinary module (ADR-0027, 1.1.23) ──
# Up to 1.1.22 a file named like a module of the fixed list (`ast` here) was read into the root of
# the program, and `ast.helper` did not resolve. Since 1.1.23 no name of a file is special: `ast` is
# a module with its own name, and the two modules import each other (ADR-0026, context point 4).

new a_program_may_have_its_own_module_named_ast
mkdir sub
cat > ast.ridgun <<'EOF'
import sub.fz

fn :: helper Int => Int
      helper n =  n + 100

fn :: use sub Int => Int
      use sub n =  sfz (helper n)
EOF
cat > sub/fz.ridgun <<'EOF'
import ast

fn :: sfz Int => Int
      sfz n =  (helper n) * 2
EOF
cat > main.ridgun <<'EOF'
import ast
import sub.fz

fn :: main => ()
      main =  echo (helper 1) (ast.helper 2) (sfz 1) (use sub 1)
EOF
runs "101 102 202 402"

new a_module_named_ast_is_not_seen_by_a_module_that_does_not_import_it
mkdir sub
cat > ast.ridgun <<'EOF'
fn :: helper Int => Int
      helper n =  n + 100
EOF
cat > sub/fz.ridgun <<'EOF'
fn :: sfz Int => Int
      sfz n =  (helper n) * 2
EOF
cat > main.ridgun <<'EOF'
import ast
import sub.fz

fn :: main => ()
      main =  echo (sfz 1)
EOF
refuses "'helper' is in a module this one does not import"

# ── A module that is a folder, found where a module file is (FR-COMP-012 AC-8, 1.1.17) ──
# `import geo` finds `geo/mod.ridgun` at every place where it would find `geo.ridgun`, not only
# in the folder of the program. Here the place is `src/main/ridgun/lib/` (as for the compiler,
# whose program is in `ridgunc/` and whose modules are in `lib/`). Up to 1.1.16 the import was not
# found ("undefined function 'area'"). The entry file brings the files of the folder, `geo.area` and `geo.side`.
# Without the entry file the import is found nowhere, an error at its line (ADR-0036 point 5).

new a_module_folder_is_found_where_a_module_file_is
mkdir -p src/main/ridgun/lib/geo
cat > src/main/ridgun/lib/geo/mod.ridgun <<'EOF'
module :: geo

import geo.area

import geo.side
EOF
cat > src/main/ridgun/lib/geo/area.ridgun <<'EOF'
module :: geo

fn :: area Int => Int
      area n =  (side n) * (side n)
EOF
cat > src/main/ridgun/lib/geo/side.ridgun <<'EOF'
module :: geo

fn :: side Int => Int
      side n =  n + 1
EOF
cat > main.ridgun <<'EOF'
import geo

fn :: main => ()
      main =  echo (area 2) (side 2)
EOF
runs "9 3"

new at_one_place_the_module_file_comes_before_the_module_folder
mkdir -p src/main/ridgun/lib/geo
cat > src/main/ridgun/lib/geo.ridgun <<'EOF'
fn :: which => String
      which =  "file"
EOF
cat > src/main/ridgun/lib/geo/mod.ridgun <<'EOF'
fn :: which => String
      which =  "folder"
EOF
cat > main.ridgun <<'EOF'
import geo

fn :: main => ()
      main =  echo which
EOF
runs "file"

new a_module_folder_without_an_entry_file_is_still_not_found
mkdir -p src/main/ridgun/lib/geo
cat > src/main/ridgun/lib/geo/area.ridgun <<'EOF'
fn :: area Int => Int
      area n =  n * n
EOF
cat > main.ridgun <<'EOF'
import geo

fn :: main => ()
      main =  echo (area 2)
EOF
refuses "main.ridgun:1:1: 'import geo' names no module"

# ── Modules named like the files of the compiler, laid out like the compiler (FINDINGS A53, ADR-0027) ──
# Modules in src/main/ridgun/lib/ named `parser`, `compiler`, `elf64` and `pe64`, and a folder module
# `fz`; `parser` imports `fz`, whose file imports `compiler` before anyone else does. Up to 1.1.18
# those names were in the fixed list, read into the root, and the text of `compiler` became part of
# `fz` ("unknown constructor 'Square'"); 1.1.19 patched it with a frame of the root. Since 1.1.23
# (ADR-0027) there is no list: each is an ordinary module, and each file imports what it uses.
a53_layout() {
  mkdir -p src/main/ridgun/lib/fz
  cat > src/main/ridgun/lib/elf64.ridgun <<'EOF'
type Shape = Square Int | Round Int
EOF
  cat > src/main/ridgun/lib/pe64.ridgun <<'EOF'
import elf64

fn :: pe size Shape => Int
      pe size (Square n) =  n
      pe size (Round n) =  n + 1
EOF
  cat > src/main/ridgun/lib/compiler.ridgun <<'EOF'
import elf64

import pe64

import fz

fn :: area Shape => Int
      area (Square n) =  (pe size (Square n)) * n
      area (Round n) =  3 * n * n

fn :: lower all Int => Int
      lower all n =  fz twice n
EOF
  cat > src/main/ridgun/lib/parser.ridgun <<'EOF'
import fz

fn :: parse one Int => Int
      parse one n =  (fz twice n) + 1
EOF
  cat > src/main/ridgun/lib/fz/mod.ridgun <<'EOF'
module :: fz

import fz.lower
EOF
  cat > src/main/ridgun/lib/fz/lower.ridgun <<'EOF'
import compiler

import elf64

module :: fz

fn :: twice Int => Int
      twice n =  2 * (area (Square n))
EOF
}

new modules_named_like_the_compiler_first_imported_inside_an_ordinary_module
a53_layout
cat > main.ridgun <<'EOF'
import parser

import compiler

import elf64

import pe64

fn :: main => ()
      main =  echo (parse one 3) (lower all 1) (area (Round 1)) (pe size (Round 4))
EOF
runs "19 2 3 5"

new a_second_ordinary_module_imports_the_module_compiler_after_the_first
a53_layout
cat > src/main/ridgun/lib/fz/mod.ridgun <<'EOF'
module :: fz

import fz.lower

import fz.more
EOF
cat > src/main/ridgun/lib/fz/more.ridgun <<'EOF'
import compiler

import elf64

module :: fz

fn :: thrice Int => Int
      thrice n =  3 * (area (Round n))
EOF
cat > main.ridgun <<'EOF'
import parser

import fz

fn :: main => ()
      main =  echo (parse one 3) (fz thrice 1)
EOF
runs "19 9"

new the_module_compiler_is_read_once_when_the_root_imports_it_first
a53_layout
cat > main.ridgun <<'EOF'
import compiler

import parser

import elf64

fn :: main => ()
      main =  echo (parse one 3) (lower all 1) (area (Square 2))
EOF
runs "19 2 4"

# Up to 1.1.22 a module of the list had no name of its own: `compiler.area` and `c.area` did not resolve.
new the_module_compiler_has_its_own_name_and_an_alias
a53_layout
cat > main.ridgun <<'EOF'
import compiler as c

import elf64

fn :: main => ()
      main =  echo (c.area (Square 2)) (compiler.area (Round 1)) (c.lower all 1)
EOF
runs "4 3 2"

# A name of `pe64` is not in the root any more (up to 1.1.22 `module :: root` put it there).
new a_name_of_pe64_needs_its_import
a53_layout
cat > main.ridgun <<'EOF'
import compiler

import elf64

fn :: main => ()
      main =  echo (pe size (Round 4))
EOF
refuses "'pe size' is in a module this one does not import"

# ── A module is known by its file (ADR-0030, FINDINGS A54, A60) ──

# RG-126 as reported: `app/router` reaches `forum`'s `home` only through `app/addons`; its own
# import `app/page` gives `home`. Up to 1.1.24 `app/router` and `forum/router` were one module
# (`router`, joined with `forum` by the `module ::` line), and it printed 2003.
rg126_files() {
  mkdir -p forum app
  printf 'module :: forum\n\nfn :: home Int => Int\n      home a =  a + 1000\n' > forum/page.ridgun
  printf 'module :: forum\n\nimport forum/page\n\nfn :: entry Int => Int\n      entry n =  home n\n' > forum/router.ridgun
  printf 'fn :: home Int => Int\n      home n =  n * 10\n' > app/page.ridgun
  printf 'import app/page\nimport app/addons\n\nfn :: dispatch Int => Int\n      dispatch n =  (home n) + mounted\n' > app/router.ridgun
  printf 'import app/router\n\nfn :: main => ()\n      main =  echo (dispatch 2)\n' > main.ridgun
}
new a_name_reached_through_another_import_does_not_replace_an_own_import
rg126_files
printf 'import forum/router\n\nfn :: mounted => Int\n      mounted =  forum.entry 1\n' > app/addons.ridgun
runs "1021"

new a_module_imported_with_as_is_named_by_its_alias
rg126_files
printf 'import forum/router as forum\n\nfn :: mounted => Int\n      mounted =  forum.entry 1\n' > app/addons.ridgun
runs "1021"

# Two files of one base name, each declaring a module, both with `home`: each importer gets the
# `home` of the module it imports.
new two_declared_modules_of_one_base_name_keep_their_names_apart
mkdir -p px2 vk
printf 'module :: mm\n\nfn :: home Int => Int\n      home n =  n + 1\n' > px2/db.ridgun
printf 'module :: vk\n\nfn :: home Int => Int\n      home n =  n + 2\n' > vk/db.ridgun
printf 'import px2/db\n\nfn :: from px Int => Int\n      from px n =  home n\n' > a.ridgun
printf 'import vk/db\n\nfn :: from vk Int => Int\n      from vk n =  home n\n' > b.ridgun
printf 'import a\nimport b\n\nfn :: main => ()\n      main =  echo (from px 10) (from vk 10)\n' > main.ridgun
runs "11 12"

# A54: whether a module is read does not depend on the order of the imports. `lib/util` is found
# from `sub/` (through `../lib`), not from the folder of the program.
a54_files() {
  mkdir -p lib sub
  printf 'fn :: helper Int => Int\n      helper n =  n + 100\n' > lib/util.ridgun
  printf 'import util\n\nfn :: sfz Int => Int\n      sfz n =  (helper n) * 2\n' > sub/fz.ridgun
}
new a_module_found_by_a_later_import_is_read_fz_first
a54_files
printf 'import sub.fz\nimport util\n\nfn :: main => ()\n      main =  echo (helper 1) (sfz 1)\n' > main.ridgun
runs "101 202"

new a_module_found_by_a_later_import_is_read_util_first
a54_files
printf 'import util\nimport sub.fz\n\nfn :: main => ()\n      main =  echo (helper 1) (sfz 1)\n' > main.ridgun
runs "101 202"

# ── A call is read in the scope where it is written (ADR-0031) ──

# RG-129 (FINDINGS A62): `one` and `two` each have a function `text`, and each calls the operator
# `respond text String on Int` of `base`. The word `text` of the operator stays a word in both
# modules, and the `text` called inside each module is that module's own.
rg129_files() {
  mkdir -p lib one two
  printf 'module :: base\n\nop :: respond text String on Int => Int\n      respond text s on n =  n + 1\n' > lib/base.ridgun
  printf 'module :: one\n\nfn :: text Int => Int\n      text n =  n + 2\n' > one/views.ridgun
  printf 'module :: one\nimport lib/base\nimport one/views\n\nfn :: entry Int => Int\n      entry n =  respond text "no" on (text n)\n' > one/router.ridgun
  printf 'module :: one\nimport one/router\n' > one.ridgun
  printf 'module :: two\n\nfn :: text Int => Int\n      text n =  n + 3\n' > two/views.ridgun
  printf 'module :: two\nimport lib/base\nimport two/views\n\nfn :: entry Int => Int\n      entry n =  respond text "no" on (text n)\n' > two/router.ridgun
  printf 'module :: two\nimport two/router\n' > two.ridgun
}
new two_modules_with_a_function_named_like_an_operator_word_keep_the_operator
rg129_files
printf 'import one\nimport two\n\nfn :: main => ()\n      main =  echo ((one.entry 1) + (two.entry 1))\n' > main.ridgun
runs "9"

new one_module_with_a_function_named_like_an_operator_word_keeps_the_operator
rg129_files
printf 'import one\n\nfn :: main => ()\n      main =  echo (one.entry 1)\n' > main.ridgun
runs "4"

# RG-128 (FINDINGS A61): a parameter named like a later word of an imported name is an operand.
new a_parameter_named_like_a_word_of_an_imported_name_is_an_operand
mkdir -p lib
printf 'module :: other\n\nfn :: digits end String Int => Int\n      digits end s i =  i + 100\n' > lib/other.ridgun
printf 'import lib/other\n\nfn :: digits String Int Int => Bool\n      digits s i end =\n        | i >= end  => True\n        | otherwise => digits s (i + 1) end\n\nfn :: main => ()\n      main =  echo (digits "abc" 0 3) (digits end "x" 5)\n' > main.ridgun
runs "True 105"

# The words of an imported operator stand where its declaration puts them.
new an_imported_operator_with_a_word_out_of_place_does_not_build
mkdir -p lib
printf 'module :: arith\n\nop :: add Int to Int => Int\n      add a to b =  a + b\n' > lib/arith.ridgun
printf 'import lib/arith\n\nfn :: main => ()\n      main =  echo (add to 3 5)\n' > main.ridgun
refuses "add _ to _"

# The longer name comes first across modules: a parameter `port` where the imported `local port _`
# puts the word `port` is that word; `(port)` is the parameter given to `local` of the main file.
new a_parameter_word_of_an_imported_name_in_its_place_is_the_word
mkdir -p lib
printf 'module :: netx\n\nfn :: local port Int => Int\n      local port n =  n * 10\n' > lib/netx.ridgun
printf 'import lib/netx\n\nfn :: local Int => Int\n      local n =  n + 1\n\nfn :: g Int => Int\n      g port =  (local port 4) + (local (port))\n\nfn :: main => ()\n      main =  echo (g 7)\n' > main.ridgun
runs "48"

# A function of five words given as a value among the arguments is one name, read in the scope of
# the module: no limit on its words (names-inventory 2.11 and 5.4 had four), and `item`, which the
# main file also has, does not split it. A function given as a value before an operand is written in
# parentheses (FR-COMP-014 point 1, ADR-0031 rule 3: without them it is a call).
new a_name_of_five_words_given_as_a_value_is_one_name
mkdir -p lib
printf 'module :: counts\n\nfn :: add one to every item Int => Int\n      add one to every item n =  n + 1\n' > lib/counts.ridgun
printf 'import lib/counts\n\nfn :: item Int => Int\n      item n =  n * 100\n\nfn :: apply (Int => Int) Int => Int\n      apply f x =  f x\n\nfn :: main => ()\n      main =  echo (apply (add one to every item) 4) (item 2)\n' > main.ridgun
runs "5 200"

# A name of several words that only a module not seen from here has is not imported, and the error
# shows it as written. `front` does not see `deep`; `side`, which imports it, does.
new a_name_of_several_words_of_a_module_not_imported_does_not_build
mkdir -p lib
printf 'module :: deep\n\nfn :: total of all Int => Int\n      total of all n =  n + 300\n' > lib/deep.ridgun
printf 'module :: side\nimport lib/deep\n\nfn :: value Int => Int\n      value n =  total of all n\n' > lib/side.ridgun
printf 'module :: front\n\nfn :: value Int => Int\n      value n =  total of all n\n' > lib/front.ridgun
printf 'import lib/side\nimport lib/front\n\nfn :: main => ()\n      main =  echo (side value 1) (front value 2)\n' > main.ridgun
refuses "'total of all' is in a module this one does not import"

# neighbours: a name of the scope that fits wins over a longer name of a module not imported; the
# name not imported does not change how the body is read (ADR-0031 rule 1). `inner` is imported,
# `inner value` is only in `far`, which nothing here imports: `inner value` is `inner` of the local.
new a_name_of_the_scope_wins_over_a_longer_name_not_imported
mkdir -p lib
printf 'module :: near\n\nfn :: inner Int => Int\n      inner n =  n + 1\n' > lib/near.ridgun
printf 'module :: far\n\nfn :: inner value Int => Int\n      inner value n =  n * 1000\n' > lib/far.ridgun
printf 'module :: side\nimport lib/far\n\nfn :: relay Int => Int\n      relay n =  inner value n\n' > lib/side.ridgun
printf 'import lib/near\nimport lib/side\n\nfn :: main => ()\n      main =\n        value = 41\n        echo (inner value) (side relay 2)\n' > main.ridgun
runs "42 2000"

# context: a name not imported with an operand, inside an operator and parentheses, is said so with
# its words (the reader of 1.1.32 source read `scale by two` as `scale` of `by` and `two`).
# targets: a syntax error in an imported file says that file, and its own line and column (ADR-0034; up to
# 1.1.32 an error inside a body had no place, and one at the top level was searched in the text).
new a_syntax_error_in_an_imported_file_says_that_file_and_line
mkdir -p lib
printf 'module :: helper\n\nfn :: twice Int => Int\n      twice n =  n * 2\n\nfn :: bad Int => Int\n      bad n =  ((() => n))\n' > lib/helper.ridgun
printf 'import lib/helper\n\nfn :: main => ()\n      main =  echo (twice 2) (bad 1)\n' > main.ridgun
refuses "helper.ridgun:7:17: zero-parameter lambda"

# targets: an error of the reading of names in an imported file says that file and the place of the
# expression (ADR-0034: the spine keeps its tokens; up to 1.1.32 it said only the function).
new a_reading_error_in_an_imported_file_says_that_file_and_place
mkdir -p lib
printf 'module :: helper\n\nop :: add Int to Int => Int\n      add a to b =  a + b\n\nfn :: twice Int => Int\n      twice n =  n add 2 to\n' > lib/helper.ridgun
printf 'import lib/helper\n\nfn :: main => ()\n      main =  echo (twice 2)\n' > main.ridgun
refuses "helper.ridgun:7:20: no name of the scope reads from 'add' here; the words of 'add _ to _' are all here"

# targets: a type error in an imported file says that file and the place of the expression it is
# about (ADR-0035; up to 1.1.32 it said only the function).
new a_type_error_in_an_imported_file_says_that_file_and_place
mkdir -p lib
printf 'module :: helper\n\nfn :: twice Int => Int\n      twice n =\n        s = "a"\n        n + s\n' > lib/helper.ridgun
printf 'import lib/helper\n\nfn :: main => ()\n      main =  echo (twice 2)\n' > main.ridgun
refuses "lib/helper.ridgun:6:9 in function 'twice': no declaration of this name takes Int, String"

# context: the lines of a file after its imports keep their numbers. Up to 1.1.39 the text of each
# module was pasted where it was imported, and the loader marked where the file went on
# (`@__rg_at__`); since 1.1.40 each file is read alone (ADR-0036).
new a_syntax_error_after_the_imports_has_its_own_line
mkdir -p lib
printf 'module :: other\n\nfn :: one => Int\n      one =  1\n\nfn :: two => Int\n      two =  2\n' > lib/other.ridgun
printf 'module :: third\n\nfn :: three => Int\n      three =  3\n' > lib/third.ridgun
printf 'import lib/other\nimport lib/third\n\nfn :: g Int => Int\n      g n =\n        | n > 0 => one\n        | n < 0 => two\n\nfn :: main => ()\n      main =  echo (g 1) three\n' > main.ridgun
refuses "main.ridgun:6:9: a guard block covers every case"

new a_name_not_imported_with_an_operand_inside_an_expression_is_said_so
mkdir -p lib
printf 'module :: deep\n\nfn :: scale by two Int => Int\n      scale by two n =  n * 2\n' > lib/deep.ridgun
printf 'module :: side\nimport lib/deep\n\nfn :: relay Int => Int\n      relay n =  scale by two n\n' > lib/side.ridgun
printf 'import lib/side\n\nfn :: main => ()\n      main =  echo (1 + (scale by two 5)) (side relay 1)\n' > main.ridgun
refuses "'scale by two' is in a module this one does not import"

# Each function reads the names whose words it has (FINDINGS B28): an imported name of three words
# inside alternatives and a lambda, a built-in of two words, and a name of the main file whose words
# a module's name also has, each resolved in its function; the same words in another function of
# the module do not change them.
new the_names_of_a_function_are_found_by_its_own_words
mkdir -p lib
printf 'module :: tally\n\nfn :: count of words String => Int\n      count of words s =  (str len s) + 1\n\nfn :: count of Int => Int\n      count of n =  n * 2\n' > lib/tally.ridgun
printf 'import lib/tally\n\nfn :: words String => Int\n      words s =  str len s\n\nfn :: pick Int String => Int\n      pick n s =  n ->\n        | 0 => count of words s\n        | k => (count of k) + (words s)\n\nfn :: main => ()\n      main =  echo (pick 0 "ab") (pick 5 "abc") (["x", "yz"] map (t => count of words t))\n' > main.ridgun
runs "3 13 [2, 3]"


# FINDINGS A68: a name of a module that this one does not see does not change how its bodies are
# read (ADR-0031 rule 1). `b` does not import `c`: `foo bar` in `b`, `bar` a parameter, is `b`'s
# `foo` given `bar`, in a clause and in a lambda; `c` reads its own `foo bar n`.
new a_name_of_a_module_not_seen_does_not_change_the_reading
mkdir -p lib
printf 'module :: b\n\nfn :: foo Int => Int\n      foo x =  x + 1\n\nfn :: total Int => Int\n      total bar =  foo bar\n\nfn :: each [Int] => [Int]\n      each xs =  xs map (bar => foo bar)\n' > lib/b.ridgun
printf 'module :: c\n\nfn :: foo bar Int => Int\n      foo bar n =  n * 100\n\nfn :: sum Int => Int\n      sum n =  foo bar n\n' > lib/c.ridgun
printf 'import lib/b\nimport lib/c\n\nfn :: main => ()\n      main =  echo (b total 5) (b each [1, 2]) (c sum 7)\n' > main.ridgun
runs "6 [2, 3] 700"

# The neighbour: a module that sees both names reads the longer one first (rule 3), and the
# shorter one where the call has no word after it.
new a_module_that_sees_both_names_reads_the_longer_first
mkdir -p lib
printf 'module :: b\n\nfn :: foo Int => Int\n      foo x =  x + 1\n' > lib/b.ridgun
printf 'module :: c\n\nfn :: foo bar Int => Int\n      foo bar n =  n * 100\n' > lib/c.ridgun
printf 'module :: d\nimport lib/b\nimport lib/c\n\nfn :: both Int => Int\n      both n =  (foo bar n) + (foo n)\n' > lib/d.ridgun
printf 'import lib/d\nimport lib/b\nimport lib/c\n\nfn :: main => ()\n      main =  echo (d both 2) (foo bar 3) (foo 3)\n' > main.ridgun
runs "203 300 4"


# FINDINGS A69: `base with count = 5` in `b` changes a field, although `c`, which `b` does not see,
# declares `base with`; `c` calls its `base with 4`.
new a_record_update_is_not_a_name_of_a_module_not_seen
mkdir -p lib
printf 'module :: b\n\ntype Rec = count: Int\n\nfn :: base => Rec\n      base =  Rec 0\n\nfn :: val => Int\n      val =\n        r = base with count = 5\n        count r\n' > lib/b.ridgun
printf 'module :: c\n\nfn :: base with Int => Int\n      base with k =  k + 1\n\nfn :: val => Int\n      val =  base with 4\n' > lib/c.ridgun
printf 'import lib/b\nimport lib/c\n\nfn :: main => ()\n      main =  echo (b val) (c val)\n' > main.ridgun
runs "5 5"

new a_name_with_not_of_a_module_not_seen_does_not_change_the_reading
mkdir -p lib
printf 'module :: b\n\nfn :: empty [Int] => Bool\n      empty xs =  xs == []\n\nfn :: full [Int] => Bool\n      full xs =  not empty xs\n' > lib/b.ridgun
printf 'module :: c\n\nfn :: not empty [Int] => Int\n      not empty xs =  7\n\nfn :: val => Int\n      val =  not empty [1]\n' > lib/c.ridgun
printf 'import lib/b\nimport lib/c\n\nfn :: main => ()\n      main =  echo (b full [1]) (c val)\n' > main.ridgun
runs "True 7"

new a_field_of_a_module_not_seen_does_not_change_a_name_with_underscore
mkdir -p lib
printf 'module :: b\n\ntype Box = the_size: Int\n\nfn :: b val => Int\n      b val =  the_size (Box 3)\n' > lib/b.ridgun
printf 'module :: c\n\nfn :: the size Int => Int\n      the size n =  n * 10\n\nfn :: c val => Int\n      c val =  (the size 4) + (the_size 5)\n' > lib/c.ridgun
printf 'import lib/b\nimport lib/c\n\nfn :: main => ()\n      main =  echo (b val) (c val)\n' > main.ridgun
refuses "the_size"

new a_word_of_a_name_in_scope_is_no_call_of_a_module_not_seen
mkdir -p lib
printf 'module :: b\n\nfn :: helper Int => Int\n      helper n =  n + 1\n' > lib/b.ridgun
printf 'module :: d\n\nfn :: run helper Int => Int\n      run helper n =  n * 2\n\nfn :: val => Int\n      val =  (run helper 3) + (helper 1)\n' > lib/d.ridgun
printf 'import lib/b\nimport lib/d\n\nfn :: main => ()\n      main =  echo (d val)\n' > main.ridgun
refuses "'helper' is in a module this one does not import"

new a_field_of_a_module_not_seen_is_no_name_in_scope
mkdir -p lib
printf 'module :: b\n\ntype Box = size: Int\n\nfn :: mk => Box\n      mk =  Box 3\n' > lib/b.ridgun
printf 'module :: d\n\nfn :: size of Int => Int\n      size of n =  n\n\nfn :: val Int => Int\n      val n =  size (size of n)\n' > lib/d.ridgun
printf 'import lib/b\nimport lib/d\n\nfn :: main => ()\n      main =  echo (d val 2)\n' > main.ridgun
refuses "'size' is in a module this one does not import"

new a_module_that_imports_the_field_reads_it
mkdir -p lib
printf 'module :: b\n\ntype Box = size: Int\n\nfn :: mk => Box\n      mk =  Box 3\n' > lib/b.ridgun
printf 'module :: d\nimport lib/b\n\nfn :: size of Int => Int\n      size of n =  n + 10\n\nfn :: val Int => Int\n      val n =  (size mk) + (size of n)\n' > lib/d.ridgun
printf 'import lib/d\n\nfn :: main => ()\n      main =  echo (d val 2)\n' > main.ridgun
runs "15"

# ── A name written with its module reads by the templates of that module (FINDINGS E18, A57) ──

new a_qualified_operator_of_several_parts_is_called_with_its_module
cat > geo.ridgun <<'EOF'
module :: geo

op :: clamp Int between Int and Int => Int
      clamp v between lo and hi =
        | v < lo => lo
        | v > hi => hi
        | otherwise => v

fn :: area Int Int => Int
      area w h =  w * h
EOF
cat > main.ridgun <<'EOF'
import geo

fn :: main => ()
      main =
        echo (geo.clamp 42 between 0 and 10)
        echo (geo.clamp (0 - 3) between 0 and 10)
        echo (geo.area 3 4)
EOF
runs "10
0
12"

new a_qualified_operator_of_several_parts_is_called_with_the_alias_of_its_module
cat > geo.ridgun <<'EOF'
module :: geo

op :: clamp Int between Int and Int => Int
      clamp v between lo and hi =
        | v < lo => lo
        | v > hi => hi
        | otherwise => v
EOF
cat > main.ridgun <<'EOF'
import geo as g

fn :: main => ()
      main =  echo (g.clamp 7 between 0 and 10)
EOF
runs "7"

new a_local_after_a_qualified_name_is_a_word_of_it_when_the_call_fits
cat > m.ridgun <<'EOF'
module :: m

fn :: scale Int => Int
      scale x =  x * 5

fn :: scale twice Int => Int
      scale twice k =  k * 100
EOF
cat > main.ridgun <<'EOF'
import m

fn :: g Int => Int
      g twice =  m.scale (twice)

fn :: h Int => Int
      h k =  m.scale twice k

fn :: p Int => Int
      p twice =  m.scale twice twice

fn :: main => ()
      main =
        echo (g 5)
        echo (h 2)
        echo (p 3)
EOF
runs "25
200
300"

# The same rule with the name written without its module: one reading (ADR-0031 rule 3). A local
# that makes the name longer is a word of it; the name then lacks its operand, and the type of the
# call stops the build, as for `scale twice` written alone.
new a_local_that_makes_a_qualified_name_longer_is_a_word_of_it
cat > m.ridgun <<'EOF'
module :: m

fn :: scale Int => Int
      scale x =  x * 5

fn :: scale twice Int => Int
      scale twice k =  k * 100
EOF
cat > main.ridgun <<'EOF'
import m

fn :: g Int => Int
      g twice =  m.scale twice

fn :: main => ()
      main =  echo (g 5)
EOF
refuses "it may be 'scale twice _', which takes Int and gives Int"

# ── A module of a package is its file, read from the bundle or from the folder (ADR-0030 point 6) ──
# `stable deps` and `stable dev link` put a package in `.stable/deps` twice: its bundle
# `kit.ridgunlib` and its folder `kit/`. The bundle holds each file of the package with the file's
# path in the package (ADR-0036: `-- FILE`; up to 1.1.39 between enter and exit markers). `import kit` reads the bundle and
# `import kit/server/srv` finds the file in the folder: one module, read once. Up to 1.1.38 the
# loader knew an import by its spec, so `srv` and the files it imports were read twice (every
# function a duplicate), and in the other order `import kit` was not read at all, because `srv`
# says `module :: kit` (RG-132, FINDINGS A119). The bundle is made by the compiler under test.

# kit_package <case folder>: the bundle and the folder of the package `kit` in .stable/deps.
kit_package() {
  mkdir -p "$1/kitsrc/src/main/ridgun/lib/kit/base" "$1/kitsrc/src/main/ridgun/lib/kit/server" "$1/.stable/deps"
  cat > "$1/kitsrc/src/main/ridgun/lib/kit.ridgun" <<'EOF'
module :: kit

import kit/base/words
import kit/server/srv

export kit/base/words
export kit/server/srv

fn :: greet String => String
      greet s =  "hello " + (shout s)
EOF
  cat > "$1/kitsrc/src/main/ridgun/lib/kit/base/words.ridgun" <<'EOF'
module :: kit

fn :: shout String => String
      shout s =  s + "!"
EOF
  cat > "$1/kitsrc/src/main/ridgun/lib/kit/server/srv.ridgun" <<'EOF'
module :: kit

import kit/base/words

fn :: serve name String => String
      serve name s =  "serving " + (shout s)
EOF
  printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["kit"]\n' > "$1/build.ridgun"
  printf 'fn :: project name => String\n      project name =  "kit"\n' > "$1/kitsrc/build.ridgun"
  [ "${2:-}" != "no project" ] || rm "$1/kitsrc/build.ridgun"
  (cd "$1/kitsrc" && "$ridgunc" build --lib src/main/ridgun/lib/kit.ridgun -o "$1/.stable/deps/kit.ridgunlib" --quiet > "$1/lib.log" 2>&1) || { echo "FAIL  $name: the bundle of kit did not build"; cat "$1/lib.log"; failed=1; }
  cp -r "$1/kitsrc" "$1/.stable/deps/kit"
}

new a_module_of_a_package_read_through_its_bundle_and_then_its_path_is_read_once
kit_package "$PWD"
cat > main.ridgun <<'EOF'
import kit
import kit/server/srv

fn :: main => ()
      main =  echo (kit greet "x") (serve name "y")
EOF
runs "hello x! serving y!"

new a_module_of_a_package_read_through_its_path_and_then_its_bundle_is_read_once
kit_package "$PWD"
cat > main.ridgun <<'EOF'
import kit/server/srv
import kit

fn :: main => ()
      main =  echo (kit greet "x") (serve name "y")
EOF
runs "hello x! serving y!"

# errors: a package with no `build.ridgun` of its own, built inside the folder of the program, is files of
# the program: the bundle holds `kitsrc/...` and the folder beside it `.stable/deps/kit/...`, two files at
# one path (ADR-0030 point 7).
new a_package_with_no_project_of_its_own_is_said_with_its_two_files
kit_package "$PWD" "no project"
printf 'import kit\nimport kit/server/srv\n\nfn :: main => ()\n      main =  echo (kit greet "x") (serve name "y")\n' > main.ridgun
refuses "names two files, the file 'kitsrc/src/main/ridgun/lib/kit/server/srv.ridgun' of the project 'app'"

# As reported: a module of the program imports the package too.
new a_module_of_a_package_imported_by_path_beside_a_module_that_imports_the_package_is_read_once
kit_package "$PWD"
cat > m.ridgun <<'EOF'
module :: m

import kit

fn :: greeting => String
      greeting =  kit greet "x"
EOF
cat > main.ridgun <<'EOF'
import kit
import kit/server/srv
import m

fn :: main => ()
      main =  echo greeting (serve name "y") (shout "z")
EOF
runs "hello x! serving y! z!"

# ── A program is a graph of files: each file has its own imports (ADR-0036) ──
# Up to 1.1.39 the loader pasted every file into one text, and the parser kept a stack of the
# modules and files it was in. An import held for every file of the module that came after it, and
# `module :: pub internals` named the module `pub`, so the names of two modules were one (RG-120,
# FINDINGS A102). Since 1.1.40 the loader reads each file once, known by its path, with its own
# imports, and the scope of an import is the file where it is written (Scala's rule).

# context: as reported. `pub internals` imports `one` and calls `ends here`; `app`, in another file,
# imports `two`, which has an `ends here` too. Each file sees the imports it writes.
new an_import_holds_in_the_file_that_writes_it_as_reported
mkdir -p app
printf 'module :: one\nfn :: ends here String String => Bool\n      ends here s p =  str starts with s p\n' > one.ridgun
printf 'module :: two\nfn :: ends here String String => Bool\n      ends here s p =  False\n' > two.ridgun
printf 'module :: app\nimport two\nfn :: never String => Bool\n      never s =  two.ends here s "?"\n' > app/other.ridgun
printf 'module :: pub internals\nimport one\nimport app/pub\nfn :: starred String => Bool\n      starred s =  ends here s "*"\n' > app/pub_internals.ridgun
printf 'module :: app\nimport one\nimport app/other\nimport app/pub_internals\nfn :: matches String => Bool\n      matches s =  starred s\n' > app/pub.ridgun
printf 'import app/pub\n\nfn :: main => ()\n      main =  echo (matches "*x") (matches "x")\n' > main.ridgun
runs "True False"

# result: a name that only another file of the same module imports is not seen here.
new a_file_does_not_see_what_another_file_of_its_module_imports
printf 'module :: tools\nfn :: bump Int => Int\n      bump n =  n + 1\n' > tools.ridgun
printf 'module :: app\nimport tools\nfn :: first Int => Int\n      first n =  bump n\n' > a.ridgun
printf 'module :: app\nfn :: second Int => Int\n      second n =  bump n\n' > b.ridgun
printf 'import a\nimport b\n\nfn :: main => ()\n      main =  echo (first 1) (second 1)\n' > main.ridgun
refuses "bump"

# neighbours: the same file, with its own import, builds.
new a_file_sees_what_it_imports_though_another_file_of_its_module_imports_it_too
printf 'module :: tools\nfn :: bump Int => Int\n      bump n =  n + 1\n' > tools.ridgun
printf 'module :: app\nimport tools\nfn :: first Int => Int\n      first n =  bump n\n' > a.ridgun
printf 'module :: app\nimport tools\nfn :: second Int => Int\n      second n =  (bump n) + 10\n' > b.ridgun
printf 'import a\nimport b\n\nfn :: main => ()\n      main =  echo (first 1) (second 1)\n' > main.ridgun
runs "2 12"

# context: a file may hold several modules, each from its `module ::` line to the next; an import
# holds in the section where it is written. The first build of 1.1.40 read a file as one module, and
# the cases of one file with an opaque type of another module built (FINDINGS A127).
new an_import_holds_in_its_module_section_of_a_file
printf 'module :: tools\nfn :: bump Int => Int\n      bump n =  n + 1\n' > tools.ridgun
printf 'module :: first\nimport tools\nfn :: one => Int\n      one =  bump 0\n\nmodule :: main\nimport first\n\nfn :: main => ()\n      main =  echo one (bump 1)\n' > main.ridgun
refuses "main.ridgun:10:25: 'bump' is in a module this one does not import"

new a_module_section_of_a_file_sees_its_own_imports
printf 'module :: tools\nfn :: bump Int => Int\n      bump n =  n + 1\n' > tools.ridgun
printf 'module :: first\nimport tools\nfn :: one => Int\n      one =  bump 0\n\nmodule :: main\nimport first\nimport tools\n\nfn :: main => ()\n      main =  echo one (bump 1)\n' > main.ridgun
runs "1 2"

# result: a `module ::` line of two words declares a submodule (ADR-0028 rule 7): `pub internals` is
# a module of its own, not `pub`, so each `hidden` is its module's own, and the name of the module
# itself wins over the imported one.
new a_module_line_of_two_words_declares_a_submodule
printf 'module :: pub internals\nfn :: hidden => Int\n      hidden =  7\n\nfn :: deep => Int\n      deep =  hidden * 10\n' > pub_internals.ridgun
printf 'module :: pub\nimport pub_internals\nfn :: hidden => Int\n      hidden =  1\n\nfn :: total => Int\n      total =  hidden + deep\n' > pub.ridgun
printf 'import pub\n\nfn :: main => ()\n      main =  echo total\n' > main.ridgun
runs "71"

# errors: a message says a submodule as written. The first build of 1.1.40 said `pub_internals`.
new a_message_says_a_submodule_as_written
printf 'module :: pub internals\nopaque type Token = Token Int\nfn :: token => Token\n      token =  Token 1\n' > inner.ridgun
printf 'import inner\n\nfn :: main => ()\n      main =  echo (Token 2)\n' > main.ridgun
refuses "is private to module 'pub internals'"

# result: an import names a submodule by its words, as a path, when a section of a file declares it.
new an_import_names_a_submodule_by_its_words
printf 'module :: pub internals\nfn :: deep => Int\n      deep =  7\n\nmodule :: main\nimport pub/internals\n\nfn :: main => ()\n      main =  echo deep\n' > main.ridgun
runs "7"

# errors: a submodule is not its parent: an import of `pub` does not bring `pub internals`.
new a_submodule_is_not_its_parent
printf 'module :: pub internals\nfn :: deep Int => Int\n      deep n =  n + 7\n' > inner.ridgun
printf 'module :: pub\nimport inner\nfn :: top => Int\n      top =  deep 0\n' > pub.ridgun
printf 'import pub\n\nfn :: main => ()\n      main =  echo top (deep 1)\n' > main.ridgun
refuses "'deep' is in a module this one does not import"

# result: the declarations before the first `module ::` line of the program's file are the root's
# (FR-COMP-012 point 1, as 1.1.39 read them; the first build of 1.1.40 put them in the module of the
# line after them).
new the_declarations_before_the_first_module_line_are_the_roots
printf 'fn :: a => Int\n      a =  1\n\nmodule :: store\nfn :: s => Int\n      s =  20\n\nmodule :: main\nimport store\n\nfn :: main => ()\n      main =  echo a s\n' > main.ridgun
runs "1 20"

# errors: so a module of a section does not see them without an import.
new a_module_of_a_section_does_not_see_the_roots_declarations
printf 'fn :: a => Int\n      a =  1\n\nmodule :: store\nfn :: s => Int\n      s =  a + 20\n\nmodule :: main\nimport store\n\nfn :: main => ()\n      main =  echo s\n' > main.ridgun
refuses "main.ridgun:6:12: 'a' is in a module this one does not import"

# result: an import written before the first `module ::` line holds in the whole file, as an import
# at the top of a Scala file (the compiler's own files: `import ast`, then `module :: fuse`).
new an_import_before_the_first_module_line_holds_in_the_whole_file
printf 'module :: tools\nfn :: bump Int => Int\n      bump n =  n + 1\n' > tools.ridgun
printf 'import tools\n\nmodule :: first\nfn :: one => Int\n      one =  bump 0\n\nmodule :: main\nimport first\n\nfn :: main => ()\n      main =  echo one (bump 1)\n' > main.ridgun
runs "1 2"

# errors: a module a file declares is named by its name, not by the base name of its file (ADR-0030
# point 2). 1.1.39 refused `router.entry`; the first build of 1.1.40 took it.
new a_declared_module_is_not_named_by_the_base_name_of_its_file
mkdir -p forum
printf 'module :: forum\nfn :: entry => Int\n      entry =  21\n' > forum/router.ridgun
printf 'import forum/router\n\nfn :: main => ()\n      main =  echo router.entry\n' > main.ridgun
refuses "router.entry"

# result: and by its name it is found.
new a_declared_module_is_named_by_its_name
mkdir -p forum
printf 'module :: forum\nfn :: entry => Int\n      entry =  21\n' > forum/router.ridgun
printf 'import forum/router\n\nfn :: main => ()\n      main =  echo forum.entry\n' > main.ridgun
runs "21"

# result: a file that declares no module is named by its base name, though its key has a number.
new a_file_that_declares_no_module_is_named_by_its_base_name
mkdir -p sub
printf 'fn :: entry => Int\n      entry =  1\n' > router.ridgun
printf 'fn :: entry => Int\n      entry =  2\n' > sub/router.ridgun
printf 'module :: other\nimport sub/router\nfn :: second => Int\n      second =  router.entry\n' > other.ridgun
printf 'import router\nimport other\n\nfn :: main => ()\n      main =  echo router.entry second\n' > main.ridgun
runs "1 2"

# result: the link name of a function is made from the key of its module, not from its words
# (FINDINGS E477): two modules of one stem in two folders, each with a function of the same words
# that holds lambdas (link names of the lambdas in it) and a type of the same name whose value is
# made and read, link and run as two modules.
new two_modules_of_one_stem_keep_their_functions_lambdas_and_types_apart
mkdir -p sub
printf 'type Box = Box Int\n\nfn :: scaled Int => Int\n      scaled n =  (Box n) -> (b => open b) -> (k => k * 10)\n\nfn :: open Box => Int\n      open (Box k) =  k\n' > tool.ridgun
printf 'type Box = Box Int\n\nfn :: scaled Int => Int\n      scaled n =  (Box n) -> (b => open b) -> (k => k + 1000)\n\nfn :: open Box => Int\n      open (Box k) =  k\n' > sub/tool.ridgun
printf 'module :: other\nimport sub/tool\nfn :: second Int => Int\n      second n =  tool.scaled n\n' > other.ridgun
printf 'import tool\nimport other\n\nfn :: main => ()\n      main =  echo (tool.scaled 4) (second 4)\n' > main.ridgun
runs "40 1004"

# result: `export` names a module as its import writes it (FR-COMP-032 point 2), also when the file
# declares a module of another name: `export web/router` of `module :: web` offers `web`. A build of
# 1.1.41 that named a declared module only by its name lost it (it read the last word, `router`).
new an_export_names_a_module_as_its_import_writes_it
mkdir -p web
printf 'module :: web\nfn :: serve Int => Int\n      serve n =  n * 2\n' > web/router.ridgun
printf 'module :: app\nimport web/router\nexport web/router\nfn :: start => Int\n      start =  serve 1\n' > app.ridgun
printf 'import app\n\nfn :: main => ()\n      main =  echo start (serve 5)\n' > main.ridgun
runs "2 10"

# errors: an export written otherwise than its import names no module: `export web` where the import
# is `import web/router` (FR-COMP-032 point 2: an export is written as in the import).
new an_export_written_otherwise_than_its_import_names_no_module
mkdir -p web
printf 'module :: web\nfn :: serve Int => Int\n      serve n =  n * 2\n' > web/router.ridgun
printf 'module :: app\nimport web/router\nexport web\nfn :: start => Int\n      start =  serve 1\n' > app.ridgun
printf 'import app\n\nfn :: main => ()\n      main =  echo start (serve 5)\n' > main.ridgun
refuses "app.ridgun:3:1: 'export web' names no module this module imports"

# result: a module of the project comes before any package (FR-COMP-028 point 4): a module that a
# section of a file of the project declares answers its import, and the package of that name is not
# read (a case of tests/cases met an old `socket.rglib` of ~/.omni/lib so; FINDINGS A132).
new a_module_a_section_of_the_project_declares_comes_before_a_package
mkdir -p .stable/deps
printf 'this is not ridgun |.\n' > .stable/deps/socket.ridgunlib
printf 'module :: socket\nfn :: port => Int\n      port =  5000\n\nmodule :: main\nimport socket\n\nfn :: main => ()\n      main =  echo port\n' > main.ridgun
runs "5000"

# result: the same when the section is in another file, read after the import line: the order of
# the lines and of the files does not choose (1.1.39 took the module only when it was read first).
new a_module_of_the_project_comes_before_a_package_whatever_the_order
mkdir -p .stable/deps
printf 'this is not ridgun |.\n' > .stable/deps/socket.ridgunlib
printf 'module :: defs\nfn :: unused => Int\n      unused =  0\n\nmodule :: socket\nfn :: port => Int\n      port =  5000\n' > defs.ridgun
printf 'import socket\nimport defs\n\nfn :: main => ()\n      main =  echo port\n' > main.ridgun
runs "5000"

# result: a package answers an import that no module of the project has.
new a_package_answers_an_import_the_project_does_not_have
mkdir -p .stable/deps
printf 'module :: socket\nfn :: port => Int\n      port =  6000\n' > .stable/deps/socket.ridgunlib
printf 'import socket\n\nfn :: main => ()\n      main =  echo port\n' > main.ridgun
runs "6000"

# errors: the name of a module is words, as the name of a function is.
new a_module_name_that_is_not_words_is_a_syntax_error
printf 'module :: my-tools\nfn :: bump Int => Int\n      bump n =  n + 1\n' > tools.ridgun
printf 'import tools\n\nfn :: main => ()\n      main =  echo (bump 1)\n' > main.ridgun
refuses "syntax error at tools.ridgun:1:13: '-' stands after the end of the module line"

# errors: an import found nowhere is said at its line, in the file that writes it.
new an_import_found_nowhere_is_said_in_the_file_that_writes_it
mkdir -p lib
printf 'module :: helper\n\nimport lib/absent\n\nfn :: twice Int => Int\n      twice n =  n * 2\n' > lib/helper.ridgun
printf 'import lib/helper\n\nfn :: main => ()\n      main =  echo (twice 2)\n' > main.ridgun
refuses "lib/helper.ridgun:3:1"

# errors: the same in the program's own file (1.1.39 built both without a word).
new an_import_found_nowhere_in_the_program_does_not_build
printf 'import lib/absent\n\nfn :: main => ()\n      main =  echo 1\n' > main.ridgun
refuses "main.ridgun:1:1"

# context: a file imported by two files is read once (no function twice), and the import of a file
# that imports the program back ends (a cycle is no loop of the loader).
new a_file_imported_by_two_files_and_a_cycle_are_read_once
printf 'module :: base\nfn :: unit => Int\n      unit =  1\n' > base.ridgun
printf 'module :: left\nimport base\nimport right\nfn :: l => Int\n      l =  unit + 10\n' > left.ridgun
printf 'module :: right\nimport base\nimport left\nfn :: r => Int\n      r =  unit + 20\n' > right.ridgun
printf 'import left\nimport right\n\nfn :: main => ()\n      main =  echo l r\n' > main.ridgun
runs "11 21"

# context: one file reached by a path from the working folder and by a path from the folder of the
# program is one file. The program is in `src/test/ridgun` and built by its absolute path; `inf/walk`
# finds `names` through `src/main/ridgun/lib/` from the working folder, the program through
# `../../main/ridgun/lib/`. `names` has no `module ::` line, so its module is its key. The first build
# of 1.1.40 keyed a file by its path as found, read `names` twice and said that `unbox` takes a
# `names__2.Box`.
new a_file_found_from_the_working_folder_and_from_the_program_folder_is_read_once
mkdir -p src/main/ridgun/lib/inf src/test/ridgun
printf 'type Box = Box Int\n\nfn :: box of Int => Box\n      box of n =  Box n\n' > src/main/ridgun/lib/names.ridgun
printf 'module :: inf\n\nimport names\nimport inf.walk\n\nfn :: ready => Bool\n      ready =  True\n' > src/main/ridgun/lib/inf/mod.ridgun
printf 'module :: inf\n\nimport names\n\nfn :: unbox Box => Int\n      unbox (Box n) =  n\n' > src/main/ridgun/lib/inf/walk.ridgun
printf 'import inf\nimport names\n\nfn :: main => ()\n      main =  echo (unbox (box of 3))\n' > src/test/ridgun/t.ridgun
if "$ridgunc" build "$PWD/src/test/ridgun/t.ridgun" -o prog --quiet > build.log 2>&1 && [ "$(./prog 2>&1)" = "3" ]; then
  echo "ok    $name"
else
  echo "FAIL  $name: it did not build and print 3"; cat build.log; failed=1
fi

# errors: a line of the program that starts with a word that is no declaration is an error at its
# place; up to 1.1.39 a line that started with `RGC1` (the header of the Rust compiler's payload)
# was skipped with no word (FINDINGS A123).
new a_line_that_starts_with_rgc1_is_no_declaration
printf 'RGC1 anything\n\nfn :: main => ()\n      main =  echo 1\n' > main.ridgun
refuses "main.ridgun:1:1"

# neighbours: one program reads a bundle written by 1.1.39 (`-- RIDGUNLIB1`, the files between
# markers) and one written by the compiler under test (`-- RIDGUNLIB2`).
new a_bundle_of_1_1_39_and_a_bundle_of_this_compiler_are_read_by_one_program
kit_package "$PWD"
mkdir -p .stable/deps
cat > .stable/deps/old.ridgunlib <<'EOF'
-- RIDGUNLIB1
-- SELF_HOSTED_COMPILER: ridgunc
-- FUNCTIONS: 2
-- TYPES: 0
-- SUMMARY: part:InlineSequential
-- SUMMARY: greet:InlineSequential
@__rg_file__ "src/main/ridgun/lib/old.ridgun"
module :: old


@__rg_mod_enter__ part "src/main/ridgun/lib/old/part.ridgun"
module :: old

fn :: part String => String
      part s =  s + "?"

@__rg_mod_exit__

@__rg_mod_import__ part "src/main/ridgun/lib/old/part.ridgun"
-- import old/part
@__rg_at__ 4

export old/part

fn :: greet String => String
      greet s =  "old " + (part s)
EOF
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["kit", "old"]\n' > build.ridgun
head -1 .stable/deps/kit.ridgunlib | grep -qx -- '-- RIDGUNLIB2' || { echo "FAIL  $name: the bundle of kit is not of the form 2"; failed=1; }
cat > main.ridgun <<'EOF'
import kit
import old

fn :: main => ()
      main =  echo (kit greet "x") (old greet "y") (old part "z")
EOF
runs "hello x! old y? z?"

# errors: a bundle that was changed on its way is refused at the import that names it, with what is wrong
# in it. Up to 1.1.70.0 one with the line ends of another system, or of a form not known, was read as one
# source file, and a line with a word that is none of the form was passed over (FINDINGS E1150).
# bundle_spoiled <case> <text> <sed script>: kit's bundle put through the script; the build says the text.
bundle_spoiled() {
  new "$1"
  kit_package "$PWD"
  sed "$3" .stable/deps/kit.ridgunlib > spoiled && ! cmp -s spoiled .stable/deps/kit.ridgunlib || { echo "FAIL  $name: the bundle was not changed"; failed=1; }
  mv spoiled .stable/deps/kit.ridgunlib
  printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["kit"]\n' > build.ridgun
  printf 'import kit\n\nfn :: main => ()\n      main =  echo (kit greet "x")\n' > main.ridgun
  refuses "$2"
}
bundle_spoiled a_bundle_of_a_later_form_is_refused_at_the_import "main.ridgun:1:1" '1s/2$/3/'
refuses "is of form '3', and this compiler reads the forms 1 and 2"
bundle_spoiled a_bundle_whose_line_ends_were_changed_is_refused "has lines that end in CR LF" "s/\$/$(printf '\r')/"
bundle_spoiled a_bundle_with_a_word_of_no_form_is_refused "has a line that has no place there: '-- DIGETS" 's/^-- DIGEST /-- DIGETS /'
bundle_spoiled a_bundle_with_a_text_that_was_edited_is_refused "does not hold the whole of the file" 's/hello/hallo/'

# A package keeps its bundle in `target/bundles/` and its sources in its folder (FR-COMP-028 point
# 2). The bundle holds the files of the project that built it, the folder above its build folder
# (ADR-0030 point 6, amended for 1.1.42): `import pk.kit` reads `srv` through the bundle and
# `import pk.kit.server.srv` reads it from the folder, one file. Up to 1.1.41 the files of the
# bundle were put under `pk/target/bundles/kit/`, so `srv` was read twice, in both orders
# ("duplicate function definition 'shout'", FINDINGS A134).
new a_package_with_its_bundle_in_target_bundles_and_its_sources_is_read_once
kit_package "$PWD"
rm -rf .stable/deps/kit .stable/deps/kit.ridgunlib
mkdir -p .stable/deps/pk/target/bundles
cp -r kitsrc/src .stable/deps/pk/src
(cd .stable/deps/pk && "$ridgunc" build --lib src/main/ridgun/lib/kit.ridgun -o target/bundles/kit.ridgunlib --quiet > "$tmp/$name/lib2.log" 2>&1) || { echo "FAIL  $name: the bundle of pk was not built"; cat lib2.log; failed=1; }
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["pk"]\n' > build.ridgun
cat > main.ridgun <<'EOF'
import pk.kit
import pk.kit.server.srv

fn :: main => ()
      main =  echo (kit greet "x") (serve name "y")
EOF
runs "hello x! serving y!"
cat > main.ridgun <<'EOF'
import pk.kit.server.srv
import pk.kit

fn :: main => ()
      main =  echo (kit greet "x") (serve name "y")
EOF
name=a_package_with_its_bundle_in_target_bundles_read_in_the_other_order
runs "hello x! serving y!"

# The packages a build may see are the entries of `dependencies` as the parser reads it (FR-COMP-029
# point 2, ADR-0038): here a list on the line after its name, under an `idem ::` header, with a
# comment after it. Up to 1.1.44 ridgunc looked for the text `fn :: dependencies` and the first `[`
# and `]` after it, so this build saw no package (FINDINGS E33).
cat > build.ridgun <<'EOF'
fn :: project name => String
      project name =  "app"

idem :: dependencies => [String]
        dependencies =
          ["old", "pk"]  -- pk: the folder of kit
EOF
name=the_packages_of_a_dependencies_list_on_the_next_line_under_idem_are_seen
runs "hello x! serving y!"
# errors: a package the list does not hold is not seen
printf 'fn :: project name => String\n      project name =  "app"\n\nidem :: dependencies => [String]\n        dependencies =\n          ["old"]\n' > build.ridgun
name=a_package_left_out_of_a_dependencies_list_on_the_next_line_is_not_seen
if "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1; then
  echo "FAIL  $name: the build saw the package pk, which build.ridgun does not list"; failed=1
else
  echo "ok    $name"
fi

# A constructor that two modules declare, one imported and one reached through another module:
# the module pass writes it `DbVal.Foo`, and every table of constructors knows that spelling
# (`ctor spellings`, FR-COMP-012 AC-3). Up to 1.1.41 the fields of a constructor applied as a
# value knew `Foo` alone, so `back 5 == Foo 5` built and stopped when it ran (FINDINGS A135),
# while `back 5 == (Foo 5)` gave the right result.
two_foos() {
  cat > iox.ridgun <<'EOF'
module :: iox

type IoResult = Foo Int | Eof

fn :: io first IoResult => Int
      io first (Foo n) =  n
      io first _ =  0
EOF
  cat > vk.ridgun <<'EOF'
module :: vk

import iox

fn :: one => Int
      one =  io first (Foo 1)
EOF
  cat > dbv.ridgun <<'EOF'
module :: dbv

type DbVal = DbNull | Foo Int

fn :: pick DbVal => Int
      pick (Foo n) =  n
      pick _ =  0
EOF
}
new a_constructor_two_modules_declare_compares_and_maps_as_written
two_foos
cat > main.ridgun <<'EOF'
import dbv
import vk

fn :: back Int => DbVal
      back n =  Foo n

fn :: main => ()
      main =
        echo (back 5 == Foo 5) (Foo 5 == back 5) (back 5 != Foo 6) (back 5 == (Foo 5))
        echo ((([1, 2] map Foo) map pick) fold (a b => a + b) 0) (vk one)
EOF
runs "True True True True
3 1"

# The same when the two types also have one name: the module pass writes `dbv.DbVal.Foo`.
new a_constructor_of_two_types_of_one_name_compares_as_written
two_foos
sed -i 's/IoResult/DbVal/g' iox.ridgun
cat > main.ridgun <<'EOF'
import dbv
import vk

fn :: back Int => DbVal
      back n =  Foo n

fn :: main => ()
      main =  echo (back 5 == Foo 5) (back 5 != Foo 5) (vk one)
EOF
runs "True False 1"

# A field written after its record is the getter of the record (ADR-0031 rule 2, FR-COMP-014
# point 1 amended for 1.1.42): `doc title` is `title doc`, as `s low` is `low s` and as
# `doc -> title` is. Up to 1.1.41 the table of the reading held the functions of the program and
# not its fields: "'doc' is not a function" (FINDINGS A136).
new a_field_after_its_record_is_its_getter
cat > main.ridgun <<'EOF'
type Doc = title: String, pages: Int

fn :: low String => String
      low s =  s + "!"

fn :: f1 String => String
      f1 s =  s low

fn :: f2 Doc => String
      f2 doc =  doc title

fn :: f3 Doc => String
      f3 doc =  doc -> title

fn :: main => ()
      main =
        d = Doc "a" 3
        echo (f1 "x") (f2 d) (f3 d) ((d pages) + 1)
EOF
runs "x! a a 4"

# The field of a type of another module, after a record that module gives.
new a_field_of_an_imported_type_after_its_record
cat > shapes.ridgun <<'EOF'
module :: shapes

type Box = width: Int, height: Int

fn :: unit box => Box
      unit box =  Box 2 3
EOF
cat > main.ridgun <<'EOF'
import shapes

fn :: area Box => Int
      area b =  (b width) * (b height)

fn :: main => ()
      main =  echo (area (unit box)) ((unit box) width)
EOF
runs "6 2"

# A field after a value that is not a record of its type stops the build with the type.
new a_field_after_a_value_of_another_type_is_an_error
cat > main.ridgun <<'EOF'
type Doc = title: String, pages: Int

fn :: main => ()
      main =  echo (5 title)
EOF
refuses "Doc"

# The table of a reading holds the declarations its names resolve to (ADR-0031 rule 1: a name the
# module cannot see does not change how a body is read). `xm` declares `foo` of one operand and only
# `va` imports it; the program declares `foo` of none. Up to 1.1.41 an entry was kept when its name
# resolved to any declaration, so `echo (two) foo` was read as `foo (two)` by the template of `xm`
# ("function '__app__.foo' called with 1 argument(s), expected 0", FINDINGS A137).
new a_function_of_a_module_not_seen_does_not_change_the_reading
cat > xm.ridgun <<'EOF'
module :: xm

fn :: foo String => String
      foo s =  s + "?"
EOF
cat > va.ridgun <<'EOF'
module :: va

import xm

fn :: two => String
      two =  foo "b"
EOF
cat > main.ridgun <<'EOF'
import va

fn :: foo => String
      foo =  "mine"

fn :: main => ()
      main =  echo (two) foo
EOF
runs "b? mine"

# Names of one operand of another module read left to right after a value (FR-COMP-014 point 1):
# `w low up` is `up (low w)`, `low w up` too, with `low` and `up` imported. Up to 1.1.42 the value
# before a name written whole was its callee, `w (low up)` (FINDINGS A138).
new names_of_an_imported_module_read_left_to_right_after_a_value
cat > txt.ridgun <<'EOF'
module :: txt

fn :: low String => String
      low s =  s + "!"

fn :: up String => String
      up s =  s + "?"
EOF
cat > main.ridgun <<'EOF'
import txt

fn :: main => ()
      main =
        w = "x"
        echo (w low up) (low w up) (w low up low)
EOF
runs "x!? x!? x!?!"

# A name that takes operands, imported from another module, at the head of a call is the callee of
# the name written whole after it, and an imported name without operands is a value (FR-COMP-014
# point 1, ADR-0033 point 4): `plus double 3 4` is `plus (double 3) 4`, `greeting low up` is
# `up (low greeting)`. 1.1.43 read `plus double 3 4` as `double plus` (FINDINGS A139).
new a_name_of_an_imported_module_at_the_head_is_the_callee_of_the_call_after_it
cat > ar.ridgun <<'EOF'
module :: ar

op :: Int plus Int => Int
      a plus b =  a + b

fn :: double Int => Int
      double x =  x * 2

fn :: greeting => String
      greeting =  "hi"

fn :: low String => String
      low s =  s + "!"

fn :: up String => String
      up s =  s + "?"
EOF
cat > main.ridgun <<'EOF'
import ar

fn :: main => ()
      main =  echo (plus double 3 4) (greeting low up)
EOF
runs "10 hi!?"

# result, context: an app that imports a bundle sees the module the bundle is named after, whatever
# file the bundle holds first. The own file of `tkit` imports `tkit/base/text`, which imports a file
# of another module (`text_internals`); the graph gives that file first. Up to 1.1.67 the bundle
# stored the files in the order of the graph, and the reader takes a bundle as its first file, so
# `import tkit` saw `text_internals` and not `shout` (Solstice RG-139). The names of
# `text_internals` stay inside the library.
new importing_a_bundle_gives_the_module_it_is_named_after
mkdir -p tsrc/src/main/ridgun/lib/tkit/base .stable/deps
printf 'module :: text_internals\n\nfn :: bang => String\n      bang =  "!"\n' > tsrc/src/main/ridgun/lib/tkit/base/text_internals.ridgun
printf 'module :: tkit\n\nimport tkit/base/text_internals\n\nfn :: shout String => String\n      shout s =  s + bang\n' > tsrc/src/main/ridgun/lib/tkit/base/text.ridgun
printf 'module :: tkit\n\nimport tkit/base/text\nexport tkit/base/text\n' > tsrc/src/main/ridgun/lib/tkit.ridgun
(cd tsrc && "$ridgunc" build --lib src/main/ridgun/lib/tkit.ridgun -o "$tmp/$name/.stable/deps/tkit.ridgunlib" --quiet > "$tmp/$name/lib.log" 2>&1) || { echo "FAIL  $name: the bundle of tkit did not build"; cat lib.log; failed=1; }
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["tkit"]\n' > build.ridgun
printf 'import tkit\n\nfn :: main => ()\n      main =  echo (shout "a")\n' > main.ridgun
runs "a!"
printf 'import tkit\n\nfn :: main => ()\n      main =  echo bang\n' > main.ridgun
name=the_names_of_a_file_of_another_module_stay_inside_the_bundle
refuses "bang"

# result: a bundle writes each file at one path, without `.` or `..` parts (ADR-0030 point 6), the
# library's own file first. Up to 1.1.67 a file found from another folder kept the folders the
# import went through (`./tkit/base/../../tkit/base/text_internals.ridgun`, Solstice RG-139).
name=a_bundle_writes_each_file_at_one_path_and_its_own_file_first
if grep -a '^-- FILE \|^-- AT ' .stable/deps/tkit.ridgunlib | grep -qF '..'; then
  echo "FAIL  $name: a path of the bundle has '..'"; grep -a '^-- FILE \|^-- AT ' .stable/deps/tkit.ridgunlib; failed=1
elif [ "$(grep -a -m1 '^-- FILE ' .stable/deps/tkit.ridgunlib)" != "-- FILE src/main/ridgun/lib/tkit.ridgun" ]; then
  echo "FAIL  $name: the first file is not the library's own"; grep -a '^-- FILE ' .stable/deps/tkit.ridgunlib; failed=1
else
  echo "ok    $name"
fi

# context, result: an import is looked for from the folder of the file that writes it (ADR-0030
# point 6: beside the importer, then the project, then a package), whatever program is built. `slug`
# writes `import str`; beside it is `str.ridgun`, and the package `str` is a bundle of that name. From
# `main.ridgun` at the root and from `run.ridgun` in `lib/sk/`, `slug` reads its sibling. Up to
# 1.1.67 the folder of a file found by an import was the folder of the importer joined with the
# folders of the spec (`./sk/base`, `lib/sk/sk/base`), so both read the package, and `slug` built as
# the entry read its sibling (Solstice RG-140: `stable check` passed, `stable build` failed).
new an_import_is_looked_for_from_the_folder_of_the_file_that_writes_it
mkdir -p src/main/ridgun/lib/sk/base .stable/deps strsrc/src/main/ridgun/lib
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["str"]\n' > build.ridgun
printf 'module :: str\n\nfn :: where from String => String\n      where from s =  s + " from the package"\n' > strsrc/src/main/ridgun/lib/str.ridgun
(cd strsrc && "$ridgunc" build --lib src/main/ridgun/lib/str.ridgun -o "$tmp/$name/.stable/deps/str.ridgunlib" --quiet > "$tmp/$name/lib.log" 2>&1) || { echo "FAIL  $name: the bundle of str did not build"; cat lib.log; failed=1; }
printf 'module :: sk\n\nfn :: where from String => String\n      where from s =  s + " from beside"\n' > src/main/ridgun/lib/sk/base/str.ridgun
printf 'module :: sk\n\nimport str\n\nfn :: told String => String\n      told s =  where from s\n' > src/main/ridgun/lib/sk/base/slug.ridgun
printf 'import sk/base/slug\n\nfn :: main => ()\n      main =  echo (told "x")\n' > main.ridgun
runs "x from beside"
name=an_import_is_looked_for_from_the_folder_of_its_file_from_another_entry
printf 'import sk/base/slug\n\nfn :: main => ()\n      main =  echo (told "y")\n' > src/main/ridgun/lib/sk/run.ridgun
if "$ridgunc" build src/main/ridgun/lib/sk/run.ridgun -o prog2 --quiet > build2.log 2>&1 && [ "$(./prog2 2>&1)" = "y from beside" ]; then
  echo "ok    $name"
else
  echo "FAIL  $name: printed '$(./prog2 2>&1)', expected 'y from beside'"; cat build2.log; failed=1
fi

# result, context: a file two bundles hold is the file of its project (ADR-0030 point 7): `bbb` imports
# `aaa` of its own project, each is a bundle, and a program imports both. Up to 1.1.68.171 the file had a
# path under the folder of each bundle and was read twice: "duplicate function definition 'twice'" and an
# internal error (FINDINGS E651).
new a_file_two_bundles_of_one_project_hold_is_one_file
mkdir -p p/src use/.stable/deps
printf 'fn :: project name => String\n      project name =  "both"\n' > p/build.ridgun
printf 'module :: aaa\n\nfn :: twice Int => Int\n      twice x =  x + x\n' > p/src/aaa.ridgun
printf 'module :: bbb\n\nimport aaa\n\nfn :: four Int => Int\n      four x =  aaa twice (aaa twice x)\n' > p/src/bbb.ridgun
# bundle_of <module>: the bundle of a file of the project `p`, among the packages of the program.
bundle_of() { (cd "$tmp/$1/p" && "$ridgunc" build --lib "src/$2.ridgun" -o "$tmp/$1/use/.stable/deps/$2.ridgunlib" --quiet > lib.log 2>&1) || { echo "FAIL  $name: the bundle of $2 did not build"; cat "$tmp/$1/p/lib.log"; failed=1; }; }
bundle_of $name aaa; bundle_of $name bbb
two=$name
cd use || exit 1
printf 'import aaa\nimport bbb\n\nfn :: main => ()\n      main =  echo (aaa twice 1) (bbb four 1)\n' > main.ridgun
runs "2 4"
name=a_file_two_bundles_of_one_project_hold_is_one_file_in_the_other_order
printf 'import bbb\nimport aaa\n\nfn :: main => ()\n      main =  echo (aaa twice 1) (bbb four 1)\n' > main.ridgun
runs "2 4"
# errors: one of the two bundles was built from another text of the file.
name=a_file_two_bundles_hold_with_two_texts_stops_the_build
printf 'module :: aaa\n\nfn :: twice Int => Int\n      twice x =  2 * x\n' > ../p/src/aaa.ridgun
bundle_of $two aaa
refuses "the file 'src/aaa.ridgun' of the project 'both' is reached in two places with two texts, the bundle '.stable/deps/bbb.ridgunlib' and the bundle '.stable/deps/aaa.ridgunlib'"
# errors: bundles of no project leave the file known by its place; the second definition is said with
# both places and what to do, and is no internal error.
name=a_file_two_bundles_of_no_project_hold_is_said_with_its_two_places
rm ../p/build.ridgun
bundle_of $two aaa; bundle_of $two bbb
refuses "duplicate function definition 'twice"
if grep -qF 'internal error' build.log || ! grep -qF 'the first definition is here' build.log || ! grep -qF 'records no project for it' build.log; then
  echo "FAIL  $name: the two places are not said, or an internal error is"; cat build.log; failed=1
fi

# result, context: the clauses of one function in two files of its module (FR-COMP-005 point 3), whose
# names are bound at one byte of each file: a name is known by its file and its byte. Up to 1.1.68.171
# the two were one local: an internal error, "local 1 is bound twice in the function" (FINDINGS E651).
new clauses_of_one_function_in_two_files_bind_their_own_names
printf 'module :: kinds\n\ntype Shade = Light Int | Dark Int\n' > kinds.ridgun
printf 'module :: tones\n\nimport kinds\n\nfn :: tone Shade => Int\n      tone (Light n) =  n + 1\n' > tones1.ridgun
printf 'module :: tones\n\nimport kinds\n\nfn :: tone Shade => Int\n      tone (Dark  n) =  n * 10\n' > tones2.ridgun
printf 'import kinds\nimport tones1\nimport tones2\n\nfn :: main => ()\n      main =  echo (tone (Light 1)) (tone (Dark 2))\n' > main.ridgun
runs "2 20"

# result, neighbours: the word of a module goes with the name that follows it (ADR-0028 rule 4); an operand is written by
# the scope: a constructor with no field, one of a local type, a function of no operand, a function in parentheses, and
# a name the module has too, which is the one of the scope (FR-COMP-012 point 3).
new an_operand_after_the_word_of_a_module_is_read_by_the_scope
printf 'module :: boxes\n\ntype Box A = Box A Int\n\nfn :: kept A Int => Box A\n      kept x n =  Box x n\n\nfn :: held (Box A) A => A\n      held (Box x 0) _ =  x\n      held (Box _ _) y =  y\n\nfn :: base => Int\n      base =  900\n' > boxes.ridgun
printf 'import boxes as bx\n\ntype Built = Busy | Same Int\n\nfn :: said Built => String\n      said Busy =  "busy"\n      said (Same n) =  "same {n}"\n\nfn :: base => Int\n      base =  7\n\nfn :: twice Int => Int\n      twice n =  n * 2\n\nfn :: main => ()\n      main =\n        echo (bx held (bx kept False 1) True) (said (bx held (bx kept Busy 0) Busy))\n        echo (said (bx held (bx kept Busy 1) (Same 3))) (bx held (bx kept 1 1) (twice 21)) (bx held (bx kept 1 1) base)\n' > main.ridgun
runs "True busy
same 3 42 7"

# context, errors: a build kept for a program (driver/cache) answers only the same build again. Up to
# 1.1.68.172 the mode was no part of its key, so a program built once was never judged by `--strict`
# (FINDINGS E698).
new a_program_built_without_strict_is_judged_with_strict
printf 'fn :: added Int Int => Int\n      added a b =  (a, b) ->\n        | (0, y) => y\n        | (x, y) => x + y\n\nfn :: main => ()\n      main =  echo (added 1 2)\n' > main.ridgun
runs "3"
if XDG_CACHE_HOME=$tmp/cache "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1 && ! XDG_CACHE_HOME=$tmp/cache "$ridgunc" build main.ridgun -o prog --strict --quiet > build.log 2>&1; then
  echo "ok    $name (strict)"
else
  echo "FAIL  $name: the strict build of a program with a strict fault did not stop"; cat build.log; failed=1
fi

# result, neighbours: a package keeps its modules in five places, its own folder one of them (FR-COMP-028 point 2), and an
# import without the package looks in each, as one that names it does.
new a_module_in_each_place_of_a_package_is_found_with_the_package_and_without_it
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["pk@1.0"]\n' > build.ridgun
mkdir -p .stable/deps/pk/src/main/ridgun/lib
printf 'fn :: of top => Int\n      of top =  1\n' > .stable/deps/pk/topm.ridgun
printf 'fn :: of lib => Int\n      of lib =  2\n' > .stable/deps/pk/src/main/ridgun/lib/libm.ridgun
printf 'fn :: of main => Int\n      of main =  3\n' > .stable/deps/pk/src/main/ridgun/mainm.ridgun
printf 'import topm\nimport libm\nimport mainm\n\nfn :: main => ()\n      main =  echo (of top) (of lib) (of main)\n' > main.ridgun
runs "1 2 3"
printf 'import pk.topm\nimport pk.libm\nimport pk.mainm\n\nfn :: main => ()\n      main =  echo (of top) (of lib) (of main)\n' > main.ridgun
runs "1 2 3"

# errors: two packages with the module in their own folders are both named (FR-COMP-028 point 3).
new a_module_in_the_folders_of_two_packages_is_ambiguous
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["pa", "pb"]\n' > build.ridgun
mkdir -p .stable/deps/pa .stable/deps/pb
for p in pa pb; do printf 'fn :: of both => Int\n      of both =  1\n' > .stable/deps/$p/both.ridgun; done
printf 'import both\n\nfn :: main => ()\n      main =  echo (of both)\n' > main.ridgun
refuses "the packages 'pa' and 'pb' both have it"

# errors, context: a package the project does not list is named wherever it is installed, in the folder of the home and in
# a folder above the project (FR-COMP-029 point 4).
new a_hidden_package_is_named_wherever_it_is_installed
home=$HOME; HOME=$PWD/home; export HOME
mkdir -p home/.omni/lib/ph .stable/deps/pu app
printf 'fn :: of home => Int\n      of home =  1\n' > home/.omni/lib/ph/homem.ridgun
printf 'fn :: of up => Int\n      of up =  1\n' > .stable/deps/pu/upm.ridgun
cd app
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  []\n' > build.ridgun
printf 'import homem\n\nfn :: main => ()\n      main =  echo (of home)\n' > main.ridgun
refuses "module 'homem' is in the package 'ph', which build.ridgun does not list in its dependencies; add it with 'stable add ph'"
printf 'import upm\n\nfn :: main => ()\n      main =  echo (of up)\n' > main.ridgun
refuses "module 'upm' is in the package 'pu', which build.ridgun does not list in its dependencies; add it with 'stable add pu'"
printf 'import ph.homem\n\nfn :: main => ()\n      main =  echo (of home)\n' > main.ridgun
refuses "is in the package 'ph', which build.ridgun does not list"

# context, neighbours: outside a project the packages of the folder and of the five above it are seen, and no farther
# (FR-COMP-029).
new outside_a_project_the_packages_of_the_five_folders_above_are_seen
mkdir -p .stable/deps/pu 1/2/3/4/5/6
printf 'fn :: of up => Int\n      of up =  5\n' > .stable/deps/pu/upm.ridgun
printf 'import pu.upm\n\nfn :: main => ()\n      main =  echo (of up)\n' > 1/2/3/4/5/main.ridgun
cp 1/2/3/4/5/main.ridgun 1/2/3/4/5/6/main.ridgun
cd 1/2/3/4/5
runs "5"
cd 6
refuses "'import pu.upm' names no module"
HOME=$home; export HOME

# errors, context: a `build.ridgun` that does not read stops the build, said once at the place that asked for it with its own place: the
# entry for the working folder, the import for the folder of a package (FR-COMP-029, FINDINGS E1009).
new a_build_file_that_does_not_read_is_said
torn='fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["pk"] ]\n'
printf "$torn" > build.ridgun
printf 'fn :: main => ()\n      main =  echo 1\n' > main.ridgun
refuses "syntax error at main.ridgun:1:1: the \`build.ridgun\` of a project does not read, at build.ridgun:5:"
new the_build_file_of_a_package_that_does_not_read_is_said_once_at_the_import
printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["pk"]\n' > build.ridgun
mkdir -p .stable/deps/pk
printf "$torn" > .stable/deps/pk/build.ridgun
printf 'fn :: one => Int\n      one =  1\n' > .stable/deps/pk/onem.ridgun
printf 'fn :: two => Int\n      two =  2\n' > .stable/deps/pk/twom.ridgun
printf 'import pk.onem\nimport pk.twom\n\nfn :: main => ()\n      main =  echo one two\n' > main.ridgun
refuses "/.stable/deps/pk/build.ridgun:5:"
if [ "$(grep -c 'does not read, at' build.log)" -eq 1 ] && grep -q '^syntax error at main.ridgun:1:' build.log; then echo "ok    $name (once)"; else echo "FAIL  $name: said more than once, or not at the import"; cat build.log; failed=1; fi

cd /
[ "$failed" -eq 0 ] && echo "all module cases hold"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
