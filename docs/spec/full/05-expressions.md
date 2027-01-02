# 5. Expressions and statements

## 5.1 Evaluation order [expr.order] [core]

Operands, arguments, struct literal fields and array elements are evaluated
left to right, exactly once. The receiver of a method call is evaluated
before its arguments. In an assignment `place = value`, `value` is evaluated
first, then the place.

## 5.2 Blocks [expr.block] [core]

`{ stmts; expr }` evaluates statements in order and has the value of its
final expression, or `()` if there is none. A block introduces a scope;
values owned by bindings in the scope are destroyed at its end in reverse
declaration order ([own.drop]).

## 5.3 Bindings [stmt.bind] [core]

```andlang
const x = 5                 // immutable binding
var count: usize = 0        // mutable binding
const (a, b) = pair         // destructuring with an irrefutable pattern
var total: i64              // declared, assigned later
const Some(user) = find(id) else { return Err(.NotFound) }   // const-else
```

- Inside a block, `const` declares an **immutable binding** whose value may
  be computed at run time. At module level, `const` declares a
  compile-time constant ([items.const]). This follows Zig, which uses
  `const`/`var` the same way.
- `const` bindings cannot be assigned or mutably borrowed after
  initialization (E0503). `var` bindings can.
- A `var` binding declared without an initializer must be definitely
  assigned before every use (E0510). Its type may come from the later
  assignment. A `const` binding needs an initializer (E0503).
- Definite assignment follows control flow: after `if`/`else`, a binding
  is assigned if it is assigned in both branches (a diverging branch counts
  as assigning everything); assignments in the right operand of `&&`/`||`
  do not count.
- Shadowing is allowed: `const x = x.trim()` introduces a new binding.
- **const-else**: if the refutable pattern does not match, the `else` block
  runs; it must diverge (have type `Never`) (E0520).

### 5.3.1 Expression statements [stmt.expr] [core]

An expression followed by `;` or a line break is a statement; its value is
discarded. In a block, the final expression statement without `;` is the
block's value ([expr.block]). A block whose statements diverge (a statement
of type `Never`) has type `Never`.

A block whose own type is `()` discards a final value as if it ended with
`;` (D024). These blocks are:

- loop bodies;
- the block of an `if` without `else`;
- `defer` bodies;
- block statements;
- the body of a function declared without `->` or with `-> ()`;
- the body of a closure with no explicit result annotation whose expected
  type returns `()` before the body is checked. An expression body then
  means `=> { expr; }`. An explicit result annotation still requires the
  body to match it.

The `;` is inserted after the whole final expression, never inside the
branches of an `if` or `match`; branches of different types are still an
error. A closure whose result type is inferred, a function whose generic
result is `()`, and a block that is only expected to have type `()` (as in
`const u: () = { f() }`) keep the ordinary rule. The value is dropped when
the inserted statement ends, before the block's `defer`s run
([own.drop]). A discarded `Result` is a warning (W1001). When a function
declared without `->` discards a literal, an operator, a name, a field or
index, or a constructor, the hint W0501 says that declaring the type would
return it.

```andlang
fn record(mut seen: Set[i64], x: i64) {
    seen.insert(x)          // the `bool` is discarded
}

fn area(r: f64) {
    3.14 * r * r            // W0501: to return it, declare `-> f64`
}
```

## 5.4 Local borrows [stmt.ref] [core]

```andlang
ref first = names[0]            // read-only borrow of an element
mut ref slot = table[key]       // exclusive borrow
slot.count += 1
```

A `ref` binding names a borrow of a place without copying or moving it. It
follows [own.ref]: it cannot outlive the place, cannot be returned except
as a derived borrow, and while a `mut ref` is live the place cannot be used
by any other path.

## 5.5 Assignment [stmt.assign] [core]

`place = expr`, and compound assignments `place op= expr`. A place is a
`var` binding, a field of a place, an index into a place, a `mut ref`
binding, a dereferenced `*mut T` (unsafe), or a `static mut` (unsafe).
Assigning to a place destroys its previous value first (after evaluating the
new value). Assignment is a statement and has no value.

## 5.6 Operators [expr.op] [core]

- Arithmetic, comparison and bitwise operators are defined on primitive
  types as in [types.int] and [types.float].
- `==` and `!=` require `PartialEq`; `<`, `>`, `<=`, `>=` require
  `PartialOrd`. They are defined for primitives, `str`, `String`, tuples,
  arrays, slices, `Option` and `Result` of comparable types, and any type
  that derives or implements the traits. A `String` and a `str` compare with
  each other by contents (`name == "main"`); strings order by their bytes.
