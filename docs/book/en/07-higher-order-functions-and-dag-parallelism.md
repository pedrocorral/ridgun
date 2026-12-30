# Chapter 07: Higher-Order Functions and Sweat-Free Parallelism (No `Mutex`, No `Deadlocks`)

In almost every programming language there is a dramatic moment in the life of a project—the day someone says in a meeting:

> *"This is running slow. We need to parallelize it with threads."*

Silence falls over the room. Everyone knows what comes next: weeks chasing phantom *race conditions* that only happen on Tuesdays during a full moon, *deadlocks*, and irreproducible bugs.

In Ridgun, when someone says *"we need to parallelize this"*, you simply prefix your list operations with `||` (**`||map`** and **`||filter`**) or drop your calculations into a parallel `||` block with `->` arrows and go grab a coffee.

Why? Because **when your functions are pure and your data is immutable by default, two CPU cores working side by side can never step on each other's toes**.

Let's walk through it step by step.

---

## 7.1. Functions That Take Functions: `map`, `||map`, `filter`, `||filter`, and `fold`

In Ridgun a function is just another value. You can pass it as an argument the exact same way you pass the number `7`.

The language comes out of the box with collection combinators so you can transform lists without writing a single manual recursion, both in sequential mode (`map`, `filter`, `fold`) and in multicore parallel mode using the `||` prefix (**`||map`**, **`||filter`**):

### 1. `map` (sequential) and `||map` (multicore parallel)
Suppose you have a function `expensive Int => Int` and a list of numbers:

```ridgun
expensive Int => Int
expensive x   =  (x * x) + (x * 3)

main => ()
main =
  data = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Strict left-to-right sequential:
  r1 = data map expensive
  -- Multicore parallel with the `||` prefix:
  r2 = data ||map expensive
  echo r1
  echo r2
```

- With **`map`**, Ridgun applies the function element by element from left to right on the current thread (ideal for small lists or functions with ordered I/O side effects).
- With **`||map`**, the Ridgun runtime distributes the elements of `data` across your processor's worker threads and reassembles the final list **in the exact same order**, guaranteeing that `xs ||map f == xs map f`.

### 2. `filter` (sequential) and `||filter` (parallel): Keeping only elements that match a condition
You pass a function that returns `Bool` (a *predicate*) and a list:

```ridgun
is positive Int => Bool
is positive n   =  n > 0

main => ()
main =
  clean = [-5, 10, 0, -2, 42] filter is positive
  clean_par = [-5, 10, 0, -2, 42] ||filter is positive
  echo clean      -- Prints [10, 42]
  echo clean_par  -- Prints [10, 42]
```

### 3. `fold`: Reducing an entire list down to a single result
You pass a two-argument combining function `(Accumulator Element => Accumulator)`, the initial value, and the list:

```ridgun
multiply acc Int Int => Int
multiply acc acc x   =  acc * x

main => ()
main =
  echo ([2, 3, 4, 5] fold (multiply acc) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### How Do I Write My Own Function That Accepts Another Function?
Very easily: in the type signature, wrap the guest function's signature in parentheses `(Input => Output)`:

```ridgun
run twice (A => A) A => A
run twice f        x =  f (f x)
```

### 4. Idiomatic Left-to-Right Pipelines (`->`) — The 100% Ridgun Way!
When you chain several transformations (`map`, `filter`, `fold`, or your own functions and `op ::` operators), nesting parentheses from right to left (`compact l (filter (map xs f) g)`) forces you to read inside-out.

In Ridgun, the **recommended idiomatic style (`2b`)** reads from left to right using the pipeline operator **`->`**, where **whatever comes from the left always enters as the first argument** of the next function or `op ::`:

```ridgun
-- Recommended idiomatic Ridgun style (2b):
xs map (x => x * 2) -> filter (x => x > 10) -> fold (acc x => acc + x) 0 -> total

