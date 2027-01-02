# Core profile standard library

The minimum standard library API available in the core profile. It is
chosen to be enough to write the self-hosted compiler: read files and
arguments, build strings, hold ASTs in arenas and collections, write C
output, and run the C compiler.

Signatures are written in Andlang. `[ref]` in a return type means the result
borrows from `self` ([own.ref.return]).

## Error conversion

The prelude trait `From[T]` declares `fn from(take value: T) -> Self`.
For a conversion from E to F, implement `From[E]` for F. Result
propagation uses the prelude trait identity even if a local item shadows
the name. An identical error type needs no implementation or call.
See [error propagation](../full/05-expressions.md).

## Prelude functions

```andlang
fn print(s: str)
fn println(s: str)
fn eprint(s: str)
fn eprintln(s: str)
fn panic(msg: str) -> Never
fn assert(cond: bool)
fn assert_eq[T: PartialEq + Debug](a: T, b: T)
fn assert_ne[T: PartialEq + Debug](a: T, b: T)
fn unreachable() -> Never
fn todo() -> Never
```

Interpolated strings passed to these produce a temporary `String` that is
borrowed as `str`.

## Integers (every integer type `I`)

```andlang-api
const MIN: I
const MAX: I
fn wrapping_add(self, o: I) -> I      // also _sub, _mul, _shl, _shr, _neg
fn checked_add(self, o: I) -> I?      // also _sub, _mul, _div, _rem, _shl, _neg
fn saturating_add(self, o: I) -> I    // also _sub, _mul
fn abs(self) -> I                     // signed; panics on MIN
fn pow(self, e: u32) -> I
fn min(self, o: I) -> I
fn max(self, o: I) -> I
fn count_ones(self) -> u32            // also leading_zeros, trailing_zeros
fn to_string(self) -> String
fn parse(s: str) -> Result[I, ParseIntError]   // called as i64.parse(s) or s.parse[i64]()
```

## Floats (`f32`, `f64`)

`sqrt`, `abs`, `floor`, `ceil`, `round`, `trunc`, `min`, `max`, `powi`,
`powf`, `is_nan`, `is_finite`, `to_string`, `parse`. Constants `PI`, `E`,
`INFINITY`, `NAN` in `std.math`.

`sqrt` is correctly rounded and `abs`, `floor`, `ceil`, `round` (half away
from zero) and `trunc` are exact, so their results are identical on every
target. `a.min(b)` and `a.max(b)` return the other operand when one is NaN
(NaN only if both are), and order `-0.0` below `+0.0`: `0.0.min(-0.0)` is
`-0.0` and `(-0.0).max(0.0)` is `0.0`, whichever operand comes first.

## `char`

`is_alphabetic`, `is_numeric`, `is_alphanumeric`, `is_whitespace`,
`is_ascii`, `is_ascii_digit`, `is_ascii_alphabetic`, `to_digit(radix: u32) -> u32?`,
`to_ascii_lowercase`, `to_ascii_uppercase`, `len_utf8() -> usize`,
`as u32`, `char.from_u32(u32) -> char?`.

`is_alphabetic` is true for the general categories L* and Nl, `is_numeric`
for N*, `is_whitespace` for the Unicode `White_Space` property. The tables
follow the Unicode version of the implementation (stage0: the version of the
Python `unicodedata` that generated them, recorded in the generated header).
`to_digit` panics if the radix is not between 2 and 36.

## `str`

```andlang
fn len(self) -> usize                          // bytes
fn is_empty(self) -> bool
fn bytes(self) -> Bytes                        // scoped iterator of u8
fn chars(self) -> Chars                        // scoped iterator of char
fn char_indices(self) -> CharIndices           // (usize, char)
fn byte_at(self, i: usize) -> u8               // panics if out of range
fn starts_with(self, p: str) -> bool
fn ends_with(self, p: str) -> bool
fn contains(self, p: str) -> bool
fn find(self, p: str) -> usize?
fn split(self, sep: str) -> Split              // scoped iterator of str
fn lines(self) -> Lines
fn trim(self) -> str                           // also trim_start, trim_end
fn strip_prefix(self, p: str) -> str?
fn to_string(self) -> String
fn to_upper(self) -> String                    // also to_lower: full Unicode case mapping
fn parse[T: FromStr](self) -> Result[T, T.Err]
fn as_ptr(self) -> *u8
fn eq_ignore_ascii_case(self, o: str) -> bool
```

