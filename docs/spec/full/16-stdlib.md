# 16. Standard library surface

This chapter lists the standard library items the language depends on and
the minimum API each must provide. The [core profile](../core/stdlib.md)
describes the bootstrap subset.

**Release requirement (D031).** Before 1.0, every shipped standard
library implementation must have machine-checked proofs of its safety
and specified behavior. This includes private code, generic operations
and safe interfaces backed by `unsafe` code. The
[standard library proof plan](../../roadmap/formal-plan.md#standard-library-proofs-before-10)
defines coverage, independent requirements and the release check.
This chapter describes the required API. It makes no claim that the
library has been proved yet.

## 16.1 Prelude [std.prelude] [core]

Every module implicitly imports:

- types: `Option` (`Some`, `None`), `Result` (`Ok`, `Err`), `String`,
  `List`, `Map`, `Set`, `Box`, `Ordering` (`Less`, `Equal`, `Greater`);
- traits: `Clone`, `Drop`, `PartialEq`, `Eq`, `PartialOrd`, `Ord`, `Hash`,
  `Display`, `Debug`, `Default`, `From`, `Into`, `Iterator`, `Iterable`;
- functions: `print`, `println`, `eprint`, `eprintln`, `panic`, `assert`,
  `assert_eq`, `assert_ne`, `unreachable`, `todo`.

`print` and `println` write to stdout; `eprint`, `eprintln` to stderr.
Stdout is line-buffered when attached to a terminal, block-buffered
otherwise, and flushed at normal exit.

## 16.2 Modules [std.modules]

| Module | Contents | Profile |
|---|---|---|
| `std.string` | `String`, `str` methods, `chars`, `bytes`, `split`, `trim`, `find`, `starts_with`, `parse` | core |
| `std.collections` | `List`, `Map` (hash map, insertion-order iteration), `Set`, `Deque`, `SortedMap` | core: `List`, `Map`, `Set`; full: rest |
| `std.fmt` | `Display`, `Debug`, `Formatter`, format specs | core |
| `std.io` | `Reader`, `Writer`, `stdin`, `stdout`, `stderr`, buffered I/O, `io.Error` | core |
| `std.fs` | `read_file`, `read_to_string`, `write_file`, `copy_file`, `rename`, `exists`, `open`, `create`, `metadata`, `read_dir`, `create_dir_all`, `remove_file`, `remove_dir` | core |
| `std.path` | `Path`, `PathBuf`, `join`, `extension`, `parent` | core |
| `std.env` | `args`, `get`, `current_dir`, `target_os`, `target_arch`, `target_family` (the target as `@cfg` names it), `available_parallelism` | core |
| `std.process` | `exit`, `id`, `Command` (args, `stderr_to`, `cwd`, `env`, spawn, status, output), `Child` (wait) | core |
| `std.mem` | `size_of`, `align_of`, `swap`, `replace`, `take`, `forget` | core |
| `std.ptr` | raw pointer helpers | core |
| `std.arena` | `Arena[T]`, `Id[T]` | core |
| `std.hash` | `Hasher`, default hasher (SipHash-1-3 or equivalent, randomized per process; `FxHasher` for deterministic, fast maps) | core |
| `std.math` | float functions, constants | core |
| `std.char` | `char` methods | core |
| `std.convert` | `From`, `Into`, `TryFrom` | core |
| `std.time` | `Instant`, `Duration`, `SystemTime` | full |
| `std.rc` | `Rc`, `Weak`, `Arc`, `ArcWeak` | full |
| `std.cell` | `Cell`, `RefCell` | full |
| `std.sync` | `Mutex`, `RwLock`, atomics, `Shared`, `Lazy`, channels | full |
| `std.thread` | `scope`, `spawn`, `sleep` | full |
| `std.ffi` | `CStr`, `CString`, C type aliases (`c_int`, ...) | core |
| `std.test` | assertion helpers, test harness | core |
| `std.simd` | `Simd`, `Mask`, lane-type aliases | full |
| `std.arch` | platform intrinsics, CPU feature detection | full |
| `std.gpu` | `Pod`, `bytes_of`, `slice_as_bytes`, layout helpers (no graphics API) | full |
| `std.dylib` | loading tier-1 shared libraries, hot reload | full |

## 16.3 Format specs [std.fmt.spec] [core]

`{expr:spec}` where `spec` is `[[fill]align][sign][#][0][width][.precision][type]`:
`align` is `<`, `>` or `^`; `type` is empty (Display), `?` (Debug), `x`/`X`
(hex), `o`, `b`, `e` (exponent). Same meaning as Rust's format specs.

`{x}` (Display) of a float prints the shortest decimal digits that read
back as the same value, positionally, never in exponent form: `0.1 + 0.2`
prints `0.30000000000000004`, `1e21` prints `1000000000000000000000`,
`100.0` prints `100`, `-0.0` prints `-0`, and the special values print
`inf`, `-inf` and `NaN`. This is exactly Rust's `{}` output.

`{x:?}` (Debug) of the primitive types: integers and `bool` print as with
Display; a float prints its Display form followed by `.0` when that form
has no fractional digits (`1.0`, `-0.0`, `1000000000000000000000.0`;
unlike Rust, never in exponent form); a `str` prints in double quotes with
`\"`, `\\`, `\n`, `\r` and `\t` escapes, other control characters
(U+0000 to U+001F and U+007F) as `\u{..}` with lowercase hex digits, and
every other character as itself.

## 16.4 Determinism [std.determinism] [core]

- `Map` and `Set` iterate in insertion order, so program output does not
  depend on hashing. (This costs some memory; `HashMapUnordered` is [full].)
- The self-hosted compiler relies on this for reproducible output.

## 16.5 Slice operations (proposed) [std.array_ops] [full]

Proposed library surface for [types.slice] under
[the array plan](../../design/array-pipelines.md). All views borrow the
input. Operations are sequential and allocate no element buffers.

| Operation | Required behavior |
|---|---|
| `split_at(m)` | Return two shared views in order. Panic if m exceeds len. |
| `chunks(w)`, `windows(w)` | Shared chunks advance by w with a short final chunk allowed. Shared windows advance by one and have exactly w elements. Zero width panics on construction. Empty input yields no views for positive w. |
| `with_split_mut(mut xs, m, visit)` | Return false for m greater than len, without calling visit. Otherwise call once with both parts under [own.partition], including empty parts, then return true. |
| `with_chunks_mut(mut xs, w, visit)` | Zero width panics before any visit. Otherwise visit each chunk in order with an exclusive view that expires before the next visit. |
| `zip(other)` | Like Rust, stop at the shorter slice. Each pair is in source order. |
| `zip_eq(other)` | Compare lengths before yielding or invoking user code. Panic on mismatch. |
| `try_zip_eq(other)` | Return None on mismatch, otherwise Some of the same scoped iterator as zip_eq. Empty equal inputs succeed. |

Pairs borrow from both sources. Sized zip checks use the two slice
descriptors, never a size hint or a preliminary traversal. Construction
does not invoke element callbacks. Checks obey [contract.array_ops].
