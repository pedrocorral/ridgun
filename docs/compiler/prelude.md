# prelude.ridgun: function reference

The prelude every program has (`src/main/ridgun/prelude/prelude.ridgun`): the types and functions of lists, texts, maps and numbers written in Ridgun. `lib/front/meaning/prelude.ridgun` is the same text held in the compiler, written by `prelude/embed.sh`; `embed.sh --check` says when they differ.

## `prelude/prelude.ridgun` (650 lines)

| Function or type | Line | What it does |
|---|---|---|
| `list reverse` | 3 | A list in reverse order. |
| `reverse onto` | 6 | Puts the items of the first list in reverse order in front of the second list. |
| `list take` | 10 | The first items of a list, up to a count. |
| `list contains` | 16 | Whether a list has an item equal to the given one. |
| `str join` | 22 | The strings joined with a separator between them. |
| `join onto` | 26 | Appends each string to the accumulator, with the separator before it. |
| `prb mul` | 37 | Multiplies a big number by a small one and adds a carry; big numbers are lists of base 10^9 digits, lowest first. |
| `prb mul step` | 42 | Writes the lowest base 10^9 digit of a value and carries the rest into the multiplication of the remaining digits. |
| `prb from int` | 45 | The big number of a non-negative Int. |
| `prb cmp` | 51 | a compared with b: -1, 0 or 1. `last` is the answer of the limbs read so far. |
| `prb sub` | 61 | a - b, for a >= b. |
| `prb sub loop` | 64 | Subtracts one big number from another digit by digit with a borrow, where the first is not smaller than the second. |
| `prb sub step` | 69 | Writes one digit of the subtraction, borrowing from the next when it is negative. |
| `prb trim` | 75 | The limbs from the highest, without the zeros at the high end, back in order. |
| `prb pow2` | 79 | Two to the power of an Int, in an Int. Linear in the power. |
| `prb pow10` | 84 | Ten to the power of an Int, in an Int. Linear in the power. |
| `prb times pow2` | 89 | A big number times two to the power of an Int, multiplied in steps of at most 30 bits. |
| `prb times pow10` | 95 | A big number times ten to the power of an Int, multiplied in steps of at most nine digits. |
| `prb floor ratio` | 102 | floor (n * num / den) for den > 0 and any n. |
| `prb digits of` | 107 | The number of decimal digits of an Int added to an accumulator. |
| `prb bits of` | 112 | The number of binary digits of an Int added to an accumulator. |
| `prb dec len` | 118 | The decimal digits of a big number (0 for zero). |
| `prr bits of ratio` | 125 | The Real nearest to num / den * 10^0, for num > 0 (a tie goes to the even one): its 64 bits. |
| `prr scale up` | 129 | (num, den) with num / den multiplied by 2^(-est). |
| `prr scaled` | 134 | The scaled bits of a fraction given as numerator and denominator big numbers and a binary exponent. |
| `prr settle` | 138 | Until 1 <= num / den < 2; e is the power of two taken out. |
| `prr lost bits` | 146 | A number below 2^-1022 has fewer bits than 53. |
| `prr take bits` | 151 | Takes the bits of a fraction one at a time by comparing with the denominator, then rounds the mantissa. |
| `prr round` | 158 | Rounds a mantissa to nearest even from the remainder of the division and packs it with the exponent. |
| `prr pack` | 164 | The bits of a real from an exponent and a mantissa; subnormal numbers keep the mantissa alone. |
| `prr cap` | 169 | The bits of a real, limited to the bits of infinity. |
| `prr bits of decimal` | 175 | The bits of digits * 10^e10, for a big number of digits. |
| `prr est` | 182 | About log2 of digits * 10^e10. |
| `prr is digit` | 185 | Whether a byte is a decimal digit. |
| `prr read digits` | 189 | The digits of the text from `pos` as a big number; gives (number, how many digits, next place). |
| `prr add digit` | 194 | A big number times ten plus a digit. |
| `prr read int` | 197 | The whole number of the digits from a position, stopping at the first non-digit or at a bound that keeps it small. |
| `str to real` | 202 | The real number written in a string, ignoring white space around it. |
| `prr first mark` | 206 | The place of the first character that is not a space, and the place after the last one. |
| `prr last mark` | 211 | The end of a string without its trailing white space. |
| `prr parse` | 216 | The real number of a trimmed text: nan, inf, signed infinity and signed decimals; zero when the text is not a number. |
| `prr is number` | 231 | The whole text is a number: a sign or none, digits with a point or without (one digit at least), and an exponent or none (`e` or `E`, a sign or none, one digit at least). A text that is not gives 0.0, as `str to int` gives 0 (FR-COMP-027, FR-COMP-016): up to 1.0.82 a number followed by anything was read as the number (`12abc` gave 12.0). |
| `prr after sign` | 234 | The position after an optional plus or minus sign. |
| `prr after digits` | 239 | The position after the run of digits that starts at a position. |
| `prr number whole` | 244 | Whether the text from a position is a number, taking the digits first. |
| `prr number frac` | 248 | `pos`: after the digits before the point. The digits so far are `pos - start`. |
| `prr number exp` | 254 | `count`: the digits of the number before its exponent. |
| `prr number exp digits` | 261 | Whether the text from a position is only digits up to its end. |
| `prr parse unsigned` | 264 | The real number of a text without its sign, starting at a position. |
| `prr parse frac` | 267 | Reads an optional fractional part after the whole digits and goes on to the exponent. |
| `prr parse exp` | 272 | Reads an optional exponent after the digits and gives the real from the digits and the final power of ten. |
| `prr exp value` | 277 | The signed whole number of an exponent's digits. |
| `prr finish` | 283 | The real number of decimal digits and a power of ten: infinity when too large, zero when too small, otherwise the real from its bits. |
| `real to str` | 292 | The shortest decimal that reads back to the same Real. |
| `prt positive` | 299 | The text of a positive real, from its bits. |
| `prt of bits` | 302 | The text of the real with the given bits: infinity, a subnormal number or a normal one, with its mantissa and binary exponent. |
| `prt of parts` | 309 | The number is m * 2^e2. |
| `prt with est` | 312 | The text of a real from its bits using an estimate of the decimal exponent, by exact big number numerator and denominator. |
| `prt num` | 315 | The numerator, as a big number, of the real from its mantissa and binary and decimal exponents. |
| `prt den` | 318 | The denominator, as a big number, of the real from its binary and decimal exponents. |
| `prt settle` | 322 | Until 1 <= num / den < 10; d is the power of ten of the first digit. |
| `prt digits` | 329 | `count` digits of num / den, the first one first; a last item 1 when something is left. |
| `prt digit` | 334 | Takes the next decimal digit of a fraction by repeated subtraction of the denominator, then goes on to the next digit. |
| `prt first try` | 342 | A Real of full precision that has a decimal of 15 digits or fewer gets it back from its rounding to 15 digits, so the search starts there. A number below 2^-1022 has fewer bits, and its shortest decimal can have any number of digits: the search starts at 1. |
| `prt try` | 348 | The first number of digits whose rounding reads back to the same bits (17 always does). |
| `prt reads back` | 354 | Whether the digits, read as a real, give back the same bits. |
| `prt digits value` | 357 | The Int of a list of decimal digits, most significant first. |
| `prt rounded` | 363 | The first p digits rounded (a tie to the even digit) with what follows them; gives the digits and 1 when the rounding made one more digit at the front (9.99 to 10.0). |
| `prt round at` | 366 | The kept digits rounded up by one at the last place when the rest says so, with a carry of one if the digits overflow. |
| `prt goes up` | 371 | Whether the rest of the digits means rounding up: above half, or exactly half with a nonzero tail or an odd last kept digit. |
| `prt any nonzero` | 379 | Whether a list of digits has a digit that is not zero. |
| `prt carry` | 385 | One more on the last digit (the digits come last first). |
| `prt show` | 390 | The text of the digits with their rounding carry added to the decimal exponent. |
| `prt strip` | 394 | The digits without the zeros at their end (at least one digit), first one first. |
| `prt layout` | 398 | Writes the digits as a plain number for small exponents, as a decimal fraction for slightly negative ones, and in scientific form otherwise. |
| `prt plain` | 405 | `whole` digits before the point. |
| `prt join` | 413 | The digits written as text and appended to an accumulator. |
| `prt zeros` | 417 | A text of the given number of zeros added to an accumulator. |
| `prt science` | 422 | The digits in scientific form: the first digit, a point, the rest and the exponent. |
| type `PraAgent` | 436 | The protocol of agents is Ridgun of this library over the entries of channels; the rows of agents are carried by these functions (`ByLibrary`, common/builtins). An agent: its step, which gives the new state and the reply; its mailbox; a channel of one place for its count, taken and put back whole, so each change of the count, and of the mailbox beside it, is one step under the lock of that channel; its state, in a channel of one place of its own, which a step takes and gives back, so the state has one holder while the step runs and grows in place; its replies; whether it answers a send (a sink does not); its mailbox code (N > 0: `mailbox N drop`, 0 - N: `mailbox N block`, 0: no bound); whether its step may wait (stage 6); the state it was made with, which a stop puts in the place of the state it lets go. |
| type `PraCount` | 441 | The count of an agent: the messages that wait, whether a drain runs, the thread of the step in work (0 - 1 when none), whether the agent is alive, how many messages it dropped, and the channels of those that wait for it to be quiet. |
| type `PraItem` | 444 | A message in a mailbox: sent, or asked with the channel its reply goes to. |
| `pra made` | 448 | An agent of its step, the state it starts with, whether it answers, its mailbox code and whether its step may wait (1). |
| `pra of step` | 456 | An agent of a step of no state: each message gives its reply. |
| `pra of state` | 459 | An agent of a step and the state it starts with. |
| `pra sink of step` | 463 | A sink: what its options give, the mailbox code and the drain, the drain read by nothing. |
| `pra sink of state` | 466 | A sink of a step and the state it starts with. |
| `pra send` | 469 | A message given to an agent; it returns at once. |
| `pra ask to` | 473 | The reply to a message, once the steps of the messages before and its own have run. |
| `pra ask` | 479 | `pra ask to` with the agent first. |
| `pra given` | 484 | A message given to an agent: counted as dropped when the agent is stopped or its `mailbox N drop` is full; else into the mailbox, and a drain starts when none runs. |
| `pra taken` | 487 | A message given, with the count taken: dropped, queued or started. |
| `pra full` | 493 | Whether the `mailbox N drop` of the agent is full. |
| `pra queued` | 496 | The message into the mailbox while a drain runs: one more waits. |
| `pra started` | 501 | The message into the mailbox and a drain started, as `pra run` says. |
| `pra run` | 510 | Where a drain runs (06): a step that may not wait runs here when the sender waits for its reply anyway (`ask`); any other drain is offered to another thread, so a send returns at once, to an agent and to a sink (FR-COMP-009 points 6 and 7). |
| `pra drain` | 519 | The drain: with the count taken, the oldest message and the state come out of their channels and the count goes back, so a stop meanwhile finds the mailbox as the count says and the state taken; the step runs on the state, of one holder, the new state goes back into its channel and the reply to who asked; until no message waits. |
| `pra next` | 522 | The drain ends when no message waits; else it takes the oldest. |
| `pra one` | 527 | The state taken out of its channel while the count is held: no step runs, so it is there. |
| `pra stepping` | 530 | The count back with one message less and this thread in it, the step run on the state taken, the state and the reply written, and the drain goes on. |
| `pra stepped` | 537 | The new state written into the count, then the reply given. |
| `pra restated` | 543 | The new state back into its channel; a stopped agent lets it go. |
| `pra kept state` | 548 | The new state into its channel while the agent is alive; else let go. |
| `pra replied` | 554 | The reply goes to who asked; the reply to a send goes to the replies of an agent that answers. |
| `pra message` | 560 | The message of an item. |
| `pra asked` | 564 | Whether an item waits for its reply. |
| `pra quiet` | 569 | No message waits: the drain ends, and those that wait for the agent to be quiet go on. |
| `pra settle` | 583 | Every message sent to the agent has been handled: none waits and no drain runs. A step of the agent that settles it (its drain is on this thread) waits for nothing: what is left is the drain of its own, which takes it after. |
| `pra settled` | 586 | The count put back when no drain runs or the drain is on this thread; else the thread waits for the drain to end. |
| `pra awaited` | 591 | A channel added to those that wait for the agent to be quiet, and a wait on it. |
| `pra state` | 597 | The state once every message sent has been handled. |
| `pra copied` | 602 | The state put back into its channel, and given. |
| `pra alive` | 607 | Whether the agent takes messages. |
| `pra dropped` | 610 | How many messages the agent dropped. |
| `pra counted` | 614 | The count of an agent as it is now. |
| `pra put back` | 617 | The count put back, and given. |
| `pra receive` | 622 | The first reply of the agent, waiting for one. |
| `pra try receive` | 625 | The first reply of the agent, `Nothing` when none is there. |
| `pra stop` | 630 | A stop: the agent takes no message more, and its state and the messages that wait are let go at once (FR-COMP-009 point 4). |
| `pra stopped` | 633 | The messages that wait and the state let go, and the agent stopped. |
| `pra unstated` | 641 | The state let go, or none when a step holds it, and the first state in its place. |
| `pra emptied` | 644 | n messages taken out of the mailbox of the agent and let go. |
| `pra less` | 649 | One message let go: one less. |

The agents (06, FR-COMP-009) are Ridgun of this file, written over the entries of channels, `offer` and `thread here`; the rows of agents call these functions (`ByLibrary`, `common/builtins`), chosen by the number of operands and the type of the first. The count of an agent lives in a channel of one place: taking it from the channel is the lock, so a change of the count and of the mailbox beside it is one step. A drain runs here when the sender waits for the reply anyway (`ask`) and the step may not wait; any other drain is offered to another thread, so `send` returns at once, to an agent and to a sink (FR-COMP-009 points 6 and 7). The state lies in a channel of one place of its own: a step takes it out, so it has one holder and grows in place, and gives the new state back (FR-COMP-047 points 2 and 13). A stop lets the state go at once (point 4) and puts the state the agent was made with in its place (A168). Not chosen: the state in the count, beside the step, which gave it two holders during each step and copied a growing state at each message. Not chosen: a lock entry of the runtime beside the channels, a second protocol for one fact the channel already says (law 7); a drain on a thread of its own for each agent, a thread held by an agent with no message.

When you change a function, change its row.
