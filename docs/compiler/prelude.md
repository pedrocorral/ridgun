# prelude.ridgun: function reference

The prelude every program has (`src/main/ridgun/prelude/prelude.ridgun`): the types and functions of lists, texts, maps and numbers written in Ridgun. `lib/front/meaning/prelude.ridgun` is the same text held in the compiler, written by `prelude/embed.sh`; `embed.sh --check` says when they differ.

## `prelude/prelude.ridgun` (831 lines)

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
| `prr is number` | 231 | The whole text is a number: a sign or none, digits with a point or without (one digit at least), and an exponent or none (`e` or `E`, a sign or none, one digit at least). A text that is not gives 0.0, as `str to int` gives 0 (FR-COMP-027, FR-COMP-016): a number followed by anything else (`12abc`) is no number. |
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
| `prl map` | 439 | `map` and `seq map` of a list (16 R7): a block made for the list, each place written with the function of its element, the block given as the list. Why in the library and not an entry: an entry calls the function through its value at every element; the specialiser copies this code for the function it is given, which the copy then calls directly. |
| `prl placed` | 445 | Writes place `i` and the places after it of the block. |
| `prl filter` | 452 | `filter` and `seq filter` of a list: the elements for which the function gives `True`, in their order. |
| `prl chosen` | 455 | The elements kept from place `i` on, appended to `acc`, a list held once that grows at its end in place. |
| `prl fold` | 461 | `fold` of a list: the function on the value so far, from `start`, and each element in order. |
| `prl folded` | 464 | The value so far, given on from place `i`. |
| `pieces` | 476 | The pieces `lo` to `hi` of a range, each done once by `piece`: before each, a thread with two or more left and nothing on offer offers the upper half and keeps the lower (16 R15). |
| `halves` | 484 | The upper half offered, the lower done here, then the upper finished: taken back and run here when no thread took it, else waited for while this thread runs other work on offer. |
| `pages ready` | 493 | The pages of memory a block that pieces will write lies in, each opened by one piece before them: `pages spanned` says how many the block lies in past the page of its header, which its maker wrote, whether the system gave them now or they were used before (none for a block within one page), `page opened` writes the first byte of one. |
| `prp map` | 497 | `||map` and `par map` of a list: each element a piece, its result written in its own place of one block. |
| `prp filter` | 505 | `||filter` and `par filter` of a list: whether each element is kept is a piece; the elements kept, in their order. |
| `prp kept` | 512 | The elements of `xs` whose place in `ks` is `True`, in their order, appended at the end of `acc` (a list held once grows in place; no reverse at the end). |
| `prp ran` | 520 | A function of no parameter applied. |
| `prp lines` | 523 | The `||` lines of one group: each line a piece, their results in the order of the lines (06). |
| type `PraAgent` | 614 | An agent: its step, mailbox, count, state, mailbox code, whether its step may wait, and for `mailbox N block` the queue of its free places. It holds no reply: a reply lies in the place of its message. |
| type `PraCount` | 620 | The count of an agent: the messages that wait, whether a drain runs, the thread of the step in work (0 - 1 when none), whether the agent is alive, how many messages it dropped, and those that wait for it to be quiet. |
| type `PraItem` | 624 | A message in a mailbox: sent, whose reply nobody takes; or asked, with the place of its reply and whether the sender waits for it at once. |
| `pra made` | 647 | An agent of its step, the state it starts with, its mailbox code and whether its step may wait (1). |
| `pra room of` | 656 | The free places of `mailbox N block`, N at the start; no queue for another mailbox. |
| `pra filled` | 661 | A queue with n places in it. |
| `pra token` | 666 | One place put in a queue, and the queue. |
| `pra of step` | 671 | An agent of a step of no state: each message gives its reply. |
| `pra of state` | 674 | An agent of a step and the state it starts with. |
| `pra sink of step` | 678 | A sink: what its options give, the mailbox code and the drain, the drain read by nothing. |
| `pra sink of state` | 681 | A sink of a step and the state it starts with. |
| `pra send` | 685 | A message whose reply nobody takes: it has no place, and its reply is let go when the step ends. It returns at once, or once a place is free for `mailbox N block`. |
| `pra sent` | 690 | A message sent, with the place of its reply and of no other: who holds the place takes the reply there; when nobody holds it any more, the reply is let go with it. |
| `pra posted` | 693 | A message given to the agent with the place its reply goes to, and that place. |
| `pra ask to` | 701 | The reply to a message, waited for in its place at once: the step runs on this thread when it may not wait (`pra run`). A message whose step will never begin closes the place, and the program stops with the place of the `ask` in the source, `at`. |
| `pra ask` | 704 | `pra ask to` with the agent first. |
| `pra given` | 715 | A message given to an agent: a free place first for `mailbox N block`, then dropped, queued or started. |
| `pra placed` | 718 | A place taken for `mailbox N block`, or none to take. |
| `pra roomed` | 724 | No free place: the sender waits for one; the step of the agent itself would wait for its own drain, and the program stops. |
| `pra waited` | 730 | A place given after a wait: the message goes on. |
| `pra taken` | 733 | A message given, with the count taken: refused (stopped, or `mailbox N drop` full), queued or started. |
| `pra full` | 739 | Whether the `mailbox N drop` of the agent is full. |
| `pra refused` | 745 | A message dropped, by an agent that was stopped or a sink whose `mailbox N drop` is full: counted, its free place given back, and the place of its reply closed. A sink gives no replies, so a place is closed by a stop and by nothing else (FR-COMP-009 point 2). |
| `pra unasked` | 725 | The place of the reply to a dropped message closed. |
| `pra unroomed` | 758 | A place of `mailbox N block` given back. |
| `pra freed` | 761 | One place put back into the queue of free places, if there is one. |
| `pra queued` | 765 | The message into the mailbox while a drain runs: one more waits. |
| `pra started` | 770 | The message into the mailbox and a drain started, as `pra run` says. |
| `pra run` | 780 | Where a drain runs (06): on the asker when it waits for the reply anyway and the step may not wait, for one message; else started on another thread (`start`), whatever else runs. |
| `pra drain` | 789 | A free drain: messages until none waits. |
| `pra next` | 792 | The drain ends when no message waits; else it takes the oldest. |
| `pra one` | 797 | The oldest message out: its place given back, then the state taken out of its queue. |
| `pra stepping` | 802 | The count back with one message less and this thread in it, the step run on the state taken, the state and the reply written. |
| `pra went on` | 811 | After a message: a free drain takes the next; the drain of an asker hands the rest on. |
| `pra handed` | 816 | The drain of an asker ends: quiet when none waits, else a drain started for the rest. |
| `pra begun` | 821 | The count back with no thread in work, and a free drain started on another thread. |
| `pra stepped` | 826 | The reply copied when its message has a place, then `pra answered`. |
| `pra answered` | 833 | The new state back, then the reply given. The state and the mail move through the queues of the agent with no copy; the reply leaves it and was copied before the state went back, so the next step, on any thread, writes into no part the reply holds (ADR-0041 decision 5). |
| `pra reply copied` | 838 | The reply copied in its mutable parts (`pra crossed`) when its message has a place; a reply nobody takes is not copied. |
| `pra restated` | 843 | The new state back into its queue; a stopped agent lets it go. |
| `pra kept state` | 848 | The new state into its queue while the agent is alive; else let go. |
| `pra replied` | 854 | The reply goes to the place of its message, and to nothing else. |
| `pra message` | 858 | The message of an item. |
| `pra waited at once` | 862 | Whether the sender of an item waits for its reply at once. |
| `pra quiet` | 867 | No message waits: the drain ends, and those that wait for the agent to be quiet go on. |
| `pra woken` | 872 | The queue of each of those that wait for the agent to be quiet given a value. |
| `pra settle` | 881 | Every message sent to the agent has been handled: none waits and no drain runs. A step of the agent that settles it waits for nothing. |
| `pra settled` | 884 | The count put back when no drain runs or the drain is on this thread; else the thread waits for the drain to end. |
| `pra awaited` | 889 | A queue added to those that wait for the agent to be quiet, and a wait on it. |
| `pra in step` | 895 | Whether the step of the agent is in work on this thread. |
| `pra state` | 901 | The state once every message sent has been handled; read in its own step, the program stops. |
| `pra quiet state` | 906 | The agent settled, then its state copied out. |
| `pra copied` | 914 | The state given to the caller of `agent state`: a copy in its mutable parts, made before the state goes back (ADR-0041 decision 5). |
| `pra outward` | 917 | The state put back into its queue, and the copy given. |
| `pra alive` | 922 | Whether the agent takes messages. |
| `pra dropped` | 925 | How many messages the agent dropped. |
| `pra counted` | 929 | The count of an agent as it is now. |
| `pra put back` | 932 | The count put back, and given. |
| `pra stop` | 940 | A stop: the agent takes no message more, its queues are closed, and its state and the messages that wait are let go at once (FR-COMP-009 point 4); the place of the reply to each of them is closed; a sender that waits for a place of `mailbox N block` gets one and finds the agent stopped. |
| `pra stopped` | 943 | The messages that wait let go, who waits for the reply to one of them told so, the state let go, and the agent stopped. |
| `pra unstated` | 951 | The state let go, or none when a step holds it; the queue of the state closed. |
| `pra emptied` | 954 | n messages taken out of the mailbox of the agent and let go. |
| `pra less` | 959 | One message let go: its free place given back, the place of its reply closed, one less. |

