# Review of the outside audit of 2026-12-21

The audit is in `docs/auditory/gemini/` (four files, written by another agent, not in git). This
file is the review of it, made on 2026-12-21 by the requirements and design session at the owner's
request. Each claim was checked by reading the code it names. Nothing was run. A row that says
"not checked" was not read.

## Verdict

The audit is serious work and is right in most of what was checked: of ten claims read against
the code, eight hold as written, one holds in part, and one (AUD-LO-07) is true of the code
but is what the requirement asks. It ran nothing, so it says nothing of speed
against the compiler before, and its percentages come from no count.

## Claims checked

| Finding | The code | Verdict | Where it went |
|---|---|---|---|
| AUD-MID-01, a tensor with no sizes joins any rank | `front/check/unify.ridgun`, `joined dims` | True. Known before as FINDINGS E513, E514. | `05-check.md`, "Shapes": `Ranked`, `AnyRank`, `RankMeta`. Built after the gate. |
| AUD-MID-02, type arguments of different number join | `front/check/unify.ridgun`, `joined written` | True. New. | To the developer session, first of the list. |
| AUD-MID-03, a mutable capture crosses threads through one alias | `front/check/safety.ridgun`, `bound lambda` | True. New. | To the developer session. |
| AUD-LO-07, elements of `U64` ordered as signed | `back/lir/expansion.ridgun`, `back/gen/llvm.ridgun` | The code is as the audit says, and it is no fault: FR-COMP-031 points 3 and 11 say that `U64` is a number of 64 bits ordered as signed, like `Int`. This review called it a fault on 2026-12-21 and was wrong (FINDINGS E602). | Closed, with a case that holds the rule. |
| AUD-LO-03, two counters of the whole program written at every drop, not atomic | `runtime/core/entries.ll`, `rg_value_dec` | True. New. | To the developer session. |
| AUD-LO-01, a path put into a line for the shell | `driver/cache.ridgun` | True. "Critical" is too much: the path is the `-o` of one's own build. | To the developer session. |
| AUD-LO-10, the read of `/dev/urandom` not checked | `driver/jobs.ridgun`, `random text` | True, small. | To the developer session. |
| AUD-LO-04, bytes held as a list, read by `list drop` | `back/out/wasm.ridgun`, `back/gen/object.ridgun` | True. | To the developer session. |
| AUD-LO-02, one segment read, written and run | `back/out/elf.ridgun`; the linker script of `driver/jobs.ridgun` | True, and made so on purpose. | FR-COMP-049 (the owner, 2026-12-21). |
| AUD-LO-06, `rg_copy` slow when it copies backwards | `runtime/core/heap.ll` | In part: the direction is as said; both loops copy byte by byte; the loss of speed is not shown. | Nowhere. |

The developer session holds the eight rows sent to it in a queue for after the gate; each becomes
a row of `docs/compiler/FINDINGS.md`, classified and repaired by its rule, with a case.

## Known or decided before the audit

- AUD-HI-04, the product of tensors outside the loops: decided on 2026-12-20 (`06-middle.md`, a
  product at letters is a `Loop`).
- AUD-HI-07, memory never given back to the system: true (`runtime/core/heap.ll` says it in its
  first lines). FR-VM-005 (the owner, 2026-12-21).
- AUD-HI-05 and AUD-MID-04, `a_i = e` and names with `_`: the owner's, to be settled later.

## Limits of the design it names

Written in `17-after-1-2-0.md`, for a version after 1.2.0: the whole program compiled at every
change (AUD-HI-03, there L5), one caller that shares a value (L1), loops of several indices (L2),
the walk of all the threads for work (L4, not checked), overloads inside one another (L8, not
checked).

## Not checked

AUD-HI-06, AUD-MID-05 to AUD-MID-09, AUD-LO-05, AUD-LO-08, AUD-LO-09, AUD-LO-11.

## What the reviews of this session had missed

AUD-MID-02, AUD-MID-03 and AUD-LO-03. The session reviews each commit against the
design; it does not read the whole code. An audit of the whole code finds what that does not.
