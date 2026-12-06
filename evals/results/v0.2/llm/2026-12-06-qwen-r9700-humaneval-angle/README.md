# HumanEval, Andlang, `[]` against `<>` for generics (#6, 2026-12-06)

Zero-shot answers to the 154 problems, three samples each, from the same
model and settings as
[the reference run](../../../v0.1/llm/2026-12-06-qwen-r9700-humaneval-reference/README.md),
in two arms that differ only in how generic arguments are written:

- **brackets**: the core reference and the problems as they are
  (`List[i64]`);
- **angles**: the same reference and problems with generic brackets
  rewritten by `convert.py` (`List<i64>`); `language-angle.md.gz` is the
  exact system message.

Both arms were built and run by one compiler, the prototype on the
`proto/angle-brackets` branch (30b5e6ea), which reads `<>` when
`ANDLANG_ANGLE` is set and is otherwise the compiler on main.

`samples-*.jsonl.gz` hold the answers and results, `config-*.json` the
settings, `summary.json` the comparison. The report is
[`docs/design/angle-brackets.md`](../../../../../docs/design/angle-brackets.md#the-llm-ab).

The answers are independent samples at temperature 1.0, so the arms
differ by sampling as well as by notation. As a check on the compiler,
every answer was also rewritten into the other notation and run again:
all 924 gave the same result.

The answers contain MultiPL-E's problem text, whose license forbids
using it as training data.
