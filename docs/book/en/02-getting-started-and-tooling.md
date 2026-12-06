# Chapter 02: Your Two Best Friends: `ridgunc` and `stable` (Zero YAML Files, Promised)

Some languages have a wonderful compiler, but a project tooling ecosystem that feels like it was designed by your worst enemy: a 400-line `Makefile` with invisible tabs, an endless `pom.xml`, or a `webpack.config.js` that stops working if you look at it funny...

In Ridgun we made ourselves a very simple promise on day one:

> *"There will be only two executables in the entire ecosystem (`ridgunc` and `stable`), both will be written in Ridgun itself, and the project configuration file (`build.ridgun`) will be ordinary Ridgun code. No JSON, no YAML, no TOML, no weird inventions."*

Let's see how to use them.

---

## 2.1. `ridgunc`: The Sniper for Standalone Files

When you have a single `.ridgun` file in front of you and want to test a quick idea, check its types, or compile an executable, you talk directly to **`ridgunc`**.

It only has 3 commands you actually need to remember:

```bash
# 1. "Does this compile, or did I mess up a type?"
ridgunc check experiment.ridgun

# 2. "Run it now!" (Compiles and runs in one go)
ridgunc run experiment.ridgun

# 3. "Build me a standalone native ELF binary to go"
ridgunc build experiment.ridgun -o my_program
```

### The Hidden Superpower of `ridgunc check`
When you run `ridgunc check`, it doesn't just tell you *"0 errors"*. It also reveals which execution strategy the static analyzer chose for each of your functions:
- **`InlineSequential`**: *"This function is small and direct; I'll run it inline with zero scheduling overhead"*.
- **`LazyStealableTask`**: *"There is recursion or a parallel `||` graph here; I'll set it up so other CPU cores can steal work if needed"*.

### The Scalpel Inside `ridgunc build` (Why Your Binaries Don't Weigh 20 MB)
When you run `ridgunc build`, the compiler doesn't just dump all the code from every library you imported:
1. It starts at your `main` function and walks the call graph to see **which functions you actually use**. If you imported a massive 80-function library but only call 2 of them, the other 78 are discarded before ever touching the assembler (*Tree-Shaking*).
2. It finds every tail-recursive function and turns it into a native `loop` that consumes **0 bytes of stack**.
3. It runs the final link pass with full link-time optimization (*fat LTO*) and strips DWARF debug bloat to leave you with a compact, razor-sharp binary (~350 KB).

---

## 2.2. `stable`: When Your Project Grows and You Want Order

A standalone file is great for a script, but the moment you have multiple modules, shared libraries, and test suites, you need an orchestra conductor. That conductor is **`stable`**.

The directory layout of a Ridgun project is completely straightforward:

```text
my-super-tool/
├── build.ridgun              # The project manifest (it's Ridgun code!)
├── src/
│   ├── main/
│   │   └── ridgun/
│   │       ├── lib/          # Your reusable modules (`import utils`)
│   │       └── app/
│   │           └── main.ridgun # Entry point (`main => ()`)
│   └── test/
│       └── ridgun/           # Your test suites (`test *.ridgun`)
│           └── test all.ridgun
└── target/                   # Where compiled binaries appear
```

---

## 2.3. `build.ridgun`: A Configuration File That Will Never Lie to You

Why did we refuse to use YAML or TOML to configure a Ridgun project?
Because in YAML you misalign two spaces of indentation and don't find out until deployment fails. By contrast, since **`build.ridgun` is a Ridgun file**, it has static types, gets verified by `stable check`, and formats itself with `stable format`:

```ridgun
fn :: project name => String
      project name =  "my-super-tool"

fn :: project version => String
      project version =  "0.1.0"

-- "exe" (executable), "lib" (.ridgunlib + .so library), or "both"
fn :: project kind => String
      project kind =  "both"

fn :: main entry => String
      main entry =  "src/main/ridgun/app/main.ridgun"

fn :: source dir => String
      source dir =  "src/main/ridgun"

fn :: test dir => String
      test dir =  "src/test/ridgun"

fn :: target dir => String
      target dir =  "target"

fn :: dependencies => [String]
      dependencies =  []

fn :: plugins => [String]
      plugins =  []

fn :: task check all => String
      task check all =  "./bin/stable check && ./bin/stable test"
```

If you mistype a field or return type, the compiler tells you immediately. Notice how all setting functions use **natural spaces** (`project name`, `project kind`, `source dir`, `task check all`) instead of underscores.

---

## 2.4. Your Daily Routine with `stable` (The Fantastic Four)

When working inside your project, your day-to-day workflow boils down to four commands:

### 1. `stable format` — The End of Team Style Wars
```bash
stable format
```
Your teammate puts three spaces before `=>` and you put one? Doesn't matter. Run `stable format` and in under a second it leaves **every** `.ridgun` file in the repository aligned like a Swiss watch.

### 2. `stable check` — Instant Radar
```bash
stable check
```
Walks every module in `src/main/ridgun/`, verifies types, constructors, arities, and tensor dimensions, and gives you a module-by-module verdict.

### 3. `stable test` — Sleep Soundly at Night
```bash
stable test
```
Finds all `src/test/ridgun/test *.ridgun` suites, executes them, and verifies every `assert equals` and `assert true`.

```ridgun
-- Example of src/test/ridgun/test math.ridgun
import test

double Int => Int
double x   =  x * 2

main => ()
main =
  assert equals (double 21) 42
  assert true ((double 5) > 0)
```

### 4. `stable built` (and `stable clean`) — Ready for Production
```bash
stable built
```
Compiles all native targets into `target/`. And if you ever want to wipe `target/` and start fresh: `stable clean`.

---

## 2.5. Building and Using Reusable Libraries (`.ridgunlib` & ELF64 `.so`) and `stable` Plugins

A library module does not need `main => ()`: it exports `type`, `expand type`, `fn ::`, and `op ::` declarations for other projects to import.

### 1. Creating a Library Project with `stable`
```bash
stable new --lib geometry
cd geometry
stable built lib
```
When compiling in library mode (`project kind = "lib"` or `stable built lib`), the compiler disables `main`-rooted dead-code elimination so **all** exported functions and types are preserved, producing two artifacts in `target/`:
- **`target/geometry.ridgunlib`**: a self-contained Ridgun library bundle ready to be imported from any project via `import geometry` or `import "target/geometry.ridgunlib"`.
- **`target/libgeometry.so`**: a native Linux ELF64 shared object (`ET_DYN`, for `x86_64` or `arm64-linux`).

```ridgun
-- src/main/ridgun/lib/geometry.ridgun (No main function required!)
type Point = x: Int, y: Int

fn :: shift point Point Int Int => Point
      shift point p     dx  dy  =  Point ((x p) + dx) ((y p) + dy)

fn :: point coords Point => Int Int
      point coords p     =  (x p, y p)
```

### 2. How Do I Import a Module or Library? (`import`)

Without horrific relative paths like `../../../lib/stuff.ridgun`. If you have a module at `src/main/ridgun/lib/geometry.ridgun` or a `geometry.ridgunlib` package (in `target/`, `lib/`, or `.stable/deps/` after `stable deps`), write at the top of any file:

```ridgun
import geometry
```

All functions, operators, and types from `geometry` become available immediately, and Ridgun's canonical loader guarantees each library is included **only once** even across diamond imports. A library offers its own names; what it imports for its own use stays inside it unless it says `export` (see Chapter 06).

### 3. Extending `stable` with Custom Tasks (`fn :: task`) and Plugins (`plugins/*.ridgun`)
- **In `build.ridgun`**: declare any `fn :: task <words...> => String` (e.g., `fn :: task serve web => String`) and run it via `stable serve web`.
- **In `plugins/*.ridgun` or `.stable/plugins/*.ridgun`**: drop `.ridgun` plugin modules that contribute `fn :: task ...` commands or their own `fn :: main => ()` entrypoint, or extend `expand type StableCommand`. Inspect active extensions anytime with `stable tasks` and `stable plugins`.

