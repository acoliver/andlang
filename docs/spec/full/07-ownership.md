# 7. Ownership, moves and borrowing

This chapter defines how Andlang achieves memory safety without a garbage
collector and without lifetime annotations in ordinary code.

Summary:

1. Every value has exactly one owner. When the owner goes away, the value is
   destroyed.
2. Values are **moved** (ownership transfers) or **copied** (only for
   `copy` types).
3. Code can temporarily **borrow** a value without owning it. Borrows are
   **second-class**: they can be passed to functions, bound locally, returned
   by a simple derivation rule, and held by `scoped` types, but never stored
   in ordinary data structures.
4. At any point, a value has either any number of shared borrows or exactly
   one exclusive borrow (the **law of exclusivity**).
5. Reference counting happens only when the program uses `Rc`, `Arc` or
   `Shared` explicitly. The compiler never inserts it.

## 7.1 Places and owners [own.place] [core]

A **place** is a location that holds a value: a local binding, a parameter,
a field of a place, an element of an array/slice/collection place, a
dereferenced `Box`, a `ref`/`mut ref` binding (which names the place it
borrows), a `static`, or a dereferenced raw pointer.

The **owner** of a value is the binding, field, element, collection slot or
temporary that holds it.

## 7.2 Copy types [own.copy] [core]

A copy type's values are duplicated bit-for-bit whenever they are used by
value. Copy types: primitives, `()`, raw pointers, `copy struct`/`copy enum`
types, and tuples/arrays/options of copy types. Copy types have no
destructor.

## 7.3 Moves [own.move] [core]

Using a value of a non-copy type by value **moves** it: passing it to a
`take` parameter, returning it, assigning it to another binding or field,
putting it in a collection, or matching it by value.

- After a move, the source place is **uninitialized**. Using it is an error
  (E0505), unless it is assigned a new value first.
- A move out of a place that is only borrowed (a borrowed parameter, a `const`
  binding while borrowed, an element through an index) is an error
  (E0530). Use `.clone()`, `take x` on a `var`, `mem.replace`, or
  `Option.take_out()` (`take` is a keyword, so the library uses `take_out`
for "move the value out and leave a default or `None` behind").
- Moves are tracked per path within a function: moving `user.name` leaves
  `user` partially moved; `user.email` is still usable, `user` as a whole is
  not (E0506). Partial moves out of a type that implements `Drop` are
  errors (E0532).
- Moves in one branch of a conditional make the place "maybe moved";
  using it afterward is an error. Destruction of maybe-moved values is
  handled by the compiler (drop flags).

### 7.3.1 Explicit moves [own.move.explicit] [core]

`take place` is an expression that moves out of a `var` place, leaving it
uninitialized:

```andlang
var state = State.Idle
const old = take state          // state is now uninitialized
state = State.Running(job)    // reinitialized
```

`take` is required where a place would otherwise be borrowed: as a `match`
scrutinee (`match take msg { ... }`) or a `for` iterable
(`for x in take items`).

## 7.4 Destruction [own.drop] [core]

- When an owner goes out of scope, its value is destroyed: the type's `Drop`
  implementation runs (if any), then its fields are destroyed in declaration
  order (enum: the active variant's payload; arrays and collections: elements
  in index order).
- Local bindings are destroyed at the end of their block in **reverse**
  declaration order. Moved-out values are not destroyed.
- Temporaries are destroyed at the end of the statement that creates them,
  except a temporary bound by `ref`/`mut ref` lives until the end of the
  binding's block.
- Assigning to an initialized place destroys the old value after the new
  value is computed.
- `defer` blocks run before the scope's bindings are destroyed
  ([stmt.defer]).
- On panic, destructors do not run (the process aborts) ([err.panic]).
- `std.mem.forget(take x)` skips destruction without undefined behavior
  (it may leak).

## 7.5 Parameter modes [own.param] [core]

| Mode | Syntax | Caller gives | Callee may | Call site |
|---|---|---|---|---|
| Borrow (default) | `x: T` | a shared borrow for the call | read `x` | `f(x)` |
| Exclusive borrow | `mut x: T` | exclusive access for the call | read and modify `x` in place | `f(mut x)` |
| Ownership | `take x: T` | the value itself (moved, or copied if copy) | anything, including destroy or store it | `f(x)` |

- For copy types, borrow and take are observably the same; the compiler may
  pass copy values by value regardless of mode.
- The parameter mode is part of the function's type and interface.
- `self`, `mut self` and `take self` follow the same rules.
- A callee cannot store a borrowed parameter anywhere that outlives the call
  (E0610), except by returning it under [own.ref.return].

## 7.6 Borrows [own.ref] [core]

A **borrow** gives access to a place without owning it. Borrows arise from:
borrowed and `mut` parameters, `ref`/`mut ref` bindings, borrowing pattern
bindings, `for` loop variables over borrowed collections, slice views
(`[T]`, `str`), non-escaping closures (which borrow their captures), borrowed
returns, and values of `scoped` types.

### 7.6.1 Where borrows may appear [own.ref.where] [core]

A borrow, or a value of a type containing a borrow (`[T]`, `str`, `fn(...)`,
`ref T`, any `scoped` type), may appear only:

1. as a function parameter;
2. as a local binding (`ref`, `const` of a borrowed expression, pattern
   binding, loop variable);
