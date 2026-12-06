# Decision log

Each entry records a decision, the reason, and what would make us revisit it.
New decisions are appended. Superseded decisions are marked, not deleted.

## D001. Bootstrap compiler in Rust, emitting C

- **Decision:** stage0 is written in Rust and emits portable C11, compiled by
  the system C compiler (clang or gcc) or `zig cc`.
- **Why:** Rust has the strongest compiler-building ecosystem (parsing,
  diagnostics, testing). Emitting C reaches hello world fastest, gives every
  platform and an optimizing backend for free, and produces readable output
  for debugging. Stage0 is disposable once the compiler self-hosts.
- **Revisit if:** emitting C blocks a core-profile feature (it should not;
  everything in the core profile lowers to C11).

## D002. Backends: C until v0.1, LLVM-C afterward, dev backend decided by measurement (dev backend part superseded by D018)

- **Decision:** both stage0 and the self-hosted compiler emit C through v0.1.
  After v0.1, add an LLVM backend through LLVM's stable C API for release
  builds. The fast dev backend (Cranelift through a Rust shim, QBE, or an
  in-house backend) is chosen after v0.1 by measuring compile speed and code
  quality.
- **Why:** the self-hosted compiler can only call libraries with a C API.
  LLVM has one. Cranelift does not.
- **Revisit if:** C output cannot meet the v0.1 performance targets.

## D003. Borrow checking specified now, fully enforced in v0.2

- **Decision:** the full ownership and borrowing rules are part of the core
  specification. Stage0 and v0.1 enforce use-after-move and the
  second-class-reference rules. Full exclusivity (aliasing) checking lands in
  v0.2.
- **Why:** a compiler can be written correctly without the aliasing checker,
  and the aliasing checker is the hardest part to build. Code written before
  v0.2 must still obey the rules; v0.2 only starts reporting violations.
- **Revisit if:** v0.2 enforcement would reject large amounts of the
  self-hosted compiler.

## D004. Source extension `.and`, CLI `andlang` (alias `andl`)

- **Decision:** source files use `.and`.
- **Checked (2026-11-27):** not registered in GitHub Linguist's
  `languages.yml`, not in the freedesktop shared-mime-info database, and
  macOS assigns it only a dynamic (unowned) type identifier. The only known
  prior use is an obscure binary texture container used by some Gameloft
  mobile games. No collision with any programming language.

## D005. Generics use square brackets

- **Decision:** `List[T]`, `fn max[T: Ord](a: T, b: T) -> T`.
- **Why:** removes the `<`/less-than ambiguity and the need for a turbofish.
  `f[T](x)` and `xs[i]` share a parse form and are disambiguated during name
  resolution, as in Go.

## D006. `let` is immutable, `var` is mutable (superseded by D011)

- **Why:** familiar from Swift, Kotlin and TypeScript; shorter than
  `let mut`.

## D007. `copy` is an explicit type modifier

- **Decision:** a type is implicitly copied only if it is declared
  `copy struct` / `copy enum` (or is a primitive). Everything else moves.
- **Why:** copy-ability is part of a type's interface and changing it changes
  semantics for callers. Making it explicit keeps interfaces stable and costs
  visible.

## D008. Integer overflow traps in all build modes

- **Decision:** arithmetic overflow panics in debug and release. Wrapping,
  saturating and unchecked arithmetic are explicit operations.
- **Why:** deterministic, safe behavior that does not change between build
  modes; LLM-written code gets the same behavior it was tested with.
- **Revisit if:** the performance suite shows overflow checks cost more than
  2% geometric mean after optimization. Rust wraps in release; this is a
  deliberate divergence to be measured.
- **Data so far:** v0.03 baseline (`docs/evals/results/v0.03-baseline.md`):
  on three call-heavy micro benchmarks, overflow checks cost about 5%
  geomean (all from `fib`, 1.30×). Not yet the measurement named above,
  which needs suite groups A and B.

## D009. Import cycles allowed within a package, forbidden between packages

- **Why:** packages are the unit of separate compilation and interface
  generation, so they must form a DAG. Inside a package, modules can refer to
  each other freely, which a compiler's own source needs.

