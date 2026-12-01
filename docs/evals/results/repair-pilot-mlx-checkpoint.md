# Repair pilot: local MLX checkpoint

All 50 cases in the [paired repair pilot](../llm.md) were attempted in both
arms. Twelve pairs completed all three rounds; 38 were excluded because a
retry exceeded the pinned model's 8,192-token context limit. No pairs remain
unrun.

| Round | Included pairs | JSON cumulative passes | Short-text cumulative passes |
|---|---:|---:|---:|
| 1 | 12 | 0 | 0 |
| 2 | 12 | 0 | 0 |
| 3 | 12 | 0 | 0 |

The final difference was 0 percentage points among the 12 included pairs.
That is not evidence that the formats perform equally: neither arm produced
any passing repairs, and 38 of 50 pairs (76%) were excluded. The JSON prompt
triggered 37 exclusions (21 in round two, 16 in round three), and the
short-text prompt triggered one in round three. These counts identify the
first over-limit prompt encountered, not whether the other prompt would fit.

- Corpus revision: `4485da51f91ba914ac72c803cf4516bc0c343410`
- Frozen `trial.json` SHA-256: `25fcdcd164f1dfaaf0b8b7e789da0761f0f5f72546ee842b0a2e3007738fad91`
- Stage0 executable SHA-256: `a4ef976322bb6fff1d8a5feebfea746f38ad64ce7459e0dda6e60198fbe7fefc`
- Offline runner: MLX-LM 0.31.1 with MLX 0.31.1, using the cached
  `HuggingFaceTB/SmolLM2-1.7B-Instruct` snapshot at
  `31b70e2e869a7173562077fd711b654946d38674`.
- Decoding: temperature 0, top-p 1, top-k 0, min-p 0, seed 42, at most
  512 output tokens, XTC probability and threshold 0, and one minimum
  token to keep. Each arm used the snapshot's chat template. Retries retained
  the arm's own conversation and added only the scorer's feedback as the
  next user message.

| Case | JSON, rounds 1–3 | Short text, rounds 1–3 |
|---|---|---|
| `unknown-print-function` | Fail, fail, fail | Fail, fail, fail |
| `wrong-call-argument-type` | Fail, fail, not scored | Fail, fail, not scored |
| `wrong-exit-status-type` | Fail, fail, fail | Fail, fail, fail |
| `mutation-before-last-view-use` | Fail, fail, not scored | Fail, fail, not scored |
| `nonexhaustive-range-match` | Fail, fail, not scored | Fail, fail, not scored |
| `read-moved-field-without-refill` | Fail, not scored, not scored | Fail, not scored, not scored |
| `immutable-string-mutation` | Fail, fail, fail | Fail, fail, fail |
| `extra-generic-argument` | Fail, not scored, not scored | Fail, not scored, not scored |
| `missing-call-parenthesis` | Fail, fail, not scored | Fail, fail, not scored |
| `mutation-before-deferred-view-read` | Fail, fail, not scored | Fail, fail, not scored |
| `missing-result-propagation` | Fail, not scored, not scored | Fail, not scored, not scored |
| `extra-closure-parameter` | Fail, not scored, not scored | Fail, not scored, not scored |
| `mutation-during-split-preparation` | Fail, not scored, not scored | Fail, not scored, not scored |
| `mutation-during-match-result-cleanup` | Fail, fail, fail | Fail, fail, fail |
| `return-view-of-local-copy` | Fail, fail, not scored | Fail, fail, not scored |
| `option-propagation-in-unit-main` | Fail, not scored, not scored | Fail, not scored, not scored |
| `mutable-return-from-shared-parameter` | Fail, fail, not scored | Fail, fail, not scored |
| `assignment-before-projected-view-use` | Fail, fail, not scored | Fail, fail, not scored |
| `borrow-of-temporary-formatted-number` | Fail, fail, fail | Fail, fail, fail |
| `mutable-field-borrow-from-const-owner` | Fail, fail, not scored | Fail, fail, not scored |
| `panic-message-payload-type` | Fail, fail, not scored | Fail, fail, not scored |
| `unknown-leading-trim-method` | Fail, not scored, not scored | Fail, not scored, not scored |
| `invalid-format-in-deferred-expect-message` | Fail, not scored, not scored | Fail, not scored, not scored |
| `uninitialized-loop-accumulator` | Fail, fail, fail | Fail, fail, fail |
| `missing-field-in-struct-update-base` | Fail, fail, not scored | Fail, fail, not scored |
| `missing-mut-marker-for-array-field` | Fail, fail, fail | Fail, fail, fail |
| `missing-partialord-bound` | Fail, not scored, not scored | Fail, not scored, not scored |
| `empty-inclusive-match-range` | Fail, fail, fail | Fail, fail, fail |
| `missing-field-in-variant-pattern` | Fail, not scored, not scored | Fail, not scored, not scored |
| `lossy-enum-tag-cast` | Fail, fail, not scored | Fail, fail, not scored |
| `float-literal-in-integer-pattern` | Fail, not scored, not scored | Fail, not scored, not scored |
| `value-on-labeled-for-break` | Fail, not scored, not scored | Fail, not scored, not scored |
| `wrong-explicit-generic-array-length` | Fail, not scored, not scored | Fail, not scored, not scored |
| `missing-scoped-on-borrowing-struct` | Fail, fail, fail | Fail, fail, fail |
| `wrong-result-unwrap-or-fallback-type` | Fail, not scored, not scored | Fail, not scored, not scored |
| `integer-countdown-condition` | Fail, fail, fail | Fail, fail, fail |
| `missing-power-search-break-value` | Fail, not scored, not scored | Fail, not scored, not scored |
| `out-of-range-tuple-field` | Fail, not scored, not scored | Fail, not scored, not scored |
| `boolean-last-array-index` | Fail, not scored, not scored | Fail, not scored, not scored |
| `insufficient-bound-for-generic-cmp` | Fail, not scored, not scored | Fail, not scored, not scored |
| `wrong-type-for-generic-default` | Fail, not scored, not scored | Fail, not scored, not scored |
| `duplicate-field-in-struct-update` | Fail, fail, not scored | Fail, fail, not scored |
| `total-order-derive-on-float-enum` | Fail, fail, fail | Fail, fail, fail |
| `wrong-box-constructor-element-type` | Fail, fail, not scored | Fail, fail, not scored |
| `shared-box-payload-update` | Fail, fail, not scored | Fail, fail, not scored |
| `nonempty-repeat-of-local-borrow` | Fail, fail, fail | Fail, fail, fail |
| `duplicate-enum-discriminant` | Fail, fail, not scored | Fail, fail, not scored |
| `partial-move-from-struct-with-drop` | Fail, not scored, not scored | Fail, not scored, not scored |
| `immutable-range-bound-updated-in-loop` | Fail, fail, not scored | Fail, fail, not scored |
| `hex-format-on-string-prefix` | Fail, not scored, not scored | Fail, not scored, not scored |

