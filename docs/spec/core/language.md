# Andlang core language reference

A compact, self-contained description of the core profile (v0.1). It is
written to be given to a person or an LLM before they write Andlang code.
Labels in brackets point to the normative rules in
[`../full/`](../full/README.md).

## 1. Files and statements

- Source files are UTF-8 with extension `.and`. Each file is a module.
- Statements end at a line break; no semicolons are needed. A line that
  starts with a binary operator (other than `-` or `*`), `.`, `)`, `]`,
  `}`, `=>` or `else` continues the previous line. [lex.semi]
- Comments: `//`, nested `/* */`, doc comments `///` and `//!`.

```andlang
fn main() {
    println("Hello, world!")
}
```

## 2. Bindings and basic types

```andlang
const x = 42                  // immutable, inferred i64
var n: u32 = 0              // mutable
const pi = 3.14159            // f64
const ok: bool = true
const c = 'λ'                 // char (Unicode scalar)
const s = "text"              // str (borrowed, static)
const owned = String.from("text")
const name = "Ada"
const msg = "hello {name}, {1 + 2}"   // interpolation produces String
```

- Integer types `i8 i16 i32 i64 u8 u16 u32 u64 isize usize`; floats
  `f32 f64`. Unsuffixed literals default to `i64` / `f64`.
- **Overflow panics** in every build. Use `a.wrapping_add(b)`,
  `a.checked_add(b)` (returns `T?`), `a.saturating_add(b)` to opt out.
  [types.int.overflow]
- No implicit conversions. `x as i64` (lossless only), `x as? u8`
  (returns `u8?`; not yet in stage0), `x as! u8` (truncating).
  `xs.len()` is a `usize`: `xs.len() as! i64`. [types.conv]
- Integer methods: `abs`, `pow`, `min`, `max`, `count_ones`,
  `leading_zeros`, `trailing_zeros`, `to_string`, and the `wrapping_`,
  `checked_` and `saturating_` forms of `add`, `sub` and `mul`. `char`
  methods: `is_alphabetic`, `is_numeric`, `is_alphanumeric`,
  `is_whitespace`, `is_ascii`, `is_ascii_digit`, `is_ascii_alphabetic`,
  `to_ascii_lowercase`, `to_ascii_uppercase`, `to_digit(radix)` (a `u32?`),
  `len_utf8`. There is no `rem_euclid`, `to_upper` or `is_lowercase`.
- `const`-bound values cannot be reassigned or mutated; `var` can.

## 3. Functions

```andlang
fn add(a: i64, b: i64) -> i64 {
    a + b                       // last expression is the result
}

fn greet(name: str) {           // no `->` means returns ()
    println("hi {name}")
}

fn connect(host: str, port: u16) -> Result[Conn, io.Error] { ... }
const c = connect(host: "localhost", port: 8080)?   // optional argument labels
```

- All parameter and return types are written. No overloading. No default
  arguments.

### Parameter modes [own.param]

| Declaration | Meaning | Call |
|---|---|---|
| `x: T` | borrow, read-only, for the call | `f(x)` |
| `mut x: T` | exclusive borrow, may modify in place | `f(mut x)` (marker required) |
| `take x: T` | ownership moves into the function | `f(take x)` for a named place of a non-copy type (marker required); `f(x)` for a copy, `f(make())` for a temporary |

```andlang
fn total(xs: [i64]) -> i64 { ... }            // borrows a slice view
fn push_twice(mut xs: List[i64], v: i64) { xs.push(v); xs.push(v) }
fn consume(take s: String) -> usize { s.len() }

var v = List[i64].new()
push_twice(mut v, 7)
const t = total(v[..])
const name = String.from("ada")
const n = consume(take name)   // name is unusable from here on
```

## 4. Structs, enums, methods

```andlang
copy struct Point { x: f64, y: f64 }     // `copy`: duplicated on use

struct User {                            // move type
    name: String,
    admin: bool = false,                 // default
}

struct Meters(f64)                       // tuple struct

enum Token {
    Ident(String),
    Int(i64),
    Punct(char),
    Eof,
}

enum Shape {
    Circle(center: Point, radius: f64),  // named payload fields
    Rect(min: Point, max: Point),
}

copy enum Color: u8 { Red = 1, Green = 2, Blue = 4 }

impl Point {
    pub fn new(x: f64, y: f64) -> Point { Point { x, y } }   // Point.new(1.0, 2.0)
    pub fn len(self) -> f64 { (self.x * self.x + self.y * self.y).sqrt() }
    pub fn scale(mut self, k: f64) { self.x *= k; self.y *= k }
}

var p = Point.new(3.0, 4.0)
p.scale(2.0)                    // receiver is never marked `mut`
const u = User { name: String.from("ada") }
const t = Token.Ident(String.from("x"))
const s: Shape = .Circle(center: p, radius: 1.0)   // `.Variant` when type is known
```

## 5. Control flow

