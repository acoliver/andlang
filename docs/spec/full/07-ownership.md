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
   by a simple derivation rule, and held by scoped values (including
   collections such as `List[str]`, which become scoped), but never stored in
   ordinary, long-lived data structures.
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
types, and tuples, arrays, options and results of copy types. Copy types have no
destructor.

## 7.3 Moves [own.move] [core]

Using a value of a non-copy type by value **moves** it: passing it to a
`take` parameter, returning it, assigning it to another binding or field,
putting it in a collection, or matching it by value.

- After a move, the source place is **uninitialized**. Using it is an error
  (E0505), unless it is assigned a new value first.
- A move out of a place that is only borrowed (a borrowed parameter, a `const`
  binding while borrowed, an element through an index) is an error
  (E0530). Use `.clone()`, `take x` on a binding that owns the value,
  `mem.replace`, or
  `Option.take_out()` (`take` is a keyword, so the library uses `take_out`
for "move the value out and leave a default or `None` behind").
- Moves are tracked per path within a function: moving `user.name` leaves
  `user` partially moved; `user.email` is still usable, `user` as a whole is
  not (E0506). Partial moves out of a type that implements `Drop` are
  errors (E0532).
- Moves in one branch of a conditional make the place "maybe moved";
  using it afterward is an error. Destruction of maybe-moved values is
  handled by the compiler (drop flags).
- A pattern that does not match moves nothing. In the `else` block of a
  `const ... else` the value is as it was before the test, unless the test
  itself took it with `take`.
- A `match` guard may move only what it declares itself. Moving anything
  else, including a binding of the arm's own pattern, is an error (E0530):
  a guard that is false has already run, and a later arm may test, bind or
  use the value. An assignment in a guard takes effect, but does not count
  as initializing the place for a later arm.

### 7.3.1 Explicit moves [own.move.explicit] [core]

`take place` is an expression that moves out of a place, leaving it
uninitialized. The place must be in a binding that owns its value: a
`var`, a `const` or a `take` parameter. A borrowed parameter, a `ref`
binding and a static own nothing to move (E0530).

```andlang
var state = State.Idle
const old = take state          // state is now uninitialized
state = State.Running(job)    // reinitialized

const name = read_name()
register(take name)             // name is now uninitialized, for good
```

Only a `var` can be assigned again afterwards; a moved-from `const` or
`take` parameter stays unusable.

Moving a named place into a `take` parameter is written with `take`, so
that a call which ends the life of its argument does not read like one
that borrows it: `register(take name)`, `list.push(take item)`,
`eat(take order.items)`. Without the marker the call is an error (E0507,
from v0.2), with a fix that inserts it. A temporary, a literal, a call
result (`register(read_name())`) or a value of a copy type needs no
marker. A method receiver is also unmarked (`name.into_bytes()`), even
when `take self` moves it. If that move causes a later E0505, the
advice names the consuming method and points back to the receiver.

`take` is required where a place would otherwise be borrowed: as a `match`
scrutinee (`match take msg { ... }`) or a `for` iterable
(`for x in take items`).

## 7.4 Destruction [own.drop] [core]

- When an owner goes out of scope, its value is destroyed: the type's `Drop`
  implementation runs (if any), then its fields are destroyed in declaration
  order (enum: the active variant's payload; arrays and collections: elements
  in index order).
- A struct or enum implements `Drop` with
  `impl Drop for T { fn drop(mut self) { ... } }`. `drop` is called only by
  the compiler; calling it directly is an error (E0403).
- Local bindings are destroyed at the end of their block in **reverse**
  declaration order. Moved-out values are not destroyed.
- Temporaries are destroyed at the end of the statement that creates them,
  in reverse order of creation, except a temporary bound by `ref`/`mut ref`
  lives until the end of the binding's block. For this rule the condition of
  an `if` or `while`, a match guard, the right operand of `&&`/`||`, a
  match arm's value and a block's final expression each count as a
  statement: their temporaries are destroyed before the code they lead to
  runs.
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
| Ownership | `take x: T` | the value itself (moved, or copied if copy) | anything, including destroy or store it | `f(take x)` for a named place of a non-copy type ([own.move.explicit]), else `f(x)` |

