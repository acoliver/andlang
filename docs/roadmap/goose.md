# Milestone proposals for storage and performance

For [#135](https://github.com/acoliver/andlang/issues/135). See
[the design and workload matrix](../design/goose.md) and
[the review rule](../design/goals.md). These are proposed deliverables
and feature acceptance tests. They preserve the v0.2 gates, the D023
boundary and D028's closed v0.9 corpus. The stable Rust operations in
[#129](https://github.com/acoliver/andlang/pull/129) retain priority over
specialized storage and experimental optimization.

| Target | Deliverable | Evidence before exposure |
|---|---|---|
| v0.2 | Use native-width positions, at least 64-bit identities and a zero-storage element tag for append-only arenas and preserve ordinary borrow rules. Review [#136](https://github.com/acoliver/andlang/pull/136) independently. | Native and interpreted runs agree on foreign IDs, retired IDs, growth, iteration and moves. Record freshness and exhaustion as runtime obligations. Keep two-word IDs on x86-64. Measure each target and reject per-arena code. |
| v0.3 | Prototype validated positions and exclusive-end bounds as library types. Compare optional u16 and u32 edge tables against native IDs, including padding and overflow. Define effect summaries for allocation and bounds requirements before freezing D022 interfaces. | Validate empty and same-length foreign views, stale facts and a valid indirect load. Run two-package invalidation and count generic bodies. No solver or new syntax required. |
| v0.4 | Introduce checked destination passing in the LLVM lowering for eligible fresh results. Report residual bounds sites. Enforce requested bounds and allocation audits for the supported subset. | Compare the actual pre-optimization artifact with its site ledger. Include a remaining check in a helper, unresolved dispatch, an allocating drop and a failed construction. Preserve entry checks and normal semantics on the default path. |
| v0.5 | Try stable-address segmented append and scoped scratch allocation in libraries. Connect the existing no-panic obligations to the verification pilot for supported functions. | Hold borrowing conservative. Show cleanup and invalidation at reset. Distinguish a safe checked operation from one with no residual check. Publish verification costs separately. |
| v0.6 | Experiment with typed relative offsets and compact variable-sized sequences of records and enums. Assess effect summaries for workers. | Reject invalid offsets before view construction. Include indexing overhead in measurements. No implicit layout, Send or Sync change. |
| v0.7 | Prototype validated zero-copy reading in an immutable package image. | Include validation time and storage. Exercise version mismatch, truncation, overflow and host buffer lifetime. Track foreign premises. |
| v0.8 | Review image versioning and placement against stable ABI and Rust adapters. | Keep native arena IDs local. Test adapters separately and require an explicit conversion for foreign layouts. |
| 0.9 | Promote only measured features with conformance, costs, diagnostics and precise evidence scope. | Apply existing Rust runtime, Go-class build, Cargo comparison and storage gates. Publish unsupported cases and assumptions. |
| After 0.9 | Revisit constrained copy and blocking guarantees and richer position syntax only with concrete workloads. | Define observable events, cross-package summaries and a negative case first. Keep experimental representations outside the stable default. |

No adoption of whole-program data-stack scheduling, per-call-site
generic expansion, implicit cross-frame returns or weaker aliasing
rules is proposed.
