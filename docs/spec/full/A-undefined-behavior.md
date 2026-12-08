# Appendix A. Undefined behavior

Safe Andlang code has no undefined behavior. The following are undefined
behavior and can only be caused from `unsafe` code (or by foreign code).
Implementations are encouraged to detect them in debug builds and under
sanitizers.

| Label | Undefined behavior |
|---|---|
| [ub.deref] | Dereferencing a null, dangling or misaligned pointer, or one to memory not allocated for the accessed type |
| [ub.alias] | Violating the law of exclusivity ([own.excl]) through raw pointers: writing to a place while a borrow of it is live, or creating an exclusive borrow while other borrows are live |
| [ub.uninit] | Reading uninitialized memory as any type except `MaybeUninit[T]` |
| [ub.invalid] | Producing an invalid value: a `bool` other than 0/1, a `char` outside the scalar value range, an enum with an invalid tag, a null `Box`/`ref`/`extern "C" fn`, a `str` that is not UTF-8 |
| [ub.race] | A data race (concurrent non-atomic accesses to the same location, at least one a write) |
| [ub.drop] | Double destruction of a value, or use after destruction |
| [ub.free] | Freeing memory with the wrong allocator, or twice |
| [ub.ffi] | Calling a foreign function with the wrong signature or ABI, or a foreign function unwinding into Andlang code |
| [ub.static] | Data races on `static mut` |
| [ub.immutable] | Writing through a raw pointer to an immutable `static` ([items.static]) |
| [ub.transmute] | `transmute` between types of different sizes, or producing an invalid value |
| [ub.target] | Executing code compiled with `@target_feature` on a CPU that lacks the feature |
| [ub.asm] | Inline assembly that violates its declared operands, clobbers or options |
| [ub.volatile] | Volatile access to an address that is not valid for the access size |
| [ub.bounds] | Out-of-bounds access through `get_unchecked` and pointer arithmetic beyond an allocation (one-past-the-end is allowed to compute, not to dereference) |

Behaviors that are **not** undefined, even though they may be surprising:
integer overflow (panics, or wraps in `@unchecked`), out-of-bounds indexing
(panics), stack overflow (aborts where detectable), leaks (`forget`, `Rc`
cycles), and float NaN propagation.
