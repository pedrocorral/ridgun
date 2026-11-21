# Chapter 08: Tensors, RMM Compiled Memory (`RMM1`/`RMM2`), Regions, and Systems

So far we have seen the friendly, elegant, mathematical side of Ridgun: pure functions, algebraic data types, *pattern matching*, decision trees with `|` / `|.`, and parallel `||` graphs with `->` that put every core of your processor to work without asking you for a single `Mutex`.

At this point, a veteran systems programmer at the back of the room usually raises a hand with a half-smile and asks:

> *"All of this is lovely for computing invoices or compiling ASTs, but what happens when I need to multiply matrices of millions of floats at breakneck speed? What about memory? Is there a Garbage Collector hiding under the rug waiting for the worst possible moment to freeze my program for 200 milliseconds? And how do I talk to a real Unix operating system?"*

Excellent questions. Let's pop the hood of Ridgun and see how it handles low-level systems work, numerical computing, and deterministic memory.

---

## 8.1. The Memory Dilemma: Neither Garbage Collector Nor Borrow Checker Fights (`RMM1` and `RMM2`)

In modern programming languages there are usually two irreconcilable camps:

1. **The Garbage Collector camp (Java, Go, Python, JS, Haskell, OCaml):** you allocate memory freely and, every now and then, an invisible garbage truck stops all traffic in your program to trace which objects are still alive and which are dead. It is wonderfully convenient... until you are building an ultra-fast systems tool or a strict-latency server and the garbage truck decides to double-park.
2. **The manual control / Borrow Checker camp (C, C++, Rust):** there is no garbage collector, but in exchange you either juggle raw pointers by hand (risking a `Segmentation fault` or *use-after-free*) or spend half the afternoon arguing with the *borrow checker* about why `'a` does not live as long as `'b`.

Ridgun solves this dilemma at the root with **Ridgun Memory Management (`RMM`)**, a deterministic system of two complementary policies (**`RMM1`** and **`RMM2`**) combined with **lexical regions (`with region`)**:

### Policy `RMM1` — Compiled Memory Management (Linear and Conditional CMM)
When the compiler statically knows the flow of local variables inside a function:
- **Linear CMM**: `ridgunc` computes at compile time the **exact last line** where each local variable (`a`, `b`, ...) is read and inserts its deterministic deallocation (`rg_cmm_drop`) immediately afterward, or transfers ownership with zero copies (`rg_cmm_move`) when the variable is returned as the result.
- **Conditional CMM (`ptr(a) != ptr(c)`)**: what if a function like `choose cond a b` returns either `a` or `b` depending on a runtime condition? `ridgunc` builds the ancestor table and emits a **1-CPU-cycle** pointer-identity guard: when `b` is no longer used while `c` remains alive, it checks `if ptr(b) != ptr(c) { free(b) }`. The unchosen branch is freed immediately and the chosen one survives intact.

### Policy `RMM2` — Assignment Counting and Structural Cascade
And what happens when you nest data structures inside other data structures (`xs = [a, b]`), reassign mutable variables (`mut x = ...`), or chain complex calls? That is where **`RMM2`** steps in, governing the entire lifecycle through four airtight mathematical rules:

1. **Incoming function arguments are untouched (`+0` on entry, `-0` on exit)**: passing a list or a record into a function never increments or decrements reference counters needlessly.
2. **Every assignment to a local variable or container slot adds `+1`**:
   - `a = [10, 20]` $\rightarrow$ block `M1` is born with counter `1`.
   - `xs = [a, b]` $\rightarrow$ list `xs` is born with `1`, and because it holds references to `a` and `b`, both climb to `2`.
   - If you reassign a mutable variable (`mut x = ...` and later `x = new_val`), `RMM2` applies **`+1`** to the new value first before applying **`-1`** to the old one.
3. **Upon exiting the function, local variables that are NOT returned receive `-1`**: if a structure's counter reaches `0`, its memory is freed on the spot and **it cascades `-1`, one by one, to each of its direct children**.
4. **The value returned by the function is exempt in transit**: it receives its local-variable `-1` without being destroyed as it crosses the return boundary, so when the caller writes `c = my func ()`, the `+1` from that assignment leaves its counter at `1`.

