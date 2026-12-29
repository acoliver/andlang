# doc_links

Andlang replacement for `tools/check_doc_links.py` (issue #100 step 4).

Checks relative Markdown links and spec label references in the docs.
Every `[a.b]` label used in text must be defined in a heading or in a
table row that starts with the label. Exit status 1 on any problem.

## Status

The docs workflow runs both checkers. It compares exit status, stdout
and stderr on the checkout and a temporary tree with broken links and
undefined labels. `tools/check_doc_links.py` remains the oracle.

Use a readable UTF-8 checkout without directory symlinks. The Andlang
walker uses `fs.read_dir` to distinguish files from directories; it
cannot distinguish a directory symlink from a directory. The comparison
covers the project's Markdown conventions, not arbitrary filesystem or
Unicode whitespace behavior.

## Build

```sh
andlang build tools/doc_links -o andlang-doc-links
```

## Run

```sh
./andlang-doc-links [root]
```

Where `root` is the repository root (default: `.`).

## Why not regex

Andlang's std has no regex. The Python original uses two regexes
(`LABEL` and `LINK`); this version parses by hand with `byte_at` and
slicing. The label scanner requires a lowercase initial segment, so
`[.precision]` in formatting examples is not a spec reference.
