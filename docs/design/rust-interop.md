# Bidirectional interoperability and source-compatible Rust library replacement

Status: **direction approved** by Andrew as [D025][decisions] on
[2026-12-06][approval], with the clarifications in §8 and §10. It is a
design, not a port plan or an implementation report: nothing of the
generator is built, and command names, file formats and snippets are
proposed. It replaced the [2f67a222 draft][committed].
Amended after [Codex's build measurements][codex-measure]: the retained-dependency
ledger (§2.2), the precise private-edit condition (§6), the first measurements
and added controls (§8), one more step in §9.1 and an at-risk target (§10).

## Executive summary

Make an existing foreign API an input to code generation and allow a provider
to implement a declaration, a module or a package. An Andlang author uses
ordinary imports for Rust dependencies and exports an idiomatic, ordinary
Cargo library. A Rust author can use a new Andlang library or select it behind
an existing Rust API. An all-Andlang build neither installs nor loads a Rust
integration and runs no Cargo or rustc. Rust is not needed to build the
self-hosted compiler.

**The design basis is OpenAI Codex's [03:42Z proposal][codex-design] (Astra
6.2).** It supersedes Codex's [03:02Z comment][codex-cases], whose source
examples are fixtures, not a port sequence. Keep three distinct records:
surface, operation contract, and target ABI. Generate the part of a generic
operation that must remain typed in the caller's language; compile the body
that depends only on declared operations once for its actual inputs. Choose a
wire call only at a live crossing. Define storage projections and adapter
plans as checked data, not as compiler knowledge of particular libraries.

GPUI is the strongest replacement fixture, not the architecture. [Andrew's
02:43Z objective][andrew] stands in full: a **substantive Andlang GPUI** with
**zero downstream Rust source changes** in both pinned personal-agent and Zed,
including tests and macro invocations. Only dependency/package configuration,
lockfiles and consistent overrides change. Preserve API, behavior, relevant
features, tests, native platforms and runtime performance; materially improve
GPUI's own source builds, edits, CI and physical artifact use. Retaining most
of GPUI in Rust behind a facade fails. No app port is a language release gate.

## Decision (D025)

1. **Select implementations per declaration/module/package.** Capture an
   existing API or derive a new export; preserve nominal identities and
   source semantics. Native edges stay native; delete dead internal bridges.
2. **Separate surface, contract and target ABI.** Use checked operation plans,
   declarative projections, and caller-local typed glue with open witnesses
   over independently compiled bodies. No Rust ABI or downstream type census.
3. **Install Rust integration separately.** Use a versioned file/action
   protocol; no Rust syntax in the Andlang parser. Cargo resolves Rust; the
   D022 driver owns native actions, cache, link and selection. Require normal
   Cargo source consumption and a managed edit path with zero rustc for
   ordinary private edits; validate static separately.
4. **Settle foundational seams, not later feature approvals.** Carry place
   origins, scoped reentry and cleanup into the model; reserve interface
   records and provider actions in v0.3. Keep D010 default abort, #10 before
   the v0.4 ABI and D023 assurance explicit. Gate retained and concurrent
   mechanisms on their own semantics and evidence.
5. **Test the mechanism first.** `Sink`/`memchr` and independent Rust clients,
   then remove a live crossing by changing a second provider. Keep full
   adoption and matched performance evidence separate from those tests.

## 1. What changed and why

The [04:04Z summary][summary] describes 2f67a222, which used Andrew's 02:43Z
requirements and Codex's 03:02Z comment; it missed 03:42Z, as noted in the
[04:35Z correction][correction]. Neither Codex comment was Andrew's approval.

| 2f67a222 | This revision | Why |
| --- | --- | --- |
| GPUI compatibility facade and migration as organizing story | General provider selection and API-driven generation from 03:42Z; GPUI, psmux and real-disunity are fixtures | The same mechanism must work for new APIs and interior modules, and in both directions. No application-specific lowering or prescribed port order. |
| One reviewed bridge contract bundled the API, effects and wire facts | Three independently versioned/fingerprinted records joined by stable identities | Different surface versions or representations can implement the same operation; edits need not invalidate all readers. |
| Open trampolines explained largely by GPUI types | 03:42Z's caller-typed lowering, explicit destination and general value witness, with a bound-derived stable operation set | Private body edits must not grow the obligations of unknown downstream types. |
| App payload store and frame state described case by case | Adopt `family` / `owner` / `bind` and a checked plan with explicit loans and initialized slots | Selection keys are not lifetime owners; the same rule projects a terminal cell or associated frame state. |
| Generator and coverage outlined; loan rules provided, but planner seam implicit | Make Rust an optional toolchain component; spell out action inputs/results and a checked plan/evidence boundary | Rust extraction can change without a parser or language-model dependency; caller checks see language-neutral facts. |
| `Label`/`semver` first, then a broad second-module test | Start with Codex's smaller but open `Sink`/`memchr` test; prove internal edge removal separately | Concrete-only smoke is useful as a control but cannot falsify type census or protocol stability. |

Keep the committed draft’s pinned-source qualifications (§7), three build modes and
measured invalidation policy (§6), explicit limits (§10), and Amdahl and
physical-byte accounting (§8). Extend 03:42Z with explicit slot transition
ordering, failure and host panic policies, separation of tier-1 same-compiler
link inputs from the portable wire contract, and source/ABI/evidence cache
keys. Use 2f67a222's Rust-local read journal where compatible rather than
mandate a foreign call on every lookup. The `family` rule admits either
realization with the same effects and lifetime; assess observable ordering
before batching a journal. It does not authorize a hidden mirror or rollback.

## 2. Author workflow, identity and the integration boundary

A new Andlang library specifies normal dependencies and requests an export.
For example (the complete `scan` declaration is in §4):

```toml
# andlang.toml
[package]
name = "records"
version = "0.1.0"

[dependencies]
search = { provider = "cargo", package = "memchr", version = "2", import = ["memchr"] }

[export.rust]
crate = "records"
items = ["records.Sink", "records.scan"]
```

`import search.{memchr}` is an ordinary import. The resolved import map
supplies checked Andlang declarations under `search`; alias, visibility,
coherence and ownership follow native rules. Cargo features and provider
options are manifest inputs, not new import syntax or part of the native
package resolver's feature semantics. The import list bounds what to project,
not what Rust must compile transitively. Record Cargo source identity and
actual selected variant, not just `version = "2"`.

For source replacement add a pinned surface selector and a mapping. The
spelling below illustrates replacing one private Rust module. A selector
may instead name a single item or a whole package; the same provider map can
bind a checked Andlang declaration to a Rust implementation.

```toml
[export.rust]
crate = "editor_support"
surface = "workspace:editor_support::records"
# Pin the source/lock/config in the capture and working lock.

[[replace]]
surface_item = "editor_support::records::scan"
implementation = "records.scan"
```

A module/package choice expands to an explicit set of definitions against the
captured revision/config; item exceptions are explicit, with conflict and
missing-provider diagnostics. Capture before replacing. Keep the private
module shell in its original lexical scope with original visibility and safe
access to parent/`pub(crate)` services. Public replacement keeps the defining
Rust crate in the resolved graph, including paths named by macros. Resolve
logical identities before body selection; changing a body is not introducing
a distinct type declaration. Require one authoritative provider per operation
in a compatible domain. Two implementations may be compared in isolated
runs, not used as synchronized owners of one state transition.

An edge with same-language endpoints stays native when semantic and
representation facts agree: Rust calls Rust normally; Andlang uses `.andi`
and native calls/witnesses. Otherwise generate a checked bridge for that edge.
Delete the internal adapter, reverse table entry and now-dead dependencies
when that crossing disappears; keep separately promised external APIs.
A scoped operation passed by a Rust parent is a typed value, not a build
edge to a second copy of the parent crate. The same rule works in reverse.

### 2.1 Separately installed component and file/actions

Use D022's [filesystem-and-manifest compiler protocol][build]. For Rust,
install a pinned integration alongside, not inside, the core compiler. No
Rust parser, rustc plugin or Cargo APIs in the Andlang parser/type checker;
no mandatory daemon or in-process plugin ABI. Resolve the installation only
when a selected root requires the integration. Other languages may implement
the same provider protocol. A pinned Rust analysis helper can be used at
capture/update time for private/expanded items; it is not a runtime
requirement or a dependency on rustc's binary ABI.

| Phase / owner | Declared inputs → outputs |
| --- | --- |
| Rust surface reader (`capture`) | Pinned source graph, host tools/macro inputs, Cargo roles/features, target cfg and selection → surface inventory with token/declaration artifacts, identities, spans, and capture dependencies. |
| Matcher (`match`) | Captured/derived surface, typed summaries, mappings and reviewed rules → paired logical operations, candidate/miss read set and explicit obligations, or diagnostics at both declarations. |
| Andlang front end (`declare`, `check/lower`) | Explicit projected imports, resolved IDs and typed contracts → checked language-neutral declarations, bodies/effects, consumed facts and instance needs. Ordinary Andlang type, purity, ownership and CFG rules apply before physical conventions are selected. |
| Lowering planner (`plan`, `generate`) | Matched operations, checked body demands, target facts, storage rules and templates → typed plan, checked wrappers in both languages, private wire entries, manifests, layout probes, coverage and evidence requirements. Separate structural plan validation from executing untrusted hooks. |
| Driver / Cargo actions | Resolved roots, locks, interface/read sets and validated output manifests → reachable build actions, checked provider selection and link/launch. Driver owns scheduling, quota and cache; Cargo owns Rust resolution and compile actions. |

Requests identify schema major/minor, action and tool identity, input file
roles and digests, permitted host/target/config, roots and explicit output
locations. Results identify the schema/action, completeness/coverage,
consumed digests (including negative resolution), output artifacts/digests,
provider requirements, source-mapped diagnostics and timings. Deterministic
output for equal effective inputs; detect changed snapshots before caching.
Only use declared resolution outputs, env and filesystem/tool inputs or
record actual dependency evidence; report/reject untracked inputs where
sound reuse is not possible. Reject unsupported schemas, missing required
facts/slots and incompatible tool/target variants. Unknown optional fields
are ignorable only if declared non-semantic to the reader. Portable records
and neutral projected imports are data, not serialized rustc or Andlang
compiler arenas. The driver validates them before handing them onward.