```ridgun
choose Bool [Int] [Int] => [Int]
choose cond a     b     =
  | cond      = a
  | otherwise = b

rmm2 example Bool => Int
rmm2 example cond =
  a = [10, 20, 30]         -- M1 (rc = 1)
  b = [40, 50, 60]         -- M2 (rc = 1)
  c = choose cond a b      -- `c` gets +1; the unchosen list dies right here (rc -> 0)
  (count a) + (count c)    -- On exit, `a` and `c` get -1 and 0 live blocks remain
```

---

## 8.2. Quota-Bounded Lexical Regions (`with region`): $O(1)$ Memory Firewalls

Alongside `RMM1` and `RMM2`, whenever you are parsing an external network packet, a massive file, or a batch of untrusted data and want to enforce a **strict RAM ceiling**, you wrap the computation in a **`with region`** block:

```ridgun
process frame String => Result
process frame raw    =
  with region 64_KB do
    clean = map clean line (split lines raw)
    count valid clean
```

1. **Hardware/runtime-guaranteed quota**: if code inside the block attempts to allocate even a single byte beyond `64_KB` (`65,536` bytes), the runtime cleanly aborts the block, frees the entire temporary arena in constant $O(1)$ time, and returns `Err OutOfMemory` without crashing the process.
2. **Instantaneous deallocation on exit**: the moment the `with region` block finishes, all temporary memory in the arena vanishes in one stroke with zero fragmentation.

---

## 8.3. Native Tensors, Einstein Contraction (`@`), and Symbolic Dimensions

If you have ever programmed in Python with NumPy or PyTorch, you have almost certainly suffered the classic crash 41 minutes into a training run:

```text
RuntimeError: mat1 and mat2 shapes cannot be multiplied (128x64 and 32x128)
```

In Ridgun, **`Tensor`** values are first-class native citizens and their dimensions are part of the type signature:

```ridgun
-- If (N × K) and (K × M) go in, (N × M) MUST come out!
multiply matrices Tensor[N, K] Tensor[K, M] => Tensor[N, M]
multiply matrices a            b            =  a_ik @ b_kj
```

Notice three standout details:
1. **Static dimension verification (`Tensor[N, K]`)**: the inner axis `K` of the first matrix must match the leading axis `K` of the second. If you try to pass incompatible dimensions, `ridgunc check` stops you before executing a single instruction.
2. **Einstein index notation (`a_ik @ b_kj`) and Hadamard broadcasting (`a_ij * b_j`)**:
   - With **`@`**, indices repeated across all operands (`k`) are contracted (summed over) while unique indices (`i`, `j`) survive in the output tensor.
   - With **`+`, `-`, `*`, `/`**, indices align dimensions and perform automatic *broadcasting* (`a_ij * b_j` multiplies each row `i` of `a` by vector `b_j` without needing `unsqueeze` or `reshape`).
3. **Typed Tensors (`Tensor[T * d1 * d2]`), Mathematical Subscripts `t_(i, j)`, Slice Views `t_(i,)`, and *In-Place* Axis Mapping (`in`)**:
   You can allocate zero-initialized tensors with explicit element types (`U64`, `Int`, `Float`, `Byte`), index them with mathematical subscripts `t_(i, j)`, take zero-copy row (`t_(i,)`) or column (`t_(,j)`) views, destructure multi-return calls directly into tensor elements with zero heap allocations, and map functions in-place along an axis using `map ... in` or `||map ... in`:
   ```ridgun
   fn :: blamka p16 Tensor[U64 * 16] => ()
         blamka p16 v                =
           v_(0), v_(4), v_(8), v_(12) = blamka g v_(0) v_(4) v_(8) v_(12)

   fn :: blamka p8 Tensor[U64 * 8] => ()
         blamka p8 v               =
           v_(0), v_(2), v_(4), v_(6) = blamka g v_(0) v_(2) v_(4) v_(6)

   fn :: compress block Tensor[U64 * 8 * 16] Tensor[U64 * 8 * 16] => Tensor[U64 * 8 * 16]
         compress block x                    y                    =
           r_ij = x_ij xor y_ij
           z_ij = r_ij
           ||map blamka p16 in z_(i,)
           ||map blamka p8 in z_(,j)
           z_ij xor r_ij
   ```

