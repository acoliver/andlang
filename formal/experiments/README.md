# Derive or handwrite callback signature equality?

This opt-in trial for [#221](https://github.com/acoliver/andlang/issues/221)
keeps the production validator unchanged. With Rocq 9.3 from `formal/`,
after compiling the manifest (`make check`), run

```sh
rocq compile -q -Q theories Core0 -Q experiments Trial experiments/Compare.v
rocq check -silent -Q theories Core0 -Q experiments Trial Trial.Compare
```

Expect two closed assumption reports. The first theorem says the new
comparison returns exactly the same Boolean as GraphCallback.formals_eqb
for **all** pairs of lists, including unequal lengths. The candidate
uses a generated passing-mode comparison and GraphRegion's list combinator.
The proof uses propositional automation in Stdlib. The second check shows
why an indiscriminate replacement can be wrong even for identical inputs.

This would remove the separate length traversal and intermediate combined
list for this case. The benefit depends on the input distribution and VM.
Benchmark before adoption. A new constructor still needs a decision about
whether it is allowed, plus a new equivalence proof. This example needs no
new packages. No speedup or std++ dependency is assumed.
