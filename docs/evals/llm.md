# LLM evaluation

## Goal

G4: models write correct Andlang reliably, with only the spec and examples
as context (there is no training data for a new language). The eval
measures how far behind a model's Rust performance its Andlang performance
is, and tracks whether language and documentation changes help.

## Benchmarks

| Benchmark | Source | Use |
|---|---|---|
| HumanEval-andlang | MultiPL-E's HumanEval translation (164 problems) | primary |
| MBPP-andlang | MultiPL-E's MBPP translation | secondary |
| Andlang tasks | our own: 50 tasks that need ownership, enums, `Result`, collections, file I/O | language-specific skills |
| Repair | 50 programs with seeded compile errors | how well models use diagnostics |

MultiPL-E translates benchmarks by implementing a small per-language
translator (function signature, doctests to assertions, test harness). Ours
is [`tools/llm_eval/humaneval_to_andlang.py`](../../tools/llm_eval/humaneval_to_andlang.py),
run by MultiPL-E's own driver alongside its Rust translator. It translates
test values against the expected type, because Andlang has no list
literal and does not infer the element type of an empty list. Problems
whose types cannot be expressed are excluded and counted. Of MultiPL-E's
161 HumanEval problems, 154 translate. Excluded: a `Union`, `Any` or
untyped signature (5); tests that contradict each other (1, also excluded
for Rust); and a dictionary test with keys of the wrong type (1, kept for
Rust, where it cannot compile). Every translated test suite type-checks
against a stub body.

## Conditions