-- And if a function returns a tuple, filter it with a mask and unpack it into the next stage:
parse packet "v0.9.9" -> (+ _ _ +) -> combine code -> summary
```

Plus, any expression with side effects (invoking a system call) can stand on its own line without `echo` or dummy `_ =` variables—or end with `-> ()` when you want to discard its return value explicitly.

But a line whose value nothing uses must *do* something. `report 3` alone on a line, where `report` only builds a text, would compute it and throw it away: that line does not build, even with `-> ()`, and the message tells you to use the value (`echo (report 3)`, a name) or delete the line. You never mark anything: the compiler itself knows which functions act (print, read or write outside the program, write a `mut` field or a tensor in place, call a function they were given, or use one that does), as it knows which types hold a `mut` field.

### 5. Lexical Closures and Anonymous Functions (`(x => expr)`, `(acc x => expr)`)
When you want to pass a short function on the fly or capture local variables from the enclosing scope (such as an offset, a prefix, or an active session) without declaring a separate top-level helper, use a parenthesized **lexical closure** with **`=>`**:

```ridgun
fn :: process with session => [Int]
      process with session =
        offset   = 10
        bonus    = 3
        added    = [1, 2, 3] map (x => x + offset)
        filtered = [1, 2, 3, 4] filter (x => x >= bonus)
        total    = [1, 2, 3] fold (acc x => acc + x + bonus) 0
        pairs    = [(1, 2), (3, 4)] map ((a b) => a + b + offset)
        added :: filtered :: [total] :: pairs
```

Five rules keep lambdas clean and unambiguous:
- **Mandatory parentheses**: every lambda is enclosed in parentheses `(... => ...)`.
- **Zero-parameter lambdas (`(=> expr)`)**: just as `fn :: main => ()` forbids `()` before `=>`, a zero-parameter lambda is written `(=> expr)` (and its type is `(=> Type)`), never `(() => expr)`.
- **Multiple parameters vs. tuple (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)` takes two separate parameters, whereas `((a b) => ...)` takes a single tuple and destructures it.
- **Multi-line bodies**: placing a newline after `=>` lets you write an indented multi-step block before the closing `)`:
  ```ridgun
  doubled = [1, 2, 3] map (x =>
    step = x * 2
    step + offset
  )
  ```
- **Uppercase vs. lowercase**: `(Conn => Conn)` is a function type (uppercase initial) and `(conn => conn)` is a lambda value (lowercase initial).

Captured bindings (`offset`, `bonus`) are automatically lifted with deterministic `RMM1`/`RMM2` reference management—zero memory leaks and zero garbage-collector pauses.

---

## 7.2. The Crown Jewel: `||` Blocks with `->` as Parallel Graphs (DAGs)

This is where Ridgun changes how you think.

In an ordinary imperative language, when you write three lines in a row:
1. First line 1 runs.
2. Then line 2 runs (even if it has nothing to do with line 1).
3. Then line 3 runs.

That forces your computer to work wearing blinders. In Ridgun, when you use parallel bars **`||`** with arrows **`->`** (without needing any extra keyword like `where`), you are not issuing sequential commands: you are drawing a **Directed Acyclic Graph (DAG)** that declares which computation feeds which variable:

```ridgun
fib Int => Int
fib 0   =  0
fib 1   =  1
fib n   =  (fib (n - 1)) + (fib (n - 2))

fact Int => Int
fact 0   =  1
fact n   =  n * (fact (n - 1))

super calc => Int
super calc =  left_branch + right_branch
  || fib 10 -> left_branch
  || fact 6 -> right_branch
```

Read it out loud:
- *"I want to compute `left_branch + right_branch`, while in parallel (`||`) `fib 10` flows into `left_branch` (`->`) and `fact 6` flows into `right_branch` (`->`)."*

### What `ridgunc` Does Behind the Scenes with Your `||` Lines:
1. It inspects the `->` arrows and builds the dependency graph (DAG).
2. **It catches cycles statically**: if by mistake you write `|| a + 1 -> b` and `|| b + 1 -> a`, the compiler stops you on the spot with *"Hold on! There is a circular dependency"* and refuses to compile an infinite hang.
3. It sees that `fib 10` and `fact 6` do not depend on each other, so they get the green light to run in parallel before being added in `left_branch + right_branch`.