The parallel pieces (16 R15) are Ridgun of this file too, written over the entries of a range on offer: `told`, `free word`, `may wait`, `range offered`, `asked word`, `part taken`, `part first`, `part end`, `rest given back` and `range ended`. A thread goes through the places in one function (`places`), told before each whether somebody would take some: first of the whole range, and what it does when told is to offer the places left (`shared`); then of each part it takes from that range (`parts`), and what it does when told is to give back those left of the part. What they write is opened first, page by page (`pages ready`: the system clears a page once for each thread that comes to it new, FINDINGS E827); `||` lines, `||map`, `||filter` and the map of a tensor on threads call them. The agents (06, FR-COMP-009) are Ridgun of this file, written over the queue of an agent (`PraQueue`: `pra queue made`, `pra queue put`, `pra queue taken`, `pra queue tried`), the one queue there is, and `start`, `thread here`, `pra close` and `pra fault`; the rows of agents call these functions (`ByLibrary`, `common/builtins`), chosen by the number of operands and the type of the first. The count of an agent lives in a queue of one place: taking it from the queue is the lock, so a change of the count and of the mailbox beside it is one step. A drain runs on the asker when it waits for the reply anyway (`ask`) and the step may not wait, and ends at that message, the first of the mailbox, and starts another for the rest; any other drain is started on another thread, whatever else runs (`start`, 16 R15: nobody would come back for it, as the thread that offers a piece does), so `send` returns at once, to an agent and to a sink (FR-COMP-009 points 6 and 7). The state lies in a channel of one place of its own: a step takes it out, so it has one holder and grows in place, and gives the new state back (FR-COMP-047 points 2 and 13). `mailbox N block` has a channel of N free places: a sender takes one before its put and the drain gives it back when it takes the message out, so a sender waits for the step and at most N messages are held (point 7); a step that would wait for its own drain stops the program. A stop lets the state go at once and closes what waits (point 4): the queue of the state, with the text of the stop, which `agent state` then says, and the place of the reply to each message that waits or comes after, so no thread waits for a value that will not come. `agent state` read in the step of its own agent stops the program: that step holds the state. Which step is in work on a thread is its number (`thread here`): a thread that waits runs no other work (core/agents.ll), so a number names one stack while the step is in work, and a step lower on the same stack (an ask whose drain runs on the asker) is seen too, which a mark carried by one drain would miss. Not chosen: the state in the count, beside the step, which gave it two holders during each step and copied a growing state at each message. Not chosen: a lock entry of the runtime beside the channels, a second protocol for one fact the channel already says (law 7); a drain on a thread of its own for each agent, a thread held by an agent with no message. Not chosen: the state the agent was made with, kept to be given after a stop, which held a second copy of the first state all the life of the agent; a reply of `Maybe` for each ask, a block for every reply where only a stop needs a word (the closed channel says it once).

