# Why `Lexer.bytes_at` can pass its check and lose uniqueness

At offset zero, `[47]` matches `[47]`. With checks enabled, the body returns
`true`. The weak helper accepts that answer and also accepts `false`.
[WeakBytesAt.lean](WeakBytesAt.lean) checks both calls against the generated
helper. The two answers are candidates for the same call, not two executions
of the body with different results.

The `weak` case in [check_bytes_at.sh](../pilot/check_bytes_at.sh) changes
one line in [lexer.and](../../compiler/src/lexer.and#L189):

```diff
-        ensures result == (i + p.len() <= self.src.len() && same_bytes(self.src, i, p, 0))
+        ensures (result == false) || (i + p.len() <= self.src.len() && same_bytes(self.src, i, p, 0))
```

In the generated `Code.mk [0, 1, 2, 3] 6 17 0`, block 0 stores the result of
`result == false` in slot 4. A successful comparison branches to block 2,
which returns that slot. For `true`, block 1 checks the bound. On this input
block 3 calls `same_bytes`, then block 4 copies the answer into slot 4.
The [interpreter](Pilot/Machine.lean) runs this code for both the linked
body check and the separate predicate calls.

## What Lean checks

[BytesAtSpec.v](../pilot/BytesAtSpec.v) requires well-formed arguments and
room for the addition. `matching_entry` proves [bytesAtWf and bytesAtRequires](Pilot/BackfillBytesAt.lean#L9):
both lengths and the offset fit in 64 bits, 47 is below 256, and
`0 ≤ 18446744073709551615 - 1`.

* `weak_mutant_not_determined` negates `Historical.bytesAtDetermined` applied
  to the edited helper and `same_bytes`. The two accepted calls instantiate
  `r,t = true,false`, `c,d = true,true`, `m,n = 32,32`. Uniqueness would give
  `true = false`.
* `weak_mutant_accepts_actual_return` checks the body at fuel 100 and the
  helper at [Window.budget](Pilot/Window.lean#L9), `2 + 15 * (1 + 1) = 32`.
  Both return `returned true`. This checks one input.
* `weak_mutant_not_exact` refutes `Historical.bytesAtPredicateExact` at the
  same budget. The window bit is true, so exactness requires rejection of
  `false`. Block 0 accepts it.

The standalone file imports the baseline module for its typed definitions.
It binds the edited declaration in `Pilot.WeakBytesAt` and passes it explicitly
where the baseline goals would bind `Pilot.bytes_at_ensures_0`. It uses no
baseline correctness theorem. Lean 4.10.0 reported `propext` for both
negations and no axioms for the actual-return theorem.

## Which proof breaks first?

The baseline compiled through `Pilot.BackfillBytesAt`. In a separate module
tree the edited `Pilot.Generated` and unchanged `Pilot.Recursive` compiled.
[Window.predicate](Pilot/Window.lean#L20) is the first proof on this path
that unfolds the edited helper. Lean exited 1, first reporting `Window.lean:28:53`
(`omega could not prove the goal`). The rewrites at lines 40 and 44 also
failed. The counterexample above explains why repairing the tactics alone
cannot recover the statement.

`predicate` supplies `unique`, then `determined`. In [BackfillBytesAt](Pilot/BackfillBytesAt.lean#L157),
`bytesAtPredicateSteps` and `bytesAtPredicate` use `predicate` directly;
`bytesAtAdequate` uses `determined`. The latter two supply evidence 10 and
12 in [BackfillReport](Pilot/BackfillReport.lean). Both goals are false for
the edit.

The [body proof](Pilot/Body.lean#L32) uses `predicate` in `finish`, then
`jump` and `loop` feed [choose, enters and correct](Pilot/Entry.lean).
`ensures` also uses `predicate` directly. This blocks the existing proofs of
`bytesAtBody` and `bytesAtEnsures` (evidence 8 and 11). The example does not
refute those statements or `bytesAtRejectsRequires` (evidence 9).

A separate reader, `Pilot.Observed`, expects rejection of `false` in
`bytes_at_false_1_alternative` and `bytes_at_prefix_false_2_alternative`
(lines 40 and 55 of the generated file). Both short-circuit to acceptance.
[BackfillObserved](Pilot/BackfillObserved.lean#L165) forwards those equalities.
These observations and downstream dependencies come from source inspection;
the edited proof run stopped at `Window`.

## Reproduce from 528c15752a8139d43b4f72a0b610c26b61340eed

Use separate scratch directories for baseline and edit. Run direct Lean
4.10.0 with `-j1 -M1536`, `LEAN_NUM_THREADS=1`, the toolchain's `LEAN_SYSROOT`
and only the current scratch `lean` directory on `LEAN_PATH` for module builds.
Use absolute paths for the arguments below.

1. Copy `compiler` and `std` once. Apply the diff above only to the copy.
   Set `ANDLANG_STD_DIR` to that `std`, `ANDLANG_RUNTIME_DIR` to the checkout's
   `runtime` and `ANDLANG_CACHE_DIR` to a fresh scratch directory. Capture
   `andlang2 core --error-format=short <copied compiler>` once. With Python 3
   (`-B`) and `formal/pilot` on the import path, pass the decoded dump to
   [export_bytes_at.translate](../pilot/export_bytes_at.py) and
   [export_same_bytes.translate](../pilot/export_same_bytes.py). Save each
   return value as UTF-8 without appending a newline. Require byte equality
   for `SameBytesCore.v` against the checkout.
2. In each scratch tree copy `formal/pilot/{ByteIsCore,SameBytesCore,BytesAtCore,ObservedCalls}.v`
   into `pilot`, `formal/theories/Syntax.v` into `theories` and
   `formal/lean/Pilot/Loans.lean` into `lean/Pilot`. Substitute the new
   `BytesAtCore.v` only in the edited tree. From each `lean` directory pass
   `--run <Port.lean> <scratch pilot>` to Lean using the unchanged
   [converter](Port.lean). Compare `Pilot/Generated.lean` byte for byte up to
   `def bytes_at_ensures_0`, including the entire parent. Compare that last
   declaration through its closing bracket with [the standalone source](WeakBytesAt.lean#L9),
   stripping only trailing whitespace on each line.
3. Copy the unchanged `Pilot` sources named below into the respective `lean/Pilot`
   directories. From `lean`, compile each with `-o <module.olean> <module.lean>`.
   Baseline order: `Machine Generated Lexer BackfillByteIs Recursive Boundary
   BackfillSameBytes Window Body Entry BackfillBytesAt`. Check `WeakBytesAt.lean`
   against this tree. In the edited tree build `Machine Generated Recursive Window`
   with no baseline proof objects. Expect the failure above only at `Window`.

These SHA-256 values identify the compiler and the files before any whitespace
normalization. The baseline uses the checked-in export, without a second
compiler run. The comparison covers executable Lean code, not source spans.

```text
d988c0ea5a281a586bdeb034cdb5a8d2fb47c218d7cae28a10da4777cf8d0704  andlang2
2049975e5d8b7ba44c3c800d0e570cfcba008706140f3a3e228c81b66744ebd5  base/pilot/BytesAtCore.v
c621135568302297ba6494627bb38deef3b55b9da500de827575ad1157ca6481  weak/pilot/BytesAtCore.v
891b74f86a1b94b359522812a2bd50fccaffde3e80a2c877b396b0c03206e018  weak/pilot/SameBytesCore.v
356228c55ae5543713c1a10d18170b4de859affe03d3162535a7e7e9a797b092  base/lean/Pilot/Generated.lean
04ff04745ba0cc6cf4004974839f16b96a160bc8692b16de59b4888fa375eddd  weak/lean/Pilot/Generated.lean
```