4. **Element-wise expressions are one loop (`((a_i + b_i) xor d_i) rotl 16`)**:
   An expression over tensors written with subscripts is computed element by element in a single loop over machine words. The compiler builds that loop three times (plain x86-64, AVX2 and AVX-512) and the program runs the widest one the processor has. No temporary tensor is made for each operator.
   ```ridgun
   fn :: quarter Tensor[U32 * n] Tensor[U32 * n] Tensor[U32 * n] => Tensor[U32 * n]
         quarter a b d =  ((a_i + b_i) xor d_i) rotl 16

   fn :: low nibble Tensor[U8 * n] => Tensor[U8 * n]
         low nibble a =  (a_i shr 4) and 0x0F

   fn :: sbox Tensor[U8 * n] Tensor[U8 * m] => Tensor[U8 * m]
         sbox table x =  table_(x_i)

   fn :: seal Tensor[U8 * n] Tensor[U32 * n] => Tensor[U8 * n]
         seal msg key =  msg_i xor (key_i as U8)

   fn :: dot Tensor[Real * n] Tensor[Real * n] => Real
         dot a b =  tensor sum (a_i * b_i)
   ```
   - **Operators**: `+ - * / %`, `and or xor`, `shl shr rotl rotr`, and `mulhi`, `clmul`, `clmulhi` for the high half of a product and for carry-less products. A number can be an operand (`a_i + 1`, `a_i and 0xFF`).
   - **Widths**: `Tensor[U8]`, `Tensor[U16]`, `Tensor[U32]` and `Tensor[U64]` are stored packed and wrap at their width: `0xFFFFFFFF + 2` in a `Tensor[U32]` is `1`.
   - **By index**: `table_(x_i)` reads the element that each `x_i` names (a lookup table, a permutation), and `q_(p_i) = v_i` writes to those places.
   - **Changing width**: `e as U8` (also `U16`, `U32`, `U64`) inside the expression.
   - **Totals**: `tensor sum`, `tensor min` and `tensor max` of an expression run in the same loop.
   - **Statements**: consecutive statements over tensors of one shape are joined into one loop.

---

### Processor instructions without leaving Ridgun (`arch ::`)
Some algorithms have their own processor instructions (AES, SHA-256). An `arch ::` function works on *groups* (small tensors of `U8`, `U16` or `U32`) and has a portable definition, written in Ridgun, plus variants that name the instructions of one architecture:

```ridgun
arch :: aes last round Tensor[U8 * 16] Tensor[U8 * 16] Tensor[U8 * 256] => Tensor[U8 * 16]
        aes last round s k box =
          t = box_(s_i)
          r = group pick t [0, 5, 10, 15, 4, 9, 14, 3, 8, 13, 2, 7, 12, 1, 6, 11]
          r_i xor k_i
        aes last round s k box on x64 =
          group as u8 (cpu aesenclast (group as u64 s) (group as u64 k))
```

The first clause runs everywhere, WebAssembly included. The clause `on x64` is taken when the program starts on a processor that has `aesenclast`; you do not write which feature it needs, the compiler knows it from the instruction. Both must give the same bits: `stable test` runs every suite a second time with `RIDGUN_CPU=2`, which forces the portable definitions. `on x64 by 4` declares a variant that takes four groups at once.

## 8.4. POSIX Systems Primitives

The `ridgunc` compiler itself, the `stable` build manager, and Unix systems utilities are written in Ridgun. To make that possible, the language includes direct POSIX primitives:

| Primitive | Signature | What It Does |
|---|---|---|
| `cli args` | `=> [String]` | Command-line arguments (`argv`). |
| `read file` / `write file` | `String => String` / `String String => ()` | Full file reading and writing on disk. |
| `read bytes` / `write bytes` | `String => Tensor[U8]` / `String Tensor[U8] => ()` | Exact byte-by-byte binary reading and writing (`0..255`). |
| `list dir` / `file lstat` | `String => [String]` / `String => ...` | Directory listing and POSIX metadata inspection (`lstat`). |
| `sha256 file` / `sha256 str` | `String => String` | Native 64-character hex SHA-256 cryptographic hash. |
| `sha256 raw` / `sha256 bytes` | `String => String` | Raw 32-byte binary SHA-256 digest (supports embedded `0x00` bytes with zero hex conversion overhead). |
| `sys exec` / `shell exec` | `... => Int` | Operating system process execution. |
| `sys getcwd` / `sys chdir` | `=> String` / `String => Int` | Query or change the current working directory. |
| `sys getenv` / `sys setenv` | `String => String` / `String String => Int` | Process environment variables. |
| `sys getuid` / `sys getgid` | `=> Int` | Real process UID and GID (`doas`, security tools). |
| `sys exit` | `Int => ()` | Terminate the process with an exit code. |

