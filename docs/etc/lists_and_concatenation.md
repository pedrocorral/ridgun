# Lists: what a list is, what `::` costs, and when it copies

Read this before you write or review code that walks a long list, and before you look for the cause of a list that is slow or large. Everything here was read from the runtime and the compiler on 2026-11-22 (ridgunc 1.0.63) and measured; the file and the function are named for each statement.

## 1. What a list is

A list is two things (`src/main/runtime/core/value.ll`, "Lists and tuples"):

- a **vector**: the items in a row, with a length, a capacity and its own count of holders (`rg_vec`, `rg_vlen`, `rg_vcap`, `rg_vrc`);
- a **List object**: a count of holders, the vector, and a **start index** into it (`rg_obj 2 vector start`; `rg_list_at` adds the start to every index).

Several List objects can hold the same vector with different start indexes.

## 2. What each operation does

| You write | The runtime does | Cost |
|---|---|---|
| `(x:rest)` in a pattern | `__rg_rt_list_tail` (`value.ll`): `rest` is a new List object on **the same vector**, start index + 1 | constant; nothing is copied |
| `[] :: b`, `a :: []` | `rg_list_concat` (`binop.ll`): the other side itself, whatever its holders (the empty list is the identity of `::`); a walk that puts the parts of each node in front of the rest of its work, `(kids n) :: rest`, costs nothing for a leaf. Up to 2026-12-19 an empty side with a `b` of other holders was a new vector: such a walk cost the square of its length (FINDINGS E475) | constant; nothing is copied |
| `acc :: [x]` | `rg_list_concat` (`binop.ll`): when `acc` and its vector have one holder and the vector has room after its end, `x` is written there | constant, amortised |
| `[x] :: acc` | `rg_list_concat`: when `acc` and its vector have one holder and there is room **before** its start index, `x` is written there (`rg_can_prepend`) | constant, amortised |
| `[x] :: rest` when `rest` has other holders and `x` is the item that sits just before `rest` in its vector (1 to 4 items) | `rg_is_put_back` (`binop.ll`, from 1.0.64): a new List object on **the same vector**, one step back | constant; nothing is copied |
| `a :: b`, any other case | a **new vector** with all the items of `a` and of `b`, with room for at least half as many again: the whole of the block it is given (`rg_grown_size`, `heap.ll`) | the length of `a` plus the length of `b` |

"One holder" is the whole rule. `rg_can_grow` and `rg_can_prepend` ask two counts: the List object (`rg_rc <= 1`) and the vector (`rg_vrc <= 1`). If either is higher, `::` copies.

## 3. When a list has more than one holder

- **The caller still has it.** A function that takes a list by its pattern, `f (x:rest) = ...`, and is called with a list the caller uses again: the caller's List object and `rest` hold one vector. Inside `f`, `[y] :: rest` copies all of `rest`.
- **A name used twice.** `g xs` and then `xs` again: the first use is a clone (one more holder).
- **A field of a record** read with its accessor while the record still holds it (see OPT-022 in `compiler.ridgun`).

A list is held once when the function owns it and uses it once: an accumulator passed along in tail calls (`loop rest (acc :: [x])`), or a value built and returned.

## 4. The trap: putting an item back

```ridgun
fn :: next line [Tok] => [Tok]
      next line (TokNewline:rest) =  [TokNewline] :: rest     -- gives the list back with its first item
      next line (_:rest)          =  next line rest
```

`[TokNewline] :: rest` looks free. It is free only when `rest` has one holder. Called in a loop over one long list that the caller keeps, it copies everything that is left, each time: the time grows with the square of the length, and so does the memory if the results are kept.

Measured (a list of 120 000 items, the put-back done 1 200 times): 3.9 s; the same function giving the list back as it came: 0.15 s. Kept in waiting calls (`x :: (loop rest)`): 1 496 MB.

This is what made `--strict` take 1.5 GB and 2.5 s more on a suite of libs up to 1.0.61: the header scan of the parser (`scan op header`, `parser.ridgun`) puts a token back at the end of each header and at each of its types, and the strict pass called it on the list of all the tokens of the program.

## 5. What the runtime and the compiler do about it