Responses were reviewed before scoring, and no code was extracted from prose
or Markdown. All 182 scored replies (91 per arm, including attempts before
exclusion) failed the compiler check; none reached the behavior check.
On `unknown-print-function`, the JSON arm summarized
the language reference, while the short-text arm returned explanatory prose
with a fenced repair. For `wrong-exit-status-type`, all six replies had
backticks in prose or Markdown that the compiler rejected with `E0203`.
All six `immutable-string-mutation` replies likewise produced `E0203`
for backticks in the raw responses, as did all six
`mutation-during-match-result-cleanup` replies. For
`borrow-of-temporary-formatted-number`, the first reported error was
`E0203` (unexpected backtick) in every JSON round and `E0107`
(unterminated character literal) in every short-text round.

For `wrong-call-argument-type`, the short-text arm's third-round input was
10,073 tokens, above the snapshot's 8,192-token context limit. Neither
third-round reply was scored. The pair is excluded in both arms rather than
truncating the history or counting the runner limitation as a repair failure.
For `mutation-before-last-view-use`, the JSON arm's third-round input was
9,526 tokens. The context guard stopped generation before either
third-round reply was produced. This pair is also excluded in both arms.

For `nonexhaustive-range-match`, the JSON arm's third-round input was
10,940 tokens. The context guard again stopped generation before either
third-round reply was produced, so the pair is excluded in both arms.

For `read-moved-field-without-refill`, the JSON arm's second-round input
reached 9,283 tokens. Neither arm generated a second-round reply, so the
pair was excluded before round three.

For `extra-generic-argument`, the JSON arm's second-round input reached
8,968 tokens. The context guard stopped generation before either
second-round reply was produced, so the pair is excluded in both arms.

For `missing-call-parenthesis`, the JSON arm's third-round input reached
12,374 tokens. The context guard stopped generation before either
third-round reply was produced, so the pair is excluded in both arms.

For `mutation-before-deferred-view-read`, the JSON arm's third-round input
reached 9,898 tokens. Neither arm generated a third-round reply, and the
pair is excluded from both arms.

For `missing-result-propagation`, the JSON arm's second-round input reached
13,032 tokens. Neither second-round reply was generated, so the pair is
excluded from both arms.

For `extra-closure-parameter`, the JSON arm's second-round input reached
8,472 tokens. Neither second-round reply was generated, so the pair is
excluded from both arms.

For `mutation-during-split-preparation`, the JSON arm's second-round
input reached 9,694 tokens. Neither second-round reply was generated, so
the pair is excluded from both arms.

For `return-view-of-local-copy`, the round-three JSON input reached
8,388 tokens. The context guard stopped generation before either
third-round reply was produced, and the pair was excluded from both arms.

For `option-propagation-in-unit-main`, the round-two JSON input reached
8,620 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `mutable-return-from-shared-parameter`, the round-three JSON input
reached 8,945 tokens, exceeding the 8,192-token context limit. Neither
third-round reply was generated or scored, so the pair was excluded
from both arms.