- **[full]** User types may implement `Add`, `Sub`, `Mul`, `Div`, `Rem`,
  `Neg`, `BitAnd`, `BitOr`, `BitXor`, `Shl`, `Shr`, `Not` and `Index`. The
  core profile allows operators only on primitive and standard library
  types.
- Operands of a binary operator must have the same type (no implicit
  promotion), except shift counts, which may be any integer type.

## 5.7 Calls [expr.call] [core]

- Arguments to `mut` parameters must be marked at the call site:
  `sort(mut names)`, `read_into(mut buf[..])`. A missing or extra `mut`
  marker is an error (E0504). Method receivers are never marked.
- Arguments to `take` parameters move the value (or copy it, for copy
  types). There is no call-site marker; a moved variable cannot be used
  afterward ([own.move]).
- Arguments to borrowed parameters are borrowed for the duration of the
  call. Temporaries are allowed: `print_len(make_string())`.
- Arguments may be labeled with parameter names ([items.fn]).

## 5.8 Method calls and field access [expr.method] [core]

`x.f` is a field access if `x`'s type has a field `f` visible here.
`x.m(args)` calls method `m`: inherent methods are found first, then trait
methods from traits in scope ([trait.scope]). Ambiguity between two traits is
an error (E0720); disambiguate with `Trait.m(x, args)`.

The receiver is borrowed, mutably borrowed or moved according to the
method's `self` mode. If `x` is `Box[T]`, `Rc[T]`, or `ref T`, method lookup
continues through the pointer (auto-deref); this is the only implicit
dereference in the language.

## 5.9 Indexing [expr.index] [core]

`a[i]` on arrays, slices, `List` and `Map` (and types implementing `Index`,
[full]). Out-of-bounds indexing panics. `a[i]` is a place: it can be
assigned to (`a[i] = v`) if `a` is mutable, and borrowed. Reading a non-copy
element by value requires moving it out, which is not allowed through an
index (E0530); use `ref x = a[i]`, `a[i].clone()`, `a.take_out(i)` or
`a.swap(i, j)`.

`Map[K, V]` indexing panics if the key is absent; use `m.get(k)` for `V?`
borrowed access.

## 5.10 Ranges [expr.range] [core]

`a..b` (half-open), `a..=b` (inclusive), `a..`, `..b`, `..=b`, `..`. Ranges
of integers are iterable. Ranges are values of the standard types `Range`,
`RangeInclusive`, `RangeFrom`, `RangeTo`, `RangeFull`.

## 5.11 `if` [expr.if] [core]

```andlang
const sign = if x < 0 { -1 } else if x == 0 { 0 } else { 1 }
```

The condition must be `bool` (no truthiness, E0440). Without `else`, the
type is `()`. With `else`, both branches must have the same type.

## 5.12 `is` pattern tests [expr.is] [core]

`expr is pattern` evaluates to `bool`. Bindings introduced by the pattern
are in scope where the test is known to be true:

```andlang
if token is .Ident(name) && name.len() > 3 {
    println("long identifier {name}")
}
while queue.pop() is Some(job) {
    run(job)
}
```

- Bindings are available in the rest of an `&&` chain, in the `then` block of
  `if`, and in the body of `while`.
- Bindings are not available after `||` or in `else` (E0310).

## 5.13 `match` [expr.match] [core]

```andlang
const name = match code {
    200 => "ok",
    301 | 302 => "redirect",
    400..=499 => "client error",
    c if c >= 500 => "server error",
    _ => "unknown",
}
```

- Arms are tried in order. Each arm may have a guard (`if cond`).
- Matching must be **exhaustive** (E0801). Unreachable arms are a warning
  (W0801).
- All arm bodies must have the same type.
- Matching a borrowed value binds borrows (or copies, for copy fields);
  matching an owned value moves the matched parts into the bindings
  ([own.pattern]).

## 5.14 Loops [expr.loop] [core]

```andlang
loop { ... }                         // infinite; `break value` gives its value
while cond { ... }
for x in items { ... }
for (i, x) in items.enumerate() { ... }
outer: for row in grid {
    for cell in row {
        if cell == target { break outer }
    }
}
```

- `loop` is an expression; its value is the value of `break expr`; every
  `break` of one `loop` gives the same type, and `break` alone gives `()`.
  A `loop` with no `break` has type `Never`. `while` and `for` have type
  `()` and their `break` takes no value (E0441).
- A loop body has type `()`. It discards a final value at the end of
  each iteration ([stmt.expr]).
