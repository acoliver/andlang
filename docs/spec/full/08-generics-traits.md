# 8. Generics and traits

## 8.1 Generic declarations [gen.decl] [core]

Functions, structs, enums, traits, impls and type aliases may have generic
parameters. From v0.2 (D026) write `fn max<T: Ord>`, `struct Pair<A, B>`
and `impl<K: Hash + Eq, V> Map<K, V>` ([gram.generics]). The examples
below use the v0.1 bootstrap spelling:

```andlang
pub fn max[T: Ord](a: T, b: T) -> ref T {     // result borrows from a and b
    if a >= b { a } else { b }
}

pub struct Pair[A, B] {
    pub first: A,
    pub second: B,
}

impl[K: Hash + Eq, V] Map[K, V] {
    pub fn get(self, key: K) -> ref V? { ... }
}
```

- Bounds are written inline (`T: Ord + Clone`) or in a `where` clause.
- Generic parameters must be used (E0701), except that a struct or enum
  may intentionally omit a parameter from its stored fields when its
  name starts with an underscore. For example, in
  `struct Ticket[_Tag] { slot: usize }` the parameter is phantom.
  `Ticket[Node]` and `Ticket[Edge]` are distinct types with the same
  single field. No value, pointer, allocation or destructor is added for
  the tag. The marker contributes zero bytes to its enclosing value.
- This exception concerns only unused parameters. An underscore does
  not erase a field that actually uses the parameter. Normal bounds,
  type identity, scope propagation ([own.scoped.types]) and impl rules
  still apply. Provide the argument explicitly or through the expected
  type if it cannot be inferred from fields. A phantom tag alone gives
  no authority to borrow or access a particular object.
- Generic code is type-checked **once**, against its bounds, not per
  instantiation. Using an operation not provided by the bounds is an error at
  the definition (E0702), never at instantiation. This is what makes
  per-function checking and separate compilation possible.
- In generic code a type parameter is never a copy type ([own.copy]), even
  if it is instantiated with one: a value of type `T` is moved, borrowed, or
  duplicated with `.clone()` (bound `Clone`). So `fn first(self) -> A
  { self.a }` is an error (E0530) in `impl[A, B] Pair[A, B]`; write `take
  self`, or return `ref A`.

## 8.2 Explicit instantiation [gen.explicit] [core]

When arguments cannot be inferred, supply them after the name. From
v0.2 write `parse<u16>(s)`, `List<String>.new()` and `size_of<T>()`.
The token rule in [gram.ambiguity] decides whether `<` opens a list.
`a[b]` is always indexing, even if `a` names a generic function.

**v0.1 bootstrap only:** `parse[u16](s)`, `List[String].new()`, `size_of[T]()`.

The v0.1 parser does not decide between indexing and instantiation; `a[b]` is
resolved by name resolution: if `a` names a generic item, `[b]` is a generic
argument list; otherwise it is an index ([gram.constraints]).

## 8.3 Const generics [gen.const] [full]

`comptime` parameters take compile-time values:

```andlang
struct Matrix[comptime R: usize, comptime C: usize] { data: [f64; R * C] }
fn zeros[comptime N: usize]() -> [f64; N] { [0.0; N] }
```

**[core]** permits array lengths that are literal constants only; generic
`comptime` parameters are [full].

## 8.4 Compilation of generics [gen.compile] [core]

The language semantics do not depend on how generics are compiled.
Implementations may specialize per type, per layout, or use run-time
dictionaries ([`../../design/architecture.md`](../../design/architecture.md)).
Observable behavior (other than performance and code size) must be the same.
Stage0 specializes per concrete type.

## 8.5 Traits [trait.decl] [core]

```andlang
pub trait Shape {
    fn area(self) -> f64
    fn name(self) -> str { "shape" }          // default method
}

pub trait Iterator {
    type Item                                  // associated type
    fn next(mut self) -> Self.Item?
}

pub trait Ord: Eq + PartialOrd {               // supertraits
    fn cmp(self, other: Self) -> Ordering
}
```

