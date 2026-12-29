# Arena return controls for #170

Run from the repository root using the self-hosted compiler. Check the bad
case only. Require E0613 on the returned view at line 5. A parser error or
unrelated rejection fails the control.

```sh
./andlang2 check --error-format=short formal/cases/regions/view.bad.and
./andlang2 run --error-format=short formal/cases/regions/view.good.and
./andlang2 interp --error-format=short formal/cases/regions/view.good.and
```

Both positive runs must exit zero and print `leaving` and then `temporary`
on separate lines. The result survives cleanup because of the explicit
copy. These exercise today's typed arena and defer semantics. They give
no proof of the [proposed region allocator](../../../docs/design/scoped-regions.md).
