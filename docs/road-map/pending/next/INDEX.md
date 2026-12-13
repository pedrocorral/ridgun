# road-map/pending/next/
Ordered by priority (top first).

| Task | Title | Requirements |
|---|---|---|
| `TASK-0167-step-0-2a-the-input-and-output-of-the-back-end-bel.md` | Step 0.2a: the input and output of the back end belong to driver/ | `FR-COMP-004`, `FR-COMP-026` |
| `TASK-0168-step-0-4-common-id-span-diag-and-graph-the-small-t.md` | Step 0.4: common/id, span, diag and graph, the small types every stage shares | — |
| `TASK-0170-step-0-3-no-import-cycle-between-folders-the-instr.md` | Step 0.3: no import cycle between folders; the instruction type out of elf64, the parser out of modules | — |
| `TASK-0169-step-0-2b-a-stage-gives-its-errors-as-diag-only-dr.md` | Step 0.2b: a stage gives its errors as Diag; only driver/ prints and exits | `FR-COMP-041` |
| `TASK-0125-b31-mode-2-the-state-of-an-agent-whose-step-is-a-l.md` | B31 mode 2: the state of an agent whose step is a lambda or a function value grows in place | `FR-COMP-009` |
| `TASK-0126-rg-139-importing-a-library-bundle-gives-the-module.md` | RG-139: importing a library bundle gives the module the bundle is named after, whatever file it stores first | `FR-COMP-012`, `FR-COMP-032` |
| `TASK-0127-rg-140-stable-build-stable-test-and-stable-check-r.md` | RG-140: `stable build`, `stable test` and `stable check` read the same file for `import str` | `FR-COMP-012` |
| `TASK-0128-e36-rest-forms-of-the-language-left-as-reserved-na.md` | E36 rest: forms of the language left as reserved names become nodes | `FR-COMP-012` |
| `TASK-0129-e37-each-relation-kept-by-prefixes-of-one-map-of-n.md` | E37: each relation kept by prefixes of one map of names gets its own map | — |
| `TASK-0130-e38-a-type-is-a-value-of-the-tree-not-a-text.md` | E38: a type is a value of the tree, not a text | — |
| `TASK-0131-rg-003-with-region-is-not-implemented.md` | RG-003: `with region` is not implemented | — |
| `TASK-0132-rg-005-list-literal-patterns-rejected-in-fn-wrong-.md` | RG-005: list-literal patterns rejected in `fn`, wrong in `op` | — |
| `TASK-0133-rg-008-diagnostics-do-not-use-the-spec-s-error-cod.md` | RG-008: diagnostics do not use the spec's error codes | — |
| `TASK-0134-rg-009-tensors-are-not-implemented-check-against-t.md` | RG-009: tensors are not implemented (check against the tensors that exist) | — |
| `TASK-0135-rg-015-a-file-without-main-builds-and-the-binary-c.md` | RG-015: a file without `main` builds and the binary crashes | — |
| `TASK-0136-rg-017-a-local-named-out-turns-f-out-into-the-post.md` | RG-017: a local named `out` turns `f out` into the postfix print | — |
| `TASK-0137-rg-019-stable-check-skips-modules-in-subfolders-of.md` | RG-019: `stable check` skips modules in subfolders of `lib/` that no program imports | — |
| `TASK-0138-rg-020-stable-test-ignores-tests-in-subfolders-of-.md` | RG-020: `stable test` ignores tests in subfolders of the test folder | — |
| `TASK-0139-rg-021-an-import-that-cannot-be-resolved-is-ignore.md` | RG-021: an import that cannot be resolved is ignored | `FR-COMP-012` |
| `TASK-0140-rg-023-char-from-code-with-a-code-of-128-or-more-g.md` | RG-023: `char_from_code` with a code of 128 or more gives 2 bytes | — |
| `TASK-0141-rg-032-stable-add-names-the-dependency.md` | RG-032: `stable add ../..` names the dependency `..` | — |
| `TASK-0142-rg-033-stable-new-writes-a-test-ridgun-that-hides-.md` | RG-033: `stable new` writes a `test.ridgun` that hides the library `test` | — |
| `TASK-0143-rg-036-a-library-bundle-carries-a-copy-of-its-depe.md` | RG-036: a library bundle carries a copy of its dependencies | — |
| `TASK-0144-rg-037-stable-deps-says-no-dependencies-for-a-proj.md` | RG-037: `stable deps` says no dependencies for a project that has them | — |
| `TASK-0145-rg-044-a-parameter-named-context-is-dropped.md` | RG-044: a parameter named `context` is dropped | — |
| `TASK-0146-rg-053-spawn-followed-by-a-function-name-of-severa.md` | RG-053: `spawn` followed by a function name of several words does not build | — |
| `TASK-0147-rg-054-spawn-f-x-then-join-gives.md` | RG-054: `spawn (f x)` then `join` gives `()` | — |
| `TASK-0148-rg-058-a-match-with-no-clause-that-takes-the-value.md` | RG-058: a match with no clause that takes the value gives `()` instead of stopping | — |
| `TASK-0149-rg-069-a-round-trip-to-a-stateless-agent-keeps-mem.md` | RG-069: a round trip to a stateless agent keeps memory (fixed in isolation; check the server) | `FR-COMP-009` |
| `TASK-0150-rg-086-stable-deps-copies-each-path-dependency-who.md` | RG-086: `stable deps` copies each path dependency whole, its `.stable/` and `target/` included | — |
| `TASK-0151-rg-095-module-names-leak-when-a-library-module-spa.md` | RG-095: module names leak when a library module spans several files | `FR-COMP-012` |
| `TASK-0152-rg-096-solstice-s-server-keeps-memory-per-request.md` | RG-096: Solstice's server keeps memory per request | — |
| `TASK-0153-rg-098-a-lambda-passed-to-fold-over-a-list-of-list.md` | RG-098: a lambda passed to `fold` over a list of lists gets no list types | — |
| `TASK-0154-rg-099-a-built-in-passed-by-name-to-map-gives-wron.md` | RG-099: a built-in passed by name to `map` gives wrong values | — |
| `TASK-0155-rg-103-and-and-or-evaluate-both-sides.md` | RG-103: `and` and `or` evaluate both sides | — |
| `TASK-0156-rg-104-stable-deps-takes-a-bundle-from-a-nested-co.md` | RG-104: `stable deps` takes a bundle from a nested copy | — |
| `TASK-0157-rg-106-an-unknown-constructor-in-a-pattern-is-not-.md` | RG-106: an unknown constructor in a pattern is not reported | — |
| `TASK-0158-rg-116-windows-and-macos-executables-carry-the-lin.md` | RG-116: Windows and macOS executables carry the Linux system calls | — |
| `TASK-0159-rg-117-two-modules-with-the-same-last-name-in-diff.md` | RG-117: two modules with the same last name in different folders share their names | `FR-COMP-012` |
| `TASK-0160-rg-119-a-function-name-of-five-or-more-words-passe.md` | RG-119: a function name of five or more words passed as a value is read as variables | — |
| `TASK-0161-rg-120-the-imports-of-one-file-reach-every-file-of.md` | RG-120: the imports of one file reach every file of the same module | `FR-COMP-012` |
| `TASK-0162-rg-122-a-clause-that-starts-with-import-is-read-as.md` | RG-122: a clause that starts with `import` is read as an import | — |
| `TASK-0163-rg-124-a-pool-worker-leaks-per-request-when-its-st.md` | RG-124: a pool worker leaks per request when its state feeds a local | — |
| `TASK-0164-rg-134-the-spec-s-fold-add-pair-0-xs-against-the-a.md` | RG-134: the spec's `fold add pair 0 xs` against the arity rule | — |
| `TASK-0165-rg-135-a-list-literal-over-several-lines-does-not-.md` | RG-135: a list literal over several lines does not parse | — |
| `TASK-0166-gate-once-after-every-task-above-is-done.md` | Gate once, after every task above is done | — |
| `TASK-0023-remove-global-context-shared-and-atomic-from-ridgu.md` | Remove `global ::`, `context ::`, `shared ::`, and `atomic` from Ridgun compiler and docs | `FR-COMP-009` |
| `TASK-0116-types-are-inferred-by-unification-in-the-module-in.md` | Types are inferred by unification in the module infer (ADR-0029) | `FR-COMP-038`, `FR-COMP-030` |
| `TASK-0117-a-module-is-named-with-a-word-before-the-function-.md` | A module is named with a word before the function or the operator (ADR-0028) | `FR-COMP-012` |
