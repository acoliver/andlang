# Bidirectional Rust interoperability and library replacement

Status: **proposed D025**, responding to [#17][issue]. This replaces the
[proposal][prior] discussed at 00:20Z, not an accepted decision or implementation.

## Executive summary

Keep the Rust API in Rust and compile the implementation in Andlang. Generate
both sides from reviewed contracts and join them with a versioned platform C
ABI. Rustc specializes small typed adapters where downstream types are known;
Andlang never sees those types' layouts or recompiles its implementation for
them. Give each state transition one owner. Remove an internal adapter when
its last cross-language use disappears.

The acceptance case is a substantive GPUI rewrite with **zero downstream Rust
source changes** in both pinned personal-agent and Zed, including tests and
macro invocations. Only dependency/package configuration, lockfiles and
consistent dependency overrides may change. Preserve API, behavior, applicable
features, native platform support and performance. Rust still owns real Rust
references and objects, trait and macro machinery, and typed platform/task
projections. Andlang owns the framework. A shim over the old Rust engine does
not pass. Neither a smoke test nor a port is an Andlang release gate.

Ship normal Cargo source consumption. For frequent body edits, use a
driver-managed launch of unchanged Rust binaries with a newly selected native
provider. Measure that separately from bare Cargo and static linking. GPUI
speed and disk targets are proposed, not measured. The hard near-term work is
settling ownership and build seams before they freeze, not porting GPUI now.

## Decision (D025, proposed)

- **One reviewed bridge contract, two native APIs, one versioned wire ABI.**
  Support direct closed calls, scoped loans, explicit owned foreign values,
  open-type operation tables and retained callback/task protocols. No Rust ABI,
  type census, shared allocator requirement or implicit reference counting.
- **Preserve defining Rust declarations for replacements.** Keep the two
  exact GPUI surfaces and Rust crate identity within each graph. Store and
  project real Rust values where Rust can observe them; run framework policy
  and algorithms in Andlang. Delete adapters at dead crossings.
- **Reenter via checked leases and single-use resumable requests.** Release
  physical engine borrows before user code. Keep conflicting logical access
  excluded. Separate normal/domain/contained failure and terminal exits;
  no unwinding through the wire ABI. Keep D010 abort by default.
- **Cargo resolves Rust; the D022 driver owns native builds and selection.**
  Ordinary Cargo source builds use a native archive and a pinned installed
  driver. Managed development uses the interface-only adapter and a shared
  provider pinned at launch. Ship static by default where appropriate.
  Andlang roots aggregate live Rust imports in one Cargo `staticlib` per
  compatible final image/domain. Pure Andlang never starts Cargo or rustc.
- **Freeze only the necessary foundations.** Model place origins and scoped
  capability/cleanup rules before the v0.2 proof and checker. Freeze projection,
  export-root, library-entry and provider-edge semantics in v0.3. Stage
  retained/concurrent implementations and containment on their own evidence;
  keep D023 proof coverage explicit and verification off the build path.
- **Demand evidence.** First try the real two-way build and second-module
  migration. Then measure source against source with exact upstream and
  consumer parity before claiming GPUI adoption or build wins.

## 1. Objective, evidence and departure from the prior proposal

This extends [D009/D010/D012/D013/D022/D023/D024][decisions], not Rust ABI policy.

[Andrew's requirements][andrew] take precedence over the earlier proposal's
finite instantiations, non-retained callbacks and single static-library edit
loop. Keep its idiomatic APIs, allocator separation, two-way smoke test,
ordinary Cargo packaging and D022 compilation boundaries. Credit [OpenAI
Codex's 03:02Z design][issue] for the live-crossing rule, App payload store,
frame slots, typed results, resumable tickets, launch selection and the
second-module test. These are the architecture, not alternative backends.

The revisions below are separate acceptance surfaces. `0.2.2` is not a
sufficient compatibility key: the old `Element` requires `IntoElement`; the
new `Element` requires `Sized`, has a blanket `IntoElement` impl and adds a11y
hooks ([old][old-element], [new][new-element]). Their executor and feature
surfaces also differ ([old manifest][old-manifest], [new][new-manifest]).

| Surface | Baseline | Selection |
| --- | --- | --- |
| personal-agent | [183601b][pa-root], including vendored selection | The [main][pa-root], [vendor][pa-vendor] and vendor dev dependencies name [c67328ab GPUI][old-manifest]. Override the actual git source consistently, including normal/dev uses and feature unification. |
| Zed | [7c643f45][zed-root] | Redirect workspace paths and direct path edges consistently. Platform crates, macro helpers, test crates and reexports must use the same defining types. |

Check resolved package/unit graphs and compile inter-crate type handoffs;
unchanged `use gpui::...` text is not evidence of a single Rust type identity.
Preserve version-specific semantics above shared Andlang modules where their
actual inputs and contracts match. Do not force identical native products
when cfg, protocol or semantics differ. Start with personal-agent as the
first real consumer; Zed is still required for completion. The supported
matrix comes from the two baselines, not from which machines run the first
experiment. Inventory desktop, headless/test, accessibility, optional GPU and
input features, and split iOS/web/other roots; measure and disposition each.
Do not silently declare a relevant platform or feature irrelevant.

**Corrections and qualifications to Codex.**

1. `read` is not a foreign loan that ends at the C call, nor does last-handle
   drop prove dead storage. Rust holds the owner borrow. A handle may move
   across threads without giving the receiving thread access to its payload.
2. The `as_mut` guard has specific notification ordering, unlike ordinary
   update. `with_element_state` uses typed key namespaces and moves values;
   the old source's `expect` on `Option<S>` alone does **not** establish
   same-key nested rejection: it removes the map entry before calling `f`.
   Characterize the pinned behavior rather than inferring it from the panic
   string. Use an explicit safe compatibility rule (§4).
3. Treat take/reinsert and checkout/return as storage protocols, not
   transactions. Rust user code can mutate external state, move `S`, or panic
   after its destructor ran. No general rollback. Shared references do not
   prove immutability of Rust interior state.
4. Public `Scene` vectors are not a write-only cache of hidden native data.
   They are authority wherever Rust may mutate them; derived indexes have
   separately specified validity. Don't infer that every backend consumes
   every vector or that arbitrary public writes repair upstream invariants.
5. Keeping `Task` identity means keeping real Rust task machinery, not just
   defining a lookalike and a waker. Move scheduling policy at the runnable
   seam, keep the scheduler's typed substrate, and count the cost (§4, §7).
6. Static relink without rustc is not the shipping Cargo baseline. Use a
   normal static rebuild for correctness; treat exact replay as an experiment
   with bounded storage, never as a reason to ship stale code. Freezing
   `.rs` bytes is necessary for reuse but is not a Cargo invalidation policy.

**Evidence boundary.** We inspected pinned web source for the cited calls,
manifest entries, lockfile edges, macro test implementation and workflow. No
port, Cargo unit-graph trace, upstream failure characterization run, or
benchmark was performed for this draft. Some guessed raw paths returned 404:
`gpui/src/list.rs` is actually [elements/list.rs][list]; macro test behavior
was checked in `gpui_macros/src/test.rs`, not the unavailable guessed `src/lib.rs`
paths; the guessed `gpui_macos/src/metal_renderer.rs` was unavailable. Backend
claims below rely on `draw`, `window/native_views.rs` and `Scene`, not on that
renderer file. No claim that all derive expansions, platform paths or retained
feature combinations were audited. Those are explicit parity obligations.

## 2. Replacement generator, authority, and build cost

Capture the pinned declarations, expanded API inventory, feature/target
conditions and defining Rust crate. Prefer retaining upstream Rust tokens
where they carry semantics: trait defaults, generic/const/lifetime binders,
receiver modes, aliases, reexports, public fields/enums and exhaustive
patterns, hidden macro paths, unsafe contracts and real `const fn` bodies.
Code called during Rust const evaluation cannot call the native provider.
Keep the smallest required Rust const implementation; compare against native
runtime behavior if both exist. For new Andlang APIs, start at the typed
export summary instead of capturing Rust.

Give the driver a reviewed map at item, module or package granularity.
Example (illustrative schema, not new language syntax):

```toml
[[replace]]
surface = "gpui::Window::with_element_state"
revision = "c67328ab2e0d572718575e02ae07db37552e1cbe"
implementation = "ui::state_slots"
adapter = "typed_take_and_replace"
protocol = "frame-state/v1"
operations = ["claim", "commit", "cancel", "expire"]
```

For an interior module the small Rust shell stays in its original lexical
scope; it can supply private or `pub(crate)` services via typed calls. A
package replacement ships a Rust facade crate. Resolve one owner per item and
transition; `Rust → Rust` stays normal Rust, `Andlang → Andlang` is a normal
`.andi` import. Do not interpose on every internal Rust or native call. Native
clients without Rust depend directly on the engine interface, not the facade.

Classify every reachable public, macro-visible and retained test item by cfg:
value mapping, real Rust projection, scoped loan, owned token, generic table,
or explicit typed hook. Each exception has an owner, rationale, effects,
compile fixtures and parity tests. Unknown retention, ordering, origin,
threading or failure behavior blocks publication of that claim; it does not
become a generated `unsafe` assumption by default. Use pinned extraction tools
at port/update time if useful, but rustc type-checks emitted ordinary source
at use time; no compiler fork or full consuming-source scan. Diff positive
and negative client fixtures by revision and run pristine consumer sources.

Generate private raw signatures, C header, checked Rust and Andlang facade
pieces, `.andi` foreign summaries, wire/registration manifests and layout and
behavior probes from the contract. Keep the unsafe boundary concentrated in
reviewed templates/hooks. Include semantic obligations hidden by Rust types
(e.g. unsubscribe during dispatch); rustc does not validate them for us.

### 2.1 GPUI ownership split at the endpoint

| Rust remains responsible for | Andlang implements |
| --- | --- |
| Public API, real fields/builders, trait impls/defaults and declarations, derives, proc/declarative macros, Rust const evaluation, type identity | Engine data and algorithms, policy behind builders, native built-in node lowering and traversal |
| App-owned typed/erased payload storage, downcasts/deallocation, Rust strong/weak bookkeeping and mailboxes, guard/check-out mechanics | Entity lifecycle, release and observer order, effect/update depth, invalidation, dependency tracking and focus/action/event routing |
| Frame arena slots and destructor metadata for arbitrary Rust elements and phase states; retained Rust state cells; actual Rust contexts and typed return slots | Frame phases and caches, state keys/expiry, hit testing, layout/measurement, virtualization/scroll decisions; no Rust traversal loop deciding policy |
| Captures, Rust function values and futures, `Task`/typed results, runnable/waker and scope glue | Scheduling, timers, priority/affinity policy, deterministic test dispatch and lifecycle |
| Rust-visible platform/scene/text data and adapters at live hooks; OS or GPU bindings where Rust types or platform glue are necessary | Text run/line/cache processing, shaping/raster orchestration, scene construction, ordering, batching, rendering algorithms, GPU resource and platform event-loop orchestration |

Use native platform/system primitives (e.g. OS text, font discovery or graphics
APIs) where justified; parity is about behavior, not mechanically translating
foreign libraries. Rust user views, third-party elements and Zed editor logic
are consumers, not engine code to port. Do not count a delegated Rust layout,
text, graphics or platform engine as a completed Andlang responsibility. Keep
retained backend policy visible during migration; remove it or report the
unfinished work. Stock platform crates may exercise compatibility initially;
at completion preserve live public facades while moving their substantive GPUI
work. Keep exact shared public types instead of adjacent structural copies.

### 2.2 What still costs rustc work (not an estimate)

Record host macro and build-script crates and dependencies, facade parsing,
checking, metadata/rlib/debug outputs, generic trampoline instantiations and
their downstream code/debug bytes, unsafe glue and typed storage operations,
retained task/runtime crates and OS/GPU binding crates, feature variants,
link/relocation, tests and final image/symbol handling. Break out generated
source, retained upstream source, reviewed handwritten hooks and each crate's
exclusive compile work in the trace. Count Rust storage operations, conversions,
allocations and drop/wake traffic at runtime too. A `Box<dyn Any>` payload and
Rust arena are real machinery, not an API-only stub. The amount of unavoidable
Rust compilation is unknown until measured; facade LOC is not a proxy for it.

## 3. Wire calls, open types and state transitions

**Wire ABI.** Use namespaced C entries; fixed-width scalar tags, validated
records, target-sized lengths, opaque owner tokens and pointer/count spans.
Canonical semantic and ABI IDs are separate from source SemVer and content
hash. Tables identify family, wire major, size, required entries and semantic
protocol; reject absent/incompatible entries before exposing safe APIs.
Additive slots require negotiation. Validate tags, range arithmetic, offsets,
alignment, init masks, ABI call/return class, sysroot/CRT and target. Never
reinterpret Rust `Vec`, `String`, type/trait metadata, pin/panic objects,
`Option` layout or arbitrary enums. Never read padding as data. Layout probes
are necessary, not proof of provenance, exclusivity or bit validity. A span
loan specifies provenance, initialized extent (including empty and ZST policy),
access and duration; a pointer borrowed for the call is never a retained token.

Use direct calls for closed leaves (value math, bulk vertices) and typed
projection when no wire call is necessary (Rust payload lookup). Prefer
contiguous buffers and in-place read/write only for compatible proven layouts
and validity; otherwise convert into reusable buffers once per useful batch.
Use caller spans or producer-owned buffers with origin-side release. Do not
marshal every glyph or allocate a message per element. Do not combine calls
whose intervening behavior is Rust-observable.

**Open types.** A generic safe Rust entry names one trampoline instantiated
by normal rustc wherever the consumer instantiates the API, not by an Andlang
build action. For example, `RenderOps` binds a `render::<V>` thunk. It checks
provider/slot, projects `V`, calls `V::render`, consumes its opaque result
with the native `IntoElement` path and supplies an element slot. An element
operation family binds typed layout, prepaint, paint, accessibility (as
applicable) and release functions for `E`. Associated types remain resolved
under Rust trait bounds; only layout IDs, outcomes and tokens cross. `R`
may be a borrowed Rust result when the real signature permits it; leave it
in Rust storage under the original lifetime rules. No implicit `'static`
bound on arbitrary outputs. In the ticket path the Rust dispatcher invokes
its local typed thunk, not a pointer sent back by the engine. The engine
stores validated family/receiver IDs; callbacks that actually cross C use
non-unwinding entries with the same obligation records.

Use a local type key registry mapping Rust `TypeId` to opaque provider-local
keys when a typed namespace is needed; equal Rust types across call sites
must share the key. Do not serialize TypeId, use names as identity, or use
monomorphized addresses as unique type IDs (code can be merged or duplicated).
Select table receivers by instance/domain, slot kind, generation and type
family; validate even if public Rust objects are statically typed. Keys and
function pointers do not escape provider lifetime. A closed API needs no
registration table just to use a scalar. Keep generic bodies small; use
non-generic local helpers for state and error formatting. Test codegen growth.

In reverse, an Andlang adapter imports reviewed Rust services with generic
projections: exact concrete Rust trait/associated types where needed; opaque
values and operations where type is intentionally erased. For implementing a
Rust trait with an Andlang body, define a local Rust proxy with typed trampoline
methods where coherence permits it. If Rust caller monomorphization/consts
require a concrete Rust layout, do that work in Rust; no foreign trait solver
or claim of arbitrary orphan impls. Andlang's *own* generics still use D022
layout sharing; these wire tables aren't its internal witness ABI. For fixed
native inputs, all consumers reuse native CGUs and provider build products;
link forms may differ. No concrete downstream Rust type, registry contents or
consumer identity enters an engine CGU key.

### 3.1 Reentry and capabilities

Use a return-to-host step protocol for effectful reentrant engine operations.
The Rust facade owns the actual `&mut App`/`&mut Window` reborrow chain. A step
returns a closed value or a request and ticket; only the Rust frame owning the
projections executes the request. An engine step runs with short borrows/locks,
not an engine `&mut` or a lent buffer held across arbitrary host calls. Keep a
logical exclusive lease on the checked-out slot/state and track allowed child
operations using declared regions and phase context. Do not reconstruct a
second App or Window reference from a raw pointer in a nested callback.

```text
step = begin(operation, instance, args)
while step is Request(ticket, payload):
    guard = arm_cancel(ticket)
    outcome = invoke_on_existing_rust_reborrow(payload)  // contains panic as specified
    step = resume_once(guard.take(), outcome)
return finish(step)  // only here return typed R or resume Rust unwind
```

A ticket is a linear obligation, not a raw stack address. Bind it to instance,
provider generation, scope, operation, phase and thread. Validate scope and
allowed use, consume before resuming, reject replay/stale/reordered tickets;
cancel transitively/unwind in appropriate nesting order. Synchronous
continuations can use stack/reusable storage; retained work owns its state,
not a borrow from the Rust caller or an engine stack. No generic task queue
or heap allocation is required for closed synchronous operations. Call-only
leaf tables may be invoked directly under reviewed no-reentry/no-retain rules.

Represent each resource with separate owner, valid identity and access state.
For a consuming call admitted with valid capabilities, transfer on entry for
all returning paths, or specify an explicit reservation/acceptance handshake
before moving; a rejected preflight does not consume. If returning ownership,
issue a new explicit output obligation, never two owners. Destroy and free on
the allocating side/thread, with no unrelated lock held. Queue release only
via an identity/affinity mailbox, check stale messages before running user
code, and let in-flight leases finish. Reduce pins rather than resurrect
generations. Retire identities instead of wrapping unsafely.

For retained `Fn` keep a live invocation reference and forbid concurrency
unless the contract and Rust bounds permit it; `Fn` is not a guarantee of no
interior mutation. `FnMut` must not be invoked recursively/concurrently through
the same exclusive capture; queue or reject at the family-defined point.
Consume `FnOnce` before invocation, even if it panics. Unsubscribe tombstones
the slot immediately for future invocations; drop captures once the last
invocation is gone, including cancellation and shutdown. Supply only scoped
callback arguments, using Rust HRTBs/reborrows where applicable. An owned
Rust capture graph can be retained without storing an Andlang borrow.

### 3.2 Exits and containment

Use explicit status and initialized output mask for success, domain failure,
contained language failure and protocol rejection. Unexpected malformed ABI
fails closed before reading typed data. Ownership on failure is contractual.
Never unwind, longjmp or cancel through plain C entry frames. Allow Rust unwind
inside Rust under its actual panic strategy; catch before returning through
any foreign trampoline. For the request loop catch on the Rust side *between*
wire entries; repair/cancel native obligations before any Rust-only resume.
Keep the payload in Rust, never silently run its destructor in cleanup; if no
Rust resumption path, use an explicit status policy with a retained/released
payload or a documented exceptional leak/subprocess abort. Justify every use
of `AssertUnwindSafe` against the exact footprint, not merely `&mut`.

Do not assume Andlang can catch in the current C/abort path. For [#10][i10] settle
opt-in owned/read-only and staged/exceptionally specified mutation before
freezing v0.4 ABI. A contained Andlang panic finishes `Drop`/`defer` inside
Andlang; the wrapper returns status after cleanup. On Rust panic during an
update distinguish lease cleanup from payload recovery. Restore structural
invariants or remove/quarantine invalid state; no framework reentry into a
broken object. Replay the original Rust panic only when outside foreign frames
and restoration/disposal conditions are met. Match observable upstream failure
behavior when defined; if it cannot be safely preserved, flag a compatibility
conflict, not a quiet conversion to `Result` or blanket success claim.

No requirement to recover in process from `panic=abort`, second panic during
required cleanup, process exit, stack exhaustion, OOM abort or native UB.
Provide isolation for untrusted plugins. A forgotten safe guard may leak a
value or make a slot/app unavailable; safety cannot require its `Drop` to run.
Do not reset a lease merely because control came back from Rust. D024's
unit-tail discard is explicit statement cleanup before the block's defers;
generated elaboration follows that rule, not an implicit transfer of a
non-unit Rust result or delayed drop to boundary exit.

## 4. Worked GPUI crossings and failure tests

### 4.1 Entity read, update and guard

[ChatView][pa-chat] accesses a real downstream field with `read(cx)` and
updates another entity's arbitrary Rust fields and calls `notify()` in the
closure. [`Entity::read`][new-entities] is `fn read<'a>(&self, cx: &'a App)
-> &'a T`. Both entity maps hold `Box<dyn Any>` and downcast to a true `&T`
([old][old-entities], [new][new-entities]). [`Context<T>`][old-context]
actually derefs to `App`. These are not opaque FFI references.

**Read.** App's Rust store owns stable live payload allocations. Authorize
access by App/store identity even in release, generation and downcast. Record
an access under `&App` in a narrow interior-mutable journal; drain at the
appropriate access-scope boundary in order, including nested frame scopes.
Do not run effects or user code while recording. Return the downcast of
Rust storage tied to `&App`, not the handle or a C guard. Keep this hot lookup
Rust-local. Rust's strong/weak counts and pending release mailbox can change
while the reference exists, but removal, replacement and freeing payloads
require exclusive access via that same App. Last strong drop causes weak
upgrade to fail at the correct point; even off-thread it cannot reclaim the
allocation. Andlang chooses when to request release and observer effects;
only Rust holding `&mut App` can enact them. The engine has no independent
raw payload pointer. This is compatible with lawful `T` interior mutability;
no snapshot promise is inferred for Rust `T`.

**Tests:** keep `let value = e.read(&app); drop(e); use_value(value);` legal with
a drop spy still alive, including a last strong handle dropped on another
thread. Check weak failure and drop/release-observer order after a legal
update. Compile-fail mutating or destroying App while the reference is used;
try wrong App with colliding slot numbers and stale generation in release;
compare invalidation of a view whose only dependency is read, including the
new revision's nested access scopes.

**Update.** The newer upstream already splits an erased [`update_entity_erased`][new-update]
from a [generic wrapper storing `R`][new-result]. Open an engine update scope,
check out the box in Rust (slot unavailable, own a lease), then return to the
Rust caller with no broad engine loan. Build `Context<T>` by reborrowing the
actual App. Invoke `Option<F>::take()` with `&mut T` from the checked-out box;
keep `Option<R>` on the typed stack. Context operations may make child engine
steps, e.g. update B while A is out. The same A cannot be read or leased again:
match the pinned `double_lease_panic` path. Drop/release processing cannot
reclaim checked-out values; exclude it with the logical lease even after a
last-handle event. End the Rust lease before finishing the update scope and
flushing the native effect queue at the outer boundary. Keep `R` in Rust
through that flush (and drop it on failure). Do not add notification to every
ordinary update; preserve explicit notification/effects and baseline order.
On unwind run an explicit failure path, consistent with §3.2; source showing
an `end_lease` after a closure call is not evidence it ran after panic.

**Tests:** A→B succeeds; A→B→A read and update fail at the baseline point.
Use a downstream non-`Copy`, non-`Send` `R` and a permitted externally borrowed
`R`; verify no widening to `'static` and no early drop. Log notify, effects,
release and destructor order on success, nested panic, panic during flush and
app shutdown. Probe catching a Rust panic outside the boundary in each baseline;
never return a reusable App that fails its structural recovery contract.

**`as_mut`.** Return real `GpuiBorrow<'a,T>` with the original trait impls
and exclusive App borrow. Start update and take lease in constructor. In
normal Drop, enqueue notify, restore lease, finish update (only then flush).
This is the order in [old Drop][old-guard] and the [new DropGuard][new-guard];
notify must not invoke a callback synchronously into the missing payload.
The guard holds the borrow, not a fat pointer for the native scheduler.
Forgetting it leaves the slot unavailable and may strand the transaction;
never recover on a timer or reuse the payload identity. Handle failure during
guard creation with its initial update scope still armed for cancellation.

**Tests:** compare no-op mutation/Drop notification, notify-before-return and
observer-read-after-return ordering, compile rejection of competing App use,
`mem::forget` with subsequent safe access and shutdown, Drop during panic;
check that no stale guard can finish a different update.

### 4.2 Render and frame slots

[MainPanel][pa-panel] clones an `Entity<V>` into `Div::child` for arbitrary
`V: gpui::Render`. Keep the `Render` trait and its `-> impl IntoElement` return
in Rust. Bind typed render ops when the entity is used as a view, not when
Andlang is built. In `render::<V>`, reuse the entity update/checkout and the
current window reborrow; call `V::render`, then use its actual `IntoElement`
conversion/erasure on Rust's side. Keep `AnyElement` native to Rust as a Rust
API; attach a slot for a custom node or lower a built-in using its native
node builder. Preserve overridden conversion hooks and destruction; a
`Box<dyn Render>` of the original trait is not a solution.

For arbitrary `E`, store an aligned typed tuple of the element and its live
associated state (or typed slots in a chunk arena); cache static op tables.
The engine owns `new → layout → prepaint → paint` plus version-specific
accessibility, phase retries/reuse and abort/end transitions. The Rust store
checks initialized bits and generation; later stages reborrow exactly the
associated state of this instance, not a wire representation. Frame slots
are not public `AnyElement` lifetimes: an owned element may exist before or
outside a frame. Keep the owned Rust object alive as needed, then enroll it
in the frame and retire/invalidate only what belongs to that phase/epoch.
Drop initialized fields in their correct order, including abandoned frames;
never use arena reset to skip Rust destructors. Retire the token before
calling destructor code that can reenter.

[EditorElement][editor] associates `EditorRequestLayoutState`/`EditorLayout`.
In layout it calls `with_rem_size`, updates the editor and calls the *same*
window's `request_layout`; elsewhere it reads editor state and paints quads.
[SelectableText][selection] uses its own layout state, `Hitbox`, and calls
child text layout. Have the traversal issue a ticket, lend the existing
Rust Window and App once, and accept nested layout work and entity updates
with the current ID, rem size, clipping, hitbox and phase stack. Restore that
stack on normal exit and failure; no aliasing recreated by reentrant raw
pointer casts. Preserve draw, hit/focus and event/action order, not just pixels.

**Tests:** two consumer crates add unrelated view/element types with an
opaque render result and non-`Copy`/over-aligned associated states. Assert
request/prepaint/paint/a11y argument identity, nested layout and size-scope
restoration; abandon or panic at each phase and count exactly initialized
drops. Reject wrong-phase, wrong-type, cross-window and previous-frame
slots. Compare editor input/action/hit and frame traces, including a nested
layout and accessibility case, with unchanged editor and selection code.

### 4.3 Retained Window state

[`with_element_state<S,R>`][old-state] passes `(Option<S>, &mut Window)` to
Rust and expects `(R,S)`. The older implementation removes next-frame state
first, otherwise rendered-frame state; it downcasts to `Option<S>` in a box
that it reuses. [Newer source][new-state] delegates to [take/insert helpers][new-take]
with the same lookup order. The vendor stores `(TextSelectionHandle,
Subscription, Rc<RefCell<Option<LinkPress>>>)`, cloning projections without
cloning the whole state; keep its UI-thread affinity and `RefCell` behavior.
This state is separate from the Rust frame slots for typed layout/prepaint.

Engine owns the per-window global element-path/type-key lookup, frame
access journal, reuse/expiry decision and generation, including frames
that reuse cached work. Rust owns the actual cell and `TypeId` interning.
Take the `S` as a Rust move, give the closure the scoped reborrow, keep `R`
locally and move replacement `S` back on success. For compatibility with
remove-before-call, model checkout of the *value*, not a blanket prohibition
on the key: nested lookup tests the remaining visible next/rendered entries,
including `None` if both absent; outer success replaces the current
next-frame entry and drops any displaced value in Rust. No checked-out
value is accessible through another ticket. Characterize same-key and
optional-state variants on both originals, including reentrant drop and
panic cases; preserve observed behavior, not the misleading `expect` alone.
No resurrection of moved state on failure. End the ticket and apply the
agreed frame-abandonment policy without assuming anything about `S` that
was passed by value to user code.

**Tests:** repeated same-frame state, consecutive and skipped frames,
cache reuse and eviction, ID path collision across windows, same ID with
different `S`, nested same/different keys and closure panic after consuming
`S`. Check retained `Rc::ptr_eq`, real borrow conflicts, subscription drop
once and correct destructor timing of overwritten nested state. Check
wrapped line selection, `TextLayout` index↔position and hitbox/selection quad
order using [vendor text and paint][selection-text]. Do not count
MainPanel's child-entity test as evidence of all retained-state semantics.

### 4.4 List virtualization and retained handlers

[ChatView][pa-render] passes a captured `rows`/`document_orders` processor
into `gpui::list` and registers a weak listener. [`Context::processor`][old-context]
captures a strong `Entity`; `listener` downgrades it and skips the callback
when dead. The [list code][list] lays out requested ranges with leading and
trailing overdraw. Keep Rust closure types and strong/weak ownership in the
Rust capture store. Andlang owns cached measurement, offsets, alignment,
splice/reset, overdraw, visibility, invalidation and scroll notifications.
At a render/measurement request call precisely the required row processor
in baseline observable order; reenter the existing entity/window projections
and convert returned elements locally. No speculative evaluation of every
row; no batching across a callback that changes scroll/measurement state
observably. At paint/dispatch route retained mouse and key handlers through
the same registration protocol. `Fn` here still updates an entity.

**Tests:** log ordered row calls (including overdraw) and scroll positions on
resize, splice, height change and bottom alignment; check the processor retains the view
until released versus surviving listener no-op after last strong drop.
Unsubscribe during dispatch, replace a handler mid-call, drop the last
capture on cancel, reenter an exclusive `FnMut`, invoke a consumed `FnOnce`,
and drop a capture whose destructor calls back. Assert order, exactly-once
destruction and zero stale invocations; compare scroll/selection and key events.

### 4.5 UTF-16 input and mutation of out parameters

[ChatView's canvas][pa-render] calls `Window::handle_input` during paint with
`ElementInputHandler` and a focus handle; the [window method][old-handle-input]
registers if focused. [`input.rs`][old-input] routes calls through entity
update to the [IME impl][pa-ime]. In `text_for_range` the caller supplies a
real initialized `&mut Option<Range<usize>>`, not a nullable out pointer;
ChatView leaves it untouched. `selected_text_range` maps byte cursor to a
UTF-16 collapsed range and `reversed: false`; other implementors can return
reversed/noncollapsed selections. Mark/unmark and replacement use the actual
Rust view and Context. Do not replace application-specific index/clamping,
marked-range or focus logic with generic bridge normalization.

Drive focus and OS IME routing in Andlang. Carry tagged optional range and
selection records with explicit UTF-16 units and checked index widths. At
an actual Rust API use the original out reference; when projecting a native
request materialize initialized Rust scratch from the input option, pass a
reborrow and return the updated value separately from `Option<String>` and
its wire initialization mask. Equality/`None` is not a generic indication of
no write; if needed, preserve the input/final output semantics independently.
Never conflate 'return no text' with abandoning the adjusted range update.
Keep text ownership in Rust or copy a byte span in one batch. If a Rust panic
leaves observable out-parameter changes, preserve them where the original
API exposes them and the exit contract permits. Do not carry references
past callback return; use fresh focus/session tokens across native events.

**Tests:** non-BMP/surrogate boundaries, combining text, composition replace
and cancel, reversed selection, focus loss in flight, odd ranges as allowed
by the pinned APIs; seeded `Some`/`None` out value preserved by ChatView,
a custom handler that changes it while returning `None`, and one that sets
it back to `None`. Test overflow and wrong session at the wire, and platform
IME geometry/hit round trips. Compare native event/order, not only strings.

### 4.6 Public Scene data, graphics and platform

The newer [`Scene`][scene] has public primitive `Vec`s; `batches` borrows
iterators over real storage. [macOS `draw`][mac-draw] passes `&Scene` to
native-view code and the renderer; [native-view layout][native-views] actually
iterates `scene.native_views`. Preserve this seam for live Rust clients and
split platform facades. Stage/commit a batch of native primitives and order
into real Rust vectors; once materialized, their contents are authoritative
for Rust `draw`, `batches` and any later native operation that observes these
fields. Use compatible borrowed spans where certified; otherwise pack or
bulk-copy into reusable regions. For a public Scene passed back in, read
relevant contents under a fresh loan before native use; there is no reliable
hidden dirty flag for public writes. Keep private indexes consistent at the
same operations as upstream, not at every arbitrary vector mutation. Return
Rust iterators borrowing real Scene storage; no references to a transient
conversion. Where nobody can observe Rust Scene, use native buffers and
commands directly for GPU upload. Do not replicate opposing copies of the
scene indefinitely. Own atlas, batching, layer/draw ordering and command
construction in Andlang; adapt platform calls at the entry or in bulk.

**Tests:** Rust modifies public vectors, then calls the same public batch or
backend paths; compare observed contents/order and valid usage preconditions.
Hold a batch iterator and reject conflicting mutation at compile time; verify
render abort, mask/layer ordering, native view placement, device loss and
GPU resource retirement through completion. Count materializations/copies,
peak memory and image differences on real split backends.

### 4.7 Rust futures, scheduler and test surface

[Autoscroll][scroll] uses `cx.spawn` with an `async move` closure, waits on a
background timer, weak-updates the view and clears the stored task on stop.
[main_gpui.rs][pa-main] also spawns app/Tokio work. [Old GPUI][old-exec] defines
`Task<T>(scheduler::Task<T>)` with `from_scheduler`, readiness, detach and
fallible mapping; [new GPUI][new-exec] reexports the scheduler's type and has
local/foreground handles including distinct Send access. Keep those Rust
identities and APIs, not a parallel Andlang task exposed in Rust. The newer
[scheduler trait][scheduler] takes typed local/background `Runnable`s; wire
scheduler and platform-dispatcher hooks into native timer/runnable policy.
For each revision enumerate hooks for clocks, priorities, recording, test
scheduling and platform wake. Move needed private queue policy behind these
hooks in the defining packages if it isn't already injectable. Do not claim
changing the GPUI wrapper alone removes scheduler/async-task compilation.

In the Rust task substrate keep `Pin` storage, poll methods, result ownership
and waker clone/wake/drop. Carry only runnable ID/metadata to Andlang. Use a
thread-safe wake mailbox with generation and lifetime protection even when a
future is local. Wake during poll schedules a later poll, not simultaneous
poll; coalesce only as allowed and never lose the wake between dequeue and
Pending. Native owns deadlines, task order and affinity; Rust owns poll,
cancellation/drop handshake and owner-thread destruction of non-`Send`
values. Dropping a task requests cancellation; completion, terminal
cancellation and actual future destruction are distinct. Detach preserves
execution, not join-result ownership. Bind scope lifetime to quiescence and
actual drop of borrowed futures; preserve the blocking/awaiting guarantees
of the pinned scoped executor. Do not rely on an independently forgettable
safe guard as the sole guarantee; the owning driver/future must join on all
releasing paths or keep borrowed storage inaccessible/evidence of no escape.
Never hold a synchronous App/Window reborrow over await; retain an allowed
async context and reacquire each time. Poll panic containment is at the Rust
runnable edge with the pinned task panic semantics, not returning a fake `T`.

**Tests:** self-referential `!Unpin` probe, local `Rc` future and `Send`
background task, Pending+wake races (incl. cross-thread Waker and late wake
after recycle), cancel during poll and timer cancel, detach and result/drop
once, scope cancellation/unwind with borrowed inputs (plus leak/forget
adversary), shutdown drain, wrong-affinity rejection and deterministic
clock/priority tests. Compare autoscroll's repeat/retarget/stop and view-death
behavior against the pinned app and executor.

**Macros.** Keep the upstream-style host proc-macro crates, declarative
macros, action/derive registrations and exact hidden entry points.
[`gpui.rs`][old-gpui] and [new gpui.rs][new-gpui] expose a hidden `private`
module and macro reexports; not all helper types are in the public docs.
The [old][old-test-macro] and [new][new-test-macro] async expansions call the
Rust test context/foreground `block_test` inside `run_test`, then perform
version-specific teardown; retain seeds/retries, virtual dispatcher,
parking/quit and leak checks that the expansion uses. Give the test engine
the deterministic native policy, not a skip/dummy clock. Register actions
and adapter/drop roots explicitly for dead-strip tests.

**Tests:** compile unchanged derives and macros across cfgs in other crates,
positive registration and wrong-identity/hidden-path negatives; exercise
panic attribution, seeded clock, teardown and leaks. Run the unchanged
[MainPanel test file][pa-frame]: its first async test opens a window with
chrome already set and asserts the composer-focus path actually ran; the
next test explicitly draws after a gesture. Run both; compile-only or a
vacuous no-frame test does not pass. Run upstream GPUI, platform and editor
suites where applicable, without changing native test behavior.

**Auto traits, variance and identity.** Both entity maps use
`PhantomData<fn(T) -> T>`; the marker is invariant in `T` and does not
itself impose `T: Send + Sync`. Preserve the actual fields/marker, handle
and weak downcast identity, guard and Context lifetimes, `Unpin`, unwind
traits, `Send` and `Sync` separately and cfg-dependent bounds. Keep simple
identity wrappers distinct from payload authority. Do not add `Rc` to a
transferable identity or use blanket unsafe `Send + Sync` for its payload.
New unreviewed opaque types are local by default; thread-safe IDs only give
permission to atomically retain/release/enqueue. Certify sharing, transfer,
execution and destructor affinity independently for each family.

**Tests:** compare compile-pass/fail traits with upstream including
`Entity<Rc<_>>`, weak/entity handle transfers versus App/Window/Context and
UI-only executors, covariant/invariant substitutions (including subtyping
of function pointer types within `'static`), pin and unwind bounds and
mutability of field-based APIs. Run wrong-thread and stale ID negatives at
the wire. Assert coherent derives/impls and exact types through reexports,
not merely similar shape. Do not freeze layouts of private Rust fields
except where the public API actually requires a representation guarantee.

## 5. Ownership and assurance prerequisites

### Before the v0.2 model and checker freeze

1. **Origins as relations on places ([#8][i8]).** Model returned scoped values with a
   relation from a result projection (at least root) to a set of formal
   parameter places, substitution of actual paths on return, and the corresponding
   liveness/exclusivity. Include conservative index overlap, disjoint field
   reborrows and invalidation by move, overwrite and drop. Preserve the existing
   default (`self`, else all borrowed inputs); represent named subsets such as
   `lookup(table, key)` borrowing `table` only. Reserve path identities without
   requiring independently varying field lifetimes in v0.2. Rust Entity reads
   project from App; they do not require a new storable Andlang reference.
2. **Separate transfer, projection and loan.** Owning tokens can move/drop;
   borrowed capabilities (including a synchronous callback and captures) cannot
   enter an ordinary owner, escape a scope, or be used after the owning path has
   moved. Keep D012 scoped propagation and scoped derived returns. A foreign
   summary cannot mint a loan or extend the declared origin. A primitive or
   opaque call with unknown effects is not a source of safety facts. Reserved
   receiver loans, if proved, activate after permitted argument evaluation;
   neither callback nor suspension may bypass activation/conflict rules.
3. **Specify disjoint reentry and cleanup boundaries.** Specify the abstract
   call/return rule for scoped callbacks under explicit allowed read/write/move
   footprints: the parent retains outstanding exclusions; it grants a child
   scoped reborrow and invalidates it on return. Removal of a physical pointer
   never relinquishes a logical lease. Record the interface protocol for later
   `live → checked out/pending → committed | cancelled | quarantined` steps,
   including revocation and a skipped finalizer. A skipped finalizer can lose
   availability, not widen permission. Later proof must cover open-world calls
   and concrete shims; no FFI/pointer semantics sneaked into the core theorem.
4. **Use one elaborated cleanup CFG and explicit outcomes.** Include move/init
   and drop/defer effects in the same dataflow (D024 discard at statement end).
   Separate normal/domain return, modeled abort and the future exceptional edge.
   No ordinary postcondition or cleanup after abort. Model closure captures by
   borrow for the core; state explicitly that an owned retained *foreign* capture
   has no retained Andlang loans, and that retention of Andlang environments
   awaits [#9][i9]. No implementation of retention, unwind, threads, pinned futures,
   or storable borrows in v0.2. The receiver-only two-phase rule remains conditional
   on proof; choose strict otherwise. Explicit named-origin syntax follows proof.

Require independent Rocq replay **before** implementing the exclusivity checker;
keep the core interpreter/differentials, #15/#16 rejections and compiler lexer
AoRTE pilot in the [v0.2 plan][v02]. Add model examples for a disjoint child,
conflicting reentry, owner move/drop invalidation, rejected retained loan, and
successful second origin-independent caller use. These can be core examples
with a scoped closure/modeled call; no Rust proof dependency. Do not weaken
other v0.2 gates or reinterpret `check` as a proof of compiler correspondence.

**D023 mapping.** Describe a wire operation as a state transition with
`requires` (provider, affiliation, phase, input validity and initialized
places), `reads/modifies` and callback permissions, per-status init/transfer
and `ensures`, plus a separate supported exceptional postcondition and frame.
No postcondition on abort. Destruction/cancel is a callable transition with
its own obligations. For example `resume_update` consumes a matching live
ticket, requires Rust's lease disposition to be accounted for, permits only
pending effects for this App and the admitted child footprints, and does not
expose the typed result until the valid exit. `Entity::read` permits access
journal writes, does not grant payload mutation through the engine, and frames
Rust storage validity under the App loan even if the handle count drops to zero.
No theorem that user interior mutation cannot change contents of its own `T`.

Validate table substitutability: a supplied operation accepts the required
precondition and refines allowed behavior on normal and exceptional exits,
including retention, reentry and affinity. The checked wrappers implement
admission/ownership checks that are local; foreign semantic obligations are
explicit assumptions tied to selected source, lock, generated wrapper and
artifact digests and evidence. Safe use can be admitted by reviewed policy;
that is not Rocq evidence. Proof records distinguish checked, discharged,
assumed, tested, unknown and out of profile. An ABI-identical body edit can
reuse caller checks/objects; delivery and composed assurance must rebind to
and validate the new artifact. No implicit solver/replay on build.

Stay within [D023][formal]: independent replay, explicit coverage manifest,
initial safe sequential abort-only closed core/profile, source-to-exact
pre-opt LLVM IR proposal, named LLVM/OS/ABI/runtime delivery premises, no
machine-code claim. Give every shipped feature semantics; no assurance
claim over arbitrary Rust, concurrency, FFI, unwind or unsafe code. Specify
atomic ordering/linearization and cross-thread proof rules before claiming
concurrency coverage. Neither this file nor a GPUI result approves D023 or
changes D019; the assurance decision and target set remain Andrew's.

### Before the v0.3 build interface freezes

| Seam | Must be specified and exercised in v0.3; C-backed fixture sufficient |
| --- | --- |
| `.andi` IDs and projections | Compiler-versioned foreign records in explicit import map, by operation family/slot. Semantic: modes, place origins, escape/retention, frames/reentry, affinity/safety. Wire: target layout, symbol or table/slot, status/init and ownership/drop IDs, runtime and panic variant. Contract/proof: symbolic pre/post/exception/frame plus separate assumption evidence and selected-artifact binding. Separate exposed body and private body/delivery digests. |
| Portable contracts | Versioned bridge descriptor and target artifact manifest **outside** `.andi`; canonical wire/schema fingerprints, accepted provider requirements, capability/feature variants and generator inputs. Do not expose compiler internals as distribution format. |
| Compiler actions and roots | Accept explicit typed inputs and library/export, registration, callback, init/shutdown and drop roots, including transitive template/instance references and externally invoked keepalive roots. Emit checked export summary, consumed projections and object/export/import/init facts; linker and driver retain named anchors through dead stripping. Unresolved host imports are declared typed dependencies, not ambient symbol searches. |
| Library entry | No synthesized `main`, process argv/signal/global startup/exit bookkeeping. Explicit per-provider init/shutdown and matching final destruction, hide/namespace runtime state, validate synchronization and error profile; library code may intentionally abort only under the declared D010 policy, not on its ordinary lifecycle. No implicit assumption that an executable C runtime can already serve the host. |
| Plan graph | Typed interface, compile-time, runtime table/provider, static link, compatible shared-link/launch and host-tool edges; record roles, cfg, unresolved operations, ordered native link metadata. Distinguish build-cycle edges from runtime capability injection. Separate link from selected launch and evidence publication. |

The checker remains independent of Cargo. [`borrow_views.and`][borrow-code]
notes whole-local tracking today; [`ffi_safe`][ffi-code] is a representability
filter, not retention or lifetime proof. [`emit_unit.and`][emit-code] calls
runtime/argv init and an exit helper in synthesized `main`, and the [C panic
path][panic-code] exits. Demonstrate actual library entry and test that
compilation/lowering retains exported drops/imports even with no executable
entry and no ordinary language call graph reaching them. Changed proof facts,
changed ABI, private body and dead-stripped table tests must hit different
edges. Do not require final GPUI wire tables, Cargo mode UX or cross-platform
async implementation to stabilize the schema.

**Staging.** Start the two-way smoke and second-module spike independently of
v0.2. v0.3 delivers D022 interfaces, native object/library actions and CAS;
settle #10 cleanup/status/platform ABI before v0.4 (then validate LLVM EH on
real supported hosts as enabled). Build narrow C interop on the v0.5 substrate;
stage #9 owned callbacks, runnable/affinity protocol, richer generator and
Cargo distribution toward the Rust ecosystem work in v0.8. Order retained
features by demonstrated obligations, not a promise that every GPUI feature
ships then. GPUI, real-disunity and other [#12][i12] ports are adoption projects.

## 6. Cargo integration and actual invalidation

Use Cargo's [script][scripts], [feature][features], [linkage][linkage] and
[package][package] contracts; no Cargo fork, new registry or private
fingerprint parser. Separate source resolution and tool installation from
build: lock Cargo provenance and actual selected feature/role variants, and
native source/bridge/toolchain identity independently. Cargo owns Rust
resolution, features, host scripts/macros, metadata and Rust builds. Use its
actual resolver mode for each root; host and test roles may differ. The
Andlang driver owns native graph, projected interfaces, objects, CAS and
launch/link policy. `cargo metadata --filter-platform` helps resolve packages,
not the exact compile units; capture selected targets, effective feature sets,
compiler/host/target commands, build-script link metadata and actual artifacts.
D009 permits intra-package modules to cycle and rejects active cross-package
build cycles, with a typed edge trace. Runtime functions supplied by a Rust
parent need the declared interface, not an object/build edge back to the parent.

### A. Ordinary Cargo source build (mandatory)

Ship deterministic Rust facade and `build.rs`, native source assets/inputs,
lock/descriptors and the checksum-pinned Andlang toolchain manifest. Install
that driver explicitly before building (immutable installed per-host pin with
clear errors, no script network/install). `HOST` driver builds for `TARGET`
with selected profile, cfg+features, SDK/sysroot, CRT and panic/runtime
variant. Cargo features map to explicit additive capabilities or reject
invalid combinations; a lockfile alone is not the actual feature selection.
No nested Cargo inside `build.rs`. Rust services are normal Cargo dependencies
of the facade/host; use a typed registration/import table, not linker discovery
of private Rust symbols. Pass reverse operations to the provider explicitly.

Example script contract (schematic):

```text
rerun-if-changed = native/                  # directory inventory + edits
rerun-if-changed = bridge.toml, andlang-toolchain.lock, generated-wire inputs
rerun-if-env-changed = ANDLANG_TOOL_HOME, ANDLANG_CAS, declared SDK/policy inputs
andlang bridge cargo-native --locked --offline --target TARGET --out OUT_DIR ...
=> actual target archive and ordered system link requirements
cargo::rustc-link-search=native=OUT_DIR
cargo::rustc-link-lib=static=andlang_gpui_provider_v1
```

Emit one directive per path/env; track declared source-set additions/removals,
external inputs, selected toolchain manifest and link/shader dependencies.
Declare selector env and immutable tool paths explicitly; no ambient search
that could change the effective SDK invisibly. Watch directory roots and known
files, not just old file names and not driver-generated outputs. Cargo uses
mtime freshness for these script edges; hashed driver inputs on invocation
are not a cure for missed Cargo invalidation (probe delete/add, tooling change
and mtime policy). No generation into dependency sources. Stage only requested
outputs in `OUT_DIR` from a bounded per-user store, with deliberate opt-in
provisioning/explicit cache path in constrained CI/sandbox; if writable shared
storage isn't available diagnose/use bounded isolated mode and report loss of
sharing. Use `links` to prevent duplicate canonical native providers where
applicable; this doesn't unify different Rust package IDs. Hide private runtime
and bundle symbols. Validate pins and emitted ABI before a usable build.

Archive changes may cause Cargo to rerun scripts, compile the adapter and
compile downstream Rust, e.g. via bundled objects in an rlib. Run an
instrumented ordinary Cargo experiment; **zero rustc work under bare `cargo
build` after a local native edit is not demonstrated, and not guaranteed by
stock build-script tracking**. Removing source watches without a driver that
can select new code is a stale build, not a fix. If Andrew requires no such
compiles in bare Cargo, the proposed bridge does not yet meet that requirement;
use B for the credible fast loop while evaluating a sound Cargo mechanism.

Ship ordinary source crates on path/git first; validate `cargo package --list`
and offline extracted clean build/test/doc after provisioning, then dry-run
and review [registry policy][registry], compressed size ([publishing][publishing]),
licenses, assets and dependencies before claiming crates.io release. Don't use
registry builds to fetch extra undeclared sources or SDKs. Published source
crates cannot pass their local path graph/lock to a downstream Cargo resolver.
Profile or target-specific prebuilt providers are separately released signed
artifacts, verified and provisioned explicitly; different benchmark row, not
the source build. A docs-only metadata configuration is not a runtime stub.

### B. Driver-managed development build (recommended edit loop)

Use the same Rust API in an interface-only build mode with a small loader.
Separate body inputs from Cargo's inputs; adapter and `build.rs` watch only
interface/generator and adapter config in this mode. Never embed a concrete
provider path, body or revision digest in Rust source, its rlib or link
inputs. Compile PIC engine CGUs once for their actual configuration and link
a small-grain native provider group as a shared library (not one DLL per type).
Pin major, protocol, expected ABI and runtime at the stable entry table, and
supply Rust imports through explicit instance registration. Do not rely on
Rust symbols exported from the main program. This is a C-ABI load seam; D013
same-compiler private edges can still use native link stubs independently.

For each requested build/test/run, take an input snapshot, generate only
changed interface bytes, compile native misses and validate the Rust artifacts
against actual freshness evidence. Let Cargo decide Rust freshness when not
provably reusable (scripts/tools may have real work); in the measured fast
case reuse existing binaries when only the separately tracked native inputs
changed. Publish atomically a per-worktree launch manifest after complete
success: expected Rust build and interface IDs, exact immutable provider and
dependency artifact digests/paths, host policy and input generation. Invalidate
readiness on changed inputs, compare against requested snapshot before launch,
and fail closed if stale, wrong or absent. A failed build does not launch last
good by default. Provide new native manifests to test binaries and child tools
as well as the main process; dedup native bytes while two worktrees can select
different bodies. Verify the artifact and export/protocol descriptor before issuing callable
capabilities, not just filename. Authenticate provenance before executing
loader initializers; ABI checks are not a sandbox. Leases protect inputs and images against eviction during runs.

Use controlled absolute load/dependency paths and unique immutable Windows
DLL filenames, macOS allowed loader/install names/signing, ELF controlled
runpath/dependency identities; validate packaging and system policy on real
machines. Coverage must include test execution and spawn, not just link. Select
once at launch and pin until process exit; no unloading/live replacement while
Rust refs, callback entries, Wakers or GPU state can exist. A Qt-style plugin
search path or unconditional global env override is not this contract. This
mode requires an outer driver command (a Cargo subcommand may dispatch to it),
not consumer source edits. Record *all* actual rustc invocations, distinguishing
Cargo's tool/version probes from compile actions. Zero Rust compiles and no
Rust relink in the body-only fast path are acceptance observations, not data.

### C. Static relink and Andlang-root products

Shipping defaults to static native bodies where appropriate. Body changes
must enter affected final image links; native unchanged objects and interface
readers stay reusable. Use A for a correct Rust-root rebuild, including Cargo's
real costs. In a managed static experiment only, hold provider objects outside
Rust rlibs as explicit final inputs, capture verified ordered link commands,
response files/objects/SDKs/scripts/generated assets plus post-link steps;
repeat link and packaging/signing only against an exact reusable Rust snapshot.
Charge retained inputs to disk budget. If incomplete or unusable on a target,
do the correct rebuild and report missed incrementality. DSO targets and
static-only targets (e.g. relevant web variants) need separate ABI/deployment
validation; do not extrapolate DLL results. No default cross-language LTO.

For Andlang roots the driver generates a normal locked Cargo aggregate
`staticlib` for live Rust imports, collecting archive identity from build
messages and actual ordered native deps (e.g. `--print=native-static-libs`),
checking CRT/PIC/panic/runtime/export anchors, and linking one aggregate per
compatible final image/domain. Do not independently bundle multiple Rust
runtimes or invoke Cargo again inside an adapter build script. Interface-only
native checks can precede aggregate availability; final validate/link cannot.
An acyclic aggregate can depend on a Rust crate that consumes a declared leaf
Andlang archive. Remove the last Rust dependency and the Cargo action, Rust
runtime, loader/glue for that seam, and `target/` disappear from the plan.

| Change | Native work | Rust/image/assurance work |
| --- | --- | --- |
| Private ordinary Andlang body | Recheck dirty body, emit its affected CGU(s) and rebuild changed provider/archive; no facade regeneration or engine caller check for unchanged facts. | A/C fresh native link, possibly Cargo compiles in A/C; B reuse sound Rust products and select new body without relink; rebind assurance. |
| Rust caller edit or new downstream view | Zero native object/provider changes unless effective inputs (features/contract/etc.) change. | Real Cargo checks/monos/runtime/test/image work as needed; same provider can be selected for new executable. |
| Public signature, origin/effect, representation, exposed code or cfg | Invalidate actual projection readers, including negative resolution reads; regenerate variant only if necessary. | Recheck real Rust consumers of changed surface, reject wrong provider. Changed ABI requires corresponding load/link. |
| Evidence only | Separate verification cache reads/checks. | No caller code changes unless a consumed codegen fact (or policy/instrumentation) changes. |
| Second module moves | Delete now-native crossing and compile new native dependency direct. | Delete dead trampolines/table entries/edges and confirm with artifacts, not just unreachable source. |

## 7. Artifact economics and dependency closure

Use D022 action manifests over a bounded immutable CAS **outside `target/`**.
Key native CGUs on effective source, consumed semantic/ABI/code facts, outputs'
observable logical paths, compiler/backend/runtime, target/profile/SDKs/flags.
No blanket worktree, consumer type list or lockfile-path salt. Key generated
source on reviewed surface/contract/templates/generator and cfg; key archives
and static links on ordered actual inputs; key provider selection/manifest on
artifact and compatible interface. Proof search and selected-artifact evidence
have separate keys/budgets. Include debug/paths when actually observable. One
producer per matching key, atomic manifest publication after hashing snapshot,
leases and bounded eviction/backpressure for active/staging bytes. No chmod,
strip or sign of shared inodes. Worktree-local small views; dedup immutable
objects and plug-in images across 20 concurrent worktrees, not mutable Cargo
fingerprints, incremental state or undeclared script outputs. `cargo clean`
can delete its materialization, not the Andlang store. Audit direct links,
copy-on-write views and where Cargo copies bytes into native archives/rlibs.

Keep real Rust target pools isolated and measured; share Rust immutable results
only where all effective inputs (including rustc, roles, scripts/env and paths)
match. Measure compiler caching if useful, don't make it required to reach
correctness. Set native and managed Rust quotas, separate SDK/toolchain installs
and link scratch; bound aggregate worker CPU/RAM across worktrees. Report
pressure/evictions and actual filesystem allocation rather than shifting
intermediates out of one directory and claiming bytes saved. Stock independent
Cargo trees have no demonstrated sharing guarantee for Rust leftovers.

### GPUI 0.2.2 dependency ledger

Use [old GPUI manifest][old-manifest], [personal-agent lock][pa-lock], [new
manifest][new-manifest], [Zed lock][zed-lock] and [split platform manifest][platform]
as initial evidence. A lock reverse edge is **not** a compiled unit or a proof of
privacy under every feature. Example: the old lock's `metal` is also reached
by `media` and `core-video`; moving the renderer does not automatically remove
those edges. Classify by target/feature, normal vs build/proc-macro vs dev/test,
public type surface and reachability from non-GPUI roles. This is a source
review, not a resolved build profile or a removal claim.

| Family | Evidence and recommendation |
| --- | --- |
| Taffy / slotmap | Old `taffy = "=0.9.0"`, Taffy reverse edge only GPUI in both inspected locks. Strong candidate: move layout behind existing `Style`/`LayoutId` and test baseline flex/grid/block as applicable. Entity/layout indexes can be native; don't remove Rust identity/storage or count `slotmap` removed until public keys and other consumers are accounted for. |
| Lyon / Pathfinder | Old `lyon` normal and `extra` dev edges; candidate port tessellation and geometry, retaining any exposed conversion signatures and tests. New core `lyon_path` is not the same closure (Zed lock also has `lyon_extra`). Older Pathfinder is also reached through `zed-font-kit`; newer `gpui_apple` uses that stack under `font-kit`. Decide removability per actual projection. |
| cosmic-text / swash / font-kit | Older Unix/Linux features and macOS font-kit variant as in manifest; in old lock cosmic-text and swash are reachable via GPUI, font-kit via GPUI. Candidate replace private work with native shaping, font resolution and raster/cache paths, validated for fallback, glyph metrics and Unicode hit behavior. New [gpui_wgpu][wgpu] and [gpui_apple][apple] keep separate edges while stock; charge them until replaced. |
| Blade / Metal and graphics | Old Blade for X11/Wayland or optional macOS Blade; old default macOS dependency `metal`, not proved removable (other reverse paths above). Move GPU command/atlas/resource orchestration to Andlang and call native APIs; preserve shader/profile outputs and any required Rust binding surface. Account modern split wgpu/D3D11/etc. separately, including host shader generators and build scripts. |
| resvg / usvg | Old lock GPUI→`resvg` and GPUI/`resvg`→`usvg`: target GPUI-private SVG rendering/parsing and transitive fonts; qualify external APIs and exact parity first. Zed [project][project] and [mermaid_render][mermaid] also declare `usvg`: cannot claim their remaining units as saved. |
| scheduler / async-task | Old wrapper and new reexports force real task substrate. Move policy first, preserve Rust type identity and scoped mechanics. Old scheduler is reached by GPUI in lock but new split platforms also use it; `async-task` has independent async substrate edges in old lock, and Zed [repl][repl] declares it. Charge retained versions/features; don't assume removal from app. |
| Platform and shared APIs | Audit each actual backend, target binding and host generator. In older GPUI, X11/Wayland/portals, Cocoa/CoreText/Metal, Windows manifests/SDK and optional screen capture are distinct inputs. New platform roots include [gpui_linux][linux], [gpui_windows][windows] and `gpui_macos`; no automatic savings for split crates. Keep public raw handles/types as needed; port private event glue and replace costly bindings only with tested native equivalents. |

[Personal-agent][pa-root] independently declares image, futures, serde,
raw-window-handle and other services; its [vendor crate][pa-vendor] declares
unicode-segmentation. [Zed editor][editor-manifest] independently declares
futures, smallvec, serde and related crates. Never attribute all of a shared
unit to GPUI or claim removal because a GPUI edge went away.

Procedure: for each baseline and proposed graph, capture manifests/lock, Cargo
feature-inverse tree and selected targets; then trace actual rustc/host/natively
built units. Mark (a) only reached through framework public projection,
(b) only through framework private implementation, (c) separately reachable,
(d) uncertain or external platform prerequisite. Compare exact unit keys
(source/version/features/role/toolchain), broadening shared variants only as
actually resolved. Correlate with stage wall/CPU, linked bytes and timing
critical path; remove high-cost private work first subject to parity and
license tests. Publish per-target retained reasons, changed dependencies and
before/after physical totals. Include public projections and test crates; no
credit for relocating old Rust engine logic or replacing it with an uncounted
native build requirement.

## 8. Measurement and project acceptance

Use the [D022][build] / [#2][i2] / [#3][i3] / [#4][i4] / [#13][i13]
harness with three explicitly separate treatments: original GPUI **from
source**, replacement **from source** including generation/facade/changed
closure and native link, and verified prebuilt provider consumption. Measure
GPUI root and its dependency closure, split platforms, and unchanged whole
personal-agent and Zed separately. Include actual outputs, licensing and
parity. No benchmark excludes a required retained crate, moves its work into
setup, turns off a used feature or compares prebuilt to cold Rust.

- Fix revision, target, feature/role matrix, runner, SDK/tool versions,
  features, debug/optimization/panic/LTO, jobs/RAM and filesystem/cache
  policies. Run paired repeats; report median, dispersion and tails with
  sample counts. Distinguish installed inputs, source fetch, empty artifact
  cache, warm caches and OS page cache. Measure to usable output/launch.
- Run cold, identical warm/no-op, native private body and corresponding
  original Rust GPUI body edit, Rust caller/new-view edit, ABI/feature change,
  tests and clean CI. Break out A/B/C modes and baseline comparisons; report
  managed native-loop gain separately from normal Cargo. Include both roots,
  plus independent consumers with 1/10/100/500 view types. Compare engine
  CGU count/hashes and per-type Rust compile/code/debug/table deltas.
- Trace resolution, generation, checks, Rust host/target comps and macros,
  Andlang emit/instances, shaders, archives, link/load/sign, tests, cache
  transfer, critical paths, CPU, peak aggregate RAM and invalidation reasons.
  Report all rustc invocations including probes, which ones compiled, and
  whether the unchanged binary actually launches the changed provider.
- Test 20 concurrent divergent worktrees with identical dependencies,
  overlapping and distinct edits, producer races, crash/restart, GC pressure,
  cold and warm state and `cargo clean`. Count unique physical blocks once
  (hardlinks by inode; CoW via volume/extent deltas), peak and settled and
  pinned/evicted-but-live bytes. Include all intermediates, CAS, target/, stage
  scratch, symbol outputs, copied `OUT_DIR`/rlibs and any replay cache. Report
  final binaries, installed tools/SDKs and total allocated storage separately.
- Reproduce [personal-agent CI][pa-ci]: Linux no debug/incremental, check,
  clippy, clean then separate lib/integration test commands at one job;
  Windows release bin check and its own test job. 45/60-minute limits are
  configuration, not timings. Measure with cache transfer and clean phases;
  optimized workflow separately. Use real supported backends plus headless,
  not only one target/no-op tests. Check upstream, Zed, vendor and personal-agent
  source/test trees unchanged by hashes outside dependency config.
- Compare frame CPU/GPU time and input latency p50/p99, retained and peak
  memory, allocations, boundary calls/copied bytes, glyph and image parity,
  hit/focus/a11y traces, cancellation and platform behavior. Set numerical and
  image tolerances with upstream test evidence, before reading results.

**Proposed GPUI project targets, not measured:** ≥3× cold source build,
≥5× corresponding private-edit incremental, ≤10% intermediate physical
bytes, ≥2× GPUI CI and ≤5% frame-cost regression (matched workload,
including tails), with unchanged applicable upstream and consumer tests.
Report native-only and all-in project numbers; targets are judged all-in at
the GPUI project scope, not on a native-object subset. Report whole-app
numbers separately without claiming whole-Zed Go-class builds. 5–10× builds
are aspirational. These do not change any language build/release gates.

**Feasibility calculation, not an estimate of GPUI timings.** On a fixed
serial path, let `f` be retained old time / baseline time, `s` improvement of
the rest, and `h` added bridge/loader/link overhead as a baseline fraction.
Speedup is `1/(f + (1-f)/s + h)`. The ideal ceilings require `f+h ≤ 1/3`
for 3× cold, `≤ 1/5` for 5× edit and `≤ 1/2` for 2× CI; finite improvement
needs headroom. E.g. a hypothetical `f = 0.8` caps gain at 1.25× even with no
bridge cost. Parallel paths can move: measure the actual DAG and replay with
old native work elided to estimate the floor; never add parallel medians.
If unchanged intermediate bytes alone exceed 10%, shrinking native objects
cannot hit the storage goal. If stock Cargo Rust recompilation/relink or
unchanged CI tests alone dominate, removing native emit time cannot reach
that speed target in that mode. Publish the miss and which dependencies,
launch path or measurement floor would need to change. Remedies must keep
parity: reduce copies, private deps, link or stale rework, not drop tests or
change the denominator.

## 9. Falsification: move the second module

Start on macOS arm64 with actual C-backed Andlang library objects and the
prior two-way control (not port acceptance): a normal Rust Cargo consumer
imports generated `Label::new(&str) -> Result<Label,LabelError>`,
`as_str(&self) -> &str` and scoped `visit`; an Andlang program imports a
locked Rust `semver::Version::parse` projection `major(str) -> Result[u64,ParseError]`.
Label return view is borrowed from the boxed Andlang owner's unchanged UTF-8
storage; visit lends the view synchronously to an HRTB Rust closure; Drop
frees in Andlang. The Rust semver aggregate writes `u64` only on success;
invalid parse and injected contained unwind use distinct statuses. Test move,
drop-once, borrow-after-drop rejection, nonescape, panic strategy, offline
extracted packaging and pure Rust-free native builds.

Then use one mixed workspace with public GPUI-shaped `Entity`/`Render` APIs,
a native-private `frame_plan` and adjacent Rust `row_policy` service that
supplies needed virtualization decisions. Add **two independent Rust
consumers** defining new view and associated types after the engine build.
Keep application-owned row rendering Rust throughout this experiment. Use
the protocol cases above: a read surviving last handle, nested update with
Rust `R`, retained callback/state, cancellation and wrong ABI. On the
Andlang-root driver path also exercise a real Rust import and the typed graph
(including a rejected package cycle). Don't substitute mock C in either direction.

1. Ship both modes with `frame_plan` in Andlang and `row_policy` supplied
   as a scoped Rust table. Record actual symbols/edges, called operations,
   deterministic result/draw traces, Rust crate/source/output hashes, native
   CGUs, and load selection. Edit a **private function constant** so the
   row sequence visibly changes without a contract change. Exercise the
   old executable with the new provider selection and separately rebuild
   the static image. Assert visible result, matching load digest, unchanged
   unrelated objects and no Rust compile/relink in B. Also edit the Rust
   caller and assert engine key/object reuse. Run ordinary Cargo in A and
   report what it actually reruns.
2. Migrate `row_policy` to Andlang. `frame_plan → row_policy` becomes direct
   via `.andi`; remove the Rust hook/table slot/relocations, and a crate used
   only by that hook in the fixture. Still retain actual Rust view rendering.
   This one deliberate seam change may invalidate interface users; record
   it separately. On the *next* private edit demand correct new output,
   absence of the deleted crossing, exactly the D022 native work and reused
   Rust artifacts on B. Verify no hidden forwarding into the old Rust body.
3. Perturb ABI, lease generation, feature variant, symbol export/drop roots,
   malformed metadata, provider digest, and a failed compiler run. Refuse
   stale/incorrect launch without reclaiming live objects. Run two worktrees
   selecting different bodies concurrently, then the 20-worktree trial.
   Repeat on Linux and Windows/MSVC before claiming desktop portability;
   a real incompatible policy is a failed case, not an extrapolated pass.

A stale result, engine re-emission per consumer/type, unsafe/reordered loan
or cleanup, unexpected Rust compile/relink in B, or a surviving dead adapter
falsifies the corresponding claim. Use traces to locate and fix it before a
large port. Move coherent native work into personal-agent's real GPUI path
next and use unchanged Zed as the second required endpoint. Do not recast
this fixture as fulfillment of either port objective.

## 10. Andrew's decisions and explicit limits

1. **Approve D025 and the endpoint**: two pinned facades and one native owner
   per operation, no Rust source edits, no retained substitute engine. Reopen
   a family only with a concrete pinned API/behavior counterexample and the
   closest compatible projection; do not pre-authorize dropping features.
2. **Approve A for normal Cargo, B for fast edit, static for shipping.**
   Strict zero rustc compiles with unmodified bare Cargo is not delivered by
   this design; using B is the closest credible alternative, not evidence
   A meets it. Prefer static replay only if exact artifacts and measured
   end-to-end benefits survive platform and footprint validation.
3. **Approve the freeze split in §5** and settle #10 before the v0.4 ABI.
   Keep the [v0.2][v02] proof/interpreter gates and explicit audit of foreign trust. Settle the [D023][formal] profile and
   D019 disposition separately under [#11][i11].
   Start with contained owned/read-only/staged operations; if pinned GPUI
   needs more, require explicit exceptional contracts and parity evidence.
   Unconditional in-process recovery from abort/UB is infeasible; isolate.
4. **Approve the baseline matrix and project targets provisionally**, with
   personal-agent first and Zed required. Reopen only on matched dependency,
   critical-path, storage and frame evidence; publish missed targets as misses.
   Dynamic-only edit speed on static-only targets is infeasible as stated;
   use validated static relink/rebuild and measure separately, not less parity.
5. **Approve source crate first and separate prebuilt provisioning.** A
   Rust-free *Rust consumer*, arbitrary transparent Rust ABI replacement or
   replacing Rust compile-time execution with a runtime DLL is infeasible.
   Keep native typed Rust code where required; pure Andlang and the self-hosted
   compiler stay Rust-free. crates.io release remains conditional on packaged
   sources, dependency/licensing policy and offline extraction tests.

## Sources

[issue]: https://github.com/acoliver/andlang/issues/17
[andrew]: https://github.com/acoliver/andlang/issues/17#issuecomment-7450154225
[build]: build-architecture.md
[formal]: formal-verification.md
[v02]: ../roadmap/v0.2-plan.md
[borrow-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/compiler/src/borrow_views.and#L13-L17
[ffi-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/compiler/src/typeres.and#L88-L116
[emit-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/compiler/src/emit_unit.and#L200-L220
[panic-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/stage0/runtime/andlang_rt.h#L92
[i2]: https://github.com/acoliver/andlang/issues/2
[i3]: https://github.com/acoliver/andlang/issues/3
[i4]: https://github.com/acoliver/andlang/issues/4
[i12]: https://github.com/acoliver/andlang/issues/12
[i13]: https://github.com/acoliver/andlang/issues/13
[scripts]: https://doc.rust-lang.org/cargo/reference/build-scripts.html
[features]: https://doc.rust-lang.org/cargo/reference/features.html
[linkage]: https://doc.rust-lang.org/reference/linkage.html
[package]: https://doc.rust-lang.org/cargo/commands/cargo-package.html
[registry]: https://crates.io/policies
[publishing]: https://doc.rust-lang.org/cargo/reference/publishing.html
[pa-root]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/Cargo.toml#L15-L36
[pa-vendor]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/Cargo.toml
[pa-lock]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/Cargo.lock
[pa-chat]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/chat_view/mod.rs#L299-L327
[pa-render]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/chat_view/render.rs
[pa-ime]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/chat_view/ime.rs
[pa-panel]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/main_panel/render.rs#L185-L195
[pa-frame]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/main_panel/tests/render_preserves_child_state.rs#L138-L204
[pa-main]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/main_gpui.rs
[pa-ci]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/.github/workflows/pr-quality-and-e2e.yml
[selection]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/src/selectable_text.rs#L375-L436
[selection-text]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/src/selectable_text.rs
[scroll]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/src/auto_scroll.rs#L62-L126
[old-manifest]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/Cargo.toml
[old-element]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/element.rs#L51-L134
[old-entities]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/app/entity_map.rs
[old-context]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/app/context.rs
[old-guard]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/app.rs#L2490-L2540
[old-state]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/window.rs#L2861-L2934
[old-input]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/input.rs
[list]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/elements/list.rs
[old-exec]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/executor.rs
[old-gpui]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/gpui.rs
[old-test-macro]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui_macros/src/test.rs
[zed-root]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/Cargo.toml#L378-L391
[zed-lock]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/Cargo.lock
[new-manifest]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/Cargo.toml
[new-element]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/element.rs#L53-L176
[new-entities]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app/entity_map.rs
[new-update]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app.rs#L3605-L3617
[new-result]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app.rs#L3668-L3684
[new-guard]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app.rs#L3922-L3957
[new-state]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/window.rs#L5117-L5188
[new-take]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/window.rs#L8286-L8308
[scene]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/scene.rs
[mac-draw]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_macos/src/window.rs#L2252-L2264
[native-views]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_macos/src/window/native_views.rs#L419
[new-exec]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/executor.rs
[scheduler]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/scheduler/src/scheduler.rs#L94-L131
[new-gpui]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/gpui.rs#L101-L130
[new-test-macro]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_macros/src/test.rs
[editor]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/editor/src/element.rs
[editor-manifest]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/editor/Cargo.toml
[platform]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_platform/Cargo.toml
[wgpu]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_wgpu/Cargo.toml
[apple]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_apple/Cargo.toml
[windows]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_windows/Cargo.toml
[linux]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_linux/Cargo.toml
[project]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/project/Cargo.toml
[mermaid]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/mermaid_render/Cargo.toml
[repl]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/repl/Cargo.toml
[prior]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/docs/design/rust-interop.md
[decisions]: decisions.md
[i8]: https://github.com/acoliver/andlang/issues/8
[i9]: https://github.com/acoliver/andlang/issues/9
[i10]: https://github.com/acoliver/andlang/issues/10
[i11]: https://github.com/acoliver/andlang/issues/11
[old-handle-input]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/window.rs#L3664-L3679