**The reply lies in the place of its message** (FR-COMP-009 points 2 and 3). `send m to ag` gives a place, `Reply R`: a queue of the runtime that keeps what is put in it, so whoever holds it takes the reply, as often as it asks. `ask m to ag` is `receive from (send m to ag)`: one path, with the fact that the sender waits at once, which lets the step run on its thread. Why not a queue of replies in the agent, as before: two senders took each other's replies, a reply asked for late was the reply to an older message, and replies nobody took stayed for as long as the agent. Why a place and not a number in a table of the agent: the table would hold what nobody asks for any more, and a place is let go with its last holder. A `send` whose value nothing takes makes no place (`lc_left`, common/builtins): the lowering knows that nothing takes it (`KLeft`), so the message is sent by `pra send`.

**The queue is the agent's, and the program has none** (FR-COMP-009 point 5, 1.1.68.171). Until 1.1.68.170 the protocol was written over the channels a program could make (`new channel`, `send ... through`), whose type `Channel` said nothing of what they held: what came out took the type its use asked, and a wrong use was found by nobody. The owner took channels out of the language: whatever a channel did, an agent does, with its types. The entries that remain are the protocol's, typed (`PraQueue A`), and the forms of `receive` take the place of a reply and nothing else. Why not keep channels for the library and hide them: a second way to do one thing, and an entry only the hidden form reached. 

**A place is waiting, answered or closed** (FR-COMP-009 points 2 to 4, 1.1.68.172). One word of the place says which, and nothing else says that a reply will never come. The step that handles the message answers the place; a stop closes the places of the messages it drops, and a message sent after it has its place closed at once. A place leaves `waiting` once: what comes second is let go. Every form of `receive` reads that word: with a limit, `Ok`, `Err Stopped` or `Err Timeout`; `try`, the reply or `Nothing`; with no limit, and for `ask`, the program stops with the place of the call in the source, which the lowering gives as the last operand (`lc_told`). Why the word and not a text beside the queue, as in 1.1.68.171: only the wait with no limit read the text, so a wait with a limit slept its whole time and said `Timeout` of a reply that could not come. Why no text at all in the place: a stop is the one thing that closes it, so the reason is known where it is said.

When you change a function, change its row.
