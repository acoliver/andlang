# Conformance suite

## Purpose

Every normative rule in the specification is checked by at least one test,
and every test names the rules it checks. Coverage is computed from the spec
labels, so untested rules are visible.

## Layout

```
tests/
  run/            programs that compile and run; stdout, stderr and exit code checked
  compile_fail/   programs that must be rejected with specific diagnostics
  check/          programs that must type-check (no run), including warnings checks
  maturity/       larger programs (see maturity.md)
```

Subdirectories mirror spec chapters: `tests/run/types/int_overflow_add.and`.

## Test file format

Headers are `//` comments at the top of the file:

```andlang
// spec: types.int.overflow
// profile: core
// since: v0.02
// exit: 101
// stderr-contains: panic: attempt to add with overflow
fn main() {
    var x: u8 = 250
    x += 10
}
```

```andlang
// spec: own.move
// expect-error: E0505 at 7:13
fn consume(take s: String) {}
fn main() {
    const s = String.from("a")
    consume(take s)
    println(s)
}
```

| Header | Meaning |
|---|---|
| `spec:` | one or more rule labels, comma-separated (required) |
| `profile:` | `core` or `full` (default `core`) |
| `since:` | milestone at which the test must pass |
| `until:` | last milestone whose behaviour the test checks, for a rule a later milestone changed (with a decision-log entry); stage0 implements v0.09 and the self-hosted compiler v0.2 |
| `stdout:` / `stdout-file:` | exact expected stdout (inline, `\n`-escaped, or a sibling `.out` file) |
| `stderr:` / `stderr-contains:` | expected stderr |
| `exit:` | expected exit code (default 0) |
| `command: test` | run the fixture with `andlang test` (and its compile errors with `andlang test`, not `check`) |
| `args:` / `stdin:` / `stdin-file:` | program inputs (`stdin:` is escaped like `stdout:`; without either, stdin is empty) |
| `expect-error: CODE at LINE:COL` | a required diagnostic (repeatable) |
| `expect-warning: CODE at LINE:COL` | a required warning (repeatable) |
| `no-other-diagnostics` | fail if any unlisted diagnostic appears |

## Rules

1. Each new spec rule needs a positive test and, where the rule rejects
   programs, a negative (compile-fail) test.
2. Each diagnostic code in [`../spec/errors.md`](../spec/errors.md) needs at
   least one compile-fail test, and each machine-applicable fix needs a test
   that applies the fix and checks the result compiles.
3. Tests are small and test one thing. Larger behavior belongs in maturity
   programs.
4. A test is never deleted to make a milestone pass; it can be marked
   `since:` a later milestone with a decision-log entry.

## Coverage report

`tests/harness` produces:

- per-label status: tested and passing, tested and failing, untested;
- per-error-code status;
- per-milestone pass rate.

**Gate for v0.1:** 100% of `[core]` labels tested and passing; 100% of core
error codes tested.

## Differential and semantic checks (from v0.2)

- Compare compiled and interpreted runs ([sem.diff]) on the applicable
  fixtures. Exit code, stdout, stderr and panic text must agree.
  Record refusals separately and name any [foreign model](../design/executable-core.md)
  a run requires. A refusal cannot count as a match.
- At v0.4, the [LLVM plan](../roadmap/post-0.1.md#v04-llvm-backend-for-development-and-release)
  calls for nightly comparisons of generated programs across C, LLVM
  and the interpreter.
- Compare the interpreter with the executable Rocq model on common
  inputs ([sem.model]). Run unsafe and library tests with the planned
  `--check-ub` mode. These checks extend beyond the current
  [v0.2 interpreter gate](../roadmap/v0.2-plan.md).
- By [0.9](../roadmap/post-0.1.md#09-first-public-release), the Rocq
  model must cover every core ownership rule. All `std` packages must
  pass `--check-ub` and bounded model checking. Report the bounds used.

Conformance tests exercise specific examples. The [library release check](../roadmap/formal-plan.md#standard-library-proofs-before-10)
also requires independent proof replay for every shipped implementation
before 1.0.

## External suites to adapt

| Suite | Use |
|---|---|
| *Writing a C Compiler* (Nora Sandler) test suite | Model for incremental, stage-gated tests; adapt its programs per chapter where they map to Andlang features |
| *Crafting Interpreters* Lox test suite | Feature organization (assignment, block, call, closure, for, if, ...); also used directly by the `lox_interpreter` maturity program |
| Rust UI tests (`tests/ui`) | Inspiration for compile-fail coverage of ownership rules; tests are rewritten, not copied |