- A trait declares methods (with optional default bodies), associated types
  and associated constants.
- `Self` is the implementing type.
- A bound on a trait implies its supertraits, with the bound's arguments
  substituted: given `trait B[X]: A[X]`, `T: B[i64]` implies `T: A[i64]`.
  A trait may not be its own supertrait, directly or through others (E0717).
- Associated types are referenced as `Self.Item` or `T.Item`. An impl gives
  each of the trait's associated types (`type Item = i32`; a missing one is
  E0711, one the trait does not declare is E0712).
- A trait may bound its associated types: `type Iter: Iterator[Item =
  Self.Item]`. The type an impl gives must satisfy each bound, with `Self`
  and the trait's associated types read as the impl's (E0703).
- A bound may fix an associated type: `I: Iterator[Item = i64]`. A bound
  that leaves it open (`I: Iterator`) makes `I.Item` an unknown type in
  the item's body; at a call it is the argument type's `Item`.

## 8.6 Implementations [trait.impl] [core]

```andlang
impl Shape for Circle {
    fn area(self) -> f64 { 3.141592653589793 * self.r * self.r }
}

impl[T: Display] Display for List[T] { ... }
```

- Every method without a default must be implemented (E0711); extra items
  are errors (E0712).
- An implemented method must have the trait method's signature after
  substituting the impl's type and trait arguments. Its generic parameters,
  receiver, parameter modes and types, and result type must match. Bounds on
  its own generic parameters may be weaker than the trait's bounds, but may
  not add requirements (E0716).
- The implementing type must also implement each of the trait's supertraits,
  with the impl's trait arguments substituted and under the impl's own
  bounds (E0703). A derived impl follows the same rule.
- **Coherence (orphan rule)**: an `impl Trait for Type` must be in the
  package that defines `Trait` or the package that defines `Type` (E0713).
- **No overlap**: two impls that could apply to the same type are an error
  (E0714). There is no specialization.
- Impls are global within a program: if an impl exists, it applies
  everywhere (no scoped instances).

## 8.7 Using trait methods [trait.scope] [core]

A trait's methods are callable with method syntax only where the trait is in
scope (imported, defined in the module, or in the prelude). They can always
be called with path syntax: `Display.fmt(x, mut f)`.

## 8.8 Trait objects [trait.dyn] [full]

`dyn Trait` is a dynamically sized type for dynamic dispatch. It is used
behind a pointer: `Box[dyn Trait]`, `Rc[dyn Trait]`, `ref dyn Trait`.

- A trait is **object-safe** if its methods have a `self` receiver and do
  not mention `Self` except as the receiver, and have no generic parameters.
- Dynamic dispatch is always written (`dyn`); it is never implicit.

## 8.9 `impl Trait` [trait.impl_trait] [full]

- In parameter position, `x: impl Display` is shorthand for an anonymous
  generic parameter.
- In return position, `-> impl Iterator[Item = u8]` is an opaque type: the
  caller sees only the bound. The concrete type is part of the interface hash
  but not visible to the caller.

## 8.10 Derives [trait.derive] [core]

`@derive(Eq, PartialEq, Ord, PartialOrd, Hash, Clone, Debug, Default)` on a
struct or enum generates the standard implementations field-by-field in
declaration order. In the core profile, the derivable traits are exactly
this built-in list. **[full]** User-defined derives are `comptime`
functions ([ct.derive]).

- Every field (every payload field, for an enum) must implement the derived
  trait (E0715). A generic type's derived impl bounds each type parameter by
  the trait: `@derive(Clone) struct Pair[A, B]` gives
  `impl[A: Clone, B: Clone] Clone for Pair[A, B]`.
- `PartialEq`/`Eq`: equal if the fields are pairwise equal; for an enum, the
  same variant with equal payloads.
