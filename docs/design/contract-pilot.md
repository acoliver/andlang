# The gate 4 pilot: from a clause to replayed evidence

Status: design, adopted as D030 on 2026-12-08 by the compiler lead. It
is for gate (b)4 of [`../roadmap/v0.2-plan.md`](../roadmap/v0.2-plan.md)
and item 2 of section 4 of
[`../roadmap/formal-plan.md`](../roadmap/formal-plan.md). The [generated-Core pilot](../../formal/pilot/README.md) now covers
`byte_is`, the [first-edge and full recursive `same_bytes` proofs](../../formal/pilot/SameBytes.md),
and [`bytes_at` implementation (I) and adequacy (A)](../../formal/pilot/BytesAt.md)
on generated Core. A source-level weakening refutes the generated A goal
in Rocq and produces an interpreter-observed `bytes_at` witness. Report
rows are implemented, and the specification says what a panic in a
clause is (decision 7).

## What the gate asks

For `Lexer.byte_is` and `Lexer.bytes_at` in `compiler/src/lexer.and`:

- **Implementation (I).** No overflow, no access out of bounds, and the
  `ensures` clause holds on return. The evidence is a Rocq replay of
  goals generated from the compiler's own code, with its premises named
  ([`formal-verification.md`](formal-verification.md) section 6.1).
- **Adequacy (A).** The result of `bytes_at` is determined by its
  contract. A weakened contract (the result only implies a match) is
  reported `weak`, with a witness the interpreter replays (formal plan,
  sections 2.1 and 2.3).

The contracts are written and run (dcd44cd6): they are checked on every
source file of the repository, and a wrong body fails them. The `byte_is`
proof below concerns the exported Core, not the source-to-Core translation.

## Initial measurements

Measured on 127b6648, with both compilers built at fe5df4a0; the two
differ only in `CONTRIBUTING.md`.

**How a clause is lowered.** The checker turns a clause into
`if contracts_on { if !(clause) { fail } }` inside the function's body.
In the core that is a `contracts_on` test, the clause's operations in
the function's own blocks, and a terminator
`contract_fail("<text>", <function>)`. A clause is identified by its
kind, its text and the name of its function. A site is a file, a span
and a desugaring rule; `andlang core` prints only the rule.

**The three functions in the core.** `andlang core compiler` stopped at
a foreign function when these numbers were taken, so they are from a
standalone copy of the three functions with a `main` that calls them.
Compiled by stage0, compiled by the self-hosted compiler and
interpreted, the copy prints the same line. Since a refusal became a
matter of one function (step 1), the dump of the compiler itself gives
the same numbers for all three, and the same operations and statements.

| Function | Blocks | `add.usize` | `sub.usize` | `text.ByteAt` | Calls | `contract_fail` |
|---|---|---|---|---|---|---|
| `Lexer.bytes_at` | 26 | 4 | 1 | 2 | 1 | 2 |
| `Lexer.byte_is` | 13 | 0 | 0 | 2 | 0 | 1 |
| `same_bytes` | 15 | 2 | 1 | 2 | 1 | 1 |

Together they use 15 operations (`add.usize`, `sub.usize`, `call`,
`const`, `contracts_on`, `eq`, `ne`, `lt`, `le`, `gt`, `not`, `get`,
`load`, `text.ByteAt`, `text.Len`) and 5 other statements (`store`,
`branch`, `goto`, `ret`, `contract_fail`).

**The weakened contract at run time.** With every contract checked, on
the same copy, compiled and interpreted alike:

| Contract of `bytes_at` | Body | Result |
|---|---|---|
| as written | as written | prints `true false false true false` |
| as written | returns `false` | `postcondition failed`, status 101 |
| weakened to `!result \|\| (...)` | as written | prints `true false false true false` |
| weakened | returns `false` | prints `false false false true false`, status 0 |

So the weakened contract admits two bodies whose results differ, and
no check that runs today can tell.

**Loop invariants are not in the language yet.** `while c invariant e`
is E0200 in both compilers ([contract.loop] is a `[full]` section).