Slicing `s[a..b]` uses byte offsets and panics at non-character boundaries.

`to_upper` and `to_lower` apply the full Unicode case mapping, which may
change the length (`"Straße".to_upper()` is `"STRASSE"`); `to_lower` maps
`Σ` to `ς` at the end of a word (the Final_Sigma rule). The result is the
same as Rust's `to_uppercase`/`to_lowercase` for the same Unicode version.

## `String`

```andlang
fn new() -> String
fn from(s: str) -> String
fn with_capacity(n: usize) -> String
fn push(mut self, c: char)
fn push_str(mut self, s: str)
fn as_str(self) -> str                         // also s[..]
fn len(self) -> usize
fn clear(mut self)
fn truncate(mut self, n: usize)
fn pop(mut self) -> char?
fn clone(self) -> String
```

All `str` methods are available on `String` through `as_str()` and are
callable directly on `String` values.

## `List[T]`

```andlang
fn new() -> List[T]
fn with_capacity(n: usize) -> List[T]
fn len(self) -> usize
fn is_empty(self) -> bool
fn push(mut self, take v: T)
fn pop(mut self) -> T?
fn insert(mut self, i: usize, take v: T)
fn remove(mut self, i: usize) -> T
fn swap_remove(mut self, i: usize) -> T
fn swap(mut self, i: usize, j: usize)
fn clear(mut self)
fn truncate(mut self, n: usize)
fn first(self) -> ref T?
fn last(self) -> ref T?
fn get(self, i: usize) -> ref T?
fn get_mut(mut self, i: usize) -> mut ref T?
fn take_out(mut self, i: usize) -> T where T: Default   // replaces with default
fn contains(self, v: T) -> bool where T: PartialEq
fn sort(mut self) where T: Ord
fn sort_by(mut self, cmp: fn(T, T) -> Ordering)
fn reverse(mut self)
fn extend(mut self, take other: List[T])
fn iter(self) -> ListIter[T]                   // scoped
fn enumerate(self) -> Enumerate[ListIter[T]]
fn map[U](self, f: fn(T) -> U) -> List[U]
fn filter(self, f: fn(T) -> bool) -> List[T] where T: Clone
fn fold[A](self, take init: A, f: fn(take A, T) -> A) -> A
fn any(self, f: fn(T) -> bool) -> bool
fn all(self, f: fn(T) -> bool) -> bool
fn join(self, sep: str) -> String where T: Display
fn clone(self) -> List[T] where T: Clone
```

Indexing `xs[i]` (panics when out of bounds), slicing `xs[a..b]` gives `[T]`.
Slices `[T]` have the read-only subset: `len`, `is_empty`, `first`, `last`,
`get`, `contains`, `iter`, `enumerate`, `map`, `fold`, `any`, `all`,
`binary_search`, `to_list` (clone into a `List`), and, through a `mut` view,
`swap`, `sort`, `sort_by`, `reverse`, `fill`.

## `Map[K, V]` and `Set[T]` (`K: Hash + Eq`)

```andlang
fn new() -> Map[K, V]
fn len(self) -> usize
fn insert(mut self, take k: K, take v: V) -> V?   // returns previous value
fn get(self, k: K) -> ref V?
fn get_mut(mut self, k: K) -> mut ref V?
fn contains_key(self, k: K) -> bool
fn remove(mut self, k: K) -> V?
fn entry_or_insert(mut self, take k: K, take default: V) -> mut ref V
fn keys(self) -> Keys[K, V]
fn values(self) -> Values[K, V]
fn iter(self) -> MapIter[K, V]                 // (ref K, ref V), insertion order
```

