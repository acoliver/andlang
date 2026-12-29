# 1. Lexical structure

## 1.1 Source text [lex.source] [core]

- A source file is a sequence of Unicode scalar values encoded as UTF-8. A
  file that is not valid UTF-8 is an error (E0101).
- A leading byte order mark (U+FEFF) is ignored.
- Source files use the extension `.and`.
- Line terminators are LF (U+000A) or CR LF. A lone CR is an error (E0102).
  The formatter emits LF.

## 1.2 Whitespace [lex.ws] [core]

Whitespace is space (U+0020), horizontal tab (U+0009) and line terminators.
Whitespace separates tokens and is otherwise insignificant, except that line
terminators participate in statement termination ([lex.semi]).

## 1.3 Comments [lex.comment] [core]

```
// line comment, to end of line
/* block comment; /* block comments nest */ still a comment */
/// doc comment, attaches to the following item
//! module doc comment, attaches to the enclosing module (file)
```

- An unterminated block comment is an error (E0103).
- Doc comments are Markdown. They are ordinary comments except that the
  documentation tool reads them, and they are only permitted directly before
  an item, field, variant or at the top of a file (`//!`). A misplaced doc
  comment is a warning (W0101).

## 1.4 Statement termination [lex.semi] [core]

Andlang has no required semicolons. Line breaks end statements according to
these rules, which are applied by the parser (each token records whether a
line break precedes it):

1. **Where the grammar allows a statement end** (the `END` symbol in
   [gram.notation]: after a complete statement, declaration, struct field or
   enum variant), a token that is preceded by a line break ends the
   statement, **unless** that token is a continuation token.
2. **Where the grammar does not allow a statement end**, line breaks are
   ignored. In particular, line breaks inside `( )` and `[ ]` never end
   anything (unless they are inside a nested `{ }` block), and a line break
   after an operator, `,`, `=`, `=>` or `(` never ends a statement.
3. `END` is also satisfied by `;`, by the position just before `}`, and by
   the end of the file.

**Continuation tokens** (a line beginning with one continues the previous
line):

- binary operators other than `-` and `*` (which are also prefix
  operators): `+ / % & | ^ << >> == != < > <= >= && || = += -= *= /= %= &=
  |= ^= <<= >>=` and `as`, `as?`, `as!`, `is`;
- `.`, `?.`, `,`, `)`, `]`, `}`, `=>`, `else`;
- a clause keyword (`where`, `requires`, `ensures`, `invariant`,
  `decreases`) at a position where the grammar allows that clause.

A `;` may be used to separate statements on one line. The formatter removes
redundant semicolons.

Examples:

```andlang
const total = a
    + b              // continues: line starts with binary `+`
const names = users
    .map(u => u.name)   // continues: line starts with `.`
const x = a
-b                   // two statements: `const x = a` and `-b`
const args = f(
    first,           // inside ( ): line breaks ignored
    second,
)
pub fn find(xs: [i64], key: i64) -> usize?
    requires is_sorted(xs)      // clause keyword continues the declaration
{
    return
    xs.len()         // `return` ends at the line break (returns unit);
                     // this line is a separate statement
}
```

To continue an expression whose next line begins with `-` or `*`, put the
operator at the end of the previous line.

## 1.5 Identifiers [lex.ident] [core]

```
identifier = ident_start { ident_continue } ;
ident_start    = Unicode XID_Start | "_" ;
ident_continue = Unicode XID_Continue ;
```

- Identifiers are normalized to NFC. Two identifiers are the same if their
  NFC forms are identical.
- `_` alone is not an identifier; it is the wildcard token.
- **[core]** restricts identifiers to ASCII letters, digits and `_`. Non-ASCII
  identifiers are a full-profile feature (W0102 warns about confusable
  characters).
- Raw identifiers `r#match` allow a keyword to be used as a name (needed for
  FFI).

Naming conventions (enforced as warnings, W0110):

| Kind | Convention | Example |
|---|---|---|
| Types, traits, enum variants | `UpperCamelCase` | `HashMap`, `Some` |
| Functions, methods, variables, fields, modules | `snake_case` | `read_file` |
| Constants and statics | `SCREAMING_SNAKE_CASE` | `MAX_DEPTH` |
| Generic type parameters | single uppercase letter or `UpperCamelCase` | `T`, `Key` |

## 1.6 Keywords [lex.keyword] [core]

Reserved keywords (cannot be used as identifiers):

```
as        break     comptime  const     continue  copy      defer
dyn       else      enum      extern    false     fn        for
if        impl      import    in        is        loop      match
mut       pkg       pub       ref       return    self      Self
static    struct    take      trait     true      type      unsafe
var       where     while
```

