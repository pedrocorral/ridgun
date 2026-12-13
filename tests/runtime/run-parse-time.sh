#!/bin/sh
# @tests TS-COMP-013
# @tests TS-COMP-041
# @tests TS-COMP-034
# aspect: speed, result, memory, neighbours
# Six of these measures found FINDINGS B28 (the module pass read every name for each call and
# each module) in the gate of 1.1.26: family 4 000 took 73.7 s, long names 4 000 took 301 s.
# The time of the phase "parse" grows with the size of the program, not with its square.
# Two programs are built at a size N and at 2N; the phase "parse" of the second takes at most
# 3 times the first plus 300 ms (twice the work, with room for noise), and each program prints
# the right number.
#   1. A family of functions whose names start with the same word (`calc s1`, `calc s2`, ...),
#      each with three clauses and `let` statements that call the one before: 2000 and 4000.
#   2. A program that imports N modules of 20 functions each: 200 and 400 import lines.
#   3. N types in 20 modules (constructors, records, other names for Int): 2000 and 4000.
#   4. A family of functions with long names that differ only in the middle (the first 24 and
#      the last 24 characters are the same in all), declared in the order of their texts:
#      2000 and 4000. Names that come in order made a list of a tree that was not kept
#      level, and names alike made one of a tree ordered by a number made of a part of the
#      name (15 s for 4000). The map of names is a level tree in the order of the texts
#      (names.ridgun, 1.0.80): its depth does not depend on the names.
#   5. The phase "typecheck and analysis" of a family of functions that go through the parts of
#      the type checker joined with alternatives in 1.1.7 (FR-COMP-038 AC 17): a constructor
#      pattern, a function given as a parameter and called, a lambda, a generic function, a
#      field written with `with`, statements that bind names, a call with a list of
#      arguments: 1000 and 2000. The same bound of time; and the peak memory of the compiler
#      for 2000 is at most 3 times the one for 1000 plus 100 MB.
#   6. A program that reaches the functions of N modules through a module that offers them
#      all with `export`, each call naming its function without the module: 200 and 400
#      modules. Every name is found by the lookups of the parser that 1.1.8 joined with
#      alternatives (FR-COMP-038 AC 17): the module itself, its imports, then what they offer.
#      The same bound of time on the phase "parse", and of memory as in 5.
#   7. A family of functions whose alternatives end with an alternative that takes every value,
#      a name and a tuple of names, nested two levels deep and followed by an alternative of the
#      outer level (FR-COMP-038 Alternatives 13, 1.1.9): 1000 and 2000. The parser
#      asks of each alternative whether its pattern takes every value. The same bound of time on
#      the phase "parse", and of memory as in 5; the program prints the sum and the value of the
#      outer alternative (1.1.8 stopped at run time there).
#   8. A family of functions whose guards take several lines, follow statements, nest and end
#      by the column of the next line, one line leaving two levels at once (FR-COMP-041,
#      1.1.11): 1000 and 2000. The lexer reads the column of every line. The same bound of time
#      on the phase "parse", and of memory as in 5; the program prints the sum.
#   9. The lexer (phase "load source and imports", which tokenizes each file since 1.1.40, ADR-0036;
#      "tokenize" up to 1.1.39) of the programs of 8 at 2000 and 4000, and of 1: the same bound of
#      time, and the 4000 of 8 within 2000 ms (FINDINGS B27: the layout pass of the lexer put
#      each end of a level under the line breaks written before it, and 1.1.19 spent 7.3 s on
#      the 2000 of 8; the breaks are now held back, `lay newlines`).
#  10. The phase "typecheck and analysis" of a family of functions where declared types meet an
#      Int they embed and a constructor two types have (TASK-0116 step 5, `agree`): 1000 and 2000.
#      The same bound of time, and of memory as in 5; the program prints the total.
#  11. The lexer ("load source and imports") on one line of N numbers in a list: 2000 and 4000 (ADR-0034: the lexer
#      gives each token of a line its column, counted from the token before it, so a line costs
#      its length and not its square; the newline keeps the places of its line). The same bound
#      of time, and of memory as in 5; the program prints the sum.
#  12. The phase "parse" of one line of N calls in a list: 2000 and 4000 (ADR-0034: each call keeps
#      the tokens where it is written, and its place is found in them only for an error; a place
#      found for each call would cost the rest of the line each time). The same bound of time, and
#      of memory as in 5; the program prints the sum.
#  13. The phase "typecheck and analysis" of N functions whose lines are applications, nested and
#      side by side: 1000 and 2000 (ADR-0035: each one is checked inside the place where it is
#      written, `EAt`, and the place is found only for an error). The same bound of time, and of
#      memory as in 5; the program prints the total.
#  14. The phase "parse" of N functions whose lines call names written with their module, an operator
#      of several parts through the alias of its module included (`m.scale x by 2`, `g.clamp x
#      between 0 and 10`, `m.scale twice x`): 1000 and 2000 (1.1.38, FINDINGS E18, A57: the reader
#      puts the names of the module written before a word in the table of each reading, `rd
#      qualified entries`). The same bound of time, and of memory as in 5; the program prints the sum.
#  15. The phase "load source and imports" of a program of N modules that each import the package
#      `kit` (its bundle and its folder in .stable/deps) and its module `kit/server/srv` by path:
#      100 and 200 modules (ADR-0030 point 6, 1.1.39: the loader finds the file of each import
#      before it decides, and keeps the place of an import so that it looks for it once). The same
#      bound of time, and of memory as in 5; the program prints the total.
#  16. The phase "load source and imports" of a program of N files that each import a module one
#      of their own sections declares: 100 and 200 files (1.1.41, FINDINGS A132: the loader reads the
#      project, then answers each import the project has no file for by the module of its name, by a
#      map, not by a walk of every answer for every import). The same bound of time, and of memory as
#      in 5; the program prints the total.
#  17. The phase "parse" of N record types of two fields, each field written after its record in a
#      function (`(r a1) + (r b1)`): 1000 and 2000 (1.1.42, FINDINGS A136: the fields of the program
#      are names of the reading, in the table of every reading, `scope field entries`). The same
#      bound of time, and of memory as in 5; the program prints the value of the last function.
#  18. The phase "parse" of one line of N calls in parentheses joined by `+`: 1000 and 2000 (1.1.42,
#      FINDINGS B29: a reading takes the words of its items and not those in parentheses, which are
#      read by their own reading; 1.1.41 spent 2.4 s on 1000 and 10.2 s on 2000). The same bound of
#      time, and of memory as in 5; the program prints the sum.
#  19. The phase "parse" of N functions whose signatures, patterns and bodies are groups of every
#      kind: a tuple and a list in a type, a tuple, a cons and a constructor in parentheses as
#      patterns, a list, a tuple and calls in parentheses in the body: 1000 and 2000 (1.1.47,
#      FR-COMP-041 point 10, FINDINGS A140: every reader of a group asks for its closer). The same
#      bound of time, and of memory as in 5; the program prints the total.
#  20. The phase "parse" of N `arch ::` functions, each with a portable definition and a variant whose
#      body is a block of two lines: 200 and 400 (1.1.48, FINDINGS A142: every line the expansion
#      writes has a newline with places, `newline from`, `cpu variant calls`). The same bound of time,
#      and of memory as in 5; the program prints the total.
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
# Run from the repository root:  sh tests/runtime/run-parse-time.sh
set -u
ulimit -v 6000000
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

