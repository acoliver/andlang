# Decision checklist

Use this checklist for every language feature, standard library API and
compiler design decision. Record the answers in the pull request or in
[`decisions.md`](decisions.md). A "no" is not automatically fatal, but it must
be justified against the goals in [`goals.md`](goals.md).

## Formal semantics and user programs (D023, D028)

- [ ] Where is the feature's meaning defined independently of its
      implementation? Include failure paths, cleanup and observable effects.
- [ ] What can a caller specify and prove about code using the feature?
      Can the caller rely on a contract without reading the callee's body?
- [ ] Which properties have checked evidence? Name the assumptions,
      unsupported cases and remaining obligations in the
      [coverage plan](../roadmap/formal-plan.md).
- [ ] Would weakening a contract or one of its helpers change a protected
      requirement? Which callers and proofs would need checking again?
- [ ] For a library change, which requirements, contracts and proofs
      cover every affected implementation? Record open obligations in
      the [library inventory](../roadmap/formal-plan.md#standard-library-proofs-before-10)
      during development. All must be discharged before 1.0.
- [ ] Does the [verification workflow](../verification.md) keep ordinary
      builds independent of proof tools and runtime costs?

## Proposed feature cost review (#135)

Use the [feature cost rule](goals.md) for both library and compiler
changes. A design PR can name the experiment. Before promotion record
the evidence and disposition. Do not waive the existing gates.

- [ ] Compare the baseline, feature enabled and unused feature on matched
      workloads. Include run time, memory, cold build, private edit,
      check time, cache growth and affected packages.
- [ ] For extra specialization, compare shared and specialized versions.
      Count actual instances, build and runtime costs, bytes and cache
      invalidations. Which measured result warrants the extra code?
- [ ] Show that runtime lengths, owner IDs and callback identities alone
      create no additional generic bodies in development.
- [ ] Check that ordinary compilation invokes no solver or proof replay.
      Test absent and stale evidence, safe fallback, independent audit
      caching and rejection of an unmet strict requirement.
- [ ] Name the experiment that would cause deferral. See the
      [workload matrix](goose.md) for examples.

## 1. Build speed and caching (G3)

- [ ] Can a change to a function body be made without changing any
      interface that downstream code depends on?
- [ ] Can the feature be type-checked one function at a time, in parallel?
- [ ] Can names be resolved from the parsed source alone, without running
      code or expanding macros first?
- [ ] Does it avoid creating new build variants of dependencies (like Cargo
      features do)?
- [ ] Is its output deterministic and independent of file paths, time and
      machine, so it can be content-addressed and shared?
- [ ] Does it avoid multiplying generic instantiations (for example, by
      creating a new type per closure or per call site)?
- [ ] If it runs code at compile time, is that code interpreted and bounded,
      not a separately compiled program?

## 2. Runtime performance (G2)

- [ ] Is every cost visible in the source: allocation, reference counting,
      copying, dynamic dispatch, bounds checks that cannot be removed?
- [ ] Can the optimizer reduce it to what hand-written C would do?
- [ ] Does it avoid requiring unwinding, a runtime, or a GC?
- [ ] Does it keep values inline by default?
- [ ] Is there a benchmark in the performance suite that would catch a
      regression it causes?

## 3. Safety (G1)

- [ ] Is it sound in safe code? If not, is it confined to `unsafe`?
- [ ] Does it introduce any undefined behavior? If so, is it listed in the
      spec's undefined behavior section and reachable only from `unsafe`?
- [ ] Does it preserve deterministic destruction?
- [ ] Does it keep reference counting explicit?

## 4. LLM and human readability (G4)

- [ ] Would a model trained on Rust, Swift, Go or TypeScript guess the
      meaning correctly?
- [ ] Is it parseable without type information or name resolution?
- [ ] Is there exactly one obvious way to write it?
- [ ] Can its errors be reported with a stable code, a precise span and a
      machine-applicable fix?
- [ ] Does it fit in the core spec's token budget, or does it belong in the
      full profile only?

## 5. Interop and ABI (G5)

- [ ] Does it map cleanly across the C ABI boundary, or is there a clear rule
      for what happens at the boundary?
- [ ] Does it block a future opt-in stable ABI (`@stable`, witness tables,
      resilient layout)?
- [ ] Does it work when compiled to WASM?
- [ ] Does it work when the program is a library loaded by Python, Node or
      Bun rather than an executable?

## 6. Self-hosting and implementation cost (G6)

- [ ] Can the current bootstrap seed build the self-hosted compiler after
      this change? Which compatibility checks apply during the v0.2
      bootstrap transition?
- [ ] Does it need a backend capability beyond portable C11?

## 7. Evolution

- [ ] Can it be added later without breaking existing code?
- [ ] If it is a default, could the default be changed in a future edition?
- [ ] Is there a conformance test for it, referenced by spec label?