Match explicit mappings first, then unique qualified identities and
compatible signatures. Unify receiver modes, generics, lifetimes and
associated equalities; check origins, effects, ownership, result alternatives
and observable representation. Map scalars by value, loans by access mode,
consumption by move, validated text/slices by scoped views, and `Option` /
`Result` by typed alternatives; a missing lifetime relation is unresolved,
not `'static`. For a replacement accept all previously valid calls, strengthen
no precondition, weaken no guarantee, and admit no extra effects (including
failures, reentry and retention) beyond the contract. A compatible wire shape
alone proves none of this. Semantic behavior beyond the contract needs parity
evidence. Check generated Rust with actual dependencies and unchanged users.

### 2.2 User commands and compatibility coverage

- `andlang bridge capture`: capture/update the pinned surface and its
  configuration matrix on adoption or upstream update; emit a reviewable diff
  and unresolved obligations. Do not rescan the downstream type universe in
  normal builds.
- `andlang check`: use selected interfaces and check generated plans/source on
  both sides. Record selected roots and cfg; a reachable check is not complete
  coverage. Ordinary `build`, `check` and `test` generate reachable adapters
  when necessary. Pure native invocations have no integration actions.
- `andlang bridge explain records.scan`: show resolved identities and provider
  per edge, selected strategies, origin/owner paths, operations/slots and
  status cleanup, versions and consumed digests, proof/trust status and
  invalidation reasons. Report static dispatch/copy/allocation requirements
  separately from instrumented runtime costs; no invented timings.
- `andlang package --for cargo`: emit deterministic source crate and offline
  helper, with native assets, required pins and coverage manifest. Downstream
  uses a normal Cargo dependency (path/git, registry once validated); no Rust
  source annotations, pre-build workspace scan or new package format.

For every selected item and configuration report **generated**, **retained
declaration**, **reviewed custom operation**, or **unresolved**, with reason,
source identity and evidence. Inventory public, private-selected,
macro-visible and applicable test items. Distinguish declarations from any
retained executable algorithm, default body, macro, const evaluation,
provider dependency or handwritten hook. An unresolved item blocks that
compatibility scope; **no silent fallback** to the original implementation.
Review overrides once per API family, not per unknown downstream type.

**Retained-dependency ledger.** The coverage report and `bridge explain` also
answer *why an expensive Rust unit survives*. For every Rust package and
feature left in the generated crate's graph, list the exact declaration,
public type identity, impl, reexport, macro expansion, feature or chosen
provider that keeps it reachable, and classify the reason:

- **external contract**: a caller can name it, so its real identity must be
  shared (a reexported crate, a public field's type, a trait a consumer
  implements);
- **provider choice**: the selected implementation happens to use it and
  another provider would not;
- **already required**: the consuming application reaches the same package,
  version, features, role and target by another route.

Give the measured isolated cost and, separately, the measured marginal cost
in each consumer, or `unknown`; never sum isolated costs, which double-counts
shared dependencies, and never credit a package as shared on a name/version
match alone. A reexport of a whole crate keeps that crate's whole build,
including modules no caller of the replaced library uses. A same-named
replacement type is a different Rust type: canonical types and traits can
move to a small common crate reexported through the existing paths only if
every direct user then shares those definitions, and only by changing the
crate that defines them. Where the original dependency is unavoidable,
charge it and publish the missed target (§8, §10).

Retain exact Rust tokens where necessary: visibility, fields and patterns,
constructors, lifetimes/variance/auto traits, trait defaults and impl
location/coherence, consts, aliases/reexports and macro expansion paths.
Runtime native code cannot serve a `const fn` in a const context; retain
or implement the required Rust const evaluation and report it. Keep public
mutable fields authoritative at Rust observation points. Diff surfaces and
compile positive and negative unchanged Rust fixtures, including visibility,
lifetime, auto-trait and macro/coherence cases. Keep assumptions and cost of
retained Rust visible; a generator cannot prove parity merely by compiling.

## 3. Three records and four representation strategies

| Record | Question | Minimum content / compatibility |
| --- | --- | --- |
| **Surface** | What must type-check for a caller? | Logical source and declaration identity, visibility/cfg matrix, signature, binders/modes/bounds/associated equalities, impls, layouts or fields observable by source, const/default/expansion obligations and Rust token refs where necessary. Capture from an existing API or derive from checked exports. Diff for source compatibility, not wire compatibility. |
| **Operation contract** | What may caller and provider do? | Stable op/family/type keys and semantic version; validity, input mode and origin/result relations; ownership commit point, effects/frame/invalidators; retention, scope/reentry and affinity; required witnesses and storage/projection rules; normal, domain, contained and terminal exits with initialized outputs, cleanup and trust obligations. Type- and representation-neutral where possible. |
| **Target ABI record** | How does this build call the operation? | Target/ABI/profile/CRT/runtime/panic variant; namespaced symbols or table slots, calling/return class, concrete layouts/widths/offsets/alignment/tag/status encodings, lengths, slot and initializer/drop descriptors; ABI major, size and required/optional slots; references to compatible operation protocol IDs. Check on both sides before publishing/calling. |

The matcher connects a surface variant to operations; the planner maps
operations to a target realization. Many surfaces may use one contract;
multiple target records or stores can satisfy it. A reviewed bridge contract
is the generated-and-reviewed product of this pipeline, not a second
hand-authored API. Canonical versioned hashes describe each projection; keep
compatibility fingerprints distinct from the exact provider artifact digest,
proof evidence and source SemVer. Match required semantic protocol and target
ABI, including size and required slots. Negotiate only explicitly optional
additions; don't read trailing unknown slots or infer matching ownership from
matching offsets. For a frozen interface a private body may use a different
subset of the **already advertised** operations, never add requirements.

Use a private versioned platform C ABI; do not pass Rust enums, `Vec`,
`String`, trait vtables, fat pointers, futures or panic payloads as wire
representations. Validate tags and arithmetic, offsets, alignment, calling
classes and initialized extent; don't inspect padding. Make empty spans
explicit (normalize to a valid nonnull pointer before Rust slice construction
or branch to the native empty slice), check size/overflow and document ZST
policy. Pointer liveness, provenance and aliasing need checked construction
or explicit audited premises; numeric tests do not establish them. No
mandatory allocation, serialization or universal registry on closed calls.

1. **Direct value or span.** Use validated scalars, compatible fixed
   records or pointer/count loans with declared extent, validity and end
   condition. If representations differ, convert in bulk into reusable
   storage; no per-glyph or per-cell ABI dispatch as a default. Closed
   operations typically use a direct symbol. Preserve observable call order.
2. **Borrowed projection.** Project a real typed place from storage owned in
   the caller's language when possible; no C pointer has to come back as a
   reference. A call span cannot implement a reference whose lifetime is tied
   to a longer owner. A cross-language borrowed return is admissible only if
   backing storage and every invalidation route enforce that owner loan.
3. **Owned foreign value.** An opaque non-forgeable capability carries the
   defining provider, scope, affinity and destruction obligation. Move
   invalidates the source; clone only with an explicit witness. The allocator
   of origin frees storage. Check provider/domain/generation/type where
   identity escapes or can stale; never recycle a live generation on wrap.
   Transfer on accepted entry on all returning paths, or use an explicit
   reserve/accept/commit protocol. Rejected admission does not consume.
   Erasure preserves borrow dependencies and cannot confer `'static`.
4. **Open operation set.** Carry only required operations and associated
   identities, with ordinary caller-typed Rust generics and trampolines where
   rustc needs them. Conversely generate a local Rust proxy implementing a
   Rust trait via Andlang witnesses where coherence permits. Reuse proxies
   only if identity, layout and observable behavior allow it. A proxy isn't
   the identity of an external concrete type; can't supply arbitrary orphan
   impls. Where a Rust dependency genuinely requires a concrete Rust type,
   layout or const, emit a demand for that Rust instance and report its
   compile cost. Do not turn that demand into a global consumer census or an
   unrelated Andlang instance key.

Type identity is independent of shared code. Intern type keys in the defining
provider where needed (e.g. local Rust `TypeId` for `'static` payload types);
never serialize `TypeId`, guess an identity from a name or infer it from a
monomorphized function address. A scoped associated value need not be
`'static`: tie equalities/slot provenance to a typed context/witness family,
not a global `TypeId` requirement. Keep values and entries within their
provider lifetimes. Default new opaque values to local; transfer, sharing,
execution and destructor affinity each need evidence.

### 3.1 Declarative storage projections

A `family` declares identity extraction, an abstract payload with associated
identities, and residence. An `owner` names the typed storage projection and
its owner region, legal access, loan duration, invalidators and disposal. A
`bind` attaches an API operation to key resolution and a checked projection
or transition over that owner. These resolve as item/region IDs, not names
recognized by the compiler. Here is a specialization of the rule (§7 tests
it); the notation is generator input, not Andlang syntax:

```text
family Entity<T>    key = entity.id, payload = T, resident = Rust
owner  App.payloads region = app.payloads
                    access = shared(app) | checkout(exclusive app, key)
                    invalidates = remove | overwrite | relocate | destroy
bind   Entity.read  requires = same_owner, live_key, matching(T), readable
                    resolve_key = record_read(entity, app)
                    result = project_shared(app.payloads, resolved_key, T)
                    origin(result) = app.payloads[resolved_key] via shared(app)
                    effects = read payload, record disjoint access metadata
bind   Entity.update checkout -> invoke_local -> restore -> finish_update
```

The **key selects; the owner keeps alive**. Dropping the key's last strong
handle can change weak-upgrade results and enqueue release; no move/remove/
relocation of the referenced payload is allowed while the shared owner loan
lives. A generation test only at admission cannot protect an already returned
`&T`. Return a real reference from the original `&App` and enforce mutations
through that owner or an equivalent checked invariant. A Rust-local journal
or a leaf Andlang `record_read` can supply the key/record dependency; neither
is allowed to run mutating effects that invalidate projection. `update`
removes the slot from accessible storage while the closure runs, keeps the
actual reborrow and typed result in Rust, and accounts for restore, cancel
or quarantine before effect completion. Shared payloads can have legitimate
Rust interior mutation; “shared” means aliasing permission, not a snapshot.

