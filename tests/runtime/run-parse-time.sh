#!/bin/sh
# @seconds 1500
# @tests TS-COMP-013
# @tests TS-COMP-041
# @tests TS-COMP-034
# aspect: speed, result, memory, neighbours
# Six of these measures found FINDINGS B28 (the module pass read every name for each call and
# each module) in the gate of 1.1.26: family 4 000 took 73.7 s, long names 4 000 took 301 s.
# The reading of a program grows with its size, not with its square. Each case below is a program
# made at a size n; `ridgunc check` of it (the loader with the lexer, the module pass and the
# rewrites, the checker) runs at n, 2n and 4n, and its instructions and its peak resident memory
# grow by two steps, the second under 2.4 times the first (tests/runtime/growth.sh, ASSUMPTIONS
# A35). `measure` at the end gives each case its n for the instructions, its n for the memory (larger:
# a structure that grows by doubling makes uneven steps at small sizes), and a size whose program
# prints the right number. A case names the phase it was written for; the check holds the phases
# before it too.
#   1. A family of functions whose names start with the same word (`calc s1`, `calc s2`, ...), each
#      with three clauses and `let` statements that call the one before.
#   2. A program that imports N modules of 20 functions each.
#   3. N types in 20 modules (constructors, records, other names for Int).
#   4. A family of functions with long names that differ only in the middle (the first 24 and the
#      last 24 characters are the same in all), declared in the order of their texts. Names that
#      come in order made a list of a tree that was not kept level, and names alike made one of a
#      tree ordered by a number made of a part of the name (15 s for 4000). The map of names is a
#      level tree in the order of the texts (names.ridgun, 1.0.80): its depth does not depend on the
#      names.
#   5. The phase "typecheck and analysis" of a family of functions that go through the parts of the
#      type checker joined with alternatives in 1.1.7 (FR-COMP-038 AC 17): a constructor pattern, a
#      function given as a parameter and called, a lambda, a generic function, a field written with
#      `with`, statements that bind names, a call with a list of arguments.
#   6. A program that reaches the functions of N modules through a module that offers them all with
#      `export`, each call naming its function without the module. Every name is found by the
#      lookups of the parser that 1.1.8 joined with alternatives (FR-COMP-038 AC 17): the module
#      itself, its imports, then what they offer.
#   7. A family of functions whose alternatives end with an alternative that takes every value, a
#      name and a tuple of names, nested two levels deep and followed by an alternative of the outer
#      level (FR-COMP-038 Alternatives 13, 1.1.9). The parser asks of each alternative whether its
#      pattern takes every value. The program prints the sum and the value of the outer alternative
#      (1.1.8 stopped at run time there).
#   8. A family of functions whose guards take several lines, follow statements, nest and end by the
#      column of the next line, one line leaving two levels at once (FR-COMP-041, 1.1.11). The lexer
#      reads the column of every line. The program prints the sum.
#   9. The lexer (phase "load source and imports", which tokenizes each file since 1.1.40, ADR-0036;
#      "tokenize" up to 1.1.39) of the programs of 8 and of 1: the 4000 of 8 within 2000 ms of that
#      phase (FINDINGS B27: the layout pass of the lexer put each end of a level under the line
#      breaks written before it, and 1.1.19 spent 7.3 s on the 2000 of 8; the breaks are now held
#      back, `lay newlines`).
#  10. The phase "typecheck and analysis" of a family of functions where declared types meet an Int
#      they embed and a constructor two types have (TASK-0116 step 5, `agree`). The program prints
#      the total.
#  11. The lexer ("load source and imports") on one line of N numbers in a list (ADR-0034: the lexer
#      gives each token of a line its column, counted from the token before it, so a line costs its
#      length and not its square; the newline keeps the places of its line). The program prints the
#      sum.
#  12. The phase "parse" of one line of N calls in a list (ADR-0034: each call keeps the tokens
#      where it is written, and its place is found in them only for an error; a place found for each
#      call would cost the rest of the line each time). The program prints the sum.
#  13. The phase "typecheck and analysis" of N functions whose lines are applications, nested and
#      side by side (ADR-0035: each one is checked inside the place where it is written, `EAt`, and
#      the place is found only for an error). The program prints the total.
#  14. The phase "parse" of N functions whose lines call names written with their module, an
#      operator of several parts through the alias of its module included (`m.scale x by 2`,
#      `g.clamp x between 0 and 10`, `m.scale twice x`) (1.1.38, FINDINGS E18, A57: the reader puts
#      the names of the module written before a word in the table of each reading, `rd qualified
#      entries`). The program prints the sum.
#  15. The phase "load source and imports" of a program of N modules that each import the package
#      `kit` (its bundle and its folder in .stable/deps) and its module `kit/server/srv` by path
#      (ADR-0030 point 6, 1.1.39: the loader finds the file of each import before it decides, and
#      keeps the place of an import so that it looks for it once). The program prints the total.
#  16. The phase "load source and imports" of a program of N files that each import a module one of
#      their own sections declares (1.1.41, FINDINGS A132: the loader reads the project, then
#      answers each import the project has no file for by the module of its name, by a map, not by a
#      walk of every answer for every import). The program prints the total.
#  17. The phase "parse" of N record types of two fields, each field written after its record in a
#      function (`(r a1) + (r b1)`) (1.1.42, FINDINGS A136: the fields of the program are names of
#      the reading, in the table of every reading, `scope field entries`). The program prints the
#      value of the last function.
#  18. The phase "parse" of one line of N calls in parentheses joined by `+` (1.1.42, FINDINGS B29:
#      a reading takes the words of its items and not those in parentheses, which are read by their
#      own reading; 1.1.41 spent 2.4 s on 1000 and 10.2 s on 2000). The program prints the sum.
#  19. The phase "parse" of N functions whose signatures, patterns and bodies are groups of every
#      kind: a tuple and a list in a type, a tuple, a cons and a constructor in parentheses as
#      patterns, a list, a tuple and calls in parentheses in the body (1.1.47, FR-COMP-041 point 10,
#      FINDINGS A140: every reader of a group asks for its closer). The program prints the total.
#  20. The phase "parse" of N `arch ::` functions, each with a portable definition and a variant
#      whose body is a block of two lines (1.1.48, FINDINGS A142: every line the expansion writes
#      has a newline with places, `newline from`, `cpu variant calls`). The program prints the
#      total.
#  21. One call nested N deep in parentheses, `grow (grow (... (grow xs)))` (1.1.68.52, FINDINGS
#      E79: each `(` walked its group to the end for a `=>`). The program prints the length.
# Why (docs/compiler/FINDINGS.md B4, B5, B7), all in `parser.ridgun` up to 1.0.67:
#   - The arities of the program were kept by the first word of their names, and each function
#     tried every entry that started with one of its words: 4000 functions of one family spent
#     11.9 s there, 0.9 s now.
#   - The walk that rewrites every function called itself through functions of more than eight
#     parameters, so each call waited for the next and held the list of the functions so far:
#     the list was copied for each function (16 000 functions: 2.3 GB and 3.2 s in that walk,
#     0.2 GB and 1.2 s now).
#   - Each type, field and constructor read the whole list of the types to learn whether
#     another module declares the same name (B25): 2000 types spent 2.1 s there.
# Found by the growth of 16 and 20 (FINDINGS E73 and E72, 1.1.68.51), and of the nested call of
# tests/runtime/run-lowering-size.sh (E79, 1.1.68.52, case 21 here):
#   - Each name of a body asked every module of a tier of its module whether it declares the name:
#     the main file of 16, which imports the N files and says their N names, cost N × N. The tier
#     and the modules that declare the name now meet by a walk of the smaller set.
#   - The check of the operations of the processor gave each unit the choice of a variant for every
#     operation of the program: N `arch ::` functions cost N × N. A unit holds the choices of the
#     operations it reaches.
#   - Each `(` walked its group to its `)` to learn whether a `=>` makes it a lambda: a call nested
#     N deep cost N × N. The first item of a group, read as an expression, says when to ask: only a
#     group whose item ends at neither its `)` nor a `,` is asked.
# Run from the repository root:  sh tests/runtime/run-parse-time.sh
set -u
ulimit -v 6000000
repo=$PWD
ridgunc=${RIDGUNC:-$PWD/bin/ridgunc}
case $ridgunc in /*) ;; *) ridgunc=$PWD/$ridgunc ;; esac
RIDGUN_JOBS=${RIDGUN_JOBS:-4}; export RIDGUN_JOBS
base=${XDG_CACHE_HOME:-$HOME/.cache}/ridgun-tests
mkdir -p "$base" || exit 1
tmp=$(mktemp -d "$base/parsetime.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1

# gen_family <n> <file>: calc s0 .. calc sn; each calls the one before in two of its three
# clauses, through `let` statements. `calc sn 2 0` gives n - 1.
gen_family() {
  awk -v n="$1" 'BEGIN {
    print "fn :: calc s0 Int Int => Int"
    print "      calc s0 _ y =  y"
    for (i = 1; i <= n; i++) {
      p = i - 1
      print ""
      print "fn :: calc s" i " Int Int => Int"
      print "      calc s" i " 0 y =  y"
      print "      calc s" i " 1 y ="
      print "        a = calc s" p " 0 y"
      print "        b = a + 1"
      print "        b"
      print "      calc s" i " x y ="
      print "        a = calc s" p " x y"
      print "        b = calc s" p " 0 a"
      print "        c = (calc s" p " 1 b) - a"
      print "        a + c"
    }
    print ""
    print "fn :: main => ()"
    print "      main ="
    print "        echo (calc s" n " 2 0)"
  }' > "$2"
}

# gen_middle <n> <file>: n functions `the total of the rows of table <w> after the last change
# of the day`, <w> a word of five letters made of the number of the function (a number would
# be an argument), each one calling the one before. The last gives n.
gen_middle() {
  awk -v n="$1" 'function w(i,   s, k) { s = ""; for (k = 0; k < 5; k++) { s = substr("abcdefghij", i % 10 + 1, 1) s; i = int(i / 10) } return s }
  BEGIN {
    a = "the total of the rows of table "; z = " after the last change of the day"
    print "fn :: " a w(0) z " Int => Int"
    print "      " a w(0) z " y =  y"
    for (i = 1; i <= n; i++) {
      print ""
      print "fn :: " a w(i) z " Int => Int"
      print "      " a w(i) z " y =  (" a w(i - 1) z " y) + 1"
    }
    print ""
    print "fn :: main => ()"
    print "      main =  echo (" a w(n) z " 0)"
  }' > "$2"
}

# gen_modules <n> <dir>: modules m1 .. mn of 20 functions each (`f1` .. `f20`: inside a module its
# names do not start with its word, ADR-0028 rule 2), and a main.ridgun that imports them all and
# prints (m1 f1 1) + (mn f20 1) = 2 + 21.
gen_modules() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    for (i = 1; i <= n; i++) {
      f = d "/m" i ".ridgun"
      for (j = 1; j <= 20; j++) {
        print "fn :: f" j " Int => Int" > f
        print "      f" j " x =  x + " j > f
        print "" > f
      }
      close(f)
    }
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) print "import m" i > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo ((m1 f1 1) + (m" n " f20 1))" > f
  }'
}

# gen_types <n> <dir>: 20 modules with n types in all, and a main.ridgun that imports them.
# Of every four types, two have three constructors, one is a record of two fields and one is
# another name for Int. Each module has `size`, called `t20 size` from outside (ADR-0028 rule 2). The program prints (size of a value of the last module) + a field = 7.
gen_types() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    per = n / 20
    for (i = 1; i <= 20; i++) {
      f = d "/t" i ".ridgun"
      for (j = 1; j <= per; j += 4) {
        k = i "x" j
        print "type Shape" k " = Round" k " Int | Flat" k " Int Int | Blank" k > f
        print "" > f
        print "type Tone" k " = Dark" k " | Pale" k " Int | Mixed" k " Int Int" > f
        print "" > f
        print "type Pair" k " =" > f
        print "  left" k ": Int" > f
        print "  right" k ": Int" > f
        print "" > f
        print "type Count" k " = Int" > f
        print "" > f
      }
      print "fn :: size Shape" i "x1 => Int" > f
      print "      size (Round" i "x1 r) =  r" > f
      print "      size (Flat" i "x1 a b) =  a + b" > f
      print "      size Blank" i "x1 =  0" > f
      close(f)
    }
    f = d "/main.ridgun"
    for (i = 1; i <= 20; i++) print "import t" i > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo ((t20 size (Flat20x1 1 2)) + (right1x1 (Pair1x1 3 4)))" > f
  }'
}

# gen_exports <n> <dir>: the modules of gen_modules, a facade that imports and exports them
# all, and a main.ridgun that imports only the facade and calls one function of each module.
# The program prints the sum of (mi f(i % 20 + 1) 1) for i from 1 to n.
gen_exports() {
  gen_modules "$1" "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/facade.ridgun"
    for (i = 1; i <= n; i++) print "import m" i > f
    for (i = 1; i <= n; i++) print "export m" i > f
    close(f)
    f = d "/main.ridgun"
    print "import facade" > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =" > f
    print "        t0 = 0" > f
    for (i = 1; i <= n; i++) print "        t" i " = t" (i - 1) " + (m" i " f" (i % 20 + 1) " 1)" > f
    print "        echo t" n > f
  }'
}

# exports_total <n>: what the program of gen_exports <n> prints.
exports_total() {
  awk -v n="$1" 'BEGIN { t = 0; for (i = 1; i <= n; i++) t += 1 + (i % 20 + 1); print t }'
}

# gen_checks <n> <file>: step s0 .. step sn; each takes a box apart, calls `apply` with a
# lambda, `pick` (generic) and writes a field with `with`, then calls the one before.
# The program prints the total: the sum of 2 + (i % 7) for i from 1 to n.
gen_checks() {
  awk -v n="$1" 'BEGIN {
    print "type Box = Box Int Int | Empty"
    print ""
    print "type Acc = total: Int, count: Int"
    print ""
    print "fn :: pick T T Bool => T"
    print "      pick a b first ="
    print "        | first => a"
    print "        | otherwise => b"
    print ""
    print "fn :: apply (Int => Int) Int => Int"
    print "      apply f x =  f x"
    print ""
    print "fn :: step s0 Box Acc => Acc"
    print "      step s0 _ acc =  acc"
    for (i = 1; i <= n; i++) {
      p = i - 1
      print ""
      print "fn :: step s" i " Box Acc => Acc"
      print "      step s" i " Empty acc =  acc"
      print "      step s" i " (Box a b) acc ="
      print "        x = apply (v => v + 1) a"
      print "        y = pick x b True"
      print "        step s" p " (Box a b) (acc with total = (total acc) + y + " (i % 7) ")"
    }
    print ""
    print "fn :: main => ()"
    print "      main =  echo (total (step s" n " (Box 1 5) (Acc 0 0)))"
  }' > "$2"
}

# gen_ends <n> <file>: step s0 .. step sn on a Maybe Int; in each, the inner alternatives end with
# `| hit =>` and `| (a, b) =>`, and `| Nothing => acc` belongs to the outer alternatives.
gen_ends() {
  awk -v n="$1" 'BEGIN {
    print "fn :: step s0 (Maybe Int) Int => Int"
    print "      step s0 _ acc =  acc"
    for (i = 1; i <= n; i++) {
      p = i - 1
      print ""
      print "fn :: step s" i " (Maybe Int) Int => Int"
      print "      step s" i " m acc =  m ->"
      print "        | Some v =>"
      print "          v ->"
      print "            | 0 => step s" p " m acc"
      print "            | hit =>"
      print "              (acc, hit) ->"
      print "                | (a, b) => step s" p " m (a + b + " (i % 5) ")"
      print "        | Nothing => acc"
    }
    print ""
    print "fn :: main => ()"
    print "      main =  echo (step s" n " (Some 3) 0) (step s" n " Nothing 5)"
  }' > "$2"
}

# ends_total <n>: what the program of gen_ends <n> prints.
ends_total() {
  awk -v n="$1" 'BEGIN { t = 0; for (i = 1; i <= n; i++) t += 3 + (i % 5); print t " 5" }'
}

# gen_layout <n> <file>: lay s0 .. lay sn; each has guards whose options take several lines,
# guards after statements, a nested level and a line that leaves two levels at once. The
# lexer reads the column of each line (FR-COMP-041, 1.1.11). `lay sn 7 0` gives layout_total n.
gen_layout() {
  awk -v n="$1" 'BEGIN {
    print "fn :: lay s0 Int Int => Int"
    print "      lay s0 _ acc =  acc"
    for (i = 1; i <= n; i++) {
      p = i - 1
      print ""
      print "fn :: lay s" i " Int Int => Int"
      print "      lay s" i " x acc ="
      print "        a = x % 3"
      print "        b ="
      print "          | a == 0 =>"
      print "            c = x + 1"
      print "            | c > 5 => c"
      print "            | otherwise =>"
      print "              d = c * 2"
      print "              d + 1"
      print "          | a == 1 => x"
      print "          | otherwise => 0"
      print "        lay s" p " x (acc + b + " (i % 5) ")"
    }
    print ""
    print "fn :: main => ()"
    print "      main =  echo (lay s" n " 7 0) (lay s" n " 6 0)"
  }' > "$2"
}

# layout_total <n>: what the program of gen_layout <n> prints (7 % 3 == 1 gives 7; 6 % 3 == 0
# gives 7, since 6 + 1 > 5).
layout_total() {
  awk -v n="$1" 'BEGIN { t = 0; for (i = 1; i <= n; i++) t += 7 + (i % 5); print t " " t }'
}

# checks_total <n>: what the program of gen_checks <n> prints.
checks_total() {
  awk -v n="$1" 'BEGIN { t = 0; for (i = 1; i <= n; i++) t += 2 + (i % 7); print t }'
}

# gen_meets <n> <file>: meet s0 .. meet sn; each gives an Int where a `Num` is expected, takes a
# `Num` apart, and gives `Red` (a constructor of `Light` and of `Paint`) where a `Light` is
# expected, then calls the one before with the Int i % 5. The program prints the total (meets_total).
gen_long() {
  awk -v n="$1" 'BEGIN {
    printf "fn :: total [Int] Int => Int\n      total [] acc =  acc\n      total (x:xs) acc =  total xs (acc + x)\n\nfn :: main => ()\n      main =  echo (total [";
    for (i = 1; i <= n; i++) { printf "%s%d", (i > 1 ? ", " : ""), i }
    print "] 0)"
  }' > "$2"
}

gen_calls() {
  awk -v n="$1" 'BEGIN {
    printf "fn :: inc Int => Int\n      inc n =  n + 1\n\nfn :: total [Int] Int => Int\n      total [] acc =  acc\n      total (x:xs) acc =  total xs (acc + x)\n\nfn :: main => ()\n      main =  echo (total [";
    for (i = 1; i <= n; i++) { printf "%sinc %d", (i > 1 ? ", " : ""), i }
    print "] 0)"
  }' > "$2"
}

gen_placed() {
  awk -v n="$1" 'BEGIN {
    printf "fn :: inc Int => Int\n      inc n =  n + 1\n\nfn :: add Int Int => Int\n      add a b =  a + b\n\n"
    for (i = 1; i <= n; i++) {
      printf "fn :: f%d Int => Int\n      f%d n =\n        a = inc (inc n)\n        b = add a (inc a)\n        add b (add a 1)\n\n", i, i
    }
    printf "fn :: main => ()\n      main =  echo (0"
    for (i = 1; i <= n; i++) { printf " + (f%d %d)", i, i }
    print ")"
  }' > "$2"
}

# f i: a = i + 2, b = 2a + 1 = 2i + 5, result b + a + 1 = 3i + 8; the total of i = 1..n is 3n(n+1)/2 + 8n.
placed_total() {
  awk -v n="$1" 'BEGIN { printf "%d", 3 * n * (n + 1) / 2 + 8 * n }'
}

gen_meets() {
  awk -v n="$1" 'BEGIN {
    print "type Num = Int Int | Real Real"
    print ""
    print "type Light = Red | Green"
    print ""
    print "type Paint = Red | Blue"
    print ""
    print "fn :: num value Num => Int"
    print "      num value (Int k) =  k"
    print "      num value (Real _) =  0"
    print ""
    print "fn :: lit Light => Int"
    print "      lit Red =  1"
    print "      lit Green =  0"
    print ""
    print "fn :: meet s0 Num Light Int => Int"
    print "      meet s0 _ _ acc =  acc"
    for (i = 1; i <= n; i++) {
      p = i - 1
      print ""
      print "fn :: meet s" i " Num Light Int => Int"
      print "      meet s" i " x l acc =  meet s" p " " (i % 5) " Red (acc + (num value x) + (lit l))"
    }
    print ""
    print "fn :: main => ()"
    print "      main =  echo (int to str (meet s" n " 0 Red 0))"
  }' > "$2"
}

# meets_total <n>: what the program of gen_meets <n> prints: step i adds 1 for `Red` and the Int
# step i + 1 gave it, (i + 1) % 5, or 0 for step n.
meets_total() {
  awk -v n="$1" 'BEGIN { t = 0; for (i = 1; i <= n; i++) { t += 1; if (i < n) t += (i + 1) % 5 } print t }'
}

# parse_ms <dir> <file> <out> [<phase>]: the best of two builds run in <dir>, in ms, of the
# phase (default "parse"); 0 when the build fails or prints no time. The whole output of the
# last build stays in <dir>/<out>.log.
# gen_qual <n> <dir>: modules `m` (`scale _ by _`, `scale twice _`) and `geo` (`clamp _ between _
# and _`), and a main.ridgun of q0 .. qn, each adding three calls written with their module to the
# one before. `qn 3` gives 112 * n.
gen_qual() {
  mkdir -p "$2"
  cat > "$2/m.ridgun" <<'EOF'
module :: m

op :: scale Int by Int => Int
      scale x by k =  x * k

fn :: scale twice Int => Int
      scale twice k =  k + 100
EOF
  cat > "$2/geo.ridgun" <<'EOF'
module :: geo

op :: clamp Int between Int and Int => Int
      clamp v between lo and hi =
        | v < lo => lo
        | v > hi => hi
        | otherwise => v
EOF
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    print "import m" > f
    print "import geo as g" > f
    print "" > f
    print "fn :: q0 Int => Int" > f
    print "      q0 x =  0" > f
    for (i = 1; i <= n; i++) {
      print "" > f
      print "fn :: q" i " Int => Int" > f
      print "      q" i " x =  (q" (i - 1) " x) + (m.scale x by 2) + (g.clamp x between 0 and 10) + (m.scale twice x)" > f
    }
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo (q" n " 3)" > f
  }'
}

# gen_pkg <n> <dir>: the package `kit` in <dir>/.stable/deps (its bundle, made by the compiler under
# test, and its folder), and N modules that each import `kit` and `kit/server/srv`; `main` imports them.
# The package is a project with a name of its own, as every package is: its bundle and its folder hold
# one file by that name (ADR-0030 point 7), wherever each lies.
gen_pkg() {
  mkdir -p "$2/kitsrc/src/main/ridgun/lib/kit/base" "$2/kitsrc/src/main/ridgun/lib/kit/server" "$2/.stable/deps"
  printf 'module :: kit\n\nimport kit/base/words\nimport kit/server/srv\n\nexport kit/base/words\nexport kit/server/srv\n\nfn :: greet String => String\n      greet s =  "hello " + (shout s)\n' > "$2/kitsrc/src/main/ridgun/lib/kit.ridgun"
  printf 'module :: kit\n\nfn :: shout String => String\n      shout s =  s + "!"\n' > "$2/kitsrc/src/main/ridgun/lib/kit/base/words.ridgun"
  printf 'module :: kit\n\nimport kit/base/words\n\nfn :: serve name String => String\n      serve name s =  "serving " + (shout s)\n' > "$2/kitsrc/src/main/ridgun/lib/kit/server/srv.ridgun"
  printf 'fn :: project name => String\n      project name =  "kit"\n' > "$2/kitsrc/build.ridgun"
  printf 'fn :: project name => String\n      project name =  "app"\n\nfn :: dependencies => [String]\n      dependencies =  ["kit"]\n' > "$2/build.ridgun"
  (cd "$2/kitsrc" && timeout 300 "$ridgunc" build --lib src/main/ridgun/lib/kit.ridgun -o "../.stable/deps/kit.ridgunlib" --quiet > ../lib.log 2>&1)
  cp -r "$2/kitsrc" "$2/.stable/deps/kit"
  awk -v n="$1" -v d="$2" 'BEGIN {
    for (i = 1; i <= n; i++) {
      f = d "/m" i ".ridgun"
      print "module :: m" i > f
      print "" > f
      print "import kit" > f
      print "import kit/server/srv" > f
      print "" > f
      print "fn :: f" i " Int => Int" > f
      print "      f" i " x =  x + (str len (kit greet \"a\")) + (str len (serve name \"b\"))" > f
      close(f)
    }
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) print "import m" i > f
    print "" > f
    line = "      main =  echo (0"
    for (i = 1; i <= n; i++) line = line " + (f" i " 0)"
    print "fn :: main => ()" > f
    print line ")" > f
  }'
}

# Files whose imports a module of the project answers: each file imports a module that one of its
# own sections declares, so no file of the project has it (1.1.41, FINDINGS A132).
gen_sections() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    for (i = 1; i <= n; i++) {
      f = d "/m" i ".ridgun"
      print "import sec" i > f
      print "" > f
      print "module :: m" i > f
      print "fn :: f" i " Int => Int" > f
      print "      f" i " x =  x + (g" i " 1)" > f
      print "" > f
      print "module :: sec" i > f
      print "fn :: g" i " Int => Int" > f
      print "      g" i " x =  x * 2" > f
      close(f)
    }
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) print "import m" i > f
    print "" > f
    line = "      main =  echo (0"
    for (i = 1; i <= n; i++) line = line " + (f" i " 0)"
    print "fn :: main => ()" > f
    print line ")" > f
  }'
}

# Record types whose fields are written after their records (1.1.42, FINDINGS A136).
gen_fields() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) {
      print "type R" i " = a" i ": Int, b" i ": Int" > f
      print "" > f
      print "fn :: f" i " R" i " => Int" > f
      print "      f" i " r =  (r a" i ") + (r b" i ")" > f
      print "" > f
    }
    print "fn :: main => ()" > f
    print "      main =  echo (f" n " (R" n " 1 2))" > f
  }'
}

# One line of N calls in parentheses joined by `+` (1.1.42, FINDINGS B29).
gen_paren_sum() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) {
      print "fn :: f" i " Int => Int" > f
      print "      f" i " x =  x + " i > f
      print "" > f
    }
    line = "      total =  0"
    for (i = 1; i <= n; i++) line = line " + (f" i " 1)"
    print "fn :: total => Int" > f
    print line > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo total" > f
  }'
}

# gen_nested <n> <dir>: one call of `grow` nested n deep, each in parentheses around the next.
gen_nested() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    print "fn :: grow [Int] => [Int]" > f
    print "      grow xs =  xs :: [1]" > f
    print "" > f
    line = "      build =  "
    for (i = 1; i <= n; i++) line = line "grow ("
    line = line "[0]"
    for (i = 1; i <= n; i++) line = line ")"
    print "fn :: build => [Int]" > f
    print line > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo (list len build)" > f
  }'
}

# gen_groups <n> <dir>: g1 .. gn, each with groups in its signature, its patterns and its body;
# `g k (1, [2, 3]) (Some 4)` is 9 + k (`groups_total`).
gen_groups() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) {
      print "fn :: g" i " (Int, [Int]) (Maybe Int) => Int" > f
      print "      g" i " (a, (h:_)) (Some b) =  (list len [a, h]) + (fst of (a, b)) + (h + b + " i ")" > f
      print "      g" i " (a, []) (Some b) =  a + b" > f
      print "      g" i " (a, _) Nothing =  a" > f
      print "" > f
    }
    print "fn :: fst of (Int, Int) => Int" > f
    print "      fst of (a, _) =  a" > f
    print "" > f
    line = "      total =  0"
    for (i = 1; i <= n; i++) line = line " + (g" i " (1, [2, 3]) (Some 4))"
    print "fn :: total => Int" > f
    print line > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo total" > f
  }'
}

# gen_arch <n> <dir>: a1 .. an, `arch ::` functions of a portable definition and a variant whose body
# is a block of two lines; `first of (ak t)` with t of ones is 1 + k (`arch_total`).
gen_arch() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    f = d "/main.ridgun"
    for (i = 1; i <= n; i++) {
      print "arch :: a" i " Tensor[U32 * 4] => Tensor[U32 * 4]" > f
      print "        a" i " g =  g_i + " i > f
      print "        a" i " g on x64 =" > f
      print "          h = g_i + " i > f
      print "          h" > f
      print "" > f
    }
    print "fn :: first of Tensor[U32 * 4] => Int" > f
    print "      first of g =  g_(0)" > f
    print "" > f
    line = "      total =  0"
    for (i = 1; i <= n; i++) line = line " + (first of (a" i " (Tensor[U32 * 4] with 1)))"
    print "fn :: total => Int" > f
    print line > f
    print "" > f
    print "fn :: main => ()" > f
    print "      main =  echo total" > f
  }'
}

# arch_total <n>: each a k gives 1 + k.
arch_total() {
  awk -v n="$1" 'BEGIN { print n + n * (n + 1) / 2 }'
}

# groups_total <n>: each g k gives 2 + 1 + (2 + 4 + k) = 9 + k.
groups_total() {
  awk -v n="$1" 'BEGIN { print 9 * n + n * (n + 1) / 2 }'
}

. "$repo/tests/runtime/growth.sh"

# The folder of the program of a case at a size, made once; the program is its main.ridgun. The
# generators of one file are given the file, the others the folder.
made() {
  d=$tmp/$1/$2
  [ -f "$d/main.ridgun" ] && return 0
  mkdir -p "$d"
  case $1 in
    family|middle|checks|meets|ends|layout|long|calls|placed) "gen_$1" "$2" "$d/main.ridgun" ;;
    *) "gen_$1" "$2" "$d" ;;
  esac
}

# The check of the program of the case `$case` at a size, under the counter `under` names (growth.sh):
# the loader with the lexer, the module pass and the rewrites, the checker; no lowering, no LLVM.
each() { made "$case" "$1" && cd "$tmp/$case/$1" && RIDGUN_NO_CACHE=1 exec $under "$ridgunc" check main.ridgun; }

failed=0

# measure <what> <case> <n of the instructions> <m of the memory> <size r> <what the program of r prints>
measure() {
  case=$2
  if grows "instructions each" "$3" 500000000; then echo "ok    parse time, $1, instructions: $grown"; else echo "FAIL  parse time, $1, instructions: $grown"; failed=1; fi
  if grows "peak_kb each" "$4" 4096 4; then echo "ok    parse time, $1, peak in KB: $grown"; else echo "FAIL  parse time, $1, peak in KB: $grown"; failed=1; fi
  made "$2" "$5"
  d=$tmp/$2/$5
  (cd "$d" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o prog --quiet > build.log 2>&1)
  out=$(timeout 60 "$d/prog" 2>&1)
  if [ "$out" = "$6" ]; then
    echo "ok    parse time, $1: the program of $5 prints $6"
  else
    echo "FAIL  parse time, $1: the program of $5 printed '$(printf %s "$out")', not $6"; cat "$d/build.log"
    failed=1
  fi
}

measure "functions of one family" family 125 2000 4000 3999
measure "import lines" modules 40 200 400 23
measure "types in modules" types 700 2000 4000 7
measure "long names that differ in the middle" middle 250 2000 4000 4000
measure "type check of clauses, lambdas, generic calls and fields" checks 125 1000 2000 "$(checks_total 2000)"
measure "type check where declared types meet what they embed" meets 280 4000 2000 "$(meets_total 2000)"
measure "names offered by export" exports 40 200 400 "$(exports_total 400)"
measure "alternatives that end with a name" ends 75 1000 2000 "$(ends_total 2000)"
measure "options ended by the column of a line" layout 100 1000 2000 "$(layout_total 2000)"
measure "one line of many numbers" long 10000 20000 4000 8002000
measure "one line of many calls" calls 2000 16000 4000 8006000
measure "type check of lines that keep their place" placed 135 1000 2000 "$(placed_total 2000)"
measure "names written with their module" qual 250 1000 2000 224000
measure "imports of one package by its bundle and its path" pkg 60 400 200 3600
measure "imports that modules of sections answer" sections 60 400 200 400
measure "fields written after their records" fields 350 1000 2000 3
measure "calls in parentheses joined by an operator" paren_sum 450 1000 2000 2003000
measure "groups that ask for their closers" groups 100 1000 2000 "$(groups_total 2000)"
measure "arch functions whose lines have places" arch 125 800 400 "$(arch_total 400)"
measure "a call nested in parentheses" nested 2000 8000 2000 2001

# 9. The lexer of the 4000 functions of 8 within 2000 ms of the phase "load source and imports"
# (FINDINGS B27: 1.1.19 spent 7.3 s on the 2000 of 8): a bound of the time itself, read once.
made layout 4000
lex=$(cd "$tmp/layout/4000" && RIDGUN_NO_CACHE=1 timeout 600 "$ridgunc" build main.ridgun -o lex --quiet --timings 2>&1 | sed -n 's/.*\[ridgunc timings\] load source and imports: \([0-9]*\) ms.*/\1/p' | head -1)
case $lex in
  ''|*[!0-9]*) echo "FAIL  parse time, tokenize of 4000 functions with options: no time of the phase"; failed=1 ;;
  *) if [ "$lex" -le 2000 ]; then echo "ok    parse time, tokenize of 4000 functions with options: $lex ms (at most 2000)"; else echo "FAIL  parse time, tokenize of 4000 functions with options: $lex ms (at most 2000)"; failed=1; fi ;;
esac

cd /
[ "$failed" -eq 0 ] && echo "the parse time grows with the size of the program"
echo "${0##*/}" > "${RIDGUN_ENDED:-/dev/null}"
exit "$failed"