**A clause that panics.** [contract.check] said a panic while a
contract is evaluated "is reported as the contract failing" (changed
since; see decision 7). Both
compilers and the interpreter report the panic itself: an `ensures`
that indexes past the end gives `index out of bounds` at the indexing
function, and a `requires a - b < 10` with `a < b` gives `attempt to
subtract with overflow` at the clause. When this was measured no
fixture pinned either reading: of the nine run fixtures with a clause or an invariant, none
expects a panic from inside a clause, and the two maturity programs
with clauses have no expected standard error.

**Running the compiler under the interpreter.** At first the compiler
was refused before running, at `realpath`, a C function `packages.and`
declares itself. It declares three more (`free`, `atof`, `strtof`), and
its own interpreter declares 20 of the runtime's functions in
`interp_host.and`, where only the library's declarations of them are
bindings. Two scratch copies were measured, each with the three
functions that call those four C functions replaced by stubs:

- With the code of `interp_host.and` removed as well, and one stub in
  place of `host_call` that stops if it is called, `andlang interp COPY
  -- lex FILE` ran, and printed what the compiled `lex` prints.
- With `interp_host.and` kept, and only its 20 declarations replaced by
  ordinary functions, the copy was refused before running: `a pointer to
  the bytes of text`, in `interp_host.span`, which `lex` never calls.

So a program was refused for having a function the interpreter could not
run, called or not. That rule is changed (step 1): a function is refused
when a run calls it. Of the 4022 functions in the compiler's core, 8
refuse: `canonical`, `parse_float` and `parse_f32` (at `realpath`,
`atof` and `strtof`), and in `interp_host.and` `span`, `host_call`,
`host_env`, `host_fs` and `host_command`. `andlang interp compiler --
lex FILE` runs the compiler as it is. On four files it prints exactly
what the compiled `lex` prints, with the same status: the two run
fixtures whose tokens include raw and multi-line strings (`escapes.and`
and `string/strings.and`, 2 raw and 1 multi-line each), which are the
tokens whose lexing calls `bytes_at`, and two of the compiler's sources
that have neither (`lex_strings.and`, 11914 bytes, and `lexer.and`,
23146 bytes). The interpreted runs took 1.6 to 3.0 seconds a file.

**A Rocq spike.** Outside the repository: a semantics for the 9
operations and 4 terminators `byte_is` uses, its 13 blocks copied by
hand from the dump, and one theorem with a corollary: for every source,
every byte and every index that is not negative, the run returns, and
returns what the clause says. The file is 181 lines, the theorem uses no
axiom (`Closed under the global context`), and its proof fails when the
comparison of the byte is removed from the copied body. Integers are
unbounded in the spike, which `byte_is` does not notice: it has no
arithmetic.

## Decisions

### 1. A clause is a function of the core

Each `requires`, `ensures` and `invariant` clause is lowered once, as a
core function that returns `bool`. Its parameters are the slots the
clause can read: the function's parameters, `result` for an `ensures`,
and the values `old` saved. The function's own core tests
`contracts_on`, calls the clause function, and goes to `contract_fail`
if it returns false.

- The checker records each clause check it builds in the body: the
  expression of the check, the clause's condition, its kind, text and
  place, and the locals it may read. The lowering finds a clause by
  that record. It does not recognise the shape of the generated `if`.
- The checked IR is unchanged, and so is the C: `ir`, `flow` and
  `emit-c` still print what stage0 prints.
- A clause function runs in a copy of those slots, read by the same
  rules as in its function. It owns nothing and destroys nothing.
- For reporting it is not a frame: a panic inside a library function's
  clause is still reported at the call that entered the library.

Why: adequacy is a statement about the contract without the body (2.1
of the plan), and a witness needs the clause evaluated on a result the
body did not return. Neither is possible while a clause is a few blocks
in the middle of its function.

### 2. Identities