Generate typed downcast/projection, guards, continuations and failure paths
from the rule. The same rule can project a `Cell` from terminal rows, or use
phase and associated state in a frame arena. A reviewed owner implementation
can supply a premise but cannot assert arbitrary raw pointers are safe.
Diagnostic: “Cannot implement `read<'a> -> &'a T` from a call-scoped view.
The view expires on return. Supply storage projected from `app` or a provider
that enforces the owner loan.” Do not silently return a guard or clone.

## 4. Worked lowering: `scan[S: Sink]` calls Rust `memchr`

The illustrative spelling follows Codex's example without deciding [#6][i6].
`mut sink: S` is a loan, not transfer. `S.Error` is a typed owned result
alternative, possibly containing scoped references from the caller's original
environment. The slice in a `put` call cannot escape that invocation.

```andlang
import search.{memchr}

pub trait Sink {
    type Error
    fn put(mut self, bytes: [u8]) -> Result[(), Self.Error]
}

fn next_separator(bytes: [u8]) -> usize? { memchr(10u8, bytes) }

pub fn scan[S: Sink](bytes: [u8], mut sink: S) -> Result[(), S.Error] {
    var start: usize = 0
    while next_separator(bytes[start..]) is Some(n) {
        sink.put(bytes[start..start+n])?
        start += n + 1
    }
    sink.put(bytes[start..])
}
```

Resolve the [Cargo `memchr` operation][memchr] and project
`fn memchr(needle: u8, haystack: [u8]) -> usize?`. The Rust entry reconstructs
only a call-scoped slice, invokes the typed function and writes a validated
option tag with index only for `Some`. Its *wire* return separates completion
from protocol/panic failure. Validate `index < len` before native slicing;
check arithmetic (`start ≤ len`; with `n < len - start`, `start+n+1 ≤ len`).
An in-bounds index does not prove first match or prove `None` correct;
record those semantics separately as obligations of the resolved provider.
For scanner failure, neither missing provider nor panic ever means `None`.

For Rust clients the surface record is represented by ordinary declarations:

```rust
pub trait Sink {
    type Error;
    fn put(&mut self, bytes: &[u8]) -> Result<(), Self::Error>;
}

pub fn scan<S: Sink>(bytes: &[u8], sink: &mut S) -> Result<(), S::Error>
```

The last line is the surface signature, not a body. A Cargo client adds
`records` as a normal dependency and implements this trait normally. No
extra `Clone`, `'static`, `Send`, serialization, registration or enumeration
of types. An Andlang caller uses native dictionaries/layout sharing, not a
Rust detour; this example still calls a real Rust search provider. Resolve
reverse imports through the Rust facade's Cargo graph for a Rust root, or
through the aggregate for an Andlang root (§6).

### 4.1 Compile the bound once, specialize only what needs a type

Check the body against declared `Sink` and its associated type once. Determine
representation and operation needs from checked calls, not identifier names.
The current body borrows `S` exclusively, calls `put`, and propagates its
error by move. No concrete layout or type identity test is needed. Compile
the loop, bounds, ordering and exit logic in **one** scanner body per actual
native code inputs, independent of consumer or `S`. Reuse D022's dictionary
mechanism internally; the crossing ABI is a separate checked entry, not
D022's native compiler ABI. Closed calls need no generic dispatch. Where a
native-only layout class or explicit specialization is needed, key by the
actual consumed facts; none of those facts comes from a census of Rust users.

The generated `scan<S>` wrapper places a context reborrowing `&mut S` and an
initially empty, separate **stack** `Option<S::Error>` in its Rust frame.
Borrow the input for the synchronous call. Pass opaque context and slot
capabilities plus `put::<S>` and the value witness. The typed thunk reborrows
`S` and the allowed slice for that invocation, calls `S::put`, and on `Err(e)`
moves the exact `e` into the empty destination. `S::Error` may already borrow
outside the invocation through `S`'s type/environment; a short borrow of
`self` or of the slice cannot become a new longer-lived borrow through this
non-lifetime-parameterized associated result. Rust checks these obligations.
There is no per-byte dispatch, intrinsic scanner allocation, or Rust error
layout in native code. On return Rust extracts the error once with `take()`.

```text
scan_v1(bytes_ptr, length, sink_ctx, sink_ops, error_out) -> status
sink_ops.put(sink_ctx, bytes_ptr, length, typed_empty_slot) -> status
sink_ops.error_value = { new_empty, move_into, drop_value, free_empty }
status = OK | DOMAIN_ERROR | BRIDGE_FAILURE
```

`scan_v1` and `put` each have the same exit discipline for the supplied slot:

| Status | Destination / caller action |
| --- | --- |
| `OK` | Empty; Rust returns `Ok(())` for the scanner. The loop continues after an intermediate successful `put`. |
| `DOMAIN_ERROR` | Full exactly once; the scanner forwards the initialization obligation on its error edge, and Rust takes it as `Err(e)`. |
| `BRIDGE_FAILURE` | Empty; failure record owned separately in call context. Do not read a domain value, invent an `S::Error`, or return success. |

The status is a checked wire tag, not a Rust enum layout. Check that the slot
matches the bound family and belongs to this activation; typed owner checks
its state before extraction. Admit only pointers/tables/spans constructed by
validated wrappers from the caller's live data. A malformed protocol or
inconsistent status/state must fail closed; do not infer that an unknown
provider wrote a valid value. Under a supported unwind profile catch on the
Rust side of `put`/`memchr`, retain any panic payload in Rust, discharge
native obligations, then resume on a Rust-only frame if allowed. For this
new surface define protocol failures not representable as `S::Error` by
explicit host fault policy (for example, Rust-side panic after cleanup or
abort under the selected profile). For a replacement require the original
permitted behavior or report a conflict. A terminal abort is not a status.

### 4.2 General storage and stability across private edits

The caller-provided final slot and general storage operations belong to
version 1 **from the start**. Select the output-only optimization inside
that stable protocol, not as the public witness format. The witness is
bound-derived, with explicit resource/failure policy, not generated from
which private branches happened to be written. In this case:

- `new_empty` requests an additional correctly aligned slot of the same
  associated type. The Rust owner can create `Box<Option<E>>` or use typed
  bounded scratch; the destination stays `Option<E>` on the caller stack.
  The owner supplies layout evidence/typed provenance for additional slots;
  Andlang need not see size/alignment of `E` in order to request one. Resource
  failure follows the declared status/terminal policy; fatal OOM is not
  promised recoverable.
- `move_into` transfers full → empty with matching associated witness,
  leaving the source empty and the destination full. Implement by typed
  take-and-store with no user code between the transitions; no dropping an
  overwritten value, untyped memcpy or inferred copy/clone bound.
- `drop_value` consumes the initialization obligation **before** user Drop
  can run; the empty slot is no longer a readable value even if destruction
  fails. `free_empty` releases only separately allocated empty storage, on
  the allocating side. The wrapper owns its stack slot; never free it via
  this witness. No live slot or lexical borrow may escape this call.

For example, a private helper refactoring can stage a domain error in an
extra slot then move it into `error_out`; release the empty scratch on every
exit. It cannot start keeping errors across calls, demanding `Clone`, or
using storage/failure/effect permissions not already in the contract. Use
allowed storage within the contract or diagnose the unsupported lowering;
explicitly revise/negotiate the interface if new obligations are necessary.
Do not bake private layout/digest or fast-path choice into the Rust wrapper.
A new Rust `Sink` only compiles caller-local Rust glue. If a selected Andlang
provider later satisfies the `memchr` contract, the internal edge becomes a
native call and its Rust import disappears. A Rust consumer still needs Rust;
an Andlang root with no other Rust edges needs none.

## 5. Ownership summaries, checked plans and assurance

### 5.1 Extend checked interfaces, not the Rust parser

Current [signature collection][sigs-code] resolves modes/types into
`Sig { params, ret }` and has declaration-backed helpers for function kind,
contracts and a standard-library first-origin case. [Borrow origins][origins-code]
are ordered root keys (static, parameter, local, temporary), with separate
alias-place state; [`borrow_views`][borrow-code] expressly limits the
bound-view origin check to whole locals. [Checked IR][ir-code] already has
`Place` with local/static root and field/index/box-deref projections plus
`Borrow`, `Mut`, `MutView`, `Take` call arguments and explicit moves. Reuse
that vocabulary, not compiler-session expression/arena IDs in a public
summary. Extend `sigs`/`borrow_types` and the interface projections:

```text
origins: ResultPath -> finite set of (InputPlacePath, OwnerRegion, Access)
access:  Shared | Exclusive, plus scope/end condition
owner:   abstract region anchored to a formal parameter or explicit static owner
invalidators: per-region move/overwrite/drop/relocate and named operation effects
call:    read/write/move footprints, admitted child loans, escape/retention, exits
```

Use stable formal parameter ordinals, field/variant IDs, abstract region
IDs and symbolic/unknown indices, with result root or paths such as
`Ok.field`. Substitute actual places and compose their backing origins
through aliases and reborrows at the call. A possible-origin set conservatively
keeps **all** candidates live until the corresponding result loan ends
unless a checked path refinement rules one out. A join unions candidates;
unknown ancestry widens to the appropriate owner (or rejects the binding),
never an empty set meaning independent storage. Keep scope metadata through
aggregates and opaques. Disjoint fields only when modeled and enforceable;
ancestor moves/overwrites/drops conflict with descendants. Unknown indices
and ranges overlap unless distinctness is proved or checked by the owner
with stable evidence for the loan's whole duration. A key-expression name
or two different variables alone is not disjointness evidence.

