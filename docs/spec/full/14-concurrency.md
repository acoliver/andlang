# 14. Concurrency [full] [experimental]

The core profile is single-threaded. This chapter fixes the rules that
earlier decisions must not break.

## 14.1 Send and Sync [conc.send] [conc.sync]

- `Send`: a value of the type can be moved to another thread.
- `Sync`: a value can be borrowed from multiple threads at once
  (`T: Sync` iff a shared borrow of `T` is `Send`).
- Both are auto traits ([trait.auto]). `Rc`, `Cell`, `RefCell` and raw
  pointers are neither.

## 14.2 Threads [conc.thread]

```andlang
import std.thread

const total = thread.scope(s => {
    const left = s.spawn(() => sum(data[..mid]))
    const right = s.spawn(() => sum(data[mid..]))
    left.join() + right.join()
})
```

- `thread.scope` (structured): spawned threads may borrow from the
  enclosing scope, because all of them are joined before `scope` returns.
  Their closures are non-escaping.
- `thread.spawn(take closure)` (unstructured): the closure must own its
  environment (`take`) and be `Send`.

## 14.3 Shared mutable state [conc.shared]

- `Mutex[T]`, `RwLock[T]`, atomics (`AtomicI64`, ...), channels.
- `Shared[T]` = `Arc[Mutex[T]]`, with a `lock` statement:

```andlang
const cache = Shared[Map[String, Bytes]].new(Map.new())
lock cache as m {        // m: mut ref Map[...] for the block
    m.insert(key, value)
}
```

  (`lock` is a contextual keyword at the start of a statement.)
- Lock guards are scoped types; they cannot escape the block.

## 14.4 Async [conc.async]

Planned design constraints (keywords `async` and `await` are reserved):

- Structured concurrency only by default: tasks are spawned in a task group
  that outlives them, so tasks may borrow from the group's scope.
- A borrow held across a suspension point is allowed only if the task is
  structured; unstructured tasks own their data.
- No hidden allocation per `async fn` call unless the future escapes.
- The runtime is a library (io_uring/kqueue/IOCP based), not built into the
  language.

## 14.5 Memory model [conc.model]

Andlang adopts the C++20/C11 memory model for atomics (sequentially
consistent, acquire/release, relaxed). Data races in safe code are
impossible; data races through raw pointers are undefined behavior
([ub.race]).

## 14.6 Explicit data parallelism [conc.array_ops] [experimental]

Proposed library experiment after [conc.thread]. The sequential API
does not dispatch to workers implicitly. A scoped parallel map shares
only Sync inputs, transfers only Send elements and environments, and
uses exclusive output chunks under [own.partition]. Apply the same
requirements to captures according to how they cross threads. Join all
workers before resuming the parent. No child survives a returning scope.

Start with total operations on copy integers, no shared writes outside
the assigned chunk and ordered results. Require identity and associativity
for regrouping reductions and commutativity for arbitrary permutations.
Neither [contract.pure] nor Send and Sync imply those laws. See
[the proposed experiment](../../design/array-pipelines.md).