- `for i in a..b` and `for i in a..=b` over integers: both bounds are
  evaluated once, before the first iteration. The range is empty if
  `a >= b` (`a > b` for `..=`). `i` is a new `const` binding in each
  iteration. Iterating up to the type's maximum (`0u8..=255`) does not
  overflow.
- Labels are identifiers followed by `:` before the loop. `break label` and
  `continue label` refer to the label. If a label and a variable share a
  name in scope, `break name` is an error (E0311).
- `for pat in expr` iterates using the `Iterable` protocol ([trait.iter]):
  - if `expr` is a borrowed place (`for x in list`), elements are borrowed;
  - `for x in take list` consumes the collection and elements are moved
    out;
  - `for x in mut list` iterates with exclusive access: `x` is a
    `mut ref` to each element, so `x.count += 1` updates the element in
    place. `list` must be a `var` or a `mut` parameter.
- Modifying a collection while iterating over it is rejected by the borrow
  rules (E0601).

## 5.15 `return`, `break`, `continue` [expr.jump] [core]

All three have type `Never`. `return` without a value returns `()`.
`break` and `continue` outside a loop are an error (E0442). An operand
(`return x`, `break x`, or a label) must start on the same line as the
keyword. `break name` refers to a label only if an enclosing loop has the
label `name`; otherwise `name` is the value being broken out with.

## 5.16 `?` propagation [expr.try] [core]

`expr?` on `Result[T, E]` evaluates to the `T` in `Ok`, or returns
`Err(From.from(e))` from the enclosing function. If the enclosing function
has the same error type, it returns `Err(e)` with `e` unchanged and calls no
conversion. On `T?` it evaluates to the `T` in `Some`, or returns `None`.
The enclosing function's return type must be compatible (E0450). `?` is not
allowed in `main` unless `main` returns `Result`.

For identical error types propagation passes the error through unchanged.
Otherwise the compiler resolves one direct implementation of the prelude
`From[E]` for the destination error type under [trait.impl]. Only the
failure arm calls its consuming `from` method, exactly once. There is no
conversion search through intermediate types. A missing conversion is
E0450. The current checker supports resolvable implementations under its
existing coherence rules. Use an explicit match for unresolved bounds.

## 5.17 Optional chaining [expr.optchain] [full]

`a?.b` and `a?.m()` on `T?`: `None` if `a` is `None`, else `Some(a.b)`.

## 5.18 Closures [expr.closure] [core]

```andlang
const doubled = nums.map(x => x * 2)
const total = nums.fold(0, (acc, x) => acc + x)
items.sort_by((a, b) -> Ordering => a.name.cmp(b.name))
const handler: Box[dyn Fn(Event)] = Box.new(take e => log.push(e))   // [full]
```

- A closure without `take` captures variables by borrow (shared or
  exclusive, as used) and is **non-escaping**: it has a `fn(...)` type
  ([types.fn]) and obeys the borrow rules. This is the core-profile closure.
- **[full]** A `take` closure moves its captured variables into itself. It
  owns its environment, implements `FnOnce` (and `Fn`/`FnMut` if its body
  allows), and can be boxed and stored.
- Closures cannot be generic. Parameter types are inferred from the expected
  type or annotated.
- Each closure does not create a new generic instantiation of the function
  it is passed to: non-escaping closure parameters are passed as a
  (code pointer, environment pointer) pair ([abi.closure]), unless the
  callee is `@inline`.

## 5.19 Struct and enum construction [expr.construct] [core]

See [items.struct] and [items.enum]. Tuple structs and payload variants are
constructed by calling their name: `Meters(3.0)`, `.Ident(name)`.

## 5.20 String interpolation [expr.interp] [core]

`"x = {x}"` is equivalent to building a `String` with `std.fmt` by calling
`Display.fmt` on each interpolated expression (or `Debug.fmt` for
`{x:?}`). Interpolated expressions are evaluated left to right.

## 5.21 `defer` [stmt.defer] [core]

`defer expr` or `defer { ... }` schedules code to run when the enclosing
block exits by any path (normal end, `return`, `break`, `continue`, `?`).
Deferred code runs in reverse order of registration, before the block's
local values are destroyed. Deferred code does not run on panic (panics
abort). A deferred block cannot `return`, `break` or `continue` out of
itself (E0460).

## 5.22 `unsafe` blocks [expr.unsafe] [core]

`unsafe { ... }` permits the operations listed in [unsafe.ops]. It has the
value of its block.

## 5.23 `comptime` blocks [expr.comptime] [full]

`comptime { ... }` evaluates its block at compile time; see
[`13-comptime.md`](13-comptime.md).
