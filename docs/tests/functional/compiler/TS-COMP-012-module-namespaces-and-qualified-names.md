---
id: TS-COMP-012
title: Two modules declare the same names without a clash; a name is said with its module or its alias; a module does not see the names of a module it does not import
level: functional
covers: [FR-COMP-012]
status: automated
automated_in:
  - src/test/ridgun/test core language.ridgun
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/cases/records/same_field_at_different_positions.ridgun
  - tests/runtime/run-modules.sh
  - tests/cases/types/a_quota_is_of_the_type_that_has_its_two_constructors.ridgun
  - tests/cases/types/a_quota_with_no_type_of_both_constructors_is_said.ridgun
---
# TS-COMP-012 — Module namespaces, qualified names and aliases

## Preconditions / fixtures
- `bin/ridgunc` (or `RIDGUNC=<path>` for the script; the suite `test lib and plugins.ridgun` takes `target/ridgunc_candidate` first when it exists).
- The two unit suites are programs of `src/test/ridgun/`; `bin/stable test` builds and runs them from the repository root.
- `sh tests/runtime/run-modules.sh` from the repository root. It writes each project of several files in a temporary folder and builds it with the compiler under test.
- The case suite builds one file at a time. One case is in this TS, with two modules declared in its one file: run it with `sh tests/run-groups.sh records`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test core language.ridgun` | Section "FR-COMP-012". One file declares `module :: http` and `module :: db`, each with `type Config` (fields in another layout, both with `port`), `type Status = Ok … \| Failed …`, `default config`, `check status`, `bump port`; then `module :: main` with `import db as d` and `type HttpConfig = http.Config`. Checked: `http.port`, `d.port`, `http.default config`, `d.default config`, `http.bump port`, `h1 with http.port = 9090`, `d1 with d.port = 6432`, `HttpConfig "0.0.0.0" 8080` given to `http.check status`, patterns `(http.Ok code)` and `(d.Status.Ok tag)`, expressions `ParseOut.Error "…"` and `DbOut.Error 503 "…"`. |
| `src/test/ridgun/test lib and plugins.ridgun` | Section 10. (a) `orm` imports `db_abstract`; `solstice` and the program also declare `Conn`, `Value`, `Changeset`, `query`: `orm.find by id` uses those of `db_abstract`. (b) `solstice` imports `codec_hlp` and the program imports `json_lib`; both have `json get str` with other types: each module calls its own. The program prints `db:7:users\|200\|codec:payload:tok\|json:doc:id\|local`, built with `--strict`. (c) `mod_a` calls a function of `mod_b`, which it does not import: `ridgunc check` of the program that imports both ends with a status that is not 0. Section 8: a module of two files (`module :: modlib`) and a program with its own `type Changeset`; `modlib.Changeset` and `modlib.cs_field` name those of the module, from sources and from a bundle. |
| `tests/runtime/run-modules.sh` | `one_name_in_two_imported_modules_must_say_the_module`: a type that two imported modules declare, used without its module, stops the build with `is in more than one of the modules this one uses`. `types_constructors_and_fields_of_one_name_in_two_modules_keep_their_own`: `Shape`, `Round`, `Flat`, `Pair`, `first`, `second` declared in two modules with other payloads and field order; each module works with its own (`6 x! 3 4`). `import_does_not_bring_what_the_module_imports`: a name of a module two imports away stops the build. |
| `tests/cases/records/same_field_at_different_positions.ridgun` | One file with `module :: socket` and `module :: main`; `main` imports `socket`. Records of `main` and a record of `socket` have fields of the same name at other positions: a read, a `with`, a call and the accessor given as a value take the position of the record of the value. |

## Expected results (map to acceptance criteria)
- FR-COMP-012 AC-1 → `test core language.ridgun` (`http.Config` and `db.Config` under the alias `d`, with a field `port` in both; two `Status` types; the constructors are `Ok` and `Failed`, not `Ok` and `Error`), `run-modules.sh` (`types_constructors_and_fields_of_one_name_in_two_modules_keep_their_own`, with two files), `same_field_at_different_positions.ridgun` (a field of the same name at another position in a record of an imported module, used without its module).
- FR-COMP-012 AC-2 → partly: `test core language.ridgun` proves `import db as d` with `d.Config`, `d.Status`, `d.port`, `d.default config`, `d.check status`, and `type HttpConfig = http.Config` used as constructor and as argument. `d.Ok` (the alias before a constructor, without the type) and `d.connect` are not in the suite.
- FR-COMP-012 AC-3 → partly: `test core language.ridgun` proves `Mod.Ctor` in a pattern (`http.Ok code`), `Mod.Type.Ctor` in a pattern (`d.Status.Ok tag`) and `Type.Ctor` in an expression (`ParseOut.Error "bad syntax"`). `Mod.Ctor` in an expression is proven for a record constructor in `test lib and plugins.ridgun` (`db_abstract.Conn 7`). `Type.Ctor` in a pattern and `Mod.Type.Ctor` in an expression are not proven.
- FR-COMP-012 AC-4 → partly: `test core language.ridgun` and `test lib and plugins.ridgun` prove the form with spaces (`http.check status cfg`, `http.default config`, `orm.find by id …`). The form with an underscore after a module (`http.check_status cfg`) is not in a test of this TS.
- FR-COMP-012 AC-5 → partly: `test lib and plugins.ridgun` section 10 proves "own module first, then the direct imports" in (a) and (b) and that a module that is not imported is not seen in (c); there only the exit status is checked, not the message. `run-modules.sh` proves that a name of two direct imports must be said with its module. Tier 3 of the requirement (a name of a module imported by an import is seen when nothing nearer has it) is NOT what the tests hold: `run-modules.sh` (`import_does_not_bring_what_the_module_imports`) expects a build error for it, by FR-COMP-032.
- FR-COMP-012 AC-6 → not proven by an automated test of this TS. It is a statement about every older program; the whole case suite and the unit suites are what holds it.
- FR-COMP-012 AC-7 → `run-modules.sh`: `a_program_may_have_its_own_module_named_ast` (a file `ast.ridgun` is the module `ast`: `helper` and `ast.helper`, and it imports a module that imports it back), `a_module_named_ast_is_not_seen_by_a_module_that_does_not_import_it`, `the_module_compiler_has_its_own_name_and_an_alias` (`c.area`, `compiler.area`, `c.lower all`) and `a_name_of_pe64_needs_its_import` (since 1.1.23, ADR-0027). `import prelude` reading nothing is not checked here.
- FR-COMP-012 AC-9 → `run-modules.sh`: `modules_named_like_the_compiler_first_imported_inside_an_ordinary_module`, `a_second_ordinary_module_imports_the_module_compiler_after_the_first`, `the_module_compiler_is_read_once_when_the_root_imports_it_first`, laid out like the compiler in `src/main/ridgun/lib/`.
- beyond the criteria → `same_field_at_different_positions.ridgun` also proves the same for two records of ONE module (libs report of 2026-11-12). No requirement states that rule; the `source:` line of the case names FR-COMP-001, which has no word on records.

## Not covered here (to avoid duplication)
- see TS-COMP-032 for what a module sees since 1.0.42 (`export`, a name that does not arrive, two files of one base name); it is the first marker of `run-modules.sh`.
- see TS-COMP-028 for an import that names its package and TS-COMP-029 for the packages a project sees.
- see TS-COMP-025 for opaque types across modules.
- `tests/run.ridgun` has two toolchain checks that name FR-COMP-012 (a record field of an imported library beside a function of the program with that name; a call of several words whose first word is a parameter). They are part of the runner and carry no marker.
