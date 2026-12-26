# GraphCapture: closure tables and certification

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphCapture.v` | `10cec13a3c7a57d459e92c163f8118e9d654f1c3` | `bac3d48087fb0089b1954a299dc49c1a3e5a10d4ff39417cc1ebf790cf00c4f8` |

`validated9_fn` enters `inv9` through `e8` with empty names. The inherited frame proof handles the decoder. Value and view returns recover the caller prefix for any compatible saved caller and tail. View return also recovers its destination, selection, scope and locks. `validated9_certified` uses equal evidence length before pairing, applies the function proof at each member and links main. The certificate gives an initial invariant closed under decoding. It does not assert termination.

The controls check acceptance, certification and execution separately. `capture_order` tests both names, including the wrong outcome. The slice comparison uses the same rows and `GraphSelect.validate8`. The audit lists the slice comparison before the order example, as in `GraphCaptureAssumptions.v`. These pairs record a manual port, without cross-prover equivalence.

Lean-only declarations (contracts and mutation controls): `Core0.GraphCapture.Mutations.table_recovery`, `Core0.GraphCapture.Mutations.evidence_recovery`, `Core0.GraphCapture.Mutations.write_order`, `Core0.GraphCapture.Mutations.dispatch`, `Core0.GraphCapture.Mutations.wrong_not_certified`.

Lean-only declarations (contracts and mutation controls): `Core0.GraphCapture.Mutations.terminal_traces`, `Core0.GraphCapture.Contracts.validate9_fn_eq`, `Core0.GraphCapture.Contracts.validated9_fn_type`, `Core0.GraphCapture.Contracts.arbitrary_caller`, `Core0.GraphCapture.Contracts.validate9_eq`.

Lean-only declarations (contracts and mutation controls): `Core0.GraphCapture.Contracts.validated9_certified_type`, `Core0.GraphCapture.Contracts.decoder_closed`, `Core0.GraphCapture.Contracts.x_eq`, `Core0.GraphCapture.Contracts.y_eq`, `Core0.GraphCapture.Contracts.F0_eq`.

Lean-only declarations (contracts and mutation controls): `Core0.GraphCapture.Contracts.store0_eq`, `Core0.GraphCapture.Contracts.graph_eq`, `Core0.GraphCapture.Contracts.rows_eq`, `Core0.GraphCapture.Contracts.closure_eq`, `Core0.GraphCapture.Contracts.closure_accepted_type`.

Lean-only declarations (contracts and mutation controls): `Core0.GraphCapture.Contracts.closure_certified_type`, `Core0.GraphCapture.Contracts.closure_runs_type`, `Core0.GraphCapture.Contracts.closure_boundaries_type`, `Core0.GraphCapture.Contracts.pair_closure_eq`, `Core0.GraphCapture.Contracts.capture_order_type`.

Lean-only declarations (contracts and mutation controls): `Core0.GraphCapture.Contracts.closure_needs_slice4b_type`.

## Declaration map

### `Core0.GraphCapture` (18)

```text
Core0.GraphCapture.validate9_fn -> Core0.GraphCapture.validate9_fn
Core0.GraphCapture.validated9_fn -> Core0.GraphCapture.validated9_fn
Core0.GraphCapture.validate9 -> Core0.GraphCapture.validate9
Core0.GraphCapture.validated9_certified -> Core0.GraphCapture.validated9_certified
Core0.GraphCapture.Controls.x -> Core0.GraphCapture.Controls.x
Core0.GraphCapture.Controls.y -> Core0.GraphCapture.Controls.y
Core0.GraphCapture.Controls.F0 -> Core0.GraphCapture.Controls.F0
Core0.GraphCapture.Controls.store0 -> Core0.GraphCapture.Controls.store0
Core0.GraphCapture.Controls.graph -> Core0.GraphCapture.Controls.graph
Core0.GraphCapture.Controls.rows -> Core0.GraphCapture.Controls.rows
Core0.GraphCapture.Controls.closure -> Core0.GraphCapture.Controls.closure
Core0.GraphCapture.Controls.closure_accepted -> Core0.GraphCapture.Controls.closure_accepted
Core0.GraphCapture.Controls.closure_certified -> Core0.GraphCapture.Controls.closure_certified
Core0.GraphCapture.Controls.closure_runs -> Core0.GraphCapture.Controls.closure_runs
Core0.GraphCapture.Controls.closure_boundaries -> Core0.GraphCapture.Controls.closure_boundaries
Core0.GraphCapture.Controls.pair_closure -> Core0.GraphCapture.Controls.pair_closure
Core0.GraphCapture.Controls.capture_order -> Core0.GraphCapture.Controls.capture_order
Core0.GraphCapture.Controls.closure_needs_slice4b -> Core0.GraphCapture.Controls.closure_needs_slice4b
```
