# 4. Declarations and items

## 4.1 Items and scope [items.scope] [core]

Items are declared at module level (or inside a block, where they are
visible only in that block). Items are: functions, structs, enums, traits,
impls, constants, statics, type aliases and extern blocks.

- Module-level items are visible throughout their module regardless of
  declaration order.
- Two items in the same namespace with the same name in one module are an
  error (E0301). Types and values have separate namespaces: a struct `Point`
  and a function `point` coexist; a struct `Point` and a function `Point`
  do not, because tuple-struct constructors live in the value namespace.
- Items declared inside a function body cannot capture local variables.

## 4.2 Visibility [items.vis] [core]

| Modifier | Visible to |
|---|---|
| (none) | the declaring module (file) only |
| `pkg` | every module of the same package |
| `pub` | everything, including other packages; part of the package interface |

- Fields and methods have their own visibility. A `pub` struct with private
  fields cannot be constructed with a struct literal outside its module.
- A `pub` item's signature must not mention less-visible types (E0302).

## 4.3 Functions [items.fn] [core]

```andlang
pub fn clamp(x: i64, lo: i64, hi: i64) -> i64 {
    if x < lo { return lo }
    if x > hi { return hi }
    x
}
```

- Every parameter and the return type are written explicitly. Omitting
  `->` means the return type is `()`.
- The body's final expression (with no terminator) is the return value,
  except that a function declared without `->` or with `-> ()` discards
  it ([stmt.expr]). `return expr` returns early.
- Parameter modes ([own.param]): none (borrow, read-only), `mut` (exclusive
  borrow), `take` (ownership transferred).
- There is no overloading: one name, one function per scope (E0301).
- Parameters can be given default values only through separate functions or
  builder structs. **No default arguments.**
- Named arguments: any argument may be labeled with the parameter name,
  `connect(host: "a", port: 80)`. Labels must match and must be in order
  (E0430); labeled and unlabeled arguments may be mixed
  (`clamp(x, lo: 0, hi: 9)`).
- A function returning `T` other than `()` whose body can reach its end
  without a value is an error (E0401). Functions may call each other in any
  order, including mutual recursion.
- `main` is the program entry point. It has signature `fn main()` or
  `fn main() -> Result[(), E]` where `E: Display`. Returning `Err(e)` prints
  `e` to stderr and exits with status 1.

## 4.4 Structs [items.struct] [core]

```andlang
pub copy struct Point {
    pub x: f64,
    pub y: f64,
}

pub struct User {
    pub name: String,
    pub email: String,
    pub admin: bool = false,     // field default
}

struct Meters(f64)              // tuple struct
struct Marker                   // unit struct
```

- `copy struct` declares a copy type; every field must be copy (E0501).
  A `copy` type cannot implement `Drop` (E0502).
- Field defaults are constant expressions ([full] for non-constant defaults
  evaluated at construction). Fields with defaults may be omitted in struct
  literals.
- Struct literal: `User { name: n, email: e }`; field shorthand
  `User { name, email }`; update syntax `User { admin: true, ..other }`
  (moves the remaining fields out of `other`).
- `scoped struct` declares a type that may hold borrows ([own.scoped]).

## 4.5 Enums [items.enum] [core]

```andlang
pub enum Token {
    Ident(String),
    Int(i64),
    Op(char),
    Eof,
}

enum Shape {
    Circle(center: Point, radius: f64),   // named payload fields
    Rect(min: Point, max: Point),
}

copy enum Color: u8 {                     // explicit tag type
    Red = 1,
    Green = 2,
    Blue = 4,
}
```

- Variants are referenced as `Token.Ident(...)`, or `.Ident(...)` when the
  enum type is known from context.
- Named payload fields can be constructed positionally or by name, and
  matched either way.
- An enum with an explicit tag type and no payloads ("C-like") supports
  `as` conversion to its tag type and `Color.from_tag(x)` returning
  `Color?`.
- Tag values: in a C-like enum a variant may give its tag as a constant
  expression (`Red = 1`); a variant without one has the previous variant's
  tag plus one, and the first has 0. Tags must be distinct (E0413) and fit
  the tag type (E0105). An explicit tag value needs an explicit tag type
  and no payloads in the enum (E0414).
- A `copy enum` needs every payload field to be copy (E0501).
- Recursive enums need indirection: `Box[Expr]`, `List[Expr]` (E0411 if a
  type would have infinite size).

## 4.6 Methods and impl blocks [items.impl] [core]

```andlang
impl Point {
    pub fn new(x: f64, y: f64) -> Point { Point { x, y } }   // associated fn
    pub fn len(self) -> f64 { (self.x * self.x + self.y * self.y).sqrt() }
    pub fn scale(mut self, k: f64) { self.x *= k; self.y *= k }
    pub fn into_pair(take self) -> (f64, f64) { (self.x, self.y) }
}
```

- An inherent `impl` block must be in the same package as the type (E0710).
- `self` follows the parameter modes: `self` (borrow), `mut self`,
  `take self`. A function without a `self` parameter is an associated
  function, called as `Point.new(1.0, 2.0)`.
- Method calls auto-borrow the receiver: `p.scale(2.0)` borrows `p`
  mutably; `p` must be a `var` (E0503). Receivers are never marked `mut` at
  the call site.

## 4.7 Constants [items.const] [core]

At module level (or in an `impl` or `trait`), `const NAME: T = expr`
declares a compile-time constant. The type is required (E0404) and the
initializer is evaluated at compile time ([ct.const]). Constants may refer
to each other in any order. Each use of a constant is a fresh
copy of the value; the type must be copy or the constant must be used only
by borrow.

Inside a function body, `const` declares an immutable local binding instead
([stmt.bind]); its initializer may be any expression.

## 4.8 Statics [items.static] [core]

- `static NAME: T = expr`: a single immutable global, initialized at compile
  time, with a fixed address. `T` must be `Sync` ([conc.sync]).
- `static mut NAME: T = expr`: mutable global. Every read and write requires
  `unsafe` ([unsafe.ops]). Prefer atomics or `Shared[T]`.
- There is no lazy or run-time global initialization in the language;
  `std.sync.Lazy[T]` provides it as a library type ([full]).

## 4.9 Type aliases [items.alias] [core]

`type Name[T] = Type` introduces a transparent alias.

## 4.10 Extern blocks [items.extern] [core]

```andlang
extern "C" {
    fn strlen(s: *u8) -> usize
    fn write(fd: i32, buf: *u8, n: usize) -> isize
    static errno: i32
}
```

Declarations of foreign functions and statics. Calling them requires
`unsafe` unless the declaration is marked `@safe` ([ffi.extern]). See
[`12-unsafe-ffi.md`](12-unsafe-ffi.md).

## 4.11 Tests [items.test] [core]

```andlang
@test
fn parses_empty_input() {
    assert(parse("").is_ok())
}
```

`@test` functions take no parameters and return `()` or
`Result[(), E]`. They are compiled only by `andlang test`, and only
those of the package under test: a package it depends on is compiled as
`andlang build` compiles it, so that package's `@test` functions are not
compiled, run or counted, and are not an error.
The entry point of the test program is a generated harness, not `main`:
under `andlang test` the package's own `main` is an ordinary function,
which runs only if a test calls it.
`@test(should_panic)` expects a panic and is run in a subprocess.