**The runtime (from 1.0.64), for every function.** `rg_list_concat` asks `rg_is_put_back` before it makes a new vector: when `a` has 1 to 4 items and each is equal (`rg_equal`) to the item of the vector of `b` that sits just before the start of `b`, the result is that vector with the start index moved back. This is the put-back, whoever does it: the function that took the item off, or another one that got the item and the rest as two arguments (the parser does this at every statement that starts with a name). Measured: 2 400 put-backs by another function on 245 000 items, 4.0 s before, 0.05 s now.

It is sound because the items before the start of a List are values the vector still holds (`__rg_rt_list_tail` leaves them; the pattern gets a new reference), and nothing writes to a vector that has more than one holder (`rg_can_grow` and `rg_can_prepend` ask for one). The list that comes back has the same items as a new one would.

It does not help when the item put in front is not the one that was there: that is a new list, and a copy.

**The compiler, for the clause that took the item off.**

`compiler.ridgun`, "A rebuilt cons pattern is the matched list" (FR-COMP-024), functions `share cons cases`, `cons node names`, `rebuild names`, `share cons expr`:

- When a clause takes a list apart with a pattern and builds the same list again, the rebuild **is** the matched list: no `::` runs. `f (a:b:rest) = ... [a, b] :: rest` and `... [b] :: rest`.
- Up to 1.0.62 this held only when every head of the pattern was a variable.
- From 1.0.63 a head may also be a value the pattern fixes: a constructor without arguments (`(TokNewline:rest)` with `[TokNewline] :: rest`), a constructor on variables (`((TokIdent s):rest)` with `[TokIdent s] :: rest`), a number.
- It does not hold when the body gives one of those names a new value before the rebuild, when the item put back is not the one the pattern took (`[TokEof] :: rest` after `(TokNewline:rest)`), or when the list is built in another function.

**The compiler, for a list that travels inside a pair or a constructor (from 1.0.69).**

A state `Acc count items` or `(count, items)` that a function takes apart in its parameters and builds again with a longer list is the usual way to carry a list. Up to 1.0.68 each step copied the list: the parameter kept the pair until the function returned, the pair kept the list, and the name `items` was a third hold. Three rules of `compiler.ridgun` leave one holder:

- **The parameter lets go.** `lower pat list binds`, `pat takes apart`: when a tuple or constructor pattern has given names to the parts, and the clause cannot fall to the next one (no guards, guards with `otherwise`, or the last clause), the parameter slot is emptied. The function must own the parameter.
- **A name gives its value at its last mention.** `move expr`, `move own`, `move stmts back`: a name bound once gives its value away at a mention that is an operand of `::`, a part of a constructor or of a tuple, or an argument a callee keeps, at any depth through those forms, when no mention of it follows in the order the code runs. With guards the branch that runs follows its condition: the conditions are over before it starts (OPT-023 in `docs/compiler/compiler.md`).
- **A function that gives a part away does not borrow the whole.** `borrow settle`, `borrow expr gives`: a parameter matched by a constructor or a tuple is borrowed (the caller keeps it) only when no clause puts one of its parts in a `::` or hands it to a function that owns it.

It does not help when the caller mentions the state again after the call (two holders, by the program's own text), or when the list is read through an accessor while the record lives (see section 3).

## 6. How to write a walk over a long list

1. **Do not take an item off to put it back.** Look at the first item with an alternative on the whole list and give the list back as it came:
   ```ridgun
   next line ts =  ts ->
     | TokNewline:_ => ts
     | _:rest => next line rest
   ```
2. **Carry the result along** (`loop rest (acc :: [x])`) instead of joining it after the call comes back (`[x] :: (loop rest)`): a call that waits keeps its list until every later call ends.
3. **Work on a short piece.** When a helper needs to put items back, cut the piece it reads (one line, one declaration) out as its own short list first. The strict pass does this (`strict hdr loop`, `typecheck.ridgun`).
4. **Give the list to the function when you can.** A list the caller does not use again is moved, has one holder, and `[x] :: rest` writes in place.

## 7. How to find one

A function that is slow or large on a long list, and fine on a short one:
1. Measure with two lengths. Twice the length and four times the time or the memory is a copy at each step.
2. Look for `[something] :: rest` (or `xs :: [something]`) where `rest` comes from the pattern of a parameter and the caller keeps its list.
3. Check with `tests/runtime/run-dependents.sh` how the build of a program on five libraries compares with and without the change.
