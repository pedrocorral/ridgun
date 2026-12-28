---
id: FR-COMP-012
title: Module Namespaces, Qualified Types/Constructors/Functions, and Aliased Imports
status: implemented
priority: must
created: 2026-10-26
updated: 2026-12-28
depends_on:
  - FR-COMP-005
  - FR-COMP-006
related: [ADR-0026, ADR-0027, ADR-0028, ADR-0030, ADR-0031, ADR-0036]
verified_by: []
---
# FR-COMP-012 — Module Namespaces, Qualified Types/Constructors/Functions, and Aliased Imports

Until 2026-12-13 this text mixed the rule with its history and named parts of the compiler. It now
says what a program can write and what the build answers (ADR-0048).

## Statement
Every `type`, `expand type`, `fn ::` and `op ::` declaration belongs to a module. A module sees
only its own declarations and those of the modules it imports. So different modules can declare
types, records, constructors, fields and functions of the same name, and they do not collide. A
program that imports modules and writes their names alone builds as before.
1. **Modules: `import` and `module ::`.**
   - An import of a `.ridgun` or `.ridgunlib` module (`import http`, `import "crypto/sha256"`,
     `import db as d`) puts the top-level declarations of that file in the module of the file. The
     import has a direction, from the module that imports to the module imported: the first sees
     the names of the second, not the other way.
     A module is its file, or the name its files declare with `module ::`. Two files of one base
     name in two folders are two modules (FR-COMP-032 point 6). The importer names the module by
     the name it declares; else by the base name of its file, without directory and without the
     `.ridgun`/`.ridgunlib` extension (`http`, `sha256`, `db`); or by the name after `as`
     (ADR-0030).
   - A line `module :: <name>` (for example `module :: http`, `module :: db` or `module :: main`)
     sets the module of the top-level declarations that follow it in the file. A file imported
     from that file keeps its own module, and the declarations after the import stay in `<name>`.
     A file may hold several modules, each from its `module ::` line to the next. The declarations
     before the first one are in the module of the file (the root, for the program's file). A
     module name is one word (ADR-0028 rule 1). A line of several words declares a submodule
     (ADR-0028 rule 7): `module :: pub internals` is the module `internals` inside `pub`. It is a
     module of its own, imported by its words as a path (`import pub/internals`) and shown as
     written (ADR-0036 point 3).
2. **Module aliases (`import <spec> as <alias>`) and local type aliases
   (`type <Local> = <mod.Type>`).**
   - `import <spec> as <alias>` binds `<alias>` to the imported module, in the file that writes
     the import (ADR-0036 point 5). `<alias>.<Type>`, `<alias>.<Ctor>`, `<alias>.<field>` and
     `<alias>.<fn>` then name the declarations of that module, even when different modules bind
     the same `<alias>` to different modules.
   - `type <LocalName> = <mod.TypeName>` declares a local name for the type `<mod.TypeName>` and
     for its constructor.
3. **A module sees its imports only; names of several modules do not collide.**
   - Two or more modules (the root module of the program included) may declare types of the same
     name (`type Config = ...`, `type Conn = ...`, `type Value = ...`, `type Changeset = ...`),
     record fields of the same name (`port: Int`) and functions of the same name
     (`fn :: query ...`, `fn :: json_get_str ...`, `fn :: validate_required ...`). Built together,
     they do not collide.
   - Inside any module `M` (the root module included), a name written without its module is found
     by the imports of `M` alone. This holds for types, constructors, record fields (also in
     `with field = val`) and functions (also calls of several words). There are three tiers, in
     this order:
     1. **Tier 1 (Own module `M`)**: the declarations of `M` itself, in all the files that belong
        to `module :: M`.
     2. **Tier 2 (Direct imports of `M`)**: the declarations of the modules that `M` imports
        itself (`import D`). When one direct import `D` of `M` declares the name, the name is
        `D`'s, with no ambiguity. This holds even when other modules of the program that `M` does
        not import itself (modules imported further on, or the root) declare the same name. When
        two or more direct imports of `M` declare the name and `M` does not, the name written
        alone in `M` is refused as ambiguous; it must be qualified (`d1.Name` or `d2.Name`).
     3. **Tier 3 (What the direct imports offer)**: the declarations that the modules of Tier 2
        offer with `export`, followed to their end (FR-COMP-032 point 2). This tier is read only
        when neither Tier 1 nor Tier 2 declares the name. What a module imports for its own use
        is not here (FR-COMP-032 point 1).
     The imports of Tiers 2 and 3 are those of the file the name is written in, not of every file
     of `M` (ADR-0036 point 5).
   - Declarations of sibling modules that `M` does not import are not visible in `M` without
     their module. Nor are the declarations of the root module, when `M` is an imported library
     module.
     They do not change how a call of several words inside `M` is read either: in
     `is ok err = err kind eq (kind err) KNone`, `err kind eq` is `M`'s function even when the
     program declares `kind` and the first word `err` is a parameter.
     The words of a body are read as names once, in the scope of `M` (local names, then the three
     tiers, then the built-ins), before a name is resolved; the whole name then resolves by the
     tiers. Two declarations of one name in one tier, the own tier included, are an error
     (ADR-0031).
   - From another module, the declarations of module `m` (or of alias `a`) are written with a dot:
     - types in signatures and in type definitions (`http.Config`, `db.Config`, `a.Config`);
     - constructors of records and of sum types, in expressions and in patterns
       (`http.Config "localhost" 8080`, `http.Ok 200`, `http.Status.Ok 200`,
       `ParseResult.Error "msg"`);
     - readers of record fields and `with` updates (`http.port cfg`, `db.port dcfg`,
       `cfg with http.port = 9090`);
     - calls of functions, also calls of several words (`http.default_config`,
       `http.default config`, `http.check status cfg`).
   - A declaration of an imported module that is not ambiguous can be written both **alone**
     (`Vec2`, `vec_add`) and **with its module** (`mathlib.Vec2`, `mathlib.vec_add`).

## Rationale
- Real libraries and applications use the same names for the types of their domain (`Config`,
  `Conn`, `Value`, `Changeset`, `Error`, `Status`, `Client`, `Header`) and for their operations
  (`query`, `json_get_str`, `connect`, `default_config`, `parse`, `validate_required`).
- With the tiers, a library `orm` that imports `db_abstract` gets `Conn`, `Value` and `query` from
  `db_abstract`, even when `solstice` and the application also declare `Conn`, `Value` or `query`.
  An application that imports `solstice` (which imports `codec` for itself) and `json` gets
  `json_get_str` from its direct import `json`, while `solstice` gets `json_get_str` from its own
  direct import `codec`.
- **No name of a file is special (AC-7).** Not chosen: keeping the fixed list of names only for
  the files of the compiler (by path or a reserved prefix), because the compiler would keep one
  namespace with no boundaries and both special cases (ADR-0027).
- **The entry file of a folder (AC-8).** Not chosen: an entry file named after the folder
  (`m/m.ridgun`), because the language already names it `mod` next to the program; a search of
  every folder for `mod` files, because then the place that wins would depend on the folders on
  disk.

## Acceptance Criteria
1. **AC-1 (several modules, types and records of the same name)**: a program imports or declares
   two modules (`http` and `db`). Both declare `type Config = ...` (with different fields, some of
   the same name, like `port: Int`) and `type Status = Ok ... | Error ...`. It builds, passes the
   type check and runs with no collision, using `http.Config` and `db.Config`.
2. **AC-2 (module aliases and type aliases)**: `import db as d` allows `d.Config`, `d.Status`,
   `d.Ok`, `d.port`, and `d.connect`. `type HttpConfig = http.Config` lets `HttpConfig` stand
   wherever `http.Config` does.
3. **AC-3 (qualified constructors, in expressions and in patterns)**: `Mod.Ctor`, `Type.Ctor` and
   `Mod.Type.Ctor` all work in constructor expressions and in patterns, beside the constructors
   written alone and chosen by their type (`FR-COMP-005`). A constructor is known by each of
   these spellings at every place that uses it: where types are checked, where its arguments are
   counted, and where a constructor is applied as a value (`x == Foo 5`, `xs map Foo`).
   A constructor written after a type is a constructor of that type and of no other. With
   `type Lamp = Off | On Int` and `type Door = Shut | On`, `Door.On` is the `On` of `Door`
   wherever it stands: first, among other values, after a pipe (`n -> Lamp.On` is `Lamp.On n`),
   given as a function (`xs map Lamp.On`), and in a pattern. Where the type has no constructor
   of that word (`Door.Open`, or `Opt.Some` when `Some` is of another type), the name does not
   build: the diagnostic, at the name, says that the type has no constructor so named and which
   it has. It is never read as the constructor of another type that has the word, nor as a
   name of the scope.
4. **AC-4 (qualified functions, calls of several words)**: a qualified call with an underscore
   (`http.check_status cfg`) and one with its words apart (`http.check status cfg`) both resolve
   and run.
5. **AC-5 (a module sees its imports only; a direct import comes before what it offers)**: each
   module resolves the names written alone only from its own module and its imported modules
   (`Tier 1: own -> Tier 2: direct imports of its file -> Tier 3: what they offer with export`).
   Library modules are kept apart from sibling modules and from the declarations of the root. A
   name of a sibling module that is not imported, written alone, is refused.
6. **AC-6 (no existing program changes)**: existing programs of one module and of several modules
   that import and write names alone (`ridgunc`, `stable`, the cases of `tests/run.ridgun`)
   still pass with no change.
7. **AC-7 (no name of a file is special, ADR-0027)**: a file named like a file of the compiler
   (`ast`, `parser`, `compiler`, `pe64`, ...) is an ordinary module, with a name of its own:
   `ast.helper`, and through `import compiler as c` also `c.area`, resolve. A module that uses
   its names imports it; without the import it does not see them ("'helper' is in a module this
   one does not import"). Only `prelude` names no file: `import prelude` reads nothing, because
   every program has the prelude already (FR-COMP-024). Cases: `tests/runtime/run-modules.sh`,
   "A file named like a file of the compiler is an ordinary module" and the cases of "Modules
   named like the files of the compiler".
8. **AC-8 (a module that is a folder is found where a module file is, ADR-0026)**: at every place
   where `import m` looks for the file `m` (with the source extensions), it looks right after for
   `m/mod`, the entry file of the folder `m`. The file comes first at each place. A folder
   without an entry file is not a module: `import m` does not find `m/area.ridgun`;
   `import m.area` does.
9. **AC-9 (a module first imported inside an ordinary module keeps its own name, ADR-0027)**:
   where the first import of a module is does not change what it is. `parser` imports the folder
   module `fz`, whose file imports `compiler` before anyone else. `compiler` is read once, as the
   module `compiler`, and the root and every module that imports it see its names.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Point 1, the declarations before the first `module ::` line of a file: with `fn :: one`
  before `module :: http` in `multi.ridgun`, `multi.one` is "undefined"; `one` written alone
  works.

## History
- 2026-12-13: AC-6 named `tests/run.py`, which is not in the repository.
- 0.9.51 (Solstice report 2026-11-10): a name the program declares no longer changes how a call
  of several words inside an imported module is read (point 3).
- 1.0.41 (FR-COMP-032 point 1): what a module imports for its own use is not seen by the modules
  that import it; Tier 3 is what the direct imports offer with `export`.
- 1.1.15 (ADR-0026 step 1): an import of a file named like a file of the compiler recorded the
  root as its module, so an ordinary module could call it.
- 1.1.17 (ADR-0026): AC-8. Up to 1.1.16 the entry file of a folder was looked for only in the
  folder of the program. So a file of the compiler (program in `ridgunc/`, modules in `lib/`)
  could import `lib/names.ridgun` as `names` but not `lib/fuse/mod.ridgun` as `fuse`.
- 1.1.19: a module of the fixed list first imported inside an ordinary module was patched with a
  frame of the root. Up to 1.1.18 its text became part of the ordinary module whose import came
  first, and the build of the compiler stopped with about 5 600 errors.
- 1.1.23 (ADR-0027, FINDINGS A53): AC-7 and AC-9. Up to 1.1.22 a fixed list of names put the text
  of the files named like those of the compiler into the root of the program, with no module of
  their own. The list matched every program by the name of the file. So a program lost the names
  `parser`, `ast`, `compiler`, and each new use of modules in the compiler needed a special case
  of the list (AC-9). 1.1.23 removed the list, and the frame of 1.1.19 with it.
- 1.1.25 (ADR-0030, FINDINGS A60): a module is its file, or the name its files declare. Up to
  1.1.24 the base name of the file was the module.
- 1.1.40 (ADR-0036 point 5): an alias, and the imports of Tiers 2 and 3, hold in the file that
  writes them; before, in the whole importing module. Up to 1.1.39 AC-5 said "transitive
  imports", which FR-COMP-032 point 1 had not meant since 1.0.41.
- 1.1.42 (FINDINGS A135): AC-3, one list of the spellings of a constructor for every place that
  uses it. Up to 1.1.41 the place where a constructor is applied as a value knew the name alone.
  So a constructor that two modules declare, written `Type.Ctor`, was left a function value, and
  the program stopped when it ran.
- 2026-12-13 (ADR-0048): restated as behaviour; history moved here.
- 2026-12-28 (FINDINGS E1053, E1056): AC-3, a constructor written after a type is of that type
  and of no other, and a word the type does not have is refused at the name. The requirements
  session's reading of what the spelling `Type.Ctor` is for, written because the sentence was
  missing: FR-COMP-045 point 7 says when the form is needed and not what a word the type lacks
  is. Up to 1.1.68.193 `Door.On "dim"` and `n -> Lamp.On` did not build where two types share
  the word, `xs map Lamp.On` did not build, and `Opt.Some v` in a pattern was read as the
  `Some` of another type. Not chosen: reading such a word as the constructor of whichever type
  has it (the type written would then say nothing).
