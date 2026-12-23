# The Andlang Language Specification (full)

Version: draft 0 (2026-11-27). This is the long-term specification of the
whole language. It will change; changes are recorded in
[`../../design/decisions.md`](../../design/decisions.md).

The subset implemented for v0.1 (self-hosting) is the **core profile**,
specified in [`../core/README.md`](../core/README.md). Every core-profile rule
is also a rule of the full language; the core profile only removes features.

A formal definition is required for every shipped feature. The
[proof coverage plan](../../roadmap/formal-plan.md) separately tracks
which properties a verifier can establish. Start with
[Verifying your programs](../../verification.md) for a working example.
Chapter 19 describes the guarantees programmers can express. Chapter 20
connects those guarantees to the meaning and compilation of the program.

## Chapters

| # | Chapter | Labels |
|---|---|---|
| 1 | [Lexical structure](01-lexical.md) | `lex.*` |
| 2 | [Grammar](02-grammar.md) | `gram.*` |
| 3 | [Types](03-types.md) | `types.*` |
| 4 | [Declarations and items](04-items.md) | `items.*` |
| 5 | [Expressions and statements](05-expressions.md) | `expr.*`, `stmt.*` |
| 6 | [Patterns](06-patterns.md) | `pat.*` |
| 7 | [Ownership, moves and borrowing](07-ownership.md) | `own.*` |
| 8 | [Generics and traits](08-generics-traits.md) | `gen.*`, `trait.*` |
| 9 | [Modules and packages](09-modules.md) | `mod.*`, `pkg.*` |
| 10 | [Errors and panics](10-errors.md) | `err.*` |
| 11 | [Memory management](11-memory.md) | `mem.*` |
| 12 | [Unsafe code, FFI and ABI](12-unsafe-ffi.md) | `unsafe.*`, `ffi.*`, `abi.*` |
| 13 | [Compile-time evaluation](13-comptime.md) | `ct.*` |
| 14 | [Concurrency](14-concurrency.md) | `conc.*` |
| 15 | [Attributes](15-attributes.md) | `attr.*` |
| 16 | [Standard library surface](16-stdlib.md) | `std.*` |
| 17 | [SIMD](17-simd.md) | `simd.*` |
| 18 | [GPU and hardware access](18-gpu-hardware.md) | `hw.*` |
| 19 | [Contracts and program verification](19-contracts.md) | `contract.*` |
| 20 | [Semantics and verification of the language](20-semantics.md) | `sem.*` |
| A | [Undefined behavior](A-undefined-behavior.md) | `ub.*` |

## Conventions

### Labels

Every normative section has a stable label in square brackets, for example
`[types.int.overflow]`. Labels never change meaning once published; a removed
rule keeps its label with a "removed" note. Conformance tests reference rules
by label (see [`../../evals/conformance.md`](../../evals/conformance.md)).

### Normative language

- **must** / **must not**: a requirement on programs or implementations.
- **error**: the implementation must reject the program with a diagnostic.
- **panic**: the program terminates at run time as described in
  [`10-errors.md`](10-errors.md).
- **implementation-defined**: the implementation chooses and documents.
- **unspecified**: the implementation chooses and need not document.
- **undefined behavior**: no requirements. Only reachable from `unsafe` code
  (see [`A-undefined-behavior.md`](A-undefined-behavior.md)).

### Profiles and status markers

Sections carry one of these markers:

- **[core]**: part of the core profile (v0.1).
- **[full]**: part of the full language, not in the core profile.
- **[experimental]**: specified so that other decisions can be checked
  against it; expected to change.

### Notation

Grammar productions use the EBNF in [`02-grammar.md`](02-grammar.md). Code
examples are non-normative unless they say otherwise.

## A taste of the language

```andlang
import std.io
import std.collections.{List, Map}

copy struct Point {
    x: f64,
    y: f64,
}

enum Shape {
    Circle(center: Point, radius: f64),
    Rect(min: Point, max: Point),
}

impl Shape {
    pub fn area(self) -> f64 {
        match self {
            .Circle(_, r) => 3.141592653589793 * r * r,
            .Rect(a, b) => (b.x - a.x) * (b.y - a.y),
        }
    }
}

fn largest(shapes: [Shape]) -> f64? {
    var best: f64? = None
    for s in shapes {
        const a = s.area()
        best = match best {
            Some(b) if b >= a => Some(b),
            _ => Some(a),
        }
    }
    return best
}

fn main() -> Result[(), io.Error] {
    var shapes = List[Shape].new()
    shapes.push(.Circle(Point { x: 0.0, y: 0.0 }, 2.0))
    shapes.push(.Rect(Point { x: 0.0, y: 0.0 }, Point { x: 3.0, y: 4.0 }))

    match largest(shapes[..]) {
        Some(a) => println("largest area: {a}"),
        None => println("no shapes"),
    }
    return Ok(())
}
```
