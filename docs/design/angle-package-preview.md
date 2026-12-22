# Package preview for `fmt --to-angle` (G5-d, #243)

`andlang fmt --to-angle FILE` converts one standalone v0.1 file to
v0.2 angle generics and prints it to stdout. The package form

```sh
andlang fmt --to-angle PACKAGE RELATIVE_SOURCE
```

does the same for one source of a package directory, where
`RELATIVE_SOURCE` is a `src/...` path from the package root (for
example `src/main.and` or `src/sub/mod.and`), or a `std/NAME.and`
standard library source the package's checks loaded (for example
`std/prelude.and` or `std/env.and`). It writes nothing: no source,
manifest, or other file is edited, and the preview is safe to run on
a real package.

The batch form previews several sources of one package in a single
invocation:

```sh
andlang fmt --to-angle --batch PACKAGE RELATIVE_SOURCE...
```

Every `RELATIVE_SOURCE` uses the same validation and formatting as
the single-file package form, from one normal/test check pair
shared by all of them, so converting a whole package costs two
checks instead of two per file. The command checks path syntax
before loading the package. It resolves and converts every requested
source before writing to stdout. A refused source leaves stdout
empty, with the diagnostic on stderr. The output is
stdout only, in request order, with one frame per source:

1. the converted source's UTF-8 byte length, in decimal, with no
   leading zeros and no sign;
2. a single newline (LF);
3. the converted source bytes, exactly as the single-file preview
   would print them, byte order mark included.

The next frame starts immediately after the previous frame's
bytes. There is no separator, header, or trailing newline beyond
the bytes of the converted sources themselves, so a frame is read
by taking its decimal length, then exactly that many bytes. A
frame whose source ends in a newline is followed directly by the
next length. The batch form writes no files, and a source that
the single-file form refuses is refused here too, with the same
status and diagnostic.

## How it resolves

The preview runs the package's `check` twice, as the standalone form
runs the file twice: once normally and once with `--test`, where the
root package's `@test` functions and `cfg(test)` items are compiled
in. It then:

1. finds the requested path among the files the loader actually
   read: a `src/...` path by the disk path the loader recorded for
   each file id, a `std/...` path by the display path the loader
   recorded, with the `std:` identity of an imported module or the
   bundled prelude position of a prelude file;
2. refuses if that file was parsed as v0.2, if the path is not a
   loaded source of the root package or of the standard library (an
   unimported file, a dependency's file, a std file the package does
   not load), or if the file has an item neither check sees (an
   inactive `cfg` item);
3. converts with the union of the two checks' `generic_uses` for
   that file id, re-tagged to the file, using the parser's
   `generic_opens` marks of the file itself.

The `std/...` form reads the source from the loader's stored text,
confirmed against the disk bytes it was loaded from. An imported
`std:` module is confirmed at the disk path the loader recorded for
it. A bundled prelude file has no recorded disk path and no label:
the loader appends it without either, so the preview joins the
selected std directory (the loader's `std_dir`, from
`ANDLANG_STD_DIR` or its default) with the part of the display path
after `std/`. The preview converts the actual loaded bytes, never a
guessed layout, and keeps the file's byte order mark, if any. A file
that exists on disk but was not loaded (including `std/arena.and`,
which only the checked-in C seed reads) is refused. A std file that
the selected standard library already parses as v0.2 (the
`language-version` marker in the std directory) is refused the same
way as a v0.2 package file.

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
of the root package or of the standard library, a std file under a
v0.2 std marker, a file with an item neither check sees, a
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
manifest, and compare `ir` dumps of the original and the copy. If
formatting changes the layout, source offsets can move. Require all
other bytes to match, including quoted strings. A dependency whose manifest
already asks for v0.2 is left alone; its sources are not converted
by the root package's preview. Convert a dependency by running the
preview on the dependency itself, in a scratch copy.

`stage0/tests/angle_package.rs` exercises this on a scratch
multi-module package with cross-module generic calls, indexing,
test-only code, and a v0.2 dependency, and byte-compares the `ir`
dumps. The same file exercises the `std/...` form on a scratch
package importing `std.env`: the bundled prelude, the imported
module, and `std/list.and` (whose `std.mem.alloc<T>` and
`std.ptr.null<T>` calls convert from the checks' marks), plus
refusals for unloaded, seed-only, and lookalike names.

`stage0/tests/angle_scratch_migration.rs` converts the real
`compiler/` package and the 13 loaded std files in a single batch
request, writes the results only to scratch, and compares `ir` dumps
against both the original library and its converted copy. The `src/...` and
`std/...` arguments are request syntax: they are matched against the
loader's recorded paths and identities, so the test reads the std
tree through the layout in use and works after the std move in #250
without naming the directory. The comparison drops only the offsets
of the `@start:end` annotation that ends an IR line, so formatting
may move a token without hiding a change to a string or a library
name. It sees what `ir` prints: test-only code and the signatures of
required trait methods are not in it.
