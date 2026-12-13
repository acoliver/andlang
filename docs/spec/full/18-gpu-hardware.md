# 18. GPU and hardware access [full]

Decision D015: **use libraries first, and keep direct access always
possible.** Andlang does not build a graphics API into the language. It
makes every layer reachable: portable libraries, vendor APIs, Apple
frameworks through the Objective-C runtime, and raw hardware.

## 18.1 Layers [hw.layers]

| Layer | How | Examples |
|---|---|---|
| 1. Portable GPU libraries | `import c` of their C headers | wgpu-native (WebGPU), SDL3 GPU, bgfx, sokol |
| 2. Vendor APIs with C interfaces | `import c` | Vulkan, Direct3D 12 (C headers), OpenGL, OpenCL, CUDA driver API, HIP, Level Zero |
| 3. Apple frameworks | Objective-C runtime C API, wrapped by the `objc` library ([hw.objc]) | Metal, MetalFX, CoreAnimation, AppKit/UIKit windows |
| 4. Raw hardware | volatile access, MMIO, inline assembly, layout control ([hw.volatile], [hw.asm]) | drivers, embedded, custom allocators for mapped GPU memory |

Idiomatic Andlang wrappers over layers 1–3 are ordinary packages, not part
of `std`. The project maintains reference packages for wgpu-native, Vulkan
and Metal so that the graphics benchmark suite has a supported path
([`../../evals/performance.md`](../../evals/performance.md)).

## 18.2 GPU data layout [hw.layout]

CPU-side structs uploaded to GPU buffers must match the shader's layout
rules exactly. `@gpu_layout` makes the compiler check that.

```andlang
@gpu_layout(std140)
copy struct Camera {
    view: Mat4,          // 64 bytes, align 16
    proj: Mat4,
    eye: Vec3,           // vec3 is 12 bytes, align 16 in std140
    exposure: f32,       // packs into the vec3's trailing 4 bytes
}

@gpu_layout(std430)
copy struct Particle { pos: Vec4, vel: Vec4 }
```

- `@gpu_layout(std140 | std430 | scalar | metal | hlsl_cbuffer)` implies
  `@repr(C)` field order and applies the rule set's size and alignment
  rules. If the declared fields cannot satisfy the rules without implicit
  padding in a place the rules forbid, the compiler reports E0940 with the
  required padding, and a machine-applicable fix inserts explicit padding
  fields.
- `size_of`, `align_of` and `offset_of[T](field)` are compile-time
  constants for these types, so buffer sizes can be checked with
  `const` assertions.
- `std.gpu.bytes_of(x)` / `slice_as_bytes(xs)` give `[u8]` views of
  `copy` types without padding-byte undefined behavior (padding is zeroed
  for `@gpu_layout` types). Types must be `Pod` ("plain old data": `copy`,
  no pointers, no padding or explicitly zeroed padding), an auto trait.
- **Shader interop tooling** ([full], post-0.9): `andlang shader-bind
  shader.slang` (or `.hlsl`, `.wgsl`, `.glsl`, `.metal`, via the respective
  reflection tools) generates `@gpu_layout` structs and binding constants
  from shader reflection data, so CPU and GPU definitions cannot drift.

## 18.3 Objective-C runtime access [hw.objc]

Apple's frameworks are Objective-C, but the Objective-C runtime is a C
library. Andlang reaches it without Objective-C language interop:

```andlang
import objc.{Class, Id, sel, msg_send, AutoreleasePool}

fn create_device() -> Id? {
    // MTLCreateSystemDefaultDevice is a plain C function exported by Metal.
    const dev = unsafe { MTLCreateSystemDefaultDevice() }
    if dev.is_null() { None } else { Some(dev) }
}

fn device_name(dev: Id) -> String {
    const pool = AutoreleasePool.new()      // scoped; drains at end of block
    const name: Id = unsafe { msg_send(dev, sel("name")) }
    objc.nsstring_to_string(name)
}
```

- The `objc` package (written in Andlang over `objc_msgSend`,
  `sel_registerName`, `objc_getClass`, `objc_retain`, `objc_release`,
  `objc_autoreleasePoolPush/Pop`) provides:
  - `Id` (an owned, retained object pointer; `Drop` releases it; `.clone()`
    retains) and `WeakId`;
  - typed `msg_send` with the correct calling convention for each return
    type (including `objc_msgSend_stret` where the platform requires it);
  - selector and class caching in statics;
  - `AutoreleasePool` as a scoped type;
  - block (closure) support for completion handlers, as a library type
    implementing the Apple block ABI.
- Typed Metal bindings (`metal` package) are written on top of `objc`.
  This mirrors Rust's `objc2` and `metal` crates.
- **After 0.9:** `import objc "Metal/Metal.h"` will generate those bindings
  automatically from headers (D015). The runtime path remains available.

## 18.4 Volatile and memory-mapped I/O [hw.volatile]

```andlang
const UART_DATA: *mut u32 = 0x1000_0000 as! *mut u32

unsafe {
    std.ptr.write_volatile(UART_DATA, 'A' as u32)
    const status = std.ptr.read_volatile(UART_DATA.add(1))
}
```

- `read_volatile` and `write_volatile` are never elided, merged or
  reordered with respect to other volatile accesses.
- `std.sync.atomic.fence(order)` and `compiler_fence(order)` control
  ordering with normal memory and other threads.
- `std.mem.VolatileCell[T]` wraps a register for `@repr(C)` register-block
  structs.

## 18.5 Inline assembly [hw.asm]

```andlang
unsafe fn rdtsc() -> u64 {
    var lo: u32
    var hi: u32
    asm("rdtsc", out("eax") lo, out("edx") hi, options(nomem, nostack))
    (hi as u64) << 32 | lo as u64
}
```

- `asm(template, operands..., options(...))` follows the operand model of
  Rust's `asm!`: `in(reg) x`, `out(reg) y`, `inout(reg) z`, explicit
  registers, `clobber_abi("C")`, and options `pure`, `nomem`, `readonly`,
  `nostack`, `preserves_flags`, `noreturn`.
- Only allowed in `unsafe` code. `asm` becomes a keyword in the full
  profile.
- Supported on x86_64 and aarch64 first (C backend via GCC-style extended
  asm; LLVM backend via inline asm).
- `@naked` functions ([full]) contain only `asm`.

## 18.6 GPU-mapped memory [hw.mapped]

Memory returned by GPU APIs (mapped buffers) is exposed through
`unsafe` constructors that produce a scoped view:

```andlang
const view: mut ref [Particle] = unsafe {
    std.slice.from_raw_parts_mut(ptr as! *mut Particle, count)
}
```

The view is scoped, so it cannot outlive the mapping it borrows from when
wrapped by a binding package that ties it to a `scoped` mapping guard.

## 18.7 Kernels in Andlang [hw.kernels] [experimental]

Compiling a restricted Andlang subset (no allocation, no recursion, no
dynamic dispatch, `copy` and `@gpu_layout` data only) to SPIR-V, MSL or PTX
compute kernels is a post-0.9 goal, similar to rust-gpu and Mojo kernels.
Until then, kernels are written in a shading language and called through
layer 1–3 APIs.

The [proposed array experiment](../../design/array-pipelines.md) would
first lower an explicit, total integer pipeline with validated shapes
and disjoint outputs. Keep the sequential implementation as the oracle.
The experiment adds no kernel syntax or default device dispatch.
