# Package preview for `fmt --to-angle` (G5-d, #243)

`andlang fmt --to-angle FILE` converts one standalone v0.1 file to
v0.2 angle generics and prints it to stdout. The package form

```sh
andlang fmt --to-angle PACKAGE RELATIVE_SOURCE
```

does the same for one source of a package directory, where
`RELATIVE_SOURCE` is a `src/...` path from the package root (for
example `src/main.and` or `src/sub/mod.and`). It writes nothing: no
source, manifest, or other file is edited, and the preview is safe to
run on a real package.

## How it resolves

The preview runs the package's `check` twice, as the standalone form
runs the file twice: once normally and once with `--test`, where the
root package's `@test` functions and `cfg(test)` items are compiled
in. It then:

1. finds the requested path among the files the loader actually
   read, by the disk path the loader recorded for each file id;
2. refuses if that file was parsed as v0.2, if the path is not a
   loaded source of the root package (an unimported file, a
   dependency's file, a standard library file), or if the file has
   an item neither check sees (an inactive `cfg` item);
3. converts with the union of the two checks' `generic_uses` for
   that file id, re-tagged to the file, using the parser's
   `generic_opens` marks of the file itself.

Cross-module and path-dependency calls are marked by the checker
that resolved them, so a call to a generic function in a sibling
module or a dependency converts exactly like a call in the same
file. Indexing, slicing, array literals and `[T]` types keep their
brackets; only generic lists the parser or checker recognized are
turned. The converted text is verified to re-read as v0.2 with
generic opens at exactly the rewritten positions, and formatted as
v0.2, before anything is printed.

## Refusals

A refusal prints nothing to stdout, leaves every file unchanged,
and exits 1 (usage errors exit 2). Refused: a package that does not
check in either configuration, a file whose package already asks
for `language-version = "v0.2"`, a path that is not a loaded source
of the root package, a file with an item neither check sees, a
comparison the v0.2 reading would reinterpret (the repair is
parenthesize each comparison), and any file that does not parse or
format as v0.2.

The inactive-`cfg` refusal is deliberate. The checks mark only the
items they compile, so a generic site inside an item no check sees
would be missed and the preview would print a partially converted
file. Refusing is safer than guessing.

## Using it to convert a package

Preview each source of the root package, write the output to a
scratch copy, set `language-version = "v0.2"` in that copy's
manifest, and compare `ir` dumps of the original and the copy: they
must be byte-identical, spans included. A dependency whose manifest
already asks for v0.2 is left alone; its sources are not converted
by the root package's preview. Convert a dependency by running the
preview on the dependency itself, in a scratch copy.

`stage0/tests/angle_package.rs` exercises this on a scratch
multi-module package with cross-module generic calls, indexing,
test-only code, and a v0.2 dependency, and byte-compares the `ir`
dumps.
