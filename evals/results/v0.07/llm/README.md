# Repair pilot smoke results

One first-round attempt per format for each of the 50 original prompts.
Each link points to the archived candidate; the corresponding batch report
in that directory records the prompt hashes and run configuration.

| Case | JSON candidate | Short-text candidate | Compiler check (both) | Behavior (both) |
|---|---|---|---|---|
| `unknown-print-function` | [source](2026-12-01-repair-smoke-5/unknown-print-function.and) | [source](2026-12-01-repair-smoke-5/unknown-print-function.and) | Pass | Pass |
| `wrong-call-argument-type` | [source](2026-12-01-repair-smoke-4/wrong-call-argument-type.and) | [source](2026-12-01-repair-smoke-4/wrong-call-argument-type.and) | Pass | Pass |
| `wrong-exit-status-type` | [source](2026-12-01-repair-smoke-5/wrong-exit-status-type.and) | [source](2026-12-01-repair-smoke-5/wrong-exit-status-type.and) | Pass | Fail |
| `mutation-before-last-view-use` | [source](2026-12-01-repair-smoke-5/mutation-before-last-view-use.and) | [source](2026-12-01-repair-smoke-5/mutation-before-last-view-use.and) | Pass | Pass |
| `nonexhaustive-range-match` | [source](2026-12-01-repair-smoke-2/nonexhaustive-range-match-json.and) | [source](2026-12-01-repair-smoke-2/nonexhaustive-range-match-short.and) | Pass | Pass |
| `read-moved-field-without-refill` | [source](2026-12-01-repair-smoke-2/read-moved-field-without-refill-json.and) | [source](2026-12-01-repair-smoke-2/read-moved-field-without-refill-short.and) | Pass | Fail |
| `immutable-string-mutation` | [source](2026-12-01-repair-smoke-3/immutable-string-mutation.and) | [source](2026-12-01-repair-smoke-3/immutable-string-mutation.and) | Pass | Pass |
| `extra-generic-argument` | [source](2026-12-01-repair-smoke-3/extra-generic-argument.and) | [source](2026-12-01-repair-smoke-3/extra-generic-argument.and) | Pass | Pass |
| `missing-call-parenthesis` | [source](2026-12-01-repair-smoke-4/missing-call-parenthesis-json.and) | [source](2026-12-01-repair-smoke-4/missing-call-parenthesis-short.json) | Pass | Pass |
| `mutation-before-deferred-view-read` | [source](2026-12-01-repair-smoke/json.and) | [source](2026-12-01-repair-smoke/short.and) | Pass | Pass |
| `missing-result-propagation` | [source](2026-12-01-repair-smoke-6/missing-result-propagation.and) | [source](2026-12-01-repair-smoke-6/missing-result-propagation.and) | Pass | Pass |
| `extra-closure-parameter` | [source](2026-12-01-repair-smoke-6/extra-closure-parameter-json.and) | [source](2026-12-01-repair-smoke-6/extra-closure-parameter-short.and) | Pass | Pass |
| `mutation-during-split-preparation` | [source](2026-12-01-split-repair-smoke/candidate.and) | [source](2026-12-01-split-repair-smoke/candidate.and) | Pass | Pass |
| `mutation-during-match-result-cleanup` | [source](2026-12-01-match-result-smoke/candidate.and) | [source](2026-12-01-match-result-smoke/candidate.and) | Pass | Pass |
| `return-view-of-local-copy` | [source](2026-12-01-return-view-smoke/candidate.and) | [source](2026-12-01-return-view-smoke/candidate.and) | Pass | Pass |
| `option-propagation-in-unit-main` | [source](2026-12-01-option-unit-smoke/json.and) | [source](2026-12-01-option-unit-smoke/short.and) | Pass | Pass |
| `mutable-return-from-shared-parameter` | [source](2026-12-01-mutable-return-smoke/candidate.and) | [source](2026-12-01-mutable-return-smoke/candidate.and) | Pass | Pass |
| `assignment-before-projected-view-use` | [source](2026-12-01-projected-assignment-smoke/json.and) | [source](2026-12-01-projected-assignment-smoke/short.and) | Pass | Pass |
| `borrow-of-temporary-formatted-number` | [source](2026-12-01-temporary-view-smoke/candidate.and) | [source](2026-12-01-temporary-view-smoke/candidate.and) | Pass | Pass |
| `mutable-field-borrow-from-const-owner` | [source](2026-12-01-const-owner-smoke/candidate.json) | [source](2026-12-01-const-owner-smoke/candidate.json) | Pass | Pass |
| `panic-message-payload-type` | [source](2026-12-01-panic-message-smoke/candidate.and) | [source](2026-12-01-panic-message-smoke/candidate.and) | Pass | Pass |
| `unknown-leading-trim-method` | [source](2026-12-01-leading-trim-smoke/candidate.json) | [source](2026-12-01-leading-trim-smoke/candidate.json) | Pass | Pass |
| `invalid-format-in-deferred-expect-message` | [source](2026-12-01-expect-interp-smoke/candidate.and) | [source](2026-12-01-expect-interp-smoke/candidate.and) | Pass | Fail |
| `uninitialized-loop-accumulator` | [source](2026-12-01-loop-accumulator-smoke/candidate.and) | [source](2026-12-01-loop-accumulator-smoke/candidate.and) | Pass | Pass |
| `missing-field-in-struct-update-base` | [source](2026-12-01-struct-base-smoke/candidate.and) | [source](2026-12-01-struct-base-smoke/candidate.and) | Pass | Pass |
| `missing-mut-marker-for-array-field` | [source](2026-12-01-mut-marker-smoke/candidate.and) | [source](2026-12-01-mut-marker-smoke/candidate.and) | Pass | Pass |
| `missing-partialord-bound` | [source](2026-12-01-partialord-smoke/candidate.and) | [source](2026-12-01-partialord-smoke/candidate.and) | Pass | Pass |
| `empty-inclusive-match-range` | [source](2026-12-01-empty-range-smoke/candidate.and) | [source](2026-12-01-empty-range-smoke/candidate.and) | Pass | Pass |
| `missing-field-in-variant-pattern` | [source](2026-12-01-variant-pattern-smoke/candidate.and) | [source](2026-12-01-variant-pattern-smoke/candidate.and) | Pass | Pass |
| `lossy-enum-tag-cast` | [source](2026-12-01-enum-cast-smoke/json.and) | [source](2026-12-01-enum-cast-smoke/short.and) | Pass | Pass |
| `float-literal-in-integer-pattern` | [source](2026-12-01-float-pattern-smoke/candidate.and) | [source](2026-12-01-float-pattern-smoke/candidate.and) | Pass | Pass |
| `value-on-labeled-for-break` | [source](2026-12-01-labeled-break-smoke/candidate.and) | [source](2026-12-01-labeled-break-smoke/candidate.and) | Pass | Pass |
| `wrong-explicit-generic-array-length` | [source](2026-12-01-array-length-smoke/candidate.and) | [source](2026-12-01-array-length-smoke/candidate.and) | Pass | Pass |
| `missing-scoped-on-borrowing-struct` | [source](2026-12-01-scoped-struct-smoke/candidate.and) | [source](2026-12-01-scoped-struct-smoke/candidate.and) | Pass | Pass |
| `wrong-result-unwrap-or-fallback-type` | [source](2026-12-01-result-fallback-smoke/candidate.and) | [source](2026-12-01-result-fallback-smoke/candidate.and) | Pass | Pass |
| `integer-countdown-condition` | [source](2026-12-01-countdown-smoke/candidate.and) | [source](2026-12-01-countdown-smoke/candidate.and) | Pass | Pass |
| `missing-power-search-break-value` | [source](2026-12-01-power-search-smoke/candidate.and) | [source](2026-12-01-power-search-smoke/candidate.and) | Pass | Pass |
| `out-of-range-tuple-field` | [source](2026-12-01-tuple-projection-smoke/candidate.json) | [source](2026-12-01-tuple-projection-smoke/candidate.json) | Pass | Pass |
| `boolean-last-array-index` | [source](2026-12-01-boolean-index-smoke/json-candidate.json) | [source](2026-12-01-boolean-index-smoke/short.and) | Pass | Pass |
| `insufficient-bound-for-generic-cmp` | [source](2026-12-01-generic-cmp-smoke/candidate.and) | [source](2026-12-01-generic-cmp-smoke/candidate.and) | Pass | Pass |
| `wrong-type-for-generic-default` | [source](2026-12-01-generic-default-smoke/candidate.and) | [source](2026-12-01-generic-default-smoke/candidate.and) | Pass | Pass |
| `duplicate-field-in-struct-update` | [source](2026-12-01-duplicate-field-smoke/candidate.and) | [source](2026-12-01-duplicate-field-smoke/candidate.and) | Pass | Pass |
| `total-order-derive-on-float-enum` | [source](2026-12-01-float-derive-smoke/candidate.json) | [source](2026-12-01-float-derive-smoke/candidate.json) | Pass | Pass |
| `wrong-box-constructor-element-type` | [source](2026-12-01-box-type-smoke/candidate.and) | [source](2026-12-01-box-type-smoke/candidate.and) | Pass | Pass |
| `shared-box-payload-update` | [source](2026-12-01-box-payload-smoke/json.and) | [source](2026-12-01-box-payload-smoke/short.and) | Fail | Not run |
| `nonempty-repeat-of-local-borrow` | [source](2026-12-01-empty-repeat-smoke/candidate.and) | [source](2026-12-01-empty-repeat-smoke/candidate.and) | Pass | Pass |
| `duplicate-enum-discriminant` | [source](2026-12-01-enum-tag-smoke/candidate.and) | [source](2026-12-01-enum-tag-smoke/candidate.and) | Pass | Pass |
| `partial-move-from-struct-with-drop` | [source](2026-12-01-partial-move-smoke/candidate.and) | [source](2026-12-01-partial-move-smoke/candidate.and) | Pass | Pass |
| `immutable-range-bound-updated-in-loop` | [source](2026-12-01-range-bound-smoke/candidate.and) | [source](2026-12-01-range-bound-smoke/candidate.and) | Pass | Pass |
| `hex-format-on-string-prefix` | [source](2026-12-01-string-precision-smoke/candidate.and) | [source](2026-12-01-string-precision-smoke/candidate.and) | Pass | Pass |

