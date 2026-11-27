# Interop and ecosystem strategy (long-term)

Andlang starts with no ecosystem. It succeeds by being useful *inside* other
ecosystems before it needs one of its own. These are long-term goals; the
only interop in v0.1 is hand-written `extern "C"` declarations.

## Priorities

| Priority | Capability | Notes |
|---|---|---|
| P0 | **C import** | `import c "sqlite3.h"` reads headers through libclang and exposes declarations to Andlang. No binding generator. |
| P0 | **C export** | Any package can build a static or shared library plus a generated `.h`. This is how every other language calls Andlang. |
| P0 | **Single-binary toolchain** | Bundled clang/lld and libc sysroots (or reuse `zig cc`) for C compilation and cross-compiling. |
| P1 | **Python extension modules** | Build backend like maturin, abi3 wheels, cibuildwheel support. Primary beachhead. |
| P1 | **JS/TS** | One build emits a `.wasm` + JS glue + `.d.ts`, per-platform Node-API addons, and a plain shared library for `bun:ffi`. Second beachhead. |
| P1 | **WASM Component Model** | Import and export WIT interfaces; `jco` for JS hosts. |
| P1 | **Build integrations** | Cargo `build.rs` helper crate, CMake, Bazel, Python build backend, npm. |
| P2 | **Rust crate bridge** | Read rustdoc JSON, generate an `extern "C"` shim crate, build once into one staticlib, cache by content hash, discard `target/`. |
| P2 | **JVM and .NET** | Panama (FFM) and P/Invoke bindings generated from exported C headers. |
| P2 | **LLM-assisted porting** | Translate permissively licensed libraries to native Andlang; verify by differential testing against the original through FFI. |
| P1 | **Graphics and GPU libraries** | wgpu-native, Vulkan, SDL3 GPU, D3D12 via `import c`; reference binding packages maintained by the project (D015) |
| P1 | **Apple frameworks via Objective-C runtime** | `objc` package over the runtime's C API; `metal` bindings on top ([hw.objc]) |
| P1 | **Tier-1 shared libraries** | same-compiler dylibs; dev builds link dependencies dynamically (D013) |
| P2 | **`@stable` ABI** | distributable binary libraries and plugins (D013, v0.8) |
| P3 | **Objective-C header import** | `import objc "Metal/Metal.h"`; after 0.9 |
| P3 | **Embedded CPython** | Call Python from Andlang, Mojo-style. Opt-in package only. |
| P3 | **C++ import** | Only after demand is proven. |

## Rules that keep interop cheap

- The C ABI is the universal boundary. Everything else (Python, Node, JVM,
  .NET) is generated from it.
- Rust dependencies never put Cargo's `target/` directory into the normal
  build. One bridge crate per project, one staticlib, cached by hash.
- Ownership crossing a boundary is explicit in the binding: who frees, with
  which allocator.
- No unwinding across any boundary (panics abort).

## Beachhead demo

Pick a slow, widely used JS/TS or Python library, reimplement it in Andlang,
and ship it as a drop-in package (Node-API addon + WASM + `bun:ffi`, or a
Python wheel). Publish side-by-side numbers against the original and against
a Rust implementation: runtime, build time, CI minutes and artifact size.
