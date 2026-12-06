# Bidirectional Rust interoperability and Cargo integration

Status: **proposed**, in answer to [#17](https://github.com/acoliver/andlang/issues/17) §2. Not yet a decision; nothing here is
implemented. The roadmap's v0.8 Rust bullets change only when it is approved.

## Executive summary

Proposal for [#17 §2][issue]; the numbered decisions below refer to the [decision log][decisions].

**Generate two idiomatic APIs from one reviewed bridge contract; join them with a narrow, versioned platform C ABI.** Rust users
add an ordinary Cargo dependency and get Rust methods, references, `Result`, and RAII. Andlang users import a generated package
with Andlang ownership and borrow rules. Neither side reads the other's internal ABI or shares an allocator by accident. Most
wrappers are generated; an unsupported signature is an explicit adaptation task, not an invitation to generate an unsafe
approximation.

**Keep [D022][build] as the native build architecture.** For Rust roots, Cargo owns Rust resolution and the final link; a
generated `build.rs` calls an already installed, pinned Andlang driver to produce a native archive. For Andlang roots, the
driver delegates real Rust work to one Cargo build per linked image/compatible build domain and links its aggregate `staticlib`.
Cargo and rustc never enter a pure Andlang build or the self-hosted compiler build. Publish the Rust adapter as a normal source
crate, not a new registry format. No network activity or toolchain installer in `build.rs`. Keep the Rust/Cargo cost visible
rather than copying it into native builds.

**Keep [second-class borrows][ownership] and non-escaping closures.** Model the origin relation explicitly before freezing
ownership, and ship v1 bridges using owner-derived views and synchronous, non-retained callbacks. Settle foreign interface
records and link inputs before `.andi` and the v0.3 action protocol freeze; implement the bridge atop v0.5 C interop, with the
ecosystem feature in v0.8 per the [roadmap][roadmap]. A tiny two-way C-backed smoke test can retire risks alongside v0.2; it is
not an ownership release gate. No large downstream port and no claim of end-to-end proof over foreign code.

## Decisions needed from Andrew

- Approve generated source adapters, the restricted C ABI, and source compatibility for an explicit
  Rust surface, not Rust binary compatibility or automatic whole-crate translation.
- Approve explicit named origins in the ownership model now, and keep general stored references
  and escaping callbacks outside this bridge. Require focused evidence before expanding them.
- Approve Cargo as authority for Rust and the Andlang driver as authority for Andlang, with the
  explicit toolchain install and restricted mixed-graph policy below; no new registry or Cargo fork.
- Approve opt-in trust in reviewed, artifact-bound foreign contracts; state that D010 still applies
  to Andlang exports until #10 containment is available and licensed by the particular call contract.

## Impacts on v0.2/v0.3 decisions

- **v0.2 ownership/D012/#8:** no new class of storable borrow, implicit retain, or cross-thread loan.
  Before proving the core, make return origins a relation on formal parameter places with default
  desugaring (`self` else all borrowed inputs); represent at least named subsets and the distinction
  between transferred ownership and a loan of an owned handle. Demonstrate `lookup(table, key)`
  and rejected use after owner move/drop in the model/interpreter. Keep public named-origin syntax
  full-profile, prioritize it once the rule is proved, and do not wait for it to run the smoke test.
  Do not promise independently varying fields inside scoped structs (#8); reserve result-path IDs
  so it is not a schema rewrite if that extension is justified. Two-phase borrow soundness remains
  a #8 decision; the bridge relies on no two-phase behavior.
- **v0.2 closures/#9:** no escaping closure or new capture mode for interop. Model the existing
  callback loan as scoped, see §3; a call through a foreign summary must not bypass captured-loan
  conflicts or preserve a callback after the call. This is a rule on the foreign stub, not a new
  source lifetime. Reject deficient foreign summaries. Independently prove the existing ownership
  core before implementing exclusivity; native FFI proofs are not a new v0.2 gate.
- **v0.3 `.andi`/ABI:** add versioned foreign semantic/effect, wire ABI, and assumption/evidence
  records with independent digests. Include stable origin/callback/drop IDs; resolve foreign
  modules through the same explicit import map. Keep `.andi` compiler-versioned, separate from the
  portable bridge descriptor and target-specific native artifact manifest.
- **v0.3 compiler action protocol:** add explicit export roots (including drop/adapter thunks),
  object/library mode without an executable `main`, and structured native imports/exports,
  initialization requirements and ABI/profile metadata. The driver still owns archiving, links,
  tool discovery, Cargo calls, CAS, and import/bridge generation orchestration. Surface a typed
  export summary to a separate generator; no Cargo concepts in the compiler request schema.
- **v0.3 package/build protocol:** reserve typed foreign provider edges, host vs target roles,
  externally resolved variants, and a native link-plan result, including unresolved symbols that
  a parent owns. Carry a foreign release lock and typed cycle diagnostics; do not add a Rust
  resolver. Implement v0.3 with C-backed objects; use v0.5 ABI/header/library work as the substrate.
  Before v0.4 ABI freeze, settle #10 no-unwind entry/cleanup policy and a host-safe library runtime.
  No change to D022's LLVM path or layout-shared generics.

## 1. Boundary and generator

Current checkout: the [core description][core] and [FFI chapter][ffi] already specify `extern "C"`, `@export`, `@repr(C)`,
unsafe foreign calls, raw pointers and C function pointers. The self-hosted parser and checker have those hooks
(`parse_items.and`, `typeres.and::ffi_safe`, `check_user_calls.and`); `emit_unit.and` and `emit_def.and` emit C declarations and
bind C symbol names. `stage0/std/{ffi,fs,io,env,process}.and` wrap C/runtime calls; `std.fs` maps integer status plus output to
`Result`. Its `*mut String` calls a **private, paired** runtime entry, not a model for a cross-toolchain API.
`stage0/runtime/andlang_rt.h` defines borrowed pointer/length `and_str`, owned pointer/length/capacity `and_string`, C allocator
wrappers and allocation accounting. Its panic path exits 101; generated `main` installs runtime/arguments and can install
process signal handlers. Split C units share runtime definitions via `AND_SECONDARY_UNIT`. Nothing here implies that `String`
matches Rust `String`, that a C function pointer is a closure, or that current executable emission is a host-safe library build.

**Single source of truth:** a small allowlisted, schema-versioned bridge descriptor. For an Andlang producer, derive names,
types, origins, modes, drop and checked contracts from the typed export summary; overlay explicit Rust facade names/types and
ABI admission policies. For a Rust producer, start with a reviewed bridge declaration (in the crate or an external sidecar
naming public Rust items and concrete instantiations). Generate ordinary Rust source that references those items. Compile
against the resolved crate using stable rustc: typed function-pointer coercions or signature assertions check Rust types,
lifetime signatures, and trait bounds as appropriate. Generated wrapper code and review still own behavioral guarantees.
Optional tooling can suggest entries from source or API metadata; v1 neither parses arbitrary Rust as authority nor depends on
nightly rustdoc JSON or compiler internals. Unsupported surfaces fail generation with a reason and an adaptation suggestion. A
raw existing C API can use the v0.5 importer plus the same contracts.

Emit together: canonical bridge descriptor, C header, each side's raw and checked wrapper,
`.andi` import records from the generated Andlang wrapper, and expected ABI/symbol manifest.
A wrapper with unsafe blocks is normal; a safe import needs a reviewed proof obligation, never
just `@safe`. Compile generated Andlang glue through the ordinary checker. Bind outputs to the
selected package/features/target; reject generated drift rather than maintain handwritten twins.

**Direct vs wrapped:** use fixed-width C integers/floats, target `size_t` for lengths and opaque pointers; status integers and
explicit out parameters initially. Recursively approved `repr(C)` plain records may pass by value **only** on validated
target/call classifications; otherwise use pointer/out forms. Check field offsets, alignments, calling/return classification and
platform CRT/sysroot, not just size. Encode booleans, Unicode scalars, and enums as checked integers; use no Rust native enums,
niches, references, DST fat pointers, `String`, `Vec`, trait objects, native closure layout, ZST arrays, or nontrivial structs
on the wire. C layout is not a serialization format, permission to read padding, or a guarantee of valid field bit patterns.

**Evolution:** distinguish public source SemVer, generator/schema/versioned wire major, and artifact content digest. Namespace
symbols by producer identity and wire major; use stable per-entry ABI IDs, and private variant-specific symbols for
independently compiled native bundles. Compare expected canonical signature/layout/mode/protocol records to the supplied
provider before linking; exported names/supported symbol sets are checked too. Host and target are distinct; select a declared
ABI triple/data layout and minimum deployment/CRT policy (not merely pointer width). New optional entries can be additive if old
records remain intact. Changed layout, status or ownership protocol needs a new wire major or a compatibility thunk. Behavioral
contract changes can be source-breaking or invalidate proof without changing C bytes. No v1 foreign hot swap: live handles,
callback code and views bind to their provider instance. D013 tier 1 remains internal; neither D013 tier 2 nor its global
allocator protocol is required by this design. A future separately shipped binary needs the same manifest and platform
validation, plus deployment/load checks.

**Replacing a Rust implementation.** Keep the crate name/version policy, module paths/reexports, constructors, receiver modes,
public lifetime binders/relations, error variants, relevant traits, features, and observable behavior in a Rust facade contract.
Test old downstream source unchanged against the replacement, including compile-only consumers and behavioral fixtures. Use the
same Rust public types on the Rust side where necessary and marshal them, or retain a thin hand-written facade for exceptions.
Layout-dependent callers, sealed/foreign impl and type-identity dependencies, proc macros, const evaluation,
`Pin`/self-reference, async/executors and open-ended generics are not automatically preserved. Neither changing a panic to a
returned error nor replacing a formerly `Send` type with a local handle is source/behavior compatible just because method names
match.

## 2. Ownership, types, and allocation

| Concern | Safe v1 surface and generated glue | Needs evidence or stays out |
| --- | --- | --- |
| Borrow modes/origins | Shared/exclusive inputs map to `&`/`&mut` (copy scalar inputs by value); return views tied to the specified owner, e.g. `fn text(&self) -> &str`. Map `lookup<'a>(table: &'a Table, key: &str) -> &'a Entry` to `ref(table) Entry`, or deliberately shorten to all borrowed args with a diagnostic in core. Checked wrapper ties raw views and handles to these loans. | No raw-to-reference cast based on inferred Rust ABI; no lifetime extension, returned borrow from `take`, arbitrary outlives constraints or implicit `static`. Multiple origins keep all the listed loans; independently tracked members of one scoped aggregate are not v1. |
| Move/drop | One non-copy handle, producer owns allocation and destructor; consumer owns the obligation to call it. Generate Rust `Drop` or Andlang `Drop`; a `take` handoff disarms sender only once, with a wire rule that consumes on entry on every returning path. Guard fresh owned output until validation/commit. Consumer forget may leak; safety cannot depend on `Drop` running. | No byte copies of ownership, consuming a loan, `Box::from_raw`/`Vec::from_raw_parts` or `free` on the wrong side. Explicit clone/retain only if contract defines it; no implicit RC. |
| Slices/strings/scoped values | Pointer + length, single allocation, aligned and initialized range, no overflow (`len * stride <= isize::MAX` for Rust), valid provenance, no mutation/relocation for a shared loan, exclusive access for mutable. Check discriminants/UTF-8 where validity is not guaranteed by source types. Empty wire view may be null; produce canonical empty Rust references, not a null `from_raw_parts`. A scoped parser/iterator can remain a loan-tied guard if destructor is well defined; otherwise use a visitor or copy explicitly. | Checks cannot prove a pointer is live or uniquely borrowed. Never expose thread-affine data via a Rust reference that auto-implements `Send`: use a local guard or copy. Plain `&str`/`&[u8]` may be read in scoped Rust threads if the backing loan supports that. No ordinary Andlang owner may store a scoped view. No mutation via shared-access native API while a view lives, including hidden aliases and reentry. Do not expose an owning buffer as native `Vec`/`String` unless copied into the receiving allocator. |
| Generics/traits/associated types | Generate monomorphic shims for a finite list of concrete Rust/Andlang instances (`sort_u32`, `sort_utf8`); export `IterU8` with the `Item = u8` equality resolved in the wrapper, not a Rust vtable. Rust facade can provide a sealed Rust trait over supported types or implement a known Rust trait locally for a wrapper; call Rust code directly in the facade where that preserves generic behavior. | No cross-language trait solver, generic template export from Rust, arbitrary downstream impl, or automatic preservation of Rust coherence/specialization. For measured open dispatch use versioned C witness tables over opaque contexts, with fixed associated-type wire IDs, call/drop/clone/size/align entries only as needed, explicit ownership and no-escape/effect contracts. No v1 public witness ABI; keep D022's internal dictionaries independent. |
| Threading | Opaque Rust wrappers are `!Send`/`!Sync` by default; Andlang foreign types get corresponding negative metadata once threads exist (do not infer from a pointer). No callback invocation on a different thread, no foreign reentry. `Label` admits sharing immutable bytes within the loan, not handle transfer. Independent handles can be used from distinct Rust threads **only** with a reentrant/thread-safe runtime for admitted operations and globals, or a checked module-wide affinity rule. | Opt into `Send` and `Sync` separately with evidence for transfer/drop affinity and shared-method/concurrent-view safety, including foreign globals, allocator, callbacks and aliasing. Rust trait assertions check Rust producers' bounds, not Andlang or a C implementation; receiver-side marker impls are audited, not automatic. Atomics/threads need D023's memory model; async and cross-thread callbacks excluded initially. |

Allocation default: each producer creates, grows and frees its own storage. Borrow caller-owned buffers only for
certified/assumed valid calls; to return client-owned bytes either copy into a caller-provided span with a defined initialized
length, or return a producer-owned buffer handle whose view is borrowed and whose destructor stays with the producer. No generic
global allocator handshake initially. One live token per owned handle, plus temporary shared or exclusive loans; never produce
two safe owners from one pointer. A consuming call that also wants to return the original value on failure requires a new owned
output token, not a conditional double owner.

## 3. Callbacks, errors, containment, and proof

**Callbacks.** Use an `extern "C"` trampoline + `void *ctx` for each concrete signature. The context stays in the caller's
frame, foreign code may invoke only synchronously on that thread, sequentially (for `FnMut`), with no retention, fork, reentry
into the active bridge call/object or conflicting aliases/captures. Nested calls on disjoint state are outside the initial
contract for that bridge; do not expose hidden route back through a global. Enforce reentry restrictions where the caller cannot
statically guarantee them (e.g. a generated per-thread active-call guard on callable routes, fail closed, including destructor
routes). Borrowed callback arguments end at each invocation; an HRTB `for<'a> FnMut(&'a str)` prevents safe Rust from storing
them. Andlang callbacks remain scoped and ordinary local ones use the existing closure rules. Raw callback entry points remain
unsafe; temporary exclusivity alone does not prove a third-party callback's behavior. For APIs like listeners, futures,
once-only completion and stored callbacks, require an explicitly owned callback/registration protocol, with cancel/quiesce/drop
and threading proofs, after #9; no automatic wrapping of a Rust `Fn + 'static` registration as an Andlang scoped call.

**Errors and panic.** Use fixed `i32` status and branch-specific out initialization. Distinguish success, declared domain error,
and boundary failure (including caught Rust panic when admitted). Error payloads are small records, or producer-owned handles
following the same rule as success; unrecognized status fails closed, never materializes a native enum from a raw integer.
Public Rust `Result<T,E>` and Andlang `Result[T,E]` map that protocol; owned results are read only on the specified branch. No
sentinel pointer with ambiguous ownership. Ordinary errors are not panics.

Every raw export and callback is [non-unwinding][unwind] (`extern "C"`, never `C-unwind`; no foreign exception, longjmp or
cancellation across it). With Rust unwinding enabled, catch *inside the same Rust runtime* before the boundary. Return a panic
status only when the remaining footprint is read-only (including no hidden mutation), owned/discardable, staged or demonstrably
valid on the failure path. Do not blanket-assert `UnwindSafe`: justify any `AssertUnwindSafe` by a specific ownership/cleanup
argument. On ambiguous invariant or destructor panic terminate, not return a reusable torn object. Do not run arbitrary [panic
payload destructors][catch] during FFI recovery: keep the payload on the Rust side to resume after foreign return when possible
(example below), or explicitly forget it for a recoverable status (document the exceptional leak), or abort. `panic=abort` and
uncatchable panics still terminate; do not set the consumer's Cargo profile from a dependency.

D010 Andlang panics terminate the host in v1's abort profile. After #10, support opt-in wrappers that finish Andlang cleanup
*inside* the Andlang entry and return a distinct panic status under checked exceptional conditions. Settle read-only/owned-state
then staged updates, not catch-and- continue for arbitrary exclusive borrows. No cleanup promise on abort; nested cleanup panic,
OOM/stack exhaustion or native corruption are not recoverable by this ABI. Use process or suitable WASM isolation when required.
Never let Rust `catch_unwind` stand in for #10.

**[D023 (proposed)][formal] and checked interfaces.** Summarize an imported call as a transition over a footprint of owned
tokens, borrowed regions, callback capabilities and externally visible effects. Preconditions include matching provider/ABI,
valid input ranges and alias modes. The transition lends/consumes capabilities, may execute only the declared callback
transitions, and either returns normally with initialized outputs, valid loans with named origins and an explicit frame; returns
a domain or supported exceptional status with its own ownership/cleanup/frame clauses; or terminates. A call with unknown
effects is not `pure`; no proof about what happens after process termination. Include permissions/loans on the destructor, not
just the constructor. In particular `label_view` returns a read loan of the owner's existing UTF-8 region, not a new owner;
`label_drop` consumes the token only without live loans; `label_visit` lends the view for each invocation, and invalidates the
callback capability on every returning path.

In `.andi`, semantic records include `scoped`, origin IDs, receiver modes, escape/call effects, safety and thread flags. ABI
records include symbol, target, layouts, status/init mask, wire ownership/free entry and non-unwind policy; proof records carry
symbolic pre/post/exception/frame clauses and an independently hashed assumption ledger (provider source/lock, generated stub
and linked object/archive digest, review/evidence and scope). Inputs allowed by the checked facade must imply the wire
preconditions. Distinguish checker-enforced facts, wrapper-proven facts, audited assumptions, tested behavior and unknowns.
Changing only a behavioral premise or provider implementation invalidates dependent proof/approval bindings, not unrelated
caller objects. A review can authorize safe use over a specified release set without claiming proof of each member; actual
verification pins actual artifacts and still exposes the premise. An unadmitted new provider cannot silently inherit an
approval. D023's initial closed profile excludes undisclosed/native FFI; any admitted proof is conditional on explicit
assumptions unless they are independently discharged. No solver or replay in ordinary builds, and no assertion of machine-code
correctness from a theorem ending at pre-opt LLVM IR.

## 4. Resolution, execution, and packaging

**Two resolvers, one direction of orchestration per invocation.** The Andlang package layer locks its path/source catalog,
selected variants and bridge descriptors. For any Rust provider it records the manifest, source/version, requested features,
default-feature policy, target and bridge selection; Cargo alone solves Rust versions/checksums and performs feature
unification. A managed root creates a small isolated Cargo workspace with one aggregate bridge package; store its `Cargo.lock`
alongside the native lock, or record the digest of the separately checked-in lock. `resolve`/`fetch` are explicit
update/preparation steps; a pinned build validates the lock, never updates it. Cargo uses `--locked`, or `--frozen` after an
explicit fetch/vendor step. Source IDs include provenance; logical package/variant IDs, file names and aliases are independent
of checkout paths. Locking is not trusting: treat upstream `build.rs`, proc macros and native tools as executable code; use
sandboxing for reproducible/CI builds and never expose registry credentials to scripts.

Select target, profile and normal/build/dev roles before planning. Map public Cargo features onto named, additive native
capabilities explicitly (`CARGO_FEATURE_*` for that adapter); missing or incompatible combinations get a diagnostic. For Andlang
roots union compatible requests for a provider in the generated workspace; do not treat `default-features = false` on one edge
as a veto of another edge. The generated workspace pins [resolver v2][features]; inactive targets, build/proc-macro units, and
selected dev targets can have different effective features. Use `cargo metadata --format-version 1` with the selected
flags/target to inspect the package graph, not as a complete unit graph; rely on Cargo to build units, and read JSON build
messages including artifact IDs, features, and build-script link outputs. `Cargo.lock` is not an effective feature set. Only
capabilities safe under permitted unification are published as ordinary Cargo adapters; a profile or upstream cfg that changes
wire semantics requires a distinct contract/variant and a validated build, not guessing a dependency's runtime behavior from
`CARGO_FEATURE_*`.

**Build ordering.** Arrows below point from consumer to provider. Graph vertices distinguish
native packages, Cargo packages/build roles, and synthetic adapter/interface/artifact actions.

- **Rust root:** `app.rs → label (Cargo adapter) → label.and → native support`. Cargo runs the
  adapter script on `HOST` to build a target-native `.a`/`.lib` (no `main`, no Cargo invocation).
  Cargo then compiles the facade against that archive and links the consumer. If `label.and`
  imports Rust `R`, the adapter has `R` as a normal Cargo dependency and includes `R`'s shim as a
  Rust module; the archive leaves that shim's wire symbols unresolved. The script only needs the
  checked, pre-generated import surface and its lock/contract, not compiled `R` artifacts; final
  Cargo compilation checks the shim against `R` and supplies the symbols. Anchor exported shim
  functions from the facade as needed and test with dead stripping; never inspect target dirs to
  find or link an `rlib`, or run a second Cargo resolve from inside the script.
- **Andlang root:** `app.and → rust_bridge (Cargo aggregate) → R [→ adapter → leaf.and]`.
  Generate Rust shims and pre-generate the Andlang wrappers from the reviewed descriptor. The
  driver can declare/check package interfaces and emit target objects before the aggregate archive
  exists; publication/link is gated on Cargo type checking, actual provider validation and artifact
  availability. Cargo builds one selected aggregate consuming all live Rust providers for the
  image, with target-cfg-specific normal dependencies and a small host graph; if it needs an
  Andlang adapter, the same build script mode above can supply the declared native closure. The
  driver selects matching artifacts, assembles the native link plan, and publishes a run manifest
  only after success. Explicit applications, tests and plugins may form distinct build domains;
  share the aggregate across outputs when their full resolved input plans match.
- **D009 cycle policy:** keep intra-Andlang-package module cycles and reject cycles between
  packages on active production/build edges (including mixed cycles), with the edge chain and role,
  e.g. `a.and → r (normal) → a-adapter (normal) → a.and (native)`. Separate interface readiness
  from object readiness; an early `.andi` is not a loophole for a link cycle. A synchronous callback
  is a loan of callable capability, not a dependency back-edge. Preflight a managed mixed graph by
  combining the native lock/descriptors and Cargo metadata, including host build inputs; reject
  undeclared cross-language actions. For plain Cargo use generated adapter descriptors and Cargo's
  dependency cycle checks: every outbound Rust edge of a bundled Andlang closure is projected as
  a Cargo edge, no ambient dependency discovery. Unrelated third-party scripts are opaque trusted
  producers; a graph requiring a script to call back into the active Cargo build is unsupported
  even if acyclic on paper. Bind an existing dependency with an explicit shim, not nested Cargo.

**Actual link products.** Rust-facing archives contain native objects only (PIC where needed) and one library-safe Andlang
runtime instance per private bundle; emit `rustc-link-search` and ordered `rustc-link-lib`/framework directives from the native
link plan. Generated adapter `links` names are stable per native provider and prevent duplicate Cargo providers (including
simultaneous versions of that same `links` value); use facades sharing one provider rather than relying on symbol coalescing.
Namespace/hide internal runtime, std and private dependency symbols per bundle. A private copy never shares identity-bearing
storage, native handles or globals with another bundle; reject conflicting public providers in the managed link graph. An API
requiring a shared singleton gets an explicit canonical provider, not two packaged copies. Library mode must not install signal
handlers, take over process args, or do executable-global init/exit bookkeeping; make any needed init explicit/idempotent and
thread safe. Disable unsynchronized global debug counters in host mode or use a tested synchronized implementation; ensure
imported allocator hooks and exports agree.

The Andlang linker consumes one Rust [`staticlib`][linkage] per link image, not one per transitive crate (each `staticlib` can
pull in Rust `std`, panic runtime and other overlapping objects). Use stable `cargo rustc --lib --target … --locked
--message-format=json -- --print=native-static-libs` on the selected aggregate target; collect its actual archive from artifact
messages, capture the ordered target native library requirements reported by rustc and validated bridge metadata (including
search roots/SDK files), and test the final platform link. Missing/unknown native link directives fail closed; no parsing
Cargo's private fingerprint layout. Do not stuff multiple Rust runtimes into an existing Rust-root image. Audit export retention
and symbol visibility, required system libraries, CRT, PIC and dead stripping on each supported target. D013 tier-1 link stubs
and ABI-only relink avoidance remain for internal native dependencies; static foreign body changes require relink, and Cargo can
conservatively rebuild its facade. No default cross-language LTO, no binary Rust dependency and no promise of mixing
TLS/allocators/SDKs across mismatched platforms.

**Publish and install.** The documented [Cargo packaging][package] workflow rewrites `Cargo.toml`, ships a compressed `.crate`,
rebuilds an extracted pristine copy, and checks that the build did not modify sources. [crates.io policy][policy] requires a
package functionally compatible with Cargo. The [publishing guide][publish] documents a default 10 MB cap on the compressed
`.crate`; the [server][registry-source] also checks unpacking limits and target sources. Do not rely on exceptions. Ship
`src/lib.rs`, `build.rs`, bridge descriptor, native lock, exact Andlang toolchain pin, licenses and allowlisted vendored `.and`
sources/native inputs as ordinary crate assets. Published normal Cargo dependencies resolve by version: a local `path` is
dropped, and nested Cargo packages are excluded by the packager. Released adapter features and the owner's Rust dependencies go
in `Cargo.toml`; a crate's packaged `Cargo.lock` does not pin its downstream consumer resolution. Vendoring Andlang sources as
assets is analogous to [libgit2-sys][libgit2], not `cargo vendor`: [Cargo vendoring][vendor] is root source replacement for Rust
registry/git dependencies, not a transitive config injected into the user's build. Bundle no compiler, full SDK, or archive
matrix. Check `cargo package --list`, compressed size, and `cargo publish --dry-run` in clean, provisioned CI; test extracted
read-only sources with the offline inputs filled. A dry run does not contact the publish API or imply approval.
Oversized/nonportable packages stay on local/git/private paths or outside the registry pending a legitimate, smaller build input
set; no hidden build download.

Install a signed Andlang release bundle explicitly (developer command or CI step), verifying the release manifest and
host-specific artifact checksums. A packed `andlang-toolchain.lock` pins the release/build ID, runtime/std/bridge protocol and
expected per-host manifest digest. The generated script uses an explicit `ANDLANG_TOOL_HOME` or an installed `andlang` launcher
on `PATH` that selects the exact immutable installed version; the driver rejects mismatches before compilation. Target
SDK/sysroot and deployment policy are independently selected and validated; the installed executable is for `HOST`, the archive
is for `TARGET`. A missing pin/install yields a precise install and retry instruction, never a download from `build.rs`. Normal
`cargo build/test` works after setup. docs.rs ([build environment][docsrs]) blocks networking and restricts writes: publish checked-in facade
declarations and allow a docs.rs-only metadata/doc generation path that skips native build (no running examples there), or host
docs externally until supported. Don't stub the library in ordinary Cargo builds.

**Cache and resource ownership.** Andlang-root builds use the D022 worktree-shared bounded store with single-producer leases and
atomic CAS publication; pure Andlang creates no Rust workspace or `target/` and never probes `cargo`. `build.rs` passes explicit
inputs and stages only requested link outputs under `OUT_DIR`. For plain Cargo, read an optionally provisioned shared Andlang
CAS; on miss, use bounded `OUT_DIR` scratch and a local driver view, not writes to dependency sources or an implicit global
service. The managed driver can prewarm shared entries before launching Cargo; plain independent Cargo worktrees without that
setup can duplicate work. Track every declared input and directory inventory (additions/removals) with `rerun-if-changed`, and
tool override, SDK/deployment and cache selection with `rerun-if-env-changed`; use immutable installed toolchain paths and track
the selected manifest. Cargo uses mtimes for this outer decision; the driver hashes bytes whenever invoked. Do not publish a
stale link manifest after a failed rebuild.

| Action | Inputs included in its key (in addition to action/schema domain) |
| --- | --- |
| Bridge generation | Canonical export or reviewed import records, facade policy, requested concretes, relevant cfg/ABI, generator, and any audited shim templates; exclude private bodies. |
| Native declaration/check/emit and instances | D022 logical IDs, exact source/checked inputs, consumed `.andi` projections/read sets including negative lookups, instance layout or concrete IDs, flags, target/SDK, compiler/backend/runtime IDs as applicable; no blanket foreign lock or worktree-path salt on every CGU. |
| Cargo aggregate invocation/output reuse | Canonical generated workspace, Cargo lock/source/path snapshots, features/defaults/roles and selected roots, Cargo/rustc build IDs, effective host/target SDKs/CRT/linker, flags/profile/panic strategy, native input digests, environment and declared script/tool inputs. Record outputs and hash the final archive and link manifest; `fresh` or a filename is not attestation. |
| Archive / final link / verify | Ordered object/archive inputs, actual static artifact digests, link plan/export set/toolchain for native link; use D022 validated ABI-only dynamic stub keys where applicable. Verification separately keys the symbolic assumptions, actual provider provenance/artifact binding and evidence/policy. |

Real Rust islands retain Cargo startup/resolution, proc-macro/build-script execution, rustc checks, monomorphization, debug/rlib
outputs and linking. Use a separately metered, bounded Cargo target pool for managed builds (lease by compatible
workspace/host/target/profile, isolate concurrent incompatible inputs, evict whole inactive workspaces under the cap). Cargo
maintains its own incremental/freshness policy; don't merge its mutable intermediates into CAS. Reuse completed verified archive
outputs across worktrees only for fully declared/hermetic actions; otherwise let Cargo determine freshness in local storage and
conservatively rebuild/revalidate as needed, no cross-worktree/remote action hit with unknown I/O. Share exact immutable native
objects with D022; report installed Rust toolchains, Cargo target overhead, native CAS and `OUT_DIR` materialization separately.
#2's 20-worktree/native-cache guarantees and #3/#4's reuse gates still hold for the native driver; do not claim Cargo shares
every crate/CGU across worktrees or meets native gates.

## 5. Concrete examples

Examples use proposed manifest/CLI/record syntax. The public Andlang source uses core forms;
bridge-owned handle construction and raw thunks are generated, not new user syntax. Names in the
example omit the real package-identity component of wire symbols.

### Rust depends on Andlang: `label`

```toml
# native/andlang.toml (bridge config proposed; lock and sources ship in the crate)
[package]
name = "label"
version = "0.1.0"
edition = "2027"

[bridge]
rust = { crate = "label", wire-major = 1, exports = ["Label.new", "Label.as_str", "Label.visit"], contract = "label.bridge.toml" }
```

```andlang
// native/src/label.and
pub struct Label { text: String }
pub enum LabelError { Empty }

impl Label {
    pub fn new(text: str) -> Result[Label, LabelError] {
        if text.len() == 0 { return Err(.Empty) }
        Ok(Label { text: String.from(text) })
    }
    pub fn as_str(self) -> str { self.text.as_str() }
    pub fn visit(self, f: fn(str) -> i32) -> i32 { f(self.text.as_str()) }
}
```

The generated C contract is `new(p,n,void**) -> i32` (0 success, 1 Empty, output only on 0),
`view(const void*,const uint8_t**,size_t*) -> void`, `visit(const void*,visit_fn,void*) -> i32`,
and `drop(void*) -> void`. Only the provider casts the handle to its real type. `new` copies the *input* as required for independent ownership and
boxes a successful `Label` on the Andlang side. `view` exposes the existing UTF-8 extent; nothing
may mutate or move its backing storage while the loan is live. `visit` calls the supplied C
function with `(ctx,p,n)` once, forwards its status unchanged, and revokes the callback loan
before returning. `drop` destroys `Label` (including its `String`) and frees the box in Andlang.

```toml
# generated Cargo.toml; ordinary Rust consumer: [dependencies] label = "0.1"
[package]
name = "label"
version = "0.1.0"
edition = "2021"
rust-version = "1.77"
license = "MIT"
description = "An owned UTF-8 label"
build = "build.rs"
links = "andlang_label"
include = ["src/**", "build.rs", "native/**", "andlang-toolchain.lock", "LICENSE", "README.md"]
```

```rust
// generated build.rs; this fixture has no Rust imports or optional features
use std::{env, path::PathBuf, process::Command};

fn main() {
    for p in ["native", "andlang-toolchain.lock"] {
        println!("cargo::rerun-if-changed={p}");
    }
    for v in ["ANDLANG_TOOL_HOME", "ANDLANG_CAS_READ", "PATH", "SDKROOT",
              "MACOSX_DEPLOYMENT_TARGET", "DOCS_RS"] {
        println!("cargo::rerun-if-env-changed={v}");
    }
    if env::var_os("DOCS_RS").is_some() { return; } // rustdoc metadata only
    let exe = if cfg!(windows) { "andlang.exe" } else { "andlang" };
    let tool = env::var_os("ANDLANG_TOOL_HOME")
        .map_or_else(|| PathBuf::from(exe), |p| PathBuf::from(p).join("bin").join(exe));
    let out = PathBuf::from(env::var_os("OUT_DIR").unwrap());
    let status = Command::new(tool)
        .args(["bridge", "cargo-native", "--offline", "--locked",
               "--manifest", "native/andlang.toml", "--toolchain", "andlang-toolchain.lock"])
        .arg("--host").arg(env::var_os("HOST").unwrap())
        .arg("--target").arg(env::var_os("TARGET").unwrap())
        .arg("--opt-level").arg(env::var_os("OPT_LEVEL").unwrap())
        .arg("--out").arg(&out).status()
        .expect("install the pinned Andlang toolchain named in andlang-toolchain.lock");
    assert!(status.success(), "Andlang build failed; see diagnostic above");
    println!("cargo::rustc-link-search=native={}", out.display());
    println!("cargo::rustc-link-lib=static=andlang_label");
    // General generator emits ordered system libs and extra input watches from the driver plan.
}
```

```rust
// generated src/lib.rs (private raw signatures, public Rust facade)
use std::{any::Any, cell::Cell, ffi::c_void, marker::PhantomData, panic,
          ptr::{self, NonNull}, rc::Rc, slice, str};

type Visitor = unsafe extern "C" fn(*mut c_void, *const u8, usize) -> i32;
extern "C" {
    fn and_label_v1_new(p: *const u8, n: usize, out: *mut *mut c_void) -> i32;
    fn and_label_v1_view(h: *const c_void, p: *mut *const u8, n: *mut usize);
    fn and_label_v1_visit(h: *const c_void, f: Visitor, ctx: *mut c_void) -> i32;
    fn and_label_v1_drop(h: *mut c_void);
}

thread_local! { static ACTIVE: Cell<bool> = const { Cell::new(false) }; }
struct Active;
impl Active {
    fn enter() -> Self {
        if ACTIVE.with(|a| a.replace(true)) { std::process::abort(); }
        Self
    }
}
impl Drop for Active { fn drop(&mut self) { ACTIVE.with(|a| a.set(false)); } }

pub struct Label(NonNull<c_void>, PhantomData<Rc<()>>); // no Clone, Send or Sync
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LabelError { Empty }

impl Label {
    pub fn new(s: &str) -> Result<Self, LabelError> {
        let _active = Active::enter();
        let mut h = ptr::null_mut();
        match unsafe { and_label_v1_new(s.as_ptr(), s.len(), &mut h) } {
            0 => match NonNull::new(h) {
                Some(h) => Ok(Self(h, PhantomData)),
                None => std::process::abort(),
            },
            1 => Err(LabelError::Empty),
            _ => std::process::abort(),
        }
    }

    pub fn as_str(&self) -> &str {
        let _active = Active::enter();
        let mut p = ptr::null();
        let mut n = 0;
        unsafe { and_label_v1_view(self.0.as_ptr(), &mut p, &mut n) };
        if n == 0 { return ""; }
        // SAFETY: the provider owes valid immutable UTF-8 tied to the self loan.
        unsafe { str::from_utf8_unchecked(slice::from_raw_parts(p, n)) }
    }

    pub fn visit<F: for<'v> FnMut(&'v str)>(&self, f: F) {
        type Payload = Box<dyn Any + Send + 'static>;
        struct Ctx<F> { f: F, panic: Option<Payload> }
        unsafe extern "C" fn call<F: for<'v> FnMut(&'v str)>(
            ctx: *mut c_void, p: *const u8, n: usize,
        ) -> i32 {
            // SAFETY: synchronous, sequential call with the supplied stack context and view.
            let c = unsafe { &mut *ctx.cast::<Ctx<F>>() };
            let s = if n == 0 { "" } else {
                unsafe { str::from_utf8_unchecked(slice::from_raw_parts(p, n)) }
            };
            match panic::catch_unwind(panic::AssertUnwindSafe(|| (c.f)(s))) {
                Ok(()) => 0,
                Err(payload) => { c.panic = Some(payload); 2 }
            }
        }
        let mut c = Ctx { f, panic: None };
        let status = {
            let _active = Active::enter();
            unsafe { and_label_v1_visit(self.0.as_ptr(), call::<F>,
                                        (&mut c as *mut Ctx<F>).cast()) }
        };
        match (status, c.panic.take()) {
            (0, None) => (),
            (2, Some(payload)) => panic::resume_unwind(payload), // now only Rust frames
            _ => std::process::abort(),
        }
    }
}
impl Drop for Label {
    fn drop(&mut self) {
        let _active = Active::enter();
        unsafe { and_label_v1_drop(self.0.as_ptr()) }
    }
}
```

`AssertUnwindSafe` applies only to invoking `f`: the provider holds shared read-only state,
`f` is never called again after panic, and its Rust environment goes through normal Rust unwind
when the panic resumes. The context and payload do not leave Rust, and the foreign call guard
has exited first. This preserves Rust callback panic behavior in an unwind build without
unwinding through Andlang. Reentry is a documented terminating misuse in this restricted facade;
it is not inferred from `FnMut`. `let v = label.as_str(); drop(label); use_view(v);` fails Rust
borrow checking; saving the visitor's argument outside the closure fails too. Normal `drop(label)`
after the last use of all loans runs the producer destructor once, even after moving the handle.

### Andlang depends on Rust: `semver`

```toml
# consumer andlang.toml fragment (proposed)
[dependencies]
semver_api = { provider = "cargo", crate = "semver", version = "=1.0.27", default-features = true, features = [], bridge = "bridges/semver-major.bridge.toml" }
```

Reviewed descriptor selects `semver::Version::parse` and projects its public `major: u64` field.
Generated import projection (`.andi` dump, not source syntax):

```text
package semver_api / descriptor semver-major/v1
  public enum ParseError { Invalid, RustPanic }
  public fn major(text: str) -> Result[u64, ParseError]
  semantic: shared(text), no retention, no returned loan, no callback
  wire: and_semver_v1_major(*const u8, size_t, *mut u64) -> i32 [C, no unwind]
  exits: 0 initializes out; 1 Invalid and 3 RustPanic leave out uninitialized
  proof: UTF-8 live input span; exclusive aligned output; parser owns scratch only;
         frame/no-retention and panic policy reviewed, bind provider at link
```

The generated Andlang wrapper calls the private `extern "C"` under `unsafe`, reads the out value
only on 0, and maps 1 and 3 to named errors. This shim is the aggregate crate in miniature.

```andlang
import semver_api.{major}
fn main() {
    assert_eq(major("1.2.3").unwrap(), 1u64)
}
```

```toml
# generated bridge Cargo.toml (the driver supplies Cargo.lock)
[package]
name = "andlang-rust-bridge"
version = "0.0.0"
edition = "2021"
resolver = "2"
publish = false

[lib]
crate-type = ["staticlib"]

[dependencies]
semver = "=1.0.27"
```

```rust
// generated bridge src/lib.rs; Rust never receives an Andlang-owned String
use std::{mem, panic, slice, str};
const PARSE: fn(&str) -> Result<semver::Version, semver::Error> = semver::Version::parse;

/// # Safety
/// Live UTF-8 span for the call (null allowed only if empty), exclusive valid out slot.
#[no_mangle]
pub unsafe extern "C" fn and_semver_v1_major(p: *const u8, n: usize, out: *mut u64) -> i32 {
    let text = if n == 0 { "" } else {
        unsafe { str::from_utf8_unchecked(slice::from_raw_parts(p, n)) }
    };
    // Only a shared input and Rust-owned parser state cross the catch boundary.
    match panic::catch_unwind(|| PARSE(text).map(|v| v.major).map_err(|_| ())) {
        Ok(Ok(major)) => { unsafe { out.write(major) }; 0 }
        Ok(Err(())) => 1,
        Err(payload) => { mem::forget(payload); 3 }
    }
}
```

Convert and drop the domain error inside `catch_unwind`; only scalar data and the explicitly
forgotten panic payload leave it.

## 6. Alternatives and the evidence that would change the recommendation

| Alternative | Why not the default | Evidence to reopen |
| --- | --- | --- |
| Cargo as the Andlang build system, Cargo fork, or `RUSTC_WRAPPER` | Build scripts run foreign tools; Cargo's native targets are not arbitrary compiler actions. A wrapper around rustc does not add Andlang `.andi` projections or ownership/instance invalidation, and puts pure Andlang under a Rust workflow. | A stable Cargo native-action extension with explicit inputs/outputs and independently demonstrated D022 reuse and no Rust requirement could replace adapter glue, not the ownership/ABI boundary. |
| Mandatory `cargo andlang` or global Cargo wrapper | [External subcommands][cargo-tools] dispatch to tools on `PATH`; they don't change `cargo build` for downstream dependencies. Useful later for prewarming/installing/packaging, not a prerequisite for consuming a crate. | Add only opt-in UX if install/packaging tests show confusion that a clear pin diagnostic cannot solve. |
| Standalone general mixed-language orchestrator (or adopt Bazel for all builds) | A small orchestrator is necessary, but D022's driver is already that component. Reimplementing Cargo's resolver or reproducing all its unit semantics expands the trust and maintenance boundary. | Integrate an external scheduler through D022's file protocol if real graphs need it; contemplate finer-grained Rust scheduling only if measured Rust-dominated critical paths justify it. |
| Pin rustc internals or ship Rust-ABI libraries | No stable native Rust calling/layout contract; coupled metadata, debug, panic and crate/toolchain versions. Pin normal Rust tools for reproducibility and real Rust dependency builds, not to reinterpret their private artifacts. | Try optional offline API extraction using a pinned tool only if it substantially reduces manual annotations on a fixture corpus and the generated stable-C boundary still checks with supported rustc. No private ABI in distribution. |
| Prebuilt multi-target binary Cargo distribution or a C ABI shared library by default | It avoids compiling native source on a matched host, but creates a platform/SDK/CRT/deployment matrix, reportable provenance, and upload/loader costs. Archive-size limits are real. | Consider an explicit preinstalled, signed artifact plan if source bundles cannot meet registry constraints or repeated native link/emit is shown to dominate, with parity/ABI checks and offline reuse. |

Do not widen the ownership model to make an API mechanical. Reopen stored/independent origins or
open-ended witness dispatch only after focused zero-copy parser/arena/iterator or trait workloads
show consequential copying, allocation or API incompatibility and a tractable soundness argument.
Reopen escaping callbacks only with a demonstrated listener/task requirement and a checked
cancellation/quiescence protocol. Add shared foreign link products only if a measured static
relink/disk bottleneck survives CAS reuse and validated platform ABI/load tests. If a target fails
the C-ABI or runtime tests, withhold that bridge target; do not relax the protocol.

**Precedent, not dependencies.** [CXX][cxx] uses coordinated Rust↔C++ bridge declarations with shared and opaque types and
checks on both sides. [autocxx][autocxx] automates C++ header import via bindgen and CXX; it is not an arbitrary Rust API
importer. [UniFFI][uniffi] generates foreign-language bindings from a declared Rust component surface (including Kotlin/Swift);
[Diplomat][diplomat] is explicitly Rust-to-foreign with annotated modules and a C backend. [cbindgen][cbindgen] emits C/C++
headers for existing Rust C exports; it does not infer language-level ownership. [swift-bridge][swift] generates Swift/C glue
from declared Rust↔Swift bridge modules. A [Zig native-link example][zig] links a Cargo-built Rust static library through C,
while [cargo-zigbuild][zigbuild] delegates linking/cross tooling to Zig without replacing rustc. [Cargo build scripts][scripts]
and [cc][cc]/[cmake][cmake] show the build-script integration pattern. [cargo-c][cargoc] packages Rust C-ABI libraries, headers
and pkg-config metadata; use its distribution precedent, not it as a resolver for Andlang. [Bazel rules_rust][bazel] consumes
Cargo manifests/locks to generate Bazel targets and separately supports [build-script actions][bazel-scripts]; that is precedent
for the external action boundary, not a dependency of this proposal.

## 7. Smallest credible experiment and acceptance

On one reference ABI (macOS arm64), use the C backend and fixture-only glue generated from a tiny fixed descriptor (or
hand-expand the templates for the first risk test and compare the expansion). No registry upload, no installer implementation,
no LLVM prerequisite. Supply a pinned compiler built via the existing C bootstrap; if executable-only emission needs work, test
a library-only object extraction/thunk with no `main` or host initialization and document that limitation. The fixtures must
call actual compiled Andlang code in one direction and a real locked Rust crate in the other; substituting a Rust mock for
Andlang or a C mock for the crate does not pass.

1. **Cargo → Andlang:** a separate Rust consumer with a normal path dependency runs plain
   `cargo test` for Label `Result`, move, zero-copy `as_str`, and a closure modifying a local
   counter. Use a test-only producer-side counter (synchronized or test-thread-local) or sanitizer
   instrumentation to check one drop per owner, no cross-free, and no allocation/copy by `view`
   or `visit`. Include an empty domain error and non-ASCII text. Negative compile tests: borrow
   used after moving/dropping the owner, callback argument stored past the call, handle sent to
   another thread. In subprocesses check Rust callback unwind is observed only back in Rust
   (marker at foreign return), `panic=abort` terminates and D010 terminates; check reentry fails
   deterministically. Unknown status/ABI mismatch fails before exposing an invalid value.
2. **Andlang → Cargo:** the Andlang program imports the generated interface and checks valid/invalid
   `semver` input. End-to-end link one aggregate `staticlib` and its native link plan. Inject a
   test-only Rust panic inside the shim catch path; Andlang receives a distinct status, the output
   remains uninitialized and the program makes a subsequent successful call. Check artifact and
   assumption-ledger binding; an altered origin/ABI/approval must not silently produce verified
   or safe imported results. Exercise compile-only Andlang exclusivity with a borrowed owner
   (the §5 library's own path) independent of unfinished origin syntax.
3. **Build verification:** from clean/extracted sources run `cargo package --list` and
   `cargo publish --dry-run` after provisioning the pin; demonstrate the offline extracted build,
   and actionable diagnostics for missing/wrong pin. Run a pure compiler/application build in a
   Rust-free environment and observe no Cargo/rustc invocation and no `target/`. Instrument a
   warm/no-op, private-body edit, and signature edit: no regenerated bridge/native importer checks
   for a private edit; relink static consumer to changed bytes; reject/rebuild mismatched interface
   and compare clean vs reused outputs. A Rust impl-only edit should not invalidate Andlang check
   when the contract is unchanged, but must refresh the static link/provenance. A proof-only edit
   invalidates proofs without re-emitting unchanged callers. Use a small graph fixture to reject
   the mixed cycle; add one acyclic alternating graph and feature/target mismatch test before
   calling mixed-graph support complete.

Follow-on to the smoke: test ELF and COFF before advertising them, measure boundary allocations and indirect calls with and
without specialization, then extend the existing #2/#3/#4/#13 harness. Report cold, warm, edits, CI and physically allocated
bytes under 20-worktree pressure, separately for native-only builds and matched mixed builds. Count shared bytes once and report
Cargo's retained work. Neither the demo nor the benchmarks imply an obligation to port GPUI or real-disunity. Replace the two
v0.8 roadmap bullets with **bidirectional source adapters on the versioned C ABI** and **ordinary Cargo packaging plus
driver-delegated Rust builds** when this decision is approved.

[core]: ../spec/core/language.md
[ffi]: ../spec/full/12-unsafe-ffi.md
[ownership]: ../spec/full/07-ownership.md
[build]: build-architecture.md
[formal]: formal-verification.md
[decisions]: decisions.md
[roadmap]: ../roadmap/post-0.1.md
[issue]: https://github.com/acoliver/andlang/issues/17
[package]: https://doc.rust-lang.org/cargo/commands/cargo-package.html
[publish]: https://doc.rust-lang.org/cargo/reference/publishing.html
[policy]: https://crates.io/policies
[registry-source]: https://github.com/rust-lang/crates.io/blob/main/src/controllers/krate/publish.rs
[libgit2]: https://crates.io/crates/libgit2-sys
[vendor]: https://doc.rust-lang.org/cargo/commands/cargo-vendor.html
[docsrs]: https://docs.rs/about/builds
[scripts]: https://doc.rust-lang.org/cargo/reference/build-scripts.html
[cargo-tools]: https://doc.rust-lang.org/cargo/reference/external-tools.html
[features]: https://doc.rust-lang.org/cargo/reference/features.html#feature-resolver-version-2
[linkage]: https://doc.rust-lang.org/reference/linkage.html
[unwind]: https://doc.rust-lang.org/nomicon/ffi.html#ffi-and-unwinding
[catch]: https://doc.rust-lang.org/std/panic/fn.catch_unwind.html
[cxx]: https://cxx.rs/concepts.html
[autocxx]: https://github.com/google/autocxx
[uniffi]: https://github.com/mozilla/uniffi-rs
[diplomat]: https://rust-diplomat.github.io/diplomat/
[cbindgen]: https://github.com/mozilla/cbindgen/blob/main/docs.md
[swift]: https://github.com/chinedufn/swift-bridge
[zig]: https://github.com/dajuguan/zigbuild-examples
[zigbuild]: https://github.com/rust-cross/cargo-zigbuild
[cc]: https://docs.rs/cc/latest/cc/
[cmake]: https://docs.rs/cmake/latest/cmake/
[cargoc]: https://github.com/lu-zero/cargo-c
[bazel]: https://bazelbuild.github.io/rules_rust/crate_universe_bzlmod.html
[bazel-scripts]: https://bazelbuild.github.io/rules_rust/cargo_build_script.html