3. as a function's return value, under [own.ref.return];
4. as a field of a `scoped` struct or enum ([own.scoped]);
5. as an element of a tuple, `Option` or `Result` that is itself in one of
   these positions;
6. inside a non-escaping closure's captured environment.

It may **not** appear: in a field of a non-scoped type, as an element of a
collection (`List[str]` is an error, E0611; use `List[String]`), in a
`static`, behind `Box`/`Rc`/`Arc`, or in a `take` closure's environment. The
exception is `str` and `[T]` values with **static** lifetime (string
literals, `static` arrays), which have type `ref(static) str` and may be
stored anywhere ([full]: `List[ref(static) str]`).

### 7.6.2 Returning borrows [own.ref.return] [core]

A function may return a borrow (`-> ref T`, `-> mut ref T`, or a type
containing a borrow such as `str` or a `scoped` type). The returned borrow
is **derived** from the function's parameters by this rule:

- If the function has a `self` parameter, the result borrows from `self`.
- Otherwise, the result borrows from **all** borrowed (non-`take`)
  parameters.
- `-> mut ref T` requires the derived-from parameters to be `mut` (E0612).

At the call site, the returned borrow keeps the derived-from arguments
borrowed (shared or exclusively) for as long as the result is used.

```andlang
fn longest(a: str, b: str) -> str {     // result borrows from a and b
    if a.len() >= b.len() { a } else { b }
}

impl[T] List[T] {
    pub fn first(self) -> ref T? { ... }      // borrows from self
    pub fn get_mut(mut self, i: usize) -> mut ref T? { ... }
}
```

The body must return only borrows derived from the allowed parameters
(E0613): returning a borrow of a local is always an error.

**[full, experimental]** Explicit origins narrow the rule:
`fn pick(key: str, table: Table) -> ref(table) Entry` says the result
borrows only from `table`, so `key` is free as soon as the call returns.
Origins are the only lifetime syntax in the language, and are expected to be
rare.

### 7.6.3 The law of exclusivity [own.excl] [core]

For every place, at every point in a function:

- any number of **shared** borrows may be live, **or**
- exactly one **exclusive** borrow (`mut` parameter, `mut ref`, `mut self`
  receiver, `for x in mut ...`) may be live,

but not both. While any borrow of a place is live, the place cannot be moved
or assigned (E0601, E0602, E0603).

- A borrow is **live** from its creation to its last use (not to the end of
  the scope).
- Borrowing a field borrows only that field; disjoint fields can be borrowed
  independently. Borrowing an element by index borrows the whole collection
  (indices are not tracked).
- Two-phase borrows: in `v.push(v.len())`, arguments are evaluated before
  the receiver's exclusive borrow begins, so this is accepted.
- Accesses through raw pointers in `unsafe` code are not checked; violating
  exclusivity through them is undefined behavior ([ub.alias]).

### 7.6.4 Static checking [own.check] [core]

All ownership and borrowing checks are performed per function, using only
the function's body and the signatures it calls. No check depends on another
function's body. There are no run-time borrow checks except in explicit
library types (`RefCell`, `Shared`).

## 7.7 Scoped types [own.scoped] [core]

```andlang
scoped struct Lines {
    text: str,
    pos: usize,
}

impl Lines {
    pub fn new(text: str) -> Lines { Lines { text, pos: 0 } }  // borrows text
    pub fn next(mut self) -> str? { ... }                      // borrows self.text
}
```

- A `scoped struct` or `scoped enum` may have fields that are borrows or
  other scoped types.
- A value of a scoped type is itself treated as a borrow of everything its
  borrowed fields borrow. It follows [own.ref.where] (it cannot be stored in
  a non-scoped type or collection, boxed, or captured by a `take` closure).
- A constructor returning a scoped type derives its borrows by
  [own.ref.return].
- Iterators, lock guards, map entries, parsers over input text and views are
  scoped types.

**[core]** In the core profile, user-defined scoped types are permitted, but
fields of type `mut ref T` in scoped types are [full].

## 7.8 Patterns and ownership [own.pattern] [core]

See [pat.bind]. Matching a borrowed place never moves.

## 7.9 Initialization [own.init] [core]

Every place must be definitely initialized before it is read (E0510), and
every field of a struct literal must be given or have a default (E0511).
There are no null references and no default values.

## 7.10 No implicit reference counting [own.norc] [core]

When a program would need a value to outlive its owner, or to be shared by
two owners, the compiler reports an error. It does not insert reference
counting or copying. The diagnostic suggests the explicit alternatives:
`.clone()`, `Rc[T]`/`Arc[T]`, restructuring around an owner, or an index
into an arena ([mem.arena]).

## 7.11 Enforcement staging [own.staging] [core]

Per decision D003:

| Check | Enforced from |
|---|---|
| Use after move, partial moves, definite initialization | v0.03–v0.05 (stage0) |
| Second-class rules ([own.ref.where]) and return derivation ([own.ref.return]) | v0.06 (stage0) |
| `mut` call-site markers, `const` immutability | v0.03 (stage0) |
| Law of exclusivity ([own.excl]) | v0.2 |

Programs written before v0.2 must still obey the law of exclusivity; v0.2
only starts diagnosing violations. Until then, violating it in safe code is a
bug in the program, not undefined behavior that the language permits.