`str` keys can be looked up in `Map[String, V]` (`get("name")`) through the
`Borrow` relationship between `String` and `str`. `Set[T]` provides `new`,
`insert`, `contains`, `remove`, `len`, `iter`.

## `Box[T]`

`Box.new(take v: T) -> Box[T]`, `get(self) -> ref T`,
`get_mut(mut self) -> mut ref T`, `into_inner(take self) -> T`. Field and
method access go through the box automatically.

## `Arena[T]` and `Id[T]` (`std.arena`)

```andlang-api
copy struct Id[T] { ... }                       // usize position + u64 generation
fn new() -> Arena[T]
fn add(mut self, take v: T) -> Id[T]
fn get(self, id: Id[T]) -> ref T                // also arena[id]
fn get_mut(mut self, id: Id[T]) -> mut ref T
fn len(self) -> usize
fn iter(self) -> ArenaIter[T]                   // (Id[T], ref T)
```

IDs belong to the issuing arena. Its moves and growth preserve them.
Read and write access through a foreign or retired ID panics even at
an in-range position. See [mem.arena] for identity and exhaustion.

## `std.fmt`

`Display` and `Debug` traits with `fn fmt(self, mut f: Formatter) ->
Result[(), FmtError]`; `Formatter.write_str(mut self, s: str)`;
`format_into(mut out: String, ...)` is what interpolation lowers to.

## `std.fs`, `std.io`, `std.path`

```andlang-api
fn fs.read_to_string(path: str) -> Result[String, io.Error]
fn fs.read(path: str) -> Result[List[u8], io.Error]
fn fs.write(path: str, data: [u8]) -> Result[(), io.Error]
fn fs.write_string(path: str, s: str) -> Result[(), io.Error]
fn fs.exists(path: str) -> bool
fn fs.create_dir_all(path: str) -> Result[(), io.Error]
fn fs.read_dir(path: str) -> Result[List[String], io.Error]   // sorted names; EILSEQ on invalid UTF-8
fn fs.remove_file(path: str) -> Result[(), io.Error]
fn path.join(a: str, b: str) -> String
fn path.extension(p: str) -> str?
fn path.file_stem(p: str) -> str?
fn path.parent(p: str) -> str?
fn io.stdout() -> Stdout                        // write_str, flush
fn io.stdin() -> Stdin                          // read_line, read_to_string
```

In Stage0 package mode, `import std.path` provides all four path functions.
They operate on `/`-separated strings without consulting the filesystem or
resolving `.` and `..`. `join` returns an owned string: an absolute second
argument replaces the first, and an empty argument leaves the other unchanged.

The other three functions return slices of their input and ignore trailing
slashes. `extension(".env")` is `None`, `extension("name.")` is `Some("")`,
and `file_stem("archive.tar.gz")` is `Some("archive.tar")`. A bare filename
has the empty string as its parent; the root `/` has no parent.

`fs.read_to_string` reads the complete file as UTF-8, preserving its bytes
(including NUL); an empty file succeeds with an empty `String`. Open, read,
and close failures return `Err` with the OS error code. Invalid UTF-8 is not
replaced or returned partially: it returns `Err` with `EILSEQ`.

`io.Error` implements `Display` and carries the OS error code.

In Stage0 package mode, `import std.fs` provides `read_to_string`, and
`import std.io.{Error}` names its error type. Until module-qualified types are
supported, write the error type as an imported name (`Error`, or an alias
such as `IoError`) rather than `io.Error`. `e.code()` returns the OS error
code, and `{e}` displays the system message followed by `(os error N)`.

`import std.env` provides `args` and `get`. `env.args()` returns the
arguments as given, starting with the program name; with `andlang run`,
arguments after `--` follow it. `env.get` returns `None` for an unset
variable and for a name containing NUL or `=`.

## `std.env` and `std.process`

