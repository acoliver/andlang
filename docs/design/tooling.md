# Tooling and LLM-first workflow (long-term)

Most Andlang code is expected to be written by LLM agents and reviewed by
humans. The compiler's diagnostics and tools are the agent's interface, so
they are designed as carefully as the language.

## The `andlang` command

| Command | Purpose | Milestone |
|---|---|---|
| `andlang run FILE` | Compile and run | v0.01 |
| `andlang build` | Build the package | v0.01 (single file), v0.08 (packages) |
| `andlang check` | Type-check without code generation | v0.02 |
| `andlang test` | Run `@test` functions | v0.09 |
| `andlang fmt` | Canonical formatter, no options | after v0.1 |
| `andlang doc` | Generate docs from `///` comments | after v0.1 |
| `andlang explain E0412` | Long-form explanation of an error code | v0.09 |
| `andlang explain --costs FILE` | Show allocations, refcount operations, copies and dynamic dispatch per function | after v0.1 |
| `andlang lsp` | Language server | after v0.1 |
| `andlang mcp` | MCP server: check, build, test, explain, docs lookup | after v0.1 |

## Diagnostics

- Every diagnostic has a stable code (`E0412`), a primary span, optional
  secondary spans, and optional fixes.
- `--format=json` emits one JSON object per diagnostic (schema versioned).
- Fixes are marked `machine-applicable` only when applying them is
  guaranteed to compile and preserve meaning. `andlang check --fix` applies
  them.
- Error code ranges:

| Range | Area |
|---|---|
| E00xx | Driver, I/O, manifest |
| E01xx | Lexical |
| E02xx | Syntax |
| E03xx | Name resolution, modules, visibility |
| E04xx | Types and inference |
| E05xx | Moves, copies, initialization |
| E06xx | Borrows, exclusivity, scoped types |
| E07xx | Generics and traits |
| E08xx | Patterns and exhaustiveness |
| E09xx | `unsafe`, FFI, attributes |
| E10xx | `comptime` |
| W0xxx | Warnings |

## LLM onboarding

- `llms.txt` and a compact core spec (target: under 30k tokens).
- An idiomatic example corpus, checked by CI to compile.
- A tree-sitter grammar so editors and GitHub highlight Andlang, and so
  model output can be constrained to the grammar.
- Language freeze discipline: after 1.0, changes only through editions.

## Editor support

- LSP server and tree-sitter grammar cover VS Code, Neovim, Zed, Helix and
  GitHub highlighting.
