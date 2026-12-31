# AGENTS.md — Ridgun Agent Harness (`v0.9.30`)

Drop-in agent instructions for any AI coding assistant working on a **Ridgun (`.ridgun`)** repository.

## 1. Before Touching Any `.ridgun` File or `build.ridgun`
1. Read `tools/harness/instructions/ridgun.md` (syntax & memory invariants) and `tools/harness/instructions/stable.md` (`stable` project manager, `build.ridgun`, libraries, custom tasks, and plugins).
2. Read `tools/harness/skills/implement-code-ridgun/SKILL.md` (complete grammar, idiomatic `->` pipeline chaining, `(+ _ _ +)` sequence masks, `_ =`-free blocks, anti-patterns table, built-in runtime functions, and toolchain workflow) and `tools/harness/skills/implement-stable-project/SKILL.md` (`stable` commands, `.ridgunlib`/`.so` library builds, custom tasks, and framework plugins).
3. Inspect `tools/harness/skills/implement-code-ridgun/references/cheatsheet.ridgun`, `tools/harness/skills/implement-stable-project/references/build_cheatsheet.ridgun`, and `tools/harness/skills/implement-stable-project/references/plugin_cheatsheet.ridgun` for canonical, verified examples.

## 2. Core Golden Rules of Ridgun (`v0.9.30`)
1. **100% Pure Ridgun Toolchain (Executables & Reusable Libraries)**:
   - The compiler (`./bin/ridgunc` / `target/ridgunc`) and project manager/formatter (`./bin/stable` / `target/stable`) are 100% self-hosted in Ridgun (`src/main/ridgun/`) and emit standalone Linux ELF64 executables (`x86_64` and `ARM64` / Raspberry Pi), `.ridgunlib` library bundles (`ridgunc build --lib`), and ELF64 `ET_DYN` shared objects (`ridgunc build --so`, `stable built lib`) directly without Rust, C, or `rustc`.
2. **Idiomatic Left-to-Right Pipeline Chaining (`->`), `(+ _ _ +)` Sequence Masks & `_ =`-Free Blocks (`FR-COMP-014`)**:
   - Prefer the recommended idiomatic Ridgun pipeline style (`2b`): start with a natural infix call and chain stages with `->` into a terminal target variable (`xs map (x => x * 2) -> filter (x => x > 6) -> compact limit 14 -> results`).
   - Any value piped from the left of `->` (or left of an infix call `x f a b`) enters as the **first argument** of the right-hand `fn ::` or `op ::` (`x -> f a b` $\equiv$ `x f a b` $\equiv$ `f x a b`, or use `_` placeholder: `payload -> write_file path _`).
   - Filter/unpack multi-value tuple returns right inside a pipeline using `-> (+ _ _ +) ->` (`parse header packet "v0.9.21" -> (+ _ _ +) -> combine status -> summary`), and pipe into agents via `-> send to ag` or `-> ask to ag`.
   - Never write `_ =` before side-effect statements (`echo`, `write_file`, `shell_exec`, `log`, etc.); append `-> ()` (`shell_exec cmd -> ()`) when the final expression of a `=> ()` function needs to discard a non-`()` return value.
3. **Natural Space-Separated Function Names & Unified Tuple/Sequence Signatures (`FR-COMP-005`, `FR-COMP-008`)**:
   - Always use natural spaces instead of `_` in multi-word function names (`fn :: format app err AppErr => String`), `build.ridgun` settings (`fn :: project name => String`), and built-in calls (`assert equals`, `str len`, `read file`, `sys poll`).
   - Argument sequences and tuples are unified (`FR-COMP-008`): prefer clean space-separated tuple and return type signatures (`=> Int Int [String String] String`, `[String String]`, `(A B)`) over comma-heavy `(Int, Int, [(String, String)], String)`.
4. **Extensible `stable` Tasks & Plugins (`FR-TOOL-003`)**:
   - Projects can define custom `fn :: task <name> => String` commands and `fn :: plugins => [String]` extensions in `build.ridgun` or `plugins/*.ridgun` (inspected via `stable tasks` and `stable plugins`).
5. **Tabular 2D Alignment (`=>`, `=`, `->`)**:
   - Type signatures act as column headers; pattern clauses align arguments under their types and `=` under `=>`. Always run `./bin/stable format <file.ridgun>` after editing.
6. **Unified `=` Block Grammar (`(none)`, `|`, `||`) & Compact Closers (`|.` / `||.`)**:
   - Every clause, local binding (`x =` / `mut x =`), and guard branch (`| cond =` / `| otherwise =`) ends with `=`.
   - Use **`|.`** (preferably inline: `| otherwise = val |.`) when a nested `|` decision tree returns to an outer branch or statement below it.
   - Use **`|| expr -> var`** for parallel DAG bindings (the `where` keyword does not exist in Ridgun), and **`||.`** when returning from an inline `||` block to sequential statements below.
7. **Immutable by Default (`x = ...`) vs Explicit Mutable (`mut x = ...`)**:
   - Local variables are immutable constants unless declared with `mut x = expr`.
   - Logical operators are lowercase words: `and`, `or`, `xor`, `not` (`and` and `or` short-circuit on `Bool`); `<`, `>`, `<=`, `>=` compare `Int`, `Float`, and `String` (lexicographically).
   - Use `xs map f`, `xs filter p`, `xs fold init f` for sequential traversal, and **`xs ||map f`** / **`xs ||filter p`** for multicore parallel traversal (both for top-level functions and capturing `(x => expr)` closures).
8. **Deterministic Memory Without GC (`RMM1` & `RMM2`)**:
   - Incoming function arguments are untouched (`+0 / -0`), local/container assignments increment (`+1`), returned locals are spared in transit, and non-returned locals cascade `-1` on scope exit.

## 3. Verification Loop (Run After Every Change)
```bash
# 1. Format into canonical tabular style
./bin/stable format

# 2. Type-check and run static DAG/RMM analysis across all modules
./bin/stable check

# 3. Compile & run all test suites in parallel
./bin/stable test

# 4. Build standalone ELF64 executables or reusable libraries (.ridgunlib / .so)
./bin/stable built
./bin/stable built lib
./bin/ridgunc build --lib my_lib.ridgun -o my_lib.ridgunlib
./bin/ridgunc build --so my_lib.ridgun -o libmy_lib.so
./bin/ridgunc build --target arm64-linux src/main/ridgun/ridgunc/main.ridgun -o /tmp/ridgunc_arm64
```
