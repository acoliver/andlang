# GraphScoped correspondence

Base `613b8522a2a37f48561a5deb4823bc64ef835664`

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphScoped.v` | `89be87c4490b74d45c867fb7ca6011c386030254` | `815562bae1a4b12856da8943eb8e3986e047f8d35875dee5e25c8c061e2db1b5` |

The caller has recovered its prefix. A single shared borrow supplies the origin. The same row must contain both the initialized payload and its source at the new slot. The frame proof derives the grants from reservation, keeps enclosing holds and private names, and rules out the fallback place for an unresolved parameter. The access rule still requires the old authorization. Shape alone cannot establish provenance, and this rule does not certify a callee.

## Declaration map

### `Core0.GraphScoped` (32)

```text
Core0.GraphScoped.scoped_result -> Core0.GraphScoped.ScopedResult
  constructors: ScopedResult=mk
  fields: payload=payload derives=derives
Core0.GraphScoped.single_origin -> Core0.GraphScoped.single_origin
Core0.GraphScoped.bind_scoped -> Core0.GraphScoped.bind_scoped
Core0.GraphScoped.scoped_row -> Core0.GraphScoped.ScopedRow
Core0.GraphScoped.scoped_cont -> Core0.GraphScoped.scoped_cont
Core0.GraphScoped.scoped_cont_in -> Core0.GraphScoped.scoped_cont_in
Core0.GraphScoped.append_payload -> Core0.GraphScoped.append_payload
Core0.GraphScoped.scoped_back_single -> Core0.GraphScoped.scoped_back_single
Core0.GraphScoped.scoped_back_frame -> Core0.GraphScoped.scoped_back_frame
Core0.GraphScoped.scoped_access -> Core0.GraphScoped.scoped_access
Core0.GraphScoped.scoped_move -> Core0.GraphScoped.scoped_move
Core0.GraphScoped.Controls.ps -> Core0.GraphScoped.Controls.ps
Core0.GraphScoped.Controls.pair -> Core0.GraphScoped.Controls.pair
Core0.GraphScoped.Controls.field_source -> Core0.GraphScoped.Controls.field_source
Core0.GraphScoped.Controls.plans -> Core0.GraphScoped.Controls.plans
Core0.GraphScoped.Controls.G -> Core0.GraphScoped.Controls.G
Core0.GraphScoped.Controls.next -> Core0.GraphScoped.Controls.next
Core0.GraphScoped.Controls.check -> Core0.GraphScoped.Controls.check
Core0.GraphScoped.Controls.accepts -> Core0.GraphScoped.Controls.accepts
Core0.GraphScoped.Controls.cannot_mix_rows -> Core0.GraphScoped.Controls.cannot_mix_rows
Core0.GraphScoped.Controls.needs_initialized_result -> Core0.GraphScoped.Controls.needs_initialized_result
Core0.GraphScoped.Controls.restricted -> Core0.GraphScoped.Controls.restricted
Core0.GraphScoped.Controls.layout1 -> Core0.GraphScoped.Controls.layout1
Core0.GraphScoped.Controls.outer -> Core0.GraphScoped.Controls.outer
Core0.GraphScoped.Controls.args -> Core0.GraphScoped.Controls.args
Core0.GraphScoped.Controls.M -> Core0.GraphScoped.Controls.M
Core0.GraphScoped.Controls.v -> Core0.GraphScoped.Controls.v
Core0.GraphScoped.Controls.handoff -> Core0.GraphScoped.Controls.handoff
Core0.GraphScoped.Controls.malformed -> Core0.GraphScoped.Controls.malformed
Core0.GraphScoped.Controls.exclusion -> Core0.GraphScoped.Controls.exclusion
Core0.GraphScoped.Controls.checked_frame -> Core0.GraphScoped.Controls.checked_frame
Core0.GraphScoped.Controls.delegated -> Core0.GraphScoped.Controls.delegated
```

## Supporting proofs

Lean-only declarations:
- `Core0.GraphScoped.Controls.recovery`
- `Core0.GraphScoped.Contracts.single_equation`
- `Core0.GraphScoped.Contracts.binding`
- `Core0.GraphScoped.Contracts.continuation`
- `Core0.GraphScoped.Contracts.scoped_cont_in_type`
- `Core0.GraphScoped.Contracts.append_payload_type`
- `Core0.GraphScoped.Contracts.scoped_back_single_type`
- `Core0.GraphScoped.Contracts.scoped_back_frame_type`
- `Core0.GraphScoped.Contracts.scoped_access_type`
- `Core0.GraphScoped.Contracts.scoped_move_type`
- `Core0.GraphScoped.Contracts.accepts_type`
- `Core0.GraphScoped.Contracts.cannot_mix_rows_type`
- `Core0.GraphScoped.Contracts.needs_initialized_result_type`
- `Core0.GraphScoped.Contracts.restricted_type`
- `Core0.GraphScoped.Contracts.handoff_type`
- `Core0.GraphScoped.Contracts.malformed_type`
- `Core0.GraphScoped.Contracts.exclusion_type`
- `Core0.GraphScoped.Contracts.checked_frame_type`
- `Core0.GraphScoped.Contracts.delegated_type`
- `Core0.GraphScoped.Contracts.recovery_type`
