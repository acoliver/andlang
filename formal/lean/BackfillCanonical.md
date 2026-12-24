# Ordered origin environments (#268)

Base `651f78937756ae98d1a56e7e1a6d632ed6378909`. Lean `4.10.0`.

| Source | Git blob | SHA-256 |
|---|---|---|
| `formal/theories/Canonical.v` | `34b9a8b7b94eb85fd59b030e9aa93c47e8d4659c` | `2ec3c7392b8d30b55b5fd2e08a0b2217098d9939122b67c2280a581091b18f9e` |

`Pilot.Canonical` reuses `Core1.NoDup`, `Origins.Permutation`, `Origins.inserted`
and the transfer functions on `Origins.Env`. Strict ordering compares each
head with every element of the tail. It implies that removing equal heads
preserves equivalent membership. The public equality theorem takes a
permutation, as in the source. The duplicate example uses `Origins.Examples.root`
for `Validator.Cases.p`, both `(0,[])`.

`Pilot.Generate` ports the generator through `generate`, plus `models`, `inside`
and `generated`. It uses `Pilot.Witness` for code, tables, membership tests and
validation. Each row added by exploration belongs to every model containing the
old rows. Applying this result to the intersection of table membership and
ordering proves `generated_ordered`. The four diamond counts reduce by `rfl`.
[The generator map](BackfillGenerate.md) covers rejection, termination and
completeness separately.

`Pilot` imports `Pilot.CanonicalStatements` to check the 13 statements and
`Generate.generated`. `Replay.lean` requires all 14 as roots. `port.py` maps
the four members of `CanonicalAssumptions.audited` and the `generated` member
of `GenerateAssumptions.audited`. The pairs record manual translations, not a
proof of equivalence between provers.

## Supporting sources (not declaration maps)

| File under `formal/theories` | Git blob | SHA-256 |
|---|---|---|
| `CanonicalAssumptions.v` | `0e5361b50e4ca8dfbcb4e92c6d830483da83b13d` | `17bfebb98f035916aa2785325009c22f74da0721f8209229629ebe77f8b61691` |
| `Generate.v` | `0e66194fd4f3047a6be44259e54f1470dc5ce3f1` | `f23a2c2fe797991533f608425131f45cd3f6663bb7718d49f0c5f0ad95a54fbc` |
| `GenerateAssumptions.v` | `46d0ab04bbf036ca7ece8603f4b31d23a8d43e52` | `656c11ada20289dc77a3bd538866ecf7dd113ed66c5f4db2f371d64ab4af88f1` |
| `Validator.v` | `cbaae78c94f256000885fdcf2acadf52ac269326` | `b9ea31862f137a61a237919d958302b8622dbf21caf6968f1f382f115d5746b1` |

## Declaration map

### `Core0.Canonical` (19)

```text
Core0.Canonical.unique -> Canonical.unique
Core0.Canonical.lookup_of_member -> Canonical.lookupOfMember
Core0.Canonical.lookup_perm -> Canonical.lookupPerm
Core0.Canonical.forget_perm -> Canonical.forgetPerm
Core0.Canonical.bind_perm -> Canonical.bindPerm
Core0.Canonical.all_perm -> Canonical.allPerm
Core0.Canonical.same -> Canonical.same
Core0.Canonical.transfer_perm -> Canonical.transferPerm
Core0.Canonical.earlier -> Canonical.earlier
Core0.Canonical.ordered -> Canonical.ordered
Core0.Canonical.insert_ordered -> Canonical.insertOrdered
Core0.Canonical.forget_ordered -> Canonical.forgetOrdered
Core0.Canonical.transfer_ordered -> Canonical.transferOrdered
Core0.Canonical.canonical -> Canonical.canonical
Core0.Canonical.diamonds -> Canonical.diamonds
Core0.Canonical.count -> Canonical.count
Core0.Canonical.shared_rows -> Canonical.sharedRows
Core0.Canonical.generated_ordered -> Canonical.generatedOrdered
Core0.Canonical.duplicate_names_are_observable -> Canonical.duplicateNamesAreObservable
```