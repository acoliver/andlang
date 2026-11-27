# 20. Semantics and verification of the language [sem]

Decision D017, tiers 0 and 4. This chapter says how the meaning of Andlang
programs is defined precisely, how the design is proved sound, and how the
compiler is kept faithful to that meaning. Unlike chapter 19, it concerns
the language and its implementation, not user programs.

## 20.1 Core language [sem.core]

- The **core language** is a small, explicitly typed language with:
  functions, `copy`/move structs and enums, integers and floats, raw
  pointers (in `unsafe`), `loop`/`break`/`return`, `match` on enum tags,
  explicit `move`, `copy`, `borrow`, `borrow_mut`, `drop` operations, and
  explicit run-time checks (`check_overflow`, `check_bounds`,
  `check_contract`).
- Every surface feature (`for`, `?`, `if let`-style `is`, `const-else`,
  string interpolation, method calls, operator traits, closures, generics
  after monomorphization, `defer`, implicit drops, contracts) is defined in
  the spec by a **desugaring** to the core language. Each desugaring is a
  labeled rule (for example `sem.desugar.for`) with conformance tests.
- The compiler's lowering passes follow the same desugarings. The
  monomorphized IR with explicit drops planned for stage0 is an
  implementation of the core language.
- The core language is not exposed to users and has no stability promise of
  its own; its definition is versioned with the spec.

## 20.2 Reference interpreter [sem.interp] [full]

`andlang interp` executes the core language directly, following the spec
rule by rule and preferring clarity to speed.

- **Three jobs, one implementation:**
  1. **`comptime` evaluation** ([ct]): the compiler evaluates compile-time
     code with this interpreter, so compile-time and run-time semantics
     cannot drift.
  2. **Semantics oracle:** the conformance suite runs every `tests/run`
     program both compiled and interpreted; stdout, stderr, exit code and
     panic messages must match exactly ([sem.diff]).
  3. **Undefined-behavior checker** (like Rust's Miri): with
     `--check-ub`, every memory access is checked: bounds and provenance
     of raw pointers, use after free, uninitialized reads, misaligned
     access, data races (vector clocks), and violations of the aliasing
     rules by `unsafe` code ([ub.*]). Any undefined behavior listed in
     appendix A is reported with a backtrace instead of executing.
- `andlang test --interp` runs a package's tests under the interpreter;
  `--check-ub` is recommended in CI for packages containing `unsafe`.
- FFI calls from the interpreter go through a libffi-style bridge; memory
  passed to C is marked as escaped and is no longer checked precisely.
- The interpreter is written in Andlang as part of the self-hosted compiler
  (v0.2). Stage0 does not include it.

## 20.3 Mechanized soundness model [sem.model]

A Rocq (formerly Coq) formalization lives in `formal/` and is kept in CI.
Rocq is used because the certified pipeline ([sem.certified]) composes with
CompCert's Rocq proofs, and Iris (used for tier 4b) is a Rocq framework
(decision D019).

**Tier 4a (before v0.2).** The model covers the **ownership core**:
functions, structs, moves, copy types, second-class borrows (shared and
`mut`), scoped types including propagation through type arguments
([own.scoped.types]), derived returns ([own.ref.return]), and the law of
exclusivity ([own.excl]). The theorem to prove:

> **Type safety.** If a closed core program passes the type, move and
> borrow checks and contains no `unsafe`, then executing it either
> terminates, panics, or runs forever, and never reaches a state the
> semantics classifies as undefined behavior.

Proved in the usual way, as progress and preservation over a small-step
operational semantics whose memory model matches the interpreter's.

- The model's semantics is executable (Rocq definitions can be evaluated
  and extracted),
  and a CI job runs the core-language conformance tests through it and
  through the interpreter, comparing results. This keeps the paper model,
  the interpreter and the compiler tied together.
- The exclusivity checker (v0.2) is implemented only after the model's
  rules are stated and the proof is complete for the core. If the proof
  fails, the spec changes first.
- The model's rules are written so the spec text can cite them: each
  inference rule in Rocq carries the spec label it formalizes.

**Tier 4b (after 0.9).** Extend the model to origins, closures, `dyn`,
threads and `Send`/`Sync`. Then prove, in the style of RustBelt (Iris
separation logic), that `std` types built with `unsafe` (`List`, `Box`,
`Rc`, `Arc`, `Mutex`, `Cell`, `RefCell`) are **safely encapsulated**: no
safe program using them can cause undefined behavior.

## 20.4 Compiler assurance [sem.compiler]

The soundness model shows the *rules* are right. Separate measures show the
*compiler* implements them, from cheapest to most expensive:

| Measure | What it gives | When |
|---|---|---|
| Conformance suite with spec labels ([`../../evals/conformance.md`](../../evals/conformance.md)) | every rule tested | v0.01 onward |
| **Differential testing** [sem.diff]: compiled vs interpreted results on all run tests; stage0 vs self-hosted output | catches miscompilation where the two disagree | v0.2 |
| **Random program generation**: a Csmith-style generator of well-typed, UB-free Andlang programs run through compiler, interpreter and both backends | finds optimizer and lowering bugs at scale | v0.3 |
| **Diverse double-compiling** of the bootstrap (D. A. Wheeler): build the compiler with stage0 and with the self-hosted compiler, rebuild each with itself, and require identical output | evidence against a compromised or miscompiling bootstrap ("trusting trust") | v0.1 (part of the fixed-point check) |
| **Translation validation** of selected passes in the normal (LLVM and native) pipelines: for each compilation, a checker verifies that the pass's output refines its input (as CompCert does for register allocation) | per-compilation evidence for optimized builds, which the certified pipeline does not cover | after 0.9 |
| **Certified pipeline** ([sem.certified]): verified core checker and core-to-Clight translation, composed with CompCert | proof that compiled code behaves as the core semantics says | 0.9 (D019) |
| Fully verified front end (parser through desugaring) | removes the front end from the trusted base | research goal; not scheduled |

### Background: CompCert and CakeML

- **CompCert** is a C compiler written and proved correct in the Rocq (Coq)
  proof assistant (Xavier Leroy et al., INRIA; first released 2008). Its
  theorem: if the source C program has defined behavior, the generated
  assembly behaves as the C semantics says. In Csmith's large random-testing
  campaign (Yang et al., PLDI 2011), CompCert was the only compiler tested in
  which no wrong-code bugs were found in its verified middle end; bugs were
  found only in unverified parts (the front end, and its assumptions about
  the assembler). It is used commercially in avionics and nuclear-energy
  software, sold by AbsInt.
- **CakeML** is a dialect of Standard ML with a compiler verified in
  HOL4. It is verified **end to end**: the compiler is proved correct and
  then compiled by itself inside the logic ("bootstrapped in the logic"), so
  the actual executable compiler binary carries the proof, down to machine
  code for several architectures. It also comes with verified I/O and a
  verified garbage collector.
- **What they mean for Andlang.** Because Andlang already lowers to a
  small core language and emits C, the cheapest route to a verified
  compiler is CompCert's: prove our own translation from the core language
  into CompCert's Clight and reuse CompCert's proof from Clight to
  assembly ([sem.certified]). The front end above the core language stays
  outside the proof and is covered by re-checking and differential testing. CakeML
  is the model if a fully verified Andlang compiler is ever attempted: a
  compiler for the core language written in Rocq, proved against the
  [sem.model] semantics. Andlang's planned route to a verified compiler is
  [sem.certified].

## 20.5 Certified pipeline [sem.certified]

Decision D019. `andlang build --certified` (0.9) produces a binary with a
machine-checked correctness argument:

```
surface Andlang
   │  untrusted front end: parse, resolve, type/move/borrow check,
   │  monomorphize, desugar  (tested: conformance + differential)
   ▼
core program ──► verified core checker (Rocq, extracted)
                    │  proved: accepted + no unsafe ⇒ no UB   [sem.model]
                    ▼
                 verified core → Clight (Rocq, extracted)
                    │  proved: Clight program behaves as the core program
                    ▼
                 CompCert: Clight → assembly
                    │  proved: assembly behaves as the Clight program
                    ▼
                 assembler, linker (trusted)
```

- **Theorem (end to end):** for a core program accepted by the verified
  checker, every observable behavior (I/O trace, exit status, panic) of the
  produced assembly is a behavior of the core program under [sem.core]. For
  programs without `unsafe`, the core program has no undefined behavior, so
  this covers all executions.
- Contract checks, overflow checks and bounds checks are explicit core
  operations, so the theorem covers them: a certified binary checks exactly
  what the semantics says it checks.
- FFI calls are modeled as external events, as CompCert models external
  calls; correctness of the C code called is outside the theorem.
- Certified mode supports the targets CompCert supports (x86_64, aarch64,
  RISC-V, ARM, PowerPC). It requires a CompCert installation; commercial
  use of CompCert requires a license from AbsInt.
- The model in `formal/` grows in stages: ownership core (v0.2), full core
  language including drops, enums, `match`, raw pointers and checks (v0.6),
  core-to-Clight translation and its proof (v0.8), end-to-end theorem and
  `andlang-certify` release (0.9).

## 20.6 What is trusted [sem.tcb]

The assurance argument depends on, and does not check: the C compiler (or
LLVM) used for code generation, unless certified mode ([sem.certified]) is used; the
Rocq kernel, OCaml extraction; the operating system and hardware; and the correctness of
`unsafe` code not yet covered by tier 4b proofs or `--check-ub` runs. Each
release's notes list the current state of every tier.