---

## 8.5. Real-World Case Study: Building `rg-wc`, a Parallel Unix Utility

Let's bring together everything we have learned from Chapter 01 to Chapter 08 in a real systems program: a parallel version of the Unix `wc` utility (line and byte counter across multiple files) written in pure Ridgun:

```ridgun
-- 1. Model file metrics using an ADT record (Chapter 06)
type Metrics = file: String, lines: Int, bytes: Int

-- 2. Count newline characters (ASCII code 10) with TCO tail recursion (Chapter 04)
fn :: count newlines String Int Int Int => Int
      count newlines text   pos end acc =
        | pos >= end                    = acc
        | (str char at text pos) == 10  = count newlines text (pos + 1) end (acc + 1)
        | otherwise                     = count newlines text (pos + 1) end acc

fn :: line count String => Int
      line count text   =  count newlines text 0 (str len text) 0

-- 3. Analyze a file and return its Metrics record
fn :: analyze file String => Metrics
      analyze file path   =
        content = read file path
        || line count content -> n_lines
        || str len content    -> n_bytes ||.
        Metrics path n_lines n_bytes

-- 4. Format each row and sum totals using `fold` and `||` (Chapter 07)
fn :: format metric Metrics => String
      format metric m       =  "{lines m}\t{bytes m}\t{file m}"

fn :: sum lines Int Metrics => Int
      sum lines acc m       =  acc + (lines m)

fn :: sum bytes Int Metrics => Int
      sum bytes acc m       =  acc + (bytes m)

fn :: generate report [String] => String
      generate report paths    =
        metrics = ||map analyze file paths
        || map format metric metrics -> rows
        || fold sum lines 0 metrics  -> total_l
        || fold sum bytes 0 metrics  -> total_b ||.
        "{rows}\nTotal: {total_l} lines, {total_b} bytes"

fn :: main => ()
      main =
        echo (generate report ["README.md", "AGENTS.md"])
```

Pause for a second and look at those ~40 lines of code:
- There is not a single `null`, unchecked exception, or `Mutex`.
- `count newlines` compiles down to a native `loop` using 0 bytes of stack thanks to automatic TCO.
- `||map analyze file paths` processes files in parallel across all cores of your CPU, and the `||` block computes the formatted rows, total lines, and total bytes simultaneously.
- Temporary memory is freed deterministically via **`RMM1`/`RMM2`**.
- And when you run `ridgunc build rg_wc.ridgun -o rg-wc`, you get a self-contained ~350 KB native binary ready to copy into `/usr/local/bin`.

---

## 8.6. Final Roadmap: The 10 Golden Rules of the Ridgun Programmer

1. **Always write the contract (`=>`) first and the equations (`=`) second:** thinking about types first makes the compiler work for you.
2. **Let `stable format` typeset your tables:** type with single spaces and let the tool align columns, `=>`, `=`, and `->`.
3. **Remember the universal `=` rule:** after any `=` you can open a sequential block, a `|` guard tree, or a parallel `||` graph.
4. **Use `|.` and `||.` only when closing a nested block to return to an outer level:** keep deep decision trees compact and unambiguous.
5. **Immutable by default (`x = ...`), explicitly mutable (`mut x = ...`):** reach for `mut` only when a local accumulator genuinely calls for it.
6. **Use clear lowercase boolean operators (`and`, `or`, `xor`, `not`) and always close your guards with `| otherwise =`.**
7. **Model your domain with ADTs (`type`):** use records with `with field = value` and sum types (`Option`, `Result`) instead of `null`.
8. **Parallelize by declaring dependencies with `|| expr -> var` and `||map` / `||filter`:** let the compiler verify acyclicity and distribute work across cores.
9. **Give your Tensors symbolic dimensions (`Tensor[N, K]`) and your contractions explicit indices (`a_ik @ b_kj`).**
10. **Trust `RMM` (`RMM1`/`RMM2`), bound untrusted inputs with `with region`, and always verify with `stable check` and `stable test`.**

Happy hacking in Ridgun!
