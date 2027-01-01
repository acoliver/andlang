# Coverage baseline, issue 268

Pins: main `7454445e3151b590c0cdc0de87cd08564b36e027`, pilot
`6f3bc120d03b4c33edf78c297dc752d9d32fafc3`, conversion
`61a9b10470dc3842175d9856a4e27f0c0ae70f35`.

## What is checked in

`coverage-baseline.json` holds a SHA-256 for each file under `formal/`,
the replay root names, the audit members per audit file, every resolved
audit claim with its identity chain and Lean target list, the retirement
records and, for each declaration pair, the Lean target name with one
digest over both declarations and their premises. It leaves itself out.
Two standalone Rocq files outside `_CoqProject` are named in
`port_coverage.STANDALONE`. The baseline holds their hashes, but their
declarations and audits are not in the map; `application_debit_delta.py`
checks them. Any other unlisted `.v` file fails the build.
The file list is tracked files plus untracked files that the repository's
`.gitignore` files do not ignore, so build products do not enter it and a
commit does not change it. The focused external input `../compiler/src/lexer.and`
is pinned separately by SHA-256 `b9c42f44e076048b4f5b19e942b931cd581b02b343d3ac2b3abbf0f8e7df1ef3`;
`port_coverage.py --check` rejects a changed file without adding it to the
formal inventory. Pilot readers are `pilot/check_bytes_at.sh`,
`pilot/check_same_bytes.sh` and `z3/byte_is.py`.

The full map is not checked in. `port_coverage.py` builds it from the tree
on demand. `summary` has the current counts and `modules` has totals by
source file and status for both languages.

## Audit claims

A file is an audit file when its name ends in `Assumptions.v` or it contains
`Print Assumptions` outside comments and strings. `audits` has one record per
member written in a command. `audit_claims` has one record per claim behind
those members, from `coverage_audits.py`.

A member that names an imported tuple is expanded until each name is a
statement or an assumption. A claim keeps the names as written, the qualified
tuples it came through and its own qualified declaration. A declaration
reached twice gives two occurrences and one unique claim. `summary` counts
both. A theorem-like declaration counts as a statement only when it writes a
type, so `Example x := (a, b).` is not one. The build fails when

- a tuple contains itself;
- an inner name does not resolve, or resolves to more than one declaration;
- a member or inner member names a declaration that is neither a statement,
  an assumption nor a plain `Definition name := (a, b).` tuple;
- a written member that names an imported tuple is given a target;
- a key in `port.LEAVES` is not a claim inside some imported tuple, or its
  `:=` body is a name or a tuple of names that includes a project
  declaration;
- a target of an imported claim is also claimed for another declaration;
- a mapped claim is a Rocq `Axiom`, `Parameter` or `Conjecture`, or has no
  completed proof;
- a paired declaration has any target list other than its pair, or a target
  is paired with another declaration or listed as Lean-only;
- one declaration is mapped to two different target lists.

A mapped claim without a declaration pair has nothing to be compared with.
A wrong target there is rejected only when it is paired with another
declaration, listed as Lean-only, or differs from a second mapping of the
same declaration. `audit_claims_unique_mapped_without_pair` counts these
claims, and the baseline pins their target lists.

## Imported leaf mappings

`port.LEAVES` gives Lean targets to claims inside imported tuples. A key is the
qualified declaration, such as `theories/ReviewCalls.borrow_then_read`, and the
value is a string of targets that `Replay.lean` requires, each a `theorem` or
`lemma`. One entry serves every occurrence of that declaration, including a
repeat in a second tuple. A written member name, a tuple and a claim that no
tuple holds are refused as keys. A written member that names a tuple becomes
`mapped-audit`, with no target of its own, only when every claim behind it has
one. An entry whose declaration has left every tuple is stale and fails.

`LEAVES` has an entry for each of the 75 declarations behind the tree's 83
imported occurrences, and each also has a declaration pair. A test maps them to
placeholder names to check the format. That test is not proof evidence. The
checks cannot tell whether a target states the
same claim. The alias check reads a `:=` body only. A proof script that just
applies another declaration, a typed theorem whose body applies one, or a
definition that stands for another proposition is still a claim of its own.

If `LEAVES` were empty, `port.py` without `--require-all` would not expand
tuples or run the checks above. With entries it expands them and checks the
keys and roots. Target kind, declaration pairs and shared targets are checked
only by the map build. `port.py --require-all` exits 1 while a command is
pending; after that it builds the map and needs a target for every claim.

## Retirements

A record has exactly `path`, `last_sha`, `removed_in`, `replacement` and
`reviewer`, none empty. The reviewer may not be `unapproved`. The path is a
plain relative path under `formal/` and appears once. Both commits are full
SHAs, `last_sha` is a parent of `removed_in`, `removed_in` is an ancestor of
`HEAD`, and the path exists at the first and not at the second. Every build
checks this, so the first baseline is held to the same rules as later ones.
The reviewer text is not authenticated, and the replacement is not checked.