You can even build a multi-stage pipeline inside the same `||` block—either attached to the bottom of an expression or right after `=`—and the compiler will figure out all by itself which stages can run simultaneously and which ones must wait:

```ridgun
quarterly balance Int  => Int
quarterly balance base =
  || base * 100                -> gross_sales
  || base * 40                 -> fixed_costs
  || gross_sales - fixed_costs -> gross_profit
  gross_profit * 80 / 100
```

Notice the line after the last `||` line: it starts at the column of the `||` lines, so it ends the parallel block and runs after it. Here `gross_sales` and `fixed_costs` start in parallel; once both finish, `gross_profit` is computed, and finally `gross_profit * 80 / 100` is returned. All without a single `async`, `Future`, `Promise`, or `Mutex`.

### What a `||` line cannot read (and why this rule exists)

A `||` line has no fixed moment: the compiler computes it when it chooses, between the start of its code and its first use. So it cannot read anything its own code changes, before or after using it: a tensor you write, a `mut` variable. If it does, the compiler refuses it and asks you to write it as a plain line, in its order:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> now          -- a plain line: its code changes what it reads
```

This rule is not needed for the program to make sense: the compiler could give the line the value of what it reads at its first use. It exists only to protect you from your own traps. Without it, to know which value a line sees you would have to follow the flow of the program and check whether its first use comes before or after each write. That is the problem of lazy evaluation in Haskell, and Ridgun prefers that you read your code from top to bottom without surprises.

The outside world is another matter: the clock, a file or the network change without your program doing anything. A `||` line that reads it, or acts on it, does so at the moment the program needs its value, its first use, and so it sees the world as it is then. If another part of the same code also touches the outside world and one of the two changes it, the line is written as a plain line.

When the program needs several `||` lines at the same point, they start at the same time. In `a + b` both operands are needed: their order tells you which is which, not which goes first. So two requests of 200 ms take 200 ms together, not 400. Only a line that needs the value of another one waits for it. If the order matters to you, write plain lines, one below the other.

---

## 7.3. The Nameless `||` Shortcut: Parallel Pipelines That Return a Tuple

What if you just want to launch two or three calculations in parallel and collect them together into a tuple without even inventing variable names with `->`?

Use `||` directly:

```ridgun
parallel pair Int => (Int, Int)
parallel pair n   =
  || fib n
  || fact n
```

Direct, visual, and it returns the tuple `(fib n, fact n)`.

---

## 7.4. When You Want Manual Steering: the Native Agent Model (`agent`, `send ... to`, `receive from`)

Automatic parallelism via `||` blocks and `||map` covers 90% of real-world cases. But when you are building a persistent server, isolated user sessions, a job queue, or a producer-consumer pipeline, you want **concurrent agents with isolated memory and statically typed message passing**.

In Ridgun there is no need for a special `actor ::` declaration keyword: **any normal function (`fn ::` or `op ::`) becomes a concurrent agent in a single line with `agent`**:

### 1. Stateless and stateful agents (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (my function)`: wraps a function `M => R` into a stateless agent of type `Agent M R`.
- `ag = agent (stateful function) initial_state`: wraps a function `S M => S` (or `S M => S R`) into an agent with isolated state that remembers its state across messages without a single `Mutex`.
- `r = send msg to ag` (or with multiple arguments: `r = send a b to ag`): sends a typed message to the agent's inbox. The `send` gives a value: the place (`r`, of type `Reply R`) where the reply to that message, and to no other, will be. If nobody uses that value, the reply is freed when the step ends.
- `res = receive from r` (or non-blocking `try receive from r`): gives the reply in that place. The reply stays there: taking it twice gives the same value twice.
- `res = ask msg to ag`: sends and waits for the reply, the same as `receive from (send msg to ag)`.
- `stop ag`: terminates the agent and deterministically frees its state via `RMM1`/`RMM2`.