### 4. Opt-in Strict Mode (`--strict` and `strict mode = True`)
By default, neither `ridgunc` nor new projects scaffolded with `stable new` or `stable init` enable strict mode. However, when you want to enforce 100% canonical space-separated Ridgun style across a project, pass `--strict` to `ridgunc` (`ridgunc check --strict`, `ridgunc build --strict`) or set `fn :: strict mode => Bool` (`strict mode = True`) in `build.ridgun`. Strict mode rejects with a **compilation error**:
1. Any underscore `_` inside a `fn ::` or `op ::` declaration name (write `fn :: compute total`, never `fn :: compute_total`; local variable names and record field names may still use `_`).
2. Any parenthesized or comma-separated multi-value return type after `=>` (write `=> Int Int` or `=> RToken [RToken]`, never `=> (Int, Int)`).
3. A line that calls a function, drops the value it gives (one that is not `()`), and does not say so: write `save row 3 -> ()` when you only want what `save row` does (Chapter 07).
4. A guard block or alternatives whose only line is `| otherwise => e`: it always gives `e`, so write `e` (Chapter 04).

---

## 2.6. The Standard and Cryptographic Library Ecosystem (`ridgun-libs`)

Ridgun ships with an official suite of **38 pure-Ridgun libraries** (`ridgun-libs`), compiled as `.ridgunlib` bundles and ELF64 `.so` shared libraries ready to import via `import <name>`:

| Family | Libraries (`import ...`) | What They Provide |
|---|---|---|
| **1. Text, Formats & Templates** | `str`, `fmt`, `regex`, `diff`, `template`, `json`, `csv`, `ini`, `codec`, `locale` | String processing, tabular formatting, Thompson NFA regular expressions (`regex`), Myers diff (`diff`), logic-less templates (`template`), `json`/`csv`/`ini` parsers and serializers, and hex/Base64 encoding (`codec`). |
| **2. Collections, Math & Tensor Algebra** | `list`, `btree`, `math`, `tensor`, `linalg`, `hashmap` | Functional list algorithms, ordered in-memory B-trees (`btree`), numerical routines (`math`), typed tensor views/builders (`tensor`), and linear algebra decompositions (`linalg`). |
| **3. OS, Filesystem & CLI** | `posix`, `io`, `path`, `glob`, `cli`, `time`, `log`, `uuid`, `test` | POSIX descriptors and signals (`posix`), deadline-aware I/O (`io`), path/glob matching (`path`, `glob`), typed CLI flags (`cli`), monotonic clocks (`time`), structured logging (`log`), RFC 4122 `uuid`, and test assertions (`test`). |
| **4. Cryptography & Security** | `crypto`, `argon2id`, `jwt`, `hash`, `tls` | Raw 32-byte binary SHA-256 (`sha256 raw` / `sha256 bytes`), HMAC-SHA-256, PBKDF2-HMAC-SHA-256, HKDF, ChaCha20-Poly1305 AEAD (`crypto`), RFC 9106 `argon2id` password hashing over `Tensor[U64 * 8 * 16]` with zero-allocation BlaMka permutations (`argon2id`), and signed tokens (`jwt`). |
| **5. Networking, Protocols & Agents** | `socket`, `http`, `ws`, `agent`, `pool`, `net_agent`, `mail`, `ai` | POSIX TCP/UDP sockets (`socket`), HTTP/1.1 client/server (`http`), RFC 6455 WebSockets (`ws`), agent supervisors (`agent`), worker pools (`pool`), and reactive agent-driven network servers (`net_agent`). |

Now that you have the toolbox and libraries under control, let's move on to **Chapter 03** to master functions, types, blocks, and string tricks.
