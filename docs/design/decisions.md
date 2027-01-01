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

## D005. Generics use square brackets (superseded by D026)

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

**Scope.** This is the default. [#10](https://github.com/acoliver/andlang/issues/10)
also requires an opt-in containment design for trusted hosts before
v0.4 fixes the ABI. See [panics in libraries](../spec/full/10-errors.md#104-panics-in-libraries-errlib-full).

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

**Schedule amended by D022.** The [build plan](build-architecture.md#10-milestones-and-unresolved-risks)
moves tier 1 from v0.4 to v0.3, with C-backed objects. Tier 2 stays at v0.8.

- **Tier 1 (v0.3 under D022).** Any package can be built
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

<a id="d016-first-public-release-is-09"></a>

## D016. First public release is 0.9 (release date superseded by D032)

- **Decision:** the first public release is **0.9**, not 1.0, to signal that
  the language is usable but not mature. Domains and package names are
  registered shortly before 0.9. 1.0 (language freeze, editions) comes after
  public feedback.
- Performance and compile-speed targets previously keyed to 1.0 are now
  keyed to 0.9.

## D017. Formal methods are part of the language from the start

**Schedule updated.** D023 brought static verification of user
programs forward to before 0.9 and superseded D019's CompCert route.
D028 added contract adequacy and independent requirements. D031 makes
proofs for all of `std` a condition of 1.0. See the
[current milestones](../roadmap/README.md) and
[example for application developers](../verification.md).

Tiers 1–3 let developers check their programs. Tiers 0 and 4 supply the
semantics and evidence behind those checks, including proofs of the
library functions applications call.

| Tier | What | Benefits | Milestone |
|---|---|---|---|
| 0 | Formal semantics for every shipped feature, with an executable Core interpreter | language, compiler | Core interpreter in v0.2. Further interpreter checks are planned. |
| 1 | **Contracts** in the language: `requires`, `ensures`, `invariant`, `pure fn`, and [safety obligations](../spec/full/19-contracts.md#194-safety-contracts-contractsafety-core) on public unsafe functions | users | v0.08 (run-time checks in stage0) |
| 2 | **Cheap automatic checking**: contracts checked at run time in debug/test; bounded model checking with CBMC on the generated C; fuzzing and property tests generated from contracts | users | v0.5 |
| 3 | Static verification of user programs with independent replay (D023, D028) | users | v0.5 safety preview, v0.6 functional contracts, v0.7 stable subset |
| 4a | **Rocq model of the ownership core** (Lean originally; changed by D019) with a mechanized type-safety proof: well-typed safe programs never reach undefined behavior | language design | before v0.2 (gates the exclusivity checker) |
| 4b | Extend the model and prove safe encapsulation of `unsafe` library code | language, std | [All of `std` before 1.0](../roadmap/formal-plan.md#standard-library-proofs-before-10), including unsafe internals |
| 4c | [Compiler assurance](../spec/full/20-semantics.md) through the exact pre-optimization LLVM input (D023) | compiler and users | reference artifact by 0.9, approved profile at 1.0 |

- **Why now.** Specifying the ownership rules and contracts early lets
  us correct design errors before callers rely on them. The [ownership
  model](../../formal/README.md) passed its proof gate. Transferring
  the result to the source checker is separate work.
- **Precedents:** Rust contracts and verify-rust-std; SPARK/Ada and Dafny
  (contracts as language features); Wasm SpecTec (one definition generates
  spec text, interpreter and prover definitions); RustBelt (found a real
  soundness bug in `std`); Osvald et al. 2016 and Hylo (second-class
  references / mutable value semantics with soundness proofs); CompCert and
  CakeML (verified compilers).

## D018. Backends: when Andlang stops going through C (native in-house backend superseded by D022)

**Historical schedule.** D022 moved the build model to v0.3 and direct
LLVM for both development and release to v0.4. D023 replaced the
certification route. See the [current plan](../roadmap/post-0.1.md).

- **Original decision:**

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

## D019. A verified compiler path by 0.9 (certified CompCert mode replaced by D023)

**Historical decision.** D023 replaced the following plan. Neither the
CompCert backend nor the command below is a release requirement.

- **Original decision:** 0.9 would ship a **certified build mode**,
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
  - **C** stays for bootstrap and unusual targets. D023 superseded
    D019's planned Clight route.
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

## D023. Formal verification: one semantics for programs and the compiler

- **Status:** approved by Andrew on 2026-12-06
  ([#17](https://github.com/acoliver/andlang/issues/17#issuecomment-7453910050), #11), with the initial assurance profile below. It
  replaces D019's certified CompCert mode and D017's choice of prover.
  Details, the theorem ledger, the evaluation of external tools and their
  licenses, and the milestone gates are in
  [`formal-verification.md`](formal-verification.md).
- **Decision:**
  - One formal semantics, in Rocq, is used both to verify user programs
    and to verify the self-hosted compiler, its verifier and `std`.
    D031 sets the deadline for complete library coverage.
    The compiler and solver search for evidence. Independent replay
    determines whether to accept it.
  - The ownership core is proved in Rocq, and the proof independently
    replayed, before the v0.2 checker is implemented; the executable core
    interpreter stays as the oracle. #15 and #16 are mandatory
    rejections.
  - `andlang verify` ships before 0.9: modular absence of run-time errors
    first, then functional contracts. Search, replay and certification are
    separate, bounded, incremental actions; unknown, assumed and tested
    never count as proved. Ordinary builds run no solver and no replay.
  - The 1.0 proof boundary is the exact pre-optimization LLVM IR module
    handed to a pinned LLVM: a published assurance profile composes source
    elaboration, ownership soundness, verified contracts and a proved
    lowering to it. LLVM, the linker and loader, and named runtime and
    platform assumptions are an explicit trusted continuation. Alive2 and
    ARM-TV validate selected LLVM steps as additional evidence.
  - CompCert is not required. A narrow independently verified native path
    (Pancake first) is prototyped, not depended on.
  - A proof is accepted only by independent replay.
- **Initial assurance profile:** safe, sequential, abort-only code on
  Linux x86-64, Linux AArch64 and macOS arm64, each subject to the same
  target evidence. Every shipped feature is formally defined. A coverage
  manifest and expansion plan are published and reviewed at stages,
  distinguishing what is proved, assumed, tested and open; the profile is
  never narrowed silently, and the final 1.0 matrix is settled at those
  reviews. Abort-only here does not remove #10's requirement for
  recoverable containment in a host.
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
  already dropped its value first). Stage0 keeps the v0.09 rule
  **(stage0 exception superseded by D033)**;
  `tests/compile_fail/loop/body_not_unit.and` was marked `until: v0.1`.

## D025. Rust interop: selectable providers and API-driven generation (#17)

- **Decision:** an implementation can be selected per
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
- **Status:** the direction is approved by Andrew ([#17](https://github.com/acoliver/andlang/issues/17#issuecomment-7453910050),
  2026-12-06); nothing of the generator is built. Both compilers accept
  `provider = "cargo"` dependencies in `[dependencies]` and leave them to
  the build driver ([pkg.manifest]); no declarations are projected yet,
  so the alias is not importable. Both experiments of
  `rust-interop.md` section 9 run alongside the v0.2 core work, outside
  its gates; the interface records are reserved before v0.3 freezes,
  containment (#10) is settled before the v0.4 ABI, and the full
  integration stays staged toward v0.8. GPUI, psmux and real-disunity
  are fixtures of the mechanism, not a port sequence, and no application
  port is a release gate.
- **How a GPUI replacement is judged** (Andrew, same comment): three
  configurations are measured separately against the matched original.
  Native GPUI used from Andlang gets the full Andlang build economics,
  and the Rust option adds no Cargo build, adapter generation, duplicate
  engine compilation or Rust dependency to a native graph. The same GPUI
  exposed to Rust may cost somewhat more, but including that cost it
  must build faster than the original Rust GPUI, or it fails. Unchanged
  consumers (personal-agent, Zed) must show a real net improvement in
  compile time, reported for the whole application and as GPUI's
  marginal contribution; one Andlang module among Rust ones may gain
  less. The project targets (at least 3x cold, 5x private edit, at most
  10% of the intermediate bytes, 2x CI, at most 5% frame cost) are kept,
  and misses are reported.
- **Sibling crates:** a focused split, feature change or patch at the
  owner of an immediately relevant dependency (`http_client`) is allowed
  when it preserves the promised interface, behaviour and Rust type
  identity, leaves application and test sources alone, and is disclosed
  so that results with and without it can be compared. It is not licence
  to port a dependency stack or narrow the API; if success comes to
  depend on a chain of unrelated ports, the scope goes back to Andrew.
- **Backend independence:** the C path is used to test these interfaces
  now, without C-only tuning; the comparisons are repeated with direct
  LLVM objects in v0.4.

## D026. Generics use angle brackets (supersedes D005, #6)

- **Decision:** `List<T>`, `fn max<T: Ord>(a: T, b: T) -> T`,
  `List<i64>.new()`, with no turbofish. In a type or a declaration `<`
  always opens generic arguments. In an expression, `<` after a path is
  tried as generic arguments and accepted only if the arguments have the
  shape of types, the list closes with `>` (a closing `>>`, `>=` or `>>=`
  is split), and the next token cannot continue a comparison: one of
  `( ) ] } , . ? ; == != && || : =>`, a line end, or another closing `>`.
  Otherwise it is a comparison. The rule uses tokens only, never types
  or name resolution, and `xs[i]` is always indexing.
- **Why:** familiarity and ease of porting for people coming from Rust,
  Java, C# and C++, and a parse that no longer waits for name resolution
  (D005's `f[T](x)` against `xs[i](x)`). The prototype read the whole
  converted corpus identically (1,452 programs, 3,463 bracket pairs).
  The LLM A/B found no problem and no benefit, so no gain in LLM
  performance is claimed.
- **Known trap:** `f(a < b, c > (d))` reads as the generic call
  `a<b, c>(d)`, as in C#. It is reported with E0204, which says to
  parenthesize a comparison.
- **Order:** the specification text and the ambiguity rule first; the
  corpus is rewritten mechanically by `andlang fmt` once stage0 no longer
  has to parse the self-hosted compiler (v0.2 gate 7).
  [`angle-brackets.md`](angle-brackets.md) has the prototype, the corpus
  run and the A/B.

## D027. A move into a parameter is written `take` (#7)

- **Decision:** from v0.2, passing a named place of a non-copy type to a
  `take` parameter is written `f(take x)`. A temporary, a literal, a call
  result and a value of a copy type need no marker. `take` moves out of
  any binding that owns its value: `var`, `const` and an incoming `take`
  parameter. Assigning to a binding again still needs `var`. A consuming
  method receiver (`x.into_bytes()`) is not marked; when a later use
  fails, the diagnostic names the method that consumed the value and
  where.
- **Why:** a call that ends the life of its argument reads the same as
  one that borrows it, and the use-after-move error then appears far
  from the cause. Measured on the compiler: 16,900 calls, 503 of which
  move a named place into an argument, so the marker is rare where
  nothing moves and present where something does. 402 of those move a
  `const`, which is why `take` cannot stay limited to `var`. Marking
  receivers would touch 27 calls and make method chains noisier for
  little gain.
- **Compatibility:** stage0 first accepts `take` on `const` and `take`
  bindings (it reported E0503), so that code with the marker builds with
  both compilers. The self-hosted compiler then requires the marker,
  with a machine-applicable fix, and the corpus is rewritten with it.
- **Status:** approved by Andrew on 2026-12-06 ([#17](https://github.com/acoliver/andlang/issues/17#issuecomment-7453910050)).
  Both steps are done. The self-hosted compiler reports E0507 with a fix
  that inserts the marker, and its new `check --fix` applied it to the
  corpus: 588 sites in the compiler and the tests, and 7 in the standard
  library. The 161 measured in the library earlier is not reproduced:
  the census scripts are lost, and counting a generic function once per
  instance would explain it but is unverified. Every library function is
  checked, generic ones once per instance the corpus creates, and a scan
  of the library's calls to its own `take`-parameter functions found no
  other site.
  Both compilers now name the consuming method and the line of the
  receiver move in E0505 advice. The related span points to the receiver
  selected by move analysis; the primary span remains the later use.

## D028. Checked intent: adequacy, protocols and protected claims (#11)

- **Status:** adopted on 2026-12-08 by the compiler lead, to whom Andrew
  delegated design and merge decisions for this repository. Extends
  D023; the 1.0 proof boundary is unchanged. The plan, with the coverage
  matrix for the requirements Andrew added to
  [#11](https://github.com/acoliver/andlang/issues/11), is
  [`../roadmap/formal-plan.md`](../roadmap/formal-plan.md). The designs
  merged from #36 ([`contract-adequacy.md`](contract-adequacy.md),
  [`protocols.md`](protocols.md)) are adopted with the amendments below.
- **Decision:**
  - Three judgments are reported separately and never substituted:
    implementation (the body meets its contract), adequacy (the contract
    covers what is required) and requirements (the contracts compose to
    independently stated laws).
  - One logic and one grammar. Specifications and proofs are Andlang
    modules of `ghost` and `proof` items; there is no second file type.
  - Evidence: proved only by Rocq replay; refuted or weak only by a
    witness that `andlang interp` (or the Rocq model, for proof-only
    clauses) has run. An unreplayed solver answer is a candidate.
    The amendment for #267 below adds three cases.
  - Outcomes, clause and site identities, and duties are part of the
    executable core. A duty is a must-settle value the ownership checker
    enforces on every exit.
  - Foreign functions are host bindings, declared models or unsupported;
    every result that rests on a model is conditional on it by name.
  - Protected intent: a package's claim set is compared with the one at
    the merge base, under a policy the candidate cannot edit. The
    compiler reports; the build driver enforces.
  - Mutation is used to measure our own tests, never as proof evidence.
- **Changes to v0.2:** #35 joins #15 and #16 as mandatory rejections;
  the lexer pilot gains an adequacy check; the interpreter runs foreign
  functions through bindings and models.
- **Why:** an agent can write a body, its tests and its contract from
  one misunderstanding, and they will agree. Evidence is worth having
  when the question was fixed before the answer, when a pass says what
  it covered, and when nothing is believed because a tool said so.
- **Amendment for application verification**
  ([#267](https://github.com/acoliver/andlang/issues/267)), approved by the
  compiler lead on 2026-12-23
  ([review](https://github.com/acoliver/andlang/pull/269#issuecomment-7987483192))
  and effective when [#269](https://github.com/acoliver/andlang/pull/269)
  merges. Two different permitted results show that a contract is
  ambiguous. They cannot show that its only permitted result is wrong, or
  that it permits none. Three kinds of evidence are added, each for one
  judgment:
  - A requirement's law for one postcondition is weak when one permitted
    result at a required, admitted entry satisfies the requirement's
    earlier postconditions and falsifies that one.
  - A clause in a public contract or requirement is refuted as undefined
    by a replayed trap at the point where it is evaluated. A precondition
    runs at entry, after the earlier preconditions held. An `old` operand
    is captured at entry, and no postcondition guards it. The rest of a
    postcondition runs on a possible result, even one that no body
    returned, after the earlier postconditions held. A requirement's
    postcondition runs only on results the public contract permits.
  - The feasibility of a public contract is refuted by an admitted entry
    that has been run and a Rocq proof that every possible result there
    makes some postcondition false. This judges the postconditions
    together, not any one of them. An undefined clause does not count as
    false.

  None of these says that a body is wrong. The Gate 4 pilot (D030) keeps
  its rules.

## D029. Smaller decisions of 2026-12-08

Decided by the compiler lead under the same delegation; each was open
on an issue or in the interpreter's design note.

- **Writing to an immutable `static` through a raw pointer is undefined
  behavior** ([ub.immutable]). Measured: the compiled program keeps
  printing the old value at both optimization levels; the interpreter
  stops.
- **Pointer arithmetic on a pointer to a local or a field:** one past
  the end may be computed ([ub.bounds]); whether that pointer equals a
  pointer to another object is unspecified, since layout is
  ([abi.layout]). The interpreter stops instead of answering, and that
  stays.
- **`powf` of an `f32`** originally stayed refused because constant
  folding and the library call could differ by one rounding step.
  Both emitters now route single-precision powers through the same
  runtime call, including for constant operands. This removes the
  reason for refusal on a given target. Cross-target agreement remains
  a separate floating-point coverage question.
- **`Map.remove`** being linear per call is a defect of `std`, fixed
  there; the fixture is not shrunk.
- **Manifests:** the self-hosted reader must reject what stage0 rejects
  (#37). `[workspace]` is accepted and ignored by both compilers; the
  build driver owns it. A library package is checked and tested from
  `src/lib.and` (#33).
- **Instance names** become a function of declaration identity and type
  arguments, with the v0.3 interface work (#31).
- **`test` with a filter that matches nothing** is an error (#37).
- **A provider dependency on a registry package** must give a `version`
  (#37).
- **Standard library:** [`../spec/core/stdlib.md`](../spec/core/stdlib.md)
  is the reference for #25; `std` changes to match it unless a PR
  changes both.
- **The interpreter refuses by function, when a run reaches it.** A
  function with a form not ported yet stops the run when it is called,
  with status 3 and the name of the form. A program is no longer
  refused for having such a function. A refusal is still an answer
  that claims nothing: the run has no result, and says why.

## D030. The gate 4 pilot: clause functions, core goals, observed calls

- **Status:** adopted on 2026-12-08 by the compiler lead, under the
  delegation of D028. The design, with the measurements behind it, is
  [`contract-pilot.md`](contract-pilot.md). The [gate 4 report](../../formal/pilot/Report.md)
  now covers `byte_is`, `same_bytes` and `bytes_at`. Its 20 rows are
  conditional on the named premises. General proof generation remains
  planned.
- **Decision:**
  - A contract clause is lowered once, as a function of the executable
    core that returns `bool`. The checker records each clause check it
    builds; the checked IR and the C do not change.
  - A clause is identified by its function, its kind and its position
    among the function's clauses of that kind. A check site is
    identified by its function, its desugaring rule and its position
    relative to the function.
  - A goal is a statement about runs of the core: a site is safe, a
    clause holds, a call is permitted, a clause is defined
    (implementation), and the result is determined by the `ensures`
    clauses alone (adequacy).
  - The compiler exports the functions and the goals as Rocq terms.
    Proofs are written by hand against the exported statements and
    replayed with the audit `formal/` already has. No solver.
  - A weak contract is shown by a call the interpreter observed in a
    real run: the `ensures` clauses hold for the result returned and
    for a different one.
  - A panic while a clause is evaluated is that panic, as both
    compilers and the interpreter report it today; [contract.check]
    says so, and `contract/requires_panics.and` and
    `contract/ensures_panics.and` pin it.
- **Why:** adequacy is about the contract without the body, and a
  witness needs a clause evaluated on a result the body did not return.
  Neither can be done while a clause is a few blocks inside its
  function. Stating goals over the core's runs uses the checks the
  core already has, so no second reading of the program has to be
  trusted.
- **Named premises of the pilot's result:** the Rocq definitions of the
  fragment's operations, and the export, are tested and not proved; a
  `str` is at most `usize.MAX` bytes long.

## D031. Prove the entire standard library before 1.0

- **Decision (2026-12-22).** Require machine-checked proofs for every
  shipped implementation in `std` before releasing 1.0. This makes the
  target in [#211](https://github.com/acoliver/andlang/issues/211) a
  release condition. The [library proof plan](../roadmap/formal-plan.md#standard-library-proofs-before-10)
  sets the coverage and replay criteria.
- **Why.** An application proof that assumes a library's contract still
  depends on the library meeting it. Verify the actual implementation,
  the adequacy of the contract and the independent requirements.
- **Evidence.** Check ownership for all library bodies before 0.9 and
  prove the contracts of the reference programs' library dependencies
  by 0.9. Before 1.0, independently replay proofs for all of `std` in
  Rocq. The [Lean pilot](https://github.com/acoliver/andlang/pull/231#issuecomment-7721475260)
  remains a research comparison. Any change of proof system would need
  a separate decision and equivalent checked evidence.
- **Scope.** The library requirement applies even outside the initial
  D023 compilation profile. Keep external platform assumptions explicit.
  An unproved library body cannot be classified as an external assumption.

## D032. Nightly releases, and a release for every 0.x version

- **Decision (Andrew, 2026-12-23).** Publish nightly builds of `main`, and
  publish each 0.x milestone as its own 0.x release. This supersedes the
  clause of D016 that made 0.9 the first public release. The 0.9 targets,
  the registration of names before 0.9 and the 1.0 freeze stay as they are.
- **Nightlies.** A scheduled run builds one `main` commit on macOS arm64,
  Linux x86-64 and Windows x64, tests the unpacked archives and publishes
  them as a prerelease. If a platform fails or gets no runner, nothing is
  published and the last good nightly stays linked.
- **Versions.** The tag `v0.N.0` publishes 0.N. It must match the version
  in `compiler/andlang.toml` and is pushed once the milestone's exit
  criteria pass. Fixes to it are `v0.N.1` and so on. The release notes list
  the premises that are still assumed, from the
  [trust table](../roadmap/formal-plan.md#trust-is-temporary). Releases
  before 0.9 are marked as prereleases on GitHub.
- **0.1.** `v0.1.0` is tagged on a `main` commit that contains the release
  workflow, while the manifest still says 0.1.0. The commit measured for
  the [v0.1 results](../evals/results/v0.1.md) has neither that workflow
  nor the Windows seed, so it cannot be released itself.
- **What a 0.x release promises.** It passed its milestone's criteria. The
  language and library can still change in any 0.x release.
- **How.** `.github/workflows/release.yml` calls andlang-build's release
  workflow at a pinned commit, and `publish.yml` publishes what that run
  verified ([#121](https://github.com/acoliver/andlang/issues/121)).

## D033. Apply the discarded-tail rule in stage0 (#233)

- **Decision:** Supersede only D024's exception for stage0. Both checkers
  must apply [stmt.expr] to the whole final expression in a block whose own
  type is `()`. An expected type alone does not make a value block a
  statement. The branches of an `if` or `match` must still agree.
- **Why:** A unit function can end in `seen.insert(x)`. Requiring a
  semicolon only in stage0 made the same source fail one checker and
  pass the other. Keep the requirement that both checkers accept every
  program the ownership pilot accepts in the kept corpus.
- **Scope:** The unchanged program is now in `tests/check/body_not_unit.and`.
  Both checkers must accept it without diagnostics. This decision changes
  neither the gates nor the production checker. Revisit it if the language
  changes which contexts discard a value.

## D034. Ownership checks follow reachable paths (#346)

- **Decision:** code that no path reaches breaks no ownership or borrowing
  rule, and it neither moves a value nor gives a place one ([own.check]).
  Examples are a statement after a `return`, an operand after one that never
  finishes, and the body of an arm whose guard never finishes. A path exists
  or not by the form and types of the code: `if false { ... }` is checked.
- **Why:** the specification did not say. The two checkers already accept a
  second move after a `return`, but report a loan conflict there, such as a
  change of a `String` followed by a read of its view. Neither can happen in
  a run, so one rule covers both.
- **Scope:** the ownership graph follows this rule. The checkers still reject
  some of these programs with E0601 or E0603, and this decision does not
  change them. Names, types and every other check still apply to such code.