Models are open-weight and run locally; the project does not use hosted
frontier models through API keys (owner's decision, 2026-12-05). Each
model is run under:

1. **Zero-shot with spec**: `docs/spec/core/language.md` (as the system
   message) plus the problem.
2. **Agent loop**: as (1), plus up to 3 rounds of compiler feedback
   (`andlang check --format=json`) before the final answer. The feedback
   checks the answer with an empty `main` that only names the function,
   so the tests are never shown.
3. **Rust baseline**: the same problems in Rust from MultiPL-E, same model,
   no extra context, under the same two conditions (rustc's short
   diagnostics as feedback).

The first answer of an agent-loop sample is a zero-shot answer, so one
agent-loop run records both conditions. Andlang answers are built and run
by the self-hosted compiler. If it reports "not yet ported", stage0
builds the sample instead (the output is the same by construction) and
the gap is recorded.

## Metrics

- pass@1 (unbiased estimator, several samples per problem). Sampling uses
  the model's recommended settings, recorded with the results: thinking
  models are sampled at the temperature their authors recommend rather
  than 0.2.
- Compile rate (fraction that compiles before tests).
- Error-code histogram of failing first attempts. This shows which rules
  models get wrong and guides spec, diagnostics and syntax decisions.
- Repair success rate within k rounds.
- Context tokens used by the spec.

## Diagnostic and repair gates

- **Now (stage0):** `cargo test --test tooling` must pass before changing
  the diagnostic interface. Pin the version, codes, severity, locations,
  help, and status for representative cases, and preserve human/short
  diagnostics and ordering. Use `andlang check --format=json FILE` in the
  repair loop; it does not require a working C compiler. Do not treat
  `help` text as a machine-applicable fix.
- **When running the repair eval:** start from known-good programs with
  independent expected behavior. Seed one documented defect per case and
  verify the initial check rejects it with the expected code and primary
  location. Freeze the corpus, model/version, prompts, sampling settings,
  and three-round budget when comparing reports. Report success at each
  round, first-error code distribution, and cases excluded; a repair only
  counts when both `check` and the original behavioral tests pass. Compare
  structured feedback to short text on the same cases. Investigate and
  explain regressions against the recorded repair baseline before changing
  default feedback. This is an evaluation protocol, not a model run in
  stage0 CI.

### Local repair pilot

The [pilot manifest](repair-pilot.json) records fifty single-edit seeds
against conformance programs. Cases include a non-exhaustive range match,
an empty inclusive range pattern, an incomplete variant pattern, a float
literal in an integer pattern, a read of a moved field, and a mutation
before a borrowed view’s last read.
The pilot also covers an immutable receiver, incorrect generic arity,
a mismatched array length in an explicit generic argument, a generic
default call with the wrong type argument, a boxed literal with the wrong
element type, a missing call delimiter, missing `Result` propagation,
invalid `Option` propagation in a unit-returning function, and a closure
with an extra parameter. It also covers a returned view that borrows a
method-local array copy rather than the caller’s storage, and a mutable
reference returned from a shared parameter. The corpus also checks a view
that outlives a temporary formatted string and a mutable field borrow
from an immutable owner. Another case omits `scoped` from a struct with
a borrowed field. A Box payload case checks mutation through a mutable
reference rather than a local copy. The method-lookup case distinguishes
leading-only trimming from trimming both ends. The panic-message case checks
runtime stderr, and a deferred `expect` message case checks that interpolation can
return from the caller on failure without running on success. A
`Result.unwrap_or` case checks fallback construction and drop order. A partial
move case checks field destruction order and preserves the separate custom
destructor example. An uninitialized loop accumulator case checks both zero
and nonzero iterations.
The struct update cases check inherited values and preservation of
field evaluation order when restoring a missing field or fixing a duplicate.
A missing `mut` argument marker case checks mutation through a returned
reference to the caller’s array field. A missing comparison bound case
checks generic ordering and display for three types; another distinguishes
total-order `cmp` from a partial-order bound. A derive case checks
that a float-bearing enum retains its partial ordering and payload. An enum
cast case distinguishes wrapping an enum tag from widening it. A duplicate
enum tag case checks implicit tag increments and tag-to-variant conversion.
A labeled break case checks that repairing an invalid break value preserves
the outer-loop exit. A range-bound case checks that updating the bound
variable does not change the range already selected for iteration.
A countdown case checks that a corrected boolean condition includes 1
but excludes 0. A loop-result case checks that a repair restores the
computed break value rather than just making the result printable. A tuple
projection case checks selection of the intended field, not just any valid
index. An array-index case checks that the repair selects the last element.
A zero-length repeat case requires preserving evaluation of the element
expression even though the returned array is empty. A string-format case
requires keeping precision while removing an unsupported hexadecimal format.
The borrow conflict cases also pin JSON capture spans and, when available,
later-read spans. They cover reverse `defer` registration order, a `split`
input borrowed during separator evaluation, and an outgoing match result
borrowed while cleanup runs. They also cover replacing the owner before
a borrowed view is read in a projected assignment.
Each case pins the initial error code and primary span, plus the original
program’s expected stdout and process status. Validate the corpus before
collecting model results:

```sh
cargo build
python3 tools/check_repair_pilot.py --stage0 target/debug/andlang
```

The validator checks and runs each original, then checks its seeded variant
in JSON and short text in a temporary directory. Both formats must agree
with the pinned error code, line, and column. Running the originals requires
a working C compiler. This is a corpus preflight, not a model run.

Pass `--emit-inputs PATH` to write a new JSONL file after all cases pass.
Each record contains the case ID, filename, seeded source, and the two
raw diagnostic streams under `diagnostics.json` and `diagnostics.short`.
For model-facing inputs, add `--diagnostic-format json` or
`--diagnostic-format short` to export only that arm’s stream under the
corresponding key. Both exports still validate both formats and contain
identical seeded sources. Keep the default paired export for inspection,
not as input to either arm.
Cases may include a nonempty public `requirement` string to state intended
behavior that cannot be inferred from the seeded source. For example, the
moved-field case specifies the new field value before it is incremented. This text is
identical in both arms and included in rendered prompts; the expected
stdout and process status remain private to the scorer.
The compiler uses the relative filename `main.and` for both formats, so
temporary directory names do not enter the inputs. Expected-output and
exit-status directives in the conformance header are blanked without
moving diagnostic offsets. The program body is not redacted, and the
export excludes the seed edits and expected behavior.

Add `--render-prompts` to a single-format export to prepare first-round
model inputs:

```sh
python3 tools/check_repair_pilot.py --stage0 target/debug/andlang \
  --emit-inputs json-prompts.jsonl --diagnostic-format json --render-prompts
```

Repeat with `--diagnostic-format short` and a different output file.
Send only the `prompt` field in a fresh conversation for each case and
arm; the `id` is for bookkeeping. The prompt includes the same core
language reference, instructions, and source in both arms, followed by
only the selected diagnostics. This prepares prompts but makes no model
calls.

For a recorded comparison, freeze both prompt exports and the run settings
in one directory. Commit any tracked changes first. Supply a non-secret
UTF-8 JSON settings file with `provider`, `model`, `revision`, and a `sampling`
object recording the actual decoding settings (such as temperature, top-p,
seed, and output limit if supported). Do not substitute a model alias for
an unknown revision. Settings must use unique JSON object keys and finite
numbers.

```sh
python3 tools/prepare_repair_trial.py --stage0 target/debug/andlang \
  --settings model-settings.json --output trial
```

The preparer runs preflight once, checks seed diagnostic parity, and writes `json-prompts.jsonl`,
`short-prompts.jsonl`, and `trial.json` to a new directory. The manifest
records the checkout revision; hashes of the corpus manifest, language reference,
compiler, scoring tools, and both prompt files; case IDs and their preflight-verified
seed error codes; hashes of the original source fixtures by case; the
three-round budget; and supplied settings. It does not
call a model or verify that a provider uses the recorded settings. Retain
`trial.json` with the results and send only the assigned `prompt` to the model.

To select a first-round prompt from a frozen trial without copying JSONL
metadata or the other arm, run:

```sh
python3 tools/show_repair_prompt.py --trial trial/trial.json \
  --arm json nonexhaustive-range-match
```

The command validates both prompt exports before writing only the selected
prompt to stdout, without adding a newline or calling a model.

To score a reviewed candidate against the same stdout, stderr, and exit
status checks used by preflight, run:

```sh
python3 tools/score_repair_pilot.py --stage0 target/debug/andlang \
  nonexhaustive-range-match candidate.and
```

For a frozen trial, add `--trial trial/trial.json` to the scorer command.
Before checking or running the candidate, it verifies the prompt hashes,
identical context in each pair, and matching short renderings of the JSON
diagnostics (including warnings). It also checks case membership and
the current corpus manifest and compiler hashes. It checks the local
scoring tools and the selected case’s original fixture against their
recorded hashes when present. If the archive records seed error codes,
the selected case’s code must also agree with the manifest. Older trials
without this metadata still work. A mismatch is a tooling error, not a
failed repair. This does not pin the runtime environment or C toolchain.

Runtime stderr must be empty unless a case specifies `stderr_contains`.
For such cases, every listed fragment must appear; source frames can move
when the repair changes line numbers.

The scorer returns 0 only if the candidate passes both `check` and the
behavior check, 1 for a failed check or behavior failure (including a
candidate exceeding its 30-second runtime limit), and 2 for a usage error,
I/O error, failed executable build, or compiler timeout. The scorer builds
the executable separately so a backend failure is not counted as a behavior
failure. It executes the candidate locally:
the temporary directory separates build artifacts but is not a sandbox.
Only use this command with trusted, reviewed source.

To obtain feedback for another round without running the candidate, use
`--check-only json` or `--check-only short` with the same scorer command.
Choose the format assigned to that arm and pass only the resulting stdout
back to the model. This mode copies the compiler's diagnostic bytes
unchanged, using `main.and` as the filename, and exits 0 if `check` passed,
1 if it rejected the source, or 2 on a tooling error. A check-only pass
is not a repair success; the reviewed candidate must still pass the
behavior check. Do not pass the scorer's expected-output details to the model.

For trusted, reviewed source, `--retry-feedback json` or
`--retry-feedback short` combines checking and scoring. On exit 1, send
only stdout back to the model: it contains either the assigned compiler
diagnostics or a fixed notice that the behavior check failed. The notice
is identical across arms and includes no actual or expected output or
exit status. Exit 0 means both checks passed and produces no feedback.
Exit 2 is a tooling error; do not forward it. A compiler exit of 1 without
a source error in the requested format is also a tooling error. A driver
diagnostic mixed with source errors also blocks forwarding. Exit 0 with
an error diagnostic is a tooling error too, and does not lead to a build
or behavior check. Unlike `--check-only`, retry-feedback mode executes
candidates that pass the compiler check and is not a sandbox.

For a single paired trial of the full pilot, record one JSONL outcome per
case in each arm, for example `{"id":"nonexhaustive-range-match","first_pass_round":2}`.
Record the first round that passed both checks (1–3), or `null` if a case
was attempted but never passed within the budget. Do not use `null` for an
excluded or unrun case. To exclude a pair with a documented reason, replace
its outcome row in **both** files with the same exclusion record, for
example `{"id":"nonexhaustive-range-match","excluded_reason":"backend unavailable"}`.
Do not exclude a case simply because its repair failed. Excluded pairs
appear in `excluded_cases` and do not count toward pass denominators.
Keep the corpus revision and run settings with the outcome files.

Alternatively, record the scored rounds in order, for example
`{"id":"nonexhaustive-range-match","attempts":["failed","passed"]}`.
The summary derives the first passing round from this list. Stop at the
first pass, or record all three failures. A tooling error is not a scored
round: resolve it and retry that round, or document a paired exclusion.

```sh
python3 tools/summarize_repair_pilot.py \
  --trial trial/trial.json \
  --json-outcomes json-results.jsonl --short-outcomes short-results.jsonl
```

With `--trial`, put a header on the first line of each outcome file:
`{"trial_sha256":"<SHA-256 of trial.json>","arm":"json"}` or the same with
`"arm":"short"`. The summary rejects outcomes labeled with another trial
or the other arm, verifies both archived prompt hashes, and includes the
trial hash in its output. Compute the digest with `shasum -a 256 trial/trial.json`.
Without `--trial`, omit the header; the summary uses the current corpus manifest
and records its digest in `manifest_sha256`.
Either mode requires exactly one outcome or exclusion per case in each arm.
Duplicate JSON keys in an outcome row or its header are rejected. The summary
records the SHA-256 of the exact bytes read for each arm in `outcome_files_sha256`.
The summary reports cumulative success counts by round. `json_only` and
`short_only` list cases that passed in just one arm; `both_passed` and
`neither_passed` count cases that passed in both or neither. Paired
exclusions are outside these counts. `final_comparison` reports the JSON
minus short-text pass difference at the end of round three, both as a count
and in percentage points over included pairs. The percentage-point difference
is `null` if all pairs were excluded. `final_comparison_by_seed_error` uses
the same calculation within each included seed-error group when codes are
available. This describes the recorded trial, not
an estimate of performance on other cases. `first_pass_rounds_by_case` records
both arms' first passing rounds for every included case, with `null` for an
arm that exhausted the budget without a pass. Exclusions remain separate.
For cases that pass in both arms,
`first_pass_comparison` lists which arm passed in an earlier round or
whether both passed in the same round. `scored_attempts` totals the rounds
used in each arm: through the first pass for successful cases, or the full
budget for cases without a pass. It excludes paired exclusions and does not
count tooling retries or measure model calls. Each round also reports its
own `scored_attempts` for cases still active at the start of that round,
not a cumulative count. `new_passes` counts cases that first passed in that
round in each arm. `scored_attempts_by_seed_error` splits the attempts
by the initial error code. `seed_error_counts` gives the total number of
included cases for each initial error code. When pairs are excluded,
`excluded_seed_error_counts` shows which initial errors lost cases without
adding those cases to the scored denominators. Each round's `passed_by_seed_error`
gives cumulative passes for both arms within those groups.
`new_passes_by_seed_error` counts only first passes in that round, including
zero counts for groups with no new passes.
`paired_by_seed_error` breaks each group down into both, neither, JSON-only,
and short-only passes by round. The grouping
uses the frozen seed codes (or the current manifest without `--trial`),
not errors produced by model repairs. When present, frozen seed codes
must agree with the archived prompt diagnostics. Older archives without
codes omit all seed-code breakdowns.
Frozen summaries copy the recorded corpus revision, compiler digest, and
non-secret model settings when available into `recorded_trial_provenance`.
This is metadata from the archive, not verification of the model settings
used at runtime. The summary does not execute candidates or verify which
prompts a model saw.

## Targets

| Milestone | Target |
|---|---|
| v0.09 | harness and translator ready; baseline recorded for the project's local open-weight models |
| v0.2 | agent-loop pass@1 ≥ 80% of the same model's Rust pass@1 |
| 0.9 (broader adoption milestone) | agent-loop pass@1 ≥ 95% of Rust; zero-shot ≥ 85% of Rust; core spec ≤ 30k tokens |

## Running

```sh
git clone https://github.com/nuprl/MultiPL-E /tmp/MultiPL-E
python3 tools/llm_eval/build_prompts.py --multipl-e /tmp/MultiPL-E --out /tmp/he
python3 tools/llm_eval/run_eval.py --profile PROFILE.json --prompts /tmp/he \
    --lang and --condition agent --samples 3 --out OUT/and --andlang STAGE2
python3 tools/llm_eval/run_eval.py --profile PROFILE.json --prompts /tmp/he \
    --lang rs --condition agent --samples 3 --out OUT/rs
python3 tools/llm_eval/summarize.py --and OUT/and --rs OUT/rs --json OUT/summary.json
```

`PROFILE.json` is an llxprt profile for an OpenAI-compatible endpoint:
its base URL, model, key and sampling parameters. MultiPL-E's license
forbids using its contents as training data, so the generated prompts
are not committed. The runner resumes an interrupted run.

## How results feed back

- A rule that causes a large share of first-attempt failures triggers a
  review: better diagnostic, a machine-applicable fix, a clearer spec
  paragraph, or a syntax change before 1.0.
- Results are stored in `evals/results/<version>/llm/` with model names and
  dates.