```andlang-api
fn env.args() -> List[String]                    // including program name
fn env.get(name: str) -> String?                 // D021
fn process.exit(code: i32) -> Never
struct process.Command
fn Command.new(program: str) -> Command
fn arg(take self, a: str) -> Command
fn stderr_to(take self, path: str) -> Command  // for spawn
fn cwd(take self, path: str) -> Command
fn env(take self, name: str, value: str) -> Command
fn spawn(self) -> Result[Child, io.Error]
fn Child.wait(take self) -> Result[ExitStatus, io.Error]
fn status(self) -> Result[ExitStatus, io.Error]
fn output(self) -> Result[Output, io.Error]     // waits; captures stdout/stderr
fn ExitStatus.code(self) -> i32?
struct Output { status: ExitStatus, stdout: String, stderr: String }
```

`spawn`, `status` and `output` inherit the parent's working directory and
environment. `cwd` changes only the child's directory. `env` sets one variable
in the child, leaving the others inherited. The last setting wins. An empty
value sets an empty string. Launch returns `io.Error` for an empty or
inaccessible directory path, a path that is not a directory, an empty name,
a name containing `=`, or a NUL in any path, name or value.

Paths other than `cwd`'s are the parent's, whether or not `cwd` is set. A
relative program path with a separator (`./tool`) and a relative `stderr_to`
path are resolved against the parent's working directory. A program name
without a separator is searched for on the parent's `PATH`, even when `env`
sets `PATH` for the child. A relative `cwd` path is resolved against the
parent's working directory.

`cwd` uses a spawn file action on macOS (10.15 or later) and Linux
(glibc 2.29 or later, or a libc with `posix_spawn_file_actions_addchdir_np`).
On Windows, `CreateProcessW` takes the directory and a Unicode environment
block. Windows compares variable names without regard to case.

## `std.mem`

`size_of[T]() -> usize`, `align_of[T]() -> usize`,
`swap(mut a: T, mut b: T)`, `replace(mut place: T, take v: T) -> T`,
`take_out(mut place: T) -> T where T: Default`, `forget(take v: T)`, and,
unsafe, `alloc[T](n: usize) -> *mut T` (uninitialized room for `n` values),
`realloc(p: *mut T, n: usize) -> *mut T` (keeps the first values, moving
them if needed) and `free(p: *mut T)` (the storage only; the values are not
destroyed). `alloc` and `realloc` panic when the memory is exhausted or `n`
times the size overflows (`capacity overflow`); `free` of a null pointer
does nothing.
`Option[T]` also has `take_out(mut self) -> T?`, which leaves `None`.
`forget` gives up ownership without running the value's destructor.

## `std.ptr`

Raw pointer helpers ([unsafe.ptr]). Functions marked *unsafe* need an
`unsafe` block (E0901).

```andlang-api
fn null[T]() -> *mut T                 // coerces to *T
fn addr_of(x: T) -> *T                 // pointer to a place, no borrow
fn addr_of_mut(mut x: T) -> *mut T
unsafe fn read(p: *T) -> T             // moves the value out (bitwise)
unsafe fn write(p: *mut T, take v: T)  // stores without destroying the old value
unsafe fn copy_overlapping(src: *T, dst: *mut T, count: usize)   // may overlap
unsafe fn copy_nonoverlapping(src: *T, dst: *mut T, count: usize)
```

Methods of `*T` and `*mut T`: `is_null(self) -> bool`, and, unsafe,
`add(self, n: usize) -> Self` and `offset(self, n: isize) -> Self` (in units
of `T`). `xs.as_ptr()` / `xs.as_mut_ptr()` on arrays and slices, and
`s.as_ptr() -> *u8` on `str` and `String`, give the data pointer.

`*p` is a place: reading a copy value, assigning (`*p = v` destroys the old
value first, like any assignment) and borrowing (`ref x = *p`) are allowed in
`unsafe` code; moving a non-copy value out uses `std.ptr.read`. A `*mut T`
coerces to `*T`; `as` converts between pointer types (safe) and between
pointers and `usize`/`isize` (unsafe).
