# tree-sitter-andlang

The executable form of the Andlang grammar
([`docs/spec/full/02-grammar.md`](../../docs/spec/full/02-grammar.md)).
Used for:

- checking that every `andlang` code block in the docs parses
  (`tools/check_doc_examples.py`, [gram.check]);
- a reference that the stage0 and self-hosted parsers are tested against;
- editor syntax highlighting (queries to be added with the LSP work, v0.2).

## Use

```sh
npm ci
npx tree-sitter generate     # writes src/parser.c (not committed)
npx tree-sitter test         # corpus tests in test/corpus/
npx tree-sitter parse file.and
```

## Structure

- `grammar.js`: the grammar.
- `src/scanner.c`: external scanner for statement termination by line breaks
  ([lex.semi]), string contents, raw strings, nested block comments, and the
  function-body `{` that may start a line after a signature or contract
  clause.
- `test/corpus/`: parse-tree tests, especially for [lex.semi].

## Known differences from the spec

The tree-sitter grammar is deliberately more permissive than the spec in
places where the compiler reports the error later. These must not hide
syntax that the spec rejects in the common case:

- Reserved keywords are accepted as identifiers where no keyword is valid
  (tree-sitter's keyword extraction is state-dependent).
- Chained comparisons `a < b < c` parse; the compiler reports E0202.
- Struct literals in condition positions are resolved by GLR (the
  struct-literal parse loses) rather than excluded by the grammar.
- Generic arguments in type position accept literals and blocks but not
  arbitrary expressions.
- Labels in `break`/`continue` are parsed as expressions; name resolution
  decides.
