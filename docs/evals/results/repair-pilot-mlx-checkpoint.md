# Repair pilot: local MLX checkpoint

This is a partial execution of the [paired repair pilot](../llm.md), not a
baseline or a comparison result for the full corpus. All 50 case pairs passed
preflight and were frozen; one pair was attempted in both arms.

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

Each response was reviewed and scored without extracting code from prose or
Markdown. The JSON arm returned prose summarizing the language reference.
The short-text arm returned explanatory prose with a fenced repair. All six
responses failed the compiler check; none reached the behavior check. There
were no tooling errors. The remaining 49 pairs are unrun, not failed or
excluded, so no full-corpus summary was generated.

The local archive under `.llxprt/repair-trial-25fcdcd1/` holds the frozen
prompt exports, settings, and the six responses, feedback streams, and
scorer statuses. It is not included in the repository.