- **Clause:** what declares it, its kind and its position among the
  clauses of that kind there, in source order: `ensures.0 of
  u0:lexer:Lexer.bytes_at`. What declares it is named with its module,
  and as `Trait.method` for a trait's method, `Type.method (impl Trait)`
  for a method of a trait impl, the type for an invariant, and the
  template for an instance of a generic function. The printed name of a
  function is not enough: two modules can each have a `clamp`, and two
  traits can give one type a method of the same name. An inherited
  clause is the trait method's, in every impl that checks it.
  `contract_fail` carries the clause in place of the text, which becomes
  a property of the clause. Implemented: `andlang core` lists the
  clauses of a program, and a test pins the cases above.
- **Check site:** an operation or terminator at which a run can end
  with a panic of its own. By the interpreter's code those are: integer
  arithmetic, negation and the integer methods `abs` and `pow`
  (overflow, division by zero, a shift out of range); `bound` (an
  index); `range` and `text_range`; the text operations `ByteAt`,
  `ToDigit` and `StringTruncate`; an allocation (capacity overflow); a
  call, a call of a function value and a drop (the callee can fail, and
  a library callee's failure is reported at the call); and the
  terminators `abort` and `contract_fail`. A conversion is not one:
  neither `as` nor `as!` stops in the interpreter. `exit` ends a run
  without failing. An operation that can only stop at undefined
  behaviour is outside the pilot's fragment, and no goal is generated
  for a function that has one. The classification is one function of
  the core, and the interpreter refuses (invalid core) to panic at an
  operation it does not mark, so every panicking fixture tests it.

  A site is named by its function, its desugaring rule, its position
  and, where those repeat, a counter:

  - *Function:* named as a clause's owner is. An instance of a generic
    function adds its type arguments, because the core has one function
    per instance: a clause belongs to the template, a site to the
    instance that can fail there. A lifted closure is named by its
    function, `.closure` and the closure's position.
  - *Position:* the line of the site's span, counted from the line of
    the function's `fn`, then its column and the span's length in
    bytes: `+3:16/5`. Counting from the function is what makes an edit
    above it change none of its identities. The length separates
    `a + b` from `a + b + c`, which start at the same place.
  - *Code the function checks but does not contain.* Measured: there
    are two cases. An inherited clause is written in the trait's
    declaration, and its code is lowered into each impl's method, so a
    division in it is an operation of the method with a span in the
    trait. An invariant's code is a core function of its own already,
    and only the `contract_fail` of a method that checks it has a span
    in the invariant. A position that is not inside the function's own
    source is counted from the declaration that owns the clause, and
    the name says so: `+1:17/12 of u0:shapes:Shape.area`. The
    declaration is found by the checker's clause records, not by
    looking for the shape of the generated code. When clauses become
    functions of the core (decision 1) a clause's sites are that
    function's, and this rule is left with the `contract_fail` and the
    `old` snapshots.
  - *No position.* The drops at the end of a scope and the jumps of
    blocks the lowering closes have no span. Such a site is named by
    its rule and a counter alone.
  - *Counter:* sites of one function with the same rule and position
    (a `defer` body is lowered on each exit that runs it) are numbered
    in the order of the function's blocks and operations.

  Measured on the compiler's own core, with a scratch build whose dump
  prints each site's span and a script that classifies operations by
  their printed form (the implementation's count is to be compared
  with it): 35,216 sites in the 3,450 functions that have one, of
  4,046. By kind: 17,331 calls, 10,435 drops, 3,293 arithmetic, 2,643
  bounds, 1,022 ranges, 207 allocations, 181 aborts, 96 text
  operations, 4 negations and the 4 contract failures. 4,353 have no
  position, all of them drops. With function, rule and span as the
  name, 5,611 sites need a counter: 5,553 drops, 36 bounds and 22
  calls. Leaving the rule out of the name makes that 5,846, and
  leaving out the length 6,022, so both stay in. Apart from drops, 58
  sites repeat, never more than three with one name. The pilot's three
  functions have 20 sites (10, 3 and 7), each with a position and none
  repeated.

  So the counter is, in practice, how a drop is told from the other
  drops of the same scope end. It is the order of the function's
  blocks and operations, which an edit inside the function can change;
  that is accepted, since such an edit makes the function's evidence
  stale whatever its sites are called.

`andlang core` prints both. A `site` row starts with its function, block
and operation offset (the terminator follows the last operation). Those
numbers locate it in this dump; the quoted name is its identity. The
counter starts at `#0` and is printed only for repeated keys. These are
the identities of section 2.4 of the plan for this fragment. The form
that crosses packages is decided with the `.andi` formats in v0.3.

### 3. A goal is a statement about runs of the core

The run-time checks are in the core, so the core needs no second
reading as a formula. For a function `f` and every entry state `e`
that is well formed:

| Goal | Judgment | Statement |
|---|---|---|
| a site is safe | I | if `e` satisfies every `requires` of `f`, no run of `f` from `e` fails at that site |
| a clause holds | I | under the same condition, no run reaches `contract_fail` of that `ensures` |
| a call is permitted | I | under the same condition, no run reaches `contract_fail` of a `requires` of the callee at that call |
| a clause is defined | I | where the clause is evaluated, its clause function does not fail at a site |
| the result is determined | A | if `e` satisfies every `requires`, and every `ensures` clause function returns true for `e` with result `r1` and with result `r2`, then `r1 = r2` |

"No run" is for every amount of fuel, so a loop needs no bound and
divergence is not excluded (D023 section 2.2). Whether a `requires`
holds is the truth of its clause function at `e`. The determined goal
mentions only clause functions: the body is not in it. In the `bytes_at`
slice the requires has no clause function; a separate theorem shows its
inline Core check rejects precisely the entries excluded by the Rocq
premise (with checks on and sufficient fuel).

The loop of `bytes_at` needs an invariant, and the language has no
loop invariant yet. The invariant is stated in the Rocq proof, and the
report says so as a source gap (D023 section 6.1).

### 4. Export and replay

- `andlang core --rocq FUNCTION...` prints the named functions, the
  clause functions and the functions they call as terms of one Rocq
  inductive type, and one `Definition` of type `Prop` per goal, named by
  its identity. An operation outside the fragment is refused by name,
  and its goals are `unsupported`.
- `formal/pilot/` holds the semantics of the fragment (the 15 operations
  above, with `usize` arithmetic that fails outside its range), the
  exported file, and proofs written by hand. A proof is a term whose
  type is the exported `Definition`, so it cannot restate the goal.
  The audit `formal/` already runs applies: nothing admitted, no axiom,
  `Closed under the global context`.
- A test in the compiler's suite exports again and compares with the
  committed file, so the proofs are about the code as it is. A change
  to `lexer.and` that changes a term changes a file under `formal/`,
  which starts the replay workflow.

This is proof by hand-off (row 7 of the plan's matrix). No solver is
involved.

### 5. A witness is an observed call

`andlang interp --observe FUNCTION` runs a program as usual and writes,
for each call of the function, its arguments and its outcome to a file.
With `--alternative VALUE` it also evaluates every `ensures` clause
function of that call with `result` replaced by the value, and records
whether each returned true.

- A **weak** witness is one record: a call whose `requires` held, whose
  returned result and the alternative differ, and for which every
  `ensures` returned true both times. The interpreter observed it; no
  solver answer is trusted (2.3 of the plan).
- The entry state is one the real program reached through its real
  callers. No value is constructed by the tool, so nothing has to know
  how a `Lexer` or a `List` is laid out.
- In the lexer pilot's finite differential check, the Rocq fragment runs
  the exported Core with contracts on for 20 recorded calls of
  `Lexer.byte_is` and `Lexer.bytes_at` (10 calls per alternative). It
  computes the interpreter's result and the clause outcomes for both the
  actual result and the supplied alternative; see premises 1 and 2 below.
- Finding no witness proves nothing. Determination is established by
  the goal of decision 3, not by the search.
- A run that ends in a refusal has no result, and is no witness.

The [observed calls](observed-calls.md) implementation covers scalar
free functions and shared methods with a direct receiver text projection
and shared by-value scalar or `str` parameters. Text evidence contains
byte-exact table indices, not guest addresses. The interpreter uses the
same specialized Core in scratch frames and substitutes only the result
capture. Projected ensures may call isolated non-generic `pure` free
functions returning `bool`, transitively and recursively; an alternate
arithmetic, bounds or inline callee precondition failure refuses the report.
The isolation check excludes methods, generics, impure callees, extracted
clause helper calls, dynamic places and `old`. The target's own `requires`
are not replayed. The outside replay checks published JSON for both a weak
witness and a rejected alternative.

For the pilot the program is the compiler lexing a file, through the
callers in `lex_strings.and` (D023 section 6.1), so the interpreter has
to run the compiler (step 1 below).

### 6. The report

The [report format](../../formal/pilot/Report.md) fixes the spelling. The
hand-written goal ledger is checked against the compiler's site, clause
and predicate identities; generated bindings type-check the cited theorems
at the exported goals and audit assumptions. The compiler suite checks
freshness of both generated files.

On the real package all 20 implementation and adequacy rows are
`conditional` on the premises below, including both inline requires sites:
for each, the body theorem covers satisfying entries and a separate
rejection theorem covers violating entries with checks on. Under the
weakened `bytes_at` contract, observation yields a `weak` determination row;
its other nine rows are `not-requested` because its Core changes. The loop
invariant of decision 3 is recorded as a source gap.

### 7. A panic in a clause is a panic

[contract.check] changes to say what the three implementations do: a
panic while a clause is evaluated is reported as that panic, where it
happened, with status 101 as for a failed contract. That a clause
cannot panic where it is evaluated is a goal of its own (decision 3),
not a meaning given to the clause. A run fixture pins it.

Done: [contract.check] says so, and two run fixtures pin it on both
compilers and the interpreter. In `contract/requires_panics.and` the
`requires` itself overflows; in `contract/ensures_panics.and` a function
the `ensures` calls indexes past the end. Each reports the panic at its
own place and not a failed contract. At `--contracts=safety` and `none`
the clause is not evaluated, so neither program panics.

## Premises, named

A `conditional` row of the pilot rests on these, and says so:

1. **`core-fragment`:** the Rocq fragment models the operations of
   [sem.core] used by the exported Core. The 20-call differential check
   exercises `Load`, `Store`, `GetSrc`, `Len`, `ByteAt`, `Gt`, `Lt`, `Le`,
   `Eq`, `Ne`, `Not`, `ContractsOn`, `ConstUsize`, `ConstBool`, `AddUsize`,
   `SubUsize`, `CallEnsures`, `CallTextEnsures`, `CallLinked`, `CallSelf`,
   and the `Goto`, `Branch`, and `Ret` terminators, as reached by these two
   functions, their clauses, and the linked `same_bytes` helper. It does
   not test operations outside those executions or prove this premise.
2. **`core-export`:** the exported terms are the Core the interpreter
   runs. The compiler under test prints it; the same finite check tests
   agreement on results and clause outcomes, not the premise in general.
3. **`str-length`:** a `str` is at most `usize.MAX` bytes long. It is a
   condition on a well formed entry state, stated in the goals.
4. **`usize-64`:** the fragment models 64-bit `usize`; the goals say
   nothing about any other width.

Premises 1 and 2 are what D023's `E` and a single mechanised semantics
remove. Until then the pilot's result is about the core, as D023
section 1.4 requires of a report without `E`.

## Order of work

Each step ends with its tests, mutants of the new rules, and every run
fixture still identical interpreted and compiled.

1. The interpreter runs the compiler's `lex` command. Done, in two
   parts: host bindings for the runtime's last four functions
   (arguments, the environment, and the conversion `CStr.to_string`
   uses), and refusal by function, when a run calls it. A test compares
   the interpreted `lex` with the compiled one on three sources.
   Declared models (formal plan 2.5) for `realpath`, `free`, `atof` and
   `strtof`, and a rule for a program that declares the runtime's
   functions itself, are still gate 2's work; the pilot does not wait
   for them, since `lex` calls none of those functions.
2. Identities (decision 2), with the clause records of decision 1. Done
   for clauses: the checker records each clause check it builds, the
   core has a table of clauses, and a contract failure refers to one.
   The core classifies check sites (`core_sites.and`). When an operation
   panics, the interpreter checks both the operation and the calls and
   drops through which the panic propagates. A missing mark is invalid
   core (status 70), not a program panic (status 101). This does not
   change the source location reported to the program.
   The `owner` rows of the core dump name functions and instances;
   closures add their position relative to the enclosing declaration.
   The `site` rows name marked operations and terminators. Their tests
   move declarations independently, including an inherited trait clause
   and the invariant of a type declared in another module. A generated
   call that checks an invariant has no written call position; the
   failure itself names the position in the invariant's declaration.
3. Clause functions (decision 1). The core extracts read-only scalar
   conditions in a user's own `requires` and `ensures`. A `predicate`
   row links a specialized boolean function to its declaration clause.
   The caller still decides whether contracts are enabled and reports
   the clause failure. For `charged` and `waived`, only integer and
   boolean slots are passed. A shared receiver's postcondition may
   also read the length or a byte of a direct `str` field. The parent
   passes the field once, not the receiver. `Lexer.byte_is` uses this
   path: the byte read stays behind the predicate's bounds comparison.
   A shared receiver's own postcondition can also capture a by-value
   `str` parameter and call a non-generic `pure` free function returning
   a boolean or integer, with admissible by-value arguments. This
   extracts `Lexer.bytes_at`'s `ensures`: its helper calls `same_bytes`
   only when the bounds guard succeeds, and `same_bytes` still checks
   its own precondition. Preconditions that read text or call functions
   (including those of `bytes_at` and `same_bytes`), clauses with `old`,
   dynamic projections or unsupported calls, and library and inherited
   checks stay inline.
4. `--observe` and `--alternative` (decision 5). The outside replay in
   `formal/cases/adequacy` observes `charged(100, 30, 2)` returning 68.
   Its postcondition also accepts 70; the exact fee clause rejects it.
   The interpreter also records the direct text field and scalar inputs
   used by `Lexer.byte_is`, not the whole lexer. On `/**/ /` a false
   alternative is either the actual result or fails the postcondition.
   For `Lexer.bytes_at`, the raw-string caller on `r#"a"#` passes `"#`
   at offsets 3 and 4. The real ensures rejects each different result;
   a scratch weakening accepts both at offset 4 and produces a weak
   record with alternative `false`. The same run's offset 3 still
   rejects alternative `true`. These are observations, not determination.
5. [`formal/pilot/`](../../formal/pilot/README.md) exports the real `byte_is`
   body and its linked `ensures.0` from the self-hosted Core dump. The
   compiler suite regenerates the terms and compares bytes. Rocq proves
   that the body returns the byte match without fault given sufficient
   fuel, and that the predicate accepts exactly that result. This first
   slice uses a two-function translator, not the general CLI of decision 4.
6. The separate `same_bytes` export includes the inline requires and
   the actual self-call. Rocq proves pre-call safety and progress, and
   preservation and strict decrease at that edge. A second goal runs fresh
   recursive frames and the actual return continuation and proves that the
   result is equality of the remaining byte slices, with a finite depth bound.
   A rejection goal covers well-formed entries outside the precondition:
   with checks on they time out or fail the requires, but never fault.
7. [`bytes_at`](../../formal/pilot/BytesAt.md) exports its complete cyclic
   body and linked `ensures.0` helper, which calls the generated
   `same_bytes` code. Rocq proves the body judgment (I), helper exactness,
   ensures on return and clause-only determination (A) for both check
   settings; it also connects the requires premise to the actual inline
   check. The loop invariant is in Rocq, a source gap. A weakened source
   ensures is extracted and refutes A in Rocq; step 4 checks the separate
   observed witness. These proofs are conditional on the Core fragment and
   dump reflection, not correspondence with the compiler or interpreter.
8. [Report rows](../../formal/pilot/Report.md) are generated and checked
   for the real package.
9. [contract.check] is changed and two run fixtures pin decision 7.

## Not in the pilot

A `verify` command, a solver, generated proofs, loop invariants in the
language, `ghost` and `proof` items ([contract.ghost]), witnesses
built from a solver's model, and any function beyond these three.
