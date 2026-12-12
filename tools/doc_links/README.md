# doc_links

Andlang replacement for `tools/check_doc_links.py` (issue #100 step 1).

Checks relative Markdown links and spec label references in the docs.
Every `[a.b]` label used in text must be defined in a heading or in a
table row that starts with the label. Exit status 1 on any problem.

## Status

This is the first file migrated from Python to Andlang under #100.
The Python original (`tools/check_doc_links.py`) remains as the control:
both must produce the same output. The Python version is the differential
oracle until the Andlang version is verified in CI.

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
slicing. The parsers are simple enough that the absence of regex is not
a limitation for this tool.