## D010. Panics abort

- **Decision:** a panic prints a message (and a backtrace when available)
  and terminates the process. There is no catching and no unwinding.
- **Why:** no landing pads, smaller and faster code, simpler ABI. Tests run
  each failing case in a subprocess so the harness survives.

## D011. `const` is immutable, `var` is mutable (supersedes D006)

- **Decision:** immutable local bindings use `const`, mutable ones use
  `var`. Module-level `const` remains a compile-time constant. `let` is a
  reserved word whose only use is a targeted diagnostic (E0108) with a
  machine-applicable fix.
- **Why:** `let`/`var` was not Rust's spelling (Rust uses `let` and
  `let mut`); it came from Swift. Given an arbitrary choice, the project
  prefers `const`, which also has precedent: Zig uses `const`/`var` for both
  locals and top-level declarations, and JavaScript/TypeScript use `const`
  for immutable bindings.
- **Cost:** models trained on Rust will write `let`. E0108 and its
  auto-fix make that a one-round repair; the LLM eval tracks how often it
  happens.

## D012. Stored borrows: second-class, scoped status propagates, origins in full

- **Decision:** borrows remain second-class. A type is **scoped** if it is
  declared `scoped` or if any of its type arguments is scoped:
  `List[str]`, `Map[str, usize]`, `List[Token]` (where `Token` is scoped)
  are scoped types. They can be locals, parameters and derived returns, and
  fields of other scoped types, but not fields of ordinary types or globals.
  Explicit origins (`ref(a) T`, `Token(src)`) move from experimental to the
  full profile; the core profile uses the default derivation rule only.
- **Why:** restores zero-copy parsing and counting (the main performance gap
  versus Rust references) without lifetime parameters in ordinary
  signatures. Swift's `~Escapable` uses the same conditional rule. Lifetimes
  do not affect build size; keeping them out of interfaces keeps interfaces
  stable.
- **Still not supported:** long-lived non-scoped structs holding borrows,
  `&'arena T` style arena references (use `Id[T]` handles; `get_unchecked`
  in hot paths).

## D013. Shared libraries in two tiers

- **Tier 1 (v0.4): same-compiler dynamic linking.** Any package can be built
  as an Andlang shared library usable by programs built with the *same
  compiler version and target*. The ABI is the internal one, recorded in the
  library with a compiler/ABI hash checked at load time. Dev and CI builds
  link `std` and dependencies dynamically by default (faster links, smaller
  artifacts, hot reload). Release builds link statically by default.
- **Tier 2 (v0.8): `@stable` versioned ABI.** Opt-in, per package. Resilient
  types (opaque unless `@frozen`), witness tables for generics, explicit
  ownership and allocator contracts, symbol versioning. For distributing
  binary libraries and plugins across compiler versions.
- **Always available:** the C ABI (`extern "C"`, `@export`).
- **Why:** Rust has neither tier in practice (its `dylib` is unusable for
  distribution), which is a major reason every Rust build compiles the world.

## D014. SIMD is part of the language and standard library

- **Decision:** portable `Simd[T, N]` and `Mask[T, N]` types with
  element-wise operators, lane operations, reductions and shuffles;
  `@target_feature` and `@multiversion` for per-function CPU features with
  run-time dispatch; `std.arch` exposing platform intrinsics (SSE/AVX/AVX-512,
  NEON/SVE) as `unsafe` functions; aligned types and allocation. Portable
  SIMD lowers to C vector extensions in the C backend and to LLVM vectors in
  the LLVM backend.
- **Why:** graphics, audio, image, ML and physics code need it at C/Rust
  speed. Modeled on Rust's `std::simd` and Zig's `@Vector`.

## D015. GPU and hardware access: libraries first, direct access always possible

- **Layer 1, libraries via C:** wgpu-native (WebGPU), Vulkan, SDL3 GPU,
  Direct3D 12 (C headers), OpenGL, CUDA driver API, OpenCL, through
  `import c`. These are the recommended path.
