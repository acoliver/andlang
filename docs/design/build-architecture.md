# Build architecture: separate compilation and a direct LLVM toolchain

Decision D022 ([decisions](decisions.md)); issue [#13] and its discussion.
The measurements in section 9 are planned experiments, not results.

Build Andlang like C at the object boundary and like Go at the package boundary: packages publish compact interfaces, files normally own objects, and functions own semantic dependency records. An ordinary body edit should recheck the changed function, regenerate its file's object, and relink one image—not recompile importers. A separate build driver should reuse the same interfaces, objects, and generic instances across worktrees from a bounded machine-local store. Use one AIR-to-LLVM lowering, via the LLVM C API, for development and release; vary optimization, generic specialization, and linking policy, not language semantics. Establish and measure the build model before switching the default off C.

## Decision (D022)

- **Package interfaces, module objects, function checks.** Preserve D009 and use `.andi` digests for semantic, code-generation, proof, and ABI dependencies rather than one blanket invalidation hash.
- **One normal backend.** Emit native objects with pinned, prebuilt LLVM through its C API. Keep a subprocess LLVM fallback and diagnostic IR dumps. Supersede D018's bespoke backend commitment, not its C bootstrap or D019's Clight route.
- **Share development generics by layout and witness ABI.** Optimize concrete instances in release where useful; build each instance once for matching inputs, independent of who asks for it.
- **Driver-owned builds.** Resolve a package DAG, schedule deterministic compiler actions, share a bounded content-addressed store, and invoke existing linkers. Use D013 tier-1 shared libraries in dev/CI and link Andlang dependencies statically by default in release.
- **Sequence and enforce.** Finish v0.1, keep v0.2 exclusivity and `fmt`, then deliver the build model in v0.3 and LLVM dev/release in v0.4. Reopen decisions with end-to-end evidence, not standalone codegen timings.

## 1. Starting point and compilation units

This responds to [#13], [#2], [#3], [#4], [#10] and the ordering in [#14].
[Decisions](decisions.md) D001/D002 describe the Rust-to-C bootstrap and the C API constraint;
D018's release LLVM row is the starting point, not its in-house dev row.
[Stage0](../../stage0/ARCHITECTURE.md) documents a checked, program-level IR and a C emitter
with a single translation unit. That is distinct from the v0.1 self-build's planned per-module C
cache. At the reviewed checkout, `compiler/src/loader.and::sources_from` parses `STD_FILES`
from source; adding LLVM behind that loader would not make compilation separate. Preserve the
stage0 rule that lowering consumes explicit checked IR, with no back-door name lookup.

| Boundary | Unit | Work |
| --- | --- | --- |
| Parse and declare | `.and` file = source module ([mod.file](../spec/full/09-modules.md)) | Cache source parsing, imports, item headers and derive inputs separately from bodies. |
| Name/type environment and export | Package | Join declaration summaries, resolve names, consts, layouts and coherence against explicit interfaces; publish one `.andi` root. |
| Type, move, borrow and exclusivity check | Function body (or initializer/other checkable item) | Record actual semantic inputs and emit typed results and explicit AIR with drops and source origins. |
| Machine code | Stable codegen unit (CGU), initially one per source module | Emit one object from the member AIR definitions plus declarations for external references. |
| Final image | Library, executable or package test binary | Link with the platform linker; use package interfaces for type checking, not as substitutes for objects. |

Keep cyclic module imports legal within a package. Build the declaration environment before
checking bodies; handle actual semantic cycles at declaration/const evaluation, not by turning
all module imports into object-scheduling edges. Schedule ready packages by **interface**
availability, not by whether their codegen or link has finished. A package can be checked without
loading any of its dependencies' sources, including `std`. Use the package's effective surface
as the fast unchanged check and compare finer-grained dependencies when that surface changes.
A package header action may rerun after a declaration edit; it must not automatically recheck
all bodies. Exported generic and compile-time bodies must be validated before publication;
no run manifest is committed until the selected graph has actually built successfully.

Use stable declaration IDs from resolved package/module/item identities, not traversal numbers
or source offsets. A file's non-generic functions, globals and local glue normally stay together.
Generated definitions with a source owner stay with that owner; give shared type glue, generic
instances, and the entry/test registration table separate identities and ownership. Use hidden
symbols for cross-object private calls and data, not C-style textual includes. Do not key an
object on transitive callees' ordinary bodies. Dev has no cross-CGU inlining except explicitly
exposed, actually imported bodies if enabled; it need not inline even those. Design the CGU ID
as `(package, module, shard)` with shard zero by default. If a large file dominates edit latency,
subdivide *that file* by stable item IDs with a versioned partition rule. No global balancing
that shifts unrelated functions when one is added; no object or LLVM invocation per function by
default. Batch dirty units for scheduling without merging their cache keys or objects.

**Edit example.** In a dependency `parser`, change `scan_number`'s loop without changing
its signature, layout dependencies, exports, or compile-time uses. The driver hashes the
changed file; the compiler reparses it, reuses its unchanged declaration summary, rechecks
and lowers `scan_number`, and reuses the other functions' checked results. It emits only that
module's object and relinks `parser`'s dylib. The import/link surface is byte-identical; the
next run uses the new dylib with the old application and other dylibs. An edit in the application
instead relinks just the application. A statically linked executable/test that includes the
changed code must relink, but does not recompile importers. A line insertion can shift other
locations in that module's object; update debug mappings, not unrelated semantic checks.
Cross-file inlined locations, changed constants, changed layouts, initialization dependencies,
or changed instance demand can legitimately widen the set. Emit the reason for every miss.

C's common one-translation-unit-to-one-object model gives cheap native rebuilds, but C headers
can cause textual fan-out; do not copy that aspect. [Go's compiler][go-compile] compiles a
whole package, and [Unified IR export data][go-export] includes types, selected bodies and
analysis summaries with lazy decoding; it is precedent for the boundary, not for one Go-sized
object per Andlang package or our invalidation guarantees. [rustc's CGUs][rust-cgu] separate
stable and volatile code and its [incremental query system][rust-incr] fingerprints dependencies;
borrow stable ownership and unchanged-result reuse, not its cache volume or a general query
engine on day one. Keep [the design's](architecture.md) demand-driven checking for `build`
([Zig precedent][zig-ref]) and `check --all` for CI. A reachable result is not evidence that
all declarations checked; record the selected roots and completeness in action results.

## 2. `.andi`: a public surface, not an object or an AST dump

Use a compiler-versioned canonical binary index with independently hashed records and body
payloads. A logical `.andi` consists of the index plus the referenced blobs; permit a packed
form for distribution and a human-readable dump for inspection. The driver supplies interfaces
for the resolved graph; public types from indirect dependencies refer to stable IDs and the
required exported record, not copied transitive export trees or ambient lookups. A reference in
an imported body never authorizes a new source-level import. Reject incompatible schemas and
missing/unmatched referenced records. Not a stable on-disk module format across compilers;
[Swift's textual `.swiftinterface` and library evolution][swift] are distribution/resilience
precedent, not a requirement for textual encoding or stable tier-1 compatibility.

| Projection | Include | Principal users |
| --- | --- | --- |
| Semantic / checking | Public names, signatures, visibility, resolved types, const values, trait bounds, impl and coherence facts, derive results, `mut`/`take`, `copy`, `scoped` and its propagation, derived-borrow return rule and later explicit origins, safety and purity facts | Resolution, type, ownership and borrow checking |
| Representation / ABI | Layouts, including opaque private field layout where exposed by value; tags/niches, calling conventions, mangling, exports, witness/runtime ABI, target/data layout and ABI-relevant profiles | Codegen and link/load compatibility |
| Code used across the boundary | Checked generic templates; explicitly exposed `@inline`/`@inlinable` bodies; allowed cross-package `comptime` bodies and their dependencies | Instance generation, optional inlining, constant evaluation |
| Contract / proof | Normalized `requires` (including safety), `ensures`, `invariant`, `pure`, and later effects/exceptional clauses as specified | Modular verification and any consumer whose code actually uses a contract |

Record `pure` or a safety fact in both logical projections when both use it; encode its value
once. Include generic type/layout recipes where needed. Export the checked, transitive
*compile-time* closure of an exposed body: referenced type/const records and bodies required to
instantiate, evaluate or inline. An ordinary private helper called out of line stays a symbol
reference, not a copied body. If a downstream-emitted instance needs it, publish the necessary
ABI-private support symbol and signature with controlled visibility (or an explicit thunk),
not a source-visible name. Give body, proof and debug/source records separate digests.

Use domain-separated hashes of versioned canonical records: sort unordered sets, preserve
semantic order (fields, tags, initialization), use stable identities, normalize equivalent
serialization, and exclude paths, checkout IDs, timestamps, arena indices and unordered map
iteration. Include target/config only where it can affect the result. The whole `.andi` digest
addresses the index; it is **not** the key for every consumer action. In codegen a direct call
consumes a symbol and its ABI facts, not the callee implementation, and does not embed its
proof digest. The body key does include relevant logical source positions when they are
observable (e.g. panic sites); optional debug locations key only the debug-bearing output.

| Change | Required invalidation |
| --- | --- |
| Ordinary non-inline body | Own body and affected object/image; no downstream checking or codegen. Runtime behavior can change when a new library is loaded. |
| Public signature, layout, origin, `copy`/`scoped`, or impl set | Recheck actual users of changed facts, including name/impl *candidate sets*, not just winners; reemit callers only when their AIR/codegen inputs change. Re-export changes propagate through the DAG; ABI changes require affected link/load edges to refresh. |
| Exported generic body | Recheck template once in defining package, then regenerate requested instances as necessary; unchanged call signatures and witness ABI leave dev callers' checks/objects intact. Relink images that use changed instances. |
| Exposed inline or `comptime` body | Revalidate only consuming inline/eval actions; redo dependent checking if a type, const value or other checking input changes. A same-result eval stops the cascade. |
| Contract expression only | Recheck/lower the callee's changed runtime check as configured; invalidate dependent proofs, not caller objects if checks run solely in the callee and callers made no codegen assumptions. Changed purity/safety/effects can also affect checking. |

For fine reuse, on a previous clean action the compiler reports the keys and digests it read,
including *negative* lookups (e.g. no matching impl), so the driver can validate the previous
read set against today's records before reuse. Key initial scans on declared input summaries;
on an unknown/new action discover reads against the explicit input set and save the result.
Always replan on changed roots or file inventories. Use conservative invalidation for an
unclassified dependency, and add exact invalidation tests before relying on a narrower key.
Do not silently infer public caller facts from ordinary body analysis. `verify` is a separate
action using function/contract/assumption and verifier digests; never run a solver on an
ordinary build. Any future proof-driven check elision must consume explicit validated evidence
and include its digest and policy. This keeps verification incremental as required by [#11].

### Proposed service and test dependencies (#212)

Before freezing the index, trial [typed services](typed-services.md).
Hash declared service requirements with the signature, witness shape with
the ABI, and checked effects with their actual readers. Record the selected
provider and fixture snapshot in execution dependencies. Private call edges
belong in a separate build record. The [driver proposal](https://github.com/acoliver/andlang-build/pull/73)
uses those edges for tests that can change answers across an unchanged ABI.
Keep evidence digests separate unless an optimization consumes them.

## 3. Generics: share code, not type identity

Check a generic against its declared bounds once in its owning package; substitute/lower the
checked template instead of re-running source checking per instantiation. In dev/CI, select a
**layout class** of the lowered template's parameters and relevant derived representations:
size, alignment, trivial drop/move/copy where used, ABI passing and return class, and any
representation detail the shared code actually assumes (e.g. tag/niche or pointer category).
Equal byte sizes do not make an integer and floating-point ABI interchangeable. Use a uniform
internal erased ABI with indirect value slots for generic-dependent arguments/results where
needed, and a versioned witness/dictionary argument. Witnesses carry layout and the required
copy/move/drop/clone/equality/trait operations. Code that needs type-specific intrinsics,
const-dependent layouts, or observable type identity takes them explicitly via witnesses or
uses a more specific class; never erase a fact that affects behavior. Keep dictionary data and
adapter thunks separate from the shared body. Changing which implementation satisfies a
bound can change a witness without changing the body object's key.

**Identity and ownership.** The compiler emits unresolved instance requests and transitive
requests when lowering templates; the driver takes the fixed point of requests from selected
roots (normal recursive reference is a known request, not a new compile). Request identity is
defining declaration + layout class in dev, or concrete types/consts and resolved witnesses in
release, plus the relevant ABI variant. A request key for *compilation* additionally includes
checked body and consumed fact digests, target/CPU, compiler/backend/runtime versions, profile,
and debug/sanitizer/panic policy. Calls use stable instance symbols independent of the body
hash; the driver resolves each to exactly one compatible definition per link image. Keep one
resolved definition of a given logical package identity per link graph; diagnose conflicts
rather than coalescing different revisions. Requester, worktree, and link target do not enter
an instance key unless they supply an actual input. Provision the defining package's private
support symbols in its ordinary objects/stub when templates need them.

Store instance objects beside ordinary objects in the same store, under the *defining* package's
namespace. Initially use the spec's [client/shared-instance-cache rule][abi-spec]: link a cached
instance object once into each image that needs it but doesn't import an already provided
compatible instance. Build the ordered object list by instance ID; keep internal implementation
symbols hidden by default rather than relying on weak coalescing across DSOs. A static final
link deduplicates across packages; separate dev dylibs can carry the same object code in their
images, but never compile/store duplicate intermediate objects for the same key. No implicit
process-wide function/address or type-state identity via duplicated code: any identity-bearing
storage/token must have a canonical owner, not be duplicated with the shared body. Do not add
an instance DSO or change a provider's export set each time a new consumer asks for a layout.
If measured image duplication dominates the byte gate, move frequent instances to explicit
stable providers without changing request keys. A generic body edit can relink multiple images;
that is distinct from the ordinary D013 dependency-only relink case.

Release uses the same AIR and instance protocol, defaulting to concrete specialization for
statically known instances; retain sharing for the `@stable` witness ABI and for instantiation
families that measurements show add size/build cost without runtime gain. Do not blindly
specialize across D013 tier-2/resilient boundaries. Optimize per CGU/instance, cache native
objects, and use optional ThinLTO for measured cross-package wins and PGO for tuned releases.
LLVM imports/body and profile digests become optimization inputs in those modes. Validate
D008 overflow traps, ownership, enabled contracts, and normal/error behavior across modes;
measure dictionary overhead in test execution, not just compilation savings.

## 4. Compiler, driver, and package manager

The first implementation can be components of one CLI. Define a versioned,
filesystem-and-manifest action protocol usable by CMake/Bazel or another driver; no mandatory
server or package-manager process to compile a supplied input set.

| Owner | Consumes and decides | Emits / does not own |
| --- | --- | --- |
| Package manager | Manifests, pinned dependency sources, registry policy if any; obtains/verifies source and supplies stable package/variant identities | Resolved source catalog/lock data; no action/cache/link policy. Core path dependencies need no registry or solver. |
| Build driver | Resolves roots and import aliases to members of that catalog for a concrete build, selects target/sysroot/profile, validates package DAG and compiler-reported dependency edges | Schedules checks, CGUs, instances and links; owns invalidation, CAS/eviction, materialization, debug packaging, run manifests, test execution and CI/remote policy. |
| Compiler | Explicit file set or prior artifacts, resolved import map and `.andi` inputs, requested roots/CGUs/instances, target/ABI/profile, virtual source paths and declared native header inputs | Interfaces, dependency read sets, checked AIR and summaries as needed, canonical instance requests, native objects or opt-in bitcode, export/link requirements, structured diagnostics and timings. No fetching, resolving packages by scanning the world, linking executable images, or cache quota/pinning. |

Separate `scan/declare`, `check/lower`, `emit` and linker actions, with batch requests/results
for IPC; do not require one process per function/file. The compiler controls language
resolution, layout, symbol selection and which artifacts' facts are needed; the driver controls
when and whether to run an action. Frontend checking can read explicit AST/typed summaries,
not compiler-internal pointers into a different invocation. Package discovery, C header/SDK
binding inputs, native link ordering and generated assets are declared driver inputs, not
ambient compiler search. Driver clocks and optimization settings must not affect reproducibility
except through declared inputs. A no-op should validate the input inventory and previous
result digests without parsing source or starting a compiler worker. A cheap filesystem
fingerprint can accelerate hashing only when it reliably detects changes. Provide an action trace (`why` plus input digest, count and time)
and opt-in rebuild-and-compare against a clean build to detect stale dependencies.

## 5. Emit native objects through LLVM's C API

Build one LLVM module per dirty CGU or instance, with explicit triple, data layout, relocation
model, CPU/features and debug/unwind policy. Use `LLVMCreateTargetMachine[WithOptions]`,
`LLVMTargetMachineEmitToFile` (atomic staging path) or `LLVMTargetMachineEmitToMemoryBuffer`
with `LLVMObjectFile`; no assembler subprocess. Verify IR in conformance/diagnostic builds.
In dev start with **no discretionary IR optimization pipeline** and `LLVMCodeGenLevelNone`;
LLVM still does correctness/legalization work. Compare a cheap targeted IR pipeline separately
from machine-code `None` versus `Less`; release uses a pinned optimizing pass pipeline
(e.g. `LLVMRunPasses` with `default<O2>` as a baseline) and optimizing target-machine settings.
Do not equate Clang `-O0`'s entire frontend/IR pipeline with an LLVM target-machine opt level.

Prefer the pinned target's normal low-opt selector until measured per target. Test FastISel on
x86-64, and GlobalISel at low opt on AArch64, with the target's supported fallback; don't assume
that Clang's defaults match an embedding's or that all IR is supported by a fast selector.
Released [LLVM 21.1.8 headers][llvm-tm], for example, expose `LLVMSetTargetMachineFastISel`,
`LLVMSetTargetMachineGlobalISel` and a GlobalISel abort/fallback control, in addition to target-
machine opt level. Check the pinned build's exports and behavior; record selector fallback and
compare results against the normal selector. If a needed feature (e.g. a particular LTO or
unwind API) is missing, prefer an existing tool for that operation; use a narrow versioned
C ABI shim only if needed. No wrapper that duplicates the optimizer, assembler or object writer.

| Handoff | Verdict and reason |
| --- | --- |
| C API, in a compiler worker | **Default.** One IR construction, no serialize/parse round trip or per-CGU process startup. Native object caching is independent of LLVM lifetime. Use DIBuilder for metadata rather than writing textual metadata. |
| LLVM bitcode | Not the default handoff or a permanent cache of every object. Use for opt-in ThinLTO/interop or as a compact transport across an LLVM worker boundary. API-based generation still requires LLVM, and subprocess handoff serializes and decodes; do not implement a bitcode writer. Key by pinned compatible toolchain. |
| Textual `.ll` to `llc -filetype=obj` / `clang -x ir -c` | **Fallback and measurement control.** `llc` isolates codegen; clang is useful for platform-driver and LTO workflows. Text adds parsing, child startup and I/O per unit, and a standalone textual emitter also maintains an IR/debug serializer. Use API-produced dumps for repros and comparisons. If LLVM cannot be loaded in the main process, use a pinned LLVM-linked worker behind the same action protocol (AIR in, objects out), optionally calling `llc` on dumped IR for diagnosis. Do not split the semantic lowering or switch the normal path back to C. |

Initialize LLVM only on a codegen miss, once per worker; `check` and ordinary no-op builds do
not load it. Batch jobs in each build, with separate contexts/modules and target machines per
concurrent worker, not shared mutable LLVM state. Reuse worker-local target state only where
tested. Prefer bounded workers over a daemon initially, and bound LLVM/linker parallelism with
the driver's shared CPU/memory budget across worktrees. If crash isolation or startup/RSS data
warrants it, move the same lowering into isolated persistent workers, not one child per file.

Pin one supported LLVM major and an exact toolchain build per release/platform; treat the C ABI
as smaller than C++ but not a promise of indefinite source or binary compatibility. Ship a
prebuilt shared LLVM installation once per machine/toolchain, with just supported targets and
required tools/runtimes; avoid rebuilding LLVM for applications or copying it per worktree.
Report mapped/shared memory and installed bytes separately from transient output. Use a
version-checked binding layer and upgrade conformance/ABI tests. Reinterpret v0.5's bundling as
one relocatable toolchain installation, not a requirement to embed multiple copies or redistribute
platform SDKs against their terms. No Rust build dependency after bootstrap for the normal path.

## 6. A bounded shared store for 20+ worktrees

Separate the **action index** (digest of build recipe and inputs → output manifest) from the
**CAS** (digest of output bytes → immutable blob). Use a versioned encoding and SHA-256 to
fit existing remote-cache protocols; include action kind, compiler/LLVM/linker/runtime IDs as
applicable, target, CPU, options, logical paths, actual dependency projections, and digests
for SDKs/native inputs, PGO data, or declared environment. Separate identity from content:
resolved package names/provenance and logical module paths distinguish symbols; revision and
source contents are inputs, not blanket salts on every object's identity. For local path deps,
give corresponding packages the same logical workspace-relative identity in every checkout;
detect collisions and use an explicit identity for otherwise ambiguous external roots. A git
commit or worktree directory must not be a namespace for all cache entries. Do not claim
cross-host sharing unless toolchain and target outputs match under the chosen keys.

Use one local store per user by default. A worktree keeps small graph/action metadata, its
current executable/run manifest/debug views as requested, and no object forest. Link directly
from pinned CAS blobs when possible. Materialize read-only managed views by same-volume
hardlink only where no process can mutate the shared inode through the view; prefer CoW cloning
for user-facing outputs (APFS/reflink where available). Otherwise copy **only requested outputs**, not
transitive intermediates per worktree. Never strip, sign, chmod or patch a cached inode in
place. Keep link scratch and symbol packaging under the driver's accounting. Path-independent
outputs use package-qualified virtual paths, stable ordering and IDs, reproducible link options,
and external source maps; never hash a checkout path merely to make debugging work. Separate
nonreproducible final signing, timestamping and developer-specific deployment from shared
link output. A source snapshot, or verification that the bytes used still match input digests,
is required before publication during live edits.

Coordinate by digest: one producer lease per in-flight action key on the local machine;
waiters reuse the committed result. Publish verified blobs via temp file + atomic rename,
then commit the complete manifest in a transactional index; crash recovery drops abandoned
work and partial entries. Never hold an index transaction across compilation or a remote fetch.
Use short build/run leases so eviction does not race with staging/opening inputs; repair missing
blobs by fetch/rebuild. Schedule fairly across worktrees, including linker memory, and keep
compiler-internal threads inside the same global budget. Trusted opt-in remote reads/writes
use CAS digest validation plus access-controlled action results (a blob hash is not provenance).
Start local, then reuse an existing remote cache service, not remote execution for its own sake.

The driver owns a byte and entry cap with LRU-style eviction of unpinned artifacts, pressure
first on bulky/reproducible intermediates and stale profiles; capture peak as well as steady
state. Keep currently running builds and their required files pinned, cap temporary staging,
and apply backpressure or fail with an actionable diagnostic if the active working set will
not fit. Keep pins rooted only in live sessions and explicit bounded retention, not every past
checkout. Count evicted-but-still-linked/leased bytes and expire stale managed views. An
explicit copy/export is user-owned output, reported separately, not a loophole for default
artifact growth. Prefer native objects, interfaces and compact summaries; don't persist all
ASTs, AIR, text IR, bitcode and native objects for every action. Keep only measured useful
intermediate layers; `clean` drops the local view, `cache gc` operates on the shared store.

[ccache][ccache] is precedent for compiler input hashing, path normalization, clones and local
limits, not an interface-aware scheduler. [sccache][sccache] wraps compilers and can share results
remotely; neither replaces Andlang's semantic invalidation. [Bazel][bazel-cache] and [Buck2][buck2-re]
provide the action-result/CAS separation and a compatible remote protocol model, not a mandate
for their entire build system. Treat Go-class speed as a target, not permission to copy
[generics-related Go cache growth][go-cache].

## 7. Existing linkers, with stable dev link inputs

Default to D013's same-compiler tier-1 dylibs for dev/CI (`std` and dependencies), one test
binary per package. The driver links against a small **native link interface artifact**, not a
DSO's body bytes: COFF import library from deterministic exports, Mach-O `.tbd`, ELF linkable
stub (evaluate [`llvm-ifs`][llvm-ifs] and validate stub fidelity). Use existing tools and
restrict tier-1 exports to supported ABI forms rather than write a linker. Give the runtime DSO
and corresponding link input the same logical library identity. Hash the effective export
symbols, kinds, calling/layout ABI, install name/SONAME/import name, and linker-visible
relationships such as reexports and versioned imports where applicable. A validated stub is an
explicit input; if a linker/foreign library needs actual DSO contents and can't use a faithful
stub, key that edge on the actual artifact rather than claiming no relink. Keep that exception
out of the normal tier-1 path on supported targets. Hide non-ABI symbols and restrict weak
exports, reexports, exported data and link options until stub equivalence is tested.

Record a D013 compiler/target/runtime ABI fingerprint and the required dependency ABI hashes.
Clarify [abi.dylib][abi-spec]: its interface hashes at load time should be the ABI/link
projections, not digest(s) of unrelated proof text or inlining/template payloads. The driver
still validates semantic/codegen projections when assembling a runnable graph, and validates
runtime export/fingerprint against link inputs. Use stable relative loader paths (`@rpath` or
`@loader_path`, ELF `$ORIGIN`, controlled Windows application/DLL directories), not global
search-path state. Separate the executable/link result key from the run manifest, which maps
logical library names to concrete digests. Publish a complete isolated run view; retain the
previous generation for live sessions instead of overwriting loaded DLLs. This allows a new
launch with new library code without relinking consumers; it does not rewrite running code.
Explicit hot reload requires quiescence and lifetime/state rules for values, callbacks and GPU
handles before old code can be unloaded. Avoid mixed generations by default.

| Target | Default | What to compare / validate |
| --- | --- | --- |
| macOS arm64 | Xcode platform `ld` (ld64 family), via a platform driver | `ld64.lld` contender; install names, SDK framework/ObjC linking, deployment targets, dSYM, signing, compact unwind and loader behavior. Use actual measured Apple linker version. |
| Linux x86-64 and AArch64 | `ld.lld` via pinned toolchain driver | mold for ELF and system linker for compatibility; verify libc/sysroot, PIC/PIE, symbol visibility, RPATH/RUNPATH, DWARF and unwind. |
| Windows x64, then ARM64 on supported SDK/runtime | `lld-link` with MSVC ABI, UCRT/SDK and import libs | `link.exe` compatibility path; `/INCREMENTAL` experiment comparing actual `.ilk`, padding, PDB bytes and tail latency. No `.ilk` in shared CAS. |
| WASM when shipped | `wasm-ld` | WASI/sysroot and Component Model glue are separate inputs; no assumed native DSO/unwind behavior. |

Reuse driver/toolchain knowledge of startup objects, platform SDKs and runtimes (invoking clang
for **linking**, not compiling generated C). Test full links with [LLD][lld], Apple ld,
[MSVC incremental link][msvc-inc] where available, and [mold][mold] on ELF. Switch platform
linker defaults only with measured wins and equivalent ABI/debug/deployment behavior. [Go's
linker][go-link] consumes its package objects/archives and supports an external link mode;
Go does use its own linker, but its speed does not imply Andlang should build one. Do not make
stateful incremental linking a dependency; D013 cuts work even with ordinary full image links.

Release links Andlang libraries statically by default; system SDKs, graphics drivers and native
deps may still require shared libraries. Enable optional [ThinLTO][thinlto] with cached summaries
and imported modules included in invalidation, not a promise that imports never force another
backend job. Link matching clang bitcode only in a compatible toolchain; ordinary C/Rust interop
uses native archives/dylibs, `extern "C"`, explicit data layouts, ownership/allocator rules,
and pinned C-compatible Rust bridge shims, not Rust ABI or cross-language LTO as a requirement.
Validate calls in both directions and callbacks, aggregates/returns, packing, TLS where used,
SIMD alignment, and representative native/graphics dependencies (Vulkan/wgpu-native and
Metal/ObjC framework glue). LLVM supports triples and lowering infrastructure; Andlang still
owns ABI classification and matching vendor rules. Cross-builds require the intended target's
headers, SDKs, sysroot, startup objects and runtimes, not just a triple. Reserve D013 tier-2
`@stable` or C ABI for distributed binary plugins; tier 1 is a development convenience.

## 8. Debug info, containment, and retained C paths

Emit DIBuilder metadata for compile units, files, functions and locations, then finalize;
add locals, types and inline scopes for `-g=full`. Emit DWARF on Mach-O/ELF and CodeView on
Windows with link-produced PDBs. Start with line tables for CI/default cheap builds and frame
pointers by default; full local debugging is a supported profile. Generate dSYM, split DWARF
where supported, or an external PDB through platform tooling, not an Andlang debug-file writer.
Test source mapping across two checkout roots (including object paths in macOS debug maps),
stack traces, break/step/locals and library swaps in LLDB/GDB/Visual Studio. Keep object inputs
pinned until a requested debug bundle has been generated. Measure packaging and debug bytes
separately. Sanitizer profiles must include instrumentation and compatible runtime support;
LLVM alone does not supply correct instrumentation policy for Andlang's semantics.

Keep D010 **abort by default**. Before fixing the backend/runtime ABI, settle [#10]'s opt-in
`panic=unwind` design at explicit containment boundaries, with `Result` for ordinary errors.
Start with an owned-state or genuinely read-only boundary, deterministic `Drop`/`defer` cleanup,
and no propagation of an Andlang panic through an incompatible foreign frame. Use AIR cleanup
edges and [LLVM EH lowering][llvm-eh]: target personality/runtime, `invoke` and landing pads on
Itanium-style platforms, Windows funclets and platform unwind tables in the MSVC ABI. Validate
on actual hosts, across a compatible Andlang dylib, and at C/Rust entry/callback wrappers that
catch internally and return statuses. Windows is not an Itanium lowering with a different triple;
validate operand bundles and unwind/code metadata in the pinned API. Keep runtime/strategy and
boundary ABI in fingerprints. Distinguish unwind metadata needed for stack walks or the platform
ABI from debug symbols, and abort-with-backtrace from catchable unwind. Do not mark a call
`nounwind` just because a developer config usually aborts.

Owned state is necessary for the initial mutable boundary, not sufficient if aliasing via
shared state, interior mutability, foreign calls or `unsafe` bypasses it. Document allowed
capabilities and dispose of invalid owned state; poisoned shared state must not be reused
without validated recovery. For existing host state (e.g. a renderer), first use staged updates
with commit on success, or a specified panic-free operation; later consider checked exceptional
postconditions/frame conditions under [#11], not a promise of rollback from exclusivity alone.
Nested cleanup failure aborts; stack exhaustion, OOM abort, native corruption and untrusted
plugins are not recoverable in-process—use process or appropriate WASM isolation. Keep
expected-abort tests in subprocesses. A successful port is not a condition of shipping containment.

Retain C11 for stage0/bootstrap (including a distributed C snapshot of the self-hosted compiler)
and an explicit unusual-target route; during v0.3 it serves as the transitional backend and
comparison baseline. Do not spend on C parity for LLVM-only features like unwind unless a
supported fallback requires it. D019 is a **separate** checked core → verified Clight → CompCert
path, not certification of arbitrary generated C11; do not require CompCert or a commercial
license for ordinary builds. Preserve D017's core/interpreter and start assurance design and
self-verification early under [#11]/[#14], including a freely licensed route and explicit 1.0
trust claims. A proof ending at LLVM IR does not prove an executable: runtime, LLVM, linker,
foreign code and platform assumptions must be stated. D019's existing 0.9 commitment is not
silently rescheduled here; bring any change to Andrew with assurance evidence. Existing C-based
BMC experiments may run separately in verification, never on the normal native build path.

## 9. Measurements and evidence that would change the decision

Use **one harness** for [#2]/[#3]/[#4]/[#13], extending [compile-speed](../evals/compile-speed.md).
Run reference absolute gates on the documented M2 Max and native Linux/Windows matrices for
correctness and timings. Pin compiler/linker/SDK versions, revisions, core/job caps and mode
flags. Cold means empty build cache with OS page-cache policy separately recorded; warm CI
includes cache transfer. Match functionality, checks, FFI, debug information, LTO, profile,
threads and cache state across comparisons or report the deviation. Interleave alternatives,
discard warmups as in the evals, give median/p95 and dispersion across repeated trials (size the
sample for a meaningful p95). Use same-job calibrated CI ratios; compare fixed workloads on
reference hardware before calling a regression. Do not sum parallel stage medians.

Workloads: self-hosted compiler, maturity suite, scaling DAGs (many packages and a large package,
layout-heavy and witness-heavy generics), and rd-chess; add scoped rd-uqm, real-disunity and
GPUI-like cases when practical. Generate comparable C with ccache, Go and Cargo workloads;
include clean and warm baselines, recording Rust toolchain artifacts separately. Issue [#2]'s
Go 1.23.2 numbers are illustrative, not an acceptance baseline. Do not use stage0's single-file
`-O2` timing table as v0.1 self-build or LLVM performance evidence. Record build and test
execution separately and together, CPU and peak aggregate RSS, action counts/reasons, cache
hits/dependency downloads, bytes transferred, and physical disk high-water/steady state.
Time file hashing, lookup/I/O, parser/resolve, check/borrow, instantiation, AIR, LLVM startup,
IR construction/parse/bitcode, debug metadata, IR passes, machine selection/emission,
link, debug packaging, launch and test execution; report critical-path attribution.

| Experiment | Required observation / response |
| --- | --- |
| `noop`, `body_edit`, `body_edit_core`, `check_body_edit`, `sig_edit` and exact `.andi` rows | Trace changed file, checked bodies, CGUs and linked images. Zero downstream check/emit for ordinary unchanged interfaces; zero consumer link on ABI-identical D013 dependency edit. Change a layout/impl candidate or comptime result and prove actual users update. Compare clean artifacts/results, especially after removing declarations or switching profiles. Any stale reuse or ordinary downstream rebuild fails. |
| Map file granularity | Hold AIR, jobs and linker fixed; compare package CGUs, file CGUs, and stable shards on large-file edits. **Proposed tuning trigger:** shard exceptional files if CGU re-emission is >50% of a missed warm-edit budget and sharding cuts p95 by ≥20% without >10% cold or footprint regression. If tiny files mostly spend time setting up LLVM, batch scheduling first; coarsen only if the edit gate and locality still hold. |
| Pin codegen and compare transports | Compare identical LLVM IR/target/features with in-process, `.ll` and `.bc` to `llc`, plus clang IR input, matched IR passes, API and actual selector used. Compare same AIR with cached C at `-O0` (existing baseline and normalized v0.3 action graph). Test fresh vs reused worker, one vs many dirty units and debug/panic on/off. **Proposed trigger:** switch the handoff if a subprocess/worker path consistently lowers p95 whole-edit time by ≥15% on reference and another tier-1 host, or fixes a reproducible RSS/packaging gate miss, with correctness and cold/byte gates intact. |
| Generic fan-out | Count one compile per unique effective instance key across two consumers and across worktrees; layout-count vs concrete-count scaling. Measure dictionary cost with contracts/traps enabled and compare optimized execution/specialization, link and disk. **Proposed trigger:** if dictionary-heavy dev suites are ≥10% slower end to end than selective specialization (build plus execution), specialize only the measured hot families; don't regress sharing/storage gates. |
| Link and load | Same objects for static vs D013, link-only and edit-to-test, debug mode and clean/warm, including vendor linkers and mold/MSVC options. Verify unchanged import artifacts/inode-independent digests, executable reuse, stable manifests and correct runtime loading; reject mismatched ABI. **Proposed default-switch trigger:** ≥20% p95 edit-to-test gain at matched debug/ABI/deployment and no footprint or cold gate regression. |
| Twenty concurrent worktrees | Cold same deps at a start barrier, then warm unchanged plus divergent edits on independent branches, including identical edits in two roots, eviction pressure, crash/restart and offline warm cache. Exactly one successful emit per distinct matching dependency/instance key in a cold shared run, zero unchanged emits when retained; no false hits on differing edits and bounded persistent size. Publish latency/queue distribution and compare isolated stores and serial runs; no requirement that a saturated CPU hides queueing. |
| Profile and platform correctness | Differential interpreter/C/LLVM and release tests, C/Rust ABI probes, debugger tests and plugin cleanup/host survival/nested-abort probes. Compare full vs line debug and abort vs containment with compile/link/RSS/allocated bytes and normal-path runtime. An ABI or unwind failure blocks that target/profile, not a reason to accept unsafe lowering. |

Measure allocated space on an isolated volume/quota with source-only baseline and controlled
snapshots/other writers; count filesystem blocks once across hardlinks (device/inode), and use
physical allocation deltas or extent accounting for CoW instead of summing `du` for APFS
clones. Report both logical bytes and measured physical high-water/settled bytes with caveats;
include store, link scratch, managed views, debug, retained pins and all worktrees. Report
installed LLVM/toolchain and separately accounted SDK/sysroot installations on their own rows.
Measure on the same accounting basis for the matched Rust `target/` comparison.

**Existing gates:** v0.1 cold self-build <10 s and body edit <2 s on the reference machine,
scoped to the bootstrap. Move the build-model gates from the old v0.4 label to v0.3: incremental
check <0.5 s, ordinary core edit no downstream rebuild, cache ≤1/10 of matched Rust `target/`
after cold debug + release + tests, only the changed ABI-compatible dependency relinks, and
D013 test link ≤1/3 of static in applicable tests. Publish the 20-worktree baseline at v0.1 and
make it a failing gate with the shared store. Keep the >10% cold/edit/cache regression gate
on comparable reference workloads, not across unmatched scope. At 0.9 require ≥3× cold
and ≥5× ordinary incremental debug speed versus matched Cargo; warm release without new
cross-package imports re-optimizes only changed package code. Test the ThinLTO case too and
report actual necessary import invalidation. Retain the roadmap runtime targets (LLVM milestone
A+B geomean ≤1.25× Rust; 0.9 geomean ≤1.05× and no benchmark >1.25×).

**Planning targets, not results:** [#2] calls Go-class speed acceptable at 0.9 and beating Go
aspirational, with roughly ≤30 s cold self-build, <2 s ordinary edit, <200 ms no-op, <500 ms
check, <500 MiB normal self-build intermediates and roughly <1 GiB native installed toolchain
plus own dev build artifacts excluding separately accounted SDKs/additional targets. Calibrate
against real growth without relaxing architectural gates. Track cold/warm full CI and the whole
edit/test loop, not just per-package wall time.

**Backend reconsideration bar (proposed, not benchmark results).** If a hard end-to-end gate
still misses after demonstrating correct reuse, linking, cheap debug and sharing, publish
traces. Replace LLVM codegen with a prebuilt-object replay to establish the critical-path floor.
E.g. if measured LLVM-only time is smaller than the miss margin, even zero-cost codegen cannot
close it. Require repeatable gate misses and residual LLVM cost of ≥30% of the critical path
on the affected workload after tuning integration, plus a matched prototype that closes the
miss with ≥20% headroom at p95. Test an existing backend first (e.g. Cranelift through a prebuilt
C ABI shim, QBE on its supported targets, both with capability gaps reported); require matched
ABI/debug/cleanup and runtime correctness, not just addition kernels. If none can meet the
required support, reconsider only the measured bottleneck, with a portability/maintenance case
before any bespoke work. [Zig 0.15.1][zig-release] documents its x86-64 Debug backend defaults
with platform exceptions and continued LLVM support; it is evidence that alternative codegen
can help, not that Andlang needs multiple maintained backends without similar measurements.

## 10. Milestones and unresolved risks

1. **v0.1:** finish self-hosting under D001; publish baseline and pass its scoped gates. No
   build-architecture rewrite on the bootstrap critical path.
2. **v0.2:** follow the roadmap: state/prove the Rocq ownership rules, implement exclusivity
   and fix compiler/`std`, deliver canonical `andlang fmt` and the core/interpreter. Carry
   semantic, cleanup and source-origin facts into AIR. Keep optional language decisions separate.
3. **v0.3, build model:** first `.andi`/DAG and per-body invalidation, then C-backed per-module
   object actions and shared generic instances; shared local CAS, 20-worktree gate, D013 dev
   link inputs/run views. Add opt-in remote cache over the same protocol after local reuse is
   proven. Implement independent proof keys and settle #10's boundary/ABI RFC before LLVM fixes
   the ABI. Establish native stub/loader behavior on the initial targets rather than delay all
   linking evidence until LLVM. This swaps the current [post-0.1 roadmap](../roadmap/post-0.1.md)
   v0.3/v0.4 order as proposed in #14.
4. **v0.4, LLVM:** object emission and profiling on macOS arm64, then Linux arm64/x86-64;
   promote the same direct backend to dev and release on supported targets. Prototype Windows
   COFF/CodeView and EH early; declare support only with native tests (full Windows support
   remains scheduled in v0.8). Add containment lowering, debug workflows and nightly
   interpreter/C/LLVM differential tests. Optional ThinLTO/PGO gain admission by measurement.
5. **Later:** v0.5 C import/export, toolchain packaging and cross-compilation; v0.6 graphics
   and safe hot reload; v0.7 WASM and component glue; v0.8 stable ABI and Rust bridges.
   Formal work progresses in parallel through 0.9 and 1.0 under #11/#14, independently of
   ordinary builds. Publish which features and assurance claims actually passed their gates.

| Risk | Mitigation / failure signal |
| --- | --- |
| A coarse or incomplete dependency graph reruns everything or yields stale outputs | Small explicit actions, lookup miss/impl set dependencies, edit fixtures, deterministic snapshot and clean-build comparison. |
| Fine units make object startup, symbol tables and linker I/O dominate | File CGU baseline, worker batches and measured sharding; keep volatile instances separate. |
| Cross-image generic duplication or debug info consumes the byte budget | Measure section and store bytes, default CI to line tables, add explicit shared providers only with measured evidence. |
| Dylib ABI and loader semantics diverge by platform | Stub equivalence, load-fingerprint and runtime-generation tests; use platform linker fallback and isolate unsupported foreign edges. |
| Twenty clients exhaust RAM or evict the hot set | Shared leases, fair CPU/memory tokens, bounded staging, active-set pressure tests, no orphaned retention. |
| LLVM integration expands into a compiler/toolchain fork | Pin/reuse prebuilt tools, keep shim narrow, maintain C ABI/LLVM lowering tests; block a bespoke backend without the residual-cost case. |
| Containment or verification claims outrun semantics | Per-target cleanup/FFI tests, explicit assurance boundaries, independent proof actions; no claimed native-fault recovery or ordinary-build proof work. |

[#2]: https://github.com/acoliver/andlang/issues/2
[#3]: https://github.com/acoliver/andlang/issues/3
[#4]: https://github.com/acoliver/andlang/issues/4
[#10]: https://github.com/acoliver/andlang/issues/10
[#11]: https://github.com/acoliver/andlang/issues/11
[#13]: https://github.com/acoliver/andlang/issues/13
[#14]: https://github.com/acoliver/andlang/issues/14
[abi-spec]: ../spec/full/12-unsafe-ffi.md
[go-compile]: https://go.dev/src/cmd/compile/doc.go
[go-export]: https://go.dev/src/cmd/compile/README
[go-link]: https://go.dev/src/cmd/link/doc.go
[go-cache]: https://github.com/golang/go/issues/76946
[zig-ref]: https://ziglang.org/documentation/0.15.1/#File-and-Declaration-Discovery
[zig-release]: https://ziglang.org/download/0.15.1/release-notes.html#x86-Backend
[swift]: https://www.swift.org/blog/library-evolution/
[rust-cgu]: https://rustc-dev-guide.rust-lang.org/backend/monomorph.html#codegen-unit-cgu-partitioning
[rust-incr]: https://rustc-dev-guide.rust-lang.org/queries/incremental-compilation.html
[ccache]: https://ccache.dev/manual/latest.html
[sccache]: https://github.com/mozilla/sccache
[bazel-cache]: https://bazel.build/remote/caching
[buck2-re]: https://buck2.build/docs/users/remote_execution/
[llvm-tm]: https://github.com/llvm/llvm-project/blob/llvmorg-21.1.8/llvm/include/llvm-c/TargetMachine.h
[llvm-ifs]: https://llvm.org/docs/CommandGuide/llvm-ifs.html
[llvm-eh]: https://llvm.org/docs/ExceptionHandling.html
[thinlto]: https://llvm.org/docs/ThinLTO.html
[lld]: https://lld.llvm.org/
[mold]: https://github.com/rui314/mold
[msvc-inc]: https://learn.microsoft.com/en-us/cpp/build/reference/incremental-link-incrementally
