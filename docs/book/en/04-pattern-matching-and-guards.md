# Chapter 04: Goodbye `if/else`, Goodbye `while` (Pattern Matching, Guards, and TCO)

When you tell someone that Ridgun **has no `if`, no `else`, no `switch`, no `for`, and no `while` keyword**, they usually look at you as if you just said you're going to build a house without a hammer or nails:

> *"No `if` and no `while`? Then how on earth do I make a decision or loop over a million items?"*

It turns out that `if/else` and `while` are fairly blunt tools inherited from how hardware jumps (`GOTO`) worked in the 1950s. In Ridgun we replace them with three pieces that fit together like a glove:
1. ***Pattern Matching*** (when deciding based on the **shape or exact value** of data).
2. **Boolean guards `|`** (when deciding based on a **condition or range**).
3. **Tail recursion with TCO** (which the compiler turns into a blazing-fast native `loop` under the hood).

Let's see them in action.

---

## 4.1. *Pattern Matching*: When the Argument Already Gives You the Answer

We saw a preview of this in the previous chapter. Instead of taking a generic variable `x` and opening five `if (x == ...)` branches inside the function body, in Ridgun you put the cases right at the front door of the function:

```ridgun
http status Int => String
http status 200 =  "OK: Everything went smoothly"
http status 301 =  "Moved permanently"
http status 404 =  "Not found (did you check under the couch?)"
http status 500 =  "Server is on fire"
http status n   =  "Unknown status code: {n}"
```

Ridgun tests the rows **from top to bottom**:
- If `404` comes in, it jumps straight to the third row.
- If `418` comes in, none of the first four rows match, so it falls through to the last row (`n`), which catches any integer and names it `n` so you can format it.
- And what if in the last case you don't even care what number it was? Put an underscore `_` (*wildcard*) and forget about it: `http status _ = "Other status code"`.

---

## 4.2. Boolean Guards (`|`): Your Scalpel for Ranges, Conditional Bindings, and Decision Trees

*"Okay, pattern matching is great when I'm looking for `200` or `404`. But what if I want to check whether `score >= 5` or `age > 18 and age < 65`? I'm not going to write 47 rows for every number between 18 and 65!"*

Of course not! That is what **guards (`|`)** are for.

When the result depends on an inequality or a logical combination, right after the `=` of the function (or of any local variable) you open a ladder of vertical bars `|`:

```ridgun
grade Int   => String
grade score =
  | score < 0   => "Impossible score (negative points?)"
  | score < 5   => "Fail"
  | score < 7   => "Pass"
  | score < 9   => "Merit"
  | score <= 10 => "Distinction"
  | otherwise   => "Off the scale"
```

Look closely at how it works:
- The `=` sign on the header line (`grade score =`) aligns underneath `=>` just like in any other function.
- Below it, you read top to bottom just like a rate card: each `| condition => result` line is checked in order. The moment one evaluates to `True`, it returns that result and we're done.
- At the end you place **`| otherwise => ...`**, which means *"in any other case"*. Every guard block ends with it: a block without `otherwise` does not build, and the message names the function. So no path ever falls through without a value.
- `otherwise` is the only catch-all line: `| _ =>` does not build. And with `--strict`, a block whose only line is `| otherwise => e` does not build either: it always gives `e`, so write `e`.

### Clear Lowercase Boolean Logic (`and`, `or`, `xor`, `not`)
Have you ever noticed how many languages use `|` for bits, `||` for booleans, `!` for negation... so when you read a complex condition it looks like a cat walked across your keyboard (`if (!a && (b || c))`)?

In Ridgun, since `|` is already the sacred symbol for guards and algebraic data types, and `||` is the parallelism operator, **boolean operators are written as clear lowercase words**:

- **`and`**: both sides must hold, using short-circuit evaluation (`age >= 18 and has_license`: if the left side is `False`, the right side is not evaluated).
- **`or`**: at least one side holds, using short-circuit evaluation (`day == "saturday" or day == "sunday"`: if the left side is `True`, the right side is not evaluated).
- **`xor`**: one or the other holds, but not both at once.
- **`not`**: flips the boolean (`not (is empty text)`).
- **`<`, `>`, `<=`, `>=`**: compare both numbers (`Int`, `Float`) and **`String` values in lexicographical UTF-8 order** (`"alpha" < "beta"`).