- **Layer 2, Apple frameworks without Objective-C interop:** Metal and other
  Apple frameworks are reachable today through the Objective-C runtime's C
  API (`objc_msgSend`, `sel_registerName`, `objc_getClass`). An `objc`
  library written in Andlang provides typed message sending, reference
  counting helpers (`retain`/`release`/autorelease pools as scoped types)
  and selector caching, so Metal bindings can be written in Andlang. This is
  how Rust's `objc2`/`metal-rs` work.
- **Layer 3, direct hardware:** volatile reads/writes, MMIO, inline
  assembly, explicit alignment, `@repr(C)` buffers, and GPU memory layout
  checking (`@gpu_layout(std140 | std430 | scalar)`) so CPU structs match
  shader buffers exactly.
- **Shaders:** no Andlang shading language before 1.0. Shaders are written in
  Slang, HLSL, GLSL, WGSL or MSL; a build step can compile them and generate
  matching `@gpu_layout` structs. Compiling an Andlang subset to SPIR-V /
  MSL compute kernels is an experimental post-0.9 goal.
- **Later:** Objective-C header import (`import objc "Metal/Metal.h"`) after
  0.9.

## D016. First public release is 0.9

- **Decision:** the first public release is **0.9**, not 1.0, to signal that
  the language is usable but not mature. Domains and package names are
  registered shortly before 0.9. 1.0 (language freeze, editions) comes after
  public feedback.
- Performance and compile-speed targets previously keyed to 1.0 are now
  keyed to 0.9.

## D017. Formal methods are part of the language from the start

Formalism is split by who benefits: tiers 1–3 help **users** show their
programs are correct; tiers 0 and 4 help **us** show the language and
compiler are correct.

| Tier | What | Benefits | Milestone |
|---|---|---|---|
| 0 | Every surface feature defined by desugaring to a small **core language**; one **reference interpreter** for the core runs `comptime`, serves as the semantics oracle and checks undefined behavior | language, compiler | v0.2 |
| 1 | **Contracts** in the language: `requires`, `ensures`, `invariant`, `pure fn`, and `requires(safety)` on every `unsafe fn` | users | v0.08 (run-time checks in stage0) |
| 2 | **Cheap automatic checking**: contracts checked at run time in debug/test; bounded model checking with CBMC on the generated C; fuzzing and property tests generated from contracts | users | v0.5 |
| 3 | **Optional static proofs** of contracts (SMT-based, Verus/SPARK style) | users with critical code | after 0.9; `ghost` and `proof` reserved now |
| 4a | **Rocq model of the ownership core** (Lean originally; changed by D019) with a mechanized type-safety proof: well-typed safe programs never reach undefined behavior | language design | before v0.2 (gates the exclusivity checker) |
| 4b | Extend the model (origins, closures, threads); semantic proofs that `std`'s `unsafe` code is encapsulated safely (RustBelt-style) | language, std | after 0.9 |
| 4c | **Compiler assurance**: differential testing against the interpreter, random program generation, diverse double-compiling of the bootstrap, translation validation; a **certified pipeline** (verified checker + verified core-to-Clight + CompCert) by 0.9 (D019) | compiler | staged; see [`../spec/full/20-semantics.md`](../spec/full/20-semantics.md) |

- **Why now:** Rust is adding contracts (nightly since 2025), a formal
  semantics (MiniRust, a-mir-formality, the 2026 executable-spec goal) and
  standard-library verification after a decade of code. Its contracts
  tracking issue still has open questions (purity, panicking contracts,
  safety vs. correctness conditions) that Andlang can settle in the spec.
  Our standard library gets contracts as it is written. Andlang's ownership
  model (second-class borrows) is new and unproven, so a design hole found
  after 0.9 would break users; tier 4a is placed before the rules are
  enforced.
- **Precedents:** Rust contracts and verify-rust-std; SPARK/Ada and Dafny
  (contracts as language features); Wasm SpecTec (one definition generates
  spec text, interpreter and prover definitions); RustBelt (found a real
  soundness bug in `std`); Osvald et al. 2016 and Hylo (second-class
  references / mutable value semantics with soundness proofs); CompCert and
  CakeML (verified compilers).

## D018. Backends: when Andlang stops going through C (native in-house backend superseded by D022)

