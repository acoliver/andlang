# 6. Patterns

## 6.1 Pattern forms [pat.forms] [core]

| Pattern | Matches | Example |
|---|---|---|
| Wildcard | anything, binds nothing | `_` |
| Binding | anything, binds it | `x`, `var x`, `ref x`, `mut ref x` |
| Binding with subpattern | if subpattern matches, binds whole | `n @ 1..=9` |
| Literal | equal value | `0`, `'a'`, `"GET"`, `true` |
| Range | value in range | `'a'..='z'`, `0..10` |
| Tuple | tuples element-wise | `(0, y)` |
| Variant | an enum variant and its payload | `Some(x)`, `.Circle(radius: r, ..)` |
| Struct | struct fields | `Point { x: 0.0, y }`, `User { name, .. }` |
| Slice | arrays and slices by shape | `[]`, `[first, ..]`, `[a, b]`, `[head, rest @ ..]` |
| Or | any alternative | `1 | 2 | 3` |

- In an or-pattern, every alternative must bind the same names with the
  same types (E0810). A name whose type is not copy must also be moved by
  every alternative or borrowed by every alternative ([pat.bind]).
- Float literal patterns are not allowed (E0811); use guards.
- A range pattern must not be empty (E0812). `a..` extends to the type's
  maximum.
- A struct or variant pattern names every field, or ends with `..` (E0813).
  Variant fields are matched by position or, for named payload fields, by
  name in any order (`.Circle(radius: r, ..)`).
- A bare identifier that names a constant, a unit struct or a unit variant
  in scope (`None`) matches that value; any other identifier is a binding.
  The pattern of a `const`/`var` statement that is a single identifier is
  always a new binding.
- String literal patterns match `str` and `String` by content.

## 6.2 Refutability [pat.refute] [core]

A pattern is **irrefutable** if it matches every value of its type.
`const`, `var`, function-parameter destructuring and `for` require irrefutable
patterns (E0802) except `const ... else` ([stmt.bind]). `match` arms and `is`
tests accept refutable patterns.

## 6.3 Binding modes [pat.bind] [core]

How a binding receives its value depends on what is matched and how it is
written:

| Scrutinee | Plain binding `x` | `var x` | `ref x` | `mut ref x` |
|---|---|---|---|---|
| Owned value (a temporary, or a `take`) | moves (copies if copy) | moves into a mutable binding | borrows the part | exclusive borrow |
| Borrowed place (a `const` binding, a borrowed parameter, a `ref`) | borrows (copies if copy) | error unless copy (E0531) | borrows | error (E0604) |
| Exclusively borrowed place (`var`, `mut` param, `mut ref`) | borrows (copies if copy) | error unless copy | borrows | exclusive borrow |

Matching a `var` binding by name (`match state { ... }`) treats it as a
borrowed place. To move out of it, write `match take state { ... }`
([own.move.explicit]).

## 6.4 Exhaustiveness [pat.exhaustive] [core]

A `match` is exhaustive if every value of the scrutinee's type matches some
arm (ignoring guards). Integers are exhaustive only with a wildcard or
binding arm, or ranges covering the full domain. Enums marked
`@non_exhaustive` ([attr.non_exhaustive], full) require a wildcard arm
outside their package.