```ridgun
fn :: add visit Int Int => Int
      add visit acc n   =  acc + n

fn :: process batch Int Int => Int
      process batch id  t   =  (id * 100) + t

fn :: main => ()
      main =
        counter = agent (add visit) 10
        r1 = send 5 to counter
        r2 = send 7 to counter
        v1 = receive from r1
        v2 = receive from r2
        stop counter

        worker = agent (process batch)
        r3 = send 3 25 to worker
        batch = receive from r3
        stop worker
        echo "Visits:" v1 "->" v2 "| Batch:" batch
```

### 2. Smart compile-time strategy selection (*Green Threads* vs. Real OS Kernel Threads)
A common question is: *"Do `||`, `||map`, and `agent` always spawn OS threads, or do they run as lightweight green tasks?"*

In Ridgun, **the compiler makes that decision for you by statically analyzing each function**:
- **Lightweight functions (`TierTrivial` / `StratInlineSequential`)**: If the function passed to `||`, `||map`, `||filter`, or `agent` has shallow depth (arithmetic, string formatting, fast HTTP session state transitions), warming up OS threads would cost more than the computation itself. The compiler executes it as an ultra-lightweight *green-thread* step with zero `SYS_clone` overhead.
- **Heavy or deeply recursive computations (`TierDynamicRecursive` / `TierHeavyCPU`)**: If the function has deep recursion (like `fib` or `fact`) or tensor algebra (`einsum`, `hadamard`, `@`), the compiler automatically emits multicore dispatch across **real OS kernel threads (`SYS_clone`)**, processing `||` branches or queued `agent` messages in true hardware parallelism across your CPU cores.

### 3. Waiting for a reply no longer than a time (`receive from timeout`)
`receive from timeout r n` waits for the reply in the place `r` for `n` milliseconds at most. Its value is a `Result T ReplyErr`: `Ok value`, at once when the reply is already there; `Err Stopped`, as soon as the agent is stopped before it begins that message, because the reply will never come; or `Err Timeout` when the time passes first. (`receive from` and `ask` have no error to give: there the program stops and says the line.) The thread that waits sleeps, and the place keeps its message: you can take the reply later. `ReplyErr` is a union of declared types (`type ReplyErr = Timeout | Stopped`), so a `Result T ReplyErr` also goes where a `Result T AppErr` is expected, with `type AppErr = ReplyErr | FileErr`.

```ridgun
fn :: slow twice Int => Int
      slow twice n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (slow twice)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

Ridgun has no channels: a value is handed on with `send v to ag`, where `ag` is a sink agent or an agent whose step does the work. A sender that must wait uses `ask`, or a sink with `mailbox N block`.

### 4. Fire-and-forget sink agents (`agent sink`), and the one agent of a program (`idem ::`)
When you need asynchronous audit logs, metrics, tracing, or cross-cutting rate limiting without threading an extra handle through every function signature or accumulating unread replies in an output queue, Ridgun provides **sink agents (`agent sink`)** and **`idem ::` functions**, whose body runs once:
- `rec = agent sink (step fn) [init_state], mailbox N drop|block, drain 2_s`: processes messages in FIFO order (`S M => S` or `M => ()`), releases old states via `RMM1`/`RMM2`, and has **no output queue** (`receive from`, `try receive from`, and `ask` on a `SinkAgent` are compile-time errors).
- `idem :: audit log => SinkAgent Int [Int]` with the body `agent sink (step fn) [], mailbox 10_000 drop`: an `idem ::` function runs its body once for each different arguments, so one without arguments gives the same agent to every caller. The agent is made at the first call and its messages are handled when `main` ends. With arguments, `idem ::` keeps the result of each call: `idem :: binomial Int Int => Int` computes each pair once.
- `agent dropped ag`, `agent flush ag`, and `agent state ag`: let you inspect backpressure drops, flush pending messages and inspect state snapshots. A test that wants a spy agent gives it to the function it tests.
- An `Agent`, a `SinkAgent` and the place of a reply are values: several workers can hold the same one.

And now, fasten your seatbelt for **Chapter 08**, the grand finale: **tensors with compile-time verified dimensions, deterministic memory regions, and UNIX/POSIX systems programming**.