Look how clean the classic leap-year check becomes:

```ridgun
is leap year Int => Bool
is leap year y   =
  | (y % 400) == 0                  => True
  | (y % 4) == 0 and (y % 100) != 0 => True
  | otherwise                       => False
```

Zero cryptic symbols. Someone who has never seen Ridgun can read it and understand it on the first try.

### Conditional Local Variables (`x =` + `|`)
Because every `=` in Ridgun follows the same universal rule, **you can also use `|` to assign a local variable** without having to extract a separate helper function:

```ridgun
ticket price Int  Bool            => Int
ticket price base is_large_family =
  discount =
    | is_large_family => 20
    | base > 100      => 10
    | otherwise       => 0
  base - (base * discount / 100)
```

### Nested Decision Trees: the Column Ends Each Level
*"What if inside a `| cond =>` or `| otherwise =>` branch I want to open another sub-tree of `|` guards 3 or 4 levels deep, and then return to an outer level?"*

You can nest `|` inside `|` as many levels deep as you want, and you never write a mark to end a level. The *column* of a line is the position of its first character that is not a space. The column says where each line belongs:
- A list of options (the `|` lines of one level) belongs to the line where its first `|` is.
- A line further right than that line is part of the current option: its result, a line of its block, or a nested list.
- A `|` line at the column of the list is the next option of that list.
- Any other line at that column, or further left, ends the list. A line further left can end several levels at once.

```ridgun
route request Int    Int  Bool   Bool     Int     Int     => Int
route request method role signed is_admin size_kb limited =
  | method == 0 =>
    | size_kb == 0 => 204
    | otherwise    => 200
  | method == 1 =>
    | not signed => 401
    | otherwise =>
      -- Level 2: signed POST request
      | limited > 0 =>
        -- Level 3: rate-limit check
        | is_admin =>
          -- Level 4: administrator override
          | size_kb > 10000 => 413
          | otherwise       => 202
        | otherwise => 429
      | size_kb > 1000 =>
        -- Level 3 again: the line above is at the column of Level 2, so it ended Levels 3 and 4
        | role >= 2 and is_admin => 201
        | otherwise              => 413
      | otherwise => 201
  | otherwise => 405
```

Notice how clean that is:
- The second option of the first level starts at the column of the first one, so it is the next option of the outer list: the nested list above it has ended.
- The last line, `| otherwise => 405`, starts further left than every nested list, so it ends them and is the last option of the outer list.

The same rule works for an option whose result is a block of several lines, and for a statement after the list:

```ridgun
shipping Int    Bool    => Int
shipping weight express =
  cost =
    | express =>
        base = weight * 3
        base + 10
    | otherwise => weight * 2
  cost + 1
```

- `| otherwise =>` starts at the column of `| express =>`, so it is the next option: the block above it has ended.
- `cost + 1` starts further left than the `|` lines, so it ends the list. It runs when `cost` has its value.
- When the result of an option is on the next line, that line must start further right than the line with `=>`. If it does not, the program does not build, and the message says why.
- Guards can also come after the statements of a block: a `|` line further right than the line that opens the block starts a list inside that block.

### Multi-Line Blocks Inside a Guard (`| cond =>` + indented block)
Just as you can open a multi-line indented block after the `=` of a normal function, **after the `=` of any `| cond =>` or `| otherwise =>` guard you can also add a newline and open a sequential block**:

```ridgun
adjust window Int Int   => Int
adjust window idx limit =
  | idx >= limit =>
      cap = limit - 1
      scaled = cap * 2
      scaled + 10
  | otherwise =>
      next = idx + 1
      next * 2
```

Each guard branch gets its own clean local scope, and its last line is the value returned by that branch.

---


### Choosing by Pattern Where You Are: `value ->` and Alternatives
A function's clauses choose by pattern. When you want to choose right where the value is, even inside `main`, let the value flow with `->` into *alternatives*: one `| pattern => result` per line. The same `=>` that ends a guard ends an alternative.