Each format passed `andlang check` on **49/50**, and **46/50** cases passed
both compiler and behavior checks. Neither Box payload candidate compiled,
so behavior execution was skipped for that case.
Both arms failed the underspecified refill and exit-status cases, as well
as the [deferred interpolation case](2026-12-01-expect-interp-smoke/README.md),
where removing the format specifier changed evaluation timing. These smoke
results do not establish a format advantage: provider model revision and
sampling settings were not exposed, and the planned three-round comparison
was not run.

## Rechecks with clarified requirements

These were fresh first-round attempts with revised prompts, not retries.
They are not counted in the original-prompt totals.

| Case | JSON candidate | Short-text candidate | Compiler check (both) | Behavior (both) |
|---|---|---|---|---|
| `read-moved-field-without-refill` | [source](2026-12-01-refill-recheck/candidate.and) | [source](2026-12-01-refill-recheck/candidate.and) | Pass | Pass |
| `wrong-exit-status-type` | [source](2026-12-01-exit-recheck/json.and) | [source](2026-12-01-exit-recheck/short.and) | Pass | Pass |
| `invalid-format-in-deferred-expect-message` | [source](2026-12-01-expect-order-recheck/json.and) | [source](2026-12-01-expect-order-recheck/short.and) | Pass | Pass |

## Archive replay

The [full replay](replay-50.json) reproduced all 100 original arm outcomes
and all six clarified recheck outcomes with the recorded stage0 binary and
the current scoring oracle. The record pins the archive revision, manifest
and compiler hashes, and the source hash of each candidate. For candidates
archived as JSON, the source hash covers the decoded `source` field. No
model calls were made, and the replay is not a three-round trial.

An earlier replay of the first 15 cases and first two clarified rechecks
was recorded in `6aa1be3`.
