# HumanEval, Andlang, after the core reference fixes (2026-12-06)

The Andlang arm of [the v0.1 run](../2026-12-05-qwen-r9700-humaneval/README.md)
repeated with the core reference at 01ed7ae2, which documents the loop
body rule, the `char` and integer methods, `as!` for lengths, and
stage0's limits on `as?` and string pieces. Same problems, model,
settings and three samples per problem; Andlang built by stage2 at
681aa728. `summary.json` compares it with the v0.1 run's Rust samples
(Rust does not use the reference). The report is
[`docs/evals/results/v0.1.md`](../../../../../docs/evals/results/v0.1.md#after-the-core-reference-fixes).

The answers contain MultiPL-E's problem text, whose license forbids
using it as training data.