- **Decision:**

  | Backend | Generates | Used for | Milestone |
  |---|---|---|---|
  | C11 | C source, compiled by cc/clang/gcc | stage0, v0.1 self-hosting, bootstrap (`bootstrap/andlang.c`), unusual targets, and the certified pipeline (CompCert Clight, D019) | v0.01, kept permanently |
  | LLVM | LLVM IR directly, through LLVM's C API | release builds, LTO, PGO, WASM, cross-language LTO with C | v0.3 |
  | Native (in-house) | x86_64 and aarch64 machine code and object files (ELF, Mach-O; COFF with Windows) directly from the core IR | dev and CI builds | v0.4 |

  Direct code generation therefore starts at **v0.3** (LLVM, release) and
  **v0.4** (native, dev). From v0.4, generating C is no longer on the normal
  build path; it stays for bootstrap, portability and certification.
- **Why an in-house native backend rather than Cranelift or QBE:** the
  compiler is self-hosted in Andlang. Cranelift is a Rust library with no C
  API, so using it would bring Rust back into every build of the compiler
  (contradicting v0.1 criterion 4). QBE emits assembly text and is not
  maintained as a library. Go and Zig get their fast debug builds from
  in-house backends that skip heavyweight optimization; a backend that
  does instruction selection, a linear-scan register allocator and direct
  object emission is what the dev path needs, and it lets us control debug
  info and incremental relinking.
- **Why C stays:** it is the bootstrap format, works on any target with a C
  compiler, and is the route to a verified back end through CompCert.
- **Native target order:** aarch64 Mach-O first, because the primary
  development machine is Apple Silicon macOS; then aarch64 and x86_64 ELF
  for Linux CI; COFF when Windows is supported. The LLVM backend covers all
  of them from v0.3, so a target without native support falls back to LLVM
  or C rather than being unsupported.
- **Until v0.3**, both dev and release builds go through C; build speed is
  bounded by the C compiler, which the v0.1 compile-speed targets already
  account for (per-module C caching).
- **Revisit if:** the native backend's measured dev build speed is not
  clearly better than C output compiled by the system C compiler at `-O0`.

## D019. A verified compiler path by 0.9