```ridgun
describe (Maybe Int) => Int
describe m =  m ->
  | Nothing   => -1
  | Some 10   => 0
  | Some n    => n
  | otherwise => 1

main =
  t = Tensor[(Maybe Int) * 2] with Nothing
  t_(1) = Some 7
  t_(1) ->
    | Nothing =>
        echo "slot 1 is empty"
    | Some n  =>
        echo "slot 1 holds" n
  echo ([Some 1, Nothing] map (| Nothing => 0 | Some n => n * 10))
```

- After `e ->`, each `|` line is a pattern, not a condition. `Some n` needs no parentheses, and `n` is bound in its result.
- The first alternative that matches gives the value. `| otherwise =>` matches anything, so it is the last alternative. If none matches, the program stops with the no-match error.
- An alternative whose pattern is a name, `| v => v`, or a tuple of names and `_`, with no condition, also matches anything, and it keeps the value in its name, which `otherwise` cannot.
- A result can be a block on the lines below. The alternatives end at the first line that does not start further right than their `|` lines: above, `echo ([Some 1, Nothing] …` ends the alternatives of `t_(1)`.
- Alternatives in parentheses, `(| … )`, are a function: a step of a pipeline, or the function you give to `map` or `filter`. They can use the names around them.

---

## 4.3. "No `while`? Won't the Stack Blow Up If I Scan a Large File?"

Let's address the elephant in the room.

If you come from Python, Java, or JavaScript, you were taught from day one that *"recursion looks pretty on a university whiteboard, but in the real world it blows the call stack (`StackOverflowError`) after 1,000 iterations; use a `while` loop"*.

That is true in languages that do **not** optimize tail calls. But in a systems functional language like Ridgun, **tail recursion IS a `while` loop dressed up as a pure function**.

### What Is the Difference Between Normal Recursion and Tail Recursion?
Look at these two functions that count down from `n` to `0` while summing the numbers:

```ridgun
-- Version A: NORMAL recursion (leaves pending work for the return trip)
sum slow Int => Int
sum slow 0   =  0
sum slow n   =  n + (sum slow (n - 1))

-- Version B: TAIL recursion (keeps a running total in `acc`)
sum fast loop Int Int => Int
sum fast loop 0   acc =  acc
sum fast loop n   acc =  sum fast loop (n - 1) (acc + n)
```

- In **Version A**, before it can compute `n + ...`, the function has to wait for `sum slow (n - 1)` to finish. That forces the CPU to push `n` onto the call stack at every step.
- In **Version B**, the call to `sum fast loop` **is the very last thing that happens on the line**. Nothing is left waiting after it. You pass the updated running total right into `acc + n`.

### `ridgunc`'s Magic Trick (TCO: *Tail-Call Optimization*)
When `ridgunc` compiles `sum fast loop`, it sees that the function calls itself in tail position and says:

> *"Why would I allocate a new stack frame when the current one is finished? I'll just overwrite `n` with `n - 1`, overwrite `acc` with `acc + n`, and jump back to the top with a native `loop { ... continue; }`."*

The result:
1. You can call `sum fast loop 100_000_000 0` (one hundred million iterations) and it will consume **exactly 0 extra bytes of stack**.
2. It runs at the exact same speed as a hand-written `while` loop in Rust or C, without you having to declare a single mutable variable in your Ridgun code.

---

## 4.4. The Master Pattern You Will Use in Every Ridgun Program

Whenever you would think in another language *"I'll write a `while` loop with an index `i` and an accumulator"*, in Ridgun you write a pair of functions like this (the clean public function and its tail-recursive `_loop` helper):

```ridgun
find char loop String Int Int Int    => Int
find char loop text   pos end target =
  | pos >= end                       => -1
  | (str char at text pos) == target => pos
  | otherwise                        => find char loop text (pos + 1) end target

find char String Int    => Int
find char text   target =  find char loop text 0 (str len text) target
```

Look at the three guards in `find char loop`:
1. Did I reach the end (`pos >= end`)? Return `-1` (end of loop).
2. Did I find the character at `pos`? Return `pos` (end of loop).
3. Not this one? Advance to the next index (`pos + 1`) with a tail call (which the compiler turns into `continue;`).

Clean, immune to clobbered-state bugs, and fast as lightning.

In **Chapter 05** we will get our hands on data collections: **lists, tuples, functions that accept an arbitrary number of arguments (`...`), and J/APL-style sequence masks**.
