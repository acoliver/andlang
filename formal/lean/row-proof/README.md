# Reproduce the map_enum_key_format proof sources (#268)

Use this directory with checkout `e4fb87e982c1bce97f97c6607228ff0be5132973` and an existing g38 rendering. The [generator](build.py) checks every module against the [reference hashes](sources.sha256) before creating a scratch directory. This checks byte identity. Lean elaboration and kernel replay require a separate run.

## Python-only reproduction

Use Python 3.10 or later with `-B`. Set `TMPDIR`, `TMP` and `TEMP` to the same existing scratch parent. Set `CHECKOUT` to the checkout root and `G38` to the directory containing `runOgOc_map_enum_key_format.lean`. Use absolute paths. The `map-rows` directory must not exist. Run this Python block from any directory:

```python
import os

tmp = os.environ['TMPDIR']
os.environ.update(TMPDIR=tmp, TMP=tmp, TEMP=tmp)
from pathlib import Path
import subprocess
import sys

kit = Path(os.environ['CHECKOUT']) / 'formal/lean/row-proof'
group = Path(os.environ['G38'])
rendered = group / 'runOgOc_map_enum_key_format.lean'
output = Path(tmp) / 'map-rows'
python = [sys.executable, '-B']
subprocess.run([*python, kit / 'verify.py'], check=True)
subprocess.run([*python, kit / 'build.py', rendered, output], check=True)
```

[verify.py](verify.py) checks the [33 support pins](../GraphSupport.sha256) relative to `formal/lean`, the [312 compiler inputs](compiler-inputs.sha256) relative to the checkout root and the g38 source order and outcomes against the [case manifest](../transfer/ownership_mir_cases.json). The compiler inventory lists checkout-relative paths in verification order. To check external fixtures too, append `['--map', group, '--focus', focus]` to the verifier argument list. `--map` checks only `OgOc_map_enum_key_format.and` and its `.v` graph. Compare the other nine source and compiler stdout digests separately against [g38.tsv](g38.tsv) when reproducing the entire extraction. Set `focus` to the absolute directory with the [six separate triples](../Mode11.tsv). Either option works alone.

The generator uses [Pilot/Validator.lean](../Pilot/Validator.lean) as `Engine.lean`. It accepts the rendering as `Original.lean` or strips exactly one final `theorem verdict : r_runOgOc_map_enum_key_format () = true := by rfl` line with its LF. The resulting bytes must match the `Original.lean` digest. A different operand suffix or line ending fails this check.

The [output inventory](sources.sha256) lists 105 modules in import order, followed by the digest of `order.txt`. Read `order.txt` as module names without extensions. [ListProof](ListProof.lean.inc) and [Checks](Checks.lean.inc) supply the lemmas for both traversals. [build.py](build.py) splits 320 rows across 27 tables into 97 modules, with at most four rows per module. The first module to prove a callback for a PC supplies it to later modules. [Verdict](Verdict.lean.inc) combines the table and main checks to prove the original goal.

## Which extraction produced these operands?

The renderer numbers operands within one extraction. Running the map case alone changes the names used by `Checks`. The [g38 selection](g38.tsv) lists the ten inputs in manifest order, zero-based slice `[375:385]`. Keep `defer_jump_guard_bad` in the selection. Its status 3 means `oc` produced no graph, so its stdout digest covers empty bytes. `defer_jump_move_break_bad` has a graph with verdict `false` and remains in the extraction.

For a future compiler run, use the checkout's self-hosted compiler, `std`, `runtime`, built Core0 theories and Rocq JSON extraction as described in [GraphSupport](../GraphSupport.md). In an empty scratch directory with `formal/lean` and `formal/lean/transfer` on the Python import path, set `sys.setrecursionlimit(20000)`. Read the first column of `g38.tsv` after the header into `selected`. Call [ownership_mir.generate](../transfer/ownership_mir.py) once as `expected, locations = ownership_mir.generate(compiler, selected)` with an absolute compiler path. Its `Trial.v` must select these roots in order:

```text
Extraction "trial.json" both lost runOgOc_t_or_moved_once runOgOc_t_or_moved_reset runOgOc_pt_or_view_good runOgOc_diag_saturating_width runOgOc_supertrait_concrete runOgOc_map_enum_key_format runOgOc_defer_jump_break_good runOgOc_defer_jump_cont_good runOgOc_defer_jump_move_break_bad.
```

Call [suite.render](../transfer/suite.py) as `suite.render('trial.json', locations, current_locations=True)` in that directory. Check the returned names against `set(expected) | {'both', 'lost'}` and compare `Engine.lean` with the tracked validator. Use that directory as `G38` above. The map invocation uses `r_g4`, `r_evidence4` and `r_result5`. Stop before the monolithic verdict reduction.

Keep the [focus run](../GraphSupport.md#reproduce-the-focused-checks) separate. [mode11.FOCUS](../mode11.py) fixes the selection order in `Mode11.tsv`. The exporter walks manifest order, so the six rendered graphs correspond to TSV rows 1, 2, 3, 6, 4, 5, counting data rows from one. The verifier checks their hashes and the rejection calls. The [scoped handoff](../Mode11.lean.inc) is a constructed control.
