# HumanEval, Andlang and Rust, local Qwen 4 (2026-12-05)

The v0.1 LLM eval; the report is
[`docs/evals/results/v0.1.md`](../../../../../docs/evals/results/v0.1.md#llm-eval)
and the method [`docs/evals/llm.md`](../../../../../docs/evals/llm.md).

- Problems: MultiPL-E commit 5d60ac0, HumanEval, built by
  `tools/llm_eval/build_prompts.py` (154 Andlang, 155 Rust; 154 shared).
- Model: `qwen-r9700` (Qwen 4 mixture of experts) on a local
  OpenAI-compatible endpoint, llxprt profile `qwen4-r9700-degima`.
  Sampling in `config-and.json` and `config-rs.json`.
- Condition: agent loop with up to 3 rounds of compiler feedback; each
  sample's first answer is also scored as the zero-shot answer.
- Three samples per problem. Andlang built by stage2 at 1a405c58 (the
  first round, and the start of the second, by stage2 at 4c6e5003).

Files:

- `samples-and.jsonl.gz`, `samples-rs.jsonl.gz`: one line per sample:
  the final answer (`code`), whether it compiled and passed, the first
  answer's result (`first_passed`, `first_compiled`), the error codes per
  round, the first answer's diagnostics (rounds 2 and 3 only), token
  usage and time.
- `summary.json`: `tools/llm_eval/summarize.py` over both.

The answers contain MultiPL-E's problem text, whose license forbids
using it as training data.
