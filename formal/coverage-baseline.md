# Coverage baseline, issue 268

Pins: main `7454445e3151b590c0cdc0de87cd08564b36e027`, pilot
`6f3bc120d03b4c33edf78c297dc752d9d32fafc3`, conversion
`61a9b10470dc3842175d9856a4e27f0c0ae70f35`.

## What is checked in

`coverage-baseline.json` holds a SHA-256 for each file under `formal/`,
the replay root names, the audit members per audit file, the retirement
records and, for each declaration pair, the Lean target name with one
digest over both declarations and their premises. It leaves itself out.
The file list is tracked files plus untracked files that the repository's
`.gitignore` files do not ignore, so build products do not enter it and a
commit does not change it.

The full map is not checked in. `port_coverage.py` builds it from the tree
on demand. `summary` has the current counts and `modules` has totals by
source file and status for both languages.

## Declaration pairs

`coverage_links.py` reads every `lean/Backfill*.md` that has a
`## Declaration map` section. A table names a base commit, pins each Rocq
source by Git blob and SHA-256, and lists pairs of exact qualified names.
No pair is inferred from similar names. Lean-only names are the backticked
names in a paragraph that says `Lean-only declaration`. Every pair gets the
same `transfer_method`, a manual translation, so a generated port needs a
new field in the table format first. The build fails when

- a pinned source changed, or a Rocq or Lean name does not exist;
- a declaration in a pinned source has no pair;
- a public declaration in a file that holds a target is neither paired nor
  listed as Lean-only;
- a Lean target is paired twice;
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
(`lean/check.sh` creates them). The map rejects the output after a source,
the lakefile or the toolchain pin changes, and rejects an axiom outside the
three that `Replay.lean` allows. Building is not an independent replay.

## Commands

Run from the repository root.

```sh
python3 -B formal/port.py --mapped
python3 -B formal/test_port.py
python3 -B formal/test_coverage.py
python3 -B formal/test_coverage_links.py
python3 -B formal/port_coverage.py --check
python3 -B formal/port_coverage.py --output /tmp/coverage-map.json
python3 -B formal/coverage_refs.py /tmp/lean-refs.json
python3 -B formal/port_coverage.py --rocq-globs BUILT/formal \
    --lean-refs /tmp/lean-refs.json --output /tmp/coverage-map.json
python3 -B formal/port.py --since PREVIOUS_MAIN --through NEXT_MAIN
python3 -B formal/port.py --require-all
```

`--require-all` exits 1 while an audit member is unmapped.

After a change to `formal/`, `--check` lists what moved. Review that list,
then run `--write-baseline`. It refuses to add, change or drop a
retirement record unless the resulting record names a reviewer.

## What the audit statuses mean

`mapped-audit` means that `port.py` names Lean targets for that member and
`Replay.lean` requires them. Nobody has certified those statements as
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
  nothing. That covers the first batch in `lean/Backfill.md`.
- Categories are `definition-port` and `translated-statement`. The map does
  not separate generated data, checked proofs or finite observations.
- `Ltac`, `Arguments`, `Notation`, `Scheme`, `Fail`, `Hint`, Lean `example`
  and notation commands appear under `gaps`, as do the modules that
  `lean/Port.lean` generates and the `.lean.inc` fragment.
- Audit member resolution follows `Require` lines and names. It does not
  model Rocq `Import` shadowing. An ambiguous name stays unmapped.
- The [converter confirmed the two historical exclusions](https://github.com/acoliver/andlang/issues/268#issuecomment-7978476499).
  Neither receives proof credit. The export refusal does not prove the old theorem.
