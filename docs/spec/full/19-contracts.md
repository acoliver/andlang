# 19. Contracts [contract]

A contract states what callers must supply, what a function guarantees
and what properties a type maintains. Andlang checks contract expressions
as part of the program. Developers can run these checks today. See
[Verifying your programs](../../verification.md) for an example.

D023 and D028 use these same clauses as specifications for static proofs
of user programs. The verification design below describes the intended
semantics. General proof search and replay for user functions are planned.

## 19.1 Syntax [contract.syntax] [core]

```andlang
pub fn binary_search(xs: [i64], key: i64) -> usize?
    requires is_sorted(xs)
    ensures match result {
        Some(i) => i < xs.len() && xs[i] == key,
        None => !xs.contains(key),
    }
{
    ...
}

pub fn push(mut self, take value: T)
    ensures self.len() == old(self.len()) + 1
{ ... }

pub struct Range {
    lo: i64,
    hi: i64,
}
    invariant lo <= hi

pub unsafe fn get_unchecked[T](xs: [T], i: usize) -> ref T
    requires(safety) i < xs.len()
{ ... }
```

- Clauses come after the return type (and after `where`) and before the
  body: any number of `requires`, `requires(safety)` and `ensures` clauses,
  each one boolean expression. Several clauses are combined with `&&` in
  order.
- In `ensures`, `result` names the return value and `old(expr)` evaluates
  `expr` on entry to the function (a copy or `clone` of the value, taken
  only when the contract is checked).
- `invariant` follows a struct or enum declaration. It may refer to the
  type's fields by name.
- `requires`, `ensures`, `invariant`, `pure`, `result` and `old` are
  **contextual keywords**: they are keywords only in these positions.

## 19.2 Purity [contract.pure] [core]

Contract expressions must be free of observable effects, so that checking
them never changes what the program does.

- A contract may call only `pure fn`s, operators on `copy` types, field
  access, indexing, and methods of `std` marked `pure`.
- `pure fn` is checked by the compiler (E1101): no `mut` or `take`
  parameters, no `var` captured from outside, no I/O, no `unsafe`, no
  mutation of anything except its own locals, and only calls to other `pure
  fn`s. It may allocate (allocation is not observable) and may panic.
- `pure fn` is an ordinary function otherwise and may be called anywhere.
  Many `std` query methods (`len`, `contains`, `is_sorted`, comparisons) are
  `pure`.

## 19.3 Meaning [contract.meaning] [core]

- `requires P`: the **caller** must make `P` true at the call. A violation
  is the caller's bug.
- `ensures Q`: the **function** guarantees `Q` when it returns normally
  (it says nothing if the function panics or does not return). A violation
  is the function's bug.
- `invariant I`: `I` holds for every value of the type whenever it is
  observable outside the type's own module: after construction, and on
  entry to and exit from every `pub` method. Code inside the module may
  break it temporarily.
- `requires(safety) S` on an `unsafe fn` states the conditions under which
  calling it does not cause undefined behavior. It is the machine-readable
  form of the `# Safety` documentation.

## 19.4 Safety contracts [contract.safety] [core]

- Every `pub unsafe fn` must have at least one `requires(safety)` clause,
  or `@safety_doc_only("reason")` when the condition cannot be written as an
  expression (for example "the pointer was returned by this allocator").
  Missing both is a warning in user code (W1102) and an error in `std`
  (E1102).
- `requires(safety)` may only appear on `unsafe fn` (E1103).
- An `unsafe { }` block that calls an `unsafe fn` is where the caller takes
  responsibility for its safety contract; tools check exactly these call
  sites (tier 2).

## 19.5 Checking modes [contract.check] [core]

| Mode | Checks | Default for |
|---|---|---|
| `--contracts=all` | every `requires`, `ensures`, `invariant` and safety clause | debug and test builds |
| `--contracts=safety` | only `requires(safety)` | release builds |
| `--contracts=none` | no contract clauses | explicit opt-out |

- `assert`, `assert_eq` and `assert_ne` run in every mode, including
  `--contracts=none`. `debug_assert` runs only in `all` mode. Overflow
  and bounds checks are independent of the contract mode.
- The mode is chosen when the **final program** is built, so contracts in
  dependencies (including `std`) follow the program's setting; libraries
  are not compiled with a fixed choice.
- A failed check panics (exit 101) with the contract text, the function,
  and which side failed:

  ```
  panic: precondition failed: is_sorted(xs)
    in binary_search, called at src/main.and:12:9
  ```

