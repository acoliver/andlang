# D030 lexer pilot report

[`report.json`](report.json) is generated for the real compiler package from
[`goals.json`](goals.json) and one `ANDC core` dump. The same dump is passed to
all three exporters. Paths in the report are repository-relative. JSON keys
are sorted; functions and rows follow ledger order. There is a final newline.

- `schema`: `andlang-contract-report-v1`.
- `functions`: `owner` (the stable Core declaration identity), `artifact`
  (checked-in generated Rocq file), and `core` (`fresh` for a byte-identical
  export, `differs` otherwise). An exporter refusal is a tool error, not a
  successful comparison. `BytesAtCore.v` references `SameBytesCore.v`
  without serializing the callee. If only the former is fresh, generation
  fails closed rather than attributing its proofs to the changed callee.
- `rows`: `judgment` (`I` for implementation or `A` for adequacy), `status`,
  `function` (the pilot owner, even for sites in a clause helper), `kind`,
  `identity`, and the payload for the status below.
- `source_gaps`: entries with `function`, `kind`, `identity`, `artifact`,
  and `lemma`. The one `loop-invariant` gap records the `bytes_at` invariant
  used by `bytes_at_loop` in [`BytesAtProof.v`](BytesAtProof.v): the language
  cannot yet express it. Its identity is the loop's `sem.desugar.for` site.

## Kinds and identities

| Kind | Judgment | Identity and obligation |
|---|---|---|
| `site-safe` | `I` | The exact quoted Core site identity. Under valid requires, the body does not fault there. |
| `clause-defined` | `I` | The exact Core site identity in a clause helper or in the body's own inline requires. An inline requires must not fault at any well-formed entry with checks on, including entries it rejects. |
| `call-permitted` | `I` | The exact Core call site identity. Where reached in an admitted run, the call does not fail a callee requires. |
| `clause-holds` | `I` | `OWNER ensures.N`, where `N` is the source ordinal. The postcondition holds on return from an admitted entry. |
| `determined` | `A` | `OWNER`. Two results accepted by the linked ensures at the same admitted entry must be equal. |

Every in-scope site and ensures must have exactly one matching ledger row.
The inventory includes linked clause functions, ignores `sem.desugar.panic`
rows, and resolves direct call targets by function ID at the site's block and
offset. It includes a call only when its callee declares a requires. A call
from a helper to such a callee is `call-permitted`, not `clause-defined`. A
function with a linked ensures gets one `determined` row. The ledger assigns
the distinction between body safety and inline requires definedness.

A function-level no-fault theorem covers the relevant sites jointly; the
fragment's stops are not tagged with site identities. The Rocq binding checks
the type of the cited theorem against its generated goal, not a separate
per-site proof or an automatic derivation of the ledger's evidence mapping.

## Status and evidence

The [formal plan](../../docs/roadmap/formal-plan.md#27-one-report-vocabulary)
has the closed status set: `proved`, `refuted`, `weak`, `vacuous`, `uncovered`,
`conditional`, `candidate`, `unknown`, `unsupported`, `tool-error`,
`not-requested`. The pilot uses the following rules:

- Evidence with fresh Core gives `conditional`, with `evidence` entries
  (`goal`, `theorem`) and `premises`, in this order:
  `core-export` (the dump reflects the running Core), `core-fragment`
  (the Rocq fragment models its operations), `str-length` (well-formed
  text fits in `usize`), `usize-64` (the fragment uses 64-bit `usize`;
  its goals say nothing for another width).
  [ObservedCalls.v](ObservedCalls.v) tests `core-export` and `core-fragment`
  together on the results and actual and alternative clause outcomes of
  20 recorded `Lexer.byte_is` and `Lexer.bytes_at` calls; neither premise
  is proved by this finite check.
- Evidence with differing Core gives `not-requested` and a `reason` naming
  the unmatched artifact. An explicit ledger classification is one of
  `not-requested`, `unsupported`, or `unknown`, also with a `reason`.
- `weak` can come only from an observed run. The first qualifying call in
  return order passed requires, returned a result different from the
  alternative, and had every ensures return true for both results. Its
  `witness` contains the observed-call `schema`, `alternative`, `call`,
  `arguments` layout, and `texts` table indexed by that call. The generator
  checks the reported evaluations, not just the interpreter's `weak` flag.
  If no such call is found, all rows remain unchanged; this does not prove
  determination.
  A qualifying call against a `conditional` determination row is a
  contradiction: no report is emitted.

On the real package, all 20 rows are `conditional`. For the inline
`same_bytes` requires site, the full proof covers satisfying entries and
`same_bytes_rejects_requires` covers well-formed entries that violate it
with checks on. In the weakened `bytes_at` replay, that function's
`determined` row becomes `weak`; its other nine rows are `not-requested`
because its export differs from the checked artifact.
The scratch rewrite keeps the existing check-site columns unchanged; an
edit that moved those sites would fail the exact-identity ledger check.

## Regeneration and limits

```sh
python3 formal/pilot/report.py ANDC > formal/pilot/report.json
python3 formal/pilot/report.py ANDC --emit-rocq > formal/pilot/ReportAssumptions.v
python3 formal/pilot/report.py ANDC --check formal/pilot/report.json \
    --check-rocq formal/pilot/ReportAssumptions.v
python3 -B formal/pilot/test_report.py SAVED_CORE_DUMP
```

Use `--package DIR` for a scratch package; add `--observe Lexer.bytes_at
--alternative false --lex FILE` to let the interpreter collect fresh
observations. `--check` and `--check-rocq` compare bytes without modifying
files (exit 1 if stale). Inventory, export and observation errors exit 2;
a contradiction exits 3. `make -C formal check` type-checks and audits the
bindings; the generator itself does not run Rocq.

The report is not a proof of source lowering, dump or interpreter
correctness, a proof for arbitrary packages or target widths, or a general
verification or termination claim. A weak witness establishes only what
happened at one observed entry under the executable clauses.

## Optional inventory and cost measurements

Inspired by [Albite's proof census and size commands](https://github.com/albite-lang/albite/tree/01d1024/bootstrap/src/doctor/checks)
(Spinning Cat Studios, 2.0 beta 3). Run independently from the repository root.

```sh
make -C formal pilot-census ANDC="$PWD/andlang2"
./andlang2 test --error-format=short formal/pilot/census.and
make -C formal pilot-cost
```

The first command compares a new Core export and the generated Rocq
bindings against both checked-in artifacts using the existing D030
report generator. It stops on any difference. The Andlang reader handles
only the generator's canonical sorted, indented v1 layout. Use the Make
target for freshness. A direct run reads the saved snapshot only. It
counts rows by judgment and status, premise occurrences, source gaps and
report bytes. A shared theorem may cover several rows. A gap can overlap
a row. These counts never grant proof credit.

The last command needs Bash and the normal Rocq environment. It times
the existing forced `check-pilot` replay (including compilation, audits,
Make overhead and kernel checking) in seconds on stderr. Record samples
only for exit zero. On success it also lists logical bytes per project
pilot `.vo` and the total. These compiled modules include definitions and
metadata, so their size is only a proxy for proof storage. There is no
solver search here. Missing measurements are unavailable, never zero.
Keep timing and sizes out of `report.json` and all cache keys.
