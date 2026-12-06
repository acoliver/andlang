# HumanEval, Andlang, the discarded final value (D024, 2026-12-06)

Zero-shot answers to the 154 problems (three samples each) from the same
model, settings and core reference as
[the reference run](../../../v0.1/llm/2026-12-06-qwen-r9700-humaneval-reference/README.md),
built and tested twice: by stage0, which keeps the v0.09 rule that a
`()` block cannot end in a value, and by the self-hosted compiler at
232f1d75, which discards it (D024, #5). Only the compiler differs, so
the difference is the rule's. `samples-and.jsonl.gz` holds the answers
and the self-hosted results; `summary.json` the paired comparison. The
report is
[`docs/evals/results/v0.1.md`](../../../../../docs/evals/results/v0.1.md#the-discarded-final-value-d024).

The answers contain MultiPL-E's problem text, whose license forbids
using it as training data.