The checks need the two commits and their trees. Use a full clone, or in CI
fetch with depth 0. At the head `4d858d67`, a `--depth 53` clone holds
`41bae15b` and `--depth 52` does not. The number grows with each new commit, so
it is not a setting to rely on. In a shallow clone, run
`git fetch --unshallow`. An exported tree cannot build the map.

## Declaration pairs

`coverage_links.py` reads every `lean/Backfill*.md` that has a
`## Declaration map` section. A table names a base commit, pins each Rocq
source by Git blob and SHA-256, and lists pairs of exact qualified names.
No pair is inferred from similar names. Lean-only names are the backticked
names in a paragraph that says `Lean-only declaration`. Pairs default to manual
translation. The suffix `[emitLoans]` is required exactly for targets in
`Pilot/Loans.lean`, where `Port.lean` keeps the source identifier from
`Core0.Syntax`. The inventory scans this checked-in module. `check.sh`
compares it with the rewrite; the inventory does not run the generator.

The build fails when

- a pinned source changed, or a Rocq or Lean name does not exist;
- a declaration in a pinned source has no pair;
- a public declaration in a file that holds a target or Lean-only helper
  is neither paired nor listed as Lean-only;
- a Lean target is paired twice;
- a paired theorem or lemma is not imported by `Pilot.lean` and named in
  `Replay.lean` as a required replay root;
- the constructor or field names listed for a type differ from the explicit
  names in either declaration, or a name or list is repeated;
- a non-type pair has a member list;
- the Lean kind cannot carry the Rocq kind. Statements need `theorem` or
  `lemma`, `Definition` needs `def` or `abbrev`, `Fixpoint` needs `def`,
  and types need the matching type keyword. `axiom` and `opaque` carry
  nothing, and Rocq `Axiom`, `Parameter` and `Conjecture` cannot be paired.

An audit mapping must also name a Lean `theorem` or `lemma`.
`pilot/ReportAssumptions.v` must match the import line and the alias, goal
and theorem triples in `port.py`, so change both together.

A record in `correspondence` has the source and target identity and
digests, imports, references, premises, category, transfer method, status,
evidence and limitations. `lean_targets` is the reverse direction. It
covers paired targets and listed Lean-only names.

`premises` holds only ambient declarations: Rocq `Hypothesis`, `Variable`,
`Context` and `Let`, and Lean `variable` and `universe`. Hypotheses written
in a statement are part of the declaration digest and are not listed.

| Pair status | Meaning |
| --- | --- |
| `paired-replay-listed` | The target is imported by `Pilot.lean` and named in `Replay.lean`. |
| `paired-imported` | Imported, not a named root. Definitions are normally here. |
| `paired-unimported` | `Pilot.lean` does not reach the target module. |

No status means that the pair is equivalent or that anything was checked by
a kernel. A row's older `status` field still follows audit mappings only, so
it stays `unmapped`. Read `correspondence` on the row for pairing.

Known domain restrictions are repeated in relevant row `limitations`: the
`Core0.present` port excludes `Prop` payloads, debit examples use mathematical
naturals and explicit models, the lease driver theorem needs its release
premise, and bounded determination quantifies over the supplied lists and
observation only.

## References

`imports` come from the source text and say what a file may use.
`references` say what one declaration does use. They are `null` with
`reference_evidence` set to `unknown` unless evidence is supplied.

For Rocq, pass a directory of `.glob` files laid out like `formal/`, such
as a built checkout. Each `.glob` must carry the MD5 of the current source.
It records names written in statements and scripts, not constants chosen by
`auto`. The MD5 covers that source alone, so rebuild after changing an
import. A reference may name a constructor or field, which has no row.

For Lean, `coverage_refs.py` builds the modules that hold targets and reads
statement names, body names and transitive axioms from the kernel terms. It
writes into `lean/.lake`, and the generated modules must already exist
(`lean/check.sh` creates them). The output pins each target module, its
transitive in-tree imports, `lakefile.lean` and `lean-toolchain`. The map
rejects missing or stale source hashes and an axiom outside the three that
`Replay.lean` allows. A reference file that lists `Pilot.Generated` or
`Pilot.Observed` is rejected if the generated source is absent, even if that
source was hashed before generation was removed. Without reference evidence,
a fresh checkout with those generated files absent remains inventoryable.
Building is not an independent replay.

The normal map-building mode is diagnostic: it preserves available evidence
and marks references as `unknown` when either evidence source is absent. For
final linked verification, `--verify-linked` requires both evidence inputs and
requires non-unknown Rocq and Lean reference evidence for every declaration
pair. A Rocq glob must retain meaningful declaration-reference records for
each paired source module that imports dependencies, not only library-import
rows, a matching digest, and declaration records. Each paired declaration must
also retain its own declaration record. Local binders are not listed as
declaration dependencies. This detects stripped module-level reference
evidence. The ordinary diagnostic map cannot prove that each individual edge
was retained. `--verify-linked` independently rebuilds the complete
`_CoqProject` source closure in a temporary copy with the compiler named by
`ROCQ`, then compares every supplied Rocq reference list with the newly
generated glob. This rejects removal of even one edge, including
`Modular.link` references in `GraphCheck.glob`, while the existing source
digest and declaration-record checks continue to apply. It fails if either
side is incomplete; partial evidence remains useful in the ordinary diagnostic
map and is not discarded. Sources with no imports and no reference records
remain reference-free rather than receiving invented dependencies.

