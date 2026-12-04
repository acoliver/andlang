# Repair pilot: Llama 3.1 8B, local (tooling smoke test)

This run exercised the [paired repair pilot](../llm.md) end to end with a
larger local model than the [SmolLM2 checkpoint](repair-pilot-mlx-checkpoint.md).
It is **not** the v0.09 LLM baseline, and it does not say how well models
write Andlang:

- The repair pilot has no Rust arm. The eval's question is how far a model's
  Andlang results fall behind the same model's Rust results; without the
  Rust number, a low Andlang score cannot be told apart from a model that
  is weak at the task in any language.
- It is one small open-weight model. The baseline calls for at least two
  frontier models and one open-weight model on the MultiPL-E benchmarks,
  whose Andlang translator does not exist yet.
- Most of its result measures reply formatting, not repairs (below).

## Setup

- Corpus revision: `6468b1e10c3174a097888cd159cfeb8f57a8c8f2`
- Frozen `trial.json` SHA-256: `b3b7d8f3855ae74d84c287cff84f513514f0a50aad4f10aa286166159486c410`
- Stage0 executable SHA-256: `fd7d6cafb8cd86e91786c7b92b8208d1a7037c120e5573539c8ca4d7cdbf71bd`
- Offline runner: MLX-LM 0.31.1 with MLX 0.31.1, using the cached
  `meta-llama/Llama-3.1-8B-Instruct` snapshot at
  `0e9e39f249a16976918f6564b8830bc894c89659` (128k-token context, so no
  case was excluded for length, unlike the SmolLM2 run).
- Decoding: temperature 0, top-p 1, top-k 0, min-p 0, seed 42, at most
  1,024 output tokens, XTC off. Each arm used the snapshot's chat template;
  retries kept the arm's conversation and added only the scorer's feedback.
- As in the SmolLM2 checkpoint, replies were scored exactly as written: no
  code was extracted from prose or Markdown.

## Result under the frozen protocol

One case, `wrong-result-unwrap-or-fallback-type`, is excluded from both arms:
a JSON-arm round-3 candidate crashed the pinned stage0, a tooling failure
rather than a repair outcome. The crash (a generic call specialized for an
uninferred type after an unknown name) is fixed in bff44a9, with a
compile-fail fixture.

| Round | Included pairs | JSON cumulative passes | Short-text cumulative passes |
|---|---:|---:|---:|
| 1 | 49 | 0 | 0 |
| 2 | 49 | 0 | 0 |
| 3 | 49 | 7 | 0 |

The 14-point difference is an artifact. 288 of the 300 replies were wrapped
in a Markdown code fence, which is not Andlang, so they failed at the first
character. Every reply in rounds 1 and 2 of both arms was fenced. In round
3, 12 JSON-arm replies dropped the fence after two rounds of
`unexpected character` diagnostics pointing at the backticks, and 7 of those
passed. No short-arm reply dropped it.

## Secondary analysis: round 1 without the fence

Post hoc, and outside the frozen protocol: each round-1 reply was rescored
with one surrounding fence removed, using the same pinned compiler and
scorer. Round 1 is the only round whose prompt does not depend on earlier
replies. Two cases are left out of both arms: the crash case above, and
`wrong-exit-status-type`, whose candidates use `std.process` and are not
executed without review.

| Arm | Cases | Pass check and behavior | Pass `check` |
|---|---:|---:|---:|
| JSON diagnostics | 48 | 17 (35%) | 21 |
| Short text | 48 | 11 (23%) | 17 |

So the model repairs about a quarter to a third of the seeded errors on its
first attempt once the fence is ignored. That number has no reference point
without a Rust baseline, and with 48 cases the arm difference is not
significant.

## What to change before the next run

- Score the code in a single fenced block when a reply has one, and freeze
  that rule in the protocol, so that formatting is not measured as repair
  skill.
- Add the Rust arm (the same problems, same model) and the MultiPL-E
  translator before recording a baseline, as [`../llm.md`](../llm.md)
  requires.
