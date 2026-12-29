# 10. Errors and panics

Andlang has two failure mechanisms: **recoverable errors** are values
(`Result`, `Option`), and **bugs** are panics, which abort the process.
The default panic mode terminates without unwinding (D010). Section 10.4
describes the separate requirement for hosted code.

## 10.1 Result [err.result] [core]

```andlang
pub enum ParseError {
    Empty,
    BadDigit(at: usize, found: char),
    Overflow,
}

pub fn parse_u32(s: str) -> Result[u32, ParseError] {
    if s.is_empty() { return Err(.Empty) }
    var n: u32 = 0
    for (i, c) in s.chars().enumerate() {
        const Some(d) = c.to_digit(10) else { return Err(.BadDigit(at: i, found: c)) }
        n = n.checked_mul(10).and_then(m => m.checked_add(d)).ok_or(.Overflow)?
    }
    Ok(n)
}
```

- Functions that can fail return `Result[T, E]` or `T?`.
- Ignoring a `Result` value is a warning (W1001); write `const _ = f()` to
  discard it deliberately.
- `?` propagates errors, converting with `From` when the error types
  differ ([expr.try]).
- Error types should implement `Display`. `std.error.Error` is the trait for
  error types with an optional source chain ([full]).

## 10.2 Panics [err.panic] [core]

A panic signals a bug. It is raised by:

- `panic("message {x}")`, `assert(cond)`, `assert_eq(a, b)`, `unreachable()`,
  `todo()`;
- integer overflow, division by zero and invalid shifts ([types.int.overflow]);
- out-of-bounds indexing or slicing;
- `Option.unwrap()` on `None`, `Result.unwrap()` on `Err`, `expect(...)`;
- failed lossless/checked conversions written with `.unwrap()`;
- memory allocation failure (default allocator);
- stack overflow (detected through guard pages where the platform allows).

On panic the runtime:

1. writes `panic: <message>` and, on the next line, `  at <file>:<line>:<column>`
   to stderr, where `<file>` is relative to the package root (for a
   single-file program, the file name), so the output does not depend on
   where the program was built;
2. writes a backtrace if `ANDLANG_BACKTRACE=1` and the build has symbols;
3. calls the panic hook if one is installed ([full], `std.panic.set_hook`);
   the hook cannot resume execution;
4. terminates the process with exit status **101**.

In the default abort mode, destructors and `defer` blocks do **not** run
on panic. The caller cannot catch the panic.

A stack overflow prints `panic: stack overflow` with no location (the
faulting frame is not reliably known) and exits with 101.

The messages of the built-in panics are:

| Raised by | Message |
|---|---|
| `panic(msg)` | `msg` (an interpolated string is formatted first) |
| `assert(cond)` | ``assertion failed: `cond` `` (the source text of `cond`) |
| `assert_eq(a, b)` | ``assertion failed: `a == b`: left is A, right is B`` |
| `assert_ne(a, b)` | ``assertion failed: `a != b`: both are A`` |
| `unreachable()` | `entered unreachable code` |
| `todo()` | `not yet implemented` |
| `x.unwrap()` on `None` | ``called `unwrap` on `None` `` |
| `x.unwrap()` on `Err(e)` | ``called `unwrap` on `Err`: E`` |
| `x.expect(msg)` on `None` | `msg` |
| `x.expect(msg)` on `Err(e)` | `msg: E` |
| `xs[i]`, `s.byte_at(i)` out of range | `index out of bounds: the len is L but the index is I` |
| `xs[a..b]` with `b > len` | `range end index B out of range for slice of length L` |
| `xs[a..]` with `a > len` | `range start index A out of range for slice of length L` |
| `xs[a..b]` with `a > b` | `slice index starts at A but ends at B` |
| `s[a..b]`, `s.truncate(n)` off a character boundary | `byte index I is not a char boundary` |
| `x.abs()` on `MIN`, `x.pow(e)` overflowing | `attempt to negate with overflow`, `attempt to multiply with overflow` |
| `c.to_digit(r)` with `r` outside 2..=36 | `to_digit: radix must be between 2 and 36` |

Here `a` and `b` are the source text of the arguments, and A, B and E are
the values formatted with `Debug` (strings in quotes, with `\"`, `\\`,
`\n`, `\r`, `\t` and `\u{..}` escapes). When the error type does not
implement `Debug`, the `: E` part is omitted.

**Stage0 `expect` evaluation order.** For `Option.expect` and
`Result.expect`, the receiver is evaluated first. Plain display values
in an interpolated message are evaluated before testing the receiver.
Expressions requiring a format such as `:02` or `:?`, and expressions
using a user-defined formatter, are evaluated only on the panic path.
Changing a placeholder to plain display can therefore change whether its
side effects or a `return` in its expression run on success.

## 10.3 Process exit [err.exit] [core]

- Returning from `main` normally exits with status 0 after destroying
  `main`'s locals.
- `main` returning `Err(e)` prints `error: {e}` to stderr and exits with 1.
- `std.process.exit(code)` exits immediately with `code` without running
  destructors of live values.

## 10.4 Panics in libraries [err.lib] [full]

With the default policy, a panic in a loaded library terminates its
host. Exported functions should validate inputs and return errors.
Tests run panicking cases in subprocesses ([items.test]).

[Host containment](https://github.com/acoliver/andlang/issues/10) is a
planned opt-in facility for trusted code at explicit boundaries. It
must let the host continue after an ordinary language panic when cleanup
and the host's invariants permit it. No unwind may cross a foreign ABI.
The [containment design](../../design/build-architecture.md#8-debug-info-containment-and-retained-c-paths)
must be settled before v0.4 fixes the ABI. The initial compilation proof
covers abort mode. A recovery claim needs separate evidence.