- For copy types, borrow and take are observably the same; the compiler may
  pass copy values by value regardless of mode.
- Inside the callee, borrow and `take` parameters are immutable bindings
  (E0503 on assignment); rebind with `var y = x` to modify a copy. A `mut`
  parameter can be assigned, and passed on as `mut`.
- A `mut` argument must be a place the caller may modify: a `var` binding,
  a `mut` parameter, or a field or element of one (E0503).
- Within one call, a place passed as `mut` cannot be used by any other
  argument of the same call, as `mut` or otherwise (E0601): `f(mut x, x)`
  and `swap(mut x, mut x)` are errors. Using the place through a `ref`
  counts, for copy types too: after `ref r = x`, `f(mut x, r)` is an error.
  Reading any part through a `ref` of a whole value uses the whole value:
  after `ref r = c`, `f(mut c.a, r.b)` is an error, while `f(mut c.a, c.b)`
  is not. The order of the arguments does not matter.
  A copy type can be copied first: `const c = r`, then `f(mut x, c)`.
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

A borrow, or a value of a **scoped type** ([own.scoped.types]), may appear
only:

1. as a function parameter;
2. as a local binding (`ref`, `const` of a borrowed expression, pattern
   binding, loop variable);
3. as a function's return value, under [own.ref.return];
4. as a field of a scoped struct or enum ([own.scoped]);
5. as an element or type argument of another type, which makes that type
   scoped too ([own.scoped.types]);
6. inside a non-escaping closure's captured environment.

It may **not** appear: in a field of a non-scoped type, in a `static`, behind
`Box`/`Rc`/`Arc` (these require non-scoped type arguments, E0611), or in a
`take` closure's environment.

A borrow stored in a local binding may not outlive what it borrows: a
temporary (destroyed at the end of its statement, [own.drop]), or a local
declared in a block that ends before the binding's (E0614). Write
`ref s = make_string()` to keep a temporary alive for the block instead.

**Static borrows.** `str` and `[T]` values with static lifetime (string
literals, `static` arrays) have type `ref(static) str` / `ref(static) [T]`.
They are not scoped and may be stored anywhere: a field of type
`ref(static) str` is allowed in any struct. In the core profile the only way
to write this type is a field declared `ref(static) str` initialized from a
string literal or `static`.

### 7.6.1a Scoped types [own.scoped.types] [core]

A type is **scoped** if it is one of:

- a borrow: `ref T`, `mut ref T`, `[T]`, `str`, `fn(...)`;
- a struct or enum declared `scoped`;
- a tuple, array, `Option`, `Result` or any generic type instantiated with
  at least one scoped type argument.

So `List[str]`, `Map[str, usize]`, `List[Token]` (with `Token` scoped) and
`(str, i64)` are scoped types (decision D012). Scoped status is computed
from type arguments; generic code does not declare it. Generic code whose
bounds do not say otherwise may be instantiated with scoped types, and the
checker treats any value whose type mentions a scoped type parameter as
potentially scoped.

```andlang
scoped struct Token { kind: Kind, text: str }

fn tokenize(src: str) -> List[Token] {        // borrows from src, no copies
    var out = List[Token].new()
    ...
    out
}

fn count_words(text: str) -> Map[str, usize] { ... }   // keys point into text
```

A container type that must never hold borrows declares its parameter
`T: Unscoped` (for example `Box`, `Rc`, `Arc`, channels and thread spawn).
`Unscoped` is an auto trait implemented by every non-scoped type.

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

### 7.6.2a Explicit origins [own.origin] [full]

Origins narrow the default derivation rule when it is too coarse:

```andlang
fn pick(key: str, table: Table) -> ref(table) Entry { ... }
fn split_pair(a: str, b: str) -> (str(a), str(b)) { ... }
scoped struct Lexer { src: str }
fn lexer(src: str, opts: Options) -> Lexer(src) { ... }
```

- `ref(p) T`, `str(p)`, `[T](p)` and `ScopedType(p, ...)` name the
  parameters a returned borrow derives from. `ref(static)` names the static
  origin.
- Each named parameter must be a borrowed parameter of the function; the
  body must only return borrows derived from them (E0613).
- Origins appear only in function return types. Per-field origins inside
  scoped types (a struct whose fields borrow from different sources with
  independent lifetimes) are [experimental].
- Origins are the only lifetime syntax in the language and are expected to be
  rare. They are part of the function's interface. They are not in the core
  profile (D012).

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
  (indices are not tracked). See [own.partition] for the proposed
  checked operation that creates distinct child collections.
- Two-phase borrows: in `v.push(v.len())`, arguments are evaluated before
  the receiver's exclusive borrow begins, so this is accepted.
- Accesses through raw pointers in `unsafe` code are not checked; violating
  exclusivity through them is undefined behavior ([ub.alias]).

### 7.6.4 Static checking [own.check] [core]

All ownership and borrowing checks are performed per function, using only
the function's body and the signatures it calls. No check depends on another
function's body. There are no run-time borrow checks except in explicit
library types (`RefCell`, `Shared`).

The checks follow the paths through the body. Code that no path reaches, such
as a statement after a `return`, breaks no ownership or borrowing rule, and it
neither moves a value nor gives a place one. Whether a path exists depends on
the form of the code and its types, never on the value of a condition.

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
  borrowed fields borrow. It follows [own.ref.where]: it can be stored in
  other scoped values, including collections (which then become scoped,
  [own.scoped.types]), but not in a non-scoped type, a `static`, a `Box`, or
  a `take` closure.
- A `scoped` declaration is needed only for types that hold borrows directly
  in their own fields. Generic types become scoped automatically when
  instantiated with scoped arguments.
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

Definite initialization is computed over control flow: a place is
initialized after a loop only if it is initialized on every path that
leaves the loop (a `while` or `for` may run zero times; a `loop` leaves
only through `break`). The same analysis tracks moves: `take x` leaves `x`
uninitialized, and a use of a place moved on any path is E0505 until it is
assigned again.

A deferred block ([stmt.defer]) uses its places when it runs, not when it
is registered: each place it reads must be initialized on every exit that
runs it. On a path that panics or never leaves the block it does not run.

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
| `take` on a named place moved into a `take` parameter ([own.move.explicit]) | v0.2 |
| Law of exclusivity ([own.excl]) | v0.2 |

Programs written before v0.2 must still obey the law of exclusivity; v0.2
only starts diagnosing violations. Until then, violating it in safe code is a
bug in the program, not undefined behavior that the language permits.

## 7.12 Checked slice partitions (proposed) [own.partition] [full]

Proposed in [#128](../../design/array-pipelines.md). Ordinary overlapping
index paths still conflict under [own.excl]. Only a validated partition
of one live exclusive slice may introduce sibling writers into its
backing. A valid cut m divides n elements into the half-open ranges
0..m and m..n. A failed cut introduces no loan. A length comparison,
user contract or difference in variable names alone grants no authority.

One atomic transition validates disjointness, suspends the parent and
installs both exclusive grants with a common group identity. Two
ordinary borrows cannot create this group. One group close retires
both grants together before parent access resumes.

Both children retain the captured backing, parent origin, initialized
extent and enclosing exclusions. Each child is exclusive within its own
interval. The parent and aliases cannot access the partitioned storage
until all children, reborrows and their cleanup have ended. A child may
be subdivided by the same rule. No child may escape the visitor through
a result, capture, stored view or delayed work. Restore the original
permissions exactly once on normal return. Writes persist. Abort does
not restore access to a continuing caller. No implicit transfer of
ownership or element moves are permitted.
