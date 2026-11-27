# Decision log

Each entry records a decision, the reason, and what would make us revisit it.
New decisions are appended. Superseded decisions are marked, not deleted.

## D001. Bootstrap compiler in Rust, emitting C

- **Decision:** stage0 is written in Rust and emits portable C11, compiled by
  the system C compiler (clang or gcc) or `zig cc`.
- **Why:** Rust has the strongest compiler-building ecosystem (parsing,
  diagnostics, testing). Emitting C reaches hello world fastest, gives every
  platform and an optimizing backend for free, and produces readable output
  for debugging. Stage0 is disposable once the compiler self-hosts.
- **Revisit if:** emitting C blocks a core-profile feature (it should not;
  everything in the core profile lowers to C11).

## D002. Backends: C until v0.1, LLVM-C afterward, dev backend decided by measurement

- **Decision:** both stage0 and the self-hosted compiler emit C through v0.1.
  After v0.1, add an LLVM backend through LLVM's stable C API for release
  builds. The fast dev backend (Cranelift through a Rust shim, QBE, or an
  in-house backend) is chosen after v0.1 by measuring compile speed and code
  quality.
- **Why:** the self-hosted compiler can only call libraries with a C API.
  LLVM has one. Cranelift does not.
- **Revisit if:** C output cannot meet the v0.1 performance targets.

## D003. Borrow checking specified now, fully enforced in v0.2

- **Decision:** the full ownership and borrowing rules are part of the core
  specification. Stage0 and v0.1 enforce use-after-move and the
  second-class-reference rules. Full exclusivity (aliasing) checking lands in
  v0.2.
- **Why:** a compiler can be written correctly without the aliasing checker,
  and the aliasing checker is the hardest part to build. Code written before
  v0.2 must still obey the rules; v0.2 only starts reporting violations.
- **Revisit if:** v0.2 enforcement would reject large amounts of the
  self-hosted compiler.

## D004. Source extension `.and`, CLI `andlang` (alias `andl`)

- **Decision:** source files use `.and`.
- **Checked (2026-11-27):** not registered in GitHub Linguist's
  `languages.yml`, not in the freedesktop shared-mime-info database, and
  macOS assigns it only a dynamic (unowned) type identifier. The only known
  prior use is an obscure binary texture container used by some Gameloft
  mobile games. No collision with any programming language.

## D005. Generics use square brackets

- **Decision:** `List[T]`, `fn max[T: Ord](a: T, b: T) -> T`.
- **Why:** removes the `<`/less-than ambiguity and the need for a turbofish.
  `f[T](x)` and `xs[i]` share a parse form and are disambiguated during name
  resolution, as in Go.

## D006. `let` is immutable, `var` is mutable (superseded by D011)

- **Why:** familiar from Swift, Kotlin and TypeScript; shorter than
  `let mut`.

## D007. `copy` is an explicit type modifier

- **Decision:** a type is implicitly copied only if it is declared
  `copy struct` / `copy enum` (or is a primitive). Everything else moves.
- **Why:** copy-ability is part of a type's interface and changing it changes
  semantics for callers. Making it explicit keeps interfaces stable and costs
  visible.

## D008. Integer overflow traps in all build modes

- **Decision:** arithmetic overflow panics in debug and release. Wrapping,
  saturating and unchecked arithmetic are explicit operations.
- **Why:** deterministic, safe behavior that does not change between build
  modes; LLM-written code gets the same behavior it was tested with.
- **Revisit if:** the performance suite shows overflow checks cost more than
  2% geometric mean after optimization. Rust wraps in release; this is a
  deliberate divergence to be measured.

## D009. Import cycles allowed within a package, forbidden between packages

- **Why:** packages are the unit of separate compilation and interface
  generation, so they must form a DAG. Inside a package, modules can refer to
  each other freely, which a compiler's own source needs.

## D010. Panics abort

- **Decision:** a panic prints a message (and a backtrace when available)
  and terminates the process. There is no catching and no unwinding.
- **Why:** no landing pads, smaller and faster code, simpler ABI. Tests run
  each failing case in a subprocess so the harness survives.

## D011. `const` is immutable, `var` is mutable (supersedes D006)

- **Decision:** immutable local bindings use `const`, mutable ones use
  `var`. Module-level `const` remains a compile-time constant. `let` is a
  reserved word whose only use is a targeted diagnostic (E0108) with a
  machine-applicable fix.
- **Why:** `let`/`var` was not Rust's spelling (Rust uses `let` and
  `let mut`); it came from Swift. Given an arbitrary choice, the project
  prefers `const`, which also has precedent: Zig uses `const`/`var` for both
  locals and top-level declarations, and JavaScript/TypeScript use `const`
  for immutable bindings.
- **Cost:** models trained on Rust will write `let`. E0108 and its
  auto-fix make that a one-round repair; the LLM eval tracks how often it
  happens.