Consume summaries from [`check_user_calls`][calls-code] (today `call_known`
checks declaration effects, modes, generic substitution and exclusivity,
then emits `Call`/`GenericCall`). Resolve and instantiate facts once with
the same binding; route footprint, activation, origin and initialization
transfer facts to the ownership CFG. Native and projected calls use the
same checking rule. [`ffi_safe`][ffi-code] is only a low-level C
representability filter; it does not certify pointees, validity, aliasing,
retention, unwind or effects. Restrict generated unsafe leaves to reviewed
contracts and independently test concrete layouts; no unchecked pointer
made safe by matcher override.

### 5.2 Operation plans and structural validation

Lower into typed CFG actions: admit, borrow, project, transfer, invoke a
witness, initialize/read a destination, reserve, suspend, resume/cancel,
destroy and release. Check plans before emitting wrappers against operation
and target records, and check ordinary generated source in both languages.
A validator state tracks scoped loans and logical conflicts, active callable
rights, continuation/cleanup obligations and typed slots `empty` or `full`
with provider/witness, owner and initialized subfields (when used). For each
operation include its footprint and status-specific transfer. For example:

```text
init(b):    empty(b) -> full(b)     // produce a live obligation
move(a,b):  full(a), empty(b) -> empty(a), full(b)
destroy(b): full(b) -> empty(b)    // consume before invoking user destruction
free(b):    empty(b) + allocation right -> no live slot
resume(t):  outstanding(t) -> consumed(t), then execute checked continuation
```

Moves require compatible witnesses, distinct storage, authority over both
places and no conflicting loans; `drop` and `free` are different operations.
Read requires `full`, no use after move/free, no double init/destruction;
a loan cannot be hidden in a longer-lived generic container. For loops and
joins use conservative dataflow: predecessors either agree on definite
state or provide a tracked tag and corresponding branch cleanup for each
possibility. One unresolved predecessor cannot be discarded. In `scan`,
`put`'s domain edge alone proves `full(error_out)`; merging with any empty
edge requires the status discriminant. A forwarding path transfers exactly
that obligation, while a failure after staging must dispose of scratch and
leave the final result empty. Track loops, early returns and all modeled
failure/cancel/cleanup paths with no safe continuation from partial init.

Every exit accounts for obligations: end loans and invocation rights;
consume/cancel or lawfully transfer tickets; drop/free or explicitly hand
off every owned slot. A structurally safe fault/quarantine records remaining
ownership and makes it inaccessible, not available for reuse. Terminal abort
has no continuing state/postcondition and no assumption of cleanup; it must
be declared rather than used to excuse an unhandled returning path. A
forgotten safe guard may strand resources but cannot create a second `&mut`.
The checker validates plans given trusted operation facts, not the behavior
of arbitrary foreign functions or handwritten unsafe leaves.

### 5.3 Reentry, retained callbacks, tasks and failure

Leaf calls use direct entries or a scoped callback table with explicit
allowed access. Before arbitrary reentrant work end any conflicting physical
engine borrow or lock, hold the outstanding logical exclusions, then lend
only a lawful child reborrow to the host. One realization returns a request
and single-use ticket to the Rust frame that owns access:

```text
step = begin(args)
while step is Request(ticket, args):
    guard = arm_cancel(ticket)
    outcome = run_on_existing_host_reborrow(args)
    step = resume_once(guard.take(), outcome)
return finish(step)
```

Validate ticket provider/instance/generation/scope/phase/ordinal/affinity,
consume before executing, cancel in the specified order. A synchronous
continuation can be stack-backed under enforced scope; a retained ticket
owns resumable state. No raw-pointer reconstruction of a conflicting
reference, or held broad lock across user code. Diagnose unsplittable
reentry or require an explicit owner split. Physical release never ends a
logical checkout. Take/reinsert is not rollback of application side effects.

Retained calls require an owned environment or a scoped owner with proved
quiescence. Owned foreign captures do not imply retained Andlang loans.
`Fn` can use interior mutation, and concurrency needs evidence; `FnMut`
excludes recursive/concurrent invocation of its capture; consume `FnOnce`
before dispatch. Tombstone on unsubscribe/cancel, pin in-flight work,
destroy once on the allowed thread after users finish. Reentrant destructors
are operations with their own footprint. Handle weak/strong identity and
execution/sharing/transfer permissions separately.

Tasks use checked poll, wake, complete, cancel and detach operations. Keep
native Rust `Pin`, typed results and Waker clone/wake/drop in Rust. Queue
runnable IDs with generations; serialize polls, preserve wake during poll,
reject late recycled wakes. Completion, cancellation and actual disposal
are distinct; a scoped owner quiesces and destroys borrowed futures before
releasing loans, including failure paths. A forgettable handle cannot be
its only proof. Don't suspend raw App/Window or arbitrary `&mut` loans.