- If evaluating a clause panics, the program panics with that panic,
  reported where it happened, as any other panic is (exit 101). It is not
  reported as the contract failing: a clause fails only by evaluating to
  `false`. That a clause cannot panic where it is evaluated is a property
  of its own, which a tool may prove; it is not part of the clause's
  meaning.
- An unchecked contract has no effect on code generation: the optimizer
  does not assume contracts hold unless they are proved (tier 3) or
  `@assume_contracts` is set on a function ([full]; unsound if the contract
  is false, so it requires `unsafe`).

## 19.6 Contracts in interfaces [contract.interface] [core]

The following are interface requirements. The separately hashed `.andi`
format and proof projections belong to the [v0.3 build model](../../design/build-architecture.md).

- Contracts are part of a function's signature in the package interface
  (`.andi`). Changing a contract changes the interface hash.
- Trait methods may declare contracts. An `impl` may weaken `requires` and
  strengthen `ensures`, never the reverse (E1104 when the compiler can see
  the clauses differ syntactically; otherwise checked dynamically by
  checking both).
- Under the `@stable` ABI, contracts are part of the ABI contract
  ([abi.stable]).

## 19.7 Loop invariants and assertions [contract.loop] [full]

The example shows the planned loop syntax. The current compiler rejects
loop contracts. Struct invariants and executable assertions are available.

```andlang
var i: usize = 0
while i < xs.len()
    invariant i <= xs.len()
    decreases xs.len() - i
{
    ...
}
```

A loop `invariant` states what must hold at the loop header. A `decreases`
measure must decrease on each back edge to establish termination.
Assertions follow the checking modes in [contract.check].

## 19.8 Ghost code and proofs [contract.ghost] [reserved]

The [proposed proof grammar](02-grammar.md) and [erasure and replay
rules](../../design/albite.md) are under review for #170. Until activation,
keep `proof` and `ghost` reserved. A proof step can never stand in for
an executable safety check in an ordinary build.

The intended role of `ghost` is to describe proof-only values, such as a
mathematical snapshot of a sequence. A `proof` can supply a lemma or
witness when automation runs out. Such code must erase without changing
runtime control flow, ownership, effects or results. The surface syntax
remains open.

## 19.9 Array operation checks (proposed) [contract.array_ops] [full]

Proposed for [std.array_ops]. Domain branches that return false or None
and specified panics are executable semantics in every [contract.check]
mode. A safe split must validate its cut before constructing children.
Never rely on an optional precondition for safety. Express recoverable
failure as an outcome over the entire input domain. Do not exclude it
with a precondition. A check can disappear only when its outcome and
observable behavior are preserved.

A normal postcondition cannot establish callback count from a return
flag alone. Account for visitor arguments, order, effects, exits and
outstanding duties separately. [The comparison example](../../design/array-pipelines.md)
separates implementation, adequacy and client requirements.

## 19.10 Static verification of programs [contract.verify] [full]

The [formal plan](../../roadmap/formal-plan.md) defines three separate
judgments. A successful result in one cannot discharge the others.

| Judgment | Obligation |
|---|---|
| Implementation | Under the declared preconditions, show that the body respects its guarantees on all covered paths. Prove the safety of evaluating the clauses themselves. |
| Adequacy | Check the specification independently of the body. Check input coverage, feasibility of outcomes and, where required, uniqueness of observable results. |
| Requirements | Show that the guarantees available to callers, composed across operations and packages, imply an independently stated requirement. |

An `ensures` clause applies to a normal return, including `Err`. It does
not establish termination, exclude a panic or settle a resource after a
failure. Each such guarantee requires its own evidence. For example, an
always-failing operation cannot discharge a requirement to succeed when
funds are sufficient. [Protocols](../../design/protocols.md) describe the
planned extension to histories of operations and outstanding duties.

The planned [0.9 subset](../../roadmap/formal-plan.md#6-the-v09-specification-subset)
includes fixed-width integers, mathematical integers, sequences, maps
and bounded quantification. It excludes floating-point proofs.
Arithmetic in an executable clause retains its target width and
overflow behavior.

Specifications and proofs belong in ordinary `.and` modules. The intended
interface exposes the contract and its dependencies separately from the
proof. A project can protect its requirements against silent weakening
while allowing a different implementation or proof. See
[compiler assurance](20-semantics.md) for the evidence needed to transfer
a source-level result to a particular build.
