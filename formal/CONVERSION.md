# Lean and Z3 conversion

Only `research/lean-z3-conversion` receives this work. Upstream flows from
`main` into this branch. Keep the 0.2 compiler, release checks and Rocq
reference working unchanged. Do not publish these changes to main.

## Historical backfill: partial result (compiler-3, #268)

Status on 2026-12-23: **partial**. #268 stays open. The counts for
2027-01-01 are in the [next section](#counts-on-2027-01-01). Later
sections keep the counts of their own dates. The backfill is
not complete through any SHA. This section covers historical work
through `7454445e`. The converter's synchronization record and
earlier history follow it unchanged.

| Reference | SHA |
| --- | --- |
| Agreed start, `main` | `7454445e3151b590c0cdc0de87cd08564b36e027` |
| Agreed start, pilot | `6f3bc120d03b4c33edf78c297dc752d9d32fafc3` |
| Agreed start, conversion | `61a9b10470dc3842175d9856a4e27f0c0ae70f35` |
| Reconciled upstream `main` | `b872a3f63bd669316a7b92c881af9e17ff0f144a` |
| Reconciled conversion merge | `db92072f827ad5c97a99c6a5a519ba1e98d77113` |
| Tested proof candidate | `2b3ff4c3dcb71638ab031e79e4c6fe055c143d27` |

The candidate is on `compiler-3/268-backfill`, three commits above
`db92072f`: `605ae223` (pin Lean for temporary graph replays),
`38bdb9cb` (Core1 and Core2 backfill) and `2b3ff4c3` (inventory
checks). It leaves the converter's pin ledger and new-delta
evidence files as they were at `db92072f`. The next commit,
`dbb60420`, corrects the inventory tooling. The candidate results
below do not include that correction or the later
[follow-up](#follow-up-on-4d858d67).

### Counts on 2027-01-01

`port.py --require-all` now exits 0. Every audit command and member has
a Lean target. The backfill is still partial, because 2,583 Rocq
declarations have no recorded pair.

| Inventory measure | Count |
| --- | --- |
| `Print Assumptions` commands, mapped; pending | 110; 0 |
| Audit members, mapped; unmapped | 756; 0 |
| Claim occurrences, mapped (of 835) | 835 |
| Rocq declaration rows, explicitly paired (of 6,171) | 3,588 |
| Rocq declaration rows without a pair | 2,583 |
| Required replay names | 3,161 |
| Replay names without any mapping, unclassified | 34 |

The inventory and `debit_delta.py --pins-only` ran after the merge of
`88c5c82c`. The `lean`, `solver` and `compare` modes ran before it, on
the proof and runner files committed in `a3063fc7`. That merge added the
debit pilots, their replay script, a workflow and a ledger section. It
changed no compiler source and no file those three modes had checked.

| Check | Result |
| --- | --- |
| `verify-conversion.sh inventory` | exit 0; 179 tests and the baseline |
| `verify-conversion.sh lean` | exit 0; 19,013 declarations and 8,261 theorem constants replayed; all negative controls rejected |
| `verify-conversion.sh solver` | exit 0; bounded diagnostics, no proof credit |
| `verify-conversion.sh compare` | exit 0; 330 MIR verdicts replayed (158 accepted, 172 refused), 66 exports without graphs |
| `debit_delta.py --pins-only` | exit 0; 26 blob identities |

`angle`, `pins` and the other separate modes were not run for these
counts.

The MIR manifest has the same 396 sources and the same expected graph
verdicts as before. 54 cases changed in location, operation or source
verdict. The source checker's answer changed in 14 of them:

- Nine `for` loops that free the list they read are now refused, after
  `7aa8859a`.
- Three guard programs are now accepted, after `e03fd657`, and two view
  programs, after `4fafa1e1`.

`check` accepts eight programs whose graphs the validator refuses. The
source tests list the five new ones as legal and pending.

### What the candidate adds

- A [first batch](lean/Backfill.md) that gives separate names to
  54 theorems Lean had already proved in grouped form, from
  Adequacy and Determination. It adds no new mathematical claim
  and has no declaration map.
- [Core1](lean/BackfillCore1.md): Lean counterparts for 161 named
  declarations, with 63 theorem replay roots.
- [Core2](lean/BackfillCore2.md): counterparts for 130 named
  declarations, with 50 theorem replay roots.
- [Declaration and input checks](coverage-baseline.md), and two
  approved exclusions, `theories/OgRefUnreachedBad.v` and
  `oracle/og_ref_unreached_bad.and`. The approval is technical
  scope concurrence. Neither file counts as ported or proved.

The Core1 and Core2 correspondence was checked by reading both
sources. No tool proves that the statements mean the same, and the
proofs say nothing about the compiler, interpreter or `.and`
source.

### Candidate results at `2b3ff4c3`

These ran in a clean checkout with a compiler built from that
commit. The checkout had no tracked or untracked changes afterward.

| Check | Result |
| --- | --- |
| Stage0 build, self-hosted build, `check compiler` | exit 0 |
| `make -C formal check` | exit 0; 110 reports of `Closed under the global context`; independent Rocq kernel replay passed |
| `verify-conversion.sh all` | exit 0 for its implemented scope |
| `verify-conversion.sh angle` | **exit 1**; 12 cases, 10 kernel replayed, 2 without graphs |
| `port.py --require-all` | **exit 1** |

Within `all`:

- All 67 entries in `lean/inputs.sha256` matched. Compiler exports
  and observed calls matched the checked-in copies.
- Lean replay covered 9,234 declarations and 3,272 theorem
  constants, including generated lemmas. The coverage map lists
  331 required replay names. Transitive assumptions were
  `propext`, `Quot.sound` and `Classical.choice`.
- Six negative controls and the same-name weakenings of
  `core1_safety` and `core2_safety` were rejected.
- Lean and Rocq agreed on 248 graphs, 9,632 rows and 48,605 slot
  readiness checks. `validate11` matched 248 Rocq verdicts
  (113 accepted, 135 refused) and both join controls. There were
  39 rejection locations across 38 graphs.
- Eleven MIR groups replayed 313 verdicts (147 accepted, 166
  refused). The same groups reported 61 unsupported exports with
  no graph.
- The foreign-call check had 36 cases and 27 graphs, with none
  pending kernel replay. Provider obligations remain
  undischarged.
- The example transfer reported 365 equalities in 298 of 489
  example statements from 59 modules.
- Z3 results are bounded diagnostics and receive no proof credit.

Inventory counts measured on this candidate:

| Measure | Count |
| --- | --- |
| Manifest sources; audit files | 470; 92 |
| `Print Assumptions` commands, mapped; pending | 37; 73 (of 110) |
| Audit members, mapped; unmapped | 72; 684 (of 756) |
| Rocq declaration rows, explicitly paired | 291 (of 6,171) |
| Replay names without any mapping | 160 (of 331) |

An unpaired row may still have a Lean counterpart, as in the first
batch, but the map does not yet record it. A mapping is a name
correspondence and does not measure proof parity. The older counts
of 35 mapped and 75 pending, including those under
[Work remaining](#work-remaining), describe the tree before this
backfill.

### Reproduce the candidate

Use Lean 4.10.0 (`c375e19f6b65`) with Lake, Rocq 9.3.1 (OCaml
5.5.2), Z3 CLI and Python bindings 4.14.0, Python 3.15.0, the
repository's Rust 1.100.1 pin, a C compiler and GNU Make. The
recorded host was Darwin arm64 with Apple clang 17.0.0. Run from
the root of a clean checkout of the candidate:

```sh
unset RUSTUP_TOOLCHAIN CARGO_TARGET_DIR
export ELAN_TOOLCHAIN=leanprover/lean4:v4.10.0 PYTHONDONTWRITEBYTECODE=1
export ANDLANG_STD_DIR="$PWD/stage0/std" ANDLANG_RUNTIME_DIR="$PWD/stage0/runtime"
work=$(mktemp -d)
export ANDC="$work/andlang" ANDLANG_CACHE_DIR="$work/cache"
cargo build --release --locked
target/release/andlang build --release compiler -o "$ANDC"
"$ANDC" check --error-format=short compiler
make -C formal check
sh formal/verify-conversion.sh all
sh formal/verify-conversion.sh angle --evidence "$work/angle.tsv"  # exits 1
python3 -B formal/port.py --require-all                           # exits 1
python3 -B formal/coverage_refs.py "$work/lean-refs.json"
python3 -B formal/port_coverage.py --rocq-globs formal \
  --lean-refs "$work/lean-refs.json" --output "$work/coverage-map.json"
```

Set both `ANDLANG_*_DIR` variables. An earlier `all` run at this
commit exited 1 without them because a check that runs from a
temporary directory could not read `stage0/std/prelude.and`.

After the inventory corrections, a clean build at
`dbb604203baa079b36683de29e783a6de8cc451f` reproduced these results.
The 97 inventory tests passed, the baseline matched after the build,
and the map had references from both systems for all 291 pairs.
The separate `angle` and `--require-all` checks still exited 1.
The hashes below refer to the earlier candidate `2b3ff4c3`.

SHA-256 of inputs and the built compiler at the candidate:

| File | SHA-256 |
| --- | --- |
| `formal/lean/inputs.sha256` | `f476e8467dbaff0ae8583799ce501ec5ada13e3110230a7a1812734e4848b088` |
| `formal/coverage-baseline.json` | `d5e78973a86f5ac3c81ce121c25666fc167d98d5b2469509673982fb54a31a4c` |
| `formal/lean/lake-manifest.json` | `0c84f7a486feaac6ff2528b827355a01bd5500330c1554f9d1104592327c9eaf` |
| `formal/lean/lean-toolchain` | `f3ea78fdd417d39483583b721709727c225eeea0c0e9d29283de43f577411095` |
| `formal/_CoqProject` | `b90c874097be139888a7f90187afbe89d0b3bcd26e94754677cc462b52cf73a8` |
| `bootstrap/andlang.c` | `942150c1493f095da0855598f121d10840953265ae79914e8d640953cd425810` |
| built compiler | `af22415703823386f5559dc7159867d778bbb4bc17024cfe4fcd13fe2cdd9b9b` |

The logs are retained outside the repository. Their SHA-256
values are:

| Log | SHA-256 |
| --- | --- |
| `run2-make-check.log` | `950d3ba70affb64997987f312d4c9dd85f8989206b7d920aa8a04ecb433c6a83` |
| `run2-verify-all.log` | `9d43b91dc1e19a2c29e8d5864f955811326918f670cdf0dab4241776b7aa65b5` |
| `angle.log` | `0bf9fd69db8d8f5a3af3351e164709c2357b8c238be8a4acb0d376b8ce1eae01` |
| `require-all.log` | `cc10378d7e5b7d973889bdbe4010382fca07babeda0f745e45ab00ddffb4a3a2` |

The candidate run did not include the `pins`, `angle-package`,
`std-angle`, `host` or `blockers` modes, or `cargo test`.

### Follow-up on `4d858d67`

These changes sit on top of `4d858d67`. They are separate evidence
from the candidate results above.

- [Argument loans](lean/BackfillArguments.md): counterparts for all
  69 named declarations in `ArgumentLoan.v`, `ArgumentArity.v`,
  `NestedTake.v` and `ArgumentThird.v`, with 38 theorem replay
  roots, 37 more mapped audit members in four commands, and
  statement contracts for six roots.
- [Universe levels](lean/BackfillCore1.md#universe-levels): the six
  Core1 helpers that were fixed at level 0 now take any `Type`
  level. `Pilot.BackfillUniverses` fails the build if that is
  undone. `Prop` instances and a larger domain for `F` are still
  missing.
- [Core0 wrappers](lean/Backfill.md): `carrier`, `erased` and `bit`
  now take `Sort u`, so they accept a larger universe or a
  proposition as the Rocq definitions do. `Core0.carrier True` is a
  `Prop`, while Rocq rejects `(carrier True : Prop)`. This does not
  widen tree payloads or the domain of `F`.
- [Adequacy rejections](lean/Backfill.md#rejected-statements):
  `negative.sh` now carries the four `Fail Definition` checks. Each
  rejects one term at one type.
- [Audit claims](coverage-baseline.md#audit-claims): the inventory
  reads audits outside `*Assumptions.v` files, expands imported
  tuples into qualified claims and pins each claim and its targets
  in the baseline. A declaration pair and an audit target must
  agree.
- [Imported leaf mappings](coverage-baseline.md#imported-leaf-mappings):
  `port.LEAVES` can give a target to a claim inside an imported
  tuple, so `--require-all` can pass once every claim has one. A
  tuple, or a declaration whose `:=` body only names another,
  cannot take a target. The table is empty.
- [Retirement records](coverage-baseline.md#retirements) are checked
  against Git history. Use a full clone (CI fetch depth 0).
- The temporary replay test in `transfer/test_suite.py` now checks
  the pinned Lean version and the exact false verdict diagnostic.

All 83 imported occurrences (75 `Example` declarations in four
tuple members) remain unmapped. No proof was added for them. The
inventory reads text and does not compare statements. A mapped
target without a declaration pair lacks that cross-check.

The first run used a copy of the changes over `4d858d67` and the
compiler built at `dbb60420`. A fresh full clone detached at
`458f8a6f02a289d914ee76b7a1bda4150f0b4b85` reproduced the results
below. The tree was clean before and after. Follow the build commands
above at this commit with Rocq 9.3.1, Lean 4.10.0 and Z3 4.14.0
(CLI and Python). The rebuilt compiler passed `check compiler`.
Its SHA-256 for this run was
`581aaa1d5175d2c647fa5acdd377e2b808183181219912a30127a4622fc6b7b4`.
Rebuilds on macOS produced different binary hashes despite identical
generated `main.c`. The hash identifies the tested binary only.

`sh formal/verify-conversion.sh all` exited 0 for the implemented
scope. Run `angle` and `port.py --require-all` separately. Both
still exit 1. The [Rocq CI run](https://github.com/acoliver/andlang/actions/runs/51300410084)
does not run the local Lean or solver checks.

The base for the `458f8a6f` run included main through `b872a3f6`.
`python3 -B formal/port.py --since b872a3f6 --through 64fafeb8 --pending`
and `git diff -M --name-status b872a3f6 64fafeb8` showed compiler,
test and roadmap changes, no `formal/` edits. The converter owns
that interval through `64fafeb841b24253921552b57ca0f31c03547455`.
The results below do not cover that compiler.

| Check | Result on 2026-12-23 |
| --- | --- |
| `make -C formal check` | exit 0; 110 reports of `Closed under the global context`; independent Rocq kernel replay passed |
| `verify-conversion.sh inventory` | exit 0; 136 tests and the reviewed baseline |
| `verify-conversion.sh lean` | exit 0; 9,325 declarations and 3,318 theorem constants replayed; `propext`, `Quot.sound`, `Classical.choice`; all negative controls rejected |
| `verify-conversion.sh solver` | exit 0; bounded diagnostics, no proof credit |
| `verify-conversion.sh compare` | exit 0; see below |
| `verify-conversion.sh angle` | **exit 1**; 12 cases, 10 kernel replayed, 2 without graphs |
| Linked map with fresh Rocq and Lean references | exit 0; references from both systems for all 360 pairs |
| `port.py --require-all` | **exit 1** |

The `compare` mode agreed on 248 graphs, 9,632 rows and 48,605 slot
readiness checks, matched `validate11` on 248 Rocq verdicts (113
accepted, 135 refused) and both join controls, replayed 313 MIR
verdicts (147 accepted, 166 refused, 61 unsupported exports), ran
36 foreign-call cases with 27 graphs, and reported 365 equalities
in 298 of 489 example statements from 59 modules.

| Inventory measure | Candidate | Follow-up |
| --- | --- | --- |
| `Print Assumptions` commands, mapped; pending | 37; 73 | 41; 69 |
| Audit members, mapped; unmapped | 72; 684 | 109; 647 |
| Claim occurrences, mapped (of 835) | not measured | 109 |
| Unique claims, mapped (of 809) | not measured | 101 |
| Unique mapped claims without a declaration pair | not measured | 62 |
| Rocq declaration rows, explicitly paired (of 6,171) | 291 | 360 |
| Rocq declaration rows without a pair | 5,880 | 5,811 |
| Required replay names | 331 | 369 |
| Replay names without any mapping | 160 | 160 |

The follow-up did not run the `pins`, `angle-package`, `std-angle`,
`host` or `blockers` modes, `cargo test` or the historical tail
replay.

### Historical tail graph replay, a separate run

This run is not part of the candidate results. It used the
conversion sources at `61a9b104` with the Lean pin later committed
in `605ae223`, and replayed the 86 new or changed graphs of the
`f8b44330` delta recorded below as pending at that time.

All 86 replayed with the pinned Lean: 49 true and 37 false
verdicts. The run completed 84 of 86 pin expectations and **exited
1**. These two `IllegalHole` rows have rejecting graphs while the
source checker accepts the program:

- `scoped_jb_f_guard_wipes_beside` (source
  `be2f09746c9d1fa833919f6aad9029c2c3b29c52bdf0b4e736d6f8543b578ae6`)
- `scoped_tl_f_map_skip_insert_in_body` (source
  `16860bb0f1fde0764815a510feef62d3aebf67f3507dac9d2c57e963afcdc1eb`)

To reproduce, build a native compiler from `f8b44330` from its C
bootstrap. Then, in a disposable clean checkout of `61a9b104`:

```sh
git checkout 605ae223 -- formal/lean/transfer/suite.py
make -C formal -j4 dev
export ANDLANG_STD_DIR=/absolute/path/to/f8b44330/stage0/std
export ANDLANG_RUNTIME_DIR=/absolute/path/to/f8b44330/stage0/runtime
ANDC=/absolute/path/to/f8b44330/andc python3 -B \
  formal/lean/transfer/gate3_tail_delta.py --jobs 4 \
  --replay formal/lean/transfer/gate3_tail_pin_delta.json
```

`rocq` and `lean` must be on `PATH`. Check all 86 verdicts and both
names above. Exit 1 alone can also mean that the compiler failed to
find the prelude. The retained compiler and a fresh C-bootstrap build
of `f8b44330` both reproduced 84 verified pins and the two disagreements
at PCs 40 and 31, respectively. The fresh binary's SHA-256 was
`5bd4be2561f8c03e0cf0f3dc8dc90670c5d710527886c343351102f96b3420c9`.
The original log, `16c-tail-replay-f8.log`, has SHA-256
`5f0d6a0d2f4c1841829c4b246bcf2278815445db206da7b64367cfbfdf97de03`.
It does not record the compiler's hash; the `f8b44330` build used
for the pin delta was
`a652080c4f3adbf3525a05872058a9cecd1af4431d4bc65a18441ce317ba80e8`.
The delta JSON is
`7ff4235a960b4bdb4131c3a8e3d6e274832cf4f08d746aa19ffd24de77f2bb32`.
Without the Lean pin, temporary replays picked a newer default
toolchain and failed at `rfl`.

The 86 source digests and pin expectations still match the
candidate tree. Their graphs were not emitted again with the
candidate compiler, so this replay is historical evidence only.

### Reconciliation with the interpreter group

The [converter](https://github.com/acoliver/andlang/issues/268#issuecomment-7988113636)
merged main `64fafeb841b24253921552b57ca0f31c03547455` into
`b2e5b0c4c17d58e9032e16edf27f03a2a4aa0c7f`. Compiler-3 merged that
conversion tip into the topic after testing `eb186c8898d38caf0a4147db1eb9f68a6caf000e`.
The pre-merge results above do not cover the interpreter group.

Comparing the historical tail's `after` rows by name against
`lean/transfer/pin_evidence.tsv` at `db92072f` and `b2e5b0c4` gives
174 matching source hashes and 86 matching source and graph hash
pairs at each tip. Of the other 88, seven gained graphs in the
named scoped-call work and 81 still lack graphs. The hash comparison
does not replay any graph or change the two `IllegalHole` results.
The converter retains the new delta and its replay ledger. Keep
the dangling pointer fixture check-only.

The [#267 examples](https://github.com/acoliver/andlang/issues/267#issuecomment-7974611139)
cover payment adequacy and generated input staleness.

### Open items and owners

| Gap | Last checked | Blocker or decision | Owner; next step |
| --- | --- | --- | --- |
| 69 audit commands, 647 members and most declaration pairs | follow-up | Ports and proofs not done or not recorded | compiler-3; work from `port.py --pending` in dependency order |
| 83 imported tuple occurrences, 75 declarations | follow-up | No Lean target; a mapping path exists but proves nothing | compiler-3; port and replay each claim, then add it to `port.LEAVES` |
| Validation implies certification for the graph validator | `2b3ff4c3` | Lean proof still open | compiler-3; port the Rocq statement, then prove it |
| Six Core1 helpers lack Rocq's `Prop` instances; tree `F` has domain `Type`; `related*` lemmas in `Pilot.Memory` stay at level 0 | follow-up | Lean `List` and `Type u` exclude `Prop`; the rest is not attempted | compiler-3; see [universe levels](lean/BackfillCore1.md#universe-levels) |
| `NestedLoans.v` and `OriginOrder.v` | historical progress below | OriginOrder now has a Lean counterpart; NestedLoans and its complete graph/origin dependencies remain incomplete | compiler-3; continue the loan work from [loan obligations](lean/BackfillArguments.md#remaining-loan-obligations) |
| Index, Effects, Panics and Live declarations | historical progress below | Name maps and Lean proofs do not establish cross-assistant equivalence | compiler-3; review statement contracts and source correspondence |
| Statement contracts cover only both safety theorems, six Core1 helpers and six argument loan roots among the backfill proofs for Core1, Core2 and loans | follow-up | Other same-name changes depend on baseline review | compiler-3; review and extend contracts |
| Two `IllegalHole` rows above | historical run | Source checker accepts them; checker is outside this research change | compiler lead decision; rerun the tail recipe after a fix |
| `angle_id_call` and `angle_index_generic` | `eb186c88` | Graph emitter does not support these generic definitions | emitter owner to be agreed; rerun `angle` |
| Five or-pattern destructor cases | recorded at `7454445e` | Graph emitter refuses them; destructor correspondence unproved | owner to be agreed; see the evidence below |
| 56 new-delta graphs (53 pins, three path variants) | `db92072f` | Independent replay still pending in the converter's record | **converter**; run the new-delta replay commands below, with the Lean pin |

The issue's full-baseline, map, replay and failure-control
acceptance criteria remain open until these gaps and the
declaration-level review are closed. Compiler-3 owns the historical
Rocq-to-Lean ports and their source maps. The converter owns the
upstream synchronization, new-delta pin ledger and independent graph
replays. Next, compiler-3 will finish remaining historical ports and
review statements against their Rocq sources. At integration, fetch
the conversion tip again, preserve both histories, and carry replay
credit only where source and graph hashes both match. This entry
does not change the Rocq release gates or claim equivalence between
the two proof systems.

### Historical backfill progress on this checkout

This is a partial historical batch, not a completed conversion through
a new SHA. It adds the Lean sources and maps listed below to the earlier
pilot, Core0, Core1 and Core2 work. The maps check names, kinds, source
pins and listed constructors or fields. They do not establish that Rocq
and Lean statements or proofs are equivalent.

- [Core0 wrappers and examples](lean/Backfill.md) generalize `carrier`,
  `erased` and `bit` to `Sort u`, and add the Adequacy and Determination
  theorem-name batch. `Core0.carrier True` inhabits `Prop`; this does not
  generalize tree payloads or the domain of `F`.
- [Effects](lean/BackfillEffects.md) maps all 23 declarations. Nine proof
  roots are replayed, and statement contracts check those signatures.
  Its continuation index accepts `Sort u`, including the stated `Prop`
  checks. Other Core0/Core1/Core2 carriers remain as previously defined.
- [Index](lean/BackfillIndex.md) maps 18 declarations in `Index.v` and 29
  in `IndexSoundness.v`; [Index examples](lean/BackfillIndexExamples.md)
  maps 33 declarations in `IndexExamples.v`. The soundness port includes
  `index_guarantees`, and the example fixtures are shared with Panics.
- [OriginOrder](lean/BackfillOriginOrder.md) maps all 21 declarations.
  Five audit members have Lean targets; its statement module checks five
  audited propositions and two unsafe-transfer examples.
- [Panics](lean/BackfillPanics.md) maps all 30 declarations, including
  seven lemmas or theorems and eight examples. Its two assumptions-audit
  members map to `abortSafety` and `panicExact`.
- [Live](lean/BackfillLive.md) maps all 13 declarations and has three
  required theorem roots: `maskExact`, `projection` and `erasedLast`.

The actual coverage map for this checkout reports 470 manifest sources,
92 audit files, 110 audit commands (44 mapped, 66 pending), and 756 audit
members (123 mapped, 633 unmapped). It reports 6,171 Rocq declarations,
1,004 explicit pairs and 5,167 declarations without a pair. Its 595
required replay roots include 65 with no mapping. Counts are inventory
facts, not proof parity. The audit members, declaration pairs and replay
roots overlap; do not add their counts together.

The baseline review found 959 changes: 226 replay roots added, 644
correspondence records added, 35 audit-claim records changed, 27 files
added and 27 file digests changed. These changes correspond to the new
backfill modules, maps, replay roots, audited mappings, and the baseline
and inventory tooling work already present in this checkout. No pin or
retirement record changed. The baseline was regenerated after reviewing
these categories and confirming the counts against the generated map.

On this checkout, run the verification commands from the repository root:

```sh
sh formal/verify-conversion.sh inventory
sh formal/verify-conversion.sh lean
```

| Command | Result on 2026-12-23 |
| --- | --- |
| `sh formal/verify-conversion.sh inventory` | exit 0; baseline matches; 144 inventory tests passed |
| `sh formal/verify-conversion.sh lean` | exit 1 before compilation; pinned `lean` executable is unavailable in this environment |

Neither command proves cross-assistant statement correspondence. The
removed EOF blank lines affect neither source pins nor entries in
`formal/lean/inputs.sha256`; the coverage baseline records their current
file digests. No deliberately pinned Lean input hash needed refreshing.

### Origins and Witness backfill (#268, 2026-12-23)

Applied the tested origins patch at base `c8fb00e9`. The [Origins map](lean/BackfillOrigins.md) pairs 71 `Origins.v` and 18 `Witness.v` declarations, including 46 proof declarations. `inputs.sha256` verifies the source pins for both Rocq files and their audit files. Fresh Rocq and Lean references were generated after the pinned Lean replay.

The reviewed coverage baseline now reports 1,093 explicit declaration pairs, 637 required replay roots, 470 manifest sources, 92 audit files, 110 audit commands and 756 audit members. Compared with the prior baseline, the totals add 89 pairs and 42 replay roots; previous record entries and converter evidence remain unchanged. The baseline check passes. All 145 formal inventory tests pass. `PATH="$HOME/.elan/bin:$PATH" sh formal/lean/check.sh` passes on Lean 4.10.0, including kernel replay. This change does not integrate upstream.

### Historical cleanup, calls and bounds (#268, compiler-3, partial)

Starting from `651f78937756ae98d1a56e7e1a6d632ed6378909`, the historical
map adds 459 declaration pairs, 199 required replay roots and 68 audit
member mappings. The [cleanup runs](lean/BackfillCleanupRuns.md) use the
[call decoder](lean/BackfillCallGraph.md) to exclude certification for
wrong executions. [Loops](lean/BackfillLoops.md) and [Modules](lean/BackfillModules.md)
use local segment bounds without bounding recursion or iteration. The
[selection proofs](lean/BackfillSelection.md) cover both directions of the
bounds test on that same decoder. A raw negative index produces `Wrong`;
the converted 64-bit maximum aborts with `BadIndex` and the moved store.
The reduced selection model receives no credit.

The pinned Lean run replayed 11,648 declarations over Std, including 4,362
theorem constants. It reported `propext`, `Quot.sound` and `Classical.choice`.
Replay separately checked the IR bodies and exact records of 264 unsafe
compiler auxiliaries. The negative probes rejected forged names, changed
owners and binders, missing records and weakened capture statements.
All 166 inventory tests passed in the built tree. Strict linked verification
found both reference sets for all 1,552 pairs. The map still leaves 4,619
of 6,171 declarations unpaired and 64 replay roots unclassified. `port.py
--require-all` exited 1 with 56 pending commands and 565 unmapped members.

For the current tree, use `std/` and `runtime/` at the checkout root. With
fresh Rocq globs from `make -C formal check`, the pinned toolchain on `PATH`
and an absolute evidence directory `F` outside `formal/`, run:

```sh
export ANDLANG_STD_DIR="$PWD/std" ANDLANG_RUNTIME_DIR="$PWD/runtime"
sh formal/verify-conversion.sh all
python3 -B formal/coverage_refs.py "$F/lean-refs.json"
python3 -B formal/port_coverage.py --verify-linked --rocq-globs formal \
    --lean-refs "$F/lean-refs.json" --output "$F/coverage-map.json"
sh formal/verify-conversion.sh inventory
```

The linked check compares fresh Lean references and assumptions, not
cross-language semantics. The [exit](lean/BackfillExit.md) and
[generator](lean/BackfillGenerate.md) maps record the narrower Lean universe
for proposition instances. NestedLoans still needs the GraphCheck, GraphCall,
GraphForward and GraphNested contracts. Rocq remains the release gate.

### Historical validators through nested calls (#268, compiler-3, partial)

Starting at `110b57f2760f278610dd6b93ab4e5e05b228bb92`, this batch adds
316 declaration pairs and 146 required proof roots. The [prefix and entry
checks](lean/BackfillGraphCheck.md), [calls](lean/BackfillGraphCall.md),
[forwarding](lean/BackfillGraphForward.md) and [nested validator](lean/BackfillGraphNested.md)
use the inherited decoder. [NestedLoans](lean/BackfillNestedLoans.md) covers
arbitrary wrapper depth, same-root rejection for all evidence, disjoint
operands and the concrete execution. Later validators remain separate.

The working-tree Lean gate replayed 12,618 declarations including 4,840
theorem constants over Std. The only assumptions were `propext`, `Quot.sound`
and `Classical.choice`. The unit-equality mutation built but failed the
unchanged contract. The 284 compiler auxiliaries have exact records and IR
bodies. The generic list helpers still cannot use `True` as an element type.

Run the linked check above with `ROCQ` set to the pinned Rocq executable.
It rebuilds the manifest in isolation and rereads Lean kernel terms. For
`validated_certified` we separately removed the Rocq `Modular.link` edge,
the Lean `validate` statement edge, the Lean `Modular.link` proof edge and
the `Quot.sound` assumption. Each run exited 1. Restoring the records linked
all 1,868 pairs on both sides. Of 6,171 declarations, 4,303 lack pairs.
`--require-all` still exits 1 with 50 pending commands and 485 unmapped
members. The scanner records ambient context, not every effective premise.
Rocq globs omit dependencies chosen by automation. Equivalence remains open.

### Scoped loans and region validation (#268, compiler-3, partial)

On `71c27a9b5ff18f0db47d7d0cf92dcb939c5cdbd2`, the [scope](lean/BackfillGraphScope.md)
and [region](lean/BackfillGraphRegion.md) ports add 134 pairs, including
seven local abbreviations, 60 source proofs and 20 audit members. Two
additional replay roots check the evaluator equations. The validator checks
the full stack of levels. Successful validation implies certification through
`Modular.link`. Hiding a child and popping a level have different outcomes.

The Lean gate replayed 13,127 declarations including 5,071 theorem constants.
Changing just the equal `Fst` branch to return false still built the validator
but failed the unchanged equality contracts. The generic list comparator and
its soundness proof require a `Type u` element type. The Rocq instance at
`True` remains outside the comparison. Of 6,171 source declarations, 4,169
still lack pairs. The inventory leaves 48 commands and 465 members unmapped.

### View selection and pending jobs (#268, compiler-3, partial)

The [view](lean/BackfillGraphView.md) and [job](lean/BackfillGraphJobs.md)
ports follow `1e8f763de6e7faac02646c1a67286c14ac99aef1`. The 93 new pairs
include 11 local view abbreviations. The Lean gate requires all 35 source
proofs. GraphView derives certification from successful validation. GraphJobs
ends at the node checker. A mutation that drops surviving levels before a
break writes its result builds but fails the child-protection contract.

Rocq omits the section from abbreviation records. The scanner uses the
original UTF-8 offsets and section lifetime to distinguish `Frame6` from
`Stable6`. The latter supplies `FR#2`, `I#2` and `C#2` to `call_reserve` and
`frame6_stable`. The suffixes belong to the inventory, not the glob. Tests
reject swapped targets, missing annotations and conflicting records. Separate
statement and proof spans retain references through the closing proof command.

Strict verification linked 2,095 of 6,171 declarations on both sides. Lean
replayed 13,517 declarations including 5,229 theorem constants. The inventory
leaves 46 commands and 441 audit members unmapped. These checks do not prove
cross-language equivalence.

The detached run at `1e8f763d` failed the two new [defer location checks](https://github.com/acoliver/andlang/issues/268#issuecomment-8038992274).
Rocq found PCs 83 and 16 for `defer_jump_guard_bad` and 30 and 25 for
`defer_jump_move_cont_bad`, all in function 1. The four historical MIR cases
passed separately. The [converter](https://github.com/acoliver/andlang/issues/268#issuecomment-8039962235)
retains the new compiler and graph checks. Neither failure earns replay credit.

### Compiler-3 integration boundary for #270

Historical proof commit `23dcb9014ebeeeebf1e3beff3a6c9219e98a1431` follows
`651f78937756ae98d1a56e7e1a6d632ed6378909`. For each interval below,
`python3 -B formal/port.py --since OLD --through NEW --pending` and
`git diff -M --name-status OLD NEW` agreed on the paths, including inputs
outside `formal/`.

| History | OLD | NEW | Paths |
|---|---|---|---:|
| main | `d2b34be82f793e0b2931e639c1f4edadfb627fd3` | `37b5758e7f4843505c7aeb4b249e70936711b751` | 53 |
| conversion | `3ff87f09fbb6befbdbb75cc3b4c711a8ce469e43` | `6787520a416dd58aa60e1df1a7d81716c9dc3922` | 62 |
| main | `37b5758e7f4843505c7aeb4b249e70936711b751` | `4d3cb9c10f4a3f791905e1031fca86b1c50c5efb` | 26 |
| conversion | `6787520a416dd58aa60e1df1a7d81716c9dc3922` | `5eebe0fc44e93b3bee2932253e42004de8c37cf7` | 33 |
| main | `4d3cb9c10f4a3f791905e1031fca86b1c50c5efb` | `0adee6dbccc926467edcfb0850b57ed7faa79843` | 2 |
| conversion | `5eebe0fc44e93b3bee2932253e42004de8c37cf7` | `6e4a5b296708aba71b83941e6652872fc13c8a34` | 11 |
| main | `0adee6dbccc926467edcfb0850b57ed7faa79843` | `548d53f1af81359353168e6f94bf81409e660055` | 17 |
| conversion | `6e4a5b296708aba71b83941e6652872fc13c8a34` | `8dc65aa8c13576d6323319418c742a9a9b787fe7` | 23 |
| main | `548d53f1af81359353168e6f94bf81409e660055` | `962e60f2de906ba0fadb176be4003af67ba5e5f6` | 35 |
| conversion | `8dc65aa8c13576d6323319418c742a9a9b787fe7` | `4bcd22245d643b6bae6d6809869e742b353dd208` | 45 |
| main | `962e60f2de906ba0fadb176be4003af67ba5e5f6` | `74317548383b8ec4665108b712a057a504160c43` | 11 |
| main | `74317548383b8ec4665108b712a057a504160c43` | `aecd5a104b50e7de6fa2bf25705c49de8778e647` | 6 |
| conversion | `4bcd22245d643b6bae6d6809869e742b353dd208` | `c13a8a5325c481ce0b158fe90569789c7cb74f91` | 19 |

The [guard scope handoff](https://github.com/acoliver/andlang/issues/268#issuecomment-8040414592)
follows `613b8522a2a37f48561a5deb4823bc64ef835664`. The converter preserves
the old guard graph separately. The current compiler reports E0530 at 9:28
for `defer_jump_guard_bad` and refuses export. `defer_jump_move_cont_bad`
retains its graph and now checks the move calls at both PCs 30 and 25 in
function 1. The topic retains the historical repeated take at PCs 23 and 32
in function 3. The 398 converter observations include two destructor refusals
outside the 396 active MIR cases.

The detached run at `f87fa6c26a8a669de538a7e7587de16a2dcc8d47` passed
the combined checks, both focused defer cases, the four historical MIR
cases and strict reference verification. The guard refusal has no graph.
Standalone `angle` and `port.py --require-all` both exited 1: two generic
exports were missing, and 46 audit commands and 441 members remained open.

The [verification policy handoff](https://github.com/acoliver/andlang/issues/268#issuecomment-8041864008)
follows that run. The merge keeps the 16 distinct upstream paths unchanged.
The stage0 baseline permits named pending cases to close. The self-hosted
ownership gate still requires all 22 pairs to pass. The three conditional
`abs` exports remain with the converter.

The historical [services runner](lean/transfer/services_delta.py) pins
`stage0/tests/formal_cases.rs` at SHA-256
`3ee13b903e7ed5994ab50239d974739be00c9194719ec1d79e7d1523015efa6d`.
The ownership assertions changed at `74317548`, giving the harness SHA-256
`c40b9bd71c6b5d0ff55ea9a6e11c6cdf53db5a46b9392581de910fc3477a4796`.
All three services inputs under `formal/cases/services` still match. The
historical runner rejects the new harness before execution. To reproduce
the services checks with the old harness and root `std/` and `runtime/`,
use a separate detached checkout of `4bcd22245d643b6bae6d6809869e742b353dd208`,
build its matching compiler and run the services commands below there.
Keep that evidence separate from verification of the new gate.

The [map-key handoff](https://github.com/acoliver/andlang/issues/268#issuecomment-8024138722)
follows the nested validator work at `c98eea9b48cc1d7f64e276f7c673b8a7a66b1dc8` on
this topic. The merge retains all 2,050 earlier pin rows, three new rows and
`map_enum_key_format`. The converter compared 380 previous MIR cases. That
observation does not cover the combined 381-case manifest. The later-part
wipe remains open under #217.

The [detached run at `4ee0adcf`](https://github.com/acoliver/andlang/pull/270#issuecomment-8033637304)
predates the [defer and guard handoff](https://github.com/acoliver/andlang/issues/268#issuecomment-8028910244).
The topic incorporates that interval through conversion only. The manifest
now has 392 cases: 377 unchanged, four changed and eleven additions. The
converter owns the new source correspondence and replay obligations. The
combined tree preserves the guard and defer evidence and the historical
repeated-take correction below.

The first converter merge was `d04d8ebfc2e5609b0ef71bd20d3ca4135cee9beb`.
All 174 historical tail source hashes match. Only 85 of the 86 previously
replayed graphs retain their digest. For `views_na_t_role_of_param`,
`fe97af3f80f4661ee0e77907af285c772ec87e3c235cdb831ac4e09a14a1db01`
changed to `657dce56e2e457e728b50e1a5de5981eb8126b7dd94bb1349a7377d4bd9a94b8`.
The old replay does not apply to that graph. `views_na_f_branch_then_wipe`
and `views_na_t_renamed_in_branch` gained graphs. Matching hashes alone
supply no new replay. Both historical IllegalHole disagreements remain open.

The combined MIR manifest retains the compiler's first diagnostic at PC 23
and the separate rejection at PC 32 for `f_or_moved_eaten_twice`. The
[trait/view](https://github.com/acoliver/andlang/issues/268#issuecomment-8021141941)
and [supertrait](https://github.com/acoliver/andlang/issues/268#issuecomment-8022696471)
deltas and their outstanding replay and correspondence work remain with
the converter. These observations do not add historical proof credit.

## Current evidence

### Field-path loans, field liveness and reserved receivers (2027-01-02)

Upstream `1ebbdd0a1c285042019c44e8ba3cd296bd0a0174` since
`e38008109d408984d65d3d3eaabfefeedd8df058` (13 commits, 67 paths;
[#391](https://github.com/acoliver/andlang/pull/391),
[#393](https://github.com/acoliver/andlang/pull/393),
[#397](https://github.com/acoliver/andlang/pull/397)).
Pure merge [`f1a057d0`](https://github.com/acoliver/andlang/commit/f1a057d025a376ae8dea25feb24c1344ccee96a4)
retains both parents, conversion first. The independently reconstructed
and Git merge-tree-verified result is `fb6057fb1d8c892d3df273cc281952c9b1a5deb0`;
no changed upstream path overlaps conversion-only changes. No source
or release gate is locally modified beyond that merge.

Individual aggregate loans now retain the leading field path, with
arrays/lists/enums not split here. Projection narrows a matched loan
to its residual field path; storing adds leading field projections and
stops at a nonfield projection. A pure named field replacement forgets
only loans at or below that field, not ancestor or sibling loans.
Liveness uses the prefix-comparability of field reads and held fields.
The old sole-borrowing-field restriction from #389 is superseded
where precise field loans/liveness apply. The source checker now
reserves evaluated mutable arguments through the call; a mutable
receiver is shared until activation, rejecting overlapping writes,
moves and mutable lends during later argument evaluation while allowing
reads. The previous receiver deferral behavior is superseded.

[FieldReservationDelta.lean](lean/transfer/FieldReservationDelta.lean)
adds 25 candidate roots about field prefix, residual and storage
paths, field replacement, and resolved reached/overlap reservation
guards. Independent statements, kernel replay and reversed controls are
configured, not yet observed. Actual type-subtree numbering, alias and
owner-origin traversal, sibling live-use expansion, CFG/loop join and
widening, closures, nested re-reservation scheduling, compiler
correspondence and full graph support remain unconverted. These are
abstract predicates over resolved paths, not a theorem about the
compiler or source execution; no new solver or proof credit.

[Focused runner](lean/transfer/field_reservation_delta.py) pins all 67
changed blobs. It checks 43 diagnostic rows across four new negative
sources with both source checkers, and the actual self-hosted
interpreter, both native outputs, C parity and Core for three legal
sources. It also extracts the four renamed receiver failures
(`recv_param_nested_write_bad`, `recv_write_bad`,
`recv_field_write_bad`, `recv_hold_mut_bad`), the now-source-refused
`recv_move_bad` and two legal controls from the exact upstream MIR
test, checks source verdicts, and attempts actual `oc` graph replay.
Both ordinary exporters are attempted for each of the seven new
fixtures. Refused exports and mismatched verdicts stay pending.
Other updated generated ownership suites and semantic cases remain
pending. No rejected source executes. Older owned-delta pins retain
their baseline identities and only supersede newly changed paths.

Previously queued CI evidence, now observed: [stored-view Lean](https://github.com/acoliver/andlang/actions/runs/53287270029/job/165023465810)
replayed 18 roots / 51 declarations (propext) and rejected two reversed
controls; [runtime](https://github.com/acoliver/andlang/actions/runs/53287270029/job/165023465598)
passed 32 exact rows with both checkers and three positive interpreter,
native/C/Core cases. [Graph](https://github.com/acoliver/andlang/actions/runs/53287270029/job/165023465861)
remains incomplete: exports refuse to produce graphs for scoped
arrays, scoped results and a loop element type. The prior graph runner
also incorrectly reported divergence even on a matching verdict;
that reporting bug is corrected without changing the expectation.
[Var-borrower graph](https://github.com/acoliver/andlang/actions/runs/53287269989/job/165023465385)
confirmed three kernel-replayed source/graph divergences:
`vs_both_good`, `vs_loophead_good`, `vs_selfassign_good`.
The var-borrower Lean source escape scan was blocked by a word in a
comment, now corrected without changing any theorem or scanner.
The held-loan `og_ref_wide_bad.and` source refusal is still unresolved
and is not given credit; its next retry logs actual checker status.

Local verification: exact Git merge tree, 43 fixture metadata rows,
three expected outputs, seven generated receiver source literals,
candidate statement/root counts and Python syntax. Lean, Rocq, Z3
and compiler binaries are not available in this environment; new
kernel/runtime/graph results remain pending in the [research workflow](../.github/workflows/conversion-field-reservation.yml).
Historical coverage inventory and compiler-3's work are unchanged.


### Stored views and mutable arrays of views (2027-01-02)

Upstream `e38008109d408984d65d3d3eaabfefeedd8df058` since
`5cbdc09afbdd37ba3217cf243a6e32655e78fb9f` (8 commits, 17 paths;
[#389](https://github.com/acoliver/andlang/pull/389) and
[#390](https://github.com/acoliver/andlang/pull/390)).
Pure merge [`272f3e12`](https://github.com/acoliver/andlang/commit/272f3e12050e30c9bc16f7990e770af043089c3e)
keeps the prior conversion first and upstream main second. Independent
Git merge-tree and GitHub agree on `3c86f4c1245bb13e9699008228485926807a34a7`;
no upstream path overlaps conversion-only tree changes. No Rocq proof
declaration or release gate changed.

The source checker now recognizes a stored view when a place projects
through array, slice or borrowing-list indices, or the sole borrowing
field of a tuple/struct. Dereferences, nonlocal/alias roots, unsupported
indices, and unscoped projected types do not qualify. The new fallback
preserves earlier reborrow/alias source priority. A nonalias mutable
array with scoped elements now participates in var-borrower liveness,
including whole-array mutable calls; replacement, later stores,
joins and loop back-edges are exercised by source fixtures. Two prior
fixtures now initialize views from independent storage while retaining
their original diagnostic/output expectations.

[StoredViewDelta.lean](lean/transfer/StoredViewDelta.lean) has 18
candidate roots over resolved projection classifications, path
composition, root eligibility, the stored-view fallback and the new
array rule. Separate statements, kernel replay and reversed controls
are configured. Actual type traversal (including sole-field and
static-field records), alias analysis, source-to-place resolution,
origin sets, last-use/replacement semantics, liveness/loop convergence
and semantic correspondence to compiler walks remain unconverted.
No kernel or solver proof credit yet.

[Focused runner](lean/transfer/stored_view_delta.py) pins all 17
changed upstream blobs, checks 32 exact diagnostic expectations across
three negative fixtures with both checkers (29 E0601 and 3 E0603), and
checks the two new legal fixtures and updated defer fixture via real
self-hosted interpreter, both native outputs, C parity and Core.
Rejected sources are not executed. Both ordinary graph exporters are
attempted on all six sources; each emitted verdict is independently
replayed through Rocq and Lean. Missing/refused exports or divergent
verdicts remain unresolved rather than proof credit. Historical graph
admission may have changed under the new stored-root recognition;
the existing historical manifest is not edited or credited without
fresh observations. The four current delta runners retain original
input pins and supersede only their newly changed inputs.

Locally verified: exact merge tree, 17 current and 11 prior modified
blob identities, 32 diagnostic metadata entries and locations, all
three expected-output files/inline outputs, Python/YAML syntax,
candidate root/statement counts and baseline hash delta. Lean, Rocq,
Z3 and compiler executables were unavailable locally. The [focused
research workflow](../.github/workflows/conversion-stored-view.yml)
must supply the new kernel and runtime results. Earlier focused
CI was still queued at the start of the sync.

### Returned and held loans, closure bodies, and mutable argument checks (2027-01-02)

Upstream `5cbdc09afbdd37ba3217cf243a6e32655e78fb9f` since
`5dae1b9a03af86ba866ec12464062371903b4c77` (23 commits, 64 paths;
[#378](https://github.com/acoliver/andlang/pull/378),
[#381](https://github.com/acoliver/andlang/pull/381),
[#382](https://github.com/acoliver/andlang/pull/382),
[#386](https://github.com/acoliver/andlang/pull/386)).
Pure merge [`1db76a2b`](https://github.com/acoliver/andlang/commit/1db76a2bb3fb29c98c5c1803c7370e6dd3d1abfe)
preserves the prior conversion and main in that order. Independent Git
merge-tree `793989f4925d0beadeb0cde65d7b9647b90ab1b2` agrees with GitHub;
none of the 64 upstream paths overlap the conversion-only tree changes.
The two ownership case files and seven oracle comments changed upstream;
no Rocq proof declaration or release gate changed.

Returned-reference borrowing now considers storage, type parameters and
result referents, including references from intermediate expressions.
Each evaluated call argument keeps its loans until the call returns;
a broken loan is tracked only on paths that reach the call and attached
to a fresh argument ID. Copies moved by value and shared address-of
are exempt; closure creation and captured writes can conflict.
Closure bodies receive their own backward scan with captured live uses
carried across possible repeated invocations. The compiler now also
tracks payload loans, list elements and potentially stored scoped
values passed to mutable destinations. Same-call index dependencies
include both argument orders and the swap/replace exclusivity rule.
Non-Copy or-pattern alternatives cannot disagree on moving versus
borrowing a name. Other mutation of a two-phase mut-self receiver
during later arguments remains outside the new checker rule (open
upstream). Earlier #376 partial-overlap guard is superseded by the
additional possible-reference condition; the earlier proof statements
remain pinned to their original abstraction, not the current rule.

[HeldLoanDelta.lean](lean/transfer/HeldLoanDelta.lean) provides 27
candidate roots for abstract type eligibility, overlap, held-membership
record/join/report, storing a possible loan, closure-exit membership,
index conflict and mixed binding modes. Independently elaborated
statements, kernel replay and two reversed controls are configured.
Type and storage traversal, alias resolution, argument identity and
lifetime correspondence, control-flow/closure fixed-point termination
and semantic adequacy of the full compiler walk remain unconverted.
No Lean credit until a replay succeeds; no solver proof credit.

[Focused runner](lean/transfer/held_loan_delta.py) pins all 64 changed
paths and four unchanged dependencies. It checks 59 exact diagnostics
across six new rejection fixtures with both checkers, and tests four new
positive fixtures plus the reordered `mut_places` against the real
self-hosted interpreter, both native outputs, C parity and Core.
Five newly closed stage0 ownership pairs plus two trailing-argument
challenges are checked separately. Seven oracle comments record
new source rejections; three unchanged `og_ref_*_bad` oracle files
have newly reported checker rejections from #378 and are included
without editing their historical headers. All ten must be checked,
and any emitted graph must be independently replayed, not credited
merely for source rejection. The three #198 graph-test sources now
reject before lowering, while the replacement moved-index fixture and
updated hoisted-argument fixture retain the upstream graph-refusal
expectations. No negative program is executed. For the six negative
and five legal fixtures, ordinary graph and MIR exports are attempted
and replayed independently with actual verdicts. False on a legal
source, no graph, or a mismatch remains pending, not a soundness claim.
Upstream graph regression runs separately.

The previous var-borrower, exchange/thread, and pattern runners are
updated with exact superseding blob pins while retaining original
historical inputs, and the var-borrower MIR replay test now expects
status 0 for a successfully exported false verdict. This follows the
existing `ownership_mir.py` contract, not the source-check exit code.
The full historical MIR manifest still needs reconciliation of changed
source admission and #376 fixture digest; no historical replay claims
or mapping/coverage totals were edited. New delta observations are
separate until verified. Prior focused runs were still queued at the
start of this sync. Local exact tree validation, changed fixture/oracle
hashes, Python/YAML syntax, diagnostic metadata counts and five exact
Rust source literal extractions passed. Lean and compiler executables
were unavailable locally; [research CI](../.github/workflows/conversion-held-loan.yml)
must supply kernel and actual runtime results.

### Span-indexed variable borrower liveness (2027-01-02)

Upstream `5dae1b9a03af86ba866ec12464062371903b4c77` since
`726d3a06b6faf384409a3473c4e83a67ab83b647` (eight commits, 26 paths;
[#376](https://github.com/acoliver/andlang/pull/376), part of #217).
Pure merge [`f0c3ea8c`](https://github.com/acoliver/andlang/commit/f0c3ea8c55b66c506f8ee7cc9d2c7a7c88d6a44f)
has the prior conversion first and main second. Independent Git merge-tree
`e28eeed69ddf4895685f8e9cc6f95a68f0424c2b` agrees with GitHub; no changed
upstream path overlaps conversion-only changes. This interval changes two
ownership case files, not Rocq proof declarations or upstream release gates.

Both checkers record reaching loan states at the spans of moves, assignments
and mutable arguments and query them during backward liveness. Replacing an
entire var borrower kills the old binding's live use; writes into projections
do not. Closure loans include used captured places and the backing loans of
captured views; exact overlapping loans prevent writes even without freeing,
while inexact overlaps prevent freeing. Name and span resolution, loan
exactness joins, control-flow fixed points, alias/projection resolution,
closure capture traversal and source-to-MIR correspondence remain unproved.
Upstream also documents the still-unchecked closure-body conflicts, the
mut-ref case in #296 and two trailing-argument challenges. These remain open;
the historical audit and declaration inventory are untouched.

[VarBorrowerDelta.lean](lean/transfer/VarBorrowerDelta.lean) provides 12
candidate finite membership/live-use/overlap roots for the new guard.
Frozen statements, separate kernel replay and two reversed controls are
wired in [the research workflow](../.github/workflows/conversion-var-borrower.yml).
These are abstract guard lemmas, not a formal model of the compiler walk or
full ownership soundness proof. No kernel credit until replay succeeds.

[The focused runner](lean/transfer/var_borrower_delta.py) pins all 26 paths;
checks 17 exact diagnostics (13 E0601, 4 E0603) in both checkers, never
executes the rejected fixture, checks nine legal functions via the actual
self-hosted interpreter, both native compilers and C/Core observations, and
checks the two newly closed stage0 ownership cases (`join`, `reassign`) plus
the three newly closed returned-view challenges, using the upstream checker.
The runner also extracts `vs_both_good`, `vs_loophead_good`, and
`vs_selfassign_good` directly from the pinned MIR test table. These have
changed from source refusal to source acceptance with conservative graph
refusal; the runner requires the concrete false graph verdict and separate
Rocq/Lean replay for each. Graph refusal is not source unsafety and the
accepted-control graph may still be unsupported. Upstream MIR regression
tests run separately. No solver evidence or solver proof credit claimed.

**Prior owned delta retries.** #380 [kernel](https://github.com/acoliver/andlang/actions/runs/53249850159)
replayed eight roots; the exchange/thread [runtime](https://github.com/acoliver/andlang/actions/runs/53249850283)
passed. Exchange Lean's two product projection case splits failed; the retry
destructs the entire pair before splitting its Boolean fields, without
changing any statements. Both older runners now pin the original history
and the exact current superseding blobs (seven exchange, three pattern).
The graph retry's ownership check uses an invocation-scoped safe.directory
for the known checkout, not a global Git configuration. Nested pattern
exports and the exchange graph are still pending; no credit for refusal.
Local Python compilation, YAML structure, exact merge tree and MIR literal
extraction passed; no local Lean/compiler executable is available.
Research workflows must supply the kernel and real runtime evidence.

### Exchange assignment and library thread state (2027-01-02)

Upstream `726d3a06b6faf384409a3473c4e83a67ab83b647` since
`c480c436868e4369d27ac2d83f9e8b5308efcd8b` (nine commits, 22 paths;
[#396](https://github.com/acoliver/andlang/pull/396) and
[#384](https://github.com/acoliver/andlang/pull/384)). Pure merge
[b98e8de3](https://github.com/acoliver/andlang/commit/b98e8de363c5e421aeefe95def1c0ddee3d7c1d4)
has the prior conversion as first parent and main as second. Independent
Git merge-tree `339aaa2e94c644f127974da36ea1480aa4d53a56` matches
GitHub; no upstream path overlaps conversion-only changes. No upstream
Rocq formal file, audit command, historical pair or release gate changed.

Swap and replace now use the ordinary assignment rules for scoped
values in both checkers. Ordinary additions track lent origins separately
from those transferred solely from a mut parameter; only the latter
parameter's own origin may be omitted from the assignment input when
returning it. The same-local swap skip, alias resolution, path coverage,
assignment diagnostics, loan updates and convergence of the actual
flow analysis are not proved by the new abstraction. In particular
growth of the separate lent set and convergence of the full compiler
state need a correspondence proof; membership lemmas alone do not
establish it. The library change makes the caller location per thread,
suppresses the program-only I/O flag and allocation counting in library
mode, and uses platform-appropriate error-message storage. The
exhaustiveness recursion refactor passes Globals by ref and factors
constructor selection; unchanged witness selection is a separate
semantic equivalence obligation, with the upstream conformance,
bootstrap and parity gates retained as regression evidence.

[ExchangeThreadDelta.lean](lean/transfer/ExchangeThreadDelta.lean)
contains 15 candidate roots for per-origin assignment membership,
exchange-only retention and ordinary lent marking, plus abstract
library caller-slot distinction and program/library flag conditions.
These statements abstract resolved origin identity and policy selection,
not source-to-Core adequacy, a C memory-model proof, host/foreign
synchronization, whole-runtime data-race freedom, or compiler
exhaustiveness equivalence. Frozen statements, independent Lean 4.10.0
kernel replay, an assumption allowlist and reversed controls are
required. No Lean credit yet.

[Focused runner](lean/transfer/exchange_thread_delta.py) pins the 22
changed upstream blobs, checks 11 exact diagnostic rows in both
compilers without executing the rejected fixture, and checks the legal
fixture using the actual self-hosted interpreter, both native
compilers, identical emitted C and observed Core. Ordinary ownership
graph exports must yield the expected concrete verdict for independent
Rocq/Lean replay, else remain pending. [Research workflow](../.github/workflows/conversion-exchange-thread.yml)
also runs the upstream library tests against the verified self-hosted
compiler, covering static/shared host execution, caller-slot and
allocation/I/O observations, and debug/release thread sanitizer checks.
The upstream Linux sanitizer requirement is retained unchanged. These
are tests, not universal proofs or solver credit. Local Python syntax
and YAML structure passed; kernel and compiler executables are not
available locally. Focused CI is pending.

**Previous #380 results and retry.** [Runtime](https://github.com/acoliver/andlang/actions/runs/53225920641/job/164827391906)
matched all eight diagnostics in both compilers; the legal case
matched interpreter, both native outputs, C bytes and Core observation.
[Graph](https://github.com/acoliver/andlang/actions/runs/53225920641/job/164827392202)
could not export either fixture for independent replay: nested pattern
bindings are unsupported (accepted fixture status 3 from both og and
oc). This is an outstanding graph conversion obligation, not checker
rejection evidence. The standard Ubuntu bootstrap/conformance and
Rocq formal jobs passed. [Lean](https://github.com/acoliver/andlang/actions/runs/53225920641/job/164827392352)
failed strict unused-variable lint on two unnecessary case-equation
names in the sibling proof. Removed the names only, retaining all
eight frozen statements and replay roots. The original nine pinned
inputs remain in the runner; the three superseding aggregate test-count
blobs are pinned separately, with original identities checked at the
prior main. The retry workflow fetches full history. No #380 kernel
credit pending successful retry; no historical mapping or root changes.


### Temporary pattern ownership guard (2027-01-01)

Upstream `c480c436868e4369d27ac2d83f9e8b5308efcd8b` since
`2c677d4c2242733bda2d5b47ead1da52572ba097` (five commits, nine paths,
[#380](https://github.com/acoliver/andlang/pull/380)). Pure merge
[9822ce01](https://github.com/acoliver/andlang/commit/9822ce01b2e628abd99462cfdeb8c72d8b4e58b4)
has the prior conversion as first parent and main as second; independently
reconstructed Git merge-tree `e5cced7f359bd5d40591cb24977f4e4b78399bc6`
matches GitHub. All nine paths are disjoint from conversion-only changes.
No new Rocq formal source, audit command, historical pair or release gate
change.

Both compilers now enforce the one-owner condition while visiting pattern
bindings on temporaries, tracking an enclosing non-copy owner through
nested bindings and sibling visits. Borrows terminate traversal; matches
on places retain their existing separate checks. The old graph-refusal
test is moved upstream to prior checker rejection, without crediting a
graph proof. The [new abstract model](lean/transfer/AtBindingDelta.lean)
has eight candidate roots for exactness relative to an inductive binding
condition, skip on places, preservation under copying, owner propagation,
borrow boundaries and sibling traversal. This abstracts resolved
copy/borrow classification and pattern shape, not local IDs, full
compiler soundness, source-to-Core correspondence or destructor safety.

[Focused checks](lean/transfer/at_binding_delta.py) pin all nine upstream
blobs, require eight E0505 diagnostic rows on both compilers without
executing rejected fixtures, compare accepted fixture output using the
real self-hosted interpreter and both native compilers, check C parity
and observe Core. The graph job distinguishes rejection before export
from a concrete accepted graph independently replayed in Rocq/Lean;
unsupported or disagreeing exports remain pending. [Research workflow](../.github/workflows/conversion-at-binding.yml)
requires frozen statements, independent Lean 4.10.0 kernel replay and
two reversed control statements. Python syntax and YAML structure
checked locally; Lean and compiler executables are unavailable locally.
Kernel, runtime and graph results remain pending until CI completes.
No new proof assumptions or solver credit are claimed.

**Prior delta verification (at 759819f8).**
[Drop orphan checks and reference-flow retry](https://github.com/acoliver/andlang/actions/runs/53212597898)
replayed 10 orphan roots without assumptions and 14 reference-flow
roots with propext; negative controls were rejected. Orphan runtime
checks and standard Ubuntu stage0 passed; macOS was queued when checked.
The ordinary graph rejects the five orphan diagnostics prior to export;
the accepted destructor case still lacks an ordinary graph (status 3).
The six reference-flow graphs and earlier destructor graph remained
unsupported. These are outstanding graph conversion obligations, not
discharged by the model roots or runtime checks.


### Library Drop orphan guard (2027-01-01)

Upstream `2c677d4c2242733bda2d5b47ead1da52572ba097` since
`6cf51717238ea03c517026f17e669532ca3f4cd2` (four commits, eight paths,
[#379](https://github.com/acoliver/andlang/pull/379)). Pure merge
[8adc6216](https://github.com/acoliver/andlang/commit/8adc62166160165110c3bddae3ee37632a7ec166)
has the old conversion as first parent and main as second. Independent
Git merge-tree `54dc5ad28cb652c2f90bee1fea1b842a5f31e00c` matches the
GitHub tree. All eight upstream paths are disjoint from conversion-only
changes. No new Rocq formal source, audit command or historical pair.

The special `Drop` implementation path now applies the ordinary
library-trait orphan guard in both compilers. A package cannot implement
library `Drop` for a type whose nominal template is foreign (including
builtin types and enum types without a declaration). The library's own
impls and package-owned nominal types pass this guard, still subject to
all remaining implementation checks. The upstream test moves the old
`library_drop` graph-refusal row to checker rejection; no assertion about
graph support or a historical proof is retired by conversion. The new
compile-fail case requires five E0713 diagnostics and the accepted case
checks local struct, generic struct and enum destructor execution.

[DropOrphanDelta.lean](lean/transfer/DropOrphanDelta.lean) supplies ten
candidate classification/guard lemmas over resolved nominal ownership,
including the ordinary library trait comparison, both builtin cases,
local and library structs/enums and standard-library site exemption.
The abstract guard is not a derivation of nominal resolution,
implementation validity, destructor execution, compiler equivalence or
source safety. Frozen statements, axiom allowlist, independent kernel
replay and two reversed-guard controls are required. The candidates
remain pending until verified.

[drop_orphan_delta.py](lean/transfer/drop_orphan_delta.py) pins the eight
changed upstream blobs, checks both compilers' exact E0713 rows, runs only
the accepted fixture through the real self-hosted interpreter and both
native compilers with exact output and C parity, and observes Core export.
It checks ordinary graph commands for prior-to-export type rejection
(not graph proof credit), and independently replays a supported accepted
graph when one exists. An unsupported, conditional or disagreeing
accepted graph is a pending obligation. [Focused workflow](../.github/workflows/conversion-drop-orphan.yml)
checks inventory/coverage and exact upstream inputs. Local Python syntax,
YAML and Git tree verification passed. Lean kernel, runtime and graph
results for this new delta are queued.

**Previous reference-flow delta results and retry.**
[Runtime at 1dc65274](https://github.com/acoliver/andlang/actions/runs/53205280587/job/164761433134)
passed all 27 diagnostic locations on both compilers, all three accepted
cases and the #385 retry: real self-hosted interpreter, both native
outputs, C byte parity and Core observations. Standard Ubuntu tests and
the formal check passed. [Graph job](https://github.com/acoliver/andlang/actions/runs/53205280587/job/164761433466)
returned status 3 for all six new reference-flow fixture exports (nonshared
ref locals, scoped tuples/options and reassigned refs), and again for the
#385 destructor fixture. These remain unconverted.
[Lean run](https://github.com/acoliver/andlang/actions/runs/53205280587/job/164761433510)
matched the coverage baseline but rejected the left unreachable-path
identity elaboration: the overlapping match does not reduce for an
unresolved option by `rfl`. Corrected only that proof body by case
analysis, retaining the frozen statement and all required roots. The
original reference pins remain intact; three shared aggregate fixture
count gates now have explicit #379 replacements. The focused retry
verifies the original pinned blobs at the previous main and the reviewed
current blobs before replay. No prior Lean roots are credited pending
successful replay, and no historical mapping, release gate, proof
assignment or solver credit changes.

### Chained and reassigned reference loans (2027-01-01)

Upstream `6cf51717238ea03c517026f17e669532ca3f4cd2` since
`410666195c85c0e4a5d79cf52083715cf72a109e` (nine new commits, 29 paths,
[#372](https://github.com/acoliver/andlang/pull/372),
[#374](https://github.com/acoliver/andlang/pull/374)). Pure merge
[a93808b3](https://github.com/acoliver/andlang/commit/a93808b3a986074a684c9628279a8daa6602a58e),
conversion first and upstream second parent. Independent Git merge-tree
`8a2256535107bf74ccab6831fd7108c47d93d94e` agrees with the GitHub tree.
Every upstream path is disjoint from changes on conversion since the
merge base. No new upstream Rocq source, audit member or generated
formal graph is present; no historical mapping is changed.

The new checker tracks exact owned places through reference chains,
retains an opaque backing place when an exact extension is not justified,
and merges exactness conservatively for identical places. Whole direct
reference assignment replaces that variable's loans; other stores can
add loans. Reachable joins retain both alternatives, while a returned
path must not flow into its successor. Loop/closure fixed points widen
growing field paths; deferred actions apply at scope exits, reachable
closure assignments at calls. Pattern binding, swap, replace and
assignment via mutable references participate in the flow. The three
new compile-fail files specify 27 diagnostic locations; three new
accepted control files have exact expected output. Source diagnostics
from both compilers, actual interpreter replay of accepted cases, native
runs, C-byte parity and Core observations are separate checks.

[RefLoanFlowDelta.lean](lean/transfer/RefLoanFlowDelta.lean) introduces
14 candidate reference lemmas: exact chained extension, opaque and
unowned fallback, partial extension, coverage of a widened prefix,
pointwise may-join and inexactness, whole assignment, preservation of
other variables and old loans for conservative stores, and identity of
unreachable paths. The model is a field-only abstract map; its
owned-storage check is supplied, not proved. It does not prove the
compiler's IR/path resolution or place-overlap checker, normalized
map representation, fixed-point termination or soundness, liveness,
defer/closure scheduling, alias/exchange transfer or exporter
correspondence. These remain new-delta proof obligations. Frozen
statements, independent kernel replay, permitted assumptions and two
reversed-statement negative controls are required. The 14 candidates
are pending kernel replay, not proof parity.

[ref_loan_flow_delta.py](lean/transfer/ref_loan_flow_delta.py) pins all
29 upstream blobs plus the two unchanged #385 fixture blobs. It checks
the exact 27 declared diagnostics (rejected programs are never run),
real self-hosted interpreter and native execution, stage0 native
execution and C bytes for the accepted cases, and attempts ordinary
`og`/`oc` on each case with independently replayed Rocq and Lean
verdicts. Refusals or disagreement remain pending, not proof credit.
[Research CI](../.github/workflows/conversion-ref-loan-flow.yml) runs
the inventory, coverage baseline and focused checks. Local Python
syntax, YAML and Git tree identity checks passed; kernel, runtime and
graph verification are queued. No solver is needed and none receives
proof credit.

**Retry #385.** The [prior exact delta CI](https://github.com/acoliver/andlang/actions/runs/53183312510)
passed its five kernel roots, frozen statements, coverage baseline and
self-hosted check/interpreter/native execution. The runtime harness
incorrectly requested a stage0 `interp` command that does not exist;
the [independent Ubuntu suite](https://github.com/acoliver/andlang/actions/runs/53183312397/job/164691769225)
subsequently passed 852 tests, including the fixture-expanded
interpreter, C parity and stage2 native gates. The new harness only
requests `interp` from self-hosted, and retries stage0 native and Core
observation against the unchanged #385 fixture (with the current
upstream test-gate hashes). Both ordinary graph exporters previously
refused the destructor-bearing fixture, status 3; retry is pending.
The historical backfill remains compiler-3's assignment.

### Abrupt operand emission (2027-01-01)

Upstream `410666195c85c0e4a5d79cf52083715cf72a109e` from
`c089275ec4b48810ee4287f7796bc48b6f8ade67` (two commits, seven paths,
[#385](https://github.com/acoliver/andlang/pull/385)). Merge
[3efce1da](https://github.com/acoliver/andlang/commit/3efce1dae33f7355e15181eca62d6984845d19b0)
preserves both histories and compiler-3's merged #270 work. Independent
Git merge-tree `4470ff74142402034da57ca458c3133763e7854b` matches the GitHub tree; the seven
upstream paths are disjoint from conversion changes. No new Rocq source,
audit command or audit member changes.

**New obligations.** If an operand's emitted result is `Val.Never`, stop
before emitting the parent call, structure or tuple, irrespective of its
static type. Unit is distinct from abrupt completion; already evaluated
owned operands must be dropped exactly once during the jump, unevaluated
operands and the enclosing operation must not be emitted. The regression
fixture covers a returning slice bound in a call (including a single argument),
a struct field and tuple element, plus a continuing bound in a two-iteration
loop. Its exact expected output is five drop lines and `done`; no unreachable
print or extra drop. Stage0 and self-hosted C must agree.

[OperandNeverDelta.lean](lean/transfer/OperandNeverDelta.lean) provides
five candidate reference lemmas for stopping, distinguishing unit, a fully
completed prefix, abrupt completion after a prefix, and suppression of
the enclosing operation. The held-token order is abstract; actual cleanup
insertion, path feasibility, source-to-model correspondence and general
emitter soundness remain unproven. Frozen statements, independent kernel
replay, axiom allowlist and reversed completion control are required.
[operand_never_delta.py](lean/transfer/operand_never_delta.py) pins the
seven changed blobs and checks actual source admission, Core export
(observation only), stage0 and self-hosted C bytes, real interpreters and
native output. The ordinary graph exporter must return an unconditional
true caller verdict with independent Rocq and Lean kernel replay; refusal,
conditional evidence or disagreement is not counted.
[Research-only CI](../.github/workflows/conversion-operand-never.yml)
runs these checks and the existing coverage baseline check. Only the
new formal paths and this ledger hash are added to the coverage baseline;
all historical mappings, roots, audit claims and retirements are retained.
Local Python syntax, YAML and exact Git tree checks passed. New runtime,
kernel and graph results are pending CI. No new axioms, holes, solver
witnesses or solver proof credit.

**Previous exact delta:** [debit run 53147459216](https://github.com/acoliver/andlang/actions/runs/53147459216)
at `88c5c82c` passed all 26 input pins, 19 debit, seven batch and six amounts
root checks (two repeated), stale and relabeled evidence controls and
real interpreter witnesses. The proof premises remain open as below.
The #270 integration preserved these inputs and the harness; no historical
coverage work is reassigned. Previous graph gaps and LLVM link failure
remain open, not converted by this emitter delta.

### Debit and batch proof pilots (2027-01-01)

Upstream `c089275ec4b48810ee4287f7796bc48b6f8ade67` since
`5cbe7a42717e093821c67878c29d8b18e580d348` (five commits, 24 new
paths exclusively under `formal/debit/`, PR
[#349](https://github.com/acoliver/andlang/pull/349)). Merge
[1c409b80](https://github.com/acoliver/andlang/commit/1c409b80eb404742fbb1ece89ac336310f9059d8)
preserves both histories; independent Git merge-tree
`5c67401222adf1dd4287921a94d670b56f727908` matches the GitHub tree.
No production compiler, Rocq theorem, gate or historical proof mapping
changed. The 24 upstream paths do not overlap #270's changed files.

The upstream pilots already use Lean 4.10.0. Preserve their exact
implementations and conditional claims; do not recast them as new
conversion lemmas. The [debit pilot](debit/README.md) selects 19 roots,
including the weak-provider fee-law counterexample. The
[batch pilot](debit/batch/README.md) checks seven roots including the
missing-fee counterexample, assuming payment bounds and snapshot agreement.
The [amounts pilot](debit/amounts/README.md) checks six roots (two reused
batch roots), deriving payment bounds from the executable `payable`
clause and refuting the relaxed cap. These are selected proof roots,
not a count of newly converted Rocq obligations.

[debit_delta.py](lean/transfer/debit_delta.py) pins all 24 new blobs and
the two existing input fixtures, generates fresh checked Core from the
verified self-hosted compiler, runs the independent upstream replay paths
over locally built objects with warning-as-error, rejects stale/relabeled
evidence and decoder mutations, and independently exercises the actual
interpreter with contracts on. It checks charged/waived and strong/weak
outputs, invalid payments, and a relaxed-cap admission witness. The
separate [research-only workflow](../.github/workflows/conversion-debit.yml)
also checks the delta inventory. Commands are serialized in fresh directories,
with a 2 GiB process-group RSS guard, timeout and host-memory check. No new
axioms, proof holes, solver proof credit or solver witnesses. No changes to
the imported proofs, reconstructed goals, byte pins or production release
gates. Local Python syntax and all 26 Git blob pins verified, workflow YAML
parsed. New independent kernel replay and runtime results are pending CI;
the upstream README reports its prior runs, not independent evidence here.

`front` remains open: no proof of elaboration from resolved source to
checked Core. Validator, decoder/shape and mathematical operation model
remain trusted; batch snapshot agreement and shared-borrow exclusion
remain premises where applicable. Contract execution is required. No
verification CLI, universal source/backend equivalence or completed
historical coverage is claimed.

**Previous interval results (conversion `6dd66de7`):**
[ref-temporary run 53121413432](https://github.com/acoliver/andlang/actions/runs/53121413432)
passed all seven candidate reference lemmas, all 11 rejection sites,
two focused tests and the legal Core/interpreter/native control. The ordinary
graph export is still unsupported for that legal control and four earlier
controls (status 3); no graph proof credit.
[LLVM run 53121413378](https://github.com/acoliver/andlang/actions/runs/53121413378)
passed the eight candidate lemma replays, 38 interpreter/native reference
cases and 77 focused package tests. The timing API adaptation compiled but
linking the native pilot failed on `-lLLVM` with the pinned official
21.1.8 ARM64 distribution. Backend parity remains unverified; prior 15/31
ordinary graph replays remain the verified subset. No new compiler delta in
#349 justifies changing those adapters in this merge, and the outstanding
results remain open for a subsequent new-upstream retry.

### Ref-temporary move admission (2027-01-01)

Upstream `5cbe7a42717e093821c67878c29d8b18e580d348` from
`e3d91f58f390bfe4fc57685de62a97e36283dabd` (three commits, 21 changed
paths, PR [#375](https://github.com/acoliver/andlang/pull/375), issue
#373). Merge [bd2d9706](https://github.com/acoliver/andlang/commit/bd2d9706c46f35f59044b487c6b053f5436ac103)
preserves both histories. Reconstructed all three input root trees and
independently confirmed clean Git merge-tree
`553307e68dfce3240cd36aaf526e6fdc91ec79b0`. There is no conflict with
existing conversion work or overlap of these 21 paths with #270.
No new Rocq source, audit mapping or historical proof inventory is added.

**New obligations:** the checker must preserve ref-temporary provenance
from declaration through finalized IR even when the local's storage
kind is const or var. Explicit takes and implicit moves of a marked
root must be rejected with E0530, including projected paths, without
rejecting a genuinely owned binding through this gate. A copy is not a
move; copy typing and the rest of the flow/ownership, projection,
origin, temporary lifetime and destruction checks remain separate.
Both compiler implementations must agree on exact rejection locations
and the legal control's output. The compiler-to-model relation and
general soundness are not established by local gate lemmas or fixtures.

[RefTemporaryDelta.lean](lean/transfer/RefTemporaryDelta.lean) supplies
seven **candidate reference lemmas** separating storage and ownership
marker and specifying explicit and ref-specific flow gates, root-path
decision, and the unmarked rule. It is not extracted compiler code or a
general borrow-checker theorem. Frozen statement checks, reversed
temporary-ownership negative control and independent kernel replay are
required. [ref_temporary_delta.py](lean/transfer/ref_temporary_delta.py)
pins the 21 changed upstream blobs, requires the two new rejection
fixtures' 11 exact diagnostic sites (never executes them), and requires
the one legal fixture's source check, Core export observation, real
interpreter and C-native output. It invokes ordinary graph exporters
for the new legal control and the four previously pending legal
controls, accepting only unconditional true verdicts with independent
Rocq and Lean replay; census stand-ins and conditional providers are not
credited. Focused exact upstream generated and parity tests run in
[research-only CI](../.github/workflows/conversion-ref-temporary.yml).
Checks are implemented but all new kernel/runtime results are pending.
Local Python syntax, exact path pins, workflow YAML and merged tree
are checked. No new axioms, solver witness or solver proof credit.

**Prior interval evidence, exact conversion `393000d67f1af07be4ccf8ee0fddd60ff683f592`:**

- [Discard and view lifetime run 53097331921](https://github.com/acoliver/andlang/actions/runs/53097331921):
  all 46 rejection sites, four warning sites, 25 focused tests and four
  legal control Core/interpreter/native observations passed. A fresh
  compiler `og` export of OgInstance.v was byte-identical and the
  concrete caller graph independently replayed in Rocq and Lean.
  Four legal controls had ordinary graph export status 3; those graph
  obligations remained open. The negative diagnostics and runtime results
  do not prove source-to-model correspondence.
- [LLVM/ownership run 53097331767](https://github.com/acoliver/andlang/actions/runs/53097331767):
  the eight prior arithmetic lemmas replayed; all 38 reference cases and
  77 focused package tests passed. Prior new-delta graph retries again
  replayed 15 of 31 roots, leaving 16 pending. The pinned official
  LLVM 21.1.8 ARM64 download and compiler bootstrap passed, but the
  upstream pilot build stopped before parity: `program_sources` now
  requires a mutable Timings argument and `owned` likewise requires it.
  The conversion-only pilot adapter supplies one disabled-timing object
  across those calls (as the upstream compiler's untimed clients do).
  The adapter and new exact API/input pins are for this previous
  new-upstream obligation only; the 38 execution, eight refusal,
  five path and damage control criteria are unchanged. Native backend
  parity is unverified until the retry passes.
- Full Rocq replay, documentation checks and the Ubuntu stage0 test job
  passed on that tip. MacOS jobs were still queued at observation.

### Discarded results and scoped view origins (2027-01-01)

Upstream `e3d91f58f390bfe4fc57685de62a97e36283dabd` from
`d93fd88dc6cd1de5b10a98eaf0e5f13de940ed8e` (15 commits, 83 changed paths;
PRs #363, #366, #368 and #370). Merge
[3b0c6510](https://github.com/acoliver/andlang/commit/3b0c651064358e33579d81bf6f94fa78c91156c2)
preserves both histories and every upstream path, including the moved
loop unit-context fixture. All three original root trees were reconstructed;
Git merge-tree independently agreed on `e0677b24021e31491845142115f4abfa7c7df49a`.
There was no conflict with existing conversion work. This interval changes
one generated formal graph, `formal/theories/OgInstance.v`, and four
oracle comments; no new audit mapping or general theorem is credited.
The historical proof coverage inventory remains compiler-3's assignment.

**New obligations, still open:** unit contexts discard inferred final
values without prematurely forcing unit or an unresolved instance;
inference and diagnostics must agree on the final resolved type.
Discarded patterns must close their binding frame once, in statement
scope, preserving operand and index evaluation, early exits, bounds
checks, destruction order and deferred calls across Core and C.
Returned or nested views keep their originating owner and the relevant
ancestor region live; the provenance relation must preserve field and
branch origins, including reassignment and defer, and disallow results
whose condition, block or result temporary ends before the view.
Positive controls must preserve legitimate live views and scope exit.
These are obligations for the compiler-to-model relation, not satisfied
by a local graph verdict or observed output.

The new compiler-generated OgInstance graph changes the discarded pattern
frame's control-flow and retirement points. [discard_view_delta.py](lean/transfer/discard_view_delta.py)
requires all 83 exact path identities (including the deletion), a fresh
unconditional `og` export byte-identical to OgInstance.v, and separately
replays eligible graphs through Rocq, extracted typed validator, and
Lean kernel. The four new legal runtime fixtures have explicit interpreter
and C-native output comparisons plus Core export observations; the eight
new or relocated check fixtures include 46 exact rejection sites and
four exact warning sites. Rejected source cases are not executed.
Upstream generated cases and affected ownership/diagnostic tests are
run through the focused test harness, retaining both compiler selections
for discarded-result conformance. [Research-only CI](../.github/workflows/conversion-discard-view.yml)
runs these checks on a freshly bootstrapped compiler. **All new execution
and graph replay results are pending**; Python syntax, workflow YAML and
the merged Git tree were checked locally. No new general Lean theorem,
new axiom, solver witness or new solver proof credit is claimed. Unsupported
exports, rejecting graphs for legal sources, or replay disagreement remain
open. The generated source is not an input listed in lean/inputs.sha256;
that manifest is unchanged.

**Completed checks on previous conversion tip `20b655068a66149bc8b54bbc68845483fb19413f`:**

- [Driver run 53090460189](https://github.com/acoliver/andlang/actions/runs/53090460189):
  seven explicitly named DriverDelta candidate lemmas independently
  kernel-replayed (77 declarations, 38 theorem constants including
  generated/internal declarations; propext), frozen statements and the
  shadowing negative control passed. 28 runtime/check observations and
  28 focused test cases passed. No general compiler or clock relation follows.
- [LLVM/ownership run 53090460015](https://github.com/acoliver/andlang/actions/runs/53090460015):
  eight named LLVM candidate arithmetic lemmas kernel-replayed (17
  declarations, eight theorem constants, standard Lean assumptions),
  frozen statements and the inverted-guard control passed. 38 reference
  interpreter/C-native cases, 46 Core exports and 77 focused package
  tests matched. Native LLVM parity remained blocked before execution
  because the ARM runner could not locate llvm-21-dev. Retry with the
  official ARM64 LLVM 21.1.8 release asset, pinned to its published
  SHA-256, without changing the actual parity/refusal criteria.
- Previous new-delta ownership retry independently replayed 15 of 31
  concrete graph roots (up from four), leaving 16 pending. Re-run the
  same scoped probes on this upstream compiler change; advance only
  the shared ownership_rules.rs pin, whose new rows do not replace the
  earlier probe corpus. LLVM module_parity.rs pin is likewise advanced
  for the changed upstream file, preserving the prior exact LLVM cases.
  No prior result automatically becomes evidence for this new tip.

### Driver stage boundary, timing, and constant-name resolution (2027-01-01)

Upstream `d93fd88dc6cd1de5b10a98eaf0e5f13de940ed8e` from
`08a5a03b8f1c92431e892e7ede276b03236639cb` (nine commits, 27
changed paths, PRs #356, #360 and #362). Merge
[cbdfb78b](https://github.com/acoliver/andlang/commit/cbdfb78b947e44f31620e957ccaa25123e566a85)
preserves both histories; all three original root trees and the clean Git
merge tree `13dde3426746be3ffecf17fd881d468362f40a6c` were independently
reconstructed and checked. No new Rocq proof source or direct proof
inventory mapping is introduced; no historical #268 work is performed.

**New obligations, not yet discharged:**

- Syntax-only standalone checking stops at lex/parse, and package checking
  parses the loaded module graph but remains before expansion, semantic
  checking, flow, borrow and codegen. Prove correspondence for loader order,
  import traversal, syntax warnings and diagnostics, fixes, generated AST
  and manifest errors. The loader moved entry expansion after import
  collection; its resulting AST, identity, diagnostics and generated
  test/derive obligations need correspondence, not just acceptance.
- Timing records stage order and a nonnegative duration on stderr without
  changing the returned result, emitted C, runtime observations, or
  diagnostics. Timing-disabled mode must not read the clock. The
  clock/FFI contract, POSIX/Windows conversion into u64 (including
  overflow, wrap, failures and clock monotonicity), and full trace
  noninterference are unproved.
- Constant lookup gives a declared item precedence over the bare prelude
  name; otherwise the exact spelling `None` requires the expected generic
  Option enum instance and its zero-field variant. The correspondence
  from compiler lookup and expected-type instance to constant evaluation,
  Core value and C/interpreter static representation remains open.
  Unknown method receiver resolution must retain the exact E0305 name
  span after built-in, module and type paths, not produce a path refusal.
- New selected-compiler test routing, including formal examples, is an
  execution check, not a proof. The upstream release gates are unchanged
  relative to this main; its no-fail-fast changes are preserved.

[DriverDelta.lean](lean/transfer/DriverDelta.lean) gives seven candidate
reference lemmas for exact expected-instance fallback, shadowing,
misspelled names, stage boundaries and attempted-stage traces, and
conditional mathematical duration. It does not extract or certify compiler
code. Frozen statement checks, an incompatible shadowing negative control
and independent kernel replay are required; actual elaboration/replay is
pending. No holes or new assumptions are introduced, and no solver witness
or proof credit is claimed.

[driver_delta.py](lean/transfer/driver_delta.py) validates all 27 exact
upstream Git blob identities and extracts the actual generated Rust
constant/receiver/path cases. Local pin comparison, source extraction,
Python syntax and workflow YAML checks passed. Fresh compiler bootstrap,
located rejection diagnostics, checked Core exports, real interpreter
and C-native observations, exact stage traces and the focused upstream
tests are queued via [research-only CI](../.github/workflows/conversion-driver-delta.yml);
no runtime, Core or theorem claim is credited before these checks execute.

**Retries of outstanding new upstream deltas (not #268):** on the previous
tip the 38 interpreter and C-native LLVM pilot cases matched, 46 Core
exports were observed and 77 focused package tests passed. This does not
prove backend equivalence. Four arithmetic candidates left an unsolved
branch: use explicit nested tactic cases without changing the statements.
The prior LLVM native run selected an x86 host triple despite only
initializing AArch64; retry on an AArch64 runner requiring the same LLVM
21.1.8, with all 38 execution cases, eight refusal cases, five name checks
and the damage control still required. Exact newer pins replace only
the four shared source/test inputs changed in this interval; the previous
LLVM case census and corpus are unchanged. The original ownership retry
replayed four concrete graph roots, leaving 27 pending. Some false
exports were incorrectly excluded because the compiler prints the normal
located rejection on stderr: the retry accepts exactly one such line for
a false graph, still requiring exact source diagnostics, status, verdict
and independent replay. It does not remedy disagreeing or missing graphs.
The previous green source/runtime checks are not automatically promoted
to current-tip proof credit.

### Isolated LLVM checked-integer pilot and module diagnostics (2026-12-31)

Upstream `08a5a03b8f1c92431e892e7ede276b03236639cb` from
`aea77792cc0b7db7d82ed2b7eb0af3bd449ffab9` (23 commits, 65 changed paths,
PRs #347 and #350). Merge [9dcd69fb1](https://github.com/acoliver/andlang/commit/9dcd69fb1b690b736fc8d9ed9132888547a1048f)
preserves both histories and every new upstream blob; independently
reconstructed all three root trees and obtained the same clean Git merge
tree. No new Rocq theorem source is introduced by this interval.

The opt-in LLVM pilot declares functions before lowering, maps Core blocks
and argument slots, rejects recursion and unsupported Core forms, and
guards checked signed i64 arithmetic before emitting the relevant operation
(or, for add/subtract, checks the wrapped result's sign). It must preserve
call argument order, return/unit semantics, source site and panic status,
division/remainder exceptional paths, arithmetic right shift, signed count
interpretation, conversions and object path termination. **The LLVM
lowering/ABI/runtime relation is not proved.** In particular the guarded
operations must dominate all uses, the i128 multiply must preserve the
full mathematical product, and the bitwise sign test must match the
mathematical sign predicate. Division/remainder truncation and exceptional
cases, arbitrary control-flow, recursion/refusals, all non-i64 arithmetic,
and ownership/drop/foreign/runtime behavior remain outside the new model.
Do not infer general backend equivalence.

[LLVMPilot.lean](lean/transfer/LLVMPilot.lean) is a new **candidate
integer guard model**, not a translation of generated Core or LLVM IR.
It states eight lemmas for the one-correction signed add/sub range and
sign guards, signed narrowing range and fixed point, mathematical
wide-product roundtrip and signed shift-count guard. Exact statement
checks, an inverted-guard negative control and independent Lean kernel
replay are required. Actual elaboration/replay is pending. No new
assumptions, holes or solver proof credit are intended.

[Focused replay](lean/transfer/llvm_pilot_delta.py) verifies the exact
65 upstream Git blob identities and the 38-execution/8-refusal fixture
census. Both static checks and Python syntax validation passed locally.
The reference mode exports actual checked Core (records export hashes
separately), compares all 38 interpreter and C-native executions to the
upstream exact status/stdout/stderr table, and observes Core exports
for the eight separate refusal fixtures without executing recursive
controls. The LLVM mode requires LLVM 21.1.8 and runs the upstream
three-backend harness: 38 exact matches, eight exact no-object refusals,
five exact object output-name lengths and one omitted-add-check negative
control. It cannot substitute interpreter results for LLVM results.
New runtime and generated Core observations are pending actual CI.
No solver witness is claimed.

The #350 module/package changes add located E0200/E0203/E0305/E0306,
preserve argument errors after a private method denial, distinguish
dependency physical diagnostics from stable runtime/facts paths, reject
unshadowed module-qualified types and invalid mapped dependency entry
files, and remove Rust-only test pins. The focused module_parity,
package and package_deps suites must run against the verified self-hosted
compiler. The module-resolution/visibility/type/path correspondence
obligations remain open; accepting a previously pending derive case
does not prove correspondence. Existing release gates are unchanged.

[Research-only CI](../.github/workflows/conversion-llvm-pilot.yml)
requests the pinned Lean replay, real interpreter/native and LLVM
comparisons, the scoped inventory since the previous main, focused
module tests, and retries only the previously outstanding new ownership
deltas. Exact previous cleanup diagnostic correction is restricted to
the two introduced illegal source rows (E0505 at 2:75 and E0506 at 1:74);
do not count the corrected expectation until retested. Historical #268
is not included. Pending graph and source-to-Core correspondence work
is not a proved result.

### Held operands, temporary destruction and unmatched-pattern paths (2026-12-31)

Upstream advanced again during the application debit transfer, to
`aea77792cc0b7db7d82ed2b7eb0af3bd449ffab9` from
`c6b36c62eea620bc17302548e86486ed19d28b19` (17 commits, 34 paths).
The clean three-way merge retained all 34 blobs and was independently
verified by Git. These changes preserve the release gates while
changing the implementation and source/shadow ownership boundary.

**New obligations (not discharged):** previously evaluated owned
operands must be held in the current temporaries frame until the
aggregate, assignment or callee takes ownership, and dropped in reverse
registration order on a later `?`, return, break or continue.
Successful release must remove only the held operands, not interleaved
statement temporaries. Core materializes a slot only when destruction
requires it; both emitters must agree with the actual interpreter,
including assignment index jumps and partial accumulation. A
non-consuming `take` produces an owned temporary needing exactly one
statement-end destruction. A pattern binding a non-copy part of a
temporary or taken value whose containing type implements Drop now
rejects (E0532); whole bindings, copy fields and through-reference
bindings have different permissions.

Source flow now splits the true/false outcomes of `is` and `!`,
preserves unmatched scrutinees in pattern-or-else (except a `take`
of the input), and feeds the successful guard state to the body.
The shadow pilot still loses these distinctions: ten reclassified
legal rows are explicitly `LegalPending` (four let-else and six
guard cases), not accepted proofs. Follow #348 as an upstream
dependency when it merges. Do not weaken new source checks or require
the pilot to remain broken after the dependency lands. Two new illegal
let-else cases remain source rejections.

[Focused driver](lean/transfer/operand_cleanup_delta.py) checks the
four exact new successful fixture outputs in the real interpreter
and native execution, all six E0532 positions in the new rejection
fixture, and the thirteen introduced/reclassified embedded source
cases. It records actual graph census/exports and requires replay of
unconditional agreeing graphs using the existing extraction/Lean
kernel route. A missing/refused/disagreeing graph is pending.
`--runtime-only` explicitly excludes graph verification. The focused research-only CI also requests the runtime-only mode
on the new cleanup delta using the same fixed-point compiler. It does
not count a compiler verdict as proof. Source fixture hashes (11),
exact extraction of the 13 Rust rows, and the 10 upstream pending
labels were verified locally. Subsequently the fixed-point compiler
passed all 15 interpreter/native executions and six exact E0532 positions
[Actions evidence](https://github.com/acoliver/andlang/actions/runs/53037248896/job/164227825854).
Both illegal rows rejected, but the first raised E0505 instead of the
probe's E0506 expectation; the exact diagnostic correction is pending
retest. No graph kernel replay was requested in that runtime-only job. Run the focused probe with the pinned tools
and fresh compiler:
`python3 -B formal/lean/transfer/operand_cleanup_delta.py /absolute/andlang3 --output /tmp/operand-cleanup.json`.
Also run `python3 -B formal/port.py --since c6b36c62eea620bc17302548e86486ed19d28b19 --pending`,
changed ownership/flow/module-parity/interpreter tests and upstream
release gates. The upstream source correspondence and cleanup proofs
remain pending; no solver proof credit. Historical backfill #268
remains separate.

### Application debit admitted-success model (2026-12-31)

Upstream `c6b36c62eea620bc17302548e86486ed19d28b19` from
`102566d1b09ac1e55df511da6a5e46665a976e1c` (three commits, six
paths; PR #324). All six upstream file blobs are retained unchanged;
the merge tree was independently reproduced by Git. The new standalone
Rocq file in `cases/adequacy/ApplicationDebit.v` is outside
`_CoqProject`, so the ordinary release gate and the existing
`port.py` manifest inventory alone do not check its four assumption
queries. Its hand-written natural-number model is not the older
D028 Paid/NSF model or a compiler-generated Core proof.

**New transfer candidate, pending actual replay:** [ApplicationDebit.lean](lean/transfer/ApplicationDebit.lean)
mirrors all six definitions, the exact i64 maximum and the four audited
propositions with the same admitted-domain conjuncts and Nat subtraction.
The stronger body returns 68; the waived-fee body can satisfy the weak
clause and return 70. Three supplementary model-only statements expose
the admitted subtraction bounds, strong determination, and two distinct
weak observations. None establishes source/checked-Core correspondence,
the semantics of actual i64 subtraction, call permissions, clause
definedness, totality, service, or law preservation at an app1 boundary.
The positive statement checks freeze the six definitions and four
theorem types. A separately elaborated weak-as-strong misuse must fail
by type mismatch. [Independent replay](lean/transfer/ApplicationDebitReplay.lean)
loads the compiled candidate into a fresh Std environment and checks
all seven required roots and transitive assumptions; no new local
axioms, source-level unsafe/partial declarations or skipped roots are
permitted. As in the existing replay checker, generated unsafe runtime
artifacts are not part of the logical environment.

The [delta driver](lean/transfer/application_debit_delta.py) pins all
four upstream proof/audit and .and source files, requires exactly the
four audit names, checks reference Rocq compilation/audits/kernel,
and runs both exact programs through the genuine interpreter and
compiled executable with `--contracts=all`. Expected outputs are 68
and 70, respectively. Source hash checks, the changed-source rejection
control and Python syntax/import checks passed locally. These are
harness controls, not evidence that the candidate Lean proofs
elaborated or that the compiler executed the programs. Upstream's
[worked example](../docs/verification-application-debit.md) reports
Rocq 9.3.1 and real runs; the introducing paragraph in
`docs/verification.md` still says the Rocq file has not been
kernel-checked. Keep that distinction visible; independently check
the standalone file rather than crediting the documentation.

The first focused Actions run (53036549336 at a521ee8c) passed the
standalone Rocq kernel/assumption job. Lean 4.10.0 elaborated the model
and frozen statement checks, but independent replay stopped on a
compiler-generated unsafe runtime artifact (correct._cstage1). The
checker now follows the existing Replay.lean artifact exclusion and
the driver rejects source-level escape hatches before compilation;
the corrected checker independently replayed all thirteen logical
declarations and seven theorem constants on Lean 4.10.0, with transitive
assumptions propext and Quot.sound, and the statement/negative checks
passed [Actions evidence](https://github.com/acoliver/andlang/actions/runs/53037248896/job/164227825412).
The interpreter job subsequently passed, with real
interpreter and native results 68 and 70 respectively at a521ee8c
[Actions evidence](https://github.com/acoliver/andlang/actions/runs/53036549336/job/164225496072). These are executions of both exact sources,
not model-to-Core correspondence.
Local Git transport still fails certificate verification and the
pinned compiler/provers are unavailable. A separate research-only,
read-only-permissions GitHub Actions workflow requests all three
focused observations at the new tree without changing existing release
gates. Do not count any job until its exact result is observed.
Reproduce locally with Lean 4.10.0, Rocq 9.3 and a fresh fixed-point
compiler:

```sh
python3 -B formal/lean/transfer/application_debit_delta.py --lean
python3 -B formal/lean/transfer/application_debit_delta.py --reference
python3 -B formal/lean/transfer/application_debit_delta.py --compiler /absolute/andlang3
python3 -B formal/port.py --since 102566d1b09ac1e55df511da6a5e46665a976e1c --pending
```

The #317 live-pattern delta and #268 historical backfill remain separate.
No solver proof or solver witness is claimed. The current static verifier
does not prove these Andlang programs.

### Live loans across binding-pattern moves (2026-12-31)

Upstream `102566d1b09ac1e55df511da6a5e46665a976e1c` from
`8ac3337022984ba10953e3772a49d6f3dd95e1e4` (five commits, ten paths;
PR #317). The stage0 and self-hosted checkers now visit moving binding
patterns, including moving `is` patterns: collect the actual binding
paths, ignore copies and paths through references, and reject each
moved non-copy place with an intersecting live loan. An E0603 at the
binding statement is distinct from a later use-after-move; preserve
the existing scan when no conflict has been reported. Both histories
and all ten upstream paths are preserved unchanged; the disjoint
merge tree was independently verified with Git.

**New upstream obligations, pending:** connect pattern binding-path
extraction to the places actually moved by lowering, including
tuple/field and nested enclosing paths and the successful
pattern-or-else and branch paths. Establish disjoint-place, last-use,
copy, and through-reference exclusions, and that loop and branch
liveness preserves later uses. Relate source rejection and exact
diagnostic position to the corresponding graph operation (or record
a source-only refusal with no graph). These are new delta obligations,
not an assertion of validator or source-checker completeness.

[Focused transfer probe](lean/transfer/live_pattern_move_delta.py)
targets the exact two new upstream fixtures. It requires the nine
E0603 positions (28:15, 36:12, 44:16, 52:15, 60:15, 68:22, 76:15,
85:19, 95:19) without other diagnostics, and exact real-interpreter
and native output from the four legal neighbors (disjoint part,
last use before move, copy, borrow). It isolates the thirteen case
functions with unchanged diagnostic line numbers, records compiler
census/export attempts and distinct verdicts, and requires kernel
replay of actual unconditional graphs through the existing Rocq
extraction/Lean validator route. A missing or refused graph is
pending, never success. Even a replayed concrete graph alone is not
a general source correspondence proof. No new theorem, axiom, solver
proof or solver witness is claimed. The Python isolation and diagnostic
comparison controls passed (13 isolates and four controls; exact
upstream fixture blob hashes matched); these are static harness
checks, **not compiler or kernel results**.

**Replay blocker:** no accessible complete bootstrap checkout and no
local Lean, Rocq, Cargo or Z3 toolchain. The normal Git fetch failed
certificate verification; the connector could not retrieve the
bootstrap seed blob. No compiler-generated graph or interpreter output
has been observed for this delta. Run the focused probe on a freshly
built compiler with the pinned provers:
`python3 -B formal/lean/transfer/live_pattern_move_delta.py /absolute/andlang3 --output /tmp/live-pattern-move.json`.
Also run `python3 -B formal/port.py --since 8ac3337022984ba10953e3772a49d6f3dd95e1e4 --pending`,
the changed ownership/fixture, interpreter, module-parity and
self-host tests, and the upstream release checks. Retain this delta
as pending until genuine replay and source correspondence evidence
are available. Historical backfill under #268 remains separate; do
not count or duplicate it.

### Verification specification and non-regression gates (2026-12-24)

Upstream `aecd5a104b50e7de6fa2bf25705c49de8778e647` from
`962e60f2de906ba0fadb176be4003af67ba5e5f6` (nine commits, 16 paths;
upstream PRs #276 and #277). This is a specifications, documentation and
test-harness delta, not a compiler implementation or Rocq/Lean theorem
source delta. All 16 upstream paths are retained unchanged. Do not turn
known pending features into successful proofs or require them to remain
broken: only the named baseline ownership gaps and named foreign-model
refusals are tolerated; wrong diagnostics, unexpected refusals, output
differences and timeouts still fail the upstream gates.

Fresh bootstrap fixed point: stage2 and stage3 C SHA-256
`b7d28528321dddad3f186edd8179f1a1b88dc8aead77403a073cc4f3cb8d12d0`
(byte-identical to the previous upstream), stage3 executable SHA-256
`43cafcbc368b30e7d8471bd9706928e515aa4a633ba64b70171d47ed1afab62e`.
Self-check, pinned input hashes, four port tests, document link check
and the inventory (470 sources, 92 audit files) succeed. Strict ownership
harness has 22/22 legal/illegal pairs correct, zero pending or failures,
both with interpreted and native legal-neighbor execution. Eight
isolated policy controls test named baseline acceptance, strict/unnamed
rejection, correctly closed gaps and erroneous rejection locations,
codes, paths and statuses. These are harness controls, not proofs.

[Focused replay runner](lean/transfer/verification_spec_delta.py) and
[exact observations](lean/transfer/verification_spec_evidence.json):
all three new foreign-abs refusal sources retain exact output prefixes,
status 3 and function-number diagnostics; the uncalled case executes
normally in both backends, and the closure has the expected Core
refusal stub. All three execute correctly with the explicit abs model
and no usable C compiler. All six named default refusals name an
unmodeled function; explicit abs makes the cfg fixture agree with
native execution, and the other five still name missing models.
Text-pointer native output agrees with the specification; Core
interpreter still refuses before producing output. Non-root
`@test` still emits the specified E0200. The parenthesized structure
pattern runs; the unparenthesized pattern rejects. The repeated
trait-contract fixture prints 6 in both backends; the strengthening
fixture rejects at E1104 21:9 and E0200 37:8. The illustrative report
span is 22 UTF-8 bytes; this is a documentation check, not a
`verify` implementation.

**New generated graph evidence, pending kernel:** the three changed
foreign-refusal fixture sources produce new exact `oc` graph exports
with compiler verdict true, each explicitly conditional on `abs`.
Their source/export SHA-256s and statuses are recorded separately.
The runner's `--replay` mode requires exact Rocq and Lean kernel
replay, using the existing caller-graph replay path; this run could
not perform it (both tools unavailable). No provider proof or solver
proof credit. These are real interpreter observations under an
explicit model, not solver witnesses. Re-run only this delta with
`python3 -B formal/lean/transfer/verification_spec_delta.py /absolute/andlang3 --replay`
on the pinned provers. The earlier guard-scope replay backlog is
unchanged. Cargo is unavailable: Rust-only module static, alias,
derive and test-policy tests and the full 585-fixture comparison
remain unrun locally. The upstream release gates remain intact.

**New specification obligations, not implemented/discharged:** prove
the revised trait contract inclusion and inherited check semantics;
derive report owner/site IDs from resolved instances, use the exact
row-type spatial spans and application (not step) identity for
argument checks, distinguish a two-result determination weakness
from refutation, and enforce policy-selected determination at
`--strict --contracts` or require total where policy demands it.
Tactic changes moving observable panic positions must invalidate the
affected executable object. Four simulated runtime bindings
(`and_rt_arg_count`, `and_rt_arg`, `and_rt_arena_generation`,
`and_rt_cstr_len`) require separate agreement premises from the
actual host runtime; 26 interpreter bindings are not 26 provider
proofs. This clarifies future verification obligations, not proof
parity or an implemented user-program verifier.

### Match-guard move scope and failed-guard destruction (2026-12-24)

Upstream `962e60f2de906ba0fadb176be4003af67ba5e5f6` from
`548d53f1af81359353168e6f94bf81409e660055` (one commit, 35 paths).
Preserve the compiler, specifications, upstream Rust tests and release
checks unchanged. The guard-move rule in the preceding entry is now
historical: each arm starts from the state before earlier guards;
E0530 forbids moving values declared outside the **innermost** match
guard, including the arm's pattern bindings. A failed guard may execute
assignments but does not initialize an earlier unavailable place for
later arms. A defer is checked at its lexical registration site, and
MIR restores that guard mask when it executes, not the mask of a jump
that triggers it. Closures have independent move/frozen-local rules.
Core lowering now cleans up successful `is` bindings on guard failure;
both C emitters drop the failed guard's live owned bindings and initialize
full pattern parts with the normal drop-flag mechanism.

**New correspondence obligations, not discharged:** declaration-span
containment must correspond to the active lexical guard, including
nested guards, arm bindings, field moves and implicit receiver moves.
Prove that a failed guard cannot consume a pre-existing value, that
restore of the outer mask occurs at every continuing boundary, and that
the source join is sound for the true/false and diverging guard paths
without counting assignments as definite initialization in later arms.
For defers, establish that the registration mask is preserved through
LIFO unwind, including nested returns and continues; for closure calls,
show that captured owners remain frozen despite the independent guard
context. Establish Core and C cleanup correspondence for guard-local
`is` bindings, including partial/nested pattern initialization,
short-circuit failure and destructor exactly once, without unearned
drop flags. A graph verdict alone cannot establish these source and
emitter obligations. No new axioms, holes, or Z3 solver proof credit.

Fresh stage2/stage3 bootstrap fixed point: both emit C SHA-256
`b7d28528321dddad3f186edd8179f1a1b88dc8aead77403a073cc4f3cb8d12d0`.
Final stage3 binary SHA-256
`7f754e3b81718547d84a61ce0d0726cf2c2bea119f8230d576b4f00748cc264e`.
Self-check, pinned input hashes, inventory (470 sources, 92 audit files)
and four port tests pass. All three changed/new runtime fixtures
(`match_guard_assigns`, `match_guard_is_dropped`, `pattern_binding_parts`)
reproduce the exact upstream outputs both in the real Core interpreter
and in native execution via the new compiler. `match_guard_move`
rejects with exactly six E0530 diagnostics (17:18, 25:18, 35:30, 46:29,
54:54, 62:38). Cargo is unavailable; the upstream Rust test suite has not
been run locally.

[Full pin observation](lean/transfer/guard_scope_pin_evidence.json):
2,066 rows = 1,526 ok, 503 pending, 37 improved, zero mismatches.
2,047 prior rows retain identical entries; six prior classifications
change to IllegalUnbuilt with source E0530 and no graph. Thirteen new
pins: five graphs accept and the legal interpreter controls match
exactly; six illegal moves reject at E0530 and refuse graph export.
Two explicit upstream holes remain:
`patterns_gm_f_clears_scrutinee` is source-admitted with a false graph
(PC 24/function 1), and `patterns_gm_f_closure_changes_view` is
source-admitted and graphless. Neither illegal fixture was executed.
Six new graphs (five true and one false) require independent kernel
replay; the twelve new/reclassified graphless rejected pins receive
no graph proof credit.

[MIR observation](lean/transfer/guard_scope_mir_evidence.json):
392 prior cases plus six affected/new template and runtime fixtures,
398 compared. Eleven new/changed or corrected entries; 387 prior
observations unchanged. The active manifest has 396 entries (158 true,
172 false, 66 graphless). Three former false graphs
(`ic_guard_move_bad`, `defer_jump_guard_bad`, `up_match_guard_move`)
are now E0530 graphless; former graph identity and diagnostic retained
in the evidence. Three template-built guard moves now reject at E0530
and refuse export; `pat_guard_clone` exports true (its upstream main
is empty, not a substantive execution of the guard).
`up_match_guard_assigns` has a changed true graph and verified actual
output. The two destructor runtime fixtures refuse export with
`not yet ported: a value of D, which has a destructor` (function 0,
exact quoted diagnostic in JSON); keep this independent of the
OC-specific refusal manifest, no graph proof credit. The unchanged
`owned_field_index` ordinary OG test still refuses computed index
export; source now E0530 instead of E0505 and the previous false OC
graph refuses to build. The old OC observation is retained.

**Exact-site reconciliation with compiler-3:** the
[independent replay report](https://github.com/acoliver/andlang/issues/268#issuecomment-8038992274)
on the prior main/conversion combination found two failing sites in
each of `defer_jump_guard_bad` (function 1, PCs 83 and 16) and
`defer_jump_move_cont_bad` (function 1, PCs 30 and 25). Old graph
bytes and both operations are preserved in the evidence. The former
is now a source refusal, not a one-site graph rejection. The latter
has byte-identical graph SHA-256
`b7556d17b4a84c7a9775dd5d0895aee9e892f635bcfe1edfd3b5166700017f5e`;
the replay manifest now pins both PCs and exact move-call operations,
maintaining the existing independent two-site and negative controls.
This is an explicit candidate correction based on compiler-3's report
and observed graph bytes, pending local kernel replay, not a new
exhaustiveness proof. Historical backfill remains with compiler-3.

The previous full census (prior defer/guard delta) completed at 4,287
valid, 3,939 transitively closed, 348 valid under foreign premises.
The new [full census](lean/transfer/guard_scope_census_evidence.json)
contains 4,288 valid / 3,940 transitively closed / 348 valid under
foreign premises, no rejected/refused/unknown/budget/escape rows.
Keyed comparison shows no removed or changed rows and one new closed
function: `u0:oc_guard:guard_test`. This is compiler observation, not
a kernel proof of the new guard policy.

Reproduce from the root using absolute `OLD` (previous stage3) and
`ANDC` (current stage3), with root std/runtime available:

```sh
git show 8dc65aa8c13576d6323319418c742a9a9b787fe7:formal/lean/transfer/pin_evidence.tsv > /tmp/prior-pins.tsv
python3 -B formal/lean/transfer/guard_scope_delta.py --before "$OLD" --prior-ledger /tmp/prior-pins.tsv --ledger /tmp/guard-scope-pins.tsv --evidence /tmp/guard-scope-pins.json
python3 -B formal/lean/transfer/guard_scope_mir.py --before "$OLD" --candidate /tmp/guard-scope-mir.json --evidence /tmp/guard-scope-mir-evidence.json
python3 -B tools/oc_census_sharded.py "$ANDC" compiler /tmp/guard-scope-census.tsv 3
python3 -B formal/lean/transfer/ownership_mir.py --case defer_jump_move_cont_bad --case up_match_guard_assigns --case pat_guard_clone
python3 -B formal/lean/transfer/ownership_pins.py --case patterns_gm_t_own_local --case patterns_gm_t_body_moves --case patterns_gm_t_defer_own_local --case patterns_gm_t_defer_outside --case patterns_gm_t_closure_own_local --case patterns_gm_f_clears_scrutinee
```

Lean check stopped because the pinned executable is unavailable; MIR
replay stopped because Rocq is unavailable. The six new pin graphs,
changed guard-assignment graph, new clone graph and corrected exact-site
case still require actual independent kernel replays. No new solver
witnesses were introduced by this delta. Unresolved obligations and
graphless/unsupported work remain open, not converted.

### Defer jump flow and failed match-guard state (2026-12-24)

Upstream `548d53f1af81359353168e6f94bf81409e660055`, from
`0adee6dbccc926467edcfb0850b57ed7faa79843` (three commits, 17 paths).
Keep Rust stage0, self-hosted source, the specification and all release
checks exactly as upstream. No Rocq proof/assumption or solver change.

- `4ab39bda`: returns the state after running defers from the loop's
  saved depth, rather than joining the pre-defer state. MIR lowers
  the departing defers in reverse registration order after computing
  a break value, before retiring exited bindings or stepping a continue.
  A jump crossing a defer under a held loan remains unsupported.
- `64414d21`: if a guard ran and failed, later arm entry conservatively
  joins the pre-guard and post-guard states. Neither a guard assignment
  nor a pattern excluding the guarded arm restores a moved value.
  `548d53f1` specifies that rule explicitly.

**Independent source-correspondence obligations, pending:** show the
defer stack suffix corresponds to the exiting lexical scopes at the
specific target depth; the output of LIFO execution is the state at
the break/continue join, and the break value is computed before the
deferred effects. Retain any outer defers, reject unsupported loan-held
exits, and account for diverging or unfinished deferred blocks without
claiming a return. For match guards, the state on the false path must
include all executed guard effects (including short-circuit paths)
and the conservative source join must not manufacture availability;
prove that actual branch/guard/cleanup graph transitions correspond to
it and preserve destruction/drop flags. These obligations do not
duplicate compiler-3's historical cleanup or validator theorem work.
The source rejection now covers the prior failing-guard-move case of
#217; this does not imply that other #217 cases are fixed.

Both fresh C-seed builds reach the byte-identical stage2/stage3
fixed point. New C SHA-256
`e3246988f65d007ff8850481ba289e81e0671a2edda0ef2619e3bb4b12c93de8`;
preceding hash reproduces the prior ledger. Compiler self-check,
470-source/92-audit inventory, four port tests and pinned input hashes
pass. Both new run fixtures match their upstream `.out` files in the
actual Core interpreter. The two new compile-fail fixtures produce
exactly the specified three E0505 diagnostics, at 15:15 and 14:24,
24:15 respectively. Cargo remains unavailable locally.

The [MIR comparison](lean/transfer/guard_defer_mir_evidence.json)
observes 381 previous case identities plus 11 new upstream cases.
Of the prior cases, 377 are unchanged; the four changed are the
three retired defer-refusal strings (retained as controls) and
`ic_guard_move_bad`. The latter now rejects at source E0505 with
unchanged false graph (PC 37/function 3). Two retained unconditional
jump cases are now admitted and interpret correctly, but still refuse
graph export (block end not reached). The retained moved-before-break
case now exports false at PC 32/function 3.

Seven new conditional-jump cases export the expected graphs: three
true, four false. The legal break, continue and outer-defer controls
produce `1\n`, empty output, and `a\na\na\n` respectively.
The new guard-assignment conformance fixture exports true, and the
new guard-move compile-fail fixture exports false. The new defer
conformance run and compile-fail fixtures still refuse graph export
(unreachable block end). All seven legal interpreter controls match
their expected outputs. No illegal source was executed.
The [manifest](lean/transfer/ownership_mir_cases.json) updates the
upstream fixture digest and preserves old rejected/refusal controls;
its new rejection locations are **candidate first diagnostics**,
not independently checked exhaustive locations. All ten newly
tracked actual graphs need kernel replay (including the promoted
old refusal; the guard-move existing graph retains its identity).
The four graphless cases above have no graph proof credit.

Full scan of all 2,053 existing pins: 1,509 ok, 505 pending, 39
improved, no mismatches. Two prior IllegalHole rows now reject at
source E0505 as well as in the graph:
`ownership_rules_b15_f_guard_move` and
`ownership_rules_b15_f_guard_move_nested` (both false, PC 15/function 1).
Their graph identities did not change and no new replay credit is
claimed. All 2,051 other rows are byte-identical. The
[pin comparison](lean/transfer/guard_defer_pin_evidence.json) describes
the two changed source observations; the active ledger retains their
previous pin policy classification and graph evidence.

The full compiler census was launched; its comparison is pending
until the new full result is available. Do not infer a census
improvement from the finite fixture results. The preceding compiler
census remains 4,287 valid / 3,939 transitively closed, with 348
foreign-premise cases.

Reproduce with the preceding and new compiler binaries, root `std/`
and `runtime/`, and absolute `ANDC` and `OLD`:

```sh
git show 6e4a5b296708aba71b83941e6652872fc13c8a34:formal/lean/transfer/pin_evidence.tsv > /tmp/prior-pins.tsv
python3 -B formal/lean/transfer/guard_defer_delta.py --before "$OLD" --prior-ledger /tmp/prior-pins.tsv --ledger /tmp/guard-pins.tsv --evidence /tmp/guard-pins.json
python3 -B formal/lean/transfer/guard_defer_delta.py --mir --before "$OLD" --evidence /tmp/guard-mir.json --candidate /tmp/guard-mir-candidate.json
python3 -B tools/oc_census_sharded.py "$ANDC" compiler /tmp/guard-census.tsv 3
python3 -B formal/lean/transfer/guard_defer_delta.py --replay /tmp/guard-pins.json
python3 -B formal/lean/transfer/ownership_mir.py --case defer_ref_loop_break_bad --case defer_jump_break_good --case defer_jump_cont_good --case defer_jump_guard_bad --case defer_jump_move_break_bad --case defer_jump_move_cont_bad --case defer_jump_outer_good --case defer_jump_read_moved_bad --case up_match_guard_assigns --case up_match_guard_move
```

Lean/Rocq kernel replay is not available in this environment. Do not
treat compiler observations, a diagnostic PC, or an interpreter output
as proof of graph verdict, exact-site or source correspondence. No new
axioms, holes or Z3 witness obligations/solver proof credit.

### Collapsed iterator key formatting (2026-12-24)

Upstream `0adee6dbccc926467edcfb0850b57ed7faa79843`, from
`4d3cb9c10f4a3f791905e1031fca86b1c50c5efb` (one commit, two
changed files). Preserve both upstream paths unchanged; no Rocq
proof, audit, solver or release-gate changes. Fresh C-seed bootstrap
fixed point passes (stage2.c and stage3.c SHA-256
`ac938c527647906e0d236dfc5f5f319ff82bc96826418c14b5afa01e396fe27e`).
Compiler self-check, 470-source/92-audit inventory, four port tests
and pinned Lean input hashes pass. Cargo is unavailable here.

The compiler's `oc_format.user_part` now recognizes `leafy(cx,a)`
as a collapsed leaf, even when the access denotes a view returned
from an iterator rather than an indexed place. The existing adapted
call lowering uses a leaf-shaped stand-in for a whole-shaped
formatting parameter. [Observed new upstream pins](lean/transfer/map_key_pin_evidence.json)
and [runner](lean/transfer/map_key_delta.py):

| Pin | Before | After | Source admission / named census after |
| --- | --- | --- | --- |
| `loops_t_format_key_then_wipe` | false, PC 27/function 2 | true | admitted / valid, closed |
| `loops_f_format_key_later_part_wipes` | false, PC 27/function 2 | false, PC 28/function 2 | admitted / rejected (IllegalHole; #217 remains open) |
| `loops_f_format_key_after_wipe` | false, PC 25/function 2 | false, PC 25/function 2 | E0601 / rejected |

All three have actual emitted graph bytes and pinned identity.
The legal struct key emits
`Pt { name: "first value long enough to be on the heap", y: 2 } 1\n`
in the actual Core interpreter before and after. Neither illegal
case was executed. The observed diagnostic positions and expected
legal output are retained in [the focused pin controls](lean/transfer/lowering_pin_cases.json).
They pin compiler diagnostics, not independent exact-site proof.

The new [enum key control](lean/transfer/map_key_enum_evidence.json),
`map_enum_key_format` in the MIR manifest, is a direct specialization
of the same legal upstream test with `enum Pt { Name(String), Num(i64), Origin }`.
It changes from false at PC 27/function 2 to true, emits graph SHA-256
`a92fb35127847951c781275fdafc7ed1287737818638b965ecbf4de439a4e03d`,
and its actual interpreter output is
`Name("first value long enough to be on the heap") 1\n` on both
compilers. Its named census progresses from 9/10 valid (8 closed)
to 10/10 valid and closed.

Full pin scan: 2,053 rows (1,509 ok, 507 pending, 37 improved),
three new pins, no existing pin changes or mismatches; one new legal
interpreter replay passed. All 2,050 preceding pin rows are byte-identical.
All 380 prior explicit MIR controls have unchanged emitted graph
identities and validator observations ([comparison](lean/transfer/map_key_mir_evidence.json)).

The full compiler census remains byte-identical to the preceding
compiler: 4,287/4,287 valid, 3,939 transitively closed, 348 valid
under foreign premises, no losses or new failures
([comparison](lean/transfer/map_key_census_evidence.json)).

**New source correspondence obligations, not discharged.** Resolve
a library-returned key view to a live collapsed leaf via its held
grant; the access must still protect the originating map, not an
independent copied key. The leaf-shaped stand-in must correctly
abstract the actual whole receiver's shared formatting call and
fresh exclusive formatter; the real method and its effects are
not proved by the stand-in's validator verdict. Preserve the
original grant through the evaluation of all later formatting
parts and until the completed text owns its bytes. A later clear
within the same formatting expression or while the iteration
still borrows the key cannot be allowed. A clear after the
iteration has exited and its holds have ended is legal. This
requires the iterator, adaptation and hold/release correspondence,
not just the emitted call descriptor. The separate source checker
hole #217 remains open. No additional axioms, proof holes, new
Z3 witness obligations or solver proof credit.

Reproduce using the preceding and new upstream compiler binaries,
root `std/` and `runtime/`, and absolute `ANDC` and `OLD`:

```sh
git show 5eebe0fc44e93b3bee2932253e42004de8c37cf7:formal/lean/transfer/pin_evidence.tsv > /tmp/prior-pins.tsv
python3 -B formal/lean/transfer/map_key_delta.py --before "$OLD" --prior-ledger /tmp/prior-pins.tsv --ledger /tmp/map-key-pins.tsv --evidence /tmp/map-key-pins.json
python3 -B formal/lean/transfer/map_key_delta.py --mir-delta --before "$OLD" --evidence /tmp/map-key-mir.json
python3 -B formal/lean/transfer/map_key_delta.py --enum-control --before "$OLD" --evidence /tmp/map-key-enum.json
python3 -B tools/oc_census_sharded.py "$ANDC" compiler /tmp/map-key-census.tsv 3
python3 -B formal/lean/transfer/map_key_delta.py --census-before /tmp/previous-census.tsv --census-after /tmp/map-key-census.tsv --evidence /tmp/map-key-census.json
python3 -B formal/lean/transfer/map_key_delta.py --replay /tmp/map-key-pins.json
python3 -B formal/lean/transfer/ownership_mir.py --case map_enum_key_format
```

The previous census must be from its own preceding compiler checkout.
The Lean gate, focused pin and enum graph kernel replays were
attempted, but Lean/Rocq/Z3 are unavailable locally. No new proof
credit. Preserve earlier pending obligations and all release gates.
The new map-key cases are the converter's upstream delta only.

### Supertrait closure and implementation admission (#275, 2026-12-24)

Synchronized upstream `4d3cb9c10f4a3f791905e1031fca86b1c50c5efb`
from `37b5758e7f4843505c7aeb4b249e70936711b751` (one commit).
All 26 changed upstream paths, including the stage0 parity expectations,
are retained; no upstream formal, solver, or release-gate input changed.
The fresh C-seed bootstrap fixed point passes (stage2.c and stage3.c
SHA-256 `76b50b9aa39cfd1e7ce542abe73c8dc85d45927a94695d83ade78c95dfadce29`);
compiler self-check, 470-source/92-audit inventory, four port tests and
pinned Lean input hashes pass. Cargo is unavailable here.

The [delta runner](lean/transfer/supertrait_delta.py) and
[fixture evidence](lean/transfer/supertrait_fixture_evidence.json) show
all eight expected source diagnostics (two E0717 and six E0703) at the
exact locations in `tests/compile_fail/trait/supertraits.and` for
`check`, `oc`, `og` and `oc-census`, with no graph. The legal
`supertrait_args.and` previously failed admission; it now produces
`3\n13\n5\n1\n` in both the real Core interpreter and native
execution. Its whole-program OC export still refuses a generic
definition, while the census validates 11/11 functions (seven
templates; seven instantiated functions with open reachability, main
also open; three closed functions). These are observations only.

A smaller concrete specialization `supertrait_concrete` now checks and
emits an accepting graph with SHA-256
`805263b82cc0071a54cf8cd23aeeae964aa37df6a2a7a2650a4f6173bdf57934`,
where the previous compiler rejected lookup with E0720. The real
interpreter produces `3\n`. The source and expected verdict are added
to [the MIR manifest](lean/transfer/ownership_mir_cases.json); no
historical correction or other case changed. Independent Rocq and Lean
replay is required for this graph, attempted but blocked by missing
toolchains. The unspecialized generic fixture remains graphless.

[Pin comparison](lean/transfer/supertrait_pin_evidence.json): all 2,050
active rows reobserved, no new or changed rows, zero mismatches; the
active ledger remains byte-identical (1,507 ok, 506 pending, 37
improved). The [MIR comparison](lean/transfer/supertrait_mir_evidence.json)
reobserved all 379 preexisting manifest cases with identical graph
bytes/verdicts/diagnostics in the two compilers. It does not replay the
earlier pending graphs or confer proof credit.

[Compiler census comparison](lean/transfer/supertrait_census_evidence.json):
4,287/4,287 valid versus 4,283/4,283, with 3,939 closed reachability
unchanged and 348 foreign-premise rows versus 344. The old closed
`typeres:Globals.bound_closure` is removed; its replacement
`supertraits:Globals.bound_closure` is valid only under foreign premises,
as are the new `supers_of`, `resolve_supers`, and `check_supertraits`
rows (symbols `atof,strtof`). New `reaches` is closed, offsetting the
one closed-row loss. These are observations, not proofs of the call
or provider correspondence.

**New source-level obligations, not discharged.** The admitted trait
declaration graph must be acyclic, including forward-declared and
parameterized edges; a rank decreasing along supertrait edges must
justify closure termination even when arguments vary. Substitution of
`Self`, trait parameters and associated types must preserve the
instantiated bound and its well-formed arity. Closure must be both
sound and complete for the implied bounds, retaining different
arguments and eliminating only equal instantiated bounds. For every
admitted explicit or derived impl, under the impl's own bounds the
required direct supertrait implementations and their transitive
requirements must exist. Method lookup and specialization must use that
same instantiated evidence, not simply a matching trait name, to
establish the callee and its ownership/return modes. Error-containing
types cannot supply positive evidence. The current graph validators
do not prove these front-end properties; no new axioms, holes,
solver witness obligations or solver proof credit. The v0.1 notes
also clarify the existing #16 unsupported list insertion of views;
this change is not an implementation of that gap.

Reproduce the observations with compiler binaries from the two
named upstream snapshots (root `std/` and `runtime/`):

```sh
git show 6787520a416dd58aa60e1df1a7d81716c9dc3922:formal/lean/transfer/pin_evidence.tsv > /tmp/prior-pins.tsv
python3 -B formal/lean/transfer/supertrait_delta.py --fixtures --before "$OLD" --evidence /tmp/supertrait-fixtures.json
python3 -B formal/lean/transfer/supertrait_delta.py --before "$OLD" --prior-ledger /tmp/prior-pins.tsv --ledger /tmp/supertrait-pins.tsv --evidence /tmp/supertrait-pins.json
python3 -B formal/lean/transfer/supertrait_delta.py --mir-delta --before "$OLD" --evidence /tmp/supertrait-mir.json
python3 -B tools/oc_census_sharded.py "$ANDC" compiler /tmp/supertrait-census.tsv 3
python3 -B formal/lean/transfer/supertrait_delta.py --census-before /tmp/previous-census.tsv --census-after /tmp/supertrait-census.tsv --evidence /tmp/supertrait-census.json
python3 -B formal/lean/transfer/ownership_mir.py --case supertrait_concrete
```

The previous census must be generated against the preceding compiler
checkout. Lean/Rocq/Z3 are unavailable locally; the Lean gate and
focused concrete MIR kernel replay were attempted and could not start.
Preserve all prior pending evidence and release gates. This new
specialization, generic gap, and source correspondence remain with
the converter, not compiler-3's historical backfill.

### Trait signatures, saturating scalars, and scoped text/return-view lowering (2026-12-24)

Upstream synchronized through `37b5758e7f4843505c7aeb4b249e70936711b751`
from `d2b34be82f793e0b2931e639c1f4edadfb627fd3` (13 commits).
All upstream changes are retained, including stage0 test expectations;
no Rocq proof file, audit file, solver input, or release workflow changed.
The existing 470-source/92-audit inventory, four port tests and Lean input
hashes pass. A fresh C-seed `tools/bootstrap --verify` fixed point passed
(stage2.c/stage3.c SHA-256
`c5329fca9f7f1dba4ca5be6f89dbf5cf48749979a7e48f7a35e4ba6d439ebdd0`);
native compiler self-check passed. Rust stage0 tests are not run here
(Cargo unavailable).

**Admission and runtime.** [Delta runner](lean/transfer/trait_view_delta.py)
and [fixture evidence](lean/transfer/trait_view_fixture_evidence.json):
all 16 expected diagnostics at exact source locations in the three new
compile-fail fixtures match (missing body/foreign contract, matched tuple
local view escape, incompatible trait implementation). Four formerly
graph-refused trait mismatch controls now reject in `check`, `oc`, `og`
and `oc-census` with E0716 and no output graph. The two new run fixtures
produce the specified output in both native and real Core interpreter
execution, including associated-type substitution/weak bounds and
nested matched-tuple returns. These are finite observations, not proofs of
the admission checker or call-lowering correspondence.

**Pin delta.** [Evidence](lean/transfer/trait_view_pin_evidence.json)
and updated [active ledger](lean/transfer/pin_evidence.tsv): 2,050 active
pins, 1,507 ok, 506 pending, 37 improved, zero expectation mismatches.
Of the 148 new rows, 49 remain pending (48 illegal holes and one legal
graph refusal); 24 old rows changed. Two obsolete mismatched receiver
mode pins have explicit retirement records including old source/hash and
new E0716 admission results; do not erase their historical evidence.
All 48 new legal fixtures ran in the actual Core interpreter against
reviewed expected output, including text array/list operations, views
across block/return defers, mixed literal/borrowed branches, and scalar
saturating arithmetic. 143 new or byte-changed pin graphs await independent
Rocq/Lean replay; 29 new/changed rows have no graph. Only byte-identical
carried graph identities retain their older evidence labels.

**MIR and previous diagnostic refusal.** Of the 377 preexisting explicit
manifest entries, two emitted observations changed: `lit_zero` has new
graph bytes and the formerly refused `pt_or_view_bad` now emits false at
PC 42/function 3. The new `pt_or_view_good` emits true and interpreted
output `b\n`. The preceding bootstrap width control now emits an
accepting OC graph and still interprets to `4 1 1 1 2\n`; SaturatingSub
no longer blocks that control. [Comparison](lean/transfer/trait_view_mir_evidence.json)
and [focused observations](lean/transfer/trait_view_mir_controls.json).
The manifest adds the good arm and the width control, and proposes PC 42
as the bad arm's sole rejection site; this location is a **candidate**
until the independent exact-site/negative-control replay passes. Only the
affected MIR entries and two upstream fixture digests change; the
historical repeated-take correction in #270 is not part of this work.

**Compiler census.** [New census comparison](lean/transfer/trait_view_census_evidence.json):
4,283/4,283 validating, versus 4,243/4,244; 3,939 closed reachability
(previously 3,891) and 344 foreign-premise cases (previously 311).
`diag:carets` changes from the sole SaturatingSub refusal to closed
reachability. Ten prior closed keys disappear; nine have same-named
closed successors in `oc_give` or `oc_mutref`, while `oc_view:all_places`
was removed. These are compiler census observations, not kernel proof
or theorem correspondence.

**New proof obligations (not discharged).** E0716 must imply resolved
callee/trait parameter-mode, substituted type and associated-type/result
agreement, including Never and weaker bounds, rather than assume it from
a source admission result. Match/if scrutinee origin traversal must
preserve the source lifetime of all destructured parts. For text
arrays/lists the conservative set of named stores must cover each live
source across branches, unknown element indices, formatting snapshots,
length reads, loops, and call effects; removal/overwrite must not
prematurely drop protection. Unsupported repeated stores and escapes
remain outside the implemented subset. For mixed path views the literal
slot/watch on paths without a borrowed place must justify later touches;
for returns/block tails, retained name/grant validity must extend
through all deferred effects and return descriptor checks. Saturating
arithmetic reads copied operands; numerical width/clamping and source
correspondence are separate from ownership safety. Existing validator
and transfer machinery are unchanged; no invented axioms, proof holes
or solver proof credit. No new Z3 witness obligations were exported.

Independent replay remains blocked locally (Lean, Rocq and Z3 absent).
Both focused pin/MIR replay and Lean gate were attempted. Reproduce at
this exact upstream/compiler pair, with root `std/` and `runtime/`
and the compiler built by `tools/bootstrap --verify`:

```sh
# ANDC and OLD are absolute paths to the respective newly built compilers.
git show 3ff87f09fbb6befbdbb75cc3b4c711a8ce469e43:formal/lean/transfer/pin_evidence.tsv > /tmp/prior-pins.tsv
python3 -B formal/lean/transfer/trait_view_delta.py --before "$OLD" --prior-ledger /tmp/prior-pins.tsv --ledger /tmp/pins.tsv --evidence /tmp/pins.json
python3 -B formal/lean/transfer/trait_view_delta.py --fixtures --before "$OLD" --evidence /tmp/fixtures.json
python3 -B formal/lean/transfer/trait_view_delta.py --mir-controls --before "$OLD" --evidence /tmp/mir-controls.json
python3 -B tools/oc_census_sharded.py "$ANDC" compiler /tmp/census.tsv 3
python3 -B formal/lean/transfer/trait_view_delta.py --census-before /tmp/previous-census.tsv --census-after /tmp/census.tsv --evidence /tmp/census-delta.json
python3 -B formal/lean/transfer/trait_view_delta.py --replay /tmp/pins.json
python3 -B formal/lean/transfer/ownership_mir.py --case lit_zero --case pt_or_view_bad --case pt_or_view_good --case diag_saturating_width
```

The previous census must be generated from the previous upstream checkout.
The 143 graph candidates, 29 graphless rows, candidate MIR rejection
site, and new source-to-graph obligations are new upstream work, not
compiler-3's historical assignment. Maintain the existing release gates.

### C-seed bootstrap, diagnostic rendering and application-verification specification (2026-12-23)

Upstream synchronized through `d2b34be82f793e0b2931e639c1f4edadfb627fd3`
from `7108dd2be1c35cd005ceff9c1887da3c35cb0fc1`. The tested compiler
and build inputs are at `86e5a420e562eea527d6f5a77389c7f1ed54b76e`
([#250](https://github.com/acoliver/andlang/pull/250),
[#252](https://github.com/acoliver/andlang/pull/252),
[#272](https://github.com/acoliver/andlang/pull/272)); the subsequent
[#269](https://github.com/acoliver/andlang/pull/269) is documentation only.
All upstream paths, including release workflows, are preserved exactly.
No Rocq theorem source, audit file, solver input, or executable proof
model changed. Inventory still 470 sources/92 audit files; four port
tests and pinned Lean inputs pass.

**Bootstrap and relocation.** The `std` and `runtime` trees moved
from `stage0/` to repository root with identical Git tree hashes (16 files).
The conversion's three active hard-coded path consumers
(`angle_package_delta.py`, `std_angle_preview.py`, `services_delta.py`)
and the build recipe now use root paths.
[Relocation evidence](lean/transfer/bootstrap_delta_relocation_evidence.json):
`tools/bootstrap --verify` succeeded; generated stage2.c and stage3.c are
byte-identical (SHA-256 `1a284ab24863b303ea02ced0da82c55a106eeafc7cd30100b72cf50d35cb9210`).
A private reseed from that generated C, with `std/arena.and` absent,
also reproduced both C outputs exactly and ran the hello control.
The native compiler self-check and native/Core interpreter hello with
no std/runtime environment overrides pass. Scratch std markers and
the 13-file std angle preview run against the relocated library; source,
library and graph hashes match the prior ledger exactly. The preview
still exits nonzero because independent kernel replay is pending.
The 14 service/window native/interpreter controls also pass and all
eight export statuses/hashes and specialization counts match the
previous evidence. None of these checks proves bootstrap correctness
or authorizes a change to the upstream verification gate.
Rust bridge comparison and Rust stage0/Windows tests could not run
(Cargo absent); the independent C-seed half of #252 did run.

**Diagnostic delta.** [Runner](lean/transfer/bootstrap_delta.py) and
[diagnostic observations](lean/transfer/bootstrap_delta_diagnostic_evidence.json):
12 fixture/scratch cases in default, human, short and JSON formats
(48 checks), five fix/recheck sequences and two missing-file fix
controls pass. The known exact unknown-function output, caret/tab/CRLF
and multibyte columns, warning status, insertion vs replacement,
related locations, filename newline and JSON handling were checked.
Short and JSON results match the preceding native compiler except
the upstream newline handling where the new structured JSON result
is checked directly. This tests actual diagnostics, not independent
Rust parity. No illegal source was executed.

**Changed ownership coverage.** All 1,904 pin rows reproduce unchanged,
including graph identity, named census and source admission; zero
new/changed rows or mismatches. The pin ledger is byte-identical.
The 377 existing MIR exports likewise have identical status,
diagnostics and graph hash.
[Pin](lean/transfer/bootstrap_delta_pin_evidence.json),
[MIR](lean/transfer/bootstrap_delta_mir_evidence.json) and
[service](lean/transfer/bootstrap_delta_services_evidence.json)
observations do not rerun the historical proofs or extend proof credit.
The [compiler census](lean/transfer/bootstrap_delta_census_evidence.json)
is now 4,243/4,244 validating (3,891 closed reachability, 311 under
foreign premises), from 4,238/4,238 (3,901 closed, 337 foreign).
One new refusal occurs at `diag:carets`, because the new width
calculation uses the existing unsupported `SaturatingSub` built-in.
Forty prior validating keys change classification to open, including
14 previously closed keys; four new closed helpers offset those
losses. Reduced foreign-premise count is not an improvement in proof
closure: callers of the new open diagnostic path remain open.
A separate [arithmetic control](lean/transfer/bootstrap_delta_saturating_evidence.json)
for the width formula (ordinary, reversed, empty, past-line and
clamped widths) returns `4 1 1 1 2` in the real Core interpreter on
both compilers; both refuse ownership graph export at SaturatingSub.
No proof credit or claim that the control proves the source renderer.
For this delta, the outstanding OC premise is the lowering/semantics
of saturating subtraction and its safe use in the diagnostic
width computation; source/rendering equivalence including UTF-8,
CRLF, span clipping and fix/application correspondence is also open.
Do not alter the upstream compiler to make the census pass on this branch.

**New application-proof specification.** #269 adopts the inactive
first profile, not an executable verifier. The [new design](../docs/design/application-verification.md)
and amended D028 introduce obligations beyond the historical pilot:
checked Core modular VC sufficiency over machine widths, call
effects and every normal/error alternative, separate service
(non-vacuous return) and selective determination, bounded while
invariant/descent coverage, checked ghost lemmas, stable resolved
obligation/protected-intent identities, summary and fulfillment
binding across providers, and independent reconstruction with explicit
premises for lowering, erasure and source correspondence.
The new negative evidence distinguishes (1) a permitted wrong result
against earlier requirement clauses from the two-result determination
test, (2) a replayed undefined-clause trap at its actual evaluation
point including entry-time `old`, and (3) infeasible postconditions
requiring both a replayed admitted entry and an independently checked
universal-result exclusion proof. Unreplayed solver witnesses remain
candidates; timeouts are not passes/defects. Application replay and
verifier implementation remain separate, no activation or v0.2 gate
change. The 12 active fenced examples in the changed documentation
files were checked by the native parser (11 parsed; one expected
E0200 unsupported; no other parser error).
[Parser evidence](lean/transfer/bootstrap_delta_docs_evidence.json)
is not the full tree-sitter/Rust grammar gate or a proof. These new
specification obligations are tracked here, not claimed implemented;
the historical lexer proof-statement correspondence remains with
compiler-3 as before. Preserve upstream approval and interface freeze
conditions, not a new application verifier in the research branch.

**Verification boundary:** Lean/Lake, Rocq, Z3 and Cargo absent; Lean
gate attempted and blocked, no new emitted pin/MIR graph requiring
independent replay, previous pending graph replays still open. The new
SaturatingSub refusal receives no replay credit. No new axioms, holes
or solver proof credit. Full tree-sitter doc gate unavailable
(tree-sitter executable/dependency absent).

Reproduce on this source with the prior compiler and the new C seed
bootstrap (use absolute paths and root std/runtime):
```sh
work=$(mktemp -d)
tools/bootstrap "$work" --verify
export ANDC="$work/andlang2" ANDLANG_STD_DIR="$PWD/std" ANDLANG_RUNTIME_DIR="$PWD/runtime"
python3 -B formal/lean/transfer/bootstrap_delta.py --diagnostics --before /absolute/path/to/prior/andc --evidence /tmp/diag.json
python3 -B formal/lean/transfer/bootstrap_delta.py --saturating-control --before /absolute/path/to/prior/andc --evidence /tmp/saturating.json
python3 -B formal/lean/transfer/bootstrap_delta.py --before /absolute/path/to/prior/andc --prior-ledger formal/lean/transfer/pin_evidence.tsv --ledger /tmp/pins.tsv --evidence /tmp/pin-delta.json
python3 -B formal/lean/transfer/bootstrap_delta.py --mir-delta --before /absolute/path/to/prior/andc --evidence /tmp/mir-delta.json
python3 -B tools/oc_census_sharded.py "$ANDC" compiler /tmp/census.tsv 3
python3 -B formal/lean/transfer/bootstrap_delta.py --census-before /tmp/previous-census.tsv --census-after /tmp/census.tsv --evidence /tmp/census-delta.json
python3 -B formal/lean/transfer/bootstrap_delta.py --docs-parser --evidence /tmp/docs-parser.json
python3 -B formal/lean/transfer/services_delta.py --before /absolute/path/to/prior/andc --evidence /tmp/services.json
python3 -B formal/lean/transfer/std_angle_preview.py --observe-only --evidence /tmp/std-angle.tsv
```
The previous census must be generated from the previous upstream tree.
The upstream `tools/check-bootstrap-bridge` remains the complete
separate-path comparison including the Rust bridge; it was not run here.

### Scoped tuple, text-array and pure-guard delta (2026-12-23)

Upstream synchronized through `7108dd2be1c35cd005ceff9c1887da3c35cb0fc1`
from `13416283b67e20cc91424f33af8a020f74463c83` (12 commits).
The scoped-result last-use release, all-origin tuple matching,
shared array/slice text iteration and calls, and pure computed-text
guards change compiler ownership rules and generated graphs.
The 0.x release/nightly workflows ([#271](https://github.com/acoliver/andlang/pull/271))
and all upstream files are kept byte-for-byte. No new Rocq theorem
source, audit file or solver input was introduced. The inventory
(470 sources, 92 audit files), four port tests, pinned Lean input
hashes and fresh seed-built native compiler self-check pass.

[Delta runner](lean/transfer/scoped_tail_delta.py),
[pin observations](lean/transfer/scoped_tail_pin_delta.json) and
[updated pin ledger](lean/transfer/pin_evidence.tsv) compare the
preceding and fresh native compiler:

- 1,904 source/check/graph pins: 1,416 OK, 460 pending, 28 improved
  relative to the upstream expectations, zero mismatches. 105 new
  pins (41 Legal, 13 LegalPending, 51 illegal); 36 previously
  inventoried pins changed, including the three same-source
  LegalPending-to-Legal scoped tuple promotions. Five previously
  non-accepting/refused graph exports are now accepting. The 36
  changed rows have fresh graph hashes; earlier replay evidence is
  retained only for identical graph bytes.
- Among the 141 affected rows, 55 accepting, 49 rejecting graphs
  and 37 explicit refusals. All 104 graphs are pending independent
  Rocq/Lean kernel replay, including the previously mirrored
  cases affected by this upstream delta. Refusals receive no proof
  credit. The existing historical inventory is not filled in here.
- Real Core interpreter: 56 new/promoted legal cases match source-derived
  output; the intentionally overflowing pure guard traps as expected
  (57 checks, no mismatches). No illegal case is executed. These
  checks are not proofs of guard purity or numeric safety.
- The complete [compiler census](lean/transfer/scoped_tail_compiler_census.json)
  progresses from 4,216/4,221 validating functions to 4,238/4,238,
  with closure 3,878 to 3,901, and five refusals to zero. The two
  removed closed keys are source deletions (`oc_format:guarded`
  replaced by `pure_guards`, and `oc_leaf:literal_texts` removed).
  Foreign-premise count rises 334 to 337; `check_main:exec_command`,
  `interp_main:interp_command` and `main:main` are now valid under
  foreign premises, not closed proofs. The census is a compiler
  observation, not kernel certification.
- Read-only comparison of all 377 existing explicit MIR case
  exports found no changed status, diagnostics or graph hash
  ([evidence](lean/transfer/scoped_tail_mir_evidence.json)).
  The preceding service/window delta was also checked on the new
  native compiler: all eight source exports are identical and
  all 14 native/interpreter runtime checks pass, with unchanged
  specialization counts ([evidence](lean/transfer/scoped_tail_services_evidence.json)).
  Existing proof obligations and compiler-3's topic corrections
  remain untouched.

**Pending for this delta:** independent replay of the 104 emitted
graphs, 37 graphless cases, and the rule/lowering correspondence
for all tuple origins, preserving loans over whole shared text
arrays/slices and early release at the final reachable use.
The pure-guard change still needs a correspondence proof covering
effects, branch/loop exits and overflow (ordinary execution
including the panic is only a finite observation). The new whole
compiler census and changed foreign premises do not discharge
those obligations. Lean/Lake, Rocq, Z3 and Cargo are unavailable;
the Lean gate and focused replay were attempted and blocked.
No holes, new axioms, solver proof credit or parity claim.
Compiler-3's historical assignment and previous pending deltas
remain separate.

Reproduce from this synchronized source with the fresh and preceding
native compilers (absolute paths, with the runtime/std environment
configured as below). The prior pin ledger is from conversion
`534277851fc1e13c613ac0874578c4bd31f6384c`.

```sh
git show 53427785:formal/lean/transfer/pin_evidence.tsv > /tmp/previous-pins.tsv
ANDC=/absolute/path/to/andc python3 -B formal/lean/transfer/scoped_tail_delta.py --before /absolute/path/to/prior/andc --prior-ledger /tmp/previous-pins.tsv --ledger /tmp/pins.tsv --evidence /tmp/pin-delta.json
ANDC=/absolute/path/to/andc python3 -B formal/lean/transfer/scoped_tail_delta.py --replay /tmp/pin-delta.json
ANDC=/absolute/path/to/andc python3 -B formal/lean/transfer/scoped_tail_delta.py --before /absolute/path/to/prior/andc --mir-delta --evidence /tmp/mir-delta.json
python3 -B tools/oc_census_sharded.py /absolute/path/to/andc compiler /tmp/census.tsv 3
python3 -B formal/lean/transfer/scoped_tail_delta.py --census-before /tmp/previous-census.tsv --census-after /tmp/census.tsv --evidence /tmp/census-delta.json
```

Generate the previous census from the prior compiler and prior
source tree, not from this changed compiler source. The focused
replay entry point requires both kernels and the existing
`ownership_pins.py` extraction/replay path. It does not replace
upstream release checks.

### Service and checked-window baseline delta (2026-12-23)

Upstream synchronized through `13416283b67e20cc91424f33af8a020f74463c83`
(PR [#216](https://github.com/acoliver/andlang/pull/216)), from
`64fafeb841b24253921552b57ca0f31c03547455`. The four upstream changes
are the two new [service fixtures](cases/services/README.md), their
README and the Rust integration harness. Compiler, interpreter, proof
sources, extraction tools and release gates are unchanged. No new Rocq
source or audit command was introduced; the inventory and its four
tests still pass (470 sources, 92 audit files). The existing pinned
formal inputs all match. The fresh seed-built native compiler passes
its self-check.

[Focused delta runner](lean/transfer/services_delta.py) and
[observations](lean/transfer/services_delta_evidence.json) preserve the
exact fixture/harness SHA-256 values and actual compiler exports:

- Four provider edit/revert executions on each of native and real Core
  interpreter, with the same path/cache per group, match the complete
  upstream expected answers (fee 3, 4, 6, 3; early 100, missing read
  None, unmodified independent result 101). Three window executions on
  each engine match the upstream contract-disabled controls: normal
  returns `window ok`, overflow and exclusive endpoint separately
  exit 101 with the intended addition-overflow and index-out-of-bounds
  diagnostics. 14 runtime checks total; no Rust stage0 test credit
  (Cargo unavailable).
- One, two and four provider pairs emit fee/debit body counts 1/1,
  2/2, 2/4 (121462, 124761, 129266 C bytes on this toolchain).
  The bounds on specialization counts pass; bytes are observations,
  not portability or cache-efficiency guarantees.
- Eight distinct new or edited programs produce Core exports. The
  fresh and preceding native compilers agree byte-for-byte on Core,
  OG and OC results (including refusals). All eight ordinary OG
  exports refuse the unsupported `ContractsOn` expression; five
  provider OC exports refuse a generic definition. The three window
  OC exports are positive ownership graphs with exact hashes, separately
  pending independent kernel replay. A true ownership graph does not
  establish numeric bounds, overflow behavior, correctness of the
  executed window or its correspondence with the lexer's prior
  `bytes_at` proof. No graph/proof credit for refusals.

**Pending for this delta:** three ownership graph kernel replays; five
provider graph exports and eight ordinary OG exports remain unsupported.
The rule for scoped/provider selection, interference and specialization
equivalence, window lowering and residual-check proof remain open.
The upstream runtime controls are finite observations, not a formal
contract discharge. No new axioms, holes, solver proof credit or parity
claim. Lean/Lake, Rocq, Z3 and Cargo are unavailable in this environment;
the historical backfill is not touched. Prior pending pin/foreign
obligations remain; compiler-3's exact-head four-MIR replay evidence on
[#270](https://github.com/acoliver/andlang/pull/270#issuecomment-8003219819)
was reconciled by hash in
[#268](https://github.com/acoliver/andlang/issues/268#issuecomment-8004501781)
but remains unintegrated on its topic branch.

Reproduce with a freshly built native compiler and optionally the prior
compiler (both absolute paths; see the build recipe below):

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/services_delta.py --before /absolute/path/to/prior/andc --evidence /tmp/services.json
# After fresh Rocq certification and with the pinned Lean kernel:
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/services_delta.py --evidence /tmp/services-replay.json --replay
cargo test --test formal_cases services:: -- --nocapture
```

The replay runner uses the existing accepting-graph Rocq extraction and
Lean replay path for the fresh OC bytes, not a handwritten replacement
model. The independent solver and interpreter paths receive no proof
credit. No existing verification mode or upstream release gate was
changed.

### Previous interpreter-group delta

Upstream synchronized through `64fafeb841b24253921552b57ca0f31c03547455`
on 2026-12-23, twelve commits since `b872a3f6`. The interpreter
group changes moving alternatives, non-returning match arms, elements
of returned slices, scoped `strip_prefix` results, nested temporary
view rejection and raw-pointer premise accounting. A fresh native
compiler built by the preceding native compiler passes its source
self-check. The upstream compiler, tests, Rocq sources, solver sources
and release gates are preserved; no new upstream theorem source
or audit file was introduced.

### New and changed compiler-emitted cases

The [delta runner](lean/transfer/interpreter_group_delta.py) compares
the preceding and freshly built native compilers, preserving unchanged
graph identities and prior replay provenance. Its
[pin report](lean/transfer/interpreter_group_pin_delta.json) records
121 new pins (90 OK, 31 pending) and five prior pins that changed
from graphless to emitted graphs:

- 50 legal true graphs, one legal-pending false graph and ten
  legal-pending graphless cases; 40 illegal false graphs (eleven
  source-admitted) and 20 illegal graphless cases (nine
  source-admitted). Four older source-admitted illegal slice-result
  pins now emit false graphs; one older legal-pending file-reading
  pin emits a true graph conditional on raw-pointer definedness.
- Real interpreter execution of 60 new legal finite fixtures
  matches independently specified output on both compiler binaries,
  including pending graph forms. The deliberately dangling pointer
  fixture is excluded from execution despite its upstream Legal
  classification. The older file-reading pin is not executed
  (its new graph carries a raw-pointer premise). No illegal fixture
  is executed. The outputs are tests, not universal proofs.
- The full ledger covers 1,799 pins: 1,344 OK, 26 improved,
  429 pending and zero mismatches; 1,176 named census observations.
  All 510 previously carried kernel observations retain their
  exact identity. Ninety-one new pin graphs and five changed pin
  graphs require kernel replay; 30 new pins have no graph.
- The [MIR manifest](lean/transfer/ownership_mir_cases.json) now
  includes three additional moving-alternative cases and updates
  the former refusal `pt_or_moved_bad` to a graph rejection. The
  [observations](lean/transfer/interpreter_group_mir_evidence.json)
  record the first diagnostic in `location`. In function 3,
  `pt_or_moved_bad` rejects only at PC 35. For `f_or_moved_eaten_twice`
  the diagnostic names PC 23, but each moving alternative contains
  the second take. The full `rejection_pcs` set is `[23, 32]`.
  Both accepting fixtures pass interpreter execution with empty output.

  At `d47f9d77940a9ef38e7051cdea10c299a43aaf47`, `all` failed
  because `only_at11` expected PC 23 alone. Under the
  [integration handoff](https://github.com/acoliver/andlang/issues/268#issuecomment-8000866581),
  compiler-3 added `second_pc: 32` without changing any source or
  graph hash. The focused MIR command below passed on the working
  tree with that compiler. Rocq and Lean checked four verdicts
  (two true, two false) and three locations. The two-site check
  rejects either site alone and either adjacent substitution.
  `not_replayed` describes the converter's original observation.
  The focused check does not establish source correspondence.

The [full compiler census](lean/transfer/interpreter_group_compiler_census.json)
reproduces the previous snapshot hash and the new six-shard scan:
4,209 to 4,221 functions, 4,198 to 4,216 valid, 3,859 to 3,878
closed, 318 to 334 foreign-conditional, 21 to 4 open, and 11 to 5
refused. No previously closed row is lost. Eighteen rows carry
the new raw-pointer premise. These counts are compiler observations,
not kernel coverage or proof of source correspondence.

### Raw-pointer premise boundary

The [foreign premise controls](lean/transfer/interpreter_group_foreign_evidence.json)
cover all twelve new upstream foreign fixtures. The caller graph
of the mixed C/raw-pointer case emits true and names both premises;
null-testing a pointer without using it stays closed. The eleven
other cases refuse but their premise sidecars include `raw-pointer`
on both the relevant function and its caller. No fixture was linked
or executed. Independent fixed-point reconstruction of premise sets
and closure from one-, two- and three-shard edges agrees with the
serial compiler census on all twelve fixtures. The prior foreign
fixture ledger reproduces byte-for-byte. The one additional foreign
graph still requires conditional kernel replay; its premises remain
undischarged regardless of the result.

The raw-pointer premise means that accesses, arithmetic and frees
are defined; it is not evidence they are defined. Scalar graph
stand-ins do not model allocation identity, lifetime, aliasing,
alignment, bounds, initialized bytes, arithmetic or frees.
In particular an accepting graph for a dangling pointer is not an
unconditional memory-safety result. Upstream's eleven refused
raw-place/builtin cases are still graphless, and the destructor
premise closure limitation is unresolved upstream. The separate
pre-existing malformed Display signature problem also remains
outside this delta's proofs.

### Source correspondence obligations introduced by this delta

1. Moving alternatives: show each discriminant test/guard uses
   non-consuming accesses; only the selected alternative commits
   the corresponding field moves, leaves exactly the intended
   residual ownership and destroys it exactly once. A moved
   scrutinee cannot subsequently be borrowed or moved again,
   and a reinitialized one restores precisely its live state.
   Verify that never-returning arms evaluate arguments and effects
   before Stop, do not create names or successor paths, and do not
   prematurely end holds on any surviving branch. The legal
   mutation-through-nonreturning-arm case is still graph-rejected.
2. Returned slice elements: establish that the call is evaluated
   once, the hold opens before index evaluation, index evaluation
   cannot invalidate the origin, and element/field reads use the
   same held leaf. Copying scalar parts must not retain a loan;
   passing an element or its field must retain the loan for the
   whole call and release only after its last use. Ownership,
   scalar bounds and index correctness remain distinct obligations.
3. Scoped `strip_prefix`: the view must depend on the receiver,
   not merely the Option/discriminant or prefix; evaluate the
   receiver and argument in their actual order, bind only the
   selected successful view, and preserve correct hold scope on
   failure, loops and return. Follow nested identity/call views
   back to temporary owners; a temporary cannot be made live
   beyond its cleanup by passage through another call. The
   deliberately refused nested temporary legal forms remain
   unconverted, not proven unsafe.
4. Premise accounting: source-place/deref/builtin traversal must
   cover all effects, even for refused graphs, and direct and
   transitive named premises must accompany exactly the applicable
   graph and function identities. Independently prove the
   correspondence of the premise sidecar and graph (including
   destructor/callback reachability); graph validation alone
   cannot discharge raw-pointer or foreign-provider premises.
   A sound memory model and evidence for every raw access remain
   needed before unconditional safety can be claimed.

**Pending at the converter's `b2e5b0c4` snapshot:** 96 new/changed
pin graphs, four MIR graphs (see the integration check above) and one
foreign graph await kernel replay. The source-correspondence
obligations remain open, including eleven legal pending pins.
Lean, Rocq, Z3 and Cargo are unavailable in this environment;
pin, MIR and foreign replay were attempted and blocked by missing kernels.
The formal input manifest matches, the four port tests pass and
the delta inventory adds no Rocq sources. No new proof credit,
solver proof credit, holes, axioms or Rust test-suite pass are
claimed. Prior unresolved deltas remain pending. Historical
backfill through `7454445e` is assigned to compiler-3 via #268,
not this work. Preserve these new observations and reconcile
historical provenance by exact source/graph identity during
integration.

Reproduce with the preceding and newly built native compilers and
their full sharded census outputs:

```sh
git show db92072f:formal/lean/transfer/pin_evidence.tsv >/tmp/interpreter-prior-pins.tsv
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/interpreter_group_delta.py --before /absolute/path/to/prior/andc --prior-ledger /tmp/interpreter-prior-pins.tsv --ledger /tmp/interpreter-pins.tsv --evidence /tmp/interpreter-pins.json
python3 -B formal/lean/transfer/interpreter_group_delta.py --census-before /tmp/prior-census.tsv --census-after /tmp/merged-census.tsv --evidence /tmp/interpreter-census.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/interpreter_group_delta.py --before /absolute/path/to/prior/andc --foreign --evidence /tmp/interpreter-foreign.json
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/interpreter_group_delta.py --replay /tmp/interpreter-pins.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/ownership_mir.py --case pt_or_moved_bad --case f_or_moved_eaten_twice --case t_or_moved_once --case t_or_moved_reset
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/interpreter_group_delta.py --before /absolute/path/to/prior/andc --foreign --replay-foreign --evidence /tmp/interpreter-foreign-replay.json
```

Kernel replay checks graph verdicts rather than proving the source
correspondence or discharging any foreign or raw-pointer premise.

## Previous evidence (through b872a3f6)

Upstream synchronized through `b872a3f63bd669316a7b92c881af9e17ff0f144a`
on 2026-12-22. Nine commits since `7454445e` cover the Gate 3
named scoped-call result stage, more positive and negative ownership
pins, measured census reporting, and the still-inactive typed
services and lexer check-elision proposals. A fresh native compiler
built by the preceding native compiler passes its source self-check.
Upstream compiler, tests, docs, Rocq and solver sources and release
gate files are unchanged by conversion-specific work.

### Named scoped-call result observations

The [delta runner](lean/transfer/named_scoped_delta.py) records
[all new and changed pins](lean/transfer/named_scoped_pin_delta.json)
on the actual previous and merged native compilers.

- All 50 new upstream pins reproduce their specified classification:
  28 OK, 22 pending, no mismatch. The 16 Legal pins emit true
  graphs and valid named census rows; the three LegalPending
  pins (crossed last use, early branch exit, loop break) emit false
  graphs despite source acceptance. Of 31 illegal pins, 27 emit
  false graphs and four refuse. Eighteen source-admitted illegal
  pins emit false and one source-admitted illegal pin refuses. No
  illegal fixture was executed; refusal is not proof of unsafety.
- Seven prior pins improve from refusal to an emitted graph:
  three legal static-fallback named-result cases now emit true
  and have valid named census rows; four illegal cases emit false
  and have rejected named rows. All other prior observations are
  unchanged, including the 510 carried kernel observations.
- All 22 legal new/changed source fixtures match independently
  specified interpreter output on both real compilers. Three
  [input-only path controls](lean/transfer/named_scoped_path_evidence.json)
  also agree with specified outputs on both: second named result
  absent (early return 1), shared-receiver loop exits on missing
  key (none), and a branch clears its origin before returning
  (no stdout). The last remains a legal false graph. These are
  finite observations, not proof of all paths.
- Ten [ordered MIR controls](lean/transfer/named_scoped_mir_evidence.json)
  cover bind/use/exit/release sequences for distinct origins,
  copying a part, early loop exits, tail return and the three late
  release boundaries. Every graph hash matches the full pin scan.
  Named scoped holds are not silently omitted, and the crossed
  last-use failure retains the hold at the conflicting write.
  These markers are diagnostic, not a correspondence proof.

The full ledger now covers 1,678 pins: 1,254 OK, 25 improved,
399 pending, zero mismatches, and 1,055 named census observations.
There are 46 newly emitted graphs among the 50 new pins, seven
newly emitted graphs among prior pins, and three emitted path
variant graphs. These 56 graph obligations remain independently
unreplayed (including the four legal false graphs across pins and
variants). Four new pins have no graph. No new graph/kernel
coverage metric is inferred from a compiler verdict.

The [full compiler census](lean/transfer/named_scoped_compiler_census.json)
compares the preceding full output (verified hash and summary)
to the merged six-shard scan. Functions: 4,200 to 4,209; valid:
4,188 to 4,198; closed: 3,847 to 3,859; open: 23 to 21; refused:
12 to 11; valid under foreign premises: unchanged at 318.
No previous closed named row is lost. `Lower.observed_ensures`
changes from refused to closed, `Lower.body` and
`Lower.function` from open to closed; nine new helpers are closed.
All remaining rows are unchanged. This independently reproduces
upstream's documented stage-3 census, not new kernel proofs.

### Remaining proof boundary for this delta

The lowering uses existing BindScoped, scoped tests/commits and
release/exit operations. Its source-correspondence obligations
include:

1. Named immutable enum values with scoped views and copy parts
   have no independent storage slot. Prove that a recognized
   initialization binds exactly the returned storage/origins, the
   synthetic unit shape is never accessed as a real value, and
   `named_local` selects the live binding of the correct
   alternative without observing stale entries or a released hold.
   Unsupported initialization, ordinary place use or transfer
   must refuse, not erase source behavior.
2. The name and derived views/aliases must keep every origin
   alive and prevent conflicting writes or moves. Prove enum
   liveness tracking, pattern tests and commits, nested scopes
   and correct origin attribution for shared-parameter or
   foreign-summary returns. The source name is not a copy of
   the storage; a copied scalar part must not retain a view.
3. `end_views`, scope depth, the top-of-stack hold check and
   `viewed_later` must justify release after the last use of
   the source name and all derived names. Prove correct
   initialization/rebinding across repeated alternative arms
   and loop iterations; prove all return, break and continue
   edges carry the live holds until no use remains. In the
   conservative LIFO and early-exit cases the loan may end too
   late, and those legal false graphs remain unconverted.
4. `tail_to`/existing `bound_ret` must evaluate the return
   value into the outer temporary exactly once before leaving
   the holds and preserve cleanup and result provenance, not
   release on a reachable edge before it has finished.
   `granted_scrutinee` retains the old tested-place behavior;
   relaying through `arm_test` and `arm_commit` must preserve
   non-scoped pattern semantics as well. Compiler-census
   closure of the new helpers does not prove these obligations.

The new [lexer check-elision proposal](../docs/design/lexer-checks.md)
does not implement check removal. The merged compiler's fresh
`Lexer.bytes_at` Core reflection matches `BytesAtCore.v` byte
for byte and the 11 exporter rejection controls pass. The
future site proof must preserve the initial checked addition and
panic behavior, derive the guarded inner index/addition/step
bounds for the exact descriptor and target width, separately
account for every generated IR occurrence, and validate artifact
and premise identity before authorizing an optional transformation.
A theorem with the existing reflected 64-bit premises alone
cannot authorize unchecked lowering. No optimized artifact or
new proof was produced for this proposal.

The [typed service proposal](../docs/design/typed-services.md)
requires transitive effect summaries that do not exist yet.
Service identity requirements are not effects: discharging a
requirement with a provider does not discharge its host reads,
writes or panic/blocking effects. Preserve the proposed
obligations for selected-provider contracts, scoped restoration
and ownership/escape, transitive effects including cleanup and
unknown calls, ABI and dependency invalidation, and closed-root
test reuse. The syntax remains inactive. Neither proposal alters
D023 or the Rocq release gates.

**Pending for this new delta:** 53 emitted pin graphs plus three
path variants require independent kernel replay, four new pins
are graphless, three upstream legal pins remain graph-rejected
(including one tested early-exit variant), and the source
correspondence obligations above remain open. Lean, Rocq, Z3 and
Cargo are unavailable; the delta replay was attempted and
refused because kernels are not installed. No new axioms or
holes, solver results, kernel proof credit or Rust test-suite
pass are claimed. The formal input manifest matches and the
port inventory remains 470 sources, 92 audits, 35 mapped and
75 pending commands. Historical backfill through `7454445e`
is assigned to compiler-3 via #268; this delta is separate.
Keep the new graph rows and reconcile historical replay
provenance by exact source and graph identity at integration.

Reproduce from this snapshot and the preceding native compiler
and corresponding full sharded census outputs:

```sh
git show 61a9b104:formal/lean/transfer/pin_evidence.tsv >/tmp/named-prior-pins.tsv
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/named_scoped_delta.py --before /absolute/path/to/prior/andc --prior-ledger /tmp/named-prior-pins.tsv --ledger /tmp/named-pin-evidence.tsv --evidence /tmp/named-pin-delta.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/named_scoped_delta.py --marker-evidence /tmp/named-markers.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/named_scoped_delta.py --before /absolute/path/to/prior/andc --path-evidence /tmp/named-paths.json
python3 -B formal/lean/transfer/named_scoped_delta.py --census-before /tmp/prior-census.tsv --census-after /tmp/merged-census.tsv --evidence /tmp/named-census.json
python3 -B formal/pilot/export_bytes_at.py /absolute/path/to/merged/andc --check formal/pilot/BytesAtCore.v
/absolute/path/to/merged/andc core --error-format=short compiler >/tmp/named-compiler.core
python3 -B formal/pilot/test_export_bytes_at.py /tmp/named-compiler.core
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/named_scoped_delta.py --replay /tmp/named-pin-delta.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/named_scoped_delta.py --replay-paths
```

The replay commands require both kernels and preserve the
failure/pending status of unresolved source expectations.
Successful replay of a false graph is not proof that its
source program is unsafe.

## Previous evidence (through 7454445e)

Upstream synchronized through `7454445e3151b590c0cdc0de87cd08564b36e027`
on 2026-12-22. Seven commits since `f8b44330` fix
selected-alternative ownership/destruction in Core and both C
emitters, and strengthen verification documentation and release
requirements. The merged native compiler was built by the prior
native compiler and passes `check compiler`. All upstream compiler,
test, documentation, Rocq, solver and release gate files are retained
unchanged by this branch's delta work.

### Or-pattern cleanup and verification observations

The [focused runner](lean/transfer/or_pattern_drop_delta.py) records
the [actual outputs](lean/transfer/or_pattern_drop_evidence.json)
for the four new upstream drop fixtures plus a three-alternative
control in which two alternatives bind the same field and the
third binds another field. All five are legal; the merged source
checker, real interpreter and native C execution pass, with both
runtime outputs exactly matching their specified drop order and
return values. All five preceding-compiler interpreter outcomes
differ: four miss drops, one encounters the interpreter's
undefined-behavior diagnostic. The preceding native C backend
was not executed on those cases because the fix includes incorrect
variant destruction. Core and emitted C hashes are recorded as
diagnostic observations. These are regression tests, not universal
destruction proofs.

All five new destructor-bearing fixtures are explicitly refused
by the ownership graph emitter (status 3, no graph); no new graph
or independent kernel evidence is claimed. The
[full pin rescan](lean/transfer/or_pattern_pin_delta.json) covered
1,628 existing pins: 1,230 OK, 18 improved, 380 pending, zero
mismatches. Every source/check/graph/census observation and the
ledger bytes are unchanged, including the 510 earlier carried
kernel observations; no new ownership table pins were added.

The [compiler census delta](lean/transfer/or_pattern_compiler_census.json)
compares the full prior census (hash and summary checked against the
preceding record) to the merged compiler's six-shard census.
Functions: 4,193 to 4,200; valid: 4,181 to 4,188; closed:
3,840 to 3,847. The seven new named helpers are all closed by the
compiler's checker. No previously closed named row was lost; all
other named rows and counts are unchanged, including 12 refusals,
23 open and 318 foreign-premise valid. These are census observations,
not independent proofs of those helper bodies or cleanup behavior.
The ownership graph emitter does not provide a per-census-row kernel
handoff, and the new fixture graphs are refused.

The new user verification documentation points to the existing
adequacy demonstration. Its real interpreter replay, including
observed calls, succeeds: at balance 100, withdrawal 30 and fee 2,
the actual result 68 and alternative 70 both satisfy the weak
clause; the exact clause rejects alternative 70. The exact case
at balance 102 accepts 70, and the omitted-fee body fails the
strong postcondition only when checks are enabled. This demonstrates
those specified witnesses, not general contract adequacy. No new
solver query or solver proof credit is introduced.

### Proof obligations and new scope

- Selected owned alternatives: show that successful matching
  initializes the selection slots before use, that their traversal
  order matches Core's moved-part traversal even for nested and
  sibling alternatives, that failed matches/guards do not commit
  moves, and that reference subpatterns do not mark owned storage.
- C origins: prove the binding-origin indices identify exactly the
  matched field, that the conjunction of exceptions for duplicate
  field paths suppresses destruction iff that field moved, and that
  scoped cleanup, early returns, temporaries and deferred bodies
  initialize/reset and respect those origins. Relate the Core
  empty-part representation and the native drop flags to source
  semantics, including exactly-once destruction and no access to
  moved or wrong-variant storage.
- The seven new closed helpers and changed bodies need source-to-
  graph/Core correspondence and independent verification; graph
  refusal on destructors remains an explicit gap. Nothing here
  models destructor effects or certifies the new lowering.
- D031 and the user-verification documentation now require
  machine-checked proofs for all shipped std functionality by 1.0,
  including internal helpers, generic instances and supported
  targets, safe encapsulation of unsafe internals, independent
  requirements, contract adequacy, explicit host premises and
  coverage/staleness/clean-replay gates. Preserve the earlier
  requirements for reference module proofs and ownership, UB and
  bounded checks in the pre-1.0 roadmap. Rocq remains the release
  kernel; Lean is the research comparison, not a replacement
  release gate. Solver verdicts alone never count as proof.
  These are expanded release obligations, not newly implemented
  standard-library proof coverage on this branch.

**Pending for this upstream delta:** the destructor semantics,
source correspondence, new helper proof obligations and expanded
stdlib/adequacy coverage above have not been ported to the
independent proof model. Lean, Rocq, Z3 and Cargo are not installed
in this environment, so no new kernel replay, solver proof or Rust
stage0 suite pass is claimed. The Lean input manifest matches and
the port inventory remains 470 sources, 92 audit files, 35 mapped
commands and 75 pending. No holes or axioms were introduced, and
the existing conversion backlog remains untouched.

Reproduce the observations against the exact preceding and merged
native compilers, using their full sharded census outputs:

```sh
python3 -B formal/lean/transfer/or_pattern_drop_delta.py --before /absolute/path/to/prior/andc --after /absolute/path/to/merged/andc --evidence /tmp/or-pattern-focused.json
git show 6f6adb6f:formal/lean/transfer/pin_evidence.tsv >/tmp/or-pattern-prior-pins.tsv
python3 -B formal/lean/transfer/or_pattern_drop_delta.py --before /absolute/path/to/prior/andc --after /absolute/path/to/merged/andc --prior-ledger /tmp/or-pattern-prior-pins.tsv --ledger /tmp/or-pattern-pins.tsv --evidence /tmp/or-pattern-pin-delta.json
python3 -B formal/lean/transfer/or_pattern_drop_delta.py --census-before /tmp/prior-census.tsv --census-after /tmp/merged-census.tsv --evidence /tmp/or-pattern-census.json
```

The focused runner reproduces the refusal boundary of this exact
revision; a later emitted destructor graph must be independently
replayed and evaluated for correspondence, not credited by this
historical runner.

## Previous evidence (through f8b44330)

Upstream synchronized through `f8b443303f5dbf1224b9d630d92b7d602f1391a7`
on 2026-12-22. The thirteen commits since `27ab04e7` cover
fixed-view arrays, text/protocol iteration, raw-pointer casts,
scoped subviews, returned-reference slices, renaming a returned
view, scoped calls lent elements, static fallback, and the
conservative refusal of incomplete dynamic-view unions. Only
the compiler and upstream ownership pins changed. Both native
compilers were freshly built from the C bootstrap; the merged
compiler was built by the preceding compiler. Both pass their
source self-check. Release gate, compiler, Rocq and solver
sources match upstream; validator/solver inputs are unchanged.

### Gate 3 focused observations

The [delta runner](lean/transfer/gate3_tail_delta.py) uses the
compiler's actual source checker, emitted graph, named census
and interpreter, with source/graph hashes. It never executes an
illegal fixture. It preserves previous graph evidence only for
unchanged graph bytes and exposes mismatches instead of turning
them into passing tests.

- All 172 newly introduced full-source pins match their upstream
  classification (135 OK, 37 pending). Of 69 legal pins, 48
  produce true graphs and valid named census rows (42 previously
  refused, six previously true), and 21 remain graphless (two
  formerly true now conservatively refused). Of 103 illegal
  pins, 36 produce false graphs and 67 refuse; one new negative
  pin that previously produced true now refuses. Sixteen illegal
  pins still pass the source checker: two false graphs and 14
  refusals. None produces a true graph or valid named census row.
  Refusal is not proof of unsafety.
- Independently specified interpreter outcomes were checked
  for all 69 legal fixtures on both actual native compilers.
  Sixty-three agree with the specified outputs on both. Six
  pointer-cast fixtures are still unsupported by the interpreter
  on both (three legal graph-accepted, three LegalPending).
  Their expected outputs and actual refusal diagnostics are
  retained; no runtime parity is claimed for those six.
  The standard replay harness now checks the 63 passing new output
  expectations. Pointer graph acceptance is not proof of the
  interpreter's pointer semantics.
- Ten [graph marker controls](lean/transfer/gate3_tail_marker_evidence.json)
  cover fixed array reads, text loops, skipped and two-reference protocol items,
  scoped slices, renamed grants, element-scoped calls, and both
  arms of static fallback. They check actual operation counts
  and graph hashes, not source-to-graph correspondence.

The [full pin delta](lean/transfer/gate3_tail_pin_delta.json)
covers 1,628 pins: 1,230 OK, 18 improved, 380 pending, and
zero mismatches (upstream classifications). The new rows add
172 named census observations, raising coverage from 833 to
1,005. Two previous pins change from refusal to an emitted
graph: the legal two-reference map iteration is true, and the
negative second-text-name case is false. The legal iteration
prints the independently specified `2` on both actual
compilers and now has a two-view/two-release graph marker
control. The other 1,454 prior rows are unchanged, including
all 510 carried kernel observations. The full new/changed
ledger and ten focused marker hashes agree. The six interpreter
refusals remain separately unresolved even where a graph is
true.

The [full compiler census delta](lean/transfer/gate3_tail_compiler_census.json)
was freshly built and run in four shards on each revision.
The prior result's full SHA-256 and summary match the preceding
record. Functions increase from 4,183 to 4,193; valid from
4,155 to 4,181; closed from 3,784 to 3,840; open from 88 to
23; refused from 28 to 12; foreign-premise valid from 283 to
318. No previously closed named row was lost, and there
are zero rejected, budget, escape or unknown rows. All 16
previously refused rows in the delta are now valid; ten
new helpers account for the additional rows. These counts
are compiler observations, not new independent proofs.

### Remaining proof boundary for this delta

All new lowering rules reuse the graph operations and existing
validator. The following are source-correspondence obligations,
not additional verified theorems:

1. Fixed const arrays of views: operand construction order,
   every backing origin's lifetime, temporary scopes and
   fixedness must justify the collapsed array leaf and its
   borrowed projections; copying the whole array remains
   refused. The leaf does not encode payload contents.
2. Text and protocol iteration: source and nonliteral separator
   reads/lends must cover the whole loop, including nested
   iterations and early exits. Two reference items must end in
   reverse binding order before the next head. Skipped items
   still retain the source; shared reborrows of a mut parameter's
   part must not permit writes until the loop ends. Each item
   projection and copied item need correspondence to actual
   iteration semantics, not just a repeated scalar stand-in.
3. Raw pointer casts preserve the copy-scalar abstraction only
   for pointer-to-pointer conversions. This does not establish
   validity of the pointee, dereference permissions, runtime
   pointer representation or the semantics of disallowed
   integer/borrow conversions. Interpreter replay is unresolved
   for the six cases above.
4. Shared-parameter scoped text subviews must be attributable
   solely to the whole declared parameter (including derived
   const names), with bounds evaluated in order and the caller's
   actual origin retained. This establishes neither numerical
   bounds correctness nor actual sliced text equality.
5. A slice through a returned reference must open the call loan
   before evaluating bounds and retain it for the consumer.
   Temporary-array branch/arm/block cases remain conservatively
   refused; a graph decision for them would require storage
   lifetime correspondence rather than a temporary stand-in.
6. Renamed views must not outlive their grant, or must rederive
   only live lent origins from a scoped binding. Depth checks,
   stored origin lists, alias propagation, and all release paths
   must justify that the new name cannot retain dropped storage.
   A scoped result of a call lent an element must hold all of
   the whole argument's actual relevant origins; the whole-list
   stand-in is conservative for graph access but not a claim
   of equal values.
7. The trusted static-fallback path must establish that the
   result comes only from its held scoped origins or a static
   literal. A computed fallback still refuses. Evaluation
   order, absence of destructors, and loan release must justify
   the abstraction on both Some and None paths.
8. The dynamic-view union is only complete for names initialized
   by a let and tracked assignments. Rejecting an untracked
   loop/pattern origin is a conservative refusal, not a proof
   that all admitted unions capture every runtime origin. The
   two newly refused legal cases demonstrate the remaining gap.

**Pending independent verification of this delta:** the 86
new or changed emitted graphs (84 new, two formerly refused)
require independent kernel replay; 88 new pins have no graph.
Six legal interpreter cases remain unsupported. The compiler's
source-correspondence obligations above remain open. Lean,
Rocq, Z3 and Cargo are unavailable in this environment;
the delta replay was attempted and refused because kernels
are not installed. No new kernel proof, solver result or
full Rust stage0 suite pass is claimed. No solver witnesses
or validator inputs changed: the formal input manifest
matches and the port inventory remains 470 sources, 92
audit files, 35 mappings and 75 pending. No new axioms or
holes were introduced; the existing migration backlog and
release gates are untouched.

Reproduce the pin delta against the exact preceding ledger
and freshly built native compiler binaries, then replay only
new/changed emitted graphs with the independent kernels:

```sh
git show c360b817:formal/lean/transfer/pin_evidence.tsv >/tmp/prior-tail-pins.tsv
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/gate3_tail_delta.py --before /absolute/path/to/prior/andc --prior-ledger /tmp/prior-tail-pins.tsv --ledger /tmp/tail-pins.tsv --evidence /tmp/tail-pin-delta.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/gate3_tail_delta.py --marker-evidence /tmp/tail-markers.json
python3 -B formal/lean/transfer/gate3_tail_delta.py --census-before /tmp/prior-census.tsv --census-after /tmp/merged-census.tsv --evidence /tmp/tail-census.json
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/gate3_tail_delta.py --replay /tmp/tail-pin-delta.json
```

The census inputs are full sharded outputs from each checkout
using `tools/oc_census_sharded.py`. The replay selects only
emitted graphs with matching source identity, reports pending
cases nonzero via the existing harness, and must not be used to
claim source correspondence or solver proof credit.

## Previous evidence (through 27ab04e7)

Upstream synchronized through `27ab04e7b9f139ab617321490d83ada9849184f5`
on 2026-12-22. The delta from `5b78d002` decides the
emit group: consuming a scoped result to read/format/lend its
returned shared view, and a shared variant argument whose
actual view is held through a call returning an owned value.
The compiler rebuilt with the preceding compiler and passed
its self-check. Upstream compiler, test, Rocq and release gate
sources are preserved verbatim; validator and solver inputs
are unchanged.

### Scoped-result and variant-argument observations

The [focused runner](lean/transfer/scoped_emit_delta.py) uses
the shared source/graph/census observation machinery and
explicit interpreter expectations. It observes the 37 new
upstream pins and rechecks the preceding pin set for emitter
drift. No illegal fixture is executed, regardless of source
checker admission.

- All 37 new pins match the upstream classification: 22 OK,
  15 pending. Sixteen legal pins emit true graphs with closed
  named census rows. Of those, thirteen formerly refused and
  three were already true in the preceding compiler. Both
  LegalPending list-derived text-view cases still refuse
  graph construction; this is not proof credit. All 18 legal
  pins pass independently specified interpreter outputs on
  both native compilers.
- Of 19 new illegal pins, nine emit false graphs and ten
  refuse. Thirteen still pass the source checker (eight false
  graphs and five refusals), so these are known checker gaps,
  not successful source rejection. None emits a true graph.
- Eleven [legal path variants](lean/transfer/scoped_emit_path_evidence.json)
  test short-circuiting, matched and missing results, two
  shared arguments, copied owned result followed by writing
  the original owner, and scalar/text extraction. All eleven
  produce the specified interpreter output on both native
  compilers. Ten emit true graphs; the pending list-derived
  text-release variant still refuses. No kernel credit.
- Seven [emitted graph-marker controls](lean/transfer/scoped_emit_marker_evidence.json)
  verify actual Borrow, BindScoped, Hand, EndChild and
  iteration operations in the new cases. The standard pin
  harness now checks these marker counts and the 18 legal
  runtime expectations. Marker presence/count is not a
  universal proof of loan extent or source correspondence.

The [complete pin delta](lean/transfer/scoped_emit_pin_delta.json)
covers 1,456 pins: 1,096 OK, 16 improved, 344 pending
(upstream classifications), versus 1,419 previously. Nine
existing pins change from graph refusal to a decided graph:
three legal improvements and six illegal false graphs.
The three legal programs reproduce the preceding interpreter
outputs (two also have independently specified expectations).
The other 1,410 existing rows are unchanged, including the
510 carried kernel observations. Named census coverage rises
from 796 to 833 pins. The separate focused scan reproduces
all 37 new rows and the seven graph-marker digests agree
with the full ledger.

The [full compiler census delta](lean/transfer/scoped_emit_compiler_census.json)
uses a hash-checked preceding census and a fresh eight-shard
census on the merged compiler. Counts change from 4,176 to
4,183 functions; valid 4,143 to 4,155, transitively closed
3,708 to 3,784, open 152 to 88, refused 33 to 28, foreign
premises unchanged at 283. All five targeted functions
(`dump_fn_sites`, `em_closure_signature`, `em_int_intrinsic`,
`em_thunk` and `Strings.name`) move from refused to closed.
Sixty-four callers and seven new helpers become closed;
no previously closed named row is lost. There are no
rejected, budget, escape or unknown census rows. These
are compiler observations, not independent kernel results.

### Proof boundary

The new lowering rules reuse existing graph operations and
validation. A proof must still connect the compiler's new
lowering to the source semantics:

1. A taking callee recognized by `taken_scoped` is trusted,
   consumes exactly one scoped enum value with only shared
   view payloads and no destructor, and returns a shared view.
   These restrictions must justify that any returned view
   comes from a held origin or static storage, not dropped
   storage or an unrelated program call. `open_taken` must
   retain every relevant origin, reject short-lived backing
   temporaries, and release the hold only once its consumer
   ends. Collapsed leaf projections and the owned-copy stand-in
   must preserve the ownership access and shape obligations.
   The stand-in does not prove equality of runtime values.
2. `held_variant` permits a single text/slice payload for a
   shared fixed-scoped formal. The actual payload must be
   lent for later argument evaluation and the whole call.
   The result's owned shape and the rejection of viewing or
   scoped results must exclude an escaping loan. The default
   fixed-shape temporary is an abstraction of ownership, not
   a claim that actual runtime payload contents are default.
   Allocation, evaluation order, release and nesting of the
   actual loan require source-to-graph correspondence.
3. Unsupported shapes remain refused. In particular the new
   trusted consumption does not yet decide a list-derived
   text field in a user-defined scoped result. No claim is
   made that the generic representative theorem or full
   source-to-graph theorem is now complete.

**Pending independent verification of this delta:** 34
new/changed emitted pin graphs (25 new, nine formerly
refused) and ten emitted path-variant graphs require
kernel replay. Twelve new pins and one path variant are
graphless; their refusal is recorded, not proved. The
compiler's two lowering rules above also remain pending
source-correspondence proofs. Lean, Rocq, Z3 and Cargo were
not available in the maintenance environment, so no new
kernel result, solver proof or full Rust stage0 test pass
is claimed. No solver witnesses or validator inputs changed:
the formal input manifest still matches and the port
inventory remains at 470 sources, 92 audit files, 35
mappings and 75 pending. The existing conversion backlog
and release gates are untouched.

Reproduce with the preceding converter's pin ledger and the
respective native compiler binaries/source tree:

```sh
git show 010083b0:formal/lean/transfer/pin_evidence.tsv >/tmp/prior-emit-pins.tsv
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/scoped_emit_delta.py --before /absolute/path/to/prior/andc --prior-ledger /tmp/prior-emit-pins.tsv --ledger /tmp/emit-pins.tsv --evidence /tmp/emit-pin-delta.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/scoped_emit_delta.py --before /absolute/path/to/prior/andc --path-evidence /tmp/emit-path.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/scoped_emit_delta.py --marker-evidence /tmp/emit-markers.json
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix scoped_em_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins \
  --case ownership_rules_b22_r_local_slice_some \
  --case params_os_local_slice_still_refused \
  --case params_os_caller_clears_the_list \
  --case params_sv_local_list \
  --case params_sv_take_param_moved \
  --case params_sv_mut_param_wiped \
  --case params_sv_local_wiped \
  --case params_sv_ref_local_wiped \
  --case params_sv_ref_mut_param_wiped
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/scoped_emit_delta.py --replay-paths
```

The replay commands require the independent kernels. Refusals
and false results of legal pending cases remain unresolved.

## Previous evidence (through 5b78d002)

Upstream synchronized through `5b78d002f8208c7157def5c1fd834406ffa0dc8f`
on 2026-12-22. The delta from `2d50d64e` is the parser
group: returned-view bindings in conjunctions, early departure
from return-only paths, and text reborrows from returned view
parts, including character iteration. The compiler rebuilt
with the preceding compiler and passed its self-check.
Compiler, upstream Rocq files, tests and release gates are
preserved verbatim. No validator or solver input changed.

### Returned views and the parser group

The [focused runner](lean/transfer/parser_group_delta.py)
re-observes the 73 new upstream pins and the complete existing
pin set to detect graph drift caused by the changed lowering.
It uses actual native compiler source checks, whole-program OC
exports, named census frames and legal interpreter runs. Negative
pins are never executed, even when admitted by the source checker.

- The [pin ledger](lean/transfer/pin_evidence.tsv) contains 1,419
  observations: 1,075 OK, 12 improved and 332 pending, with 796
  named census observations. All 73 new pins match their upstream
  expected classification: 47 OK, 26 pending. Of 23 legal pins,
  22 emit true graphs with closed named census rows; the single
  LegalPending case has a false graph. All 23 match separately
  specified interpreter outputs on both native compilers.
- All 50 new illegal pins are either false (39) or graph refusals
  (11). Twenty-five of these still pass the source checker,
  including seven refusals, so those checker gaps remain
  pending, not safe acceptances. None emits a true graph.
  The corrected upstream refusal classifications are retained.
- Of the 1,346 prior pins, seven graph records change. Four legal
  true graphs remain true with unchanged interpreter output;
  two false graphs remain false; `loops_b75_f_item_escapes`
  moves from refused to false and is still source-rejected.
  The other 1,339 prior records remain unchanged. Of 515 carried
  kernel-replayed graphs, 510 retain their graph identity and
  five changed graphs now need fresh replay. The seven changed
  rows are all recorded as not replayed, not credited as proofs.
- The [before/after delta](lean/transfer/parser_group_pin_delta.json)
  records all 80 new/changed rows and their observed diagnostics
  and named fate. The [path controls](lean/transfer/parser_group_path_evidence.json)
  vary only inputs of thirteen upstream legal fixtures to exercise
  the alternate return branches, also checking nested returns,
  fallthrough and non-ASCII character iteration. All thirteen
  match specific expected interpreter output on both compilers.
  Twelve emit true graphs and the known loop-return pending
  variant emits false. These are observations, not kernel proofs.
- [Five graph-marker controls](lean/transfer/parser_group_marker_evidence.json)
  independently observe actual returned-view, borrow, branch,
  iteration and EndChild operations on the new legal graphs.
  The observed hashes agree with the pin ledger; exact marker
  counts and all 23 original legal interpreter expectations are
  now checked by the standard pin replay harness.

### Whole compiler census

The [compiler census delta](lean/transfer/parser_group_compiler_census.json)
comes from complete four-shard runs on the two respective native
compiler/source-tree pairs, not extrapolation from selected frames.
It reproduces the upstream result: 3,619 → 3,708 closed functions
(+89), 226 → 152 valid but open, 36 → 33 refused, and 283
valid under foreign premises unchanged. Total rows increase from
4,164 to 4,176. The three target functions Parser.jump,
Parser.cfg_pred and Parser.member go from refused to closed.
Seventy-four previously open rows close along with those three.
Twelve new helpers close. A raw owner-key comparison identifies
one removed and one added closed row for views_through; its
source is identical except for visibility and it moved from
oc_view to oc_release. The ledger records the source digest and
both rows, leaving no unexplained closed-row losses. Closure is
a compiler-census observation, not an independent proof.

Reproduce from the two full outputs of
`tools/oc_census_sharded.py` with the corresponding compiler binary
and source tree, using four shards:

```sh
python3 -B formal/lean/transfer/parser_group_delta.py --census-before /tmp/before.tsv --census-after /tmp/after.tsv --census-evidence /tmp/parser-census.json
```

### New proof obligations and scope

The new lowering rules reuse the graph validator, but testing
its verdicts cannot establish that the lowering is sound.
Observe and eventually prove the following separately:

1. A short-circuit condition's binding-origin and last-use
   analysis must preserve the returned view through every
   subsequent alias/reborrow use (including nested branches
   and loop iterations), distinguish the two arm paths and
   justify each emitted EndChild. Ignoring writes before the
   call-returned view's declaration must not ignore a write
   after that declaration or a loop-carried use.
2. Return-only departure must retire eligible scopes exactly
   once, innermost first, and preserve other paths' scope
   stacks and loans. No departing block may use an ended
   view or a local retired along that path; nested departures
   and emitter restoration must not cause a runtime reopen
   or double retirement. The graph validator's stack/flow
   checks are necessary, not a proof of source lowering.
3. A text binding from a returned-view part is a shared
   reborrow. Its origin/grant shape, parent hold and iteration
   lifetime must agree with the source reference, and the
   parent cannot end while the child is still used. Refusals
   in closures, under defers, and in unsupported return paths
   remain outside the newly covered model.

**Pending:** 62 new emitted pin graphs and seven changed
prior graphs require independent Rocq/Lean kernel replay;
11 new graphless negative pins receive no graph credit.
The 13 path variants also await independent replay.
No universal theorem for the three rules is claimed. Lean,
Rocq, Z3 and Cargo are unavailable here. The full upstream
Rust harness and larger external sweep were not rerun; our
pin census and focused checks use actual native compilers.
No proof holes, axioms or solver proof credit were added.
No solver witness changed, and the formal input manifest
still verifies. Earlier migration backlog is not included.

Reproduce with the prior conversion pin ledger and the
respective native binaries and compiler source trees:

```sh
git show 6a72dd41:formal/lean/transfer/pin_evidence.tsv >/tmp/prior-parser-pins.tsv
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/parser_group_delta.py --before /absolute/path/to/prior/andc --prior-ledger /tmp/prior-parser-pins.tsv --ledger /tmp/parser-pins.tsv --evidence /tmp/parser-pin-delta.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/parser_group_delta.py --before /absolute/path/to/prior/andc --path-evidence /tmp/parser-path.json
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/parser_group_delta.py --marker-evidence /tmp/parser-markers.json
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/parser_group_delta.py --replay-paths
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix patterns_pj_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix patterns_pr_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix views_pj_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix views_pr_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --case ownership_rules_b4_mp_return --case loops_b75_f_item_escapes --case views_s5_l_arena_ref_destructured --case views_s5j_t_const_else_then_write --case views_s5j_t_destructure_copies_then_write --case views_s5j_f_destructure_view_used_after_write --case views_s5j_f_loop_binding_kept_across_write
```

The graph replay commands need the actual kernels, and unresolved
refusals must continue to be reported as pending.

## Previous evidence (through 2d50d64e)

Upstream synchronized through `2d50d64e972d863de84ed2693e639a58e94fa516`
on 2026-12-22. The delta from `882c0914` adds batched angle
previews, updates command usage and compares the compiler's
original and scratch-v0.2 IR with only final annotation offsets
removed. No proof source, ownership-pin fixture, formal validator
or solver input changed. The compiler rebuilt with the preceding
compiler and passed its self-check. All upstream release gates
remain unchanged.

### Batch angle migration

The [focused runner](lean/transfer/angle_batch_delta.py) reproduces
the new upstream scratch-migration checks with the actual native
compiler, independently of Cargo. The [observed
ledger](lean/transfer/angle_batch_evidence.json) records:

- A single batch preview of all 249 compiler sources and the 13
  loaded std sources returned 262 correctly framed UTF-8 outputs
  (3,418,850 bytes in about 40 seconds on this worker). Only
  scratch files were converted. The converted compiler checks
  against both original v0.1 std and scratch v0.2 std.
  Both actual IR dumps match the original after removing only
  final annotation offsets. The three raw hashes differ; normalized
  equality is not byte equality or a proof of semantic equivalence.
  Original compiler and std snapshots are unchanged.
- The BOM/non-ASCII two-file batch exactly matches both preceding
  and current single-file previews, including UTF-8 lengths.
  Request order and repeated requests are preserved.
  A later unloaded source refuses with empty stdout and the same
  diagnostic as the single preview. Seven invalid/empty path
  requests return usage errors, including validation before a
  missing package is read. Six malformed-frame cases are rejected
  by the independent decoder.
- The upstream annotation-looking string and changed integer probes
  retain their distinctions in normalized IR. Nine independent
  normalizer controls pass. Six legal before/after and tampered
  controls are source-checked and executed in the interpreter;
  actual outputs match the independent expectations, including
  the changed integer and changed string. All six remain graphless
  because their generic definitions lack the String representative.
  The two before/after pairs have identical census hashes; none
  receive graph or kernel credit.
- Nine newly introduced/changed compiler function frames have a
  valid local census observation: `check_file_options`,
  `to_angle_command`, `standalone`, `package_file`, `valid_rel`,
  `batch`, `convert_loaded`, `check_uses`, `formatted_preview`.
  This targeted query stubs other functions. It gives no full call
  closure or independent proof, and the changed compiler lowering
  obligations remain pending. The preceding full census and
  ownership-pin ledger are historical observations, not refreshed
  on this delta.

**Pending:** batch framing/atomic-output correctness and the
migration comparison's semantics are tested, not proved. Normalized
IR comparison does not cover test-only code or required trait
signatures absent from the IR printer. All six legal controls'
graph refusals and nine targeted compiler frames remain
unconverted at the kernel level. No Lean/Rocq/Z3/Cargo available
here, so the upstream Rust test harness itself and independent
kernel replay were not run. No new axioms, holes or solver proof
credit. No solver witness changed. Existing migration backlog is
not included in this run.

Reproduce the observation:

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/angle_batch_delta.py --before /absolute/path/to/prior/andc --evidence /tmp/angle-batch.json
```

The optional `--replay` replays actual emitted true graphs only
if kernels are installed; graphless cases remain unconverted.

## Previous evidence (through 882c0914)

Upstream synchronized through `882c091462c38113aead86224be82dca4da86796`
on 2026-12-22. The delta from `1c713f2d` treats an
instance with `String` for every type parameter
(including associated types) as the representative
of a generic definition holding a parameter value.
The census adds reachability edges from other
instances to that representative, even when the
representative or caller refuses graph construction.
The whole-program emitter no longer refuses a generic
definition solely for holding a parameter value if
such an instance exists. A definition without the
representative and not parameter-free remains refused.
The compiler rebuilt with the preceding compiler and
passed its self-check. Compiler, upstream Rocq sources
and release gates are preserved verbatim; no formal
validator source or solver input changed.

### Generic definitions checked at String

The [focused runner](lean/transfer/generic_string_instances.py)
observes the 16 new upstream pins plus four affected
prior pins. It checks source admission and diagnostics,
whole-program graph verdicts and hashes, legal
interpreter outputs, actual census frame results and
the definition edges in the sharded census. For legal
instances, concrete identity is checked against typed
IR rather than merely assuming which row represents
String. Each case compares the merged and preceding
compilers, recomputes closure by reachability
independently of the reported census closure, and checks
that the shard merge exactly reproduces the serial
census and blockers.

- Six new legal pins emit true graphs with closed
  instance and caller census rows (drain, multiple
  instances, nested calls, Clone, Display, Eq).
  All eight legal pins have exact expected interpreter
  output on both compilers, including the two legal
  graph refusals.
- Five negative pins emit false graphs and reject their
  source. The live-loan list mutation `IllegalHole`
  now source-rejects, so its pin is improved, not a
  remaining source-check hole. No negative source is
  executed.
- Five new pins remain graphless: two legal pending,
  three source-rejected. Copy-only, mixed String/copy
  type arguments and the copy associated-type control
  remain unchecked/open. In the rejected list-element
  case the String instance refuses; the other instance
  locally validates but has the added dependency on
  the refused instance, keeping it and its caller open.
  No proof credit is given to any refusal.
- Two prior pins, `calls_b65_r_holds_t` and
  `calls_b65_r_local_of_t_option`, go from refused to
  true with closed named census targets and unchanged
  interpreter results. The former is now marked Legal
  upstream; the latter improves under its LegalPending
  expectation. Two earlier parameter-free pins have
  unchanged graph digests and closure but new
  representative edges, checked in the focused ledger.

The [focused ledger](lean/transfer/generic_string_instances_evidence.json)
records the actual before/after observations, including
function-indexed shard edges, IR type markers for legal
cases, graph/MIR hashes, diagnostics and closure.
Baseline classifications use the current fixture's pin
expectation, not the old release's fixture set.
The [whole-source ledger](lean/transfer/pin_evidence.tsv)
now has 1,346 pins: 1,029 OK, eleven improved, 306
pending and 723 named census observations. Of the
1,330 previous pins only the two above change
whole-graph verdict records; all 515 carried
kernel-replayed graphs keep their digests. The earlier
angle-package legal/runtime and refusal ledger is also
byte-identical, and previous diagnostic/marker checks
pass. No fresh proof credit is given to old graphs.

### Proof boundary

The generic representative rule is a new proof
obligation, not established by concrete graph replay.
The transfer still needs a checked argument that the
non-copy opaque-leaf String shape and access modes
soundly cover generic bodies under arbitrary allowable
type substitutions, including associated types, trait
operations, recursive/nested generic calls and
representative reachability. A concrete String-frame
verdict alone does not certify the generic definition
or all instantiations. No generic-soundness theorem,
universal proof credit or new axiom is claimed here.

The [compiler census delta](lean/transfer/generic_string_compiler_census.json)
is independently re-observed from complete eight-shard
runs on the respective prior and merged compiler source
trees. The closed row count rises from 3,607 to 3,618
(+11): all seven `parser.drain` instances and
`Parser.apply_attrs` move from open to closed, plus
three new closed helpers (`reach_definition`,
`definition_check`, `string_instance`). Multiset
comparison by clause owner/kind/status/detail shows
no closed row losses. Total functions rise 4,159 to
4,162; 283 remain valid under foreign premises,
valid but open rows fall from 233 to 225, and 36
remain refused.
These are actual compiler-census observations,
not independent kernel proofs of the compiler.
Both runs completed; their output hashes, summaries
and changed row groups are recorded. Reproduce with
`tools/oc_census_sharded.py` (eight shards) on each
corresponding compiler tree, then
`python3 -B formal/lean/transfer/generic_string_census.py --before /tmp/prior.tsv --after /tmp/merged.tsv --evidence /tmp/generic-string-census.json`.

**Pending:** 13 newly emitted graphs (eleven new pins
and two prior refusals) need independent Rocq/Lean
kernel replay; five new graphless pins remain
unconverted at graph level. The new representative
rule remains unproved at generic-definition level.
Lean, Rocq, Z3 and Cargo are unavailable here. No
solver query/witness changed. No proof holes, axioms
or solver proof credit were added. Earlier pending
replays and broader migration backlog remain separate.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/generic_string_instances.py --before /absolute/path/to/prior/andc --evidence /tmp/generic-string.json
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix calls_gd_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix calls_b65_r_holds_t
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix calls_b65_r_local_of_t_option
```

The first command is observation-only. The replay
commands certify only emitted concrete graphs, and
retain pending status for refusals. They are not a
proof of the generic representative rule.

## Previous evidence (through 1c713f2d)

Upstream synchronized through `1c713f2d0a67ed5775b9256ae3d5d5096067f564`
on 2026-12-22. The delta from `30816d84` comprises merges
#257–259: comparison-trap arity diagnostics, formatter
corpus coverage of tools and distinct refusal categories,
and the angle migration rehearsal document. The merged
compiler rebuilt with the preceding compiler and passed
its self-check. Release gates, upstream Rocq sources and
formal validator/solver inputs remain unchanged.

### Comparison traps and formatter delta

The [focused runner](lean/transfer/angle_arity_formatter_delta.py)
extracts the six new upstream test cases and checks
`check`, `ir` and `oc` against their exact E0204/E0402
counts with no output. All 18 phase checks pass.
Four cases now suppress the redundant outer arity
diagnostic, while the short and over-restored cases
retain the genuine error. The preceding compiler
emitted E0402 for all six. The earlier 17 diagnostic
cases and both chained-comparison versions still pass.

Parenthesizing the comparisons in these same six cases
produces four legal controls. Both compilers agree
byte-for-byte on admission, IR, graph, named census and
interpreter output: all four actually print `true`
followed by a newline and emit true OC graphs. The
other two repaired inputs still reject with E0402 and
no E0204. No rejected input is executed. The four new
legal graphs await independent Rocq/Lean kernel replay.

The targeted compiler census reports valid local frames
for the changed `Globals.trap_e0204` and new
`Globals.trap_restored`. The predecessor's checker
frame was also valid. The observed node counts are
222 before, 47 and 147 after, with hashes recorded.
This query stubs unrequested functions; it is neither
a closed call-graph result nor an independent proof of
compiler diagnostic semantics. Those changed compiler
frames remain unconverted at the full-program/kernel
level.

The newly included eight tracked tools and changed
checker source all format, are byte-idempotent and
pass `fmt --check` on scratch copies. Across all 941
compile-fail files, actual lex/parse results and
formatter refusals agree: nine lexical, 23 syntax,
909 accepted by the formatter. Every refused file
retains its bytes; every accepted file is idempotent
and passes `fmt --check`. This reproduces the changed
parts of the Rust corpus test without Cargo, not the
entire existing valid corpus or integration suite.

The [delta evidence](lean/transfer/angle_arity_formatter_evidence.json)
records source hashes, baseline and merged diagnostic
counts, repaired-program graphs and interpreter output,
format digests, refusal totals and targeted frame
observations. All 1,330 prior full-source pins retain
their source/graph digests, admission and named census
status; the same 1,015 OK, nine improved, 306 pending,
707 named census observations and 515 carried graphs
remain. All 12 prior dual-syntax controls retain their
source, converted-source and graph digests and actual
interpreter results; prior proof records are preserved,
not newly re-credited.

The new migration-rehearsal document is upstream
reporting, not fresh evidence of conversion of the
whole repository or proof parity. No notation switch
or release change was made.

**Pending:** four new legal graphs need kernel replay;
the two changed/new compiler frames need independent
full-program proof evidence. Lean, Rocq, Z3 and Cargo
remain unavailable here. No new axioms, proof holes
or solver proof credit were introduced. No new solver
queries or witnesses occur in this delta. The earlier
24-graph replay, source/graph gaps, and compiler-wide
census retry in the previous evidence remain pending.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/angle_arity_formatter_delta.py --observe-only --evidence /tmp/angle-arity.json
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/angle_arity_formatter_delta.py --evidence /tmp/angle-arity.json
```

For baseline comparison, both invocations accept
`--before /absolute/path/to/prior/andc` and
`--before-source /absolute/path/to/prior/compiler`
(the latter is a compiler directory from `30816d84`).
The second command sequence requests fresh kernel replay
of the four legal controls. It does not certify the
targeted compiler census. The observation-only run
does not claim kernel proof credit.

## Previous evidence (through 30816d84)

Upstream synchronized through `30816d8497ca0a157f14621c2764093bb69fb686`
on 2026-12-22. The delta from `e620b212` gives a const
option of fixed views an explicit slot, including match and
conditional initialization, copies, loop-local bindings and
limited still-slot reads. Compiler, upstream Rocq sources
and release gates are preserved verbatim. The compiler
rebuilt with the preceding compiler and passed its
self-check. No upstream Rocq theory, Lean validator or
solver obligation changed.

### Const fixed-view option slots

The [focused runner](lean/transfer/fixed_const_options.py)
checks source admission, graph, named census, emitted MIR
and exact legal interpreter output. Built legal cases
check whole-slot and payload initialization counts,
distinct initialization arms and joined reads where
applicable, shared hold/release followed by fresh fixed
storage, repeated reads, distinct copies and lending
without moving the fresh temporary. Still-slot cases
also check the shared read of the holder's part. These
are MIR shape observations, not general lowering or
lifetime proofs.

- All 45 new pins refused graph construction on the
  preceding compiler. On the merged compiler, 18 legal
  pins emit true graphs with closed named census targets;
  all 20 legal pins produce the independently expected
  interpreter output, including two graphless legal pins.
- Three source-rejected negative pins emit false graphs
  and rejected census targets. Two source-accepted
  `IllegalHole` cases also emit false graphs and remain
  pending; no negative source is interpreted.
- 22 new pins remain graphless: two `LegalPending`,
  19 source-rejected `IllegalUnbuilt` and one
  source-accepted `IllegalUnbuiltHole`. Their exact
  refusal boundaries are recorded. No graph credit is
  given for those cases.
- Of 1,285 previous pins, only
  `params_sv_const_from_match` changes: refused to true,
  with a closed named census target and unchanged legal
  runtime output. It is included in the focused replay
  observations. The other 1,284 retain their source and
  graph digests, admission, graph verdict and named census
  status; all 515 carried kernel-replayed records are
  unchanged.

The [focused ledger](lean/transfer/fixed_const_options_evidence.tsv)
records all 45 new pins plus the changed prior pin, with
source/graph/MIR hashes, admission, shapes for built
legal graphs, named census detail, refusals and legal
runtime output. The [whole-source ledger](lean/transfer/pin_evidence.tsv)
now has 1,330 pins: 1,015 OK, nine improved, 306 pending
and 707 named census observations.

Upstream's roadmap reports that all 17 target functions
are decided: 277 rows formerly blocked on `interp_parts`
became valid under foreign premises, **not closed**;
closed rows increased from 3,599 to 3,606, all from new
helpers. It reports 283 valid under foreign premises,
233 valid with an open obligation and 36 refusals.
Both attempted full compiler census runs exceeded the
240-second limit here; these compiler-wide counts are
upstream-reported, not independently reverified by this
transfer. Retry the full census when resources permit.

**Pending:** 24 newly emitted graphs (23 new, one
previously refused) need Rocq/Lean kernel replay. Three
new source-check holes and 22 graph refusals remain
unconverted, with one hole also graphless. Lean, Rocq,
Z3 and Cargo are unavailable here. No new kernel replay,
Rust suite or solver proof credit is claimed. No proof
hole or axiom was introduced.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/fixed_const_options.py --evidence /tmp/fixed-const-options.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix scoped_ip_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix params_sv_const_from_match
```

The first command is observation-only. The kernel replay
commands retain unresolved status for source or graph
gaps.

## Previous evidence (through e620b212)

Upstream synchronized through `e620b212cfcfbc8c9cc8d97a0952b32f1bf89116`
on 2026-12-22. The delta from `6fa8474e` supports fixed
options of views of shared parameters and their field or
pattern/loop parts, with a limited still-slot path for
arguments derived from returned shared refs. The ownership
lowering reads the protected origin, then materializes
the fixed value and borrows it for a call or comparison.
A view of a still slot may be lent but not named or
returned as a parameter-origin view. Local and mutable
parameter views remain outside this fixed path.
Compiler and release-test sources are preserved verbatim.
The merged compiler rebuilt with the preceding compiler
and passed its self-check. No Rocq theory, Lean validator,
solver obligation or upstream release gate changed.

### Fixed options of shared parameter views

The [focused observation runner](lean/transfer/shared_parameter_options.py)
checks upstream source admission, exported graph, named
census, emitted MIR and legal interpreter output. For built
legal cases it checks shared hold/read and release before
initialization of a fixed temporary, lending without
moving that temporary, option comparison and payload reads,
and receiver-origin returns. The still-slot cases check
the read of the still holder's part, fixed borrowing and
end of the transient alias before the fixed argument call.
Independent parameter operations and two separate shared
field reads are checked where applicable. These are
compiler-output observations, not a proof of general
lowering adequacy or runtime value preservation.

- Fourteen new legal pins emit true graphs and closed named
  census targets. All seventeen legal pins, including the
  three graphless cases, produce the independently expected
  output in the real interpreter.
- Three new negative pins emit false graphs and rejected
  named census targets; two are source-rejected with
  pinned diagnostics and one is source-accepted and
  remains pending. No negative source is executed.
- Thirteen pins remain graphless: three admitted
  `LegalPending`, four source-rejected `IllegalUnbuilt`,
  and six source-accepted `IllegalUnbuiltHole` cases.
  The boundaries include local/mutable views, naming
  still-slot views, choice temporaries and multi-origin
  returns. Exact refusals and named census results are
  recorded, without graph proof credit.
- The preceding compiler refused all 30 new pins, with
  unchanged admission and legal runtime results. All 1,255
  prior pins retain their source/graph digests, admission,
  graph verdicts and named census status. All 26 previous
  tuple-view focused observations remain byte-identical
  including MIR digests.

The [focused ledger](lean/transfer/shared_parameter_options_evidence.tsv)
records all 30 new pins with source/graph/MIR hashes,
admission, shape for built legal graphs, census detail,
refusal and legal runtime output. The
[whole-source ledger](lean/transfer/pin_evidence.tsv) now
has 1,285 pins: 975 OK, eight improved, 302 pending and
662 named census observations. All 515 carried
kernel-replayed graph records are unchanged.

**Pending:** All 17 newly emitted graphs need Rocq/Lean
kernel replay. Seven source-check holes and thirteen
graph refusals remain unconverted; six of the holes
also refuse graph construction. Lean, Rocq, Z3 and Cargo
are unavailable here. No new kernel replay, Rust suite
or solver proof credit is claimed. No proof hole or axiom
was introduced.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/shared_parameter_options.py --evidence /tmp/shared-parameter-options.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix params_sv_
```

The first command is observation-only. The kernel replay
command retains unresolved status for source or graph
gaps.

## Previous evidence (through 6fa8474e)

Upstream synchronized through `6fa8474e77497e2ca45936619e6079fd67d6b085`
on 2026-12-22. The delta from `27e3e124` supports const tuple
destructuring of multiple names whose single, nondynamic
place origin is identical. Bound names read the tuple's
loans again after the element evaluations. Shared parameter
parts still use the existing spread-parts path; multi-origin
and mixed static/local loan tuples remain outside this slice.
Compiler and release-test sources are preserved verbatim.
The merged compiler rebuilt with the preceding compiler and
passed its self-check. No Rocq theory, Lean validator, solver
obligation or upstream release gate changed.

### One-source tuple view splitting

The [focused observation runner](lean/transfer/tuple_of_views.py)
checks upstream source admission, graph, named census, MIR
and legal interpreter output. In the split cases it checks
that the named watches or aliases resolve to the same
storage, that every binding precedes all tuple completion
touches, and that each name remains live until that touch.
It checks alias origin resolution for existing named views,
the end of both names before the later legal write (including
the loop case), and both ends on the early-return edge.
The shared receiver method returns a view of its own parameter
part rather than the other parameter. This is an emitted-MIR
observation, not a proof of general lowering adequacy.

- Ten new legal pins produce true graphs and closed named
  census targets. All eleven legal pins, including the
  graphless two-list case, produce the independently
  expected outputs in the real interpreter.
- Ten new negative pins emit false graphs and rejected named
  census targets; six are source-rejected with pinned errors.
  Four source-accepted upstream `IllegalHole` cases remain
  pending. No negative source is executed.
- Six pins still refuse: one admitted different-source
  `LegalPending` and five source-rejected `IllegalUnbuilt`
  cases covering different origins, a literal beside a
  named loan and multi-parameter returned views (E0601
  or E0613). The exact refusal and census are recorded.
- The preceding compiler refused 25 of the 26 new pins;
  the shared receiver method already produced a true graph.
  Both compilers agree on all eleven legal runtime outputs.
  Re-observation of all 1,229 prior pins shows identical
  source/graph digests, admission, graph verdicts and named
  census results. The previous 20 guard-binding focused
  observations are byte-identical including MIR digests.

The [focused ledger](lean/transfer/tuple_of_views_evidence.tsv)
records all 26 new pins with source/graph/MIR hashes,
shape, admission, census detail, refusal and legal output.
The [whole-source ledger](lean/transfer/pin_evidence.tsv)
now has 1,255 pins: 955 OK, eight improved, 292 pending
and 632 named census observations. All 515 carried
kernel-replayed graph records remain unchanged.

**Pending:** All 20 graphs in this delta need real Rocq/Lean
kernel replay (19 newly supported and one newly enumerated
existing graph). Four source-check holes and six graph
refusals remain unconverted. Lean, Rocq, Z3 and Cargo are
unavailable here. No new kernel replay, Rust suite or solver
proof credit is claimed. No proof hole or axiom was introduced.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/tuple_of_views.py --evidence /tmp/tuple-of-views.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix views_ts_
```

The first command is observation-only. The kernel replay
command retains unresolved status for the source and graph gaps.

## Previous evidence (through 27e3e124)

Upstream synchronized through `27e3e1241d30bbd06ba7f7c166782c09c74a1a27`
on 2026-12-22. The delta from `55e8b97f` adds guard bindings
of viewless subplaces with real and placeholder binding
edges; alias-binding support is limited to the leftmost
conjunct. Compiler and release-test sources are preserved
verbatim. The merged compiler rebuilt with the preceding
compiler and passed its own source check. No Rocq theory,
Lean validator, solver obligation or upstream release gate
changed.

### Guard place-part aliases

The [focused observation runner](lean/transfer/guard_place_parts.py)
checks actual upstream full-program source admission, exported
graph, named census, MIR and legal interpreter execution. For
the built guard shapes it checks the repeated alias watches
on the same origin in distinct real and placeholder blocks,
the route from the real binding to the shared success join,
use before end at that join, and end on guard failure. The
shared-parameter case reads through the grant without a watch.
These are observations of emitted MIR, not a proof of lowering
adequacy or arbitrary guard conjunctions.

- Ten new legal sources emit true graphs and closed named
  census targets. All eleven legal sources (including the
  graphless pending case) produce their independently expected
  output in the real interpreter. The previous compiler
  refused all 20 new graphs, with consistent legal runtime
  output.
- Seven new negative sources emit false graphs and rejected
  named census targets; five are source rejected with
  pinned diagnostics. The two source-accepted upstream
  `IllegalHole` cases are still pending. No negative source
  is executed.
- Three later-conjunct cases still have no graph and a refused
  named census target: one admitted `LegalPending` case and
  two `IllegalUnbuilt` cases that reject with E0510. Record the
  exact refusal and grant no graph proof credit.
- Re-observed all 1,209 prior pins: 1,208 retain their source
  and graph observations. `ownership_rules_b8_d_match_guard`
  now produces a true graph instead of refusing. Its digest
  and improved classification are recorded, without replay
  credit. Its empty main is not a runtime guard test.
  The preceding 20 scoped-tuple call observations remain
  byte-identical, including MIR digests.

The [focused ledger](lean/transfer/guard_place_parts_evidence.tsv)
records all twenty new cases, including emitted MIR digests,
alias shape, census detail, refusal and legal runtime output.
The [whole-source ledger](lean/transfer/pin_evidence.tsv) now
has 1,229 cases: 934 OK, eight improved, 287 pending and 606
named census observations. All 515 carried kernel-replayed
graph records are unchanged.

**Pending:** The 17 newly emitted graphs and the one newly
built prior guard graph need Rocq/Lean kernel replay. The
two source-check holes and three later-conjunct refusals
remain unconverted. Lean, Rocq, Z3 and Cargo are unavailable
here. No fresh kernel replay, Rust suite or solver proof
credit is claimed. No proof holes or axioms were introduced.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/guard_place_parts.py --evidence /tmp/guard-place-parts.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix patterns_gb_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix ownership_rules_b8_d_match_guard
```

The first command is observation-only. The kernel replay
commands retain unresolved status for source or graph gaps.

## Previous evidence (through 55e8b97f)

Upstream synchronized through `55e8b97fa409de3a2b92a6202e6ae6a86b48645e`
on 2026-12-22. The delta from `67ef609d` supports
constant tuple destructuring of a scoped call result. The
whole call is bound under one temporary loan, copy components
are read out before release and moved into their declared
locals afterward, and named view components retain their
original provenance where required. Upstream compiler sources
and release tests are preserved verbatim. The merged compiler
rebuilt with the preceding compiler and passed its own
source check. No Rocq theory, Lean validator, solver obligation
or upstream release gate changed.

### Scoped tuple call results

The [focused observation runner](lean/transfer/scoped_tuple_calls.py)
uses the actual upstream full-program pins, compiler admission,
emitted graph/MIR, census and interpreter output. It checks the
single scoped result binding, exact scalar or composite copy
before its release, post-release move into the new local, and
no subsequent use of the released result slot. It checks name
watches on the original lent storage for nonplain arguments,
including both names ending before a legal later source move.
These are compiler-output observations, not a proof of lowering
adequacy or of general scoped slice returns.

- Twelve new legal sources produce true graphs and closed named
  census targets. Each produces the independently expected
  output in the real interpreter. The preceding compiler refused
  all twelve of their graphs; its legal runtime outputs agree.
- Seven new negative sources emit false graphs and rejected
  named census targets. Four source checks reject with pinned
  errors (three E0505, one E0603). Three accepted-by-source
  upstream `IllegalHole` programs remain pending despite their
  false graphs. No negative case is executed.
- One negative slice-result boundary remains graphless: the
  source checker rejects with E0601 and the named census target
  is rejected, but the whole-program graph refuses a still
  unsupported scoped return. The refusal receives no proof
  credit; the ledger records its exact diagnostic.
- All 1,189 prior full-program pins retain exact source/graph
  digests, admissions, graph verdicts and named census verdicts.
  The previous 14 static-text tuple focused observations
  (including MIR digests) are byte-identical.

The [focused ledger](lean/transfer/scoped_tuple_calls_evidence.tsv)
records all 20 cases, with source/graph/MIR digests, copy and
watch shapes, census status and legal interpreter output. The
[whole-source ledger](lean/transfer/pin_evidence.tsv) now has
1,209 cases: 917 OK, seven improved, 285 pending, and 586 upstream
named census observations. The 515 carried kernel-replayed
graph records remain unchanged.

**Pending:** All 19 newly emitted graphs (12 true, seven
false) require actual Rocq/Lean kernel replay. The three
source-check holes and graphless scoped slice-return boundary
remain unconverted. Lean, Rocq, Z3 and Cargo are unavailable
here. No fresh kernel replay, Rust test suite or solver
proof credit is claimed; earlier proof obligations are
unchanged. No proof holes or axioms were introduced.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/scoped_tuple_calls.py --evidence /tmp/scoped-tuple-call-evidence.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix views_ct_
```

The first command is observation-only. The kernel replay
command intentionally remains nonzero for unresolved source
or graph cases even when emitted false graphs replay.

## Previous evidence (through 67ef609d)

Upstream synchronized through `67ef609d472508ac0712a497c0ca8258d718957a`
on 2026-12-21. One commit since `f161ca78`: static text tuples
selected by matching text now lower the value-producing arms
as ordinary control flow instead of a fixed placeholder. Only
actual shared parameters enter the parameter-temporary table.
The upstream compiler and release-test sources are retained
verbatim. The merged compiler rebuilt with the preceding compiler
and passed its own source check. No Rocq theory, Lean validator,
solver obligation or upstream release gate changed.

### Static text tuple path lowering

The [focused observation runner](lean/transfer/static_text_tuples.py)
uses the upstream pins and actual emitted graph, named census,
MIR and interpreter observations. The tuple components must
be written in each value-producing arm and read after its
join; a returning arm must not initialize or enter the join.
These checks describe the observed control-flow shape, not
a theorem of lowering adequacy.

- Eight new upstream pins: five legal sources produce true
  graphs with closed named census targets and their independently
  expected interpreter output. Three negative cases produce
  false graphs with rejected named census targets; two source
  checks reject with E0505, while one upstream source-check
  hole remains pending. No illegal source is interpreted.
- The preceding compiler refused three of the five new legal
  graphs; all five legal runtime outputs agree with it. Its
  other five whole-program verdicts already matched the pins.
- Of 1,181 prior full-source pins, six emitted graph digests
  changed while their verdicts and source admissions remain
  the same. These are the b22/b23 literal-tuple cases; their new
  graph evidence was observed alongside the new pins. The five
  prior positive programs produce the expected output in the
  actual interpreter; the negative uninitialized-choice
  program rejects with E0510. All six have the same complete
  tuple-component initialization and read shape. The independent
  census check of their `f` functions confirms five closed
  targets and one rejection (these are not upstream named pins).
- All other 1,175 prior graph digests and source/census verdicts
  are unchanged. The 28 computed-loop/optional-parameter
  focused observations, including MIR digests, are byte-identical.

The [focused ledger](lean/transfer/static_text_tuples_evidence.tsv)
records all 14 new or changed graph and MIR digests. The
[whole-source ledger](lean/transfer/pin_evidence.tsv) now has
1,189 cases: 900 OK, seven improved, 282 pending, with 566
upstream named census observations. The six changed b22/b23
graphs were formerly kernel-replayed; their new digests
invalidate that carried credit until replayed again. Exactly
515 previously kernel-replayed graph records remain unchanged.

**Pending:** Eight new and six changed graphs (ten true,
four false) require real Rocq/Lean kernel replay. The one new
source-check hole remains pending even if its false graph
replays. Lean, Rocq, Z3 and Cargo are unavailable here; no
fresh kernel, Rust suite or solver credit is claimed. Earlier
unresolved proof obligations are unchanged. No new proof
holes or axioms were introduced.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/static_text_tuples.py --evidence /tmp/static-tuple-evidence.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix scoped_tp_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins \
  --case ownership_rules_b22_t_if_literal_tuple \
  --case ownership_rules_b22_t_match_literal_tuple \
  --case ownership_rules_b22_t_fixed_tuple_then_write \
  --case ownership_rules_b23_t_typed_literal_tuple \
  --case ownership_rules_b23_t_enum_literal_tuple \
  --case ownership_rules_b23_f_uninit_literal_choice
```

The first command is observation-only; kernel replay requires
the proof tools. The upstream source-check hole is intentionally
not treated as a passing verified source case.

## Previous evidence (through f161ca78)

Upstream synchronized through `f161ca78975de66bbd5b6516b24c9f78681ca7ff`
on 2026-12-21. Two commits since `2a21adb4`: `b7051379` lowers
consuming loops over computed lists, and `f161ca78` matches
optional shared view parameters as fixed values. The upstream
compiler and release-test sources are preserved verbatim.
The newly merged compiler rebuilt with the preceding compiler
and passed its own source check. No Rocq theory, Lean validator,
solver obligation or upstream release gate changed.

### Computed consuming-loop and optional shared-parameter transfer

The [focused runner](lean/transfer/computed_loops_optional.py)
uses the upstream full-program pin scanner, actual compiler
admission, emitted graph and ownership MIR, named census verdict
and independent interpreter-output controls.
The [ledger](lean/transfer/computed_loops_optional_evidence.tsv)
records source, graph and MIR digests and the observed fates.
The compiler observations are not kernel proofs.

- **Computed list sources (15 new pins):** Nine true graphs with
  closed census targets, five false graphs with source-check
  rejection (four E0505, one E0601), and one source-check hole with a
  false graph. The MIR observations check an owned hidden holder
  initialized before the loop, the test and fresh item both reading
  it, and no reassignment of that holder through the loop back
  edge. The nested-loop case has two distinct holders; the
  numeric outer loop is not counted as a consuming list. The
  guard case checks the computed loop in its separate helper.
- **Optional shared view parameters (12 new pins):** Seven true
  graphs with closed census targets; three false graphs (two
  source-check rejections and one source-check hole); two graphless
  refusals. The fixed-value pattern tests check the materialized
  discriminant and payload read, with forwarding/reads on the
  original shared parameter's projected path. The no-binding
  test and rewrapping case have separate MIR checks. One refusal
  is a legal local-slice case, the other an upstream
  `IllegalUnbuiltHole` caller, still accepted by the source checker.
  These refusal boundaries are not proofs.
- All 17 new legal sources, including the graphless legal
  pending source, produce the independently expected output
  in the real interpreter; no illegal source is executed.
  The previous compiler refused all 27 new whole-program graphs;
  its legal runtime outputs agree with the new compiler.
- The old `scoped_fx_copy_parts_wrapped` pin improves from a
  whole-program refusal to a true graph with closed named census
  target and actual output 12 followed by newline. The nested
  copy and text access preserve the shared parameter path in
  the emitted MIR. Both the new focused runner and normal pin
  replay include this changed prior case.

All 1,154 previously recorded pins were re-observed (1,153 exact,
one graph improvement above). All 14 returned-call view-copy
focused observations, including MIR digests, are byte-identical.
The [whole-source ledger](lean/transfer/pin_evidence.tsv) now
contains 1,181 cases: 893 OK, seven improved, 281 pending, with
558 named census observations. The 521 previously kernel-replayed
records are unchanged.

**Pending:** 25 new emitted graphs and the one newly emitted
prior graph (17 true, nine false altogether) still need real
Rocq/Lean kernel replay. Three new illegal-source holes (two
rejected graphs, one refusal) and one legal graphless case
remain unconverted. Lean, Rocq, Cargo and Z3 are not available
here; no kernel replay, Rust test-suite execution or solver
proof credit is claimed. The earlier outstanding foreign,
std-preview, host, package and returned-call proof retries
are unchanged. No previous migration backlog was ported.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/computed_loops_optional.py --evidence /tmp/loop-optional-evidence.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix loops_as_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix params_os_
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --case scoped_fx_copy_parts_wrapped
```

The first command is observation-only. The remaining commands
require the proof tools; the separate pin commands intentionally
remain nonzero for explicitly unresolved source or graph cases
even if existing false graphs replay successfully.

## Previous evidence (through 2a21adb4)

Upstream synchronized through `2a21adb46ff4115bb2975e20c0c44a36e1cd9b55`
on 2026-12-21. The sole delta from `1be1458e` is compiler lowering
for a non-moving `if ... is` on a shared view returned by a call,
where only owned copy fields are bound. The upstream compiler and
its 14 new Gate 3 pins are retained verbatim. The merged compiler
rebuilt with the preceding compiler and passed its own source check.

### Returned-call view copies

The existing reviewed graph-validator transfer is unchanged: the
delta is in the graph producer, not the Rocq theory, Lean validator
or solver obligations. The new
[focused observation runner](lean/transfer/call_view_copies.py)
reads the actual new upstream pin sources. In the named emitted MIR
function it checks the distinct test/copy temporaries, reads under
the returned handle, release before branching and moves of the
owned copies in the true arm. The check does not assert that
independent input loans are always dead at the branch.

- Nine legal sources check, emit true graphs with closed named
  census targets, and produce their independently expected output
  through the actual interpreter.
- Five negative cases emit false graphs and rejected named census
  targets. Three source checks reject with the specified E0505 or
  E0601 diagnostics. Two upstream `IllegalHole` sources still
  pass source checking; they are explicitly pending, not admissible
  programs. No negative case is interpreted.
- All 14 have the expected emitted MIR shape, including both arms
  of the else-if chain, the loop and the separate slice input loan.
  These are lowering observations, not a correctness theorem.
- The 1,140 existing whole-source pins were re-observed; every
  source/graph digest, admission, graph verdict and named census
  verdict is unchanged. Across 1,154 pins the upstream classifications
  are 870 OK, six improved, 278 pending, with 531 named census rows.
  The 521 previously kernel-replayed graph records are unchanged.

The new [observation ledger](lean/transfer/call_view_copies_evidence.tsv)
and [whole-source ledger](lean/transfer/pin_evidence.tsv) identify
the exact source and graph digests. The regular pin replay also
has explicit runtime and source rejection controls for this delta.
All 14 new graph verdicts await actual Rocq/Lean kernel replay.
Lean, Rocq, Cargo and Z3 are unavailable in this environment; no
fresh kernel, Rust suite or solver credit is claimed. The earlier
foreign, standard-library, host and package-preview proof retries
remain outstanding; they were not part of this delta.

```sh
ANDC=/absolute/path/to/merged/andc python3 -B formal/lean/transfer/call_view_copies.py --evidence /tmp/call-view-copies.tsv
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh pins --prefix patterns_ft_
```

The first command is observation-only. The second and third require
the proof tools; the pin runner exits nonzero for unresolved source
or graph expectations even when a false graph replays successfully.

## Previous evidence (through 1be1458e)

Upstream synchronized through `1be1458e11d43bde8f832d4b5bcc1cf20c6b83f9`
on 2026-12-21. Three commits since `dfc20b11`: the ownership
pilot now admits a restricted class of direct foreign calls under
named premises (05810cc7), and the checked angle preview now selects
loaded standard-library files (#256). No Rocq theory, Lean
validator or solver obligation changed; the upstream addition of the
foreign release-test suite is retained verbatim. The merged compiler rebuilt with the preceding compiler and passed
its own source check.

### Direct foreign calls: conditional caller evidence only

The upstream implementation selects a stand-in only for an eligible
non-host foreign direct call in an executable configuration with
no loaded C-ABI function bodies. The signatures are limited to the
specified scalars and raw pointers with no parameter mode, or unit
result. The C symbols are recorded separately from the graph and
propagated through callers and census shards; a symbol-bearing
otherwise-closed caller is counted apart from unconditional closure.
Nothing about code in the foreign provider is verified by that graph.

The new [foreign transfer runner](lean/transfer/foreign_calls.py)
reads the upstream source fixtures, checks their actual admission,
graph verdict, named premises and census metadata, and replays
positive and negative caller graphs via the existing reviewed
validator and fresh Lean kernel when available. The obsolete
`foreign` refusal in the MIR transfer manifest is moved **with its
exact original source** to this runner as a conditional acceptance
case; the manifest fixture digest is updated. The default conversion
comparison runs the new focused foreign check in addition to all
the remaining MIR cases. Upstream Rocq release tests are untouched.

Observed results (not kernel proof credit):

- All 20 upstream eligible signature/caller cases, and the former
  refusal, emitted true graphs with the required symbol notes;
  the older OG lowering still refuses each.
- All seven excluded declarations/forms were refused for the pinned
  reasons, with no graph and no FOREIGN row; the library command is
  excluded. The imported but unused C-ABI body control prevents
  admission; removing that body restores conditional admission.
- Three caller-side loan/move rejection fixtures still yield false
  graphs and the expected source-check errors.
- All five named census cases (wrappers and shared stand-ins,
  recursion, generic instance, rejected caller, and open caller)
  satisfy the pinned fates and symbol sets. Their serial reports
  agree byte-for-byte with the sharded merger at 1, 2 and 3 shards.
  A separate least-fixed-point reachability check recomputes every
  symbol union and unconditional/conditional closure count from
  actual shard rows. The four upstream sharding fixtures match the
  corresponding tested source strings. Two of these extra programs
  emit true graphs, one false, and two are still graphless (generic
  definition and unsupported pattern).
- The [foreign ledger](lean/transfer/foreign_evidence.tsv) records
  36 source cases, 23 true and four false caller graphs (16 distinct
  graph digests), and nine expected graph refusals. All 27 graph
  observations are `pending_kernel`. The per-symbol premise bundle
  is ABI/valid values, ordinary return, preservation of tracked
  state and no callback. Each named provider remains undischarged,
  even after future caller-graph replay. Unsupported provider claims
  remain unsupported; this is not a proof that a given linked
  function meets the assumptions, nor that the compiler lowering is
  correct. No foreign program was linked or executed and no
  interpreter agreement or solver credit is claimed for these cases.

### Standard-library preview

The [std preview transfer runner](lean/transfer/std_angle_preview.py)
checks the actual upstream loaded-library fixtures: prelude, list
and env generic markers; eight unloaded/invalid-path refusals; and
preview of all 13 loadable real std files. Neither the caller nor
the checked-in std was edited. A scratch copy of all 13 previewed
files with a v0.2 marker checks with the v0.1 caller; repeat previews
of the marked prelude/list/env refuse. The all-imports typed IR
matches after removing only printed source byte spans (including
pattern-local spans); source spans change when library text is
reformatted. This fixture is not executed.

A deterministic list control checks and actually interprets under
both complete standard-library spellings, producing `1 7` followed
by a newline. The typed IR matches apart from source spans, and
check, census and OC graph outputs match exactly. The [std preview
ledger](lean/transfer/std_angle_evidence.tsv) records exact source,
library snapshots and one true graph observation, `pending_kernel`.

### Regression evidence and outstanding work

All 1,140 existing whole-source pins retain their exact source and
graph digests, admissions, graph verdicts and 517 census verdicts
(858 OK, six improved, 276 pending); none contains a direct
foreign declaration. The full 20-case host-signature ledger and the
four-case package-preview ledger are byte-identical; their focused
controls and actual interpreter runs still match. The old census
blocker checks still match the independent reachability oracle and
serial/sharded reports, and the carried prior kernel-replayed
angle graph and actual interpreter output still match.

No new proof credit: Lean, Rocq, Z3 and Cargo are unavailable here.
No fresh kernel replay, Rust integration suite or Z3 check was run.
The 27 foreign caller graphs and one std-preview graph await kernel
replay. The earlier four host and two package-preview graph cases
remain pending, with their evidence unchanged. No proof holes,
axioms or solver credit were added. The provider-specific linked
bridges, declared models, lowering adequacy and the outstanding
generic/pattern work are not implemented by these checks. The
upstream compiler-census report about six newly conditional
functions is an upstream measurement, not a remeasurement here.

Reproduce the focused checks and complete kernel replay when the
proof tools are available:

```sh
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh foreign --evidence /tmp/foreign-evidence.tsv
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh std-angle --evidence /tmp/std-angle-evidence.tsv
```

Both commands exit nonzero while a graph replay is pending.
The foreign command can succeed once all expected caller-graph
checks replay, but never discharges the separate provider premises.
Do not count conditional rows as unconditional or treat a graph
verdict as foreign-provider proof. No existing release gate is
replaced.

### Previous package/marker/diagnostic delta (through dfc20b11)

Historical evidence at conversion commit `7985f1c3`.

Upstream synchronized through `dfc20b11d8d528c48161619fc07e00c49f24277c`
on 2026-12-21. Eight commits since `026b6462` (merges #253–255):
the std directory now controls its own syntax version, the checked
angle preview selects a single loaded source in a package, casts
before comparisons receive a checked rewrite refusal, and angle
diagnostics distinguish struct literal annotations and suppress
only the redundant outer arity diagnostic. No Rocq theory, Lean
validator, solver query, formal case inventory, or release gate
changed. The merged compiler rebuilt using the previous compiler
and passed its source self-check.

### Package preview, syntax diagnostics and std-marker delta

The [focused transfer runner](lean/transfer/angle_package_delta.py)
uses the actual upstream fixture sources. Seventeen angle diagnostic
cases reject at check, IR and OC with no output and the required
diagnostic distinctions, including original name/field errors,
redundant versus genuine arity errors, and the struct annotation
repair. Both chained-comparison versions retain their diagnostic.
The JSON help for the generic struct literal includes the type
arguments. No rejected input was executed.

The loaded multi-module package preview converted the main and
sibling source, with indexing intact, mixed-version dependency and
test-only generic marks. The source snapshots did not change during
preview. Unloaded sources, dependency files, inactive cfg items,
already-v0.2 packages, missing inputs and invalid relative paths
were refused with no converted text. No edits were made by the
preview. The original package and its converted copy (in the same
scratch directory) agree byte-for-byte on the typed IR, ownership
census and OC refusal. The interpreter independently produces
`10 41 1` followed by a newline for both; the prior compiler also
agrees on the original. The sibling test-only generic mark
was checked separately.

The cast comparison preview refuses both misplaced-parenthesis
variants. Parenthesizing the cast itself produces equivalent typed
IR, census, graph, and interpreter output across language versions.
The annotated struct literal repair and the generic derive control
also agree with the prior compiler, with actual interpreter results
`0` and `true` respectively (each followed by a newline).
The std-marker controls cover absence, explicit versions with and
without a newline, incompatible prelude/import syntax, the v0.1
caller with a v0.2 std, malformed and unreadable markers, and the
real checked-in std and a scratch copy with an incompatible module.
These are loader/source checks only for edited std trees; none of
those libraries was executed. Malformed markers fail check, IR and
OC without emitting an artifact.

### Evidence and limits

The [delta ledger](lean/transfer/angle_package_evidence.tsv) records
four legal runtime controls. The repaired cast and struct literal
each produce a true OC graph observation, but remain
`pending_kernel` until both Rocq extraction and fresh Lean kernel
replay pass. The package and derived generic type both still refuse
OC at a generic definition; they remain `no_graph`, despite the
actual matching runtime and IR. These are additional concrete
instances of the existing generic-definition limitation, not proof
credit or a new acceptance rule. No solver obligations or witnesses
were introduced by this delta. Lean, Rocq, Z3 and Cargo were not
available in this environment; no Rust integration-suite execution,
fresh kernel replay, or solver proof credit is claimed. No new
axioms or proof holes were added. The four host-signature replay
cases below also remain pending.

All 1,140 existing whole-source pins were re-observed against their
exact source/graph digests, admission, graph status and 517 named
census verdicts; zero changed (858 OK, six improved, 276 pending).
The 12 previous dual-syntax controls also retain their exact
source, converted source and graph digests (ten previously
replayed graphs and two graphless cases). Because the library
loader changed, the 20 host-signature cases and their altered-library
controls were also re-observed: the host ledger is byte-identical,
and the genuine library interpreter control still prints true.
Those older graph proofs are not re-credited.

To reproduce the new focused check and finish the pending graph
replay with proof tools installed:

```sh
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh angle-package --before /absolute/path/to/prior/andc --evidence /tmp/angle-package-evidence.tsv
```

The prior compiler argument is optional. The command exits
nonzero while any positive control is graphless or awaits replay.
It neither changes the default conversion workflow nor replaces
upstream release checks. The previously unconverted work remains
unchanged.

### Previous host-signature delta (through 026b6462)

Historical evidence at conversion commit `83da43eb`.

Upstream synchronized through `026b6462386c2739a62eda51138f2e52dec8112e`
on 2026-12-21. One commit since
`ae7380c0b31d441e1a4bbe2097e5c43b44b92c6b`: host bindings
now require the library's exact declared parameter/result types
and modes rather than symbol and arity alone. Inconsistent loaded
library declarations prevent any ownership verdict. The broader
foreign-call acceptance decision remains prospective. No Rocq
theory, Lean validator, solver query or release gate changed.
The merged compiler rebuilt using the prior compiler and passed
its source self-check.

### Host-signature delta checks and pending kernel replay

The new [host transfer check](lean/transfer/host_bindings.py)
consumes the actual upstream 18-case signature table and wrapper
fixture. All 18 matched the upstream normative census expectations:
three correctly typed declarations have a closed caller and a
true OC graph; 15 incompatible/retired declarations are refused
with the specified symbol-specific reason, including pointer,
result, parameter order, and parameter-mode distinctions; a
correct type alias remains accepted.
Each of the latter also gives status 3 with no graph in both
lowerings. A refused wrapper leaves its caller valid but open;
the entire program has no graph. None of the incompatible
declarations or their wrapper was executed.

Both temporary changed-library controls passed: imports with an
inconsistent declaration and a changed prelude are refused by
OC, OG and the census even though ordinary source checking
succeeds. An unchanged prelude with an inconsistent but unloaded
module still permits the census. No edited library was executed.

An additional genuine library-binding control produced the
independently specified result in the actual interpreter
(`true` followed by a newline), a closed caller and a true OC
graph; the older lowering still refuses that control. The three
correctly typed user declarations were not executed: the
interpreter recognizes the library's own declaration, not arbitrary
user declarations. No host-provider semantics are proved by the
caller graph.

The [host ledger](lean/transfer/host_evidence.tsv) records 20
source cases: four actual true graph observations (three distinct
graph digests) and 16 required graph refusals. The compiler-side
checks passed, but **all four positive graph cases are
`pending_kernel`**, not proof credit. Rocq and Lean were unavailable
here; the focused runner records the exact source/graph digests
and includes extraction against the reviewed validator and fresh
kernel replay, but that path could not be executed. Retry these
specific cases on a future upstream change with those tools.
No new solver obligations or solver witnesses arose; no solver
credit, new axioms, or proof holes were added. Cargo and Z3 were
also unavailable. The Rust integration suite was not run;
the focused compiler checks cover the new upstream fixtures
directly.

To complete verification when the proof tools are available:

```sh
make -C formal -j4 dev
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh host --evidence /tmp/host-evidence.tsv
```

The optional command exits nonzero while any of these graph roots
are pending. It does not replace upstream release checks or the
existing default conversion workflow. The rest of the foreign
call premises, symbol propagation, and checked bridges from the
earlier Gate 3 decision remain unimplemented in this upstream delta.

### Regression evidence

All 1,140 existing whole-source pins were re-observed with the
merged compiler against their exact prior source and graph
digests, source admission, graph status and 517 named census
verdicts. Zero changed; 858 OK, six improved and 276 pending
remain as before. No old graph proof was re-credited, and the
prior pin evidence ledger is unchanged. The prior census
blocker fixtures still match the independent reachability
oracle and serial/sharded results at 1, 3 and 4 shards;
the previous exact graph digest and actual runtime output also
match. The 521 earlier kernel-replayed pin verdicts and all
prior unresolved obligations remain separate from the new host
ledger.

### Previous census diagnostic delta (through ae7380c0)

Historical evidence at conversion commit `89441147`.

Upstream synchronized through `ae7380c0b31d441e1a4bbe2097e5c43b44b92c6b`
on 2026-12-21. One commit since
`696160844c3ebc99b963d96f63531c432e5ad14d`: the ownership
census now prints complete blocker sets, including sources reached
through refused functions; the sharded merger follows the same
reporting rule. No ownership model, validator, solver, formal case
inventory, or release gate changed. This is a diagnostic/source-call
metadata change, not additional ownership admission.

### Focused census delta verification

Rebuilt both compiler heads using the checked-in C bootstrap and
checked the merged compiler against its own source. The new
[census blocker transfer check](lean/transfer/census_blockers.py)
ran the actual compiler on the updated upstream census fixture and
a legal five-blocker control. It independently recomputes the finite
transitive reachability relation from actual shard rows and checks
complete, ordered, unique blocker sets and exact serial/sharded
agreement (1, 3 and 4 shards). It checks the known source-call edges
in the legal control, including repeated edges and paths through
the refused function. Both programs retain identical check, typed
IR, OC status/output and ordinary census output across the two
compiler heads.

Both cases passed: the upstream fixture has ten non-template
rows and seven blocker sets, including all five blockers of main
and both blockers of the scoped-result caller. The legal control
has seven rows and seven blocker sets. The refused range-pattern
body now reports all four of its refused callees and itself, and
both its callers report those same five names with no duplicates.
The independent expected interpreter output (10 followed by a
newline) matched actual execution under both compilers. This legal
control still has no whole-program ownership graph: it receives
no graph proof credit. The rejected upstream fixture was not
executed.

One separate legal angle-generics control's exact emitted graph
digest matches the previous kernel-replayed evidence in
`lean/transfer/angle_evidence.tsv`; both compiler interpreters
also produce its expected output. No new Lean theorem, axiom,
solver witness, or proof credit was introduced. Lean, Rocq, Z3 and
Cargo were unavailable in this run, so no fresh kernel replay,
solver suite or Rust integration suite is claimed. Prior ledger
evidence is unchanged. Indirect calls through function values and
implicit destructor calls are outside this upstream source-call
metadata; these tests are not a universal completeness proof.
Existing pending rows (including generic definitions and the
foreign-call design below) remain pending, as the relevant
lowering/acceptance rules have not changed.

Reproduce the focused diagnostic check:

```sh
ANDC=/absolute/path/to/merged/andc sh formal/verify-conversion.sh blockers --before /absolute/path/to/prior/andc
```

This optional check does not alter or replace release gates.
The previous compiler argument enables the ordinary-output
regression comparisons.

### Previous foreign-call decision (through 69616084)

Historical evidence at conversion commit `a5895782`; its design
obligations remain outstanding.

Upstream synchronized through `696160844c3ebc99b963d96f63531c432e5ad14d`
on 2026-12-21. This delta is the documentation-only Gate 3
[foreign-call decision](../docs/roadmap/formal-plan.md), following
`b7c0b68f6403401ca417ba8d11dd28db42b5eb31`. No compiler,
proof model, generated graph, case inventory, solver, or release
gate changed. The previously verified evidence below carries unchanged;
no new kernel, interpreter or solver runs are claimed for this
documentation update.

### Historical foreign-call transfer obligations (before 05810cc7)

At that revision the upstream decision was prospective, not an implemented acceptance
rule. Preserve the current refusal of unsupported foreign calls.
When the corresponding compiler/model delta arrives:

- Check the tightened host-binding recognition and the specified
  scalar/raw-pointer signature and executable-only eligibility rules,
  including all required refusals. Keep the older lowering's refusal.
- Replay the new pinned caller-side ownership graphs in Rocq and the
  Lean kernel, including loan conflicts, moves, and scope of
  temporaries. Check the actual source admission against the normative
  expectations; graph validity alone does not establish lowering
  correctness or anything about the foreign callee.
- Check actual report and census output independently of graph
  verdicts. Preserve distinct C symbols despite shared stand-ins,
  propagate premises through callers and recursion, verify serial and
  sharded census agreement, and keep admitted-under-foreign-premises
  rows outside the unconditional closed count. Rejected and open
  outcomes must retain their fates.
- Record the ABI/value, ordinary return, tracked-state preservation
  and no-callback premises by symbol. No foreign-provider assumption
  is discharged by a caller-side graph or a solver result. A declared
  model makes the covered claim conditional; a checked bridge to the
  actual linked function is required for discharge. Do not add Lean
  axioms for these premises.
- For unmodeled foreign calls the interpreter's specified refusal is
  not a successful runtime comparison. Track it as not interpreted,
  not as agreement or as an interpreter-replayed solver witness.
  Do not execute inputs violating native-call contracts.

These are outstanding upstream design obligations, not proven or
implemented capabilities of this conversion. No new compiler-generated
cases or formal theorem statements exist in the delta to port or replay.
Revisit when upstream implements the decision.

### Previous angle-generics delta (through b7c0b68)

The following verification is historical evidence at conversion
commit `869d130d`; the implementation and evidence artifacts are
byte-identical in this documentation-only merge.

Upstream synchronized through `b7c0b68f6403401ca417ba8d11dd28db42b5eb31`
on 2026-12-21. Four commits since
`f497d77da9aa8fd032907b3ba0824b4762def888`, including merge #251:
per-source v0.2 angle generics, migration preview, formatting tests,
and explicit callee-name ownership transfer. No upstream Rocq model,
Lean validator or ownership pin inventory changed. The rebuilt
compiler passed its source self-check.

### Dual-syntax upstream delta

The new [angle transfer check](lean/transfer/angle_generics.py)
compares actual v0.1 and v0.2 compiler outputs for 12 legal source
pairs: seven existing ownership pins evaluated under both versions,
four focused generics/comparison controls, and a mixed-package case
with the app and dependency versions swapped. All 12 matched on
source admission, IR bytes, ownership graph output/status/diagnostics,
named census, and actual interpreter results; all interpreter outputs
also matched independently specified expected output. The ambiguous
comparison preview correctly refused without editing its input. Both
new upstream formatting fixtures matched exactly and were idempotent.

Ten pairs produced identical valid whole-program graphs; their
new-version graph bytes were Rocq-checked and independently replayed
in the Lean kernel using the existing reviewed validator extraction.
The other two, `angle_id_call` and `angle_index_generic`, remain
pending because the compiler refuses to export generic definitions
(status 3). They receive no graph proof credit. This is finite
dual-syntax evidence, not a universal parser or rewrite equivalence
proof. The separate [angle ledger](lean/transfer/angle_evidence.tsv)
records exact source (or combined package) and graph digests and
evidence; the ten replays do not inflate the existing pin coverage.

Reproduce with the compiler rebuilt from the merged checkout:

```sh
ANDC=/absolute/path/to/andc sh formal/verify-conversion.sh angle --evidence /tmp/angle-evidence.tsv
```

This optional focused command intentionally exits nonzero until both
graph expectations are satisfied. Retry these two unresolved upstream
delta cases when relevant compiler inputs change. It does not replace
or weaken any release gate and is not part of the existing default
conversion check. The upstream Rust integration suite was not run
because Cargo was unavailable; the focused tests used the actual
rebuilt compiler, not a mock.

### Existing pin evidence and independent checks

All 1,140 prior full-source pins were classified (517 named census
observations): 858 OK, 6 improved, 276 pending, zero mismatches.
Source admission, graph bytes/status/diagnostics and named census
were unchanged across the upstream delta. Actual whole-program graph
outputs: 568 true, 312 false, 260 status-3 refusals.
The [pin evidence ledger](lean/transfer/pin_evidence.tsv) carries
all 521 prior Lean graph verdicts (335 true, 186 false); 439 satisfy
both normative source and graph expectations and 82 have an unresolved
expectation. There are 260 no-graph rows, 356 unreplayed rows and
3 resource-pending graph rows. The 121 previously unresolved delta rows
remain tracked for retry by exact source digest. No existing migration
backlog replay or proof parity is claimed. Runtime controls in
`lowering_pin_cases.json` still require normative interpreter results;
a graph alone is not runtime proof.

All 248 ordinary actual OG, 292 ordinary OC, 375 MIR, 67 template
and five long-block/scoped outputs were unchanged. Inventory and
focused port tests passed. Lean kernel replay checked 7,738 declarations
and 2,768 theorem constants with the existing transitive assumptions
(propext, Quot.sound, Classical.choice); all six negative controls
were rejected. Solver checks passed, including actual interpreter
witness replay and five debit witnesses checked in Lean. Solver
results confer no kernel proof credit. No new axioms or holes.
Upstream release gates, compiler sources and Rocq reference files
are preserved. Universal and strengthened graph-safety theorems
remain unported.

### Previous Gate 3 delta (through f497d77)

Historical evidence at conversion commit `3f6da5a`; its ledger counts
are superseded by the current evidence above.

Upstream synchronized through `f497d77da9aa8fd032907b3ba0824b4762def888`
on 2026-12-21. Two commits since
`7c4f9451ff30ecf233169c6107bb45e3c57f8a27`: Gate 3 wide integer
aggregate/handed-literal lowering and the measured is_two_pow_64 gain.
Upstream adds 12 ownership pins. The upstream roadmap also records
completion of the previously outstanding review of 4a4ff81 and the
new review of 6589a1a, and describes corrections to its run-comparison
harness. No Rocq model or generated Lean validator changed. The
rebuilt compiler passed its source self-check.

### Upstream delta verification

Compared all 1,128 previous full-source pins on both compilers:
source admission, graph output/status/diagnostics and named census
outputs are unchanged. Ten new whole-program graphs (six true,
four false) were Rocq-checked and independently replayed by the Lean
kernel. Eight of 12 fully satisfy the normative source and graph
expectations: six legal and two rejected illegal cases. All seven
legal inputs, including the one legal pending case, matched
independently specified output in the actual interpreter. Six
exported legal graphs also have focused checks of the signed integer
leaf representation, including the high-bit boundary and the shared
bit pattern of unsigned max and signed minus one. Two false graphs
retain pending source-checker expectations. The two remaining
inputs have no whole-program graph (one legal and one source-rejected
illegal input); they receive no graph proof credit. Illegal inputs
were not executed. The focused replay command exits nonzero for
these four outstanding graph/source expectations. All new rows are
recorded by exact source digest; no defective behavior is pinned as
a passing expectation.

### New arithmetic obligation

`Pilot/Contracts.lean` proves four separately kernel-replayed roots
for the mathematical signed representative of a 64-bit unsigned
pattern: signed range, preservation of zero/nonzero, modular
round-trip to the original bits, and boundary values. The proof
assumes the input lies in the unsigned 64-bit domain and uses
ordinary integer arithmetic, not solver proof credit. The named
roots are required by `Replay.lean`. This establishes the arithmetic
property required by the newly emitted bit representation. The
positive graph markers and actual interpreter outputs test the
compiler on the new inputs. Neither the arithmetic lemma nor these
finite graph verdicts prove that every compiler cast is modeled
correctly, or that all ownership-MIR validators are invariant under
this representation; those general correspondence claims are not
credited here.

### Current coverage and remaining work

All 1,140 full-source pins were classified (517 named census observations):
858 OK, 6 improved, 276 pending, zero mismatches.
Actual whole-program graph outputs: 568 true, 312 false,
260 status-3 refusals. The 117 unresolved prior delta rows
identified by `prior_delta_retry` were reclassified against the actual
current compiler. No unchanged graph was replayed for the existing
migration backlog.

The [pin evidence ledger](lean/transfer/pin_evidence.tsv) tracks exact
source and graph digests, normative expectations, source admission, named
census, classification, proof evidence and scope. `replayed` is actual
compiler output checked by a Rocq theorem and independently replayed in
the Lean kernel in this update; `carried` is byte-identical earlier graph
evidence. `no_graph`, `not_replayed` and `resource_pending` are not proofs.
The runtime controls in `lowering_pin_cases.json` must also satisfy
the normative required output before a full pin replay can pass;
a graph alone is not runtime proof. The two legal pending copy-argument
controls from an earlier delta remain subject to those runtime
expectations.

At cutoff 521 rows have actual Lean graph verdict evidence
(335 true, 186 false; 10 freshly replayed,
511 carried). Of these, 439 satisfy both the specified
source admission and graph expectations, 82 are independently
replayed graph observations with an unresolved expectation.
There are 260 no-graph rows, 356 unreplayed graph rows
and 3 resource-pending graph rows. Earlier
resource-blocked b4 inputs are unchanged; retry their extraction only
on a changed input or available resources. Retry unresolved upstream
delta rows by exact source digest on future upstream changes.

### Independent verification

All 248 ordinary actual `og` exports match the upstream Rocq oracle
bytes. All 292 actual `oc` ordinary/pair outputs, 375 prior MIR
outputs, 67 prior template-built sources and five long-block/scoped
parameter outputs are byte-identical, including unsupported output
diagnostics. Existing source and interpreter controls match or retain
their previously recorded pending expectations.

Lean and solver verification wrappers, inventory and focused port
tests passed. Lean kernel replay checked 7,738 declarations and 2,768
theorem constants over Std with only the existing transitive assumptions
(propext, Quot.sound, Classical.choice); all six negative controls
were rejected. The solver wrapper ran actual interpreter witness replay
and checked the five debit witnesses in Lean. Solver results are
counterexample/consistency evidence, not kernel proof credit.
No new axioms or holes; upstream release gates and Rocq reference files
remain byte-identical. Targeted delta verification is not proof
parity or release certification. The universal and strengthened
graph-safety theorems remain unported.

### Previous Gate 3 delta (through 7c4f945)

Historical evidence at conversion commit `9b1764f`; its ledger counts
are superseded by the current evidence above.

Upstream synchronized through `7c4f9451ff30ecf233169c6107bb45e3c57f8a27`
on 2026-12-21. Four commits since
`e40cce826d6dd76d2aa9b5652e1948e7a4ff115e`: corrected Gate 3
dependency rankings, lowering of handed str fields chosen among text
literals, and the measured field_denial gain. Upstream adds 16 pins;
neither the Rocq model nor the Lean validator changed. The rebuilt
compiler passed its source self-check. The upstream roadmap records
that the independent review of 4a4ff81 had not finished; these focused
checks are not a replacement for that review.

### Upstream delta verification

Compared all 1,112 previous full-source pins on both compilers:
source admission, graph output/status/diagnostics and named census
outputs are unchanged. Eight new whole-program graphs (five true,
three false) were Rocq-checked and independently replayed by the Lean
kernel. Seven of 16 fully satisfy the normative source and graph
expectations: five legal cases and two rejected illegal cases. All
nine legal inputs, including the four legal pending cases, matched
independently specified output in the actual interpreter. Four legal
and four illegal inputs still have no graph and earn no graph proof
credit. Three of the four unexported illegal inputs do satisfy their
source-rejection expectation. One further negative graph has been
replayed but still has a pending source-checker expectation. Illegal inputs were not executed.
The focused replay command exits nonzero for these nine unresolved
graph/source expectations. All new rows are recorded by exact source
digest; no defective behavior is pinned as a passing expectation.

### Current coverage and remaining work

All 1,128 full-source pins were classified (505 named census observations):
849 OK, 6 improved, 273 pending, zero mismatches.
Actual whole-program graph outputs: 562 true, 308 false,
258 status-3 refusals. The 108 unresolved prior delta rows
identified by `prior_delta_retry` were reclassified against the actual
current compiler. No unchanged graph was replayed for the existing
migration backlog.

The [pin evidence ledger](lean/transfer/pin_evidence.tsv) tracks exact
source and graph digests, normative expectations, source admission, named
census, classification, proof evidence and scope. `replayed` is actual
compiler output checked by a Rocq theorem and independently replayed in
the Lean kernel in this update; `carried` is byte-identical earlier graph
evidence. `no_graph`, `not_replayed` and `resource_pending` are not proofs.
The runtime controls are in `lowering_pin_cases.json` and must also
satisfy the normative required output before a full pin replay can pass;
a graph alone is not runtime proof. The two legal pending copy-argument
controls from an earlier delta remain subject to those runtime
expectations.

At cutoff 511 rows have actual Lean graph verdict evidence
(329 true, 182 false; 8 freshly replayed,
503 carried). Of these, 431 satisfy both the specified
source admission and graph expectations, 80 are independently
replayed graph observations with an unresolved expectation.
There are 258 no-graph rows, 356 unreplayed graph rows
and 3 resource-pending graph rows. Earlier
resource-blocked b4 inputs are unchanged; retry their extraction only
on a changed input or available resources. Retry unresolved upstream
delta rows by exact source digest on future upstream changes.

### Independent verification

All 248 ordinary actual `og` exports match the upstream Rocq oracle
bytes. All 292 actual `oc` ordinary/pair outputs, 375 prior MIR
outputs, 67 prior template-built sources and five long-block/scoped
parameter outputs are byte-identical, including unsupported output
diagnostics. Existing source and interpreter controls match or retain
their previously recorded pending expectations.

Lean and solver verification wrappers, inventory and focused port
tests passed. Lean kernel replay checked 7,733 declarations and 2,764
theorem constants over Std with only the existing transitive assumptions
(propext, Quot.sound, Classical.choice); all six negative controls
were rejected. The solver wrapper ran actual interpreter witness replay
and checked the five debit witnesses in Lean. Solver results are
counterexample/consistency evidence, not kernel proof credit.
No new axioms or holes; upstream release gates and Rocq reference files
remain byte-identical. Targeted delta verification is not proof
parity or release certification. The universal and strengthened
graph-safety theorems remain unported.

### Previous Gate 3 delta (through e40cce8)

Historical evidence at conversion commit `94d7eb9`; its ledger counts
are superseded by the current evidence above.

Upstream synchronized through `e40cce826d6dd76d2aa9b5652e1948e7a4ff115e`
on 2026-12-21. Four commits since
`e308c54503a479a0b04d5d586c435fbdbb72242b`: Gate 3 copy-only
slice-element match lowering, the measured-gain and shared-call-builder
roadmap updates, and the call-builder refactoring. The upstream pin
table adds 24 inputs. Neither the Rocq model nor the Lean validator
changed. The rebuilt compiler passed its source self-check.

### Upstream delta verification

Compared all 1,088 previous full-source pins on both compilers.
Source admission, graph output/status/diagnostics and named census
outputs are unchanged for every previous pin.
The new inputs produced 17 whole-program graphs (seven true, ten false)
checked by Rocq and independently replayed by the Lean kernel. Ten of
24 satisfy the normative source and graph expectations: seven legal
cases also passed independent expected-output checks with the actual
interpreter, and three illegal cases were rejected by both checkers.
Seven additional false graphs still have pending source-checker
expectations. Seven other inputs have no graph and receive no proof
credit. Illegal inputs were not executed. The focused replay command
exits nonzero while these 14 expectations are unresolved. No defective
behavior is treated as a passing expectation. All new rows are recorded
by exact source digest.

### Current coverage and remaining work

All 1,112 full-source pins were classified (489 named census observations):
839 OK, 6 improved, 267 pending, zero mismatches.
Actual whole-program graph outputs: 557 true, 305 false,
250 status-3 refusals. The 94 unresolved prior delta rows
identified by `prior_delta_retry` were reclassified against the actual
current compiler. No unchanged graph was replayed for the existing migration
backlog.

The [pin evidence ledger](lean/transfer/pin_evidence.tsv) tracks exact
source and graph digests, normative expectations, source admission, named
census, classification, proof evidence and scope. `replayed` is actual
compiler output checked by a Rocq theorem and independently replayed in
the Lean kernel in this update; `carried` is byte-identical earlier graph
evidence. `no_graph`, `not_replayed` and `resource_pending` are not proofs.
The runtime pending controls are in `lowering_pin_cases.json` and must
also satisfy the required output before a full pin replay can pass; a
graph alone is not runtime proof. The two legal pending copy-argument
controls from the preceding delta remain subject to their normative
runtime expectations.

At cutoff 503 rows have actual Lean graph verdict evidence
(324 true, 179 false; 17 freshly replayed,
486 carried). Of these, 424 satisfy both the specified
source admission and graph expectations, 79 are independently
replayed graph observations with an unresolved expectation.
There are 250 no-graph rows, 356 unreplayed graph rows
and 3 resource-pending graph rows. Earlier
resource-blocked b4 inputs are unchanged; retry their extraction only
on a changed input or available resources. Retry unresolved upstream
delta rows by exact source digest on future upstream changes.

### Independent verification

All 248 ordinary actual `og` exports match the upstream Rocq oracle
bytes. All 292 actual `oc` ordinary/pair outputs, 375 prior MIR
outputs, 67 prior template-built sources and five long-block/scoped
parameter outputs are byte-identical, including unsupported output
diagnostics. Existing source and interpreter controls match or retain
their previously recorded pending expectations.

Lean and solver verification wrappers, inventory and focused port
tests passed. Lean kernel replay checked 7,733 declarations and 2,764
theorem constants over Std with only the existing transitive assumptions
(propext, Quot.sound, Classical.choice); all six negative controls
were rejected. The solver wrapper ran actual interpreter witness replay
and checked the five debit witnesses in Lean. Solver results are
counterexample/consistency evidence, not kernel proof credit.
No new axioms or holes; upstream release gates and Rocq reference files
remain byte-identical. Targeted delta verification is not proof
parity or release certification. The universal and strengthened
graph-safety theorems remain unported.

### Previous Gate 3 delta (through e308c54)

Historical evidence at conversion commit `115cb9f`; its ledger counts
are superseded by the current evidence above.

Upstream synchronized through `e308c54503a479a0b04d5d586c435fbdbb72242b`
on 2026-12-21. Three commits since
`fa5894396e60e613df3f4ed7236302db65b312ce`: copy locals read by address
and exposed to subsequent mutable lends, the Gate 3 roadmap update, and
S5l (indexing a copy element of an owned list result via a fresh
temporary). Upstream adds nine ownership pins. Neither the Rocq model
nor the Lean validator changed. The rebuilt compiler passed self-check.

### Upstream delta verification

Compared the previous 1,079 full-source pins on both compilers: source
admission, graph bytes/status/diagnostics, named census outputs and
prior focused controls all match. The new proof scope is nine pins,
with seven whole-program graphs (four true, three false). Every one
was Rocq-checked and independently Lean kernel-replayed. The four
legal graphs also satisfy source admission and named census; their
actual interpreter output matches the independent expected output.
All three negative graphs reject and the source checker reports the
specific moved-value error; the negative programs were not executed.

Two additional legal pending cases have both a graph-export gap and a
runtime semantics gap. The source checker admits them, but the pilot
refuses to emit a graph. The real interpreter reports the later value,
rather than the value from before the subsequent argument's mutation,
contrary to the specified copy semantics described by upstream #217.
The required output is `yes`; the observed output is `no`.
The replay control keeps the required output and explicitly flags
the discrepancy as pending while the upstream row is `LegalPending`.
It does not pin the defective output as a passing regression, and
the command exits nonzero until the expectations are actually met.
An interpreter crash remains a test failure. No proof credit for these
two cases. The other seven cases satisfy the normative graph and source
expectations, including actual runtime output on legal inputs.
All nine rows are recorded by source digest.

### Current coverage and remaining work

All 1,088 full-source pins were classified (465 named census observations):
829 OK, 6 improved, 253 pending, zero mismatches.
Actual whole-program graph outputs: 550 true, 295 false,
243 status-3 refusals. The previous 92 unresolved delta rows
identified by `prior_delta_retry` were reclassified against the actual
current compiler. No old unchanged graph was re-replayed merely to
address the existing migration backlog.

The [pin evidence ledger](lean/transfer/pin_evidence.tsv) tracks
exact source and graph digests, normative expectations, source
admission, named census, classification, proof evidence and scope.
`replayed` is an actual compiler output Rocq theorem plus independent
Lean kernel replay in this update; `carried` is byte-identical earlier
graph evidence. `no_graph`, `not_replayed` and `resource_pending`
are not proofs. The runtime pending controls are in
`lowering_pin_cases.json` and must also satisfy the required output
before a full pin replay can pass; a graph alone is not runtime proof.

At cutoff 486 rows have actual Lean graph verdict evidence
(317 true, 169 false; 7 freshly replayed,
479 carried). Of these, 414 satisfy both the specified
source admission and graph expectations, 72 are independently
replayed graph observations with an unresolved expectation.
There are 243 no-graph rows, 356 unreplayed graph rows
and 3 resource-pending graph rows. The three earlier
resource-blocked b4 graphs are unchanged; retry their extraction only
on a changed input or available resources. Retry unresolved upstream
delta rows by exact source digest on future upstream changes.

### Independent verification

All 248 ordinary actual `og` exports match the upstream Rocq oracle
bytes. All 292 actual `oc` ordinary/pair outputs, 375 prior MIR
outputs, 67 prior template-built sources and five long-block/scoped
parameter outputs are byte-identical, including unsupported output
diagnostics. Existing source and interpreter controls match.

Lean and solver verification wrappers, inventory and focused port
tests passed. Lean kernel replay checked 7,733 declarations and 2,764
theorem constants over Std with only the existing transitive assumptions
(propext, Quot.sound, Classical.choice); all six negative controls
were rejected. The solver wrapper ran actual interpreter witness replay
and checked the five debit witnesses in Lean. Solver results are
counterexample/consistency evidence, not kernel proof credit.
No new axioms or holes; upstream release gates and Rocq reference files
remain byte-identical. Targeted delta verification is not proof
parity or release certification. The universal and strengthened
graph-safety theorems remain unported.

### Previous copy-argument delta (through fa58943)

Historical evidence at conversion commit `068c96a`; its ledger counts
are superseded by the current evidence above.

Upstream synchronized through `fa5894396e60e613df3f4ed7236302db65b312ce`
on 2026-12-20. The single-commit delta since
`b8953032b2851f8b079611f2796a0e584ff96f6e` changes the compiler's
treatment of copy arguments read by address in calls returning views,
and adds twelve ownership pins. Neither the Rocq model nor the Lean
validator changed. The rebuilt compiler passed its source self-check.

### Upstream delta verification

Compared all 1,067 existing full-source pin inputs with the preceding
compiler. Source admission is identical for all of them; 1,059 have
byte-identical graph output, status and diagnostics. Eight scoped
record/returned-view graphs changed (b37 and b41): five true and three
false. All eight were freshly Rocq-checked and independently Lean
kernel-replayed. The three false graphs still correspond to
source-admission holes, not complete negative checks. Five existing
named census outputs changed, three alongside the graph changes and
two without them (b51); the latter are existing whole-program
status-3 refusals and receive no graph proof credit.

The twelve added `calls_ca_` pins were classified using the upstream
normative Pin enum. The four legal cases have true graphs, valid named
census and source admission. All four received independent Lean
kernel replay with focused graph-operation markers and real interpreter
outputs (yes, yes, 73, no). The eight illegal cases still pass the
compiler source checker. One emits a false graph; that graph was
Rocq-checked and kernel-replayed, but its source-admission expectation
is pending. Seven return status 3 with no graph. Illegal programs were
not executed. No expectation was weakened to require the current
source-admission hole or refusal. The pin runner exits nonzero while
these expectations remain pending.

Thus the actual new/changed-export delta contains twenty inputs, all
thirteen emitted graphs kernel-replayed and seven no-graph refusals.
Nine of the twenty satisfy both normative graph and source expectations;
eleven remain pending (seven no graph, four false graphs with source
admission holes). Including the two census-only changed rows, the
tracked delta is twenty-two with thirteen unresolved complete checks.
All changes are recorded by exact source digest, not positional index.

### Current coverage and remaining work

All 1,079 full-source rows were classified (456 named census observations):
822 OK, six improved, 251 pending, zero mismatches. Actual whole-program
outputs: 546 true, 292 false, 241 status-3 refusals.

The current [pin evidence ledger](lean/transfer/pin_evidence.tsv)
records source and actual graph digests, normative pin types, admission,
census, classification, proof evidence and delta scope.
`replayed` means actual graph Rocq theorem plus independent Lean kernel
replay in this update; `carried` means byte-identical earlier graph
evidence. `no_graph`, `not_replayed` and `resource_pending` are
not proofs. `prior_delta_retry` identifies unresolved earlier
upstream-delta expectations (rather than the existing migration backlog).
New/changed rows are identified by their respective delta scope.

At cutoff 479 rows have actual Lean graph verdict evidence
(313 true, 166 false; 13 freshly replayed,
466 carried). Of these, 407 satisfy both specified source
admission and graph expectations; 72 are independently replayed
graph observations with an unresolved expectation. There are
241 no-graph rows, 356 unreplayed graph rows,
and 3 resource-pending graph rows. The earlier
79 unresolved delta rows identified by `prior_delta_retry` were
reclassified against actual current exports; unchanged proof evidence
was carried, not recomputed. The three earlier resource-blocked b4
graphs are unchanged. Do not repeat their extraction absent an input
or resource change. Recheck unresolved upstream delta rows on later
upstream changes; no work on the existing migration backlog in this
maintenance run.

### Independent verification

All 248 ordinary actual `og` exports still match upstream Rocq oracle
bytes. All 292 earlier actual `oc` ordinary/pair outputs and all 375
earlier MIR outputs are byte-identical (including unsupported output
diagnostics). Existing source and interpreter controls matched.
The 67 template-built sources and five long-block/scoped-parameter
outputs are unchanged.

The full Lean and solver wrappers, inventory and focused port tests
passed. Lean kernel replay checked 7,733 declarations and 2,764
theorem constants over Std, with only the existing transitive
assumptions (propext, Quot.sound, Classical.choice); all six negative
controls were rejected. The solver wrapper ran actual interpreter
witness replay and Lean's five debit witness checks. Solver outcomes
are counterexample/consistency evidence, not proof credit.
No new axioms or holes. Upstream Rocq/reference and release gate files
remain byte-identical. This is targeted delta verification, not proof
parity or release certification; the universal and strengthened
graph-safety theorems remain unported.

### Previous Gate 3 delta (through b895303)

Historical evidence at conversion commit `304c056`; its ledger counts
are superseded by the current evidence above.

Upstream synchronized through `b8953032b2851f8b079611f2796a0e584ff96f6e`
on 2026-12-20, since `769208594a475990d93768542fc2dd8a07236f37`.
The delta consists of #247's explicit ownership pin classifications,
fixed scoped-value effects, scalar built-ins and String.pop (b72),
static text fields (b74), exclusive foreach grants (b75), returned
view origin names and held arguments (S5/S5c), text-literal scoped
values (S5b), moves out of call-result parts (S5f), declarations at
the start of returned-view regions (S5j), guard conjunct bindings
(S5k), and the additional copy-argument holes. No Rocq theorem/model
or Lean validator changed. The seed-built compiler passed its own
source check.

### Pin expectation policy and current coverage

`ownership_pins.py` now uses `tools/oc_pinscan.py`'s parser and
normative Pin enum rather than the removed FOUR/SIX observed-verdict
tuple parser. A legal program requires a true graph and source
admission; an illegal program requires a false graph and source
rejection. Pending legal rejections and illegal source-admission
holes do not satisfy the expectation, even when their actual graph
is independently kernel-replayed. Status 3 remains an observation
of no graph, never a proof. A correct improvement is accepted
immediately instead of requiring the earlier refusal. Existing
runtime/source-error controls are preserved; historical refusal
diagnostics and incomplete census are not frozen as requirements.

All 1,067 full-source rows were run through the new scanner's
classification (444 named census observations): 818 OK, six
improved, 243 pending, zero mismatches. Actual whole graphs: 542
true, 291 false, 234 status-3 refusals. Of the 806 old pin rows,
804 have identical source text; 792 of those have identical
compiler export status, graph bytes and diagnostics. Twelve
changed exports and two modified sources are in this delta.
There are 261 additional rows: 109 new literal inputs and 152
previously existing inputs newly exposed by the scanner's explicit
enum. Compared against the prior compiler, three of those 152
have changed exports and 149 are unchanged. The unchanged old
migration backlog was not kernel-replayed on this update.
Ten existing named census outputs changed, including three
census-only changes; their current classifications are observed
but not credited as graph proofs.

The exact current source and actual graph digests, normative pin
types, source admission, census fate, upstream classifications,
proof evidence and delta scopes are in
[`formal/lean/transfer/pin_evidence.tsv`](lean/transfer/pin_evidence.tsv).
Use that ledger instead of historical range offsets below, which
refer to earlier scanner versions. `replayed` means actual graph
Rocq theorem plus independent Lean kernel replay in this update;
`carried` means byte-identical graph evidence from an earlier
replay. `no_graph` is a status-3 observation, `not_replayed` is
unconverted/unreplayed, and `resource_pending` is the known
extraction resource limit. Upstream `pending` does not become a
passing expectation merely because its graph was replayed.

At cutoff 466 of 1,067 rows have actual Lean graph verdict
evidence (304 true, 162 false; 82 freshly replayed,
384 carried). Only 398 satisfy both the specified
graph and source expectation with kernel evidence; 68
are graph observations with an unresolved expectation. There are
234 no-graph rows, 364 unreplayed graph rows and
3 resource-pending graph rows. These are deliberately
different from the previous 540/806 metric, which included 158
historical status-3 refusal checks and older observed verdicts.

The actual new/changed-input or changed-export scope is 126 rows:
111 new/modified literal inputs, twelve changed prior same-source
exports and three changed previously unenumerated inputs. 82 actual
graphs were freshly kernel-replayed; 44 were no-graph refusals,
and 0 actual graphs remain unreplayed. Of these 126, 59 satisfy
both specified admission and graph expectations with kernel evidence;
67 remain unresolved as complete checks.
Every new or changed graph in the delta was kernel-replayed.

The six earlier b69/b70 pending expectations are still pending:
their graphs, refusal diagnostics, legal interpreter results and
source rejection are unchanged; the three already replayed false
legal graphs are observations only. The three earlier b4 resource
limits also have unchanged export bytes. Do not rerun their
multi-gigabyte extractions merely because unrelated main commits
landed; retry if the graph or available resources change. Newly
enumerated existing unchanged inputs and the prior conversion
backlog remain outside this targeted replay. On later upstream
changes, consult the ledger and retry changed/unresolved delta
rows by exact name/source digest; no credit for a status-3 row.

### Independent graph and runtime controls

All 248 actual ordinary `og` exports still match upstream oracle
bytes. Of 292 prior actual `oc` outputs, 291 are byte-identical:
`OgCopyViewBad` now emits a false graph instead of refusing.
It was Rocq-checked and Lean kernel-replayed with its rejection
location and adjacent-point control. Source admission still
accepts this illegal source; this is recorded as an observation,
not a test requiring the source hole.

Of 368 previous MIR cases, 362 outputs were identical and six
changed (four true, one false, one status-3 diagnostic). The five
new graphs were freshly replayed, with the negative location and
adjacent point checked. The changed refusal now explicitly reports
a returned view borrowing a temporary; no proof credit. The source
and prior interpreter controls matched. The six new selected
negative source-and-graph controls for b72, b75, S5, S5b and S5k
also receive independent rejection location and adjacent-point
checks through `ownership_mir.py`. These are additional obligations
for the same pin programs, not six extra distinct pin verdicts.

Eight focused new legal pin controls use graph operation markers
and independently specified real interpreter outputs (4, 1 2,
1 2, 9, 9, 10 1, 3 1, 2). They cover scalar pop, call-result parts,
mutable loop exit, independent returned views, later guard bindings,
literal scoped parts and returned-view destructuring. Six negative
controls pin the specific source error and rejected graph, including
moved value, live loan and definitely-assigned errors. Illegal
programs were not executed.

All 67 prior template-built sources were compared; one unsupported
mutable-element template has a changed refusal diagnostic, no
graph. The reviewed template literals are unchanged, with the
fixture hash updated for the upstream pin policy; the other 66
exports and the five long-block/scoped-parameter actual graphs
are byte-identical. No unconverted template input is claimed
covered.

Both Lean and solver verification wrappers passed. Lean kernel
replay checked 7,733 declarations and 2,764 theorem constants
over Std with only the existing transitive assumptions
(propext, Quot.sound, Classical.choice); all six negative controls
were rejected. The solver wrapper ran actual interpreter witness
replay and Lean's five debit witness checks. Solver results are
counterexample/consistency evidence, not proof credit. The port
inventory and focused tests passed (470 sources, 92 audit files,
35 mapped assumption-audit commands and 75 pending).

Upstream release gates and Rocq reference files remain byte-identical.
This is targeted delta verification, not proof parity or release
certification. The universal `validated11_certified` and strengthened
symbolic-name, frame and graph-safety theorems remain unported.
No new axioms, holes or solver proof credit.

### Previous b68–b70 delta (through 7692085)

Upstream synchronized through `769208594a475990d93768542fc2dd8a07236f37`
on 2026-12-20. Since `eec3118458c87c2b53bb1294ca446cb07a59037b`,
the upstream delta is b68 (`64bff0e`, copy out of views before
writes in compiler code), b69 (`7acc458`, static arrays of text
literals), b70 (`405f5a1`, partial-store sibling holds with the
collapsed-single-field fallback), and `7692085` (known-bug test
policy, #248). Neither the Rocq model nor the Lean validator
changed. The compiler was rebuilt from the seed and checked its
own compiler sources successfully.

All 248 ordinary actual `og` exports matched the upstream
oracle bytes. Of the 292 previous actual `oc` outputs
(248 oracles and 44 paired sources), 282 matched status, graph
and diagnostics, including the existing receiver-pair no-graph
error. Ten ordinary oracles changed graph bytes without changing
verdicts (six true, four false). All ten actual new graphs were
Rocq-checked and Lean kernel-replayed, with four independent
rejection-location and adjacent-point checks. These are retained
as `b70_og_*` entries in `ownership_mir_cases.json`, not replacements
for the upstream ordinary `og` oracles. Three negative oracles
still pass the separate source check; the actual graph rejects
them. This is not a proof of source-check rejection.

Of the 358 prior MIR cases, 352 outputs were identical and six
changed (one accepted, five rejected). The five negative
operations now borrow the sibling instead of the whole owner,
at the same PCs. The updated six cases were Rocq-checked and
Lean kernel-replayed, including all five rejection locations
and adjacent controls. All prior source-admission and interpreter
controls matched. All 67 template-built inputs and five
long-block/scoped-parameter graphs were unchanged.

Of 794 earlier full-source pin tuples, 786 actual exports were
byte-identical (including status and diagnostics); all named
census fates, source admission, runtime and prior pin controls
matched. All 323 earlier full named censuses were identical.
Eight graphs changed; five scoped graphs were freshly replayed
in Rocq and Lean. Three already-pending `ownership_rules_b4_u1`,
`_u2` and `_u3` graphs compile individually in Rocq but do not
receive Lean credit: extraction of u1 alone produced a 2.4 GB
JSON and the translation process was killed on the singleton
retry. A previous parallel attempt exhausted temporary storage.
The three remain pending; on upstream changes retry the
changed inputs when resources permit, rather than count their
Rocq theorem as a Lean proof.

New b69/b70 cases: twelve upstream pins, six correct graph
verdicts (three true, three false) and six pending expectations.
The six correct verdicts were Rocq-checked and independently
Lean kernel-replayed. Actual graph controls pin static argument
omission versus a static literal slot, and sibling versus
whole-owner holds. Negative source controls check the specific
moved-parent or live-loan conflict. All eight legal new
programs were run with the real interpreter: the three accepted
programs print true, true and 5; the five below print the
specified correct values despite incomplete graph lowering.
Illegal programs were not executed.

Following the new upstream policy, the new cases with legal
source but incomplete graph lowering are separate positive
expectations, not checks that demand the existing defect.
`ownership_pins.py` records actual outcomes and keeps the
following six graph expectations pending without pass credit.
The three actual false graphs for legal inputs were also
Rocq-checked and Lean kernel-replayed as **observations of
rejection, not proofs of the legal program's required result**.

| Pin | Required graph | Observed | Interpreter |
| --- | --- | --- | --- |
| calls_b70_f_sibling_moved_then_store | true | false, PC 19 fn 2 | 7 |
| calls_b70_f_nested_put_back_one_field | true | false, PC 18 fn 2 | 3 |
| calls_b70_f_compound_after_put_back | true | false, PC 20 fn 2 | 7 |
| text_b69_r_mixed_literal_and_view | true | status 3, scoped array | true |
| text_b69_r_static_array_to_graph_callee | true | status 3, scoped array | 2 |
| text_b69_r_view_of_mixed_array_kept | false | status 3, unsupported returned view; source E0601 | not run |

The last case is a negative source-admission check and safe
refusal, not a graph proof. No new issue is created by this
branch; these limitations belong to the existing Gate 3
[shared blockers](https://github.com/acoliver/andlang/issues/233)
and [test policy](https://github.com/acoliver/andlang/issues/247)
work. Run `verify-conversion.sh pins --prefix text_b69` and
`--prefix calls_b70`; the commands currently exit nonzero after
reporting the three pending expectations in each group. A fixed
case passes its correct graph expectation immediately. No
upstream tests or release gates have been modified. At that cutoff the six delta cases and three changed b4 graphs
were pending. The current evidence above supersedes the old
`LEGAL_PENDING`/`NEGATIVE_PENDING` lists with the upstream
Pin enum and source-identified ledger.

At cutoff 540 of 806 full-source pins are fully checked
(267 accepted graphs, 115 rejected graphs, 158 historical
refusals), including 529 unchanged prior checked rows and eleven
fresh checked graphs. There are 266 pending rows: 260 older
graph replays (including the three resource-blocked changed
b4 rows) and six newly pending graph expectations. Relative to
the old observed tuples the pending rows are 168 true, 95 false
and three refused; these are the upstream observations, not
the required outcomes of the six new controls. Current pending zero-based half-open ranges (all other rows checked):
[0,4), [5,20), [22,64), [65,69), [70,116), [119,122), [123,127),
[128,129), [131,139), [160,162), [165,174), [175,176), [178,183),
[184,186), [188,192), [198,207), [236,242), [244,245), [247,248),
[249,255), [263,272), [275,280), [477,484), [504,511), [512,518),
[598,600), [601,607), [671,674), [676,686), [688,694), [698,701),
[741,744), [746,749), [751,752), [766,769), [770,778), [779,782),
[783,785), [787,789), [790,793), [794,795).
All 161 status-3 rows have no graph and no proof credit (158
previously checked refusal observations, three newly pending).

Both Lean and solver verification wrappers exited successfully.
Lean kernel replay checked 7,733 declarations and 2,764 theorem
constants over Std, with only the existing transitive assumptions
(propext, Quot.sound, Classical.choice). All six negative
controls were rejected. The solver checks replayed actual
interpreter witnesses and all five debit witness checks in Lean.
Solver outcomes remain counterexample and consistency evidence,
not kernel proofs. The inventory and focused regression tests
passed: 470 sources, 92 audit files, 35 mapped assumption-audit
commands including aliases and 75 pending.

Upstream release gates and Rocq reference files remain
byte-identical to upstream. This is targeted delta verification,
not full proof parity or full release certification.
The universal `validated11_certified` and strengthened
symbolic-name, frame and graph-safety theorems remain unported.
No new axioms, proof holes or solver proof credit were introduced.

### Previous returned-slice delta (through eec3118)

Upstream synchronized through `eec3118458c87c2b53bb1294ca446cb07a59037b`
on 2026-12-20. The delta since `5e39ab8bbf38ff91a4a9d9d26750bf2ba59c1bd8`
is Gate 3 b67 (two files, 23 additions and three deletions):
the compiler reads elements of a returned slice through
the held grant for the slice. The existing full-program
refusal boundary for a view returned from a `mut` parameter
remains.

Neither the Rocq model nor the Lean validator changed. The
focused `views_b67` group in `lowering_pin_cases.json` pins
the actual ReturnView, BindView, loan access and EndChild
jobs for two element reads, a recursive call with an element,
and an element read before a separate mutation. Expected
interpreter outputs are 16, 9 and 7 respectively. The three
mutable-parameter return cases pin status 3, exact diagnostics,
the function's observed census fate and the transitive open
boundary: two live-view cases reject locally and the
last-use-before-mutation case is locally valid but open.
Census results are observations, not proofs of these refused
whole programs. Reproduce with
`verify-conversion.sh pins --prefix views_b67`.

The compiler was rebuilt from the seed. All 248 ordinary
actual `og` exports matched the upstream oracle bytes.
All 292 earlier actual `oc` outputs (248 oracle inputs
and 44 paired sources) were byte-identical in status,
graph and diagnostics. The pre-existing receiver-pair
no-graph error is unchanged. All 358 existing MIR inputs
(296 graphs and 62 refusals) were unchanged; 329 source
admission controls and 81 interpreter outputs matched.
All 67 template-built sources and five long-block/scoped
parameter graphs also matched. These comparisons preserve
applicable prior evidence and are not fresh proofs of
unchanged graphs.

All 788 prior full-source pin tuples had byte-identical actual
graphs, status and diagnostics; source admission, named census
fate, previously pinned graph jobs, diagnostic and interpreter
controls matched. The full census outputs of all 317 earlier
batch pins with a named function were also byte-identical.
The proof evidence for the 525 previously fully checked rows
therefore remains applicable.

All six new pins matched the expected checks; the three
accepting actual graphs were Rocq-checked and independently
Lean kernel-replayed. All three interpreter outputs matched.
The remaining three are whole-program status-3 refusals with
no graph and no proof credit. The caller-level census fates
are not substitutions for actual emitted proof inputs.

At cutoff 531 of 794 pins are fully checked (261 accepted
graphs, 112 rejected graphs, 158 refusals). The outstanding
263 graph replays (171 accepting, 92 rejecting) are unchanged
pending S0 work, not new obligations. No new delta cases
remain pending. Current pending zero-based half-open ranges (all other rows checked):
[0,4), [5,20), [22,64), [65,69), [70,116), [119,122), [123,127),
[128,129), [131,139), [160,162), [165,174), [175,176), [178,183),
[184,186), [188,192), [198,207), [236,242), [244,245), [247,248),
[249,255), [263,272), [275,280), [477,484), [500,504), [505,511),
[591,593), [594,600), [658,659), [660,662), [664,667), [669,679),
[681,687), [691,694), [734,737), [739,742), [744,745), [758,766),
[767,770), [771,773), [775,777), [778,781), [782,783).
All 158 status-3 rows have no graph and no proof credit.
On another upstream change compare by name and source digest,
and re-evaluate pending prior delta graphs if outputs change.

Both Lean and solver verification wrappers exited successfully.
Lean kernel replay checked 7,733 declarations and 2,764
theorem constants over Std, with only the existing transitive
assumptions (propext, Quot.sound, Classical.choice). All six
negative controls were rejected. The solver checks replayed
actual interpreter witnesses and all five debit witness checks
in Lean. Solver outcomes remain counterexample and consistency
evidence, not kernel proofs. The inventory and focused
regression tests passed: 470 sources, 92 audit files, 35 mapped
assumption-audit commands including aliases and 75 pending.

Upstream release gates and Rocq reference files remain
byte-identical to upstream. This is targeted delta verification,
not full proof parity or a full release certification.
The universal `validated11_certified` and strengthened
symbolic-name, frame and graph-safety theorems remain unported.
No new axioms, proof holes or solver proof credit were introduced.

### Previous instances and guarded text delta (through 5e39ab8)

Upstream synchronized through `5e39ab8bbf38ff91a4a9d9d26750bf2ba59c1bd8`
on 2026-12-20. The delta since `f7bede90b41d2782dcefb73897e3de2821b193dc`
contains two Gate 3 batches (six files, 184 additions and 43
deletions):
- b65 (`3413735`): generic definitions that hold no value of a
  type parameter are omitted from the emitted graph if an instance
  checks them. Uninstantiated definitions and those holding a
  parameter-typed value still cause whole-program refusal.
- b66 (`5e39ab8`): guarded text matches on a fixed name reread
  that text at later literal arms. Computed scrutinees and
  reassignable names remain outside the supported boundary.

Neither the Rocq model nor the Lean validator changed. The
compiler was rebuilt from the seed. All 248 ordinary actual
`og` exports matched the upstream oracle bytes. All 292 actual
`oc` outputs (248 oracle inputs and 44 paired sources) were
byte-identical including status and diagnostics to the previous
compiler. The known receiver-pair error is unchanged and gets
no graph or proof credit. The 358 existing MIR inputs (296
graphs, 62 refusals), 329 source-admission controls and 81
interpreter results matched; the 67 prior template-built sources
and five long-block/scoped-parameter graphs also matched.
These are comparisons of actual compiler output, not fresh
proofs of unchanged graphs.

The two focused groups in `lowering_pin_cases.json` can be run
with `verify-conversion.sh pins --prefix calls_b65` and
`--prefix text_b66`. For b65 the new census controls pin
template/instance roles, multiplicities and whether callers and
instances are open or closed, including the uninstantiated
boundary. Only actual `oc` graphs are proof inputs; the census
does not prove generic definitions. For b66 the graph controls
pin the actual repeated read/store jobs, including the absence
of a later read at the final wildcard, and the observed
rejection diagnostics. The four rejecting graphs are verified
as graph verdicts, not independent proofs of the diagnostic PCs.
The known upstream compiled-versus-interpreted semantic
difference for a guard changing matched text (#217) remains
outside this conversion evidence.

All 768 earlier full-source pin tuples had byte-identical
actual graph, status and diagnostics under both compilers; all
current source admission, census fate where specified, existing
graph markers, refusal diagnostics and interpreter controls
matched. The full census output of all 297 earlier batch pins
with a named function was also byte-identical. This preserves
the earlier proof evidence for 505 fully checked rows.

All 20 added pins matched source admission and census fate.
Nine actual graph verdicts (five accepting, four rejecting)
were Rocq-checked and independently Lean kernel-replayed.
All five newly expected interpreter results passed. Eleven
status-3 refusal rows matched exact diagnostics and had no
graph; they receive no proof credit.

At cutoff 525 of 788 pins are fully checked (258 accepted
graphs, 112 rejected graphs, 155 refusals). The remaining 263
graph replays (171 accepting, 92 rejecting) are unchanged
pending S0 work; their matching observed outputs get no proof
credit until replay. No new delta cases remain pending.
Current pending zero-based half-open ranges (all other rows checked):
[0,4), [5,20), [22,64), [65,69), [70,116), [119,122), [123,127),
[128,129), [131,139), [160,162), [165,174), [175,176), [178,183),
[184,186), [188,192), [198,207), [236,242), [244,245), [247,248),
[249,255), [263,272), [275,280), [477,484), [500,504), [505,511),
[591,593), [594,600), [658,659), [660,662), [664,667), [669,679),
[681,687), [691,694), [734,737), [739,742), [744,745), [758,766),
[767,770), [771,773), [775,777), [778,781), [782,783).
All 155 status-3 rows have no graph and no proof credit.
On another upstream change, compare by name and source digest
and re-evaluate pending prior delta graphs if outputs change.

Both Lean and solver verification wrappers exited successfully
with the rebuilt compiler. Lean kernel replay checked 7,733
declarations and 2,764 theorem constants over Std, with only
the existing transitive assumptions (propext, Quot.sound,
Classical.choice). All six negative controls were rejected.
The Z3 checks replayed actual interpreter witnesses and the five
debit witnesses against the Lean definitions; solver answers
remain counterexample/consistency evidence, not kernel proofs.
The inventory and focused regression tests passed: 470 sources,
92 audit files, 35 mapped assumption-audit commands including
aliases and 75 pending.

Upstream release and Rocq reference files remain byte-identical
to upstream. This is targeted delta verification, not a full
release or independent census certification. The universal
`validated11_certified` and strengthened symbolic-name, frame
and graph-safety theorems remain unported. No proof holes,
new axioms or solver proof credit were introduced.

### Previous copy/return and tuple lowering delta (through f7bede9)

Upstream synchronized through `f7bede90b41d2782dcefb73897e3de2821b193dc`
on 2026-12-19. The delta since `ad381b07bced3d3d61487bf6d699d734bb5942fd`
is four Gate 3 compiler batches (12 files, 419 additions and
35 deletions):
- b61 (`cdd005d`): read copy parts of owned value expressions,
  including try, block, if and match values.
- b62 (`6a5cb01`): writes that only reach a return do not block
  a later chained binding; writes that may reach a further test
  conservatively remain counted.
- b63 (`3a3d179`): stage plain copied arm bindings, end their loan,
  then enter the arm with the copies; view and guarded bindings
  retain the previous constraints.
- b64 (`f7bede9`): destructure settled tuple literal elements
  separately where scoped parts have one origin; mixed-origin
  and unsettled scoped tuples retain the previous refusal boundary.

This delta changes lowering and the upstream pinned tests, not
the formal Rocq model or Lean validator. The compiler was rebuilt
from the seed. All 248 ordinary actual `og` exports are byte
identical to the upstream oracles. We additionally compared
the actual `oc` status, graph and diagnostics of all 248 oracle
inputs and 44 paired ownership sources against the previous
compiler: all 292 were identical. The oracle results remain
229 agreements, one false rejection, 18 status-3 refusals and
no accepted negative oracle; 18 of 22 positive paired sources
are accepted and none of the negative paired sources is accepted.
The one pre-existing no-graph error on the negative receiver
pair is unchanged and receives no proof credit. These are
observed cases, not newly kernel-replayed proofs.

All 358 existing MIR inputs (296 graphs and 62 status-3 refusals)
were re-exported with both compilers: graph outputs, return
codes and diagnostics were identical. All 329 source admission
controls and 81 interpreter outputs matched. The 67 prior
template-built ownership-element sources were also re-exported;
all source checks and outputs matched exactly. The three long-block
and two scoped-parameter actual graphs and diagnostics match the
prior snapshot. Earlier kernel proofs remain applicable to their
unchanged inputs and validator; no fresh proof credit is claimed
for these byte-identical outputs.

The full-source pin collection now contains 768 rows, with 35
new or changed tuples (34 new and one prior status-3 refusal
now accepted, the single-parameter tuple of views). New
`lowering_pin_cases.json` controls are included in the pin runner
alongside all existing grant controls. They pin emitted copy,
grant-access, loan-ending and return-view graph jobs where relevant,
19 independently expected interpreter results and 11 precise
status-3 refusal diagnostics for the new support boundaries.
The refusal checks require no graph and receive no proof credit.
For focused replay use `verify-conversion.sh pins --prefix calls_b61`,
`--prefix patterns_b62`, `--prefix scoped_b63`, `--prefix scoped_b64`
and the exact `ownership_rules_b22_r_split_param_views` pin.

All 768 full-source pins matched current source admission,
actual graph verdict or status-3 refusal, and census fate where
specified. Among 733 unchanged tuples checked with both compilers,
729 had byte-identical graph or status outputs and four had
changed actual graphs. All 28 new or changed graph witnesses
(24 accepting, four rejecting) were freshly Rocq-checked and
independently Lean kernel-replayed, including the four changed
graphs of unchanged sources. All eleven new refusal cases had
exact diagnostics, status 3 and no graph; they get no proof credit.
All 19 newly pinned interpreter outputs passed.

466 previously fully checked rows (229 accepting, 104 rejecting,
133 no-graph refusals) had identical outputs, and prior graph
evidence applies, with source admission, census where specified
and earlier pin controls checked against the current compiler.

At cutoff 505 of 768 pins are fully checked (253 accepted graphs,
108 rejected graphs, 144 refusals). The remaining 263 graph replays
(171 accepting, 92 rejecting) are unchanged pending S0 work;
actual outputs, admission and census where specified matched,
but those graphs receive no proof credit until replay.
Current pending zero-based half-open ranges (all other rows checked):
[0,4), [5,20), [22,64), [65,69), [70,116), [119,122), [123,127),
[128,129), [131,139), [160,162), [165,174), [175,176), [178,183),
[184,186), [188,192), [198,207), [236,242), [244,245), [247,248),
[249,255), [263,272), [275,280), [477,484), [491,495), [496,502),
[582,584), [585,591), [649,650), [651,653), [655,658), [660,670),
[672,678), [682,685), [725,728), [730,733), [735,736), [738,746),
[747,750), [751,753), [755,757), [758,761), [762,763).
All 144 status-3 rows have no graph and no proof credit.
On another upstream change, compare by name and source digest,
and re-evaluate pending prior delta graphs if their outputs change.
No new delta cases remain pending at this cutoff.

The Lean and solver verification wrappers both exited successfully
with the rebuilt compiler. Lean kernel replay checked 7,733
declarations and 2,764 theorem constants against Std, with only
the existing transitive assumptions (propext, Quot.sound,
Classical.choice); all six negative controls were rejected.
The Z3 checks replayed real interpreter witnesses and the five
debit witnesses against the Lean definitions. Solver outcomes
remain counterexample and consistency evidence, not proofs.
The port inventory and its focused regression tests also passed.

The upstream compiler, Rocq source and release gate files remain
byte-identical to upstream. This is targeted verification, not
a full release or independent compiler census certification.
General `validated11_certified` and strengthened symbolic-name,
frame and graph-safety theorems remain unported. The inventory
remains 470 sources, 92 audit files, 35 mapped assumption-audit
commands including aliases, and 75 pending. No proof holes, new
axioms or solver proof credit were introduced.

### Previous named conditions and loops delta (through ad381b0)

Upstream synchronized through `ad381b07bced3d3d61487bf6d699d734bb5942fd`
on 2026-12-19. The delta since `8e8346f496195495607ad18fbb847088f6ece702`
contains Gate 3 S4 (`dad75ed`, list iteration of a mutable
parameter) and S3 (`ad381b0`, chained `is` tests of a mutable
parameter's place): 10 files, 74 added and 105 deleted lines.
Lists are named through the parameter grant instead of held for
the entire loop; the next head's read prevents mutation on a
back edge, while a terminating break/return can release the name.
Chained pattern tests select the place where the test executes
rather than holding it over the entire condition and branches.
This is a compiler-emission delta: neither the Rocq model nor
the Lean validator changed. No new universal theorem or solver
proof credit is claimed.

The compiler was rebuilt from the seed. All 248 ordinary `og`
exports matched the upstream oracle bytes. The prior 325 MIR
`oc` exports, including 263 graphs and 62 status-3 refusals,
were regenerated with both the previous and current compilers;
all outputs and diagnostics were identical. All 296 pinned source
admissions and 80 interpreter outputs matched. The prior graph
and rejection-location kernel evidence thus remains applicable,
without claiming a fresh replay of unchanged graphs. The
three long-block and two scoped-parameter graphs and diagnostics
were compared with the previous actual compiler and are identical
as well.

The full-source pin collection now has 734 rows. All 24 added
or changed tuples (20 additions and four changed expectations)
emit `WatchAt`, `TouchAt` and symbolic `Par` loan origins.
The changed expectations are three previous rejections and
one status-3 refusal that upstream now accepts. The new
`grant_pin_cases.json` controls require the actual emitted jobs,
and pin twelve new accepted interpreter results independently
of the graph verdict. The two new focused groups can be run with
`verify-conversion.sh pins --prefix loops_b59` and
`--prefix patterns_b60`; the four changed existing pins are
in `ownership_rules_b8`. All earlier marker and interpreter
controls were checked on the current compiler.

The template-built cases in the affected `ownership_elements.rs`
families were also regenerated from their upstream bodies
and preludes (67 sources covering shared/indexed mutable-list
iteration, mutable-root and copied-root patterns, and RHS
pattern origins). All current source and graph expectations
matched; 31 graph exports changed. This includes `mc_outer`,
whose upstream verdict changed from rejected to accepted on a
terminating path. Separately, the two included `og_for_mut_param`
oracle source files produce changed `oc` graphs, even though
their ordinary `og` outputs are unchanged. All 33 affected
witnesses (17 accepted, 16 rejected) now have persistent
`s34_*` cases in the MIR manifest, with checked fixture SHA-256,
actual `WatchAt` graph controls and fresh dual-prover replay.
All 16 rejection locations were independently computed from
the failed Rocq rows; pinned operations and adjacent-PC controls
passed in Lean. The accepted included source also passed its
pinned interpreter output. The original 325 MIR cases remain
intact (358 manifest cases total). The 36 unaffected template
outputs were observed, not credited as new proofs. Other unconverted
template and census-only fixtures are not claimed covered.

Every current full-source pin matched its upstream source
admission, actual graph verdict or status-3 refusal, and census
fate where specified. The 710 unchanged tuples were re-exported
with both compiler snapshots: 679 byte-identical graph/status
outputs and 31 changed graph outputs. All 55 new or changed
graph witnesses (40 accepted, 15 rejected) were freshly
Rocq-checked, evaluated and independently kernel-replayed in
Lean. This includes the 31 changed outputs from unchanged source.
414 prior fully checked rows (191 accepting graphs, 89 rejecting
graphs, 134 refusals) had byte-identical outputs and matching
checks; their earlier exact evidence applies. The new 24-case
grant-control selection and the 31 affected existing cases
passed completely.

At the evidence cutoff, 469/734 full-source pins were fully
checked (231 accepting graphs, 104 rejecting graphs, 134
refusals). All remaining 265 graph replays (173 accepting,
92 rejecting) are unchanged outputs previously pending from
the earlier S0 delta; current source admission, census and
graph verdict checks matched, but those graphs receive no
proof credit until kernel replay. Current pending zero-based half-open ranges (all other rows checked):
[0,4), [5,20), [22,64), [65,69), [70,116), [119,122), [123,127),
[128,129), [131,139), [160,162), [165,174), [175,176), [178,183),
[184,186), [188,192), [195,196), [198,207), [236,242), [244,245),
[247,248), [249,255), [263,272), [275,280), [477,484), [485,489),
[490,496), [576,578), [579,585), [635,636), [637,639), [641,644),
[646,656), [658,664), [668,671), [691,694), [696,699), [701,702),
[703,712), [713,716), [717,719), [721,723), [724,727), [728,729).
All 134 status-3 rows have no graph and no proof credit. On
another upstream change, compare by name and source digest,
and re-evaluate the prior unresolved delta if its outputs
change. The initial universal proof migration is not covered
by this pin evidence.

Fresh `verify-conversion.sh lean` and `solver` passed with
the rebuilt compiler. The independent Lean 4.10.0 kernel
replay over Std checked 7,733 declarations and 2,764 theorem
constants, with only propext, Quot.sound and Classical.choice
in the transitive assumptions; all six negative controls
failed as intended. Z3 4.14.0 witnesses were replayed in the real
interpreter, and debit witnesses were rechecked in Lean.
The proof inventory tests also passed.

The upstream compiler files, Rocq sources and release gates
are byte-identical to upstream. These are targeted verification
checks, not a full release run. General `validated11_certified`
and the strengthened symbolic-name, frame and graph safety
theorems remain unported. The audit inventory remains 470 sources,
92 audit files, 35 mapped commands including aliases and 75
pending. No holes, new axioms or solver proof credit were introduced.

### Previous compiler grant-emission delta (through 8e8346f)

Upstream synchronized through `8e8346f496195495607ad18fbb847088f6ece702`
on 2026-12-19. The delta since `a06a95beb3422ecc06063eb7f62ec5ff3218dc08`
is the two Gate 3 S1/S2 compiler commits, 15 files (295 insertions,
212 deletions). S1 names references to parts of mutable parameters;
S2 names mutable-parameter match scrutinees rather than holding
their entire region. The compiler now emits `WatchAt`, `TouchAt`,
and symbolic `Par` loan origins in real graph witnesses. The formal
Rocq sources and Lean validator are unchanged since S0; no new
universal proof or solver proof credit is claimed. The compiler,
new upstream census deletion check, pinned suites, and release
gates are unmodified by the conversion.

The compiler was rebuilt from the seed. All 248 ordinary actual
graph exports were byte-for-byte identical to their upstream
oracles; their prior kernel replays remain applicable to the
unchanged graph and validator. All 325 MIR inputs were re-exported
using both the previous and current compilers, with 296 source
checks and 80 interpreter results matching the pinned expectations.
244 graph exports and their diagnostics were identical, and all
62 no-graph status-3 refusals were unchanged. The other 19 graphs
(8 accepting, 11 rejecting) were independently checked in Rocq
and evaluated and kernel-replayed in Lean. The 12 shifted rejection
locations were independently derived by computing failed rows
in Rocq; the manifest changes preserve the rejected operations
and both rejection sites of the two-site control. All adjacent-PC
controls passed. The two scoped-parameter graph verdicts were
freshly replayed.

Fresh `verify-conversion.sh lean` and `solver` passed with the
rebuilt compiler (Lean 4.10.0, Z3 4.14.0). Lean independently
replayed 7,733 declarations and 2,764 theorem constants over
Std; only propext, Quot.sound and Classical.choice appear in
the transitive assumptions, and all six negative controls failed
as intended. Solver witnesses were replayed in the real interpreter
(and debit witnesses rechecked in Lean); no solver result is
counted as a proof. The upstream census removed-function
classifier was exercised on five truly removed functions, two
retained functions and an unrecognized key, without changing it.

The full-source pin collection now contains 714 rows. All 39
added or changed pins (34 additions and five changed/renamed
expectations) are the upstream S1/S2 cases. The conversion adds
focused checks that 38 of them really emit both name-access jobs
and `GraphNames.SLoan (GraphForward.Par ...)`, with 12 accepting
execution controls pinned to their expected interpreter outputs.
The remaining owned-scrutinee rejection is a separate local
owner case, not a parameter-grant witness. `ownership_pins.py`
also accepts repeated exact `--case` selections for stable retry
accounting. The controls are included by default in
`verify-conversion.sh pins`. For focused replay, select
`--prefix params_b57`, `--prefix patterns_b58`,
`--prefix patterns_b49`, or an exact named pin.

Every current full-source pin matched its upstream source admission,
census fate (where specified), and actual exported verdict or status-3
refusal. For unchanged pin tuples, the old and new compiler outputs
were compared directly: 655 identical and 20 changed. All 59 new or
changed graph witnesses (28 accepted, 31 rejected) were freshly
Rocq-checked and kernel-replayed in Lean, including 20 graphs of
unchanged source whose emitter output changed. The new 39-case
grant-control selection passed in full. Of the previously verified
pins, 285 were byte-identical (168 accepting, 59 rejecting, 58
refused); their exact earlier evidence applies without pretending
to rerun their proofs. Another 77 previous pending no-graph pins
were checked against the live compiler (status 3, empty graph output,
source check and census); they receive no proof credit.

At the evidence cutoff, 421/714 pins were fully checked (196
accepting graphs, 90 rejecting graphs, 135 refusals). The remaining
293 are graph replays from the previous S0 upstream delta, not new
S1/S2 cases: the actual compiler outputs and expected checks all
match, but the graph proofs are not counted until kernel replay.
Current pending zero-based half-open ranges (all other rows checked):
[0,4), [5,20), [22,64), [65,69), [70,116), [119,122), [123,127),
[128,130), [131,139), [160,162), [165,174), [175,176), [178,183),
[184,186), [188,192), [195,196), [198,207), [208,224), [225,228),
[229,232), [233,242), [244,245), [247,248), [249,255), [263,272),
[275,280), [477,484), [485,489), [490,496), [562,564), [567,569),
[570,576), [615,616), [617,619), [621,624), [626,636), [638,644),
[648,651), [671,674), [676,679), [681,682), [683,692), [693,696),
[697,699), [701,703), [704,707), [708,709).
All 135 status-3 rows have no graph and no proof credit. On another
upstream change, compare by pin name and source digest, not by
index alone, and retry unresolved prior delta proofs if resources
permit. Template-built pins and census-only rows remain outside
this full-source collection.

All three long-block actual compiler graphs and diagnostics were
byte-identical to the S0 outputs. The earlier released-case kernel
proof therefore still applies. The previous resource-limited
later-rejection case was retried independently and passed full
Lean kernel replay including the rejected PC and adjacent control.
The deferred rejection was also freshly kernel-replayed with
its exact rejection location and adjacent control.

The upstream release gates remain intact. This is a focused
conversion verification, not a claimed full release run. The
general `validated11_certified` proof, including the strengthened
symbolic-name relation and frame/safety proofs, remains unported;
concrete graph evaluation and kernel reduction are not the
general certification theorem. The inventory remains 470
sources, 92 audit files, 35 mapped assumption-audit commands
(including aliases) and 75 pending. No proof holes or new axioms
were introduced.

### Previous names-through-grants delta (through a06a95b)

Upstream synchronized through `a06a95beb3422ecc06063eb7f62ec5ff3218dc08`
on 2026-12-19. This is the separate Gate 3 S0 delta since
`3a6f0edfa8626e3a222d4eeee91a457dcbf962cb`: one commit, 262 files,
1,565 insertions and 1,297 deletions. The compiler exporter, symbolic
name model, operational graph interpreter and upstream Rocq release
gates are preserved without changes by the conversion.

### Names through grants (WatchAt / TouchAt)

The extracted validator and graph machine now use symbolic name
origins (`Loc` or `Par`) rather than local-place-only origins.
`WatchAt` checks authorization, lock compatibility and readiness;
`TouchAt` checks readiness of the selected place and refuses a
missing or scalar name. This changes the existing validate11 model,
not its version number. The compiler exporter emits `GraphNames.SLoan`
and `SScalar` in its row witnesses. S0 is formal-only for the two
new jobs: this upstream compiler does not yet emit WatchAt/TouchAt.
The actual compiler was rebuilt
from the seed and all 248 ordinary compiler graph exports match the
new upstream oracles byte-for-byte.

Seven new GraphWatch example equalities were mechanically extracted
and elaborated in Lean: the symbolic parameter-part name, the three
validator outcomes, the accepted machine result and the two Wrong
outcomes. The prior 358 equations are retained (365 total).
`Pilot/Row.lean` proves exact symbolic-origin equality using the
existing source equality theorem; the row-membership proof still
holds. `Pilot/Watch.lean` proves the symbolic lookup, forget,
fresh insertion, binding and membership lemmas on the actual
extracted name table. It proves lock validity under changes,
validity of a recorded shared loan, invariance under source-path
extension, and the valid-lock component of symbolic binding.
Four additional executable-table invariants establish binding's
exact source and that TouchAt immediately after Last, on a missing name, or
on a scalar cannot continue. These are not the full machine-to-row
relation. The prior universal validate11 conservativity proof is
rechecked against the new model; it is not a separate proof of
cross-version acceptance for every possible old graph.

Fresh proof and execution evidence: Rocq development compilation and
assumption audits completed. The extracted snapshots reproduce
exactly; the pinned Lean/Z3 toolchain and real compiler passed
`verify-conversion.sh lean` and `verify-conversion.sh solver`.
Independent Lean kernel replay over Std checked 7,733 declarations
and 2,764 theorem constants, with only propext, Quot.sound and
Classical.choice. All six negative controls rejected, including
the new deliberately incorrect late-write and stale-name acceptance
claims. Z3 witnesses were replayed in the real interpreter (and
debit witnesses in Lean); no solver proof credit.

All 248 ordinary graph verdicts (113 accepted, 135 rejected) and
two join controls were evaluated and independently kernel-replayed
against the changed model. The 39 pinned rejection locations
across 38 graphs and adjacent-PC controls also matched.

The full unchanged 325-case MIR manifest was regenerated and
was replayed successfully against the new symbolic name model.
That covers 263 graph verdicts (124 accepted and 139 rejected),
140 exact rejection locations with adjacent-point controls, 62
status-3 refusals (no graphs/proof credit), 296 source admission
checks and all 80 pinned interpreter outputs. No expectation was
relaxed. Both scoped-parameter graph verdicts replayed.

The long-block released graph replayed on retry; the initial attempt
ended without a verdict under resource pressure. The later long-block
rejection replay had not finished at the evidence cutoff, so it
receives no current-snapshot credit. Retry it on the next
synchronization.

The full-source pin collection is unchanged (680 rows). Because
the validator changed, all pin verdicts must be replayed against
this snapshot rather than treating earlier proof artifacts as
current. At the evidence cutoff, 297 rows were fully checked:
172 accepting graphs, 67 rejecting graphs and 58 no-graph refusals.
This includes 286 of the 393 outstanding rows recorded on the
previous snapshot and 11 of the 51 scoped pins. Verified
zero-based half-open ranges for this exact source collection:
[116,119), [140,160), [280,477), [496,544), [568,581), [621,637).
The remaining 383 rows are pending: [0,116), [119,140),
[160,280), [477,496), [544,568), [581,621), [637,680).
Some extraction runs, including the std.process-related pin at
119, were killed by resource limits even after splitting; others
were still in progress or not selected. No unverified case is
counted as a proof or treated as a semantic discrepancy.

The pin runner now continues after an individually resource-limited
pin, exits nonzero if any remain, and emits verified or pending
names with source SHA-256 digests for stable retry accounting.
It still aborts on semantic disagreements. The new evidence
format was exercised on the scoped pins. On the next upstream
change, prioritize the remaining ranges and match by source/name
rather than assuming indices stay fixed. Template-built pins
and census-only rows are outside the full-source collection.

The upstream release-gate sources remain byte-identical. The
checks here are development and focused verification, not a full
release run or independent Rocq certification.

The new `GraphWatchAssumptions.audited` tuple also includes
`GraphWatch.Controls.certified_good`. It remains unmapped, since
it depends on the still-unported general `validated11_certified`
theorem. In particular, the strengthened nrel/guarding, operational
frame and graph-safety proofs in GraphNames, GraphPrivate and
their dependent modules are not claimed migrated. The inventory
reports 470 sources, 92 audit files, 35 mapped Print Assumptions
commands including aliases, and 75 pending. No solver result
counts toward this inventory or toward a theorem.

### Previous scoped-handoff delta (through 3a6f0ed)

Upstream synchronized through `3a6f0edfa8626e3a222d4eeee91a457dcbf962cb`
on 2026-12-19. This is the 117-commit upstream delta since
`f499262d` (390 files, 18,748 added and 1,554 deleted lines). The
upstream ownership builder, its Gate 3 census and pinned suites,
scoped return semantics, package/runtime changes, and release gates
are preserved. No compiler or Rocq source was altered by the
conversion.

**Validator and executable obligations.** The exporter now emits
`GraphHandoff.validate11` rather than `GraphApply.validate10`. The
actual JSON extraction is translated into total Lean, retaining the
old validator as the input to the new universal conservativity
theorem. `Pilot/Handoff.lean` proves `validate11_conservative` for
arbitrary program, interfaces, evidence and main rows, with the
per-function and per-row implications. This maps the independently
audited conservativity command, not the certification command.

`GraphScoped.v` / `GraphHandoff.v` supply 29 additional closed
equations; all 329 previous equations are retained. For the
upstream normalized `child_of`, the extraction reconstructs the
exact pre-normalization body from source and Rocq checks definitional
equality to the original before the extracted body is used. No
unverified replacement of a validator term is made. `Pilot/HandoffRuns.lean`
also proves two universal successful executions and thirteen
universal wrong executions on the actual extracted graph machine.
The proof does not establish the source lowering premises.

Lean build and independent kernel replay over Std checked 7,591
declarations and 2,681 theorem constants (358 closed equations).
Assumptions were only propext, Quot.sound and Classical.choice.
Fresh extraction matches both generated snapshots. No holes, new
axioms or solver proof credit. The Rocq development build and
assumption audits ran from the merged source. The compiler was
rebuilt from the C seed, and the 248 actual ordinary graph exports
match the checked-in graphs byte-for-byte. Every ordinary graph
verdict and the existing rejection-location and join controls were
replayed in the Lean kernel against the new validator.

**MIR and expanded Gate 3 pins.** The 325-case MIR
manifest (322 current upstream cases plus three retained controls)
contains all 35 new source strings, with four upstream-renamed
receiver-write cases moved from negative to positive. All 325
were regenerated using the self-hosted compiler: 263 graphs
(124 accepting and 139 rejecting) and 62 status-3 refusals with
no graph. All 263 graph verdicts and 140 exact rejection locations
(including a two-site rejection) passed Rocq evaluation, Lean
execution and independent Lean kernel replay; adjacent-point
controls also passed. All 80 pinned interpreter outputs and 296
source admission controls matched. Refusals receive no proof credit.

The new `pins` mode reads the upstream full-source ownership pins
directly, checking source admission, census fate where provided,
and Rocq and independently replayed Lean verdicts. Of 680 such
pins (372 true, 173 false and 135 refused), 287 were verified
at the evidence cutoff: 147 accepting graphs, 80 rejecting graphs
and 60 status-3 refusals. Zero-based half-open verified ranges in
the ordered collection for this upstream snapshot are [0,116),
[160,280) and [570,621). The latter includes all 51 scoped pins.
The remaining ranges [116,160), [280,570) and [621,680) are
pending (393 rows), not certification failures: some larger
extraction runs were killed under memory pressure and the remainder
has not been fully replayed. The runner now retries resource-limited
batches in smaller groups. Retry outstanding pins on the next
upstream synchronization, matching by source/name rather than
assuming indices stay fixed. Template-generated pins and census-only
rows outside this full-source collection are not covered by this
new runner.

**Solver and release gates.** The Z3 4.14.0
experiments passed with actual interpreter replay for compiler
witnesses, and the debit witnesses were rechecked in Lean.
No solver result counts as a theorem. The four Lean negative
controls (unsupported extraction, observation-inventory drift,
wrong equation and local axiom) all rejected. Both long-block
verdicts replayed. All upstream release-gate source files are
unchanged. This is a development and focused verification run,
not a full release or independent Rocq certification run.

Main advanced again to `a06a95beb3422ecc06063eb7f62ec5ff3218dc08`
during these checks, introducing the separate WatchAt/TouchAt
Gate 3 S0 delta. That later revision is not part of the tested
merge; synchronize and verify it on the next check.

**Open upstream obligations:** the universal
`GraphHandoff.validated11_certified` theorem and the general
`GraphScoped`/ `GraphHandoff` semantic-frame and graph-safety proofs
still require the preexisting abstract graph-certification port.
The concrete controls above are not substitutes for those results.
The two combined assumption-audit tuples are deliberately left
pending (including any remaining non-equality or existential controls).
The earlier three unconverted CleanupRuns certificate claims remain
pending. The inventory reports 468 sources, 91 audit files, 35 mapped
Print Assumptions commands including aliases, and 74 pending. These
counts are not a parity percentage.

### Previous cleanup delta (through f499262)


Upstream synchronized through `f499262dbcbba04432422fff265f9bc84faf427c`
on 2026-12-15. The delta since `21455ca` adds
`CleanupRuns.v`, its assumption audit and project entries, and a
roadmap documentation link. No compiler, existing oracles, MIR fixtures,
validator definitions, solver obligations or upstream release gates changed.

**Cleanup runs:** Rocq compiled both new modules; the combined audit
is closed under the global context. The Lean transfer now extracts the
actual graph-machine operands from the upstream definitions, including
the comparison entry, graph code, literal, and parameterized run and
validation expressions. All prior equations were retained; three new
closed graph-run equations are in `Pilot/Equations.lean`. The reviewed
snapshot was regenerated mechanically and the fresh extraction matched it.

Five of the eight newly audited claims have executable Lean counterparts:
`read_first`, `write_first`, `Loop.printed` (including its existential
entry and literal check), `Loop.entered` for every nonzero extracted
signed integer, and `Loop.rejected` for every extracted signed integer.
The latter two are universal kernel-checked proofs, not sampled solver
queries. The original closed loop run and the rejected-evidence result
are distinct claims. These checks execute the abstract graph machine;
they do not model source strings or prove source lowering correctness.

`lake build`, fresh snapshot comparison, input hash checks, inventory
tests, and full Lean kernel replay passed. Replay checked 7,307
declarations and 2,614 theorem constants (including generated lemmas);
the equation tally rose from 326 to 329. Its transitive assumptions
are the standard Lean assumptions only: propext, Quot.sound and
Classical.choice. No new axioms, holes or solver proof credit.

**Unconverted upstream delta:** `wrong_excludes_certificate`,
`write_first_uncertified`, and `Loop.entered_uncertified` depend on
the general `CallGraph.graph_safety` / `CallGraph.certified` relationship,
which is not yet ported. Retry these three when the existing general
graph-safety conversion is available. The new combined
`CleanupRunsAssumptions.v` command remains pending in the inventory,
rather than claiming credit for a partial tuple. The inventory is now
464 sources, 89 audit files, 34 mapped Print Assumptions commands
including aliases, and 71 pending.

The earlier results remain unchanged: 231 concrete MIR graph verdicts,
63 unsupported exports, and 60 pinned interpreter controls. No new
compiler-generated cases or solver witnesses were introduced; the
previous compiler/interpreter/Z3 evidence was retained, not rerun.
The preexisting migration backlog and release gates remain untouched.

### Previous MIR delta (through 21455ca)

Upstream synchronized through `21455ca1ba6600b7c4e09dcf975802a9d4dde4f4`
on 2026-12-15. Since `135bf9e`, the shadow MIR handles chained binding
conditions and match guards. Conditions with binding tests branch
through their conjuncts, committing bindings on successful tests; match
guards run inside the arm's region and may continue to the next arm.
The conservative graph also preserves the source checker's independent
scrutinee-state path into subsequent arms. No upstream Rocq proof sources,
validator definitions, release gates or assumption-audit commands changed.
The upstream documentation link correction is preserved.

The manifest mirrors 17 new upstream programs (including the replacement
unsupported or-pattern fixture). Fifteen emit graphs, six accepting
and nine rejecting. The retained former `guard` refusal now also emits
an accepting graph. Rocq and Lean checked all 16 additional concrete
verdicts (seven accepted, nine refused), nine rejection locations and
adjacent-PC negative controls. Lean independently replayed the graphs
in its kernel using the unchanged extracted validator. All new
upstream source-check assertions matched. The additional failing-guard
ownership case associated with #217 is rejected by the MIR although the
source checker admits it; this observation is not pinned as a required
source-checker behavior. No negative program was executed.

Two new unsupported exports (a binding test in a match guard and an
or-pattern) return status 3 without graphs and receive no proof credit.

All seven new or newly enabled accepting programs ran in the actual
interpreter with the expected outputs; all 53 previous pinned interpreter
controls also matched. The rebuilt compiler reproduced all 248 ordinary
checked-in graphs, five separately generated ordinary graphs and all
215 previously emitted MIR graphs byte for byte. Other previous
unsupported diagnostics were unchanged. There are now 294 manifest
programs (291 upstream and three retained), 231 kernel-replayed
MIR verdicts (104 accepted, 127 refused), and 63 unsupported exports.

The audit inventory remains 462 sources, 88 audit files, 34 mapped
Print Assumptions commands including aliases, 70 pending. The inventory
tests and existing Z3 4.14.0 regression runner passed, including real
interpreter witness replays. No new solver obligations, new axioms or
solver proof credit.

The checks establish concrete shadow graph verdicts, not general
binding-condition lowering correctness, full match coverage or full
GraphApply certification. The existing conversion backlog is unchanged.

### Previous MIR delta (through 135bf9e)

Upstream synchronized through `135bf9e9cd22848bb2405cb51a91a5d4fa9cd9f5`
on 2026-12-15. Since `fda333c`, the shadow MIR handles immediate reads
and loans of parts of returned views, assignments to a part of an owned
local, and reassigned `str` views. A part assignment evaluates its value
first and briefly lends the entire parent, conservatively requiring it
to be whole. Dynamic view aliases use shadow watches for the union
of their possible origins, not the source checker's straight-line
narrowing to a nearest assignment. No Rocq proof sources, validator
definitions, release gates or assumption-audit commands changed.

The manifest mirrors 41 new upstream test programs. Thirty-one emit
graphs (eight accepting, 23 rejecting); the former unsupported
`moved_parent` now emits a rejecting graph, as required by upstream.
Rocq and Lean checked all 32 additional graph verdicts, including
24 rejection locations and their adjacent-point controls. Lean
independently replayed them in its kernel using the unchanged extracted
validator. All upstream source-check assertions matched. Three valid
dynamic-view programs intentionally receive stricter MIR rejection
than the source checker. The source checker also accepts
`vr_lend_later_bad` (#217), whose MIR graph rejects the later write
while the earlier loan is held; this admission was observed separately,
not pinned as a requirement that the discrepancy persist. None of
these negative graphs was executed in the interpreter.

The ten new unsupported exports return status 3 without graphs:
nested parts or `is` tests on returned views, escaping dynamic views,
dynamic views of parameters or bindings, and dynamic views from blocks
without values. These receive no proof credit.

All eight new accepting programs and all 45 previous pinned interpreter
controls ran with their expected output. The rebuilt compiler reproduced
248 ordinary checked-in graphs, five separately generated ordinary
graphs, and all 183 previously emitted MIR graphs byte for byte. All
other previous unsupported diagnostics were unchanged. There are now
277 manifest programs (275 upstream and two retained), 215
kernel-replayed MIR verdicts (97 accepted, 118 refused), and 62
unsupported exports.

The audit inventory is unchanged (462 sources, 88 audit files, 34
mapped Print Assumptions commands including aliases, 70 pending).
Inventory tests and the existing Z3 4.14.0 regression runner passed,
including real interpreter replay of solver witnesses. No new solver
obligations, new axioms or solver proof credit.

The evidence is for concrete generated graph verdicts. It does not
prove general lowering correctness, exact flow-sensitive origin tracking,
general returned-view projections, or the full GraphApply certificate.
The existing conversion backlog is unchanged.

### Previous MIR delta (through fda333c)

Upstream synchronized through `fda333c2fc5067b4e0b73f333e48d2ef8aaa7740`
on 2026-12-15. Since `3754c73`, the shadow MIR covers nonescaping
closures and deferred blocks. Closure captures become shared watches or
exclusive writers with last-call liveness; calls are lowered inline,
evaluating arguments before releasing writers around the body and restoring
them afterward. Deferred blocks are lowered in reverse registration order
on supported block exits, after computing block or return values. No
upstream Rocq proof sources, validator definitions, release gates or
assumption-audit commands changed.

The manifest mirrors 54 added upstream test programs (including the
replacement guarded-match refusal), retaining the former unsupported
`defer` as a positive regression alongside `foreach`. Twenty-six new
programs emit graphs; the retained defer now also emits an accepting
graph. All 27 verdicts (15 accepted, 12 refused) and all 12 rejection
locations with adjacent-point negative controls were checked in Rocq
and independently replayed in the Lean kernel with the unchanged
extracted validator. The new upstream source-checker assertions all
matched. The 28 new unsupported exports return status 3 without a
graph; they receive no proof credit.

Unsupported closure cases include moves of captures or parameters,
uncalled bodies and effectful arguments following lent arguments.
Unsupported defer cases include loop jumps across defers, unreachable
block ends, nonfinishing closures or deferred blocks, and certain
nonfinishing expressions or views. Guarded matches remain unsupported.
These are conservative export limitations, not new Lean proofs.

All 15 new or newly enabled accepting programs ran in the actual
interpreter with the pinned expected output; all 30 previous interpreter
controls also matched. The rebuilt compiler reproduced the 248 ordinary
checked-in graphs, five separately generated ordinary graphs and all
156 previous emitted MIR graphs byte for byte. Other prior unsupported
diagnostics were unchanged. There are now 236 manifest programs
(234 upstream and two retained), 183 kernel-replayed graph verdicts
(89 accepted, 94 refused), and 53 unsupported exports.

The audit inventory remains 462 sources, 88 audit files, 34 mapped
Print Assumptions commands including aliases and 70 pending. The
inventory tests and existing Z3 4.14.0 regression runner passed,
including actual interpreter witness replays. No new solver obligations,
axioms or solver proof credit.

This delta covers concrete shadow-mode verdicts only. It does not
establish closure lowering correctness, general cleanup or full
GraphApply certification. The preexisting conversion backlog is unchanged.

### Previous MIR delta (through 3754c73)

Upstream synchronized through `3754c73facc6c47e849f22506ef856047fa3f337`
on 2026-12-15. Since `580933b`, the shadow MIR supports `ref` locals
and ref-returning functions, and indexed places. A `ref` local reaches
parts of a returned loan through its held grant until the last
mention. Pending shared loans need not open a hold across pure
copy-argument evaluation. Index expressions are evaluated at the
source's evaluation point, including any effects; the graph
conservatively represents an indexed element as the whole list, not
as a disjoint per-element loan. No upstream Rocq proof sources,
validator definitions, release gates or assumption-audit commands changed.

There are 33 additional upstream test programs, all matching their
source-checker expectations. Thirty emit graphs (13 accepted and
17 rejected). Three return status 3 without a graph: a reference
to a temporary, a reference returned of a local, and unsupported
control flow during argument evaluation with a held loan.
They receive no proof credit.

The rebuilt compiler reproduced the 248 ordinary checked-in graphs,
five separately generated ordinary graphs, and 122 of the 126 previous
MIR graphs byte for byte. Four previously accepting MIR graphs changed:
`trail_good`, `argument_good`, `array_seq`, and `two_holds`.
Their new lowering avoids some unnecessary materialized shared holds
across copy-only computations. Their verdicts remain accepting, and
all earlier unsupported diagnostics were unchanged.

Rocq and Lean checked all 30 new and four changed graph verdicts,
all 17 new rejection locations and their adjacent-point controls.
Lean independently replayed them in its kernel using the unchanged
extracted validator.
All 13 new accepting programs ran through the actual interpreter with
the expected output, including returned-reference reads, last use,
nested indices, evaluation of index expressions, and updates. All
17 previously pinned interpreter controls also matched.

The case manifest now holds 182 test programs, including the retained
former `foreach` fixture, with 156 concrete graph verdicts (74 accepted,
82 refused) and 26 unsupported exports. The audit inventory is
unchanged: 462 sources, 88 audit files, 34 mapped audit commands
including aliases and 70 pending.
The existing Z3 4.14.0 regression runner passed, including the real
interpreter witness replays. No new solver obligations or proof credit.

This is concrete shadow-mode evidence. It does not prove lowering
correctness, all reference lifetime behavior, general index reasoning,
or full GraphApply certification. Loan-carrying scoped aggregates and
cleanup are not covered by this delta. The existing conversion backlog
is unchanged.

### Previous MIR delta (through 580933b)

Upstream synchronized through `580933ba9a8d7e59c088961f7dc6e1ec04759b2a`
on 2026-12-15. Since `9c6a048`, the shadow MIR gained pattern
and aggregate construction, returned `str` views, list iteration and
integer compound assignments. Returned views use the existing
`ReturnView` and caller `BindView` graph operations, with a hold ending
after the last mentioning statement. List iteration watches the source
on paths that loop again; leaving the loop can release the watch.
Compound assignment evaluates the right side before reading the place
and storing. No upstream Rocq proof sources, validator definitions,
release gates or assumption-audit commands changed.

The case manifest mirrors all 148 current upstream test programs and
retains the previously unsupported `foreach` program as a new accepting
regression (149 cases total). Of 65 added upstream cases, 55 emit
graphs and 10 refuse with status 3 without graphs. The former `foreach`
refusal now emits an accepting graph. The delta therefore adds 56
emitted cases: 27 accepting and 29 rejecting. Rocq and Lean checked
all 56 verdicts, all 29 rejection locations and their adjacent-point
negative controls. Lean independently replayed the new graphs in its
kernel using the unchanged extracted validator.

The new refusal cases are invalid borrowed pattern bindings, escaping
pattern views, returned views of statement temporaries, and the
still-unimplemented `defer`. They receive no proof credit.
All 57 new or newly enabled source-checker assertions matched the
expectations. Eight additional returned-view negative examples were
accepted by the current source checker but refused by the shadow
validator; their source-check outcomes were observed separately, not
made a requirement that bugs persist. These negative programs were
not executed. Ten accepting controls also ran with expected interpreter
output, including pattern ownership, returned views, list loops and
compound assignments. All seven previous interpreter controls also matched.

The rebuilt compiler reproduced the 248 ordinary checked-in graphs,
five separately generated ordinary graphs, and all 70 previously
emitted MIR graphs byte for byte. The other 13 prior unsupported
exports retain their diagnostics. The MIR suite now has 126 concrete
verdicts (61 accepted, 65 refused) and 23 unsupported exports.
The audit inventory remains 462 sources, 88 audit files and 34 mapped
print-assumption commands including aliases, with 70 pending.
The existing Z3 4.14.0 runner also passed, including the real
interpreter witness replays. No new solver obligations or proof credit.

The observed agreements test the shadow lowering, not the general
correctness of MIR construction, view lifetime placement, graph
certification, or source semantics. Loan-carrying aggregate returns,
non-`str` returned references and cleanup remain open. The existing
conversion backlog was not ported.

### Previous MIR delta (through 9c6a048)

Upstream synchronized through `9c6a048042631c1c4248c1a5a1685e095df66466`
on 2026-12-15. Since `a2a5114`, the shadow ownership MIR implements
`str` views as names with watch, alias, touch and end operations;
control-flow liveness places their ends. The emitter also handles
two-phase mutable method receiver reservations with existing graph
holds and release operations. No upstream Rocq proof sources, validator
definitions, release gates or assumption-audit commands changed.

The rebuilt compiler reproduced all 248 checked-in `og` graphs, the
five separately generated ordinary graphs, and all 33 previous
`oc` graphs byte for byte. Their checked results remain applicable.
All ten previous unsupported `oc` diagnostics were unchanged.

The case manifest now covers all 84 upstream MIR test programs, including
41 new cases. Of these 41, 37 emit graphs: 15 accepted and 22 rejected.
Four escaping-view cases return status 3 with no graph and get no
proof credit. Rocq checked the new graph verdicts and all 22 rejection
locations with adjacent-point controls. Lean independently kernel-replayed all 37 verdicts and those locations
and adjacent-point controls using the unchanged extracted validator.
The 35 new source-checker assertions match their upstream expectations.
Seven new accepting controls also replayed their expected output through
the real interpreter, covering conditional origins, last use, loop
liveness and two-phase receiver reads. The focused runner accepts repeatable
`--case` selections; the normal comparison still runs all 84 cases.

Six other new negative programs are accepted by the current source
checker but rejected by the MIR's validator. The separate source check
confirmed those disagreements; the programs were not executed. The
manifest does not require that the source checker continue accepting
those cases when it is fixed. This is evidence for the shadow pilot,
not a claim that its admission logic is ready for production.

The totals for the MIR suite are 70 emitted graphs (34 accepted,
36 rejected) and 14 unsupported exports, separate from the ordinary
graph corpus. The Z3 4.14.0 regression passed, with the existing real
interpreter witness replays; no new solver obligations or proof credit.
The assumption inventory remains 462 sources, 88 audit files and
34 mapped audit commands including aliases, with 70 pending.

The concrete checks do not prove that the MIR builder, liveness pass,
receiver reservation lowering or full validator are generally sound
or equivalent to the Rocq specification. Returned views and aggregates
containing loans still require work. No pre-existing migration backlog
has been ported in this synchronization.

### Previous MIR delta (through a2a5114)

Upstream synchronized through `a2a51149cfa4474bad6c237a8863b4e9f9f624ce`
on 2026-12-15. Since `c171d45`, the compiler has added the shadow
ownership MIR builder, emitter and control flow lowering (`oc` and
`oc-mir`). The normal checker and gate 1/2 release path are unchanged.
No Rocq sources or new assumption-audit commands were added.

The rebuilt compiler reproduced all 248 checked-in ordinary `og`
graphs and the five previously generated long-block and scoped
parameter graphs byte for byte. The earlier Lean/Rocq results for those
inputs remain applicable.
The existing Z3 4.14.0 regression runner also passed, including the
withdrawal and lexer witness interpreter replays and bounded window
checks. No new solver obligations or solver proof credit were added.

The comparison now runs `ownership_mir.py` when ANDC is set. The case
manifest mirrors all 43 programs in the new upstream
`stage0/tests/ownership_mir.rs` suite. The shadow exporter produced 33
graphs: 19 accepted and 14 rejected. Rocq compiled each graph's verdict;
Lean executed and independently kernel-replayed all 33 against the
unchanged extracted validator. Both systems checked the 14 precise
conflict locations and their adjacent-point negative controls. The
runner also checks the source-checker outcomes for the 27 cases whose
upstream tests require them, and the graph-node controls for nested
mutable calls and restored grant names.

The new cases cover ordered evaluation of borrowed and moved arguments,
copies before later mutation, partial moves, fixed arrays passed by
address, loan release and grant naming, branches, reinitialization,
loops, break, continue, return and short-circuit conditions. The three
accepting copy-argument controls also ran in the real interpreter and
each printed 2 (the old copied value plus 1). Ten unsupported exports
returned status 3 with no graph: unit parts, writes to parts of moved
locals, unmarked moves, generic definitions, foreign calls, unsupported
jumps and unreachable statements, and foreach. They are not validator
refusals and receive no proof credit.

This is concrete shadow-mode agreement with Rocq, not an equivalence
proof for MIR construction or a proof of full GraphApply certification.
Receiver reservations, returned views, aggregates carrying loans and
remaining cleanup/unsupported operations are still open. The existing
conversion backlog is unchanged.

### Previous documentation-only upstream delta (through c171d45)

The design introduced the shared ownership MIR in shadow mode, with
one ordered representation of operands, loans, reservations, temporaries
and cleanup. That documentation-only delta changed no compiler or proof
input. The current pilot implements a subset of that design.

### Previous proof-tested upstream delta (through d50cd41)

Upstream tested through `d50cd4113dc6cb44aa9b634569e425ba10900c75` on
2026-12-15. The delta from `41bae15` adds two view-return graphs and
removes `OgRefUnreachedBad` from the manifest, for a net increase of one
checked-in graph. No audit commands were added. The rebuilt compiler reproduced all
248 checked-in graphs and all five previously generated long-block and
scoped-parameter graphs byte for byte.

The accepting `OgViewBranch` graph covers views returned from conditional
branches and static text. Native and interpreter output agreed
(`box`, `c`, `boxes`). The new `OgViewBranchBad` fails at **both**
program points 5 and 7 of frame 0, because a defer mutates the origin
of either returned view. Its self-hosted compiler diagnostic was E0601.
The conversion ports `OgRejected.only_at2` for this case and checks both
failures in Rocq and Lean, the two adjacent-point negative controls and
both singleton-location negative controls. The verdict and all five
location theorems are independently replayed over Std.

The removed unreachable-declaration example is now an explicit
unsupported-export test (`unreached_let`), because the source checks code
the graph never reaches. Its obsolete location pin is removed. All 15
new or changed unsupported-form checks returned status 3, with the
expected reason and no graph. This preserves the distinction between
unsupported lowering and a validator refusal. Static text is represented
conservatively by a view of an origin parameter of the appropriate shape.
The concrete examples do not establish semantic equivalence of that model.

### Previous upstream delta (through 41bae15)

The delta from `e15b5ec` supports some shared and mutable
scoped struct parameters, whose scoped fields are all `str`. It changes
no checked-in Rocq proof, validator, or graph. The rebuilt compiler
reproduced all 247 checked-in graphs and the three long-block graphs
byte for byte, so their prior comparison results remain applicable.

The new upstream `census_scoped_parameters` test reported `more`,
`advance`, `whole` and `grow` as lowered, with `grow` rejected
in frame 5 at point 31. It still refused `word` (slice returned as a
view), `run` (borrowed scoped temporary) and `main` (scoped local
value). Ordinary `og` refused the full program with status 3 and no
graph. The four added upstream controls for scoped-field replacement,
mutable lending and an unsupported scoped list field also returned
status 3 with their expected reasons. A temporary slice iteration
remained unsupported, while the temporary list oracle was unchanged.

With `ANDC` set, compare now also runs `scoped_parameters.py`. This
generates ordinary `og` graphs for the supported functions of that
census example with an empty entry point, omitting only the unsupported
functions. The reduced accepting case contains shared and mutable
parameters, calls between them, and a returned text view. The refusing
case additionally contains `grow`, which tries to alter a list while
iterating it. Rocq and isolated Lean kernel replay checked both verdicts,
including the refusal at frame 3, point 20, and the adjacent-point
control for the reduced graph. These are separate from the 247 checked-in
graphs. They do not prove successful lowering of the original census
program or the general correctness of the scoped parameter abstraction.

### Previous upstream delta (through e15b5ec)

The delta from `65ba36f` added four checked-in ownership graphs and
three generated last-read cases. After the changes to last-read tracking
and indexing evidence by program point, the rebuilt compiler reproduced
all 247 checked-in graphs byte for byte.

The comparison replays the four new verdicts over Std in isolated Lean
environments. Lean and Rocq check the following locations against
`OgRejected` and rule out the next program point.

| Rejected graph | Frame | Program point | Interpretation |
| --- | ---: | ---: | --- |
| OgPrintHoldBad | 1 | 11 | Conservative rejection. The graph holds `name` until printing. The source formats it before `grow` mutates it, so both native and interpreter runs print `ab 4`. |
| OgForTempBad | 1 | 31 | `sizes` borrows `all` mutably while `first` still views an element. The self-hosted compiler also rejects this with E0601. |

Native and interpreter output agreed on `og_print_hold` and `og_for_temp`.
The previously unsupported `print_text` fixture from `65ba36f` now exports
a rejection at frame 1, point 9. Rocq and Lean replayed that result separately.

When `ANDC` is set, compare also generates the three 128-statement cases
from `long_block_last_read` in a temporary directory. The write after the
last ordinary read passes. A later read and a deferred read cause rejection
in frame 0 at points 138 and 139 respectively. The checks replay each
verdict and both rejection locations, including adjacent-point controls.
These generated cases are separate from the checked-in graph counts.

Use `og` for proof inputs. `og-census` reports coverage and may substitute
stand-ins. On `computed_not_head` it reported a refused function but
printed a graph with a true verdict. Ordinary export refused the program
with status 3 and no graph. Census results receive no proof credit.

The graph checks the borrow at address creation. It represents a raw pointer
as a copyable scalar and recognizes runtime functions by symbol and arity.
Their effects through pointers and the assumption that they do not call back
into the program remain trusted under [#211](https://github.com/acoliver/andlang/issues/211).
These examples do not establish general lowering correctness or equivalence
of the manual `OgRejected.only_at` translation.

| Reference | Evidence on this branch | Scope still open |
| --- | --- | --- |
| Core0 Syntax, Memory, Semantics, Typing, Soundness and Examples | Lean kernel checked the eight memory lemmas, expression evaluation, writes, continuations, progress, preservation and Core0.core0_safety. The worked examples include the positive and negative controls from issues 15 and 16. | Review the manual translation against the Rocq definitions. Core0 excludes later language extensions. |
| ContractPilot ReportAssumptions | All 12 report claims have Lean proofs over the exported programs, including the loop, the recursive boundary, the decreasing suffix and the precondition failures. The concrete suite checks 60 result statements. | The exporter and manually ported machine need a semantic correspondence argument. No source-to-LLVM result follows. |
| Solver search | The withdrawal and byte_is witnesses replay through the self-hosted interpreter. Symbolic execution checks bytes_at, its predicate and same_bytes for pattern lengths 0 through 4, with symbolic arrays and indices. A changed comparison trips the postcondition. | Bounded queries and handwritten encodings provide diagnostics only. Generalize the typed input and replay layer. |
| Ownership evidence | Lean and Rocq agreed on 248 graphs, 9,632 rows and 48,605 slot readiness checks. Lean proved and executed 113 accepting and 135 refusing validate10 verdicts plus both join controls. | The general GraphApply.validated10_certified theorem is still open in Lean. |

The recorded Lean assumptions were propext, Quot.sound and Classical.choice.
Four negative controls failed as intended. See [the Lean runbook](lean/README.md) and
[the solver runbook](z3/README.md) for the trust boundaries.

## Reproduce

The lean mode needs Lean 4.10.0 with Lake and a SHA-256 tool. It works
independently of Rocq and the compiler when ANDC is unset. The complete
comparison uses Rocq 9.3 (verified here with 9.3.1), GNU Make, Python 3, z3-solver 4.14.0
(bindings and CLI) and a fresh self-hosted compiler. Use a clean checkout.
Run these commands at repository root.

```sh
python3 -B formal/port.py --mapped
python3 -B formal/port.py --pending
sh formal/verify-conversion.sh lean

# Build the current compiler from its seed in a temporary directory.
work=$(mktemp -d)
export ANDLANG_STD_DIR="$PWD/std" ANDLANG_RUNTIME_DIR="$PWD/runtime"
tools/bootstrap "$work" --verify
export ANDC="$work/andlang3"
JOBS=4 sh formal/verify-conversion.sh all
```

The all mode checks compiler exports and observations, replay, failure controls,
solver experiments and the ownership comparison. Use solver or compare for
a focused run. The optional full-source ownership-pin comparison is
`JOBS=2 sh formal/verify-conversion.sh pins --batch-size 8`; select a
subset using `--start`, `--limit` or `--prefix`. Use `make -C formal check` separately for fresh Rocq
certification. Development artifacts have no certification credit.

## Work remaining

At this upstream revision the manifest contains 470 sources and 92 audit
files. There are 110 Print Assumptions commands. 35 have explicit mappings
including aliases, and 75 are still open.
Several commands check tuples containing many obligations. Count neither
aliases nor test cases as additional migrated theorems. The inventory checks
for drift in named mappings. Kernel replay separately requires the listed
Lean roots to exist. Neither procedure verifies statement equivalence.

1. Keep the existing Adequacy and Determination mappings under review.
   The solver gets no proof credit. Replay its witnesses independently.
2. Port Core1 and Core2, then work in dependency order through argument
   loans, loops, cleanup, callbacks, captures, names and the graph modules.
   Reuse the parameterized memory model. Replace simplified projections as
   full models arrive. Keep the existing negative controls.
3. Keep comparing all extracted graph inputs and verdicts. Prove
   validation implies certification, graph safety, and the target-specific
   lowering obligations the compiler lead adds. Retain the distinction
   between a tested translation and a proved one.
4. Audit all remaining manifest modules, examples and generated cases,
   including those without Print Assumptions. Finish the self-hosted export
   and solver integration without introducing a runtime dependency. Revisit
   assumptions, reproducibility, packaging and performance before any
   migration recommendation. `python3 -B formal/port.py --require-all`
   deliberately returns nonzero while any audit command lacks a mapping.
   Even zero is only one prerequisite for parity.

## Upstream synchronization

Use the exact branch above in a clean checkout. Fetch both heads and verify
the remote conversion tip before starting. If upstream is already an ancestor,
stop. Synchronization covers only new upstream changes. Merge with
the conversion tip as first parent and main as second. Check the merged
tree, preserving both histories. Do not force a ref, rebase, or resolve
a disagreement by dropping either side. Inspect conflicts before publishing.
For a GitHub tree-based update, check the proposed tree hash against the
local Git merge tree and use a non-forced update with the expected old tip.

Run `python3 -B formal/port.py --since PREVIOUS_MAIN --pending` after the
merge. Inspect new proof files, generated data, contract surfaces, and
compiler changes. Review changed sources and proofs before amending
lean/inputs.sha256. Rebuild the compiler, regenerate data with the actual
exporters and rerun the relevant checks. Record the upstream SHA tested,
new proofs, failures and open scope. Publish only to the conversion ref.
If the conversion tip moves, defer or re-evaluate the delta on the new tip.
Leave the initial migration to its active worker.