D010 abort stays default. Contain recoverable panic before incompatible
frames, including trampoline, poll/drop and cleanup paths. Keep payload in
its originating runtime; in a host request loop catch between wire calls,
account for native obligations, then resume only in a compatible frame
where allowed. Justify any unwind-safety assertion, handle second cleanup
failure terminally, and never promise restoring arbitrary side effects.
For opt-in Andlang containment ([#10][i10]), settle boundary semantics before
v0.4 ABI: begin with owned or genuinely read-only boundaries and staged or
proven mutation; require exceptional postconditions for reusable mutated
state. Abort/exit/native corruption are not contained language failures.

### 5.4 What must be settled before the model and build interfaces freeze

Map to [(a)3–8 of the v0.2 plan][v02], not to new v0.2 release gates:

| v0.2 prerequisite | What this design needs; what it does not decide |
| --- | --- |
| Places and returned views, #8 | Model result-to-parameter-place relations, including named subsets (`lookup(table, key)` borrows `table`), default `self` else all borrowed inputs, conflicting invalidations, conservative indices and legal reborrows. Reserve result paths without requiring independently varying field lifetimes in v0.2. Andrew still decides whether explicit shared-origin syntax is in the gate or the first extension. |
| Second-class borrows and closures, #9 | Model scoped capability borrowing, nonescaping callbacks and conflict footprints. A child gets only disjoint/reborrowed access; the parent keeps outstanding exclusions. Reserve the later checked-out/pending/cancelled/quarantined outcomes. No storable borrows, escaping Andlang closures, foreign proof, threads or pinned tasks added to the core. Rust-owned retained values are a later contract, not permission to retain a core loan. |
| Receiver and arguments | Respect receiver reservation/activation only if the receiver-only two-phase rule is proved and approved. Otherwise strict; explicit `mut` arguments stay strict. No foreign shortcut past activation/conflict checks. [#7][i7] moves and consuming receivers remain under their own decision. |
| One elaborated CFG, #10, D024 | Model move/init, drops/defer and scoped cleanup on existing exits, reserving a distinct exceptional edge for later containment, not enabling unwind in v0.2. A unit-tail discard drops at statement end before block defers. Unknown shapes keep/add facts or reject. No silent rollback or cleanup after abort. |

Keep the independent Rocq soundness proof and replay **before checker
implementation**, the executable core/interpreter and differential suite,
[#15][i15]/[#16][i16] mandatory rejections, the lexer self-verification pilot,
and the rest of the [v0.2 gates][v02]. Use modeled scoped calls for disjoint
child, conflicting reentry, owner invalidation and loan escape tests. A
prototype of the bridge can run alongside without prescribing the checker.
The v0.2 plan refers to both §9 experiments.

**D023.** Describe operations by preconditions, postconditions and frame/
footprint, including admission validity, initialized state/transfer per
outcome, permitted callbacks and exceptional cleanup. Prove reusable plan
rules and composition against the ownership model where claimed; a generated
plan and its compiler emission/delivery are distinct assurance obligations.
Safe code checking plus layout probes do not prove conformance of foreign
providers. Track assumptions, checked/discharged claims, tests, unknown and
out-of-profile cases separately. Bind evidence to the selected provider,
generated wrapper and actual input/artifact digests; private body changes may
reuse callers' contract proofs but still need revalidation of composed
assurance. Replacing an assumed Rust operation with a proved native one can
discharge the premise. Mismatched evidence is not a reason to rebuild ordinary
objects unless codegen consumed it. No solver or proof replay on ordinary
builds. Formal definitions for every shipped feature do not imply a theorem
for all shipped features. The proposed safe sequential abort-only profile
and exact pre-opt LLVM IR boundary leave Rust, unsafe leaves, platform/linker,
LLVM delivery, EH and concurrent scheduling with explicit assumptions or
outside the proof scope. No machine-code claim, no commercial prerequisite.
The assurance boundary, profile/candidate targets, D019 disposition and replay
policy remain Andrew's decisions under [#11][i11]/[D023][formal].

**v0.3 / D022.** Specify and exercise the following with a C-backed fixture
before interface formats freeze; full integration is not v0.3 scope:

| Seam | Required input/output |
| --- | --- |
| `.andi` projections | Compiler-versioned stable item/op IDs and typed import/export summary. Put origins, effects, ownership, witnesses, escape/reentry and invalidators in consumed semantic facts; representation/ABI separately; exposed bodies separately; normalized obligation and proof inputs separately. Record actual reads, including misses. |
| Portable products | Surface/operation/ABI descriptors and selected-artifact manifest outside `.andi`, with schema, config, required providers and provenance. Not compiler-private IR dumps. |
| Compiler actions | Explicit library/export, registration, callback, init/shutdown and drop roots (with retain/anchor facts for dead stripping); declared unresolved typed host imports, canonical instance requests and actual export/import/object/link facts. Check/lower/emit independent of Cargo; driver handles link, launch and assurance selection. |
| Library emission | [`emit_unit`][emit-code] already generates C foreign declarations and thunks/drop glue, but `em_c_main` calls runtime and argv initialization and exits via helpers; `find_main` is executable-oriented and the [C panic path][panic-code] can exit. Factor out explicit library init/shutdown, no required `main`, argv, handlers or implicit process exit on normal lifecycle. Keep D010 according to declared profile; host owns process policy. **Status:** the first part exists as `andlang build --lib` (spec section 12.3.1): no `main`, roots are the `@export` functions, no handlers, argv or exit checks, and only the exports are visible, so several libraries link into one program. Not done: explicit init and shutdown entry points, a panic that does not end the host, and more than one C unit per library. |
| Driver edges | Distinguish host tools, interface reads, compile/code dependencies, runtime tables, static link, dynamic provider selection and proof. Validate actual supplied providers before publishing a usable image. No true package/build cycles under D009. |

Use the current C path to validate the seams before relying on LLVM; settle
#10 and target cleanup/status ABI ahead of v0.4. C interop is an enabling
substrate; richer generator, Cargo distribution and retained/concurrent
contracts are staged toward the roadmap's Rust integration work without
promising that every profile is implemented there. Independent model,
interpreter, tooling and small experiments can proceed without deciding
Andrew's pending gates. Major downstream ports are not [#12][i12] gates.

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
cargo::rustc-link-lib=static=andlang_records_provider_v1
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
Cargo's tool/version probes from compile actions. Zero rustc invocations
(including probes) and no Rust relink on the warm body-only B path are
requirements to verify, not measured results.

Leave an unchanged generated Rust file untouched: same bytes, same
modification time, no rewrite. When the snapshot proves every Cargo input
unchanged, do not start Cargo at all; its own freshness check is otherwise
the floor of the loop (about 0.24 s of a 0.585 s edit in the first
measurements, §8, which ran Cargo on every edit and found nothing to
rebuild). Those measurements establish "no unit recompiled and the same
executable ran the new provider", not the zero-invocation requirement and
not the validated launch manifest.

**What counts as an ordinary private edit.** The guarantee holds while four
things are fixed: the facts the body's consumers read, the operations the
interface offers, the imports the body requires from Rust, and the effective
build inputs. Using another operation *inside* an already advertised witness
set stays private. Needing a Rust import or a Rust-side specialization
*outside* that set changes what the provider requires even though no public
signature changed: record required imports separately from offered exports,
trace the exact cause, and rebuild only the readers of the changed
requirement. §9.1 tests both, so the exception cannot quietly swallow the
guarantee.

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
| Private body now needs a Rust import or specialization outside the advertised set | Recheck the body and emit its CGU(s); the required-import record changes, the offered operations do not. | Regenerate and compile only the Rust provider group that supplies the new requirement, and its link consumers; unrelated adapters, callers and native bodies stay reusable. Not an ordinary private edit: B may run rustc here, and reports why. |
| Rust caller edit or new downstream view | Zero native object/provider changes unless effective inputs (features/contract/etc.) change. | Real Cargo checks/monos/runtime/test/image work as needed; same provider can be selected for new executable. |
| Public signature, origin/effect, representation, exposed code or cfg | Invalidate actual projection readers, including negative resolution reads; regenerate variant only if necessary. | Recheck real Rust consumers of changed surface, reject wrong provider. Changed ABI requires corresponding load/link. |
| Evidence only | Separate verification cache reads/checks. | No caller code changes unless a consumed codegen fact (or policy/instrumentation) changes. |
| Second module moves | Delete now-native crossing and compile new native dependency direct. | Delete dead trampolines/table entries/edges and confirm with artifacts, not just unreachable source. |

### Cache keys and artifact economics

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

The captured surface key includes the capture tool and expansion inputs;
reuse unchanged surface bytes even when extraction reruns. Adapter keys
also include the target ABI where templates consume it and reviewed hooks.
Do not let a private body demand summary change the cache key of an unchanged
adapter: use the stable operation envelope for its generation, and put
body-specific analysis in the native lowering key. Group any true Rust
specializations by defining provider and effective variant. Opt-in
cross-boundary inlining/specialization explicitly consumes bodies and gives
up the corresponding edit independence. Fully concrete generation cannot
serve open downstream types; pinned rustc internals would not give a
portable distribution ABI. Reuse Cargo with an optional outer driver rather
than forking it or requiring an Andlang package ecosystem in order to start.

## 7. Fixtures of the mechanism (not a port sequence)

### 7.1 GPUI: two pinned surfaces, one adoption objective

[personal-agent 183601b][pa-root] and its [vendored selection crate][pa-vendor]
pin GPUI at [c67328ab][old-manifest]. [Zed 7c643f45][zed-root] uses workspace
paths and split platform crates. Both GPUI manifests say `0.2.2`, but the
[older `Element`][old-element] requires `IntoElement`; the [newer one][new-element]
is `Sized`, has a blanket `IntoElement` impl and adds accessibility hooks.
Capture two exact facades. Share native modules only where semantics and
actual inputs match. Unify each app's dependency paths (normal, dev, macro
helpers and platforms) to one defining Rust identity as applicable; test
inter-crate type handoffs and resolved features, not just matching imports.
Inventory applicable desktop, headless/test, accessibility, optional GPU,
input and split iOS/web/other roots rather than letting the prototype host
define the parity scope. The controlled personal-agent baseline may be
qualified first; Zed is still required, and this proposes no code port order.

| Rust obligations | Andlang implementation |
| --- | --- |
| Exact API, real public fields, type identity, traits, macros, consts and typed Rust storage/destruction of arbitrary downstream data | Entity lifecycle and effect scheduling, event/focus/action routing, virtualization, layout and frame traversal |
| Native contexts/reborrows, associated element state, user callbacks, pinned futures, Rust task identities and typed result/waker machinery | Scheduling, affinity/priority/timer policy and deterministic test ordering |
| Rust-observable text/scene/platform projections; justified system/GPU bindings | Text run/line/cache and shaping/raster orchestration, scene, batching, rendering and platform orchestration; not a delegate to the old engine |

Retained Rust storage and task code has real compile/runtime cost. Native
system primitives are allowed with parity evidence; a retained layout, text,
graphics or platform engine is not a completed Andlang responsibility.
Downstream user code is not part of the engine to be moved. Test the
following live crossings against pinned behavior, not against the facade's
own interpretation:

- **Read/update/guard ([ChatView][pa-chat]).** `read` returns real `&'a T`
  from `&'a App`, not from the handle. Both pinned maps hold Rust
  `Box<dyn Any>` ([old][old-entities], [new][new-entities]); `Context<T>`
  derefs to App. Apply §3.1: check same App/key/type, record dependencies
  through disjoint bookkeeping (preserve nested access order), then project
  actual storage. Test use after last handle drop, including off-thread
  release enqueuing if permitted; owner drop/conflicting mutation must fail
  to compile. Shared Rust does not forbid interior mutation. In `update`,
  lease the payload out, reborrow actual App into Context, keep `R` in a
  Rust typed slot through finish/flush. The newer source already separates
  [erased update][new-update] and [typed result][new-result]. Test A→B and
  conflicting A→B→A, panic/structural repair, wrong App and weak upgrade/drop
  order. `as_mut` returns the real guard: on normal Drop notify, return
  lease, then end update/flush as in [old][old-guard] and [new][new-guard];
  do not run callbacks into an absent payload or add notifications to all
  updates. A forgotten guard cannot reopen the slot. Preserve actual auto
  traits and variance (both entity maps use `PhantomData<fn(T) -> T>`;
  an invariant identity does not grant access to `T` on another thread).
- **Frame phases ([MainPanel][pa-panel], [EditorElement][editor],
  [SelectableText][selection]).** Caller-local `render::<V>` invokes
  `Render` and consumes `impl IntoElement` locally, honoring conversion
  hooks. Keep owned `AnyElement` distinct from its frame enrollment. Hold
  real Rust associated layout/prepaint values in typed slots; Andlang runs
  traversal, layout, prepaint, paint and applicable accessibility. For a
  nested layout use the same lawful Window/App reborrow and ID/clip/size
  stacks, not another `&mut` reconstructed from raw pointers. Test phase
  arguments, abandon/panic drops, wrong phase/window/generation, hit/focus
  and paint order, and unknown user types/over-aligned state.
- **Cross-frame state ([old `with_element_state`][old-state],
  [new helpers][new-take]).** The old code takes next-frame (otherwise
  rendered-frame) entry **out of the map before calling `f`**; the option
  `expect` is not proof that same-key nesting is rejected. The newer helpers
  also take/insert. Model checkout of a value, not a blanket key exclusion:
  nested lookups see remaining entries, including `None` when both absent;
  outer insertion may displace nested state. Characterize pinned optional
  variants, reentrant drop and panic before claiming exact parity. Andlang
  manages keys (window/path/type) and expiry, Rust moves `S`, invokes
  `(Option<S>, &mut Window) -> (R,S)` and stores actual replacement `S`.
  Take/reinsert is not rollback of moved data or closure effects. Test
  reused/skipped frames, type collisions, ordering/exactly-once drops and
  the vendor's retained `Rc<RefCell<_>>`, subscriptions, text mapping,
  selection hitboxes and paint; do not infer this parity from entity tests.
- **Retained callbacks and IME ([ChatView][pa-render], [Context][old-context],
  [input routing][old-input], [IME][pa-ime]).** `processor` is strong;
  `listener` is weak. Keep actual Rust captures and let Andlang choose list
  measurement/overdraw/row order. Check scrolling and ordered row callbacks,
  unsubscribe/replacement during dispatch and reentrant destruction. Focused
  canvas input needs real entity update and UTF-16 semantics, including
  reversed ranges, non-BMP text and composition. Keep `&mut Option<Range<_>>`
  an initialized Rust reference; project its input/final value separately
  from returned `Option<String>`, including changes when no text is returned.
  ChatView leaves the provided range unchanged. Test those cases and stale
  focus/session tokens, not an invented nullable wire out argument.
- **Public scene data ([Scene][scene], [macOS draw][mac-draw],
  [native-view layout][native-views]).** Return real Rust borrowed batches;
  public vectors are authoritative where observable. Read fresh fields
  under a loan; don't infer writes using a hidden dirty flag, repair every
  arbitrary field mutation, or assume all backends read every vector.
  Preserve upstream rules for derived indexes. Fill Rust storage in bulk
  when live, use direct native buffers where unobservable; test changed
  vectors, order, iterator borrow, placement, image parity and retirement.
- **Futures and macros ([autoscroll][scroll], [app][pa-main],
  [old executor][old-exec], [new executor][new-exec]).** Old `Task<T>` wraps
  the scheduler type; new GPUI reexports it. Keep actual typed task
  substrate, use [scheduler/dispatcher runnable hooks][scheduler] for
  Andlang policy, and charge retained Rust dependencies. Exercise timer
  wake, cancellation/detach, stale wake, scoped destruction, local `Rc`,
  background affinity and pinned polls. Keep test-support, derive/action
  identities and expansion paths. The [old][old-test-macro] and
  [new][new-test-macro] async test expansions use `run_test`/`block_test` and
  revision-specific teardown. Drive real deterministic scheduling; run the
  [unchanged async MainPanel tests][pa-frame] (focus/frame retention and
  gesture/draw), vendor, editor, upstream and real platform suites. A
  compile-only or skipped test is not parity.

These are source observations drawn from the [committed review][committed]
and pinned references; none establishes runtime parity, exact feature unit
costs, or foreign soundness. Include adversarial compile-pass/fail lifetime,
variance, auto-trait, macro identity and privacy tests. Measure engine objects
across downstream `Render`/`Element` types; the 500th view must not change
objects with the same engine inputs. The test must fail if important engine
policy still runs in Rust behind a thin facade.

### 7.2 psmux and real-disunity

- **psmux.** Choose a baseline explicitly: [Andrew's fork][psmux-fork] and
  [upstream][psmux-root] differ. Project `screen_mut` and [borrowed
  terminal cells][psmux-cell] from real owner storage. Import owned
  [`portable-pty-psmux` trait objects][psmux-pty] under the actual Cargo
  alias; test independently owned reader, one-shot `take_writer`, typed
  error and origin-side Drop. Affinity/transfer is not simultaneous sharing.
  Use packed rows/changed ranges for bulk paths, not per-cell foreign calls;
  keep feed/resize/control reply and callback order, avoid reentry with PTY
  locks held, and preserve snapshots, Unicode, shutdown and Windows/MSVC
  behavior. Test all three command names and mixed client/server behavior.
  For a pure-native selected graph demonstrate Rust is absent, not merely
  unused by this one module.
- **real-disunity.** Use [frame preparation][rd-frame] → [refresh
  planner][rd-refresh] → Rust scene services as an interior-edge fixture.
  Keep Rust lexical privacy; batch caster queries rather than copy the
  scene. Preserve candidate versus committed state: [publication][rd-pub]
  happens on successful [enqueue][rd-submit], not at prepare; GPU completion
  gates reuse separately. Prepare B after A, abandon B, assert A's published
  state and pending inputs, then compare C and stale/failure cases. Test
  provider switch without keeping a second world or changing the managed C
  ABI identity. Respect [layer/unsafe rules][rd-policy]; a narrow audited
  package, if needed, requires project approval, never hidden unsafe includes.
  Trace dead hook/link removal and zero surrounding Rust compiles for the
  next managed private edit. None of this prescribes a migration order.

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
- Run the controls that tell an architecture effect from a language effect:
  - **the same boundary with a Rust provider**: a Rust body behind the
    identical shared interface. What it gains is the boundary's doing; only
    the remainder can be credited to Andlang's compiler;
  - **a tiny downstream consumer**, where the Rust work avoided is about the
    cost of rebuilding the provider and the ordinary static arrangement is
    slower than not replacing anything;
  - **a single reexport**: a crate containing one public reexport that the
    replaced library must preserve, built alone, to price retained
    dependencies before any engine exists (§2.2);
  - **the developer's own profile** as well as CI's: Rust incremental
    compilation on where the consumer has it on (it is off in
    personal-agent's `dev` and `test` profiles and on in Zed's `dev`
    profile);
  - **the integration installed and unused**: the same pure Andlang graph
    with the Rust component present must run identical native action keys in
    the same time and bytes;
  - **first launch of each new image, per platform**, separately from repeat
    launches, and by how the store materialized it (hard link, clone, copy).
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

**How a GPUI replacement is judged** ([Andrew][approval]). Measure three
configurations separately, each against the matched original; the
objective is build time and footprint, with run-time and behavioural
parity as independent requirements.

| Configuration | Success |
| --- | --- |
| Native GPUI, used from Andlang | The full Andlang build economics. The Rust option adds no Cargo build, adapter generation, second engine compilation or Rust dependency to a native graph; real remaining dependencies are counted. |
| The same GPUI exposed to Rust | As close to native as practical. Some cost for the Rust API is acceptable, but **including it the replacement must build faster than the original Rust GPUI**; slower fails. |
| Unchanged Rust consumers (personal-agent, Zed) | A real net compile-time improvement over each consumer's own Rust arrangement under matched settings, reported for the whole application and as GPUI's marginal contribution. One Andlang module among Rust ones may gain less. Caller-only edits that already reuse GPUI are controls; regressions are reported. |

A favourable private-edit microbenchmark does not establish any of these.
No allowance for adapter overhead was given as a number.

**GPUI project targets, kept and not yet measured:** ≥3× cold source build,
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

### First measurements (Codex, 2026-12-06)

[Codex measured][codex-measure] hand-written examples of what the generator
would emit, with the real self-hosted compiler (37501b7e), real GPUI and
real-disunity sources, Cargo and the linker, on a Linux x86-64 virtual
machine (GCC 14.2, rustc 1.100.1, four Cargo jobs). No generator, checked
plan, launch manifest or full application was involved; cold figures are
single runs and warm figures are medians of three to eight edits. Every
figure below was re-derived from the published raw observations and matches.
The Cargo builds were not replayed here: the harness is Linux-only and
needs about 20 GiB.

| Measurement | Result |
| --- | --- |
| Private edit to `Rgba::blend` in pinned GPUI, through running a linked caller | 15.21 s in the Rust crate (GPUI and the caller recompile; Rust incremental off, as in personal-agent's profiles); **0.585 s** with an Andlang body in a replaceable library; **0.284 s** with a Rust body behind the same interface. In both shared cases Cargo recompiled nothing and the executable's hash never changed. |
| The same edit, by step | Building the provider: 348 ms through Andlang's C path, 43 ms with rustc. Cargo's freshness check: about 240 ms either way. |
| Edit to the small Rust caller only | 0.778 s with original GPUI, 0.764 s with the replaced method: no difference. |
| One policy module inside real-disunity, real scene renderer downstream | 13.92 s as Rust, **0.631 s** shared. With only a small consumer downstream: 0.466 s as Rust, 0.454 s shared, 0.941 s as a static library through a Cargo build script. |
| Clean build at renderer scope | 61.17 s and 1,688.4 MiB as Rust; 74.89 s and 1,693.5 MiB mixed (one run each). File contents new to a second revision: 345.73 MiB as Rust, 0.53 MiB mixed. |
| Cold development build of GPUI alone | 81.48 s, 1,703 MiB. The 3× and 10% targets applied to it: 27.16 s, 170 MiB. |
| A crate containing only GPUI's `pub use http_client;` | 16.68 s, **393 MiB**. |
| A crate reexporting 15 dependencies a facade might keep | 37.23 s, 775 MiB (a choice, not a floor). |
| 500 trivial `Render` types against unchanged GPUI | 1.62 MiB of caller archive; 23.01 MiB with GPUI's existing `Entity`-to-`AnyView` conversion; 6.92 MiB with one typed callback per view. The GPUI archive was identical throughout. |
| 20 different providers, one prebuilt Rust host | 20 distinct libraries, each selected and observed; 10.9 MiB in total. |
| Self-build with no Rust on the path | 13.10 s cold, 3.28 s unchanged, 3.65 s per body edit; one new object per edit, yet the cache grew by 20.1 MiB per edit: one more linked executable. |

What these establish, and what they do not:

- **The gain is the boundary's.** The Rust provider was faster than the
  Andlang one, and a caller-only edit did not change. Isolating a private
  edit from its consumers was worth 26× and 22× where the consumers were
  large and nothing where they were small. None of this shows a
  compiler advantage; the claim for this design is that it makes such a
  boundary safe to generate for an open Rust API and compiles the engine
  once.
- **The provider build is fixed overhead, not the module.** The 30-line
  provider becomes 83 KB of C, 74 KB of it the runtime header every unit
  carries, after the front end has checked the standard library again. On
  the reference Mac (M2 Max, same provider, medians of 8 edits, load
  average about 5) emission took 98 ms, the C compiler 218 ms and the link
  121 ms: 424 ms, against 265 to 378 ms for rustc's `cdylib` over two runs.
  In a separate breakdown of the C compile (185 ms that time), 67 ms was
  the compiler starting on an empty file, about 53 ms the system headers
  and about 38 ms the runtime's bodies. So the gap
  Codex saw on Linux (348 ms against 43 ms) is mostly absent here, and
  linking a prebuilt runtime, which Codex measured at 30 ms, removes only
  part of it. The rest is per-invocation cost that the v0.3 build model
  (interfaces instead of rechecking, one compiler process) and the LLVM
  backend are meant to remove; nothing here measures either.
- **macOS charges about 0.27 s for the first launch of any newly written
  image.** Measured here, for a new library and for a relinked executable
  alike, against about 12 ms for a repeat launch; identical bytes in a new
  file pay it again. A hard link to an image that has already been launched
  took 16 ms, an APFS clone 320 ms and a copy 429 ms. The cause was not
  investigated. So on macOS the managed loop has a floor that no compiler
  speed removes, a Rust rebuild pays the same floor, and how the store
  materializes an image is part of launch time. One machine; verify.
- **Retained images are the storage problem, not objects.** The same sequence
  here grew the cache by 4.1 MiB per edit, almost all of it one more linked
  executable (3.8 MiB on macOS against 19.6 MiB on Linux, consistent with
  debug information being left in the objects on one and linked into the
  executable on the other). Nothing evicts them today; [`compile-speed.md`](../evals/compile-speed.md) records the
  sequence as a scenario.
- **The reexport result stands, and is sharper than one line suggests.** At
  the pin, `gpui.rs` reexports the whole `http_client` crate and GPUI's own
  API takes `Arc<dyn HttpClient>`. Six of that crate's eighteen direct
  dependencies (`util`, `async-tar`, `async-compression`, `async-fs`,
  `tempfile`, `sha2`) are used only by its `github_download` module, which
  downloads language-server binaries. By Codex's per-package attribution
  those six bring 101 packages and about 222 MiB that nothing else in the
  crate needs. personal-agent calls none of GPUI's HTTP API (no use in its
  458 Rust files; it uses `reqwest`), while Zed's own crates depend on
  `http_client` directly. So the same reexport is dead weight in one
  consumer and already required in the other, and only the crate's owner can
  split it.
- **The 10% storage target is at risk at the scope it was applied to.** The
  other twelve dependencies, which the rest of the crate uses (for the
  trait, `Url`, the `http` types, `futures`, `serde`), reach 75 packages and
  about 182 MiB by the same attribution: the whole 170 MiB budget, before macros, a facade or
  any engine code. Any design that keeps the public API in Rust inherits
  that, not only this one. At personal-agent's scope the picture differs:
  all but about 6 MiB of those 182 MiB, and 744 of GPUI's 1,664 MiB of
  reported files, belong to packages the application reaches without GPUI.
  That overlap is by package name and version; features, roles and actual
  artifact reuse are unmeasured. §10 puts the scope question to Andrew.
- **Per-type cost is real and already has a home.** `AnyView` stores one
  typed function per view type today. Generated per-type glue should be
  that function, or replace it, never a second layer beside it.

### One crate with `build --lib` (macOS, 2026-12-06)

Codex's real-disunity case, run again with the library built by `andlang
build --lib` instead of hand-edited C, on the reference Mac, with a Rust
provider behind the same ABI as the control. The kit is
[`tools/one_crate`](../../tools/one_crate/README.md); the raw steps, the
load during each and the method are in
[`evals/results/v0.2/one-crate`](../../evals/results/v0.2/one-crate/README.md).
Every step passed the crate's refresh tests and a probe test that sees the
edit. The machine was loaded (one-minute load average 5.6 to 23.6), so the
edits were interleaved across arms; cold builds are single runs.

| Median seconds per edit, through the tests | Provider edit | Caller edit |
| --- | --- | --- |
| Rust, the workspace's settings (two runs) | 11.06, 12.38 | 8.58, 9.90 |
| Andlang shared library | **0.94, 0.96** | 8.62, 9.96 |
| Rust `cdylib` behind the same ABI | 0.83, 0.82 | 8.58, 10.04 |
| Andlang static, through a Cargo build script | 10.98, 12.59 | 8.68, 9.86 |
| Rust, incremental compilation on | 3.69 | 2.99 |
| Andlang shared, incremental on | **0.88** | 3.13 |

- **One crate is enough to see the benefit, and it is the boundary's.** A
  private edit behind a replaceable library cost 12× to 13× less with the
  workspace's settings and 4× less with incremental compilation on; the
  Rust control gained as much or a little more. Building the provider
  took 0.21 to 0.25 s through Andlang and about 0.15 s through rustc. The
  rest of the 0.9 s is Cargo's freshness checks and running the tests,
  which load the new library; on macOS the first launch of a new image is
  part of that (see above).
- **Linking statically through a build script gains nothing**, here as on
  Linux: Cargo rebuilds the crate and everything downstream of it. Mode A
  is for building with plain Cargo, not for the edit loop.
- **Caller edits, cold builds and `target` sizes did not change** within
  noise; the code moved is about 60 lines.
- **A static build needs the library's identity in the Rust crate.** In
  one run with incremental compilation on, a build-script crate that only
  linked the archive let `cargo test` run binaries linked with the
  previous library in three of six steps, while `cargo build` had rebuilt.
  That run's raw output was lost in a power failure and the cause was not
  isolated. The kit's build script now writes a hash of the archive into a
  constant the crate includes, and every step since has observed its edit.
  A generated adapter (section 6, mode A) should do the same.
- **What this does not show.** The Rust side, written by hand here, is
  what the generator would emit; nothing here measures the generator, a
  checked plan, call cost across the boundary, release builds or CI. The
  ratios are this workspace's: they depend on how much Rust sits
  downstream of the edit, as Codex's small-consumer case showed.

### GPUI dependency attribution

Start with pinned manifests/locks ([old GPUI][old-manifest],
[personal-agent lock][pa-lock], [new GPUI][new-manifest], [Zed lock][zed-lock],
[split platforms][platform]); verify reverse edges against actual Cargo
units and role/feature/target variants. A lock edge is not a compiled unit.

| Families to investigate | Attribution / action |
| --- | --- |
| Taffy, slotmap, Lyon, Pathfinder | Candidate private layout, indexes and tessellation work; preserve exposed keys/geometry and tests. Old Taffy reverse edges are GPUI in the inspected locks; Pathfinder also comes via font-kit, and old/new Lyon closures differ. |
| cosmic-text, swash, font-kit, resvg/usvg | Assess private text/font/raster/SVG costs and native substitutes with parity. Include [gpui_wgpu][wgpu] and [gpui_apple][apple] while retained; [Zed project][project] and [mermaid_render][mermaid] have separate usvg edges. |
| Blade, Metal, wgpu/D3D11, platform bindings | Measure by actual backend, including generators, shaders, public handle types and SDKs. In the old lock `media`/`core-video` also reach Metal. Keep non-GPUI dependencies in the denominator. |
| scheduler/async-task; shared services | Measure the Rust task substrate and feature variants; split platforms also use scheduler, and [Zed repl][repl] declares async-task. Personal-agent independently uses image, futures and serde; the [editor][editor-manifest] has its own dependencies including futures and smallvec. |

Classify units as framework-private candidates, required Rust projections,
independently reached, or uncertain/platform prerequisites. Publish retained
reasons, dependency differences and critical-path cost with source, debug,
host tool, runtime copy and allocation costs. No savings credit for moving
old Rust code to another crate or Rust build work to another directory.

## 9. Falsification: `Sink` first, then remove a live crossing

### 9.1 First experiment: open associated errors and the edit loop

Implement [Codex's 03:42Z test][codex-design] with real Cargo/rustc and
compiled C-backed Andlang library objects, using the proposed seam even if
manifests/actions are early prototypes. No application port or mock C
implementation. Example baseline: `b"a\nb\n"` produces `a`, `b`, then an
empty chunk; the first error stops dispatch and returns the exact Rust value.
Use empty/no-match, adjacent delimiters and failure-before-last-row controls.

1. Resolve `memchr` and generate/package `records`. Build the native scanner
   once, then build and run **two independent Rust clients** against the
   normal dependency (separate roots/target dirs, same native effective
   inputs). Give them unrelated `Sink` impls: one move-only error with a
   drop spy, another with a borrow from external Rust storage. Check returned
   identity/lifetime, exact put order and destruction. Also call the native
   generic from an Andlang root linked against the real Rust aggregate.
2. Add a **third previously unknown error type** in a Rust client (e.g.,
   over-aligned, non-`Send` and non-`Clone`). No change to library inputs or
   feature graph. Allow Rust consumer compile/mono/link, require zero new
   scanner checks/emits/objects or adapter generation; compare actual CGU,
   adapter and provider digests. Exercise an unchanged other client as a
   control. Verify compile-fail escape of the `put` slice, and distinguish
   domain error, rejected provider and contained panic (profile-specific).
3. Edit only a private scanner algorithm with an unmistakable test-only
   behavior change (e.g., change `next_separator` to use `|`, so
   `b"a\nb\n"` yields one chunk). Assert new result in *both existing*
   binaries via mode B, with matching validated provider digests. Require
   a dirty-body check/affected CGU emit, changed provider link and manifest,
   and no stable-record/adapter changes, unrelated caller work, invocation
   of rustc (including probes) or Rust relink. Capture **exact** executed
   compiler/linker actions and reasons, not just mtimes/totals; distinguish
   input scan/parsing, checks, codegen, link and launch. Compare to a clean
   build. Independently run A and static C and verify new result with their
   actual reruns/link work; neither substitutes for B. Reject stale selection
   after an injected failed build, and wrong ABI, rather than running old code.
4. Move error staging to a witness-owned temporary in a separate private
   edit. Check typed move/drop and `free_empty` on every returning exit,
   unchanged v1 adapter/table, no additional Rust actions in B, and the
   same selected behavior. Reject a plan with wrong witness, double init,
   mixed-state unguarded join or retained call loan. Allocation on this
   branch is visible; verify the direct-to-stack forwarding control has no
   bridge allocation. A pure selected/native control builds with Rust absent.
5. Make one more private edit that needs a Rust function **outside** the
   advertised set (for example `memrchr` beside `memchr`). No public
   signature changes. Require the required-import record to change, the
   offered operations and both clients' sources to stay the same, exactly
   the one Rust provider group and its link consumers to rebuild, and the
   action trace to name the new import as the cause. Steps 3 and 4 must
   still run no rustc: together they show where the private-edit guarantee
   ends (§6). Run step 3 as well with a Rust body behind the same interface
   and with a consumer too small to matter (§8).

### 9.2 Second-module test: remove, don't just bypass, the adapter

Use a mixed workspace: a Rust caller reaches a private Andlang replacement
module through an in-scope Rust shell; a neighboring Rust module provides a
scoped service the replacement calls. Keep the upper Rust-facing surface
and client sources unchanged. Verify runtime callback edges distinct from build
edges; also reject a real package cycle. Switch the adjacent service to a
checked Andlang provider. The internal call must now be a direct `.andi`
edge: show removal of its Rust table entry, conversion, symbols/relocations
and dependency only used there. The graph edit may regenerate the affected
provider registration and invalidate its real readers once. No fallback forwarding to the old body. After the switch,
make another private edit and assert exact changed result, expected native
actions and zero Rust compile/relink in B. Retain static/Cargo correctness.
Run concurrent worktrees selecting different bodies, then the §8 contention
matrix. Validate Linux, macOS and Windows/MSVC before a desktop portability
claim, including genuine DLL selection. Broader scoped reentry, callbacks,
drop, capabilities and borrow fixtures from §7 follow their own semantics;
none is a prerequisite to trying the first mechanism test or a port gate.

## 10. Decisions for Andrew and explicit limits

1. **Approve revised D025 as a general feature:** three records, declared
   provider selection, declarative owner projections and checked plans,
   including the open witness path. Preserve the full GPUI objective and
   two pinned surfaces; reject changed or uncovered items rather than
   pre-authorizing feature reductions. Approve the new first test and the
   second-module test as independent risk retirement, not release gates.
2. **Approve A (normal Cargo), B (managed fast edits), and static shipping
   where appropriate.** Require zero rustc and no Rust relink on B's warm
   ordinary private-body edit. Zero rustc under unmodified bare Cargo after a
   native edit is **unproven/not delivered as stated**, not known impossible
   in principle. Do not hide A's real invalidation. Dynamic-provider speed
   on static-only targets is infeasible as stated; validate relink or rebuild.
3. **Approve the v0.2/v0.3 freeze split**, keep the independent proof before
   the checker, and settle #10 before v0.4 ABI. Explicit-origin syntax,
   receiver two-phase choice, core/gate approval and D023/D019 boundaries
   stay pending in their own decisions. In-process recovery from abort or
   undefined behavior is infeasible; use isolation, not an ABI status.
4. **Approve matched baselines and provisional GPUI targets (§8)** with
   personal-agent the controlled real consumer and Zed still required.
   Preserve actual native features/tests. Publish failed targets and the
   retained-work floor; don't change the denominator to count a win.
   **Decided:** the targets stay, and each of the three configurations in
   §8 is reported against the matched original, with the standalone
   Rust-facing cost kept visible beside the native and per-consumer
   figures and every miss named by the retained-dependency ledger.
   ≤10% intermediate bytes remains at risk for the standalone Rust-facing
   build: about 170 MiB, against Rust that GPUI's public API alone keeps
   reachable.
   **Sibling crates, decided:** a focused split, feature change, patch or
   replacement at the owner of an immediately relevant dependency is
   allowed if it preserves the promised interface, behaviour and Rust
   type identity and leaves application and test sources alone. Disclose
   it and report results with and without it. For `http_client`, Codex
   measured 11.71 s and 389 MiB for the reexport as it is and 4.78 s and
   151 MiB without `github_download` and its six dependencies (single
   runs), but that module is public: `gpui::http_client::github_download`
   compiles today and Zed's language crate imports it. So the split must
   keep the path (a feature that Zed enables and personal-agent does not,
   or the module moved to a crate reexported in place), and an opt-in
   smaller set is reported separately. This is not licence to port a
   dependency stack: if success depends on a chain of unrelated ports,
   the scope goes back to Andrew.
5. **Approve source crate first, prebuilt separately.** Registry publication
   is conditional on package validation. A Rust consumer with no Rust is
   infeasible, as are portable transparent Rust ABI replacement and runtime
   native calls for Rust const execution. Pure Andlang must remain Rust-free.

## Sources

[decisions]: decisions.md
[issue]: https://github.com/acoliver/andlang/issues/17
[committed]: https://github.com/acoliver/andlang/blob/2f67a222/docs/design/rust-interop.md
[codex-design]: https://github.com/acoliver/andlang/issues/17#issuecomment-7450909134
[codex-cases]: https://github.com/acoliver/andlang/issues/17#issuecomment-7450387958
[andrew]: https://github.com/acoliver/andlang/issues/17#issuecomment-7450154225
[summary]: https://github.com/acoliver/andlang/issues/17#issuecomment-7451198955
[correction]: https://github.com/acoliver/andlang/issues/17#issuecomment-7451622265
[codex-measure]: https://github.com/acoliver/andlang/issues/17#issuecomment-7452385905
[approval]: https://github.com/acoliver/andlang/issues/17#issuecomment-7453910050
[build]: build-architecture.md
[i6]: https://github.com/acoliver/andlang/issues/6
[memchr]: https://docs.rs/memchr/latest/memchr/fn.memchr.html
[sigs-code]: https://github.com/acoliver/andlang/blob/2f67a222/compiler/src/sigs.and#L13-L47
[origins-code]: https://github.com/acoliver/andlang/blob/2f67a222/compiler/src/borrow_types.and#L12-L28
[borrow-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/compiler/src/borrow_views.and#L13-L17
[ir-code]: https://github.com/acoliver/andlang/blob/2f67a222/compiler/src/ir.and#L44-L103
[calls-code]: https://github.com/acoliver/andlang/blob/2f67a222/compiler/src/check_user_calls.and#L23-L87
[ffi-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/compiler/src/typeres.and#L88-L116
[i10]: https://github.com/acoliver/andlang/issues/10
[v02]: ../roadmap/v0.2-plan.md
[i7]: https://github.com/acoliver/andlang/issues/7
[i15]: https://github.com/acoliver/andlang/issues/15
[i16]: https://github.com/acoliver/andlang/issues/16
[i11]: https://github.com/acoliver/andlang/issues/11
[formal]: formal-verification.md
[emit-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/compiler/src/emit_unit.and#L200-L220
[panic-code]: https://github.com/acoliver/andlang/blob/37501b7e2b12ad9d1920ee8d87c29cbe82dd2764/stage0/runtime/andlang_rt.h#L92
[i12]: https://github.com/acoliver/andlang/issues/12
[scripts]: https://doc.rust-lang.org/cargo/reference/build-scripts.html
[features]: https://doc.rust-lang.org/cargo/reference/features.html
[linkage]: https://doc.rust-lang.org/reference/linkage.html
[package]: https://doc.rust-lang.org/cargo/commands/cargo-package.html
[registry]: https://crates.io/policies
[publishing]: https://doc.rust-lang.org/cargo/reference/publishing.html
[pa-root]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/Cargo.toml#L15-L36
[pa-vendor]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/Cargo.toml
[old-manifest]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/Cargo.toml
[zed-root]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/Cargo.toml#L378-L391
[old-element]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/element.rs#L51-L134
[new-element]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/element.rs#L53-L176
[pa-chat]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/chat_view/mod.rs#L299-L327
[old-entities]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/app/entity_map.rs
[new-entities]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app/entity_map.rs
[new-update]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app.rs#L3605-L3617
[new-result]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app.rs#L3668-L3684
[old-guard]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/app.rs#L2490-L2540
[new-guard]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/app.rs#L3922-L3957
[pa-panel]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/main_panel/render.rs#L185-L195
[editor]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/editor/src/element.rs
[selection]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/src/selectable_text.rs#L375-L436
[old-state]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/window.rs#L2861-L2934
[new-take]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/window.rs#L8286-L8308
[pa-render]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/chat_view/render.rs
[old-context]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/app/context.rs
[old-input]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/input.rs
[pa-ime]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/chat_view/ime.rs
[scene]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/scene.rs
[mac-draw]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_macos/src/window.rs#L2252-L2264
[native-views]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_macos/src/window/native_views.rs#L419
[scroll]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/vendor/gpui-selection/src/auto_scroll.rs#L62-L126
[pa-main]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/main_gpui.rs
[old-exec]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui/src/executor.rs
[new-exec]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/src/executor.rs
[scheduler]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/scheduler/src/scheduler.rs#L94-L131
[old-test-macro]: https://github.com/zed-industries/zed/blob/c67328ab2e0d572718575e02ae07db37552e1cbe/crates/gpui_macros/src/test.rs
[new-test-macro]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_macros/src/test.rs
[pa-frame]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/src/ui_gpui/views/main_panel/tests/render_preserves_child_state.rs#L138-L204
[psmux-fork]: https://github.com/acoliver/psmux/blob/cb098c0eb28462f5f3d676cd1f962758a9badcd5/Cargo.toml
[psmux-root]: https://github.com/psmux/psmux/blob/05764f1815e1f8a95e895c36d2aab0bd8e36c774/Cargo.toml
[psmux-cell]: https://github.com/psmux/psmux/blob/05764f1815e1f8a95e895c36d2aab0bd8e36c774/crates/vt100-psmux/src/screen.rs#L1324
[psmux-pty]: https://github.com/psmux/psmux/blob/05764f1815e1f8a95e895c36d2aab0bd8e36c774/crates/portable-pty-psmux/src/lib.rs#L88-L122
[rd-frame]: https://github.com/acoliver/real-disunity/blob/57e96002a6a917d5122fedc7f1c031149d0b47fb/crates/render-scene/src/shadows/frame.rs#L89-L134
[rd-refresh]: https://github.com/acoliver/real-disunity/blob/57e96002a6a917d5122fedc7f1c031149d0b47fb/crates/render-scene/src/shadows/refresh.rs
[rd-pub]: https://github.com/acoliver/real-disunity/blob/57e96002a6a917d5122fedc7f1c031149d0b47fb/crates/render-scene/src/compositor/publication.rs
[rd-submit]: https://github.com/acoliver/real-disunity/blob/57e96002a6a917d5122fedc7f1c031149d0b47fb/crates/render-gpu/src/submission.rs#L441-L509
[rd-policy]: https://github.com/acoliver/real-disunity/blob/57e96002a6a917d5122fedc7f1c031149d0b47fb/dev-docs/quality-gates.md#L39-L57
[i2]: https://github.com/acoliver/andlang/issues/2
[i3]: https://github.com/acoliver/andlang/issues/3
[i4]: https://github.com/acoliver/andlang/issues/4
[i13]: https://github.com/acoliver/andlang/issues/13
[pa-ci]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/.github/workflows/pr-quality-and-e2e.yml
[pa-lock]: https://github.com/acoliver/personal-agent/blob/183601b183847483dd0a43fddab02d0058f2d864/Cargo.lock
[new-manifest]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui/Cargo.toml
[zed-lock]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/Cargo.lock
[platform]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_platform/Cargo.toml
[wgpu]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_wgpu/Cargo.toml
[apple]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/gpui_apple/Cargo.toml
[project]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/project/Cargo.toml
[mermaid]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/mermaid_render/Cargo.toml
[repl]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/repl/Cargo.toml
[editor-manifest]: https://github.com/zed-industries/zed/blob/7c643f4538453dab53a963456a0eed06f12fc8c2/crates/editor/Cargo.toml