# gen_modules <n> <dir>: modules m1 .. mn of 20 functions each, and a main.ridgun that imports
# them all and prints (m1 f1 1) + (mn f20 1) = 2 + 21.
gen_modules() {
  mkdir -p "$2"
  awk -v n="$1" -v d="$2" 'BEGIN {
    for (i = 1; i <= n; i++) {
      f = d "/m" i ".ridgun"
      for (j = 1; j <= 20; j++) {
        print "fn :: m" i " f" j " Int => Int" > f
        print "      m" i " f" j " x =  x + " j > f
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
# another name for Int. The program prints (size of a value of the last module) + a field = 7.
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
      print "fn :: t" i " size Shape" i "x1 => Int" > f
      print "      t" i " size (Round" i "x1 r) =  r" > f
      print "      t" i " size (Flat" i "x1 a b) =  a + b" > f
      print "      t" i " size Blank" i "x1 =  0" > f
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
gen_pkg() {
  mkdir -p "$2/kitsrc/src/main/ridgun/lib/kit/base" "$2/kitsrc/src/main/ridgun/lib/kit/server" "$2/.stable/deps"
  printf 'module :: kit\n\nimport kit/base/words\nimport kit/server/srv\n\nexport kit/base/words\nexport kit/server/srv\n\nfn :: kit greet String => String\n      kit greet s =  "hello " + (shout s)\n' > "$2/kitsrc/src/main/ridgun/lib/kit.ridgun"
  printf 'module :: kit\n\nfn :: shout String => String\n      shout s =  s + "!"\n' > "$2/kitsrc/src/main/ridgun/lib/kit/base/words.ridgun"
  printf 'module :: kit\n\nimport kit/base/words\n\nfn :: serve name String => String\n      serve name s =  "serving " + (shout s)\n' > "$2/kitsrc/src/main/ridgun/lib/kit/server/srv.ridgun"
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

parse_ms() {
  phase=${4:-parse}
  best=0
  for try in 1 2; do
    (cd "$1" && timeout 600 "$ridgunc" build "$2" -o "$3" --quiet --timings > "$3.log" 2>&1) || { echo 0; return; }
    t=$(sed -n "s/.*\[ridgunc timings\] $phase: \([0-9]*\) ms.*/\1/p" "$1/$3.log" | head -1)
    case $t in ''|*[!0-9]*) echo 0; return ;; esac
    if [ "$best" -eq 0 ] || [ "$t" -lt "$best" ]; then best=$t; fi
  done
  echo "$best"
}

failed=0

# check <what> <small n> <large n> <small ms> <large ms> <log of the small build> <log of the large build>
check() {
  if [ "$4" -eq 0 ] || [ "$5" -eq 0 ]; then
    echo "FAIL  parse time, $1: a build failed or printed no time ($2: $4 ms, $3: $5 ms)"
    cat "$6" "$7"
    failed=1
  elif [ "$5" -le $(($4 * 3 + 300)) ]; then
    echo "ok    parse time, $1: $3 take $5 ms, $2 take $4 ms"
  else
    echo "FAIL  parse time, $1: $3 take $5 ms, over 3 times the $4 ms of $2 plus 300 ms"
    failed=1
  fi
}

# prints <what> <program> <expected output>
prints() {
  out=$(timeout 60 "$2" 2>&1)
  if [ "$out" = "$3" ]; then
    echo "ok    parse time, $1: the program prints $3"
  else
    echo "FAIL  parse time, $1: the program printed '$out', not $3"
    failed=1
  fi
}

mkdir family
gen_family 2000 family/small.ridgun
gen_family 4000 family/large.ridgun
ts=$(parse_ms family small.ridgun small)
tl=$(parse_ms family large.ridgun large)
check "functions of one family" 2000 4000 "$ts" "$tl" family/small.log family/large.log
prints "functions of one family" family/large 3999

gen_modules 200 mods200
gen_modules 400 mods400
ts=$(parse_ms mods200 main.ridgun prog)
tl=$(parse_ms mods400 main.ridgun prog)
check "import lines" 200 400 "$ts" "$tl" mods200/prog.log mods400/prog.log
prints "import lines" mods400/prog 23

gen_types 2000 types2000
gen_types 4000 types4000
ts=$(parse_ms types2000 main.ridgun prog)
tl=$(parse_ms types4000 main.ridgun prog)
check "types in modules" 2000 4000 "$ts" "$tl" types2000/prog.log types4000/prog.log
prints "types in modules" types4000/prog 7

mkdir middle
gen_middle 2000 middle/small.ridgun
gen_middle 4000 middle/large.ridgun
ts=$(parse_ms middle small.ridgun small)
tl=$(parse_ms middle large.ridgun large)
check "long names that differ in the middle" 2000 4000 "$ts" "$tl" middle/small.log middle/large.log
prints "long names that differ in the middle" middle/large 4000

mkdir checks
gen_checks 1000 checks/small.ridgun
gen_checks 2000 checks/large.ridgun
ts=$(parse_ms checks small.ridgun small "typecheck and analysis")
tl=$(parse_ms checks large.ridgun large "typecheck and analysis")
check "type check of clauses, lambdas, generic calls and fields" 1000 2000 "$ts" "$tl" checks/small.log checks/large.log
prints "type check of clauses, lambdas, generic calls and fields" checks/large "$(checks_total 2000)"

# peak_kb <dir> <file>: the highest resident memory of the compiler building <file>, in KB;
# 0 when the build fails. The cache of executables is off (RIDGUN_NO_CACHE): `parse_ms` builds with
# --timings, which has no cache, so a compiler that had built the same program in an earlier run gave
# a copy here, 0 KB for the first program ("a build failed") and the memory of a copy for the second
# (found with 1.1.11, whose compiler had built these programs before the gate).
peak_kb() {
  (cd "$1" && RIDGUN_NO_CACHE=1 exec "$ridgunc" build "$2" -o mem.out --quiet > mem.log 2>&1) &
  pid=$!
  top=0
  while kill -0 "$pid" 2> /dev/null; do
    for q in $pid $(pgrep -P "$pid" 2> /dev/null); do
      v=$(awk '/VmHWM/{print $2}' "/proc/$q/status" 2> /dev/null)
      case $v in ''|*[!0-9]*) ;; *) [ "$v" -gt "$top" ] && top=$v ;; esac
    done
    sleep 0.05
  done
  wait "$pid" || top=0
  echo "$top"
}
# memory <what> <small n> <large n> <small KB> <large KB>
memory() {
  if [ "$4" -eq 0 ] || [ "$5" -eq 0 ]; then
    echo "FAIL  $1 memory: a build failed ($4 KB, $5 KB)"
    failed=1
  elif [ "$5" -le $(($4 * 3 + 100000)) ]; then
    echo "ok    $1 memory: $3 take $5 KB, $2 take $4 KB"
  else
    echo "FAIL  $1 memory: $3 take $5 KB, over 3 times the $4 KB of $2 plus 100 MB"
    failed=1
  fi
}
memory "type check" 1000 2000 "$(peak_kb checks small.ridgun)" "$(peak_kb checks large.ridgun)"

# 10. Where two types meet (TASK-0116 step 5, 1.1.27): each meeting of a declared type and an Int it
# embeds, or of a constructor two types have and one of them, is one `unify` with the table of
# declarations (`agree`); the phase "typecheck and analysis" grows with the program, as in 5.
mkdir meets
gen_meets 1000 meets/small.ridgun
gen_meets 2000 meets/large.ridgun
ts=$(parse_ms meets small.ridgun small "typecheck and analysis")
tl=$(parse_ms meets large.ridgun large "typecheck and analysis")
check "type check where declared types meet what they embed" 1000 2000 "$ts" "$tl" meets/small.log meets/large.log
prints "type check where declared types meet what they embed" meets/large "$(meets_total 2000)"
memory "where declared types meet" 1000 2000 "$(peak_kb meets small.ridgun)" "$(peak_kb meets large.ridgun)"

gen_exports 200 exp200
gen_exports 400 exp400
ts=$(parse_ms exp200 main.ridgun prog)
tl=$(parse_ms exp400 main.ridgun prog)
check "names offered by export" 200 400 "$ts" "$tl" exp200/prog.log exp400/prog.log
prints "names offered by export" exp400/prog "$(exports_total 400)"
memory "names offered by export" 200 400 "$(peak_kb exp200 main.ridgun)" "$(peak_kb exp400 main.ridgun)"

mkdir ends
gen_ends 1000 ends/small.ridgun
gen_ends 2000 ends/large.ridgun
ts=$(parse_ms ends small.ridgun small)
tl=$(parse_ms ends large.ridgun large)
check "alternatives that end with a name" 1000 2000 "$ts" "$tl" ends/small.log ends/large.log
prints "alternatives that end with a name" ends/large "$(ends_total 2000)"
memory "alternatives that end with a name" 1000 2000 "$(peak_kb ends small.ridgun)" "$(peak_kb ends large.ridgun)"

mkdir layout
gen_layout 1000 layout/small.ridgun
gen_layout 2000 layout/large.ridgun
ts=$(parse_ms layout small.ridgun small)
tl=$(parse_ms layout large.ridgun large)
check "options ended by the column of a line" 1000 2000 "$ts" "$tl" layout/small.log layout/large.log
prints "options ended by the column of a line" layout/large "$(layout_total 2000)"
memory "options ended by the column of a line" 1000 2000 "$(peak_kb layout small.ridgun)" "$(peak_kb layout large.ridgun)"

# 9. The lexer (FINDINGS B27): the cases above measure "parse" only, and up to 1.1.19 the layout
# pass of the lexer took 7.3 s of "tokenize" for the 2000 functions of 8. Since 1.1.40 each file is
# tokenized by the loader (ADR-0036), so the lexer is in the phase "load source and imports".
gen_layout 4000 layout/huge.ridgun
ts=$(parse_ms layout large.ridgun large "load source and imports")
tl=$(parse_ms layout huge.ridgun huge "load source and imports")
check "tokenize, options ended by the column of a line" 2000 4000 "$ts" "$tl" layout/large.log layout/huge.log
if [ "$tl" -gt 0 ] && [ "$tl" -le 2000 ]; then
  echo "ok    parse time, tokenize of 4000 functions with options: $tl ms (at most 2000)"
else
  echo "FAIL  parse time, tokenize of 4000 functions with options: $tl ms (at most 2000)"
  failed=1
fi
ts=$(parse_ms family small.ridgun small "load source and imports")
tl=$(parse_ms family large.ridgun large "load source and imports")
check "tokenize, functions of one family (no options)" 2000 4000 "$ts" "$tl" family/small.log family/large.log

# 11. One line of many tokens (ADR-0034).
mkdir long
gen_long 2000 long/small.ridgun
gen_long 4000 long/large.ridgun
ts=$(parse_ms long small.ridgun small "load source and imports")
tl=$(parse_ms long large.ridgun large "load source and imports")
check "tokenize, one line of many numbers" 2000 4000 "$ts" "$tl" long/small.log long/large.log
prints "one line of many numbers" long/large "8002000"
memory "one line of many numbers" 2000 4000 "$(peak_kb long small.ridgun)" "$(peak_kb long large.ridgun)"

# 12. One line of many calls (ADR-0034).
mkdir calls
gen_calls 2000 calls/small.ridgun
gen_calls 4000 calls/large.ridgun
ts=$(parse_ms calls small.ridgun small)
tl=$(parse_ms calls large.ridgun large)
check "one line of many calls" 2000 4000 "$ts" "$tl" calls/small.log calls/large.log
prints "one line of many calls" calls/large "8006000"
memory "one line of many calls" 2000 4000 "$(peak_kb calls small.ridgun)" "$(peak_kb calls large.ridgun)"

# 13. Lines that keep the place where they are written (ADR-0035).
mkdir placed
gen_placed 1000 placed/small.ridgun
gen_placed 2000 placed/large.ridgun
ts=$(parse_ms placed small.ridgun small "typecheck and analysis")
tl=$(parse_ms placed large.ridgun large "typecheck and analysis")
check "type check of lines that keep their place" 1000 2000 "$ts" "$tl" placed/small.log placed/large.log
prints "type check of lines that keep their place" placed/large "$(placed_total 2000)"
memory "lines that keep their place" 1000 2000 "$(peak_kb placed small.ridgun)" "$(peak_kb placed large.ridgun)"

# 14. Names written with their module (1.1.38, FINDINGS E18, A57).
gen_qual 1000 qual1000
gen_qual 2000 qual2000
ts=$(parse_ms qual1000 main.ridgun prog)
tl=$(parse_ms qual2000 main.ridgun prog)
check "names written with their module" 1000 2000 "$ts" "$tl" qual1000/prog.log qual2000/prog.log
prints "names written with their module" qual2000/prog 224000
memory "names written with their module" 1000 2000 "$(peak_kb qual1000 main.ridgun)" "$(peak_kb qual2000 main.ridgun)"

# 15. Many modules that import one package by its bundle and by a path (1.1.39, FINDINGS A119).
gen_pkg 100 pkg100
gen_pkg 200 pkg200
ts=$(parse_ms pkg100 main.ridgun prog "load source and imports")
tl=$(parse_ms pkg200 main.ridgun prog "load source and imports")
check "imports of one package by its bundle and its path" 100 200 "$ts" "$tl" pkg100/prog.log pkg200/prog.log
prints "imports of one package by its bundle and its path" pkg200/prog 3600
memory "imports of one package by its bundle and its path" 100 200 "$(peak_kb pkg100 main.ridgun)" "$(peak_kb pkg200 main.ridgun)"

# 16. Imports that modules of the project answer, declared in sections of the files that import them:
# the loader reads the project, then answers each such import by the module of its name, with no
# search in the packages (1.1.41, FINDINGS A132). Each file has two sections and one such import.
gen_sections 100 sec100
gen_sections 200 sec200
ts=$(parse_ms sec100 main.ridgun prog "load source and imports")
tl=$(parse_ms sec200 main.ridgun prog "load source and imports")
check "imports that modules of sections answer" 100 200 "$ts" "$tl" sec100/prog.log sec200/prog.log
prints "imports that modules of sections answer" sec200/prog 400
memory "imports that modules of sections answer" 100 200 "$(peak_kb sec100 main.ridgun)" "$(peak_kb sec200 main.ridgun)"

# 17. Fields written after their records: every field is a name of the reading (1.1.42, FINDINGS A136).
gen_fields 1000 fld1000
gen_fields 2000 fld2000
ts=$(parse_ms fld1000 main.ridgun prog)
tl=$(parse_ms fld2000 main.ridgun prog)
check "fields written after their records" 1000 2000 "$ts" "$tl" fld1000/prog.log fld2000/prog.log
prints "fields written after their records" fld2000/prog 3
memory "fields written after their records" 1000 2000 "$(peak_kb fld1000 main.ridgun)" "$(peak_kb fld2000 main.ridgun)"

# 18. Calls in parentheses joined by an operator on one line: each group is read by its own reading,
# and its words are not in the table of the line (1.1.42, FINDINGS B29).
gen_paren_sum 1000 psum1000
gen_paren_sum 2000 psum2000
ts=$(parse_ms psum1000 main.ridgun prog)
tl=$(parse_ms psum2000 main.ridgun prog)
check "calls in parentheses joined by an operator" 1000 2000 "$ts" "$tl" psum1000/prog.log psum2000/prog.log
prints "calls in parentheses joined by an operator" psum2000/prog 2003000
memory "calls in parentheses joined by an operator" 1000 2000 "$(peak_kb psum1000 main.ridgun)" "$(peak_kb psum2000 main.ridgun)"

# 19. Groups of every kind in signatures, patterns and bodies: each reader asks for its closer
# (1.1.47, FR-COMP-041 point 10, FINDINGS A140).
gen_groups 1000 grp1000
gen_groups 2000 grp2000
ts=$(parse_ms grp1000 main.ridgun prog)
tl=$(parse_ms grp2000 main.ridgun prog)
check "groups that ask for their closers" 1000 2000 "$ts" "$tl" grp1000/prog.log grp2000/prog.log
prints "groups that ask for their closers" grp2000/prog "$(groups_total 2000)"
memory "groups that ask for their closers" 1000 2000 "$(peak_kb grp1000 main.ridgun)" "$(peak_kb grp2000 main.ridgun)"

# 20. `arch ::` functions with a variant whose body is a block: the expansion gives every line it
# writes a newline with places (1.1.48, FINDINGS A142, ADR-0034).
gen_arch 200 arch200
gen_arch 400 arch400
ts=$(parse_ms arch200 main.ridgun prog)
tl=$(parse_ms arch400 main.ridgun prog)
check "arch functions whose lines have places" 200 400 "$ts" "$tl" arch200/prog.log arch400/prog.log
prints "arch functions whose lines have places" arch400/prog "$(arch_total 400)"
memory "arch functions whose lines have places" 200 400 "$(peak_kb arch200 main.ridgun)" "$(peak_kb arch400 main.ridgun)"

cd /
[ "$failed" -eq 0 ] && echo "the parse time grows with the size of the program"
exit "$failed"
