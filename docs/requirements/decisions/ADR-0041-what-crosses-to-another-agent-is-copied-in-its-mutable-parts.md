---
id: ADR-0041
title: A value that crosses to another agent is copied in every part that is or holds mutable data, at any depth; the reply too
status: accepted
date: 2026-12-12
supersedes:
  - FR-COMP-020 point 13, its second sentence ("A message whose tensor is inside a list, an ADT or a record SHALL be a compile error until such values can be copied")
  - FR-COMP-020 "Open questions": "Copying a tensor inside a list, an ADT or a record on send" and "Replies: a stateful agent that replies with a tensor from its own state gives the caller that tensor, not a copy"
affects:
  - FR-COMP-020 (point 13, Open questions), FR-COMP-009 (agents)
  - src/main/runtime/core (the copy of the mutable parts of a value, builtin 170 `msg_copy`), and the objects made from it: src/main/ridgun/lib/back/runtime/x86rt.ridgun, x86flat.ridgun, wasmrt.ridgun
  - src/main/ridgun/lib/common/builtins.ridgun (`msg_copy` 170)
  - src/main/ridgun/lib/front/check/typecheck.ridgun (the error of 1.1.50 is removed; a fact for each value that crosses: the way to copy it, from its type)
  - src/main/ridgun/lib/middle/lower/compiler.ridgun (`msg copy expr`, `lower msg copy`, the places where the reply of an agent is taken)
  - FINDINGS A155
---
# ADR-0041 — What crosses to another agent is copied in its mutable parts

## Context
- FR-COMP-020 point 13 (the owner, 2026-11-07) says a tensor sent to an agent is a copy: "the receiver never gets the sender's tensor". The copy was built for a tensor variable, a call that gives a tensor, and a tuple of them. A tensor inside a list, a declared type or a record was to be "a compile error until such values can be copied". That was a stopgap, not a rule.
- Up to 1.1.49 the stopgap missed a value made by another function: such a value was sent with its tensor shared. 1.1.50 (FINDINGS A149) made the check see the type of the message. Since then, every message of a type that can hold a tensor is refused.
  - This includes `send Close to ag`, whose value holds no tensor.
  - It includes `send (make close) to ag`, although the message of the error says a function result passes.
  - libs (`abstract`) cannot send any message to its workers, nor give its memory agent its first state: 5 errors with 1.1.52 (FINDINGS A155).
- The owner decided on 2026-12-12: on send, the compiler copies every part of the message whose type can mutate; and a reply is copied the same way, only what is or holds mutable data.
- Facts checked on 2026-12-12 in src/main/runtime/core:
  - A heap object is `[tag, w1, w2]`: 1 text, 2 list, 3 tuple, 4 constructor (name, fields), 5 numeric tensor (packed tensors too).
  - A tensor of texts or of any other type that is not a number (`Tensor[String * 3]`, written in place, FR-COMP-020 point 3) is a list at run time, with tag 2. So at run time a list and a tensor of texts cannot be told apart. Only the type tells them apart.
  - The value of a function with captured operands is a tuple that holds them.
  - An agent's state goes back and forth through its own channel at every step, so a copy inside the channel would copy the state at every step.

## Options considered
1. **Keep the compile error** (FR-COMP-020 point 13 as written). No form of the source passes for a type that holds a tensor (the libs case). Not chosen.
2. **Copy inside the runtime's channel.** One place, but the state of an agent crosses its own channel at every step and would be copied each time. Not chosen.
3. **Copy every list and tensor found in the value.** Copies lists that are not mutable: against "only what is or holds mutable data". Not chosen.
4. **Mark the tensors of texts at run time.** This changes the representation of lists in every runtime routine that makes one. Not chosen.
5. **The type decides, the runtime copies.** Chosen. The type checker knows the type of every value that crosses. The runtime copies the parts that the type says are mutable, and rebuilds the containers that hold them.

## Decision
1. **What crosses.** These values cross to another agent:
   - the message of `send … to`, `ask … to`, `send … through` and a channel send;
   - the first state of `agent f s0` and of an `agent sink`;
   - the operands that the step function of an agent holds (a partial call, a lambda with captures);
   - the reply of an agent to the one that takes it (`receive from`, `try receive from`, `receive from timeout`, `ask`), in every mode of the agent, also the state of a sink given to the caller.
2. **What is copied.**
   - A part is copied when it is mutable data: a tensor of any element type (FR-COMP-020).
   - A part is rebuilt when it holds mutable data at any depth: a list, a tuple, a value of a declared type or of a record.
   - Every other part is shared, as now: texts, numbers, lists and constructors that hold no mutable data.
   - The receiver gets its own copy, and the sender keeps its own.
3. **The type decides.** The type checker gives each value that crosses one of three ways, from its type:
   - **no copy:** its type holds no tensor, no type parameter and no function type;
   - **tensors:** its type holds tensors of numbers only. The runtime copies the numeric tensors and rebuilds the lists, tuples and constructors that hold one;
   - **tensors and lists:** its type holds a tensor of another element type, a type parameter or a function type. A list and a tensor of texts are one thing at run time, so the runtime copies every list too, as it copies the tensors.

   The type checker gives the way as a fact for the lowering, keyed by the function and by the form of the expression that crosses (its names and calls, without places). Two expressions of one key whose ways differ take "tensors and lists", and so does an expression with no fact: a fact can only take a copy away, never add sharing.
4. **The runtime.** One routine, `msg_copy` (builtin 170), in src/main/runtime/core. Every back end calls it through `__rg_rt_builtin`. The objects of x86-64 and wasm32 are made again from that source.
   - It takes the value and the way, and gives the value with its mutable parts copied.
   - A container is new only when one of its parts is new. Otherwise the value itself is given back, with no allocation.
5. **The reply.** The lowering copies the reply where it separates the reply from the state of the agent, or takes the result of a step without state. It uses the way of the reply type `R` of the agent's type at that call. This place is in the caller's code, before the agent's next step can run, so the reply cannot share a part with a later state.
6. **Not included.**
   - Exactness for a list beside a tensor of texts, or under a type parameter: such a list is copied, because the runtime cannot tell it apart from the tensor. A copy is a value equal to the original, so no program changes its result; it changes the cost.
   - The ARM64 back end: its runtime is stubs (TASK-0096).

## Consequences
- The compile error of 1.1.50 ("a message of type … holds a tensor that the receiver would share") is removed. The libs reproduction (`send Close`, `send (make close)`, `m = Close; send m`) builds, and so does `abstract`.
- FR-COMP-020 point 13 and its "Open questions" are amended. Cases: a tensor in a field, in a list, in a constructor inside a list, in a tuple of them, in a reply of each mode, in the first state, in a captured operand; values with no tensor are not copied (the same object is given back); `echo` of the receiver after the sender writes its tensor shows the old values.
- FINDINGS A155 records the error of 1.1.50 and closes with this decision.