```andlang
const sign = if x < 0 { -1 } else if x == 0 { 0 } else { 1 }

while i < n { i += 1 }

const found = loop {
    if done() { break true }
}

for i in 0..10 { ... }          // 0 to 9
for i in 0..=10 { ... }         // 0 to 10
for x in items { ... }          // x borrows each element
for x in mut items { x.count += 1 }    // x is a `mut ref` to each element
for x in take items { ... }     // consumes items, x owns each element
for (i, x) in items.enumerate() { ... }

outer: for row in grid {
    for cell in row {
        if cell == 0 { continue outer }
    }
}

defer file.close()              // runs when the enclosing block exits
```

Conditions must be `bool`. Assignment is a statement (`x = y = 1` is an
error). A block's last expression is its value, and a loop body must be
`()`: when the last line of a body is a call whose result is not needed,
write `const _ = seen.insert(x)` or end the line with `;`.

## 6. Pattern matching

```andlang
match token {
    .Ident(name) if name == "fn" => keyword(),
    .Ident(name) => ident(name),
    .Int(0) => zero(),
    .Int(n @ 1..=9) => digit(n),
    .Int(n) => number(n),
    .Punct('(' | ')') => paren(),
    .Punct(c) => punct(c),
    .Eof => end(),
}

if result is Ok(value) && value > 10 { ... }
while stack.pop() is Some(top) { ... }

const Some(user) = find(id) else { return Err(.NotFound) }
const (a, b) = pair
const Point { x, y } = p
match bytes { [] => 0, [first, ..] => first }
```

Matches must be exhaustive. Matching a borrowed value binds borrows (or
copies of copy fields); to move out of a binding you own, write
`match take x`.

## 7. Option, Result and errors

```andlang
fn find(users: [User], name: str) -> ref User? {   // borrows from users
    for u in users {
        if u.name == name { return Some(u) }
    }
    None
}

fn parse_port(s: str) -> Result[u16, ParseError] {
    const n = s.parse[u32]()?                    // `?` returns Err early
    if n > 65535 { return Err(.OutOfRange(n)) }
    Ok(n as! u16)
}
```

- `T?` means `Option[T]` (`Some(x)` / `None`). A `T` value is accepted where
  `T?` is expected.
- `Result[T, E]` (`Ok(x)` / `Err(e)`). `?` propagates, converting errors with
  `From`.
- **Panics** (bugs) abort the process with exit code 101: `panic("...")`,
  `assert(cond)`, overflow, out-of-bounds index, `unwrap()` on `None`/`Err`.
  Panics cannot be caught and destructors do not run.
- `fn main() -> Result[(), E]` prints the error and exits with 1 on `Err`.

## 8. Ownership and borrowing [own.*]

1. Every value has one owner. When the owner's scope ends, the value is
   destroyed (`Drop` runs; locals in reverse order).
2. Non-`copy` values **move** when used by value: assigned, returned,
   passed to a `take` parameter, stored in a struct or collection. A moved
   variable cannot be used until reassigned. Passing a named place to a
   `take` parameter is written `f(take x)`, `xs.push(take item)`; a method
   receiver is not marked (`opt.unwrap()`).
3. **Borrows are second-class.** A borrow (a borrowed/`mut` parameter, a
   `ref` binding, a slice `[T]`, a `str`, a closure, a `scoped` value) can be
   passed, bound locally, returned, and kept inside other **scoped** values.
   A type holding a borrow is scoped: `List[str]`, `Map[str, usize]` and
   `List[Token]` (with `Token` scoped) are fine as locals, parameters and
   returns, which gives zero-copy parsing. Scoped values are **never stored**
   in an ordinary struct, a `Box`, or a global; store owned values
   (`String`, `List[T]`) or arena handles (`Id[T]`) there instead.
4. A function returning a borrow (`-> ref T`, `-> str`, `-> [T]`,
   `-> ref T?`) returns something borrowed from `self` if it has one,
   otherwise from its borrowed parameters.
5. At any time a value has either many readers or one writer. (Specified
   now, checked by the compiler from v0.2.)
6. The compiler never inserts reference counting or copies. Use `.clone()`
   explicitly.

```andlang
ref first = names[0]            // borrow an element without copying
mut ref entry = table[key]      // exclusive borrow
entry.hits += 1

const a = String.from("x")
const b = a                       // move
// println(a)                   // error E0505: use of moved value
const c = b.clone()               // explicit copy

scoped struct Token {           // may hold borrows; is itself a borrow
    kind: Kind,
    text: str,
}

fn tokenize(src: str) -> List[Token] {     // scoped list, borrows from src
    var out = List[Token].new()
    // ... out.push(Token { kind: .Ident, text: src[start..end] })
    out
}
```

## 9. Arrays, slices, strings, collections

```andlang
const a: [i32; 4] = [1, 2, 3, 4]
const zeros = [0u8; 256]
const view: [i32] = a[1..3]       // slice view, panics if out of range
const n = view.len()              // usize

var list = List[String].new()
list.push(String.from("a"))
const first: ref String? = list.first()

var counts = Map[String, i64].new()
counts.insert(String.from("a"), 1)
if counts.get("a") is Some(c) { ... }
for (k, v) in counts { ... }    // insertion order

var b = Box.new(Node { value: 1, next: None })
```

