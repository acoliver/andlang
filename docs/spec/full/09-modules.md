# 9. Modules and packages

## 9.1 Modules [mod.file] [core]

- Each `.and` file is a module. Its name is its path relative to the
  package's `src/` directory, with `/` replaced by `.` and the extension
  removed: `src/json/parser.and` is module `json.parser`.
- `src/main.and` is the root module of an executable package;
  `src/lib.and` is the root module of a library package. A package may have
  both ([pkg.manifest] says which it then is).
- There is no module declaration inside the file. Directories are not
  modules by themselves.

## 9.2 Imports [mod.import] [core]

```andlang
import std.io                         // use as io.read_file(...)
import std.collections.{List, Map}    // import specific items
import json.parser as p               // alias
import json.parser.{parse, Value as JsonValue}
```

- Imports are file-scoped and must appear before items.
- An import path starts with a package name (`std`, a dependency name) or
  with `self` for the current package: `import self.ast.{Expr}`. A
  dependency name is the key of an Andlang package in `[dependencies]`
  of the importing package's manifest ([pkg.manifest]). The key of a
  provider dependency is not one, and neither is a dependency of a
  dependency. Any other first name is an error (E0305).
- Importing a module binds its last path segment (or the alias). Importing
  items binds those names.
- Unused imports are warnings (W0301). Glob imports (`*`) do not exist.
- Name conflicts between imports, or between an import and a local item, are
  errors (E0303).

## 9.3 Name resolution [mod.resolve] [core]

Name resolution uses only parsed source of the package plus the interfaces
of dependency packages. Lookup order for an unqualified name: local
bindings and generic parameters (innermost first), items of the current
module, imported names, the prelude ([std.prelude]). Shadowing a prelude
name with an import or item is allowed; shadowing an import with an item is
an error (E0303).

The root of the standard library and of every dependency can always be
named by a full path without an import: `std.process.exit(1)`. An import
only adds a shorter name.

## 9.4 Cycles [mod.cycles] [core]

Modules within one package may import each other cyclically. Packages must
form a directed acyclic graph (E0304) (decision D009).

## 9.5 Packages [pkg.manifest] [core]

A package is a directory containing `andlang.toml`:

```toml
[package]
name = "jsonfast"
version = "0.1.0"
edition = "2027"
kind = ["lib", "bin"]      # optional; inferred from src/lib.and, src/main.and

[dependencies]
utf8tools = { git = "https://github.com/someone/utf8tools", rev = "4b7d1c2", hash = "sha256-..." }
local_helper = { path = "../helper" }

[c]                        # full
headers = ["vendor/sqlite3.h"]
libraries = ["sqlite3"]
```

- **[core]** supports `[package]` and `path` dependencies only, plus the
  implicit `std` dependency.
- **Library packages** (D029). A package is a *library package* if its
  `kind` does not list `bin`, or, when the manifest gives no `kind`, if it
  has `src/lib.and` and no `src/main.and`. Any other package is an
  executable package, whose root module is `src/main.and`; in one that
  also has `src/lib.and`, that file is the module `lib`, imported as
  `self.lib`.
  - A library package has no `main` and needs none. A function named
    `main` in it is an ordinary function to `andlang check` and to the
    packages that depend on it. `andlang test` does not accept one in
    the root module (E0200): the test harness takes that name.
  - `andlang check` checks a library package from `src/lib.and`, and
    `andlang test` runs the `@test` functions of `src/lib.and`
    ([items.test]); the test harness is the program's `main`.
  - A library package has no program to build or run: `build`, `run`,
    `emit-c` and the IR dumps are refused (E0200). There is nothing to
    build from one until package interfaces exist.
  - Another package depends on a library package by `path`, and imports
    its root module by the dependency's alias.
- **`[workspace]`** (D029). A manifest may have one `[workspace]` table.
  The compiler reads past it and does not interpret it; a build driver
  gives it its meaning, and a member list is not compiler input. Each
  entry is a bare key and a value: a string, a bare word such as `2` or
  `true`, or an array or inline table of such values. A manifest with a
  `[workspace]` table still needs its `[package]` table to be compiled.
- **`[verify]`** (proposed with §19.10, inactive). A manifest may have one
  `[verify]` table. Its only key is `laws`, an array of distinct module
  names under `src/` as in [mod.file], empty by default. Paths, file
  extensions and wildcards are not allowed. Only the verification driver
  reads the list. It adds those modules and their imports to the files it
  checks. A malformed list or a missing module is an error there. Once the
  table is active, an ordinary build ignores it and gains no modules from
  it. Until then the compiler rejects the table (E0203).
- A byte order mark at the start of `andlang.toml` is ignored, as at the
  start of a source file ([lex.source]).
- **[full]** git dependencies are pinned by revision and content hash.
  There is no version solving across a registry until a registry exists.
- **Provider dependencies** (D025) name a package another tool builds:
  `glue = { provider = "cargo", path = "rust/glue" }`, or
  `search = { provider = "cargo", package = "memchr", version = "2" }`,
  with optional `features` (Cargo's, passed to Cargo) and `import` arrays
  of strings. A `package` needs a `version`, so that what is built does
  not depend on the day it is built; a `path` takes none (D029). The keys
  may be in any order: an entry with a `provider` key is a provider
  dependency. `cargo` is the only provider. The compiler records the
  dependency and does not resolve it as an Andlang package, so its alias
  is not importable (E0305); a build driver builds it and supplies the
  link inputs. Until D025's projected declarations exist, Andlang code
  calls a provider through `extern "C"` declarations ([ffi.extern]).
- **No features or conditional dependencies that change how a dependency is
  compiled.** Platform-specific code uses `@cfg(target_os = "linux")` on
  items ([ct.cfg]), evaluated identically for every dependent.

## 9.6 Package interfaces [pkg.interface] [full]

The planned `.andi` interface records public signatures, type definitions,
layout information for private fields, trait implementations and any
bodies consumers need for inlining, generics or compile-time evaluation.
It also records the [contracts](19-contracts.md#196-contracts-in-interfaces-contractinterface-core)
and proof dependencies visible to callers.

The [build model](../../design/build-architecture.md) tracks which parts
a consumer uses. Changing a private implementation without changing any
of those inputs requires no downstream recompilation. The new body can
still behave differently within the contract. It must be checked again
against that contract. A caller proof may be reused when all premises
it used still hold. A change to a helper used in a contract can invalidate
that proof even if the signature and contract text are unchanged.

## 9.7 Editions [pkg.edition] [full]

Each package declares an edition. Editions may change syntax and defaults;
packages of different editions interoperate through interfaces. After 1.0,
breaking language changes happen only in new editions.
