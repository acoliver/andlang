# `<>` generics prototype (#6)

Not for main. The self-hosted compiler on this branch reads generic
arguments and parameters as `<...>` when `ANDLANG_ANGLE` is set; without
it, it is the compiler on main (same `ir` for every program), plus
`ANDLANG_MARK_GENERICS`, which prints the offset of every bracket the
parser or checker treats as generic arguments.

- `angle_convert.py`: builds the bracket-mode marks for every corpus
  program and the compiler, and writes a mirror tree under `/tmp/angle`
  with those brackets rewritten to `<>`.
- `angle_compare.py`: compares `ir` (and diagnostics) of each program in
  bracket mode with the converted program in angle mode.

The result is in `docs/design/angle-brackets.md` on main.
