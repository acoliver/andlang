# 11. Memory management

Andlang has no garbage collector. Memory is managed by ownership
([`07-ownership.md`](07-ownership.md)) plus explicit library types.

## 11.1 Stack and inline values [mem.inline] [core]

Locals, parameters, fields and array elements are stored inline. Nothing is
heap-allocated unless the program uses a heap-allocating type (`Box`,
`String`, `List`, `Map`, `Rc`, ...) or calls an allocator.

## 11.2 `Box[T]` [mem.box] [core]

A uniquely owned heap allocation. `Box.new(v)` allocates; destroying the box
destroys `v` and frees the allocation. `Box[T]` is a move type. Methods on
`T` are reachable through the box ([expr.method]). `*b` is not used; access
through `b.field`, `b.method()`, or `b.get()`/`b.get_mut()` and
`Box.into_inner(take b)`.

## 11.3 Collections [mem.collections] [core]

`String`, `List[T]`, `Map[K, V]`, `Set[T]` own their elements and free them
when destroyed. Growing may reallocate; borrows of elements prevent growth
while live ([own.excl]).

## 11.4 Reference counting [mem.rc] [full]

| Type | Meaning | Thread-safe |
|---|---|---|
| `Rc[T]` | shared ownership, non-atomic count | no (`!Send`) |
| `Weak[T]` | non-owning reference to an `Rc` value; `upgrade()` returns `Rc[T]?` | no |
| `Arc[T]` | shared ownership, atomic count | yes, if `T: Send + Sync` |
| `ArcWeak[T]` | weak reference for `Arc` | yes |

- `.clone()` on an `Rc`/`Arc` increments the count; it is the only way
  to get another owner. The count is never changed implicitly.
- Values behind `Rc`/`Arc` are read-only. Shared mutation uses `Cell`,
  `RefCell` (single thread, run-time checked) or `Shared[T]`/`Mutex[T]`
  (threads).
- Cycles of `Rc` leak. Break them with `Weak`. There is no cycle collector.

## 11.5 Arenas and handles [mem.arena] [core]

`std.arena.Arena[T]` allocates many values of type `T` that are freed
together when the arena is destroyed. It returns typed handles
(`Id[T]`, a copy type wrapping an index and a generation) rather than
references, so handles can be stored freely:

```andlang
var nodes = Arena[Node].new()
const a = nodes.add(Node { value: 1, next: None })
const b = nodes.add(Node { value: 2, next: Some(a) })
nodes[b].value += 10           // index by handle; panics if stale
```

An ID identifies one element of one arena. Equality compares the issuing
arena and position. Moving the arena or growing its buffer preserves
IDs, without extending any outstanding reference. Iteration yields the
same IDs as insertion. The position returned by `index()` alone conveys
no identity. A lookup through `get`, `get_mut` or indexing with a foreign
or retired ID panics before element access, in every contract mode.

The position uses `usize`, the same width as a collection length. There
is no extra 32-bit cutoff on a 64-bit target. Checked capacity arithmetic,
the address space and available storage still limit the backing list.
The generation names the issuing arena across its entire lifetime.
It uses at least 64 bits even with narrower pointers, because the
number of arenas created over time is independent of live memory.

| Target pointer width | Position | Generation |
|---|---|---|
| 32 | usize (32) | u64 |
| 64 | usize (64) | u64 |
| Wider than 64 (future) | usize | unsigned integer of that width |

The last row is a porting requirement. [types.int] and the current
conversion rules support pointer widths through 64 bits. A wider port
must first extend the integer, hash, allocation, interpreter and runtime
counter implementations. Having u128 arithmetic alone does not qualify.

Generations are distinct and nonzero within one runtime. They survive
moves and cannot be recycled after destruction because IDs may outlive
the arena. Exhaustion panics on construction. Neither field wraps.
IDs have no portable serialized or cross-library identity. The element
tag is a phantom parameter ([gen.decl]) and occupies no handle storage.
On current 64-bit targets this leaves two 64-bit words per ID.

Arenas plus handles are the idiomatic representation for graphs, ASTs and
other structures with many cross-links. The self-hosted compiler uses them.

## 11.6 Allocators [mem.alloc] [full]

- The global allocator is the platform `malloc`/`free` by default and can be
  replaced per program with `@global_allocator`.
- Collections have allocator-parameterized variants
  (`List[T, A: Allocator]`), defaulting to the global allocator.
- Allocation failure in the default collections panics. `try_reserve`
  variants return errors.

## 11.7 Uninitialized and manual memory [mem.manual] [core]

`std.mem` provides `size_of[T]()`, `align_of[T]()`, `replace`, `swap`,
`take_out` (replace with default), `forget`, and in `unsafe` code
`MaybeUninit[T]`, `alloc`, `dealloc`, `copy_nonoverlapping`.

## Proposal for review

[Scoped regions](../../design/scoped-regions.md) explores explicit
temporary allocation across types, subject to the ownership proof and
cost tests in #170. No change to `Arena`, `Id` or default allocation is
in effect.
