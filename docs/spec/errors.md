# Diagnostic code index

Every diagnostic the specification requires, with the rule it enforces.
Codes are stable: once assigned, a code is never reused for a different
error. Ranges are described in [`../design/tooling.md`](../design/tooling.md).

| Code | Meaning | Rule |
|---|---|---|
| E0001 | No `main` function in an executable package | [items.fn] |
| E0002 | C compiler not found or failed | driver |
| E0003 | Cannot read source file | driver |
| E0004 | `main` has the wrong signature (must be `fn main()`) | [items.fn] |
| E0005 | A library (`--lib`) exports no function | [ffi.lib] |
| E0101 | Source is not valid UTF-8 | [lex.source] |
| E0102 | Lone carriage return | [lex.source] |
| E0103 | Unterminated block comment | [lex.comment] |
| E0104 | Reserved keyword used as identifier | [lex.keyword] |
| E0105 | Integer literal out of range for its type | [lex.literal.int] |
| E0106 | Invalid escape sequence | [lex.literal.string] |
| E0107 | Unterminated string or character literal | [lex.literal] |
| E0108 | `let` used; Andlang uses `const` / `var` (machine-applicable fix) | [lex.keyword] |
| E0200 | Construct not yet supported by this compiler (stage0 only) | [own.staging] |
| E0201 | Assignment used as an expression | [stmt.assign] |
| E0203 | Unexpected token | [gram] |
| E0202 | Chained comparison | [gram.expr] |
| E0204 | Generic call parsed on a non-generic value; parenthesize intended comparisons (v0.2) | [gram.ambiguity] |
| E0301 | Duplicate item name | [items.scope] |
| E0302 | Public item exposes a less-visible type | [items.vis] |
| E0303 | Conflicting imported name | [mod.import] |
| E0304 | Cyclic package dependency | [mod.cycles] |
| E0305 | Unknown name | [mod.resolve] |
| E0306 | Name is not visible here | [items.vis] |
| E0310 | Pattern binding used where it may not be bound | [expr.is] |
| E0311 | Label name also names a variable in scope | [expr.loop] |
| E0401 | Mismatched types | [types.overview] |
| E0402 | Wrong number of arguments | [expr.call] |
| E0403 | No such field or method | [expr.method] |
| E0404 | Type annotation needed | [types.infer] |
| E0405 | Operator not defined for the operand type (for example `-` on an unsigned integer, `+` on `str`) | [expr.op] |
| E0410 | String indexed by integer | [types.string] |
| E0411 | Recursive type has infinite size | [items.enum], [items.struct] |
| E0412 | Field declared or given more than once | [items.struct] |
| E0413 | Two variants of an enum have the same tag value | [items.enum] |
| E0414 | Explicit tag value without a tag type, or in an enum with payloads | [items.enum] |
| E0420 | Lossy `as` conversion | [types.conv] |
| E0430 | Argument label does not match parameter | [items.fn] |
| E0440 | Condition is not `bool` | [expr.if] |
| E0441 | `break` with a value outside `loop` (`while` and `for` have type `()`) | [expr.loop] |
| E0442 | `break` or `continue` outside of a loop | [expr.jump] |
| E0450 | `?` used in a function with an incompatible return type | [expr.try] |
| E0460 | `return`/`break`/`continue` out of a `defer` block | [stmt.defer] |
| E0501 | `copy` type has a non-copy field | [items.struct] |
| E0502 | `copy` type implements `Drop` | [items.struct] |
| E0503 | Assignment to or mutable use of an immutable binding, or of a binding of the arm's own pattern in a `match` guard | [stmt.bind], [own.move] |
| E0504 | Missing or extra `mut` marker on an argument | [expr.call] |
| E0505 | Use of a moved value | [own.move] |
| E0506 | Use of a partially moved value | [own.move] |
| E0507 | A named place moved into a `take` parameter without `take` | [own.move.explicit] |
| E0510 | Use of a possibly uninitialized binding | [own.init] |
| E0511 | Missing field in struct literal | [own.init] |
| E0520 | `const ... else` block does not diverge | [stmt.bind] |
| E0530 | Move out of a borrowed place or index, or in a `match` guard of a value declared outside it | [own.move], [expr.index] |
| E0531 | `var` binding of a non-copy value from a borrowed place | [pat.bind] |
| E0532 | Partial move out of a type that implements `Drop` | [own.move] |
| E0601 | Exclusive borrow while other borrows are live | [own.excl] |
| E0602 | Shared borrow while an exclusive borrow is live | [own.excl] |
| E0603 | Move or assignment of a borrowed place | [own.excl] |
| E0604 | `mut ref` binding from a shared place | [pat.bind] |
| E0605 | Stage0 borrow checking exceeded its branch limit for an aggregate expression | [own.excl] |
| E0610 | Borrowed parameter stored beyond the call | [own.param] |
| E0611 | Scoped value stored in a non-scoped type, `Unscoped`-bounded container (`Box`, `Rc`, ...) or static | [own.ref.where] |
| E0612 | `mut ref` return derived from non-`mut` parameters | [own.ref.return] |
| E0613 | Returned borrow not derived from allowed parameters | [own.ref.return] |
| E0614 | Borrow stored in a binding outlives what it borrows (a temporary, or a local of an inner block) | [own.ref.where] |
| E0701 | Unused generic parameter | [gen.decl] |
| E0702 | Operation not provided by generic bounds | [gen.decl] |
| E0703 | Type does not implement a required trait (for example `Display` for `{x}` in a string) | [trait.impl] |
| E0710 | Inherent impl outside the type's package | [items.impl] |
| E0711 | Missing trait item in impl | [trait.impl] |
| E0712 | Item not in trait | [trait.impl] |
| E0713 | Orphan impl | [trait.impl] |
| E0714 | Overlapping impls | [trait.impl] |
| E0715 | Trait cannot be derived for this type (a field does not implement it, or an enum's first variant has a payload for `Default`) | [trait.derive] |
| E0716 | Impl method signature differs from its trait declaration | [trait.impl] |
| E0717 | Trait is its own supertrait | [trait.decl] |
| E0720 | Ambiguous method from multiple traits | [expr.method] |
| E0801 | Non-exhaustive match | [expr.match] |
| E0802 | Refutable pattern where irrefutable is required | [pat.refute] |
| E0810 | Or-pattern alternatives bind different names | [pat.forms] |
| E0811 | Float literal pattern | [pat.forms] |
| E0812 | Empty range pattern (`5..=1`, `3..3`) | [pat.forms] |
| E0813 | Struct or variant pattern does not mention every field (add `..`) | [pat.forms] |
| E0901 | Unsafe operation outside `unsafe` | [unsafe.ops] |
| E0910 | Non-FFI-safe type in `extern` signature | [ffi.extern] |
| E0920 | Unknown attribute | [attr] |
| E0921 | `@test` function with parameters, generics, or a result other than `()` or `Result[(), E]` | [items.test] |
| E0930 | SIMD lane index or swizzle out of range | [simd.ops] |
| E0931 | Call to a `@target_feature` function without matching features outside `unsafe` | [simd.target] |
| E0940 | Struct cannot satisfy its `@gpu_layout` rules without explicit padding | [hw.layout] |
| E0941 | Non-`Pod` type viewed as bytes | [hw.layout] |
| E0950 | Invalid inline assembly operand or option | [hw.asm] |
| E0960 | `@stable` ABI breaking change without a version bump | [abi.stable] |
| E1001 | Compile-time evaluation exceeded its step budget | [ct.limits] |
| E1002 | Evaluating a constant would panic (overflow, division by zero, bad shift) | [ct.const] |
| E1003 | A constant depends on itself | [ct.const] |
| E1004 | Not a constant expression | [ct.const] |

| Warning | Meaning | Rule |
|---|---|---|
| W0101 | Misplaced doc comment | [lex.comment] |
| W0102 | Confusable identifier characters | [lex.ident] |
| W0110 | Naming convention | [lex.ident] |
| W0201 | Bitwise operator mixed with comparison without parentheses | [gram.expr] |
| W0301 | Unused import | [mod.import] |
| W0501 | A function without `->` discards a value it probably meant to return | [stmt.expr] |
| W0801 | Unreachable match arm | [expr.match] |
| W0901 | `unsafe` block without `// SAFETY:` comment | [unsafe.ops] |
| W0920 | Use of deprecated item | [attr] |
| W1001 | Ignored `Result` | [err.result] |

## E11xx Contracts

| Code | Meaning | Rule |
|---|---|---|
| E1101 | Effectful operation in a `pure fn` or a contract | [contract.pure] |
| E1102 | `pub unsafe fn` in `std` without `requires(safety)` or `@safety_doc_only` (W1102 outside `std`) | [contract.safety] |
| E1103 | `requires(safety)` on a function that is not `unsafe` | [contract.safety] |
| E1104 | `impl` has a `requires` clause that the trait method does not have | [contract.interface] |
| E1105 | `result` used outside `ensures`, or `old` used outside `ensures` | [contract.syntax] |
| E1106 | `invariant` refers to something other than the type's fields and `pure` functions | [contract.meaning] |