Strict verification also reads the current Lean kernel terms again. It compares
statement references, body references and transitive assumptions for each
pair against the supplied bundle. A matching source hash alone cannot detect
stripped references. Run this check with the pinned Lake on `PATH`.

`Replay.lean` checks the unsafe compiler auxiliaries separately. Each needs an
IR function body and an exact record in `lean/ReplayAxioms.jsonl`, including
its declaring module, name, safety flag, universe parameters and structural
type. Changes require review of the generated records. These auxiliaries are
excluded from the safe proof replay. The allowed transitive assumptions for
that replay remain `propext`, `Quot.sound` and `Classical.choice`.

## Commands

Run from the repository root.

```sh
python3 -B formal/port.py --mapped
python3 -B formal/test_port.py
python3 -B formal/test_coverage.py
python3 -B formal/test_coverage_audits.py
python3 -B formal/test_coverage_links.py
python3 -B formal/port_coverage.py --check
python3 -B formal/port_coverage.py --output /tmp/coverage-map.json
python3 -B formal/coverage_refs.py /tmp/lean-refs.json
python3 -B formal/port_coverage.py --rocq-globs BUILT/formal \
    --lean-refs /tmp/lean-refs.json --output /tmp/coverage-map.json
python3 -B formal/port_coverage.py --verify-linked --rocq-globs BUILT/formal \
    --lean-refs /tmp/lean-refs.json --output /tmp/coverage-map.json
python3 -B formal/port.py --since PREVIOUS_MAIN --through NEXT_MAIN
python3 -B formal/port.py --require-all
```

`--require-all` exits 1 while an audit member is unmapped.

After a change to `formal/`, `--check` lists what moved. Review that list,
then run `--write-baseline`. It refuses invalid retirement records and
refuses to drop a stored one.

## What the audit statuses mean

`mapped-audit` means that `port.py` names Lean targets for that member, or
for every claim of its imported tuple, and `Replay.lean` requires them. Nobody has certified those statements as
equivalent here. An `unmapped` member has no target of its own, even when
another member of the same tuple has one.

## Limits

- Digests detect text changes. They cannot tell weakening from renaming a
  binder, and a declaration digest does not follow the definitions it
  refers to. `--check` reports a changed file either way.
- A Rocq digest covers the statement sentence, plus the script when the
  proof ends in `Defined`. Constructors and record fields are part of their
  declaration and get no rows of their own.
- A Lean digest covers statement and proof. `where` helpers, constructors
  and generated equation lemmas get no rows.
- The constructor and field check compares name sets. It does not check
  which Rocq name is matched to which Lean name, or order, arity or types.
  The implicit Lean `mk` may be listed or left out when Rocq names none.
- Member names are read from plain syntax only. These are refused as
  `unsupported member syntax`: `extends`; grouped, bracketed or
  attributed Lean fields; a field line continued outside brackets;
  attributed or modified constructors; GADT-style Lean constructors without
  `|`; `match`, `fun` or `λ` anywhere in a Lean inductive; and Rocq
  classes or records without a braced body. Syntax added by user notation
  is not modeled.
- Lean raw strings (`r"..."`, `r#"..."#`) are not lexed, so their digests
  and comment stripping are unreliable. Inside a `mutual` block, contents of
  whitespace-only lines in a multiline string are not digested.
- Removing a whole source block and its pin from a table is reported by
  `--check` as removed pairs, not by the map build.
- Tables pin Rocq sources, not Lean targets. A weakened target is reported
  only by `--check`, against a reviewed baseline.
- Members of one Rocq `with` block share the references of the whole block.
- Divergences written in a table's prose are not attached to rows.
- A table without a declaration map is listed under `gaps` and pairs
  nothing.
- Categories are `definition-port` and `translated-statement`. The map does
  not separate generated data, checked proofs or finite observations.
- `Ltac`, `Arguments`, `Notation`, `Scheme`, `Fail`, `Hint`, Lean `example`
  and notation commands appear under `gaps`, as do `Pilot.Generated`,
  `Pilot.Observed` and the `.lean.inc` fragment.
- Audit member resolution follows `Require` lines and names. It does not
  model Rocq `Import` shadowing, declaration order or lookup from inside a
  `Module`. An ambiguous written member stays unmapped and is not expanded.
- Tuples built any other way are refused, including pairs through `conj`,
  lists, notations, a `Definition` with binders and one that names a single
  proof. A `Definition` that is itself a proof term is refused too.
- `Axioms`, `Parameters`, `Conjectures` and further names in one `Parameter`
  sentence are not indexed, so auditing one fails as a ghost member.
- The [converter confirmed the two historical exclusions](https://github.com/acoliver/andlang/issues/268#issuecomment-7978476499).
  Neither receives proof credit. The export refusal does not prove the old theorem.
