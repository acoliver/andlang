# 17. SIMD [full]

Decision D014. Portable SIMD covers most uses; platform intrinsics cover the
rest. Both compile to the same machine instructions a C or Rust programmer
would get.

## 17.1 Vector types [simd.types]

```andlang
import std.simd.{Simd, Mask}

type F32x8 = Simd[f32, 8]

fn axpy(a: f32, xs: [f32], mut ys: [f32]) {
    const va = F32x8.splat(a)
    var i: usize = 0
    while i + 8 <= xs.len() {
        const x = F32x8.load(xs[i..i + 8])
        const y = F32x8.load(ys[i..i + 8])
        (va * x + y).store(mut ys[i..i + 8])
        i += 8
    }
    for j in i..xs.len() { ys[j] += a * xs[j] }   // scalar tail
}
```

- `Simd[T, N]` is a copy type holding `N` lanes of `T`, where `T` is an
  integer, float or pointer-sized integer type and `N` is a power of two from
  1 to 64.
- Layout: `size_of[Simd[T, N]]() == N * size_of[T]()`; alignment is
  implementation-defined but at least `size_of[T]()` and at most the vector
  size ([abi.layout]).
- `Mask[T, N]` holds per-lane booleans with a representation suitable for
  `T` lanes.
- Common aliases are provided: `f32x4`, `f32x8`, `f32x16`, `i32x4`, `u8x16`,
  `u8x32`, `f64x2`, `f64x4`, ...

## 17.2 Operations [simd.ops]

| Kind | Operations |
|---|---|
| Construction | `splat(v)`, `from_array([T; N])`, `load(xs: [T])` (panics if `xs.len() != N`), `load_or(xs, default)` (partial), `gather(base, idx)` |
| Storage | `to_array()`, `store(mut out: [T])`, `scatter(...)` |
| Element-wise | `+ - * /` (and `%`, bitwise, shifts for integers) via operators; `min`, `max`, `abs`, `sqrt`, `mul_add` (fused), `floor`, `ceil`, `round` |
| Comparison | `simd_eq`, `simd_lt`, `simd_le`, ... returning `Mask[T, N]`; `mask.select(a, b)` |
| Reductions | `reduce_sum`, `reduce_product`, `reduce_min`, `reduce_max`, `reduce_and`, `reduce_or` |
| Lanes | `x[i]` (read lane), `with_lane(i, v)`, `swizzle[comptime idx: [usize; M]]()`, `rotate_lanes_left[comptime K]()`, `interleave`, `deinterleave` |
| Conversion | `cast[U]()` (lane-wise `as!` semantics), `to_bits`, `from_bits` |

- Integer SIMD arithmetic **wraps**; it does not check for overflow per lane
  (checked lane arithmetic would defeat the purpose). This is an explicit
  exception to [types.int.overflow] and is documented on each operator.
  Saturating forms: `saturating_add`, `saturating_sub`.
- Float SIMD follows IEEE 754 like scalar floats; `@fast_math` applies.
- Lane indexing out of range panics; `swizzle` indices are checked at
  compile time (E0930).

## 17.3 Target features [simd.target]

```andlang
@target_feature("avx2", "fma")
unsafe fn sum_avx2(xs: [f32]) -> f32 { ... }

@multiversion(targets = ["x86_64+avx512f", "x86_64+avx2+fma", "aarch64+neon"])
fn sum(xs: [f32]) -> f32 { ... }   // one body, compiled per target, dispatched at run time
```

- The package's baseline CPU is set by the target (`x86_64-v2` by default on
  x86_64, `armv8-a` on aarch64) and can be raised per build with
  `--target-cpu`.
- `@target_feature(...)` compiles a function with extra CPU features. Calling
  it is `unsafe` unless the caller has the same features, because running
  it on a CPU without them is undefined behavior ([ub.target]).
- `@multiversion(targets = [...])` compiles the function once per listed
  feature set plus the baseline and selects the best version on first call
  using CPU detection. It is safe to call.
- `std.arch.is_available("avx2")` performs run-time detection.
- Portable `Simd[T, N]` with `N` wider than the hardware vector is legal and
  is split into multiple hardware vectors.

## 17.4 Platform intrinsics [simd.arch]

`std.arch.x86_64`, `std.arch.aarch64` and `std.arch.wasm32` expose
vendor intrinsics with their vendor names (`_mm256_fmadd_ps`, `vfmaq_f32`)
and Andlang types (`std.arch.x86_64.m256` is a transparent wrapper over
`Simd[f32, 8]` bits). They are `unsafe fn`s requiring the corresponding
`@target_feature`. Intrinsics are generated from vendor data and are
available in the C backend through the platform intrinsic headers.

## 17.5 Alignment [simd.align]

- `@repr(align(N))` raises a type's alignment (power of two, up to 4096).
- `std.mem.Aligned[T, comptime N]` wraps a value with alignment `N`.
- `List.with_alignment(n)`, `std.alloc.alloc_aligned(size, align)` allocate
  aligned memory.
- `Simd.load_aligned` / `store_aligned` are `unsafe` and require alignment
  equal to the vector size; misaligned use is undefined behavior
  ([ub.deref]).

## 17.6 Backend lowering [simd.lower]

| Backend | Lowering |
|---|---|
| C (stage0, v0.1) | Clang/GCC vector extensions (`__attribute__((vector_size))`), `__builtin_shufflevector`, vendor intrinsic headers; `target` attributes for `@target_feature` |
| LLVM | LLVM vector types and intrinsics; `target-features` function attributes; `ifunc` or a dispatch table for `@multiversion` |
| WASM | `simd128` |

## 17.7 Autovectorization [simd.auto]

The optimizer may vectorize scalar loops. Code that must be vectorized
should use `Simd` explicitly; `@vectorize` ([full], planned) will make the
compiler report when a loop it was asked to vectorize could not be.
