# 19. Contracts [contract]

Decision D017, tier 1. Contracts state what a function requires and
guarantees, and what a type always satisfies. They are part of the language
(not attributes or comments), are type-checked like ordinary code, are part
of a package's interface, and can be checked at run time, by model checking
or, later, by proof.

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
| `--contracts=none` | nothing | explicit opt-out |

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

- Contracts are part of a function's signature in the package interface
  (`.andi`). Changing a contract changes the interface hash.
- Trait methods may declare contracts. An `impl` may weaken `requires` and
  strengthen `ensures`, never the reverse (E1104 when the compiler can see
  the clauses differ syntactically; otherwise checked dynamically by
  checking both).
- Under the `@stable` ABI, contracts are part of the ABI contract
  ([abi.stable]).

## 19.7 Loop invariants and assertions [contract.loop] [full]

```andlang
var i: usize = 0
while i < xs.len()
    invariant i <= xs.len()
    decreases xs.len() - i
{
    ...
}
```

`invariant` and `decreases` on loops, and `assert(expr)` (always checked
unless `--contracts=none`) and `debug_assert(expr)` statements, support
model checking and proofs.

## 19.8 Ghost code and proofs [contract.ghost] [reserved]

The [proposed proof grammar](02-grammar.md) and [erasure and replay
rules](../../design/albite.md) are under review for #170. Until activation,
keep `proof` and `ghost` reserved. A proof step can never stand in for
an executable safety check in an ordinary build.

`ghost` (code and state that exist only for verification and are erased
from the compiled program) and `proof` (proof blocks for a static verifier)
are reserved keywords now so that tier 3 can be added without breaking
code. Their design is not specified.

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