For `assignment-before-projected-view-use`, the round-three JSON input
reached 9,280 tokens, exceeding the 8,192-token context limit. Neither
third-round reply was generated or scored, so the pair was excluded
from both arms.

For `mutable-field-borrow-from-const-owner`, the round-three JSON input
reached 8,479 tokens, exceeding the 8,192-token context limit. Neither
third-round reply was generated or scored, so the pair was excluded
from both arms.

For `panic-message-payload-type`, the round-three JSON input reached
10,303 tokens, exceeding the 8,192-token context limit. Neither third-round
reply was generated or scored, so the pair was excluded from both arms.

For `unknown-leading-trim-method`, the round-two JSON input reached
8,722 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `invalid-format-in-deferred-expect-message`, the round-two
JSON input reached 9,816 tokens, exceeding the 8,192-token context limit.
Neither second-round reply was generated or scored, so the pair was
excluded from both arms.

For `missing-field-in-struct-update-base`, the round-three JSON input
reached 19,717 tokens, exceeding the 8,192-token context limit. Neither
third-round reply was generated or scored, so the pair was excluded
from both arms.

For `missing-partialord-bound`, the round-two JSON input reached 8,360 tokens,
exceeding the 8,192-token context limit. Neither second-round reply was
generated or scored, so the pair was excluded from both arms.

For `missing-field-in-variant-pattern`, the round-two JSON input reached
8,524 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `lossy-enum-tag-cast`, the round-three JSON input reached 8,450 tokens,
exceeding the 8,192-token context limit. Neither third-round reply was
generated or scored, so the pair was excluded from both arms.

For `float-literal-in-integer-pattern`, the round-two JSON input reached
9,925 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `value-on-labeled-for-break`, the round-two JSON input reached 8,560
tokens, exceeding the 8,192-token context limit. Neither second-round reply
was generated or scored, so the pair was excluded from both arms.

For `wrong-explicit-generic-array-length`, the round-two JSON input
reached 9,290 tokens, exceeding the 8,192-token context limit. Neither
second-round reply was generated or scored, so the pair was excluded
from both arms.

For `wrong-result-unwrap-or-fallback-type`, the round-two JSON input
reached 10,254 tokens, exceeding the 8,192-token context limit. Neither
second-round reply was generated or scored, so the pair was excluded
from both arms.

For `missing-power-search-break-value`, the round-two JSON input reached
8,658 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `out-of-range-tuple-field`, the round-two JSON input reached 8,895 tokens,
exceeding the 8,192-token context limit. Neither second-round reply was
generated or scored, so the pair was excluded from both arms.

For `boolean-last-array-index`, the round-two JSON input reached 9,859
tokens, exceeding the 8,192-token context limit. Neither second-round reply
was generated or scored, so the pair was excluded from both arms.

For `insufficient-bound-for-generic-cmp`, the round-two JSON input reached
9,165 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `wrong-type-for-generic-default`, the round-two JSON input reached 8,262
tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `duplicate-field-in-struct-update`, the round-three JSON input reached
8,922 tokens, exceeding the 8,192-token context limit. Neither third-round
reply was generated or scored, so the pair was excluded from both arms.

For `wrong-box-constructor-element-type`, the round-three JSON input reached
10,896 tokens, exceeding the 8,192-token context limit. Neither third-round
reply was generated or scored, so the pair was excluded from both arms.

For `shared-box-payload-update`, the round-three JSON input reached 19,736
tokens, exceeding the 8,192-token context limit. Neither third-round reply
was generated or scored, so the pair was excluded from both arms.

For `duplicate-enum-discriminant`, the round-three JSON input reached 8,362
tokens, exceeding the 8,192-token context limit. Neither third-round reply
was generated or scored, so the pair was excluded from both arms.

For `partial-move-from-struct-with-drop`, the round-two JSON input reached
10,524 tokens, exceeding the 8,192-token context limit. Neither second-round
reply was generated or scored, so the pair was excluded from both arms.

For `immutable-range-bound-updated-in-loop`, the round-three JSON input
reached 8,253 tokens, exceeding the 8,192-token context limit. Neither
third-round reply was generated or scored, so the pair was excluded
from both arms.

For `hex-format-on-string-prefix`, the round-two JSON prompt reached 13,915
tokens, so neither second-round reply was generated or scored and the pair
was excluded from both arms.

The validated summary counts 36 scored attempts per arm for the 12 included
pairs. Attempts made before a paired exclusion are retained in the raw
archive but do not enter the comparison denominators.

The local archive under `.llxprt/repair-trial-25fcdcd1/` holds the frozen
prompt exports, settings, responses, feedback streams, scorer statuses, and
the paired exclusion records, `json-outcomes.jsonl`, `short-outcomes.jsonl`,
and the validated `summary.json`. The archive is not included in the repository.