`Some`, `None`, `Ok` and `Err` are not keywords. They are enum variants
exported by the prelude ([std.prelude]).

Reserved for future use (error E0104 if used as identifiers):

```
async     await     gen       yield     macro     move      try
union     virtual   override  final     abstract  do        typeof
let       asm       ghost     proof
```

`let` is reserved so that code written from Rust or Swift habit gets a
targeted diagnostic: E0108 "`let` is not an Andlang keyword; use `const`
for an immutable binding or `var` for a mutable one", with a
machine-applicable fix (`let` → `const`, `let mut` → `var`).

`asm` becomes a keyword in the full profile ([hw.asm]).

Contextual keywords (keywords only in specific positions, otherwise ordinary
identifiers): `c` (after `import`), `scoped` (before `struct`/`enum`),
`lock` (at the start of a statement, [conc.shared]), the inline-assembly
operand words `out`, `inout`, `lateout`, `clobber_abi` and `options`
(inside `asm(...)`), and the contract words `requires`,
`ensures`, `invariant`, `decreases`, `pure`, `result` and `old`
([contract.syntax]).

## 1.7 Literals [lex.literal] [core]

### 1.7.1 Integer literals [lex.literal.int]

```
123        1_000_000     0xFF_FF    0o755     0b1010_0101
123i32     255u8         0xFFu64
```

- `_` may appear between digits for readability; not first, not last, not
  adjacent to the prefix.
- An optional suffix gives the type: `i8 i16 i32 i64 i128 isize u8 u16 u32
  u64 u128 usize`.
- An unsuffixed literal takes its type from context ([types.infer]); with no
  constraint it is `i64`.
- A literal that does not fit its type is an error (E0105).
- A unary `-` applied directly to an integer literal is part of the
  literal for this check, so `-128i8` and `-9223372036854775808` are valid.
  A negative literal of an unsigned type is E0405.

### 1.7.2 Floating-point literals [lex.literal.float]

```
1.0    0.5    1e10    2.5e-3    1_000.25    1.0f32
```

- A float literal must have digits on both sides of `.` (`1.` and `.5` are
  not literals; this keeps `1..10` and method calls on integers unambiguous).
- Suffixes: `f32`, `f64`. Unsuffixed defaults to `f64`.

### 1.7.3 Character literals [lex.literal.char]

`'a'`, `'\n'`, `'\u{1F600}'`. A character literal denotes one Unicode scalar
value of type `char`. Byte literals `b'a'` have type `u8` and must be ASCII.

### 1.7.4 String literals [lex.literal.string]

```andlang
"hello, world"
"tab:\t newline:\n quote:\" brace:{{ unicode:\u{00E9}"
"interpolated: {name}, {count + 1}, {ratio:.2}"
r"raw string, no escapes or interpolation: C:\path\{x}"
r#"raw string that can contain "quotes""#
"""
    multi-line string; common leading indentation is removed,
    the first and last line breaks are removed
    """
b"bytes"            // type [u8; N] borrowed as [u8]
c"c string"         // NUL-terminated, type CStr (FFI)
```

Escapes: `\n \r \t \\ \0 \" \' \{ \} \u{HEX}` (1 to 6 hex digits, must be a
scalar value). `{{` and `}}` are literal braces. Any other escape is an error
(E0106).

**Interpolation** [lex.literal.interp]: in a non-raw string literal, `{expr}`
or `{expr:spec}` interpolates. The expression is any expression not
containing an unescaped `"` or `}` at nesting depth zero. `spec` is a format
specification ([std.fmt.spec]). An interpolated string has type `String`
(an owned, allocated string); a string literal without interpolation has type
`str` (a static borrowed string slice) and allocates nothing.

## 1.8 Punctuation and operators [lex.punct] [core]

```
+  -  *  /  %  &  |  ^  <<  >>  !  ~
+= -= *= /= %= &= |= ^= <<= >>=
== != <  >  <= >=
&& ||
=  .  ..  ..=  ...  ,  :
;  ->  =>  ?  ?.  @
(  )  [  ]  {  }
```

`::` is not used. Paths use `.` (`std.io.read_file`, `Shape.Circle`).

## 1.9 Tokenization [lex.token] [core]

Tokenization is greedy (longest match). In v0.1 generic lists use `[ ]`.
From v0.2 (D026), when closing a generic list the parser consumes
one leading `>` of `>>`, `>=` or `>>=`, leaving `>`, `=` or `>=`,
respectively. Each part retains its own source range. Only the first
part inherits any preceding line break. Thus `List<List<i32>>=xs` in a
binding annotation closes two lists before `=`, but `x >>= 1` remains
a shift assignment. A failed trial restores the original tokens
([gram.ambiguity]).
