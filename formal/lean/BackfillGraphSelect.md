# GraphSelect: validating named and private access

Base `613b8522a2a37f48561a5deb4823bc64ef835664`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/GraphSelect.v` | `15f35402902ac847d1f84d05113862649f910ead` | `78798dbe70bf4191a25445ad9eac65a03e44683a9fd3b264a2f89905c325d040` |

`validated8_fn` starts with empty names at entry. Stability then ranges over the caller prefix, scope, grants, saved caller and tail. Both returns take exactly the prefix at the frame layout bottom. View return also reconstructs the caller scope and supplies the lock witness. `validated8_certified` checks equal evidence length before pairing, then links the functions and main. These are sufficient conditions for certification.

`privateGraph` avoids a Lean keyword. Rows are left-associated products. The examples distinguish boolean checks from certificates and from runs. The late shared write contradicts safety for every postcondition; the direct read during private access has a wrong trace. Index 2 aborts with the original store and empty trace, while index -1 goes wrong. The two older-validator controls use `GraphLoop.validate7`.

The ordered audit in `port.py` follows `GraphSelectAssumptions.v`, including `shared_protects` after `index_bounds`. It references proofs, not a second set of pairs. The map records manual translation, not machine-checked cross-language equivalence.

Lean-only declarations (equation and type checks): `Core0.GraphSelect.Contracts.validate8_fn_eq`, `Core0.GraphSelect.Contracts.validated8_fn_type`, `Core0.GraphSelect.Contracts.validate8_eq`, `Core0.GraphSelect.Contracts.validated8_certified_type`, `Core0.GraphSelect.Contracts.x_eq`, `Core0.GraphSelect.Contracts.fld_eq`, `Core0.GraphSelect.Contracts.pair_eq`.

Lean-only declarations (equation and type checks): `Core0.GraphSelect.Contracts.F0_eq`, `Core0.GraphSelect.Contracts.store0_eq`, `Core0.GraphSelect.Contracts.lit_eq`, `Core0.GraphSelect.Contracts.graph_eq`, `Core0.GraphSelect.Contracts.named0_eq`, `Core0.GraphSelect.Contracts.shared_eq`, `Core0.GraphSelect.Contracts.shared_rows_eq`.

Lean-only declarations (equation and type checks): `Core0.GraphSelect.Contracts.shared_accepted_type`, `Core0.GraphSelect.Contracts.shared_certified_type`, `Core0.GraphSelect.Contracts.shared_runs_type`, `Core0.GraphSelect.Contracts.shared_late_rejected_type`, `Core0.GraphSelect.Contracts.shared_late_runs_type`, `Core0.GraphSelect.Contracts.shared_late_uncertified_type`, `Core0.GraphSelect.Contracts.shared_needs_names_type`.

Lean-only declarations (equation and type checks): `Core0.GraphSelect.Contracts.shared_at_eq`, `Core0.GraphSelect.Contracts.shared_at_rows_eq`, `Core0.GraphSelect.Contracts.shared_protects_type`, `Core0.GraphSelect.Contracts.writer0_eq`, `Core0.GraphSelect.Contracts.private_eq`, `Core0.GraphSelect.Contracts.private_rows_eq`, `Core0.GraphSelect.Contracts.private_accepted_type`.

Lean-only declarations (equation and type checks): `Core0.GraphSelect.Contracts.private_certified_type`, `Core0.GraphSelect.Contracts.private_runs_type`, `Core0.GraphSelect.Contracts.private_direct_rejected_type`, `Core0.GraphSelect.Contracts.private_direct_runs_type`, `Core0.GraphSelect.Contracts.at_index_eq`, `Core0.GraphSelect.Contracts.index_bounds_type`, `Core0.GraphSelect.Contracts.index_needs_slice4_type`.

## Declaration map

### `Core0.GraphSelect` (35)

```text
Core0.GraphSelect.validate8_fn -> Core0.GraphSelect.validate8_fn
Core0.GraphSelect.validated8_fn -> Core0.GraphSelect.validated8_fn
Core0.GraphSelect.validate8 -> Core0.GraphSelect.validate8
Core0.GraphSelect.validated8_certified -> Core0.GraphSelect.validated8_certified
Core0.GraphSelect.Controls.x -> Core0.GraphSelect.Controls.x
Core0.GraphSelect.Controls.fld -> Core0.GraphSelect.Controls.fld
Core0.GraphSelect.Controls.pair -> Core0.GraphSelect.Controls.pair
Core0.GraphSelect.Controls.F0 -> Core0.GraphSelect.Controls.F0
Core0.GraphSelect.Controls.store0 -> Core0.GraphSelect.Controls.store0
Core0.GraphSelect.Controls.lit -> Core0.GraphSelect.Controls.lit
Core0.GraphSelect.Controls.graph -> Core0.GraphSelect.Controls.graph
Core0.GraphSelect.Controls.named0 -> Core0.GraphSelect.Controls.named0
Core0.GraphSelect.Controls.shared -> Core0.GraphSelect.Controls.shared
Core0.GraphSelect.Controls.shared_rows -> Core0.GraphSelect.Controls.shared_rows
Core0.GraphSelect.Controls.shared_accepted -> Core0.GraphSelect.Controls.shared_accepted
Core0.GraphSelect.Controls.shared_certified -> Core0.GraphSelect.Controls.shared_certified
Core0.GraphSelect.Controls.shared_runs -> Core0.GraphSelect.Controls.shared_runs
Core0.GraphSelect.Controls.shared_late_rejected -> Core0.GraphSelect.Controls.shared_late_rejected
Core0.GraphSelect.Controls.shared_late_runs -> Core0.GraphSelect.Controls.shared_late_runs
Core0.GraphSelect.Controls.shared_late_uncertified -> Core0.GraphSelect.Controls.shared_late_uncertified
Core0.GraphSelect.Controls.shared_needs_names -> Core0.GraphSelect.Controls.shared_needs_names
Core0.GraphSelect.Controls.shared_at -> Core0.GraphSelect.Controls.shared_at
Core0.GraphSelect.Controls.shared_at_rows -> Core0.GraphSelect.Controls.shared_at_rows
Core0.GraphSelect.Controls.shared_protects -> Core0.GraphSelect.Controls.shared_protects
Core0.GraphSelect.Controls.writer0 -> Core0.GraphSelect.Controls.writer0
Core0.GraphSelect.Controls.private -> Core0.GraphSelect.Controls.privateGraph
Core0.GraphSelect.Controls.private_rows -> Core0.GraphSelect.Controls.private_rows
Core0.GraphSelect.Controls.private_accepted -> Core0.GraphSelect.Controls.private_accepted
Core0.GraphSelect.Controls.private_certified -> Core0.GraphSelect.Controls.private_certified
Core0.GraphSelect.Controls.private_runs -> Core0.GraphSelect.Controls.private_runs
Core0.GraphSelect.Controls.private_direct_rejected -> Core0.GraphSelect.Controls.private_direct_rejected
Core0.GraphSelect.Controls.private_direct_runs -> Core0.GraphSelect.Controls.private_direct_runs
Core0.GraphSelect.Controls.at_index -> Core0.GraphSelect.Controls.at_index
Core0.GraphSelect.Controls.index_bounds -> Core0.GraphSelect.Controls.index_bounds
Core0.GraphSelect.Controls.index_needs_slice4 -> Core0.GraphSelect.Controls.index_needs_slice4
```