- `PartialOrd`/`Ord`: lexicographic by field; for an enum, variants in
  declaration order, then payloads.
- `Clone`: clones each field.
- `Default`: the default of each field. For an enum, the first variant,
  which must have no payload (E0715 otherwise).
- `Debug`: the type's syntax with the fields' `Debug` forms:
  `Point { x: 1, y: 2 }`, `Meters(1.5)`, `Origin`, and for enum variants
  `Empty`, `Circle(1.5)`, `Rect(w: 2, h: 3)`.
- `Hash` feeds the fields to the hasher in declaration order (for an enum,
  the variant index first).

## 8.11 Auto traits [trait.auto] [full]

`Send` and `Sync` ([conc.send]) are implemented automatically for types whose
fields all implement them. `unsafe impl Send for T` asserts it manually.

`Unscoped` ([own.scoped.types]) is implemented by every type that is not
scoped; it is the bound used by containers that must not hold borrows.
**[core]** `Unscoped` is checked in the core profile even though user-written
auto-trait bounds are full.

`Pod` ([hw.layout]) is implemented by `copy` types with no pointers, no
scoped parts and no uninitialized padding.

## 8.12 Built-in traits [trait.builtin] [core]

These traits have language meaning:

| Trait | Meaning |
|---|---|
| `Drop` | destructor ([own.drop]) |
| `Clone` | explicit deep copy, `.clone()` |
| `PartialEq`, `Eq` | `==`, `!=` |
| `PartialOrd`, `Ord` | `<`, `>`, `<=`, `>=` |
| `Hash` | hashing for `Map`, `Set` |
| `Display`, `Debug` | interpolation `{x}`, `{x:?}` |
| `Default` | `T.default()` |
| `From`, `Into` | conversions used by `?` ([expr.try]) |
| `Iterable`, `Iterator` | `for` loops ([trait.iter]) |
| `Fn`, `FnMut`, `FnOnce` | callables ([full]) |
| `Send`, `Sync` | thread safety ([full]) |
| `Add`, `Sub`, ... `Index` | operators ([full]) |

## 8.13 Iteration protocol [trait.iter] [core]

```andlang
pub trait Iterator {
    type Item
    fn next(mut self) -> Self.Item?
}

pub trait Iterable {
    type Item
    type Iter: Iterator[Item = Self.Item]
    fn iter(self) -> Self.Iter          // usually a scoped type borrowing self
}
```

`for x in coll { body }` desugars to:

```andlang
{
    var it = coll.iter()
    while it.next() is Some(x) { body }
}
```

`for x in mut coll` uses `IterableMut.iter_mut(mut self)`, and
`for x in take coll` uses `IntoIterator.into_iter(take self)`.

**[full]** Generators (`gen fn`) produce iterators without writing a struct.

## 8.14 Lazy iteration (proposed) [trait.adapters] [full]

Proposed extension to [trait.iter]. Calling map or filter on an iterator
creates a lazy adapter. Existing list and slice map calls and list filter
remain eager. A pull evaluates upstream in order only until it can yield
one item or report exhaustion. No adapter reads ahead past a satisfied
request. Dropping the chain makes no further pulls.

Start with map, filter, enumerate, zip and ordered fold. A fold threads
its initial value left to right and returns it unchanged for empty input.
Add filter_map, chain, skip, take_n (the word take is reserved), scan
and reduce next. A stateful scan advances state once per consumed item
and stops at its first absent output. An unseeded reduce starts with the
first element and returns None for an empty source. For general iterator
zip, pull left first, then right. If right ends, the last left item may
already have been consumed. Strict zip in [std.array_ops] requires slices.

A chain borrowing a source or environment remains scoped to all such
origins. [expr.closure] still prohibits escaping a borrowed callback.
Consumption, short circuit and destruction follow [own.drop]. Intermediate
collections require explicit materialization. See [the evaluation
plan](../../evals/performance.md).