- `str` is a borrowed UTF-8 view; `String` is owned. Strings cannot be
  indexed by integer; use `.bytes()`, `.chars()` or byte-range slices.
  The pieces of a string (`.chars()`, `.bytes()`, `.char_indices()`,
  `.split(sep)`, `.lines()`) are iterated with `for`; stage0 does not yet
  allow them elsewhere, so collect them into a `List` in the loop.
- `Map` and `Set` iterate in insertion order (deterministic output).
- Graph-like data uses `Arena[T]` and copyable `Id[T]` handles.

## 10. Generics and traits

```andlang
fn largest[T: Ord](items: [T]) -> ref T? {
    var best: ref T? = None
    for x in items {
        if best is Some(b) && b >= x { continue }
        best = Some(x)
    }
    best
}

trait Describe {
    fn describe(self) -> String
    fn shout(self) -> String { self.describe().to_upper() }   // default
}

@derive(Eq, PartialEq, Hash, Clone, Debug)
struct Key { id: u64, tag: String }

impl Describe for Key {
    fn describe(self) -> String { "key {self.id}" }
}

const k = largest[i64](nums[..])  // explicit generic args when needed
const empty = List[Key].new()
```

- The examples use v0.1 brackets. From v0.2, write `fn largest<T: Ord>` and
  `largest<i64>(nums[..])`. Indexing and slices keep `[ ]`. See
  [the ambiguity rule](../full/02-grammar.md#generic-arguments-in-expressions-v02-d026).
  Bounds go inline or in `where` clauses.
- Generic bodies are checked once against their bounds.
- `impl Trait for Type` must live in the trait's or the type's package.
- Iteration: implement `Iterable` (returning a `scoped` iterator) and
  `Iterator` (`fn next(mut self) -> Self.Item?`).

## 11. Closures (non-escaping)

```andlang
const evens = nums.filter(x => x % 2 == 0)
const sum = nums.fold(0, (acc, x) => acc + x)
names.sort_by((a, b) => a.len().cmp(b.len()))
```

Closures borrow what they capture and cannot be stored or returned. Their
types are written `fn(A, B) -> R`.

## 12. Modules and packages

```andlang
// src/main.and
import std.fs
import std.collections.{Map}
import self.lexer.{Lexer, Token}      // src/lexer.and in this package

pub fn api() { }      // visible to other packages
pkg fn helper() { }   // visible within this package
fn private() { }      // visible within this file
```

`andlang.toml`:

```toml
[package]
name = "andc"
version = "0.1.0"
edition = "2027"

[dependencies]
support = { path = "../support" }
```

## 13. Unsafe and C interop

```andlang
extern "C" {
    fn write(fd: i32, buf: *u8, n: usize) -> isize
}

fn raw_print(s: str) {
    // SAFETY: s is valid UTF-8 for s.len() bytes.
    unsafe { write(1, s.as_ptr(), s.len()) }
}

@repr(C)
copy struct Pair { a: i32, b: i32 }

@export("andlang_sum")
pub extern "C" fn sum(a: i32, b: i32) -> i32 { a + b }
```

Raw pointers `*T` / `*mut T`; dereferencing them, calling foreign
functions and touching `static mut` require `unsafe`.

## 13a. Contracts

```andlang
pub fn binary_search(xs: [i64], key: i64) -> usize?
    requires is_sorted(xs)
    ensures match result { Some(i) => xs[i] == key, None => !xs.contains(key) }
{ ... }

pub struct Range { lo: i64, hi: i64 }
    invariant lo <= hi

pub unsafe fn get_unchecked[T](xs: [T], i: usize) -> ref T
    requires(safety) i < xs.len()
{ ... }

pure fn is_sorted(xs: [i64]) -> bool { ... }
```

- `requires` is the caller's obligation, `ensures` the function's
  guarantee (`result` is the return value, `old(e)` is `e` on entry),
  `invariant` holds whenever a value is visible outside its module.
- Contracts may call only `pure fn`s (no `mut`/`take` params, no I/O, no
  `unsafe`).
- Every `pub unsafe fn` states its safety condition with
  `requires(safety)` (or `@safety_doc_only("why")`).
- By default, debug and test builds check all contracts and release builds
  check only `requires(safety)`. A failure panics with the contract text.
- `assert(cond)` is always checked. `debug_assert(cond)` runs only in
  [all-contracts mode](../full/19-contracts.md#195-checking-modes-contractcheck-core),
  including when `--contracts=all` overrides the release default.

## 14. Tests

```andlang
@test
fn adds() {
    assert_eq(add(2, 2), 4)
}

@test(should_panic)
fn overflow_panics() {
    var x: u8 = 255
    x += 1
}
```

Run with `andlang test`.

## 15. Not in the core profile

Operator overloading on user types, `take` closures, `dyn Trait`,
`impl Trait`, `Rc`/`Arc`, `comptime` functions, const generics, threads,
async, `?.`, `import c "header.h"`, git dependencies, `i128`/`u128`.