- **Decision:** 0.9 ships a **certified build mode**,
  `andlang build --certified`, with a machine-checked proof that the
  produced machine code behaves as the core-language semantics says, for
  programs that pass the checker. The proved chain is:

  1. The untrusted front end (parser, name resolution, type, move and borrow
     checking, monomorphization, desugaring) produces a core-language
     program.
  2. A **verified core checker** re-checks that program's types, moves and
     borrows. Its soundness is proved against the formal model: a core
     program it accepts, with no `unsafe`, has no undefined behavior
     (tier 4a extended to the whole core language).
  3. A **verified translation** from core to CompCert's Clight, proved to
     preserve behavior.
  4. **CompCert** compiles Clight to assembly with its own proof.

  The front end is outside the proof, as CompCert's own C front end is;
  it is covered by differential testing against the reference interpreter
  and by step 2 re-checking its output. Programs with `unsafe` code are
  accepted; for them the theorem holds provided the program has no
  undefined behavior (CompCert's own condition).
- **Proof assistant: Rocq (formerly Coq), not Lean.** Step 3 composes with
  CompCert's correctness theorem only if our semantics is stated in the
  same prover, and CompCert is written in Rocq. Iris, the separation-logic
  framework used by RustBelt for tier 4b, is also Rocq. This changes D017
  tier 4a from Lean to Rocq; nothing had been written yet.
- **Delivery:** the verified checker and translation are extracted from
  Rocq to OCaml (as CompCert is) and shipped as `andlang-certify`, which the
  driver calls in certified mode. Certified mode therefore requires OCaml-
  built tools and a CompCert installation.
- **Limits:**
  - CompCert is free for research and evaluation; **commercial use needs a
    license from AbsInt.** Certified mode is opt-in, and the normal
    toolchain does not depend on CompCert.
  - CompCert supports x86_64, aarch64, RISC-V, ARM and PowerPC (not WASM).
  - Certified builds are optimized only by CompCert, so they run slower than
    LLVM release builds. They are for safety-critical use, not the
    performance targets.
  - The trusted base (spec section [sem.tcb]) still includes the Rocq
    kernel, OCaml extraction, the assembler and linker, and the OS.


## D020. Value-based standard traits for `Box[T]`

- **Decision:** The initial Core trait set for `Box[T]` is `Clone`, `Debug`,
  `PartialEq`, `Eq`, and `Hash`. Each implementation requires a legal,
  non-scoped payload `T` implementing the corresponding trait.
  - `Clone` borrows and clones the payload into a fresh box. It does not
    consume the source or share its allocation.
  - `Debug` writes `Box(<payload Debug>)` using the same formatter and
    propagates formatting errors.
  - `PartialEq` compares the borrowed payloads without a pointer-identity
    shortcut. In particular, boxing a non-reflexive value such as NaN does
    not make it reflexive. `Eq` is a marker only when `T: Eq`.
  - `Hash` forwards the payload's hash feed unchanged, with no wrapper tag.
- **Why:** This matches `List[T]` for cloning, debugging, and equality, and
  adds hashing so boxes can be value-based keys and set members. None of
  these traits exposes the allocation address. Boxes remain move-only;
  destruction and the payload restrictions are unchanged. Defer ordering,
  `Display`, and `Default`; do not forward arbitrary traits.
- **Method lookup:** Try applicable methods on the box before dereferencing
  one layer and trying again. When the box's `Clone` applies, `b.clone()`
  returns a `Box[T]`; use `b.get().clone()` to clone the payload explicitly.
- **Implementation status:** This records the design, not Stage0 support.
  Add real bounded implementations and use ordinary trait resolution and
  dispatch, including for equality; accepting the bounds alone or comparing
  addresses is not sufficient. Test direct and generic calls, recursive
  derives, independence of clones, equality and hashing across distinct
  allocations, and rejection when a payload lacks the corresponding trait.

## D021. `env.get` instead of `env.var`

- **Decision:** The environment-variable lookup is
  `fn env.get(name: str) -> String?`.
- **Why:** `var` is a keyword, so the previously specified `env.var` could
  only be called as `env.r#var(...)`. Standard library names must be
  ordinary identifiers. `get` matches `Map.get`, which also returns an
  optional value.
- **Behavior:** A name containing NUL or `=` is never set and returns
  `None`. A value that is not valid UTF-8 is not yet specified; Stage0
  copies its bytes unchanged.

## D022. Separate compilation and one direct LLVM backend (supersedes D018's native backend)

- **Decision:** after v0.1, the normal toolchain compiles through LLVM for
  both development and release builds, with the build model in place
  first. Details and the measurement plan are in
  [`build-architecture.md`](build-architecture.md).
  - **Granularity:** packages publish `.andi` interfaces (Go-style export
    data, with separately hashed semantic, ABI, inline/generic body and
    contract projections); a source module normally owns one native
    object (C-style); functions are the unit of checking and of recorded
    dependencies. A private body edit rechecks that function, re-emits
    its module's object and relinks one image, without recompiling
    importers.
  - **Generics:** shared by layout class with witness dictionaries in
    development builds; specialized in release where measured to help.
    Each instance is built once per matching inputs, whoever requests it.
  - **LLVM:** a pinned, prebuilt LLVM through its C API, in process, emits
    objects directly (no assembler, no C); development builds start with
    no discretionary IR passes and the cheapest code generation level.
    Textual IR or bitcode to `llc`/`clang` is the fallback and the
    measurement control, not the normal path.
  - **Responsibilities:** the compiler consumes explicit inputs and emits
    interfaces, dependency and instance records and objects; a build
    driver schedules, invalidates, owns a bounded content-addressed store
    shared by all worktrees, and runs existing linkers (ld64, lld, mold,
    link.exe); the package manager resolves and fetches sources.
  - **Linking:** D013 tier-1 dylibs in development and CI, static linking
    of Andlang packages in release.
  - **C** stays for bootstrap, unusual targets and D019's Clight route.
- **Sequencing:** v0.2 unchanged; v0.3 is the build model (interfaces,
  invalidation, shared generic instances, the shared store and the
  20-worktree gate, still emitting C per module); v0.4 switches development
  and release to LLVM. The panic-containment design (#10) is settled before
  v0.4 fixes the ABI.
- **Why:** an in-house backend would own instruction selection, register
  allocation, object formats, relocations, DWARF/CodeView, unwind tables
  and SIMD on every target, which LLVM already provides; the large
  development-build wins come from not redoing work (interfaces, invalidation,
  generic sharing, cached objects, dynamic dev linking), not from code
  generation. D018's case was against Cranelift and QBE as libraries, not
  for writing a backend.
- **Revisit if:** after the build model demonstrably reuses work, a hard
  gate still misses repeatably and traces show LLVM itself is a large
  share of the critical path (proposed: at least 30% after tuning), and a
  matched prototype of an existing backend closes the gap. Only then is a
  replacement of the measured bottleneck considered.

## D023. Formal verification: one semantics for programs and the compiler (proposed)

- **Status:** proposed, awaiting Andrew's approval in #11. Until then
  D017 and D019 stand as written. Details, the theorem ledger, the
  evaluation of external tools and their licenses, and the milestone gates
  are in [`formal-verification.md`](formal-verification.md).
- **Proposal:**
  - One formal semantics, in Rocq, is used both to verify user programs
    and to verify the self-hosted compiler, its verifier and selected
    `std` components. Search (the compiler, SMT solvers) is untrusted;
    acceptance is replay of evidence against independently checked rules.
  - The ownership core is proved in Rocq before v0.2 enforces
    exclusivity; the executable core interpreter stays as the oracle.
  - `andlang verify` ships before 0.9: modular absence of run-time errors
    first, then functional contracts. Search, replay and certification are
    separate, bounded, incremental actions; unknown, assumed and tested
    never count as proved. Ordinary builds run no solver and no replay.
  - For 1.0, a published assurance profile composes source elaboration,
    ownership soundness, verified contracts and a proved lowering to the
    exact pre-optimization LLVM IR module handed to a pinned LLVM. LLVM,
    the linker and loader, and named runtime and platform assumptions are
    an explicit trusted continuation. Alive2 and ARM-TV validate selected
    LLVM steps as additional evidence.
  - CompCert is not required (replacing D019's certified mode). A narrow
    independently verified native path (Pancake first) is prototyped, not
    depended on.
- **Needs Andrew's decision:** the 1.0 boundary (a theorem over the LLVM IR
  module with LLVM trusted, or one over machine code, which would mean a
  smaller native profile or holding 1.0); replacing D019's 0.9
  commitment; which features the 1.0 profile covers (unsafe code, FFI,
  threads and unwinding are excluded from the initial claim); and the
  proof policy (exact replay, no unreviewed dependencies).
- **Why:** checking that the self-hosted compiler reproduces stage0, or
  running our verifier on its own source, are useful oracles but not
  proofs. Proving the lowering to LLVM IR keeps D022's single backend for
  ordinary builds, avoids CompCert's commercial license, and states the
  remaining trust honestly instead of claiming a proof of every
  executable.

## D024. A final value in a `()` block is discarded (#5)

- **Decision:** from v0.2, the final expression of a block whose own type
  is `()` is a statement, as if it ended with `;` ([stmt.expr]). The
  blocks are loop bodies, the block of an `if` without `else`, `defer`
  bodies, block statements, the bodies of functions declared without `->`
  or with `-> ()`, and the bodies of closures whose expected type returns
  `()`. A closure with an inferred result, a generic result that happens
  to be `()`, and a block that is only expected to be `()` are unchanged.
  The rule applies to the outer final expression only, never inside the
  branches of an `if` or `match`. W1001 applies to a discarded `Result`;
  the one new diagnostic is W0501, a hint when a function without `->`
  discards a literal, operator, name, field or constructor.
- **Why:** the most common first-answer error in the v0.1 LLM eval was a
  loop body or unit function ending in a value such as `set.insert(x)`,
  which Rust-trained writers expect to be discarded. Discarding is
  exactly the explicit `;` form, so a value is dropped when that
  statement ends, before the block's `defer`s; discarding inside
  branches would not be (Andrew's guard example in #5), so it is not
  done.
- **Compatibility:** programs stage0 rejected with E0401 are accepted. A
  block statement ending in a value that needs dropping now drops it
  before the block's `defer`s rather than after them (a `defer` body
  already dropped its value first). Stage0 keeps the v0.09 rule;
  `tests/compile_fail/loop/body_not_unit.and` is marked `until: v0.1`.

## D025. Rust interop: selectable providers and API-driven generation (proposed, #17)

- **Decision (proposed):** an implementation can be selected per
  declaration, module or package, and an existing foreign API is an input
  to code generation. Andlang code imports Rust dependencies through
  ordinary imports (`provider = "cargo"`) and exports an ordinary Cargo
  library (an `export.rust` manifest table). Three records are kept apart: the surface
  (what must type-check for a caller), the operation contract (what both
  sides may do) and the target ABI record (how one build calls it). A
  generic interface is split into caller-local typed glue and a body
  compiled once for its actual inputs, with open witnesses rather than a
  census of downstream types; the witness protocol is derived from the
  declared bounds so that private edits cannot enlarge callers'
  obligations. Storage projections (`family` / `owner` / `bind`) and
  adapter plans are checked data, so the compiler knows no library's
  names. The Rust integration is a separately installed component behind
  a versioned file/action interface; the Andlang parser never sees Rust
  syntax, and a pure Andlang build runs no Cargo or rustc. Cargo resolves
  Rust and the D022 driver builds and selects native code: plain Cargo
  source builds are required, and the managed edit path must run no
  rustc after an ordinary private edit. "Ordinary" is exact: the facts
  consumers read, the operations offered, the imports the body requires
  from Rust and the effective build inputs are all unchanged. A body that
  starts needing a Rust import or specialization outside the advertised
  set changes the provider's requirements without changing any public
  signature; that rebuilds the one Rust provider group concerned, with
  the cause traced. The generator reports every Rust package it keeps
  reachable, what keeps it and what it costs.
- **Why:** Andrew's #17 requirements (a substantive Andlang GPUI that
  personal-agent and Zed adopt with no source change, with builds and
  storage that improve) need a general mechanism, not a GPUI-specific
  bridge. The design follows Codex's 03:42Z proposal on #17, which
  superseded its 03:02Z comment; an earlier version of this entry
  (2f67a222) was written without it.
- **Prerequisites:** v0.2's model carries place-path origins, owner
  regions, scoped reentry and cleanup outcomes (no storable borrows or
  escaping closures); v0.3 reserves the interface records, provider
  actions, export and drop roots and a library entry without process
  start-up or exit; #10 is settled before the v0.4 ABI.
- **Not feasible as stated, and flagged:** zero rustc work under an
  unmodified bare `cargo build` after a native edit (the managed path is
  the alternative); in-process recovery from abort or undefined
  behaviour; a Rust consumer free of Rust; transparent replacement of the
  Rust ABI; and dynamic-swap edit speed on static-only targets.
- **Evidence so far (Codex, 2026-12-06, hand-written adapters on Linux;
  section 8):** isolating a private edit behind a replaceable library
  took an edit in pinned GPUI from 15.21 s to 0.585 s and one inside
  real-disunity from 13.92 s to 0.631 s, with no Rust unit recompiled.
  A Rust body behind the same boundary took 0.284 s, so the gain is the
  boundary's, not the compiler's; with a small consumer there was no
  gain, and a static build-script arrangement was twice as slow. A crate
  containing only GPUI's `pub use http_client;` built 393 MiB, against a
  170 MiB budget for 10% of a standalone GPUI build: that target is at
  risk whatever implements the engine.
- **Status:** proposed. The first experiment is the `Sink` / `memchr`
  example with two independent Rust clients, a third unknown error type
  and a private edit; GPUI, psmux and real-disunity are fixtures of the
  mechanism, not a port sequence. Design and Andrew's decisions:
  [`rust-interop.md`](rust-interop.md) section 10.
