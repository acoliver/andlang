# Bounded debit prefixes

This experiment extends the [debit pilot](../README.md) at `c523415b` for
[#273](https://github.com/acoliver/andlang/issues/273) and
[#274](https://github.com/acoliver/andlang/issues/274). It uses the
[batch rule](../../../docs/verification.md#check-every-prefix-of-a-batch):
up to four payments of 1 to 100, opening balance at least 408 and fee 2.

With contracts on, the interpreter returned 376 for `[30]` and 364 for
`[30, 10]` from 408. Removing just `- 2` from [the update](batch.and#L7)
changed those returns to 378 and 368. These are separate calls on the two
prefixes. The first already violates the rule: `378 + 30 + 2 = 410`.

## What connects the proof to the loop

[Reconstruction](reconstruct.py) accepts two source and checked Core pairs.
It pins the call harness, checks its literal pool and reads the instructions
of `u0:batch:post`. It checks both branches of the precondition, initialization
and every loop edge, including the bounds check before the indexed read.

| Core blocks | Meaning in [the model](Model.lean) |
| --- | --- |
| 3 | Copy opening to `s2` and set `s3` to zero. `Init` includes the empty prefix. |
| 9 | Compare `s3` with the length of `s1`. The true edge supplies `i < n`. |
| 10 | Read `s1.0@[v17]` through the checked index. Subtract it from `s2`. Storing the second subtraction by 2 selects `Step true`. Storing the first result selects `Step false`. |
| 12 → 9 | After incrementing `s3`, reestablish the header and reduce the remaining count by one. |
| 11 → 13 | Return `s2`. `Exit` derives the summary and `Settle` derives the independent law from that summary. |

[The proof](Proofs.lean) unfolds the successor sum for arbitrary valid `k`.
At a true edge, `s i = xs i` lets the payment cancel. The reserve pays up to
102 and covers the remaining iterations. Both intermediate balances fit i64,
the successor fits 64-bit `usize` and the new prefix satisfies
`left + total s i + 2*i = opening`. The fee in this equation never changes.
`missingFee` proves `¬ Step false` by instantiating the step at the first
visit for `[30]`.

**Open premises.** `front` must connect resolved source to this checked Core.
The executable precondition checks opening and length only. The proof also
requires `1 ≤ xs[j] ≤ 100` for every `j < n` and a shared slice whose length
and reads agree with the entry snapshot. No emitted ghost clause, quantifier
or proof call supplies those facts. The pilot trusts the compiler validator,
listing recognizer, model of checked operations, slice access and control flow.
It assumes 64-bit indices and contracts on. It does not certify a target build,
a full execution trace, baseline approval or the proposed verification CLI.

## Independent replay

The evidence identifies the exact source, Core, model, proof file and root.
[The checker](replay.py) reconstructs the update from the selected listing,
not from the evidence. [A separate Lean process](Replay.lean) replays the
locally compiled declarations over `Std`, checks seven exact theorem types
and inspects their dependencies (`propext`, `Quot.sound`, `Classical.choice`).
It compares the type of `Batch.preserve` to the selected step even on a stale
input. Only the original update earns a conditional preservation result.

| Selected input | Evidence | Observed exit |
| --- | --- | --- |
| Charged | Original | 0, conditional |
| Waived | Original | 1, uncovered: stale source or Core |
| Waived | Old proof with both new input hashes | 3, substituted proof: expected `Step false`, supplied `Step true` |

[Controls](controls.py) also reject ten changes below the pin check, including
bypassing the bounds check, storing the wrong result and skipping the back edge.

## Reproduction

Use the [pilot compiler and external supervisor](../README.md#reproduction),
Python 3.11 or later and Lean 4.10.0. Set absolute paths `root`, `andc` and a
fresh external `out`. `guard` denotes the operator's supervisor, not a project
command. It must serialize all helpers under one compiler lock, monitor the
whole process group, stop on pressure or 2 GiB, preserve stdout and propagate
exit codes. Check a small proof first. Do not retry failed jobs. Put the pinned
Lean binary directory first on `PATH` and use only fresh local objects.

```sh
set -eu
p="$root/formal/debit/batch"
mkdir -p "$out/tmp" "$out/cache" "$out/current" "$out/waived" "$out/replay"
export TMPDIR="$out/tmp" TMP="$out/tmp" TEMP="$out/tmp" XDG_CACHE_HOME="$out/cache"
export ANDLANG_CACHE_DIR="$out/cache" ANDLANG_STD_DIR="$root/std" ANDLANG_RUNTIME_DIR="$root/runtime"
export LEAN_NUM_THREADS=1 LEAN_PATH="$out/replay"
cp "$p/batch.and" "$out/current/"
sed 's/left = left - xs\[i\] - 2$/left = left - xs[i]/' "$p/batch.and" > "$out/waived/batch.and"
for k in current waived; do
  (cd "$out/$k"
   guard "$andc" core --error-format=short batch.and > batch.core
   guard "$andc" interp --error-format=short --contracts=all batch.and)
done
cd "$out/replay"
cp "$p/Model.lean" "$p/Proofs.lean" .
for n in Model Proofs; do
  guard lean -j1 -M1536 -DwarningAsError=true -o "$n.olean" "$n.lean"
done
e="$out/batch.evidence"
r="$out/relabeled.evidence"
guard python3 -B "$p/replay.py" submit "$out/current" "$e"
guard python3 -B "$p/controls.py" "$out/current" "$out/waived" "$e" "$r"
guard python3 -B "$p/replay.py" check "$out/current" "$e"
status=0
guard python3 -B "$p/replay.py" check "$out/waived" "$e" || status=$?
test "$status" = 1
status=0
guard python3 -B "$p/replay.py" check "$out/waived" "$r" || status=$?
test "$status" = 3
```

The original evidence SHA-256 was `8ea05ef70e519c6f558696cc48b2b4b254df516d1265269112e98ff3f11d012a`.
