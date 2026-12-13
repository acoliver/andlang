# Executable core for Andlang v0.2

Status: design for gate (b)2 of
[`../roadmap/v0.2-plan.md`](../roadmap/v0.2-plan.md), being implemented
in slices. **561 of 567 applicable run fixtures match by default.**
That includes all six `andlang test` fixtures. The remaining six refuse
an unmodeled C function by name. With the specific models selected,
all six match in a separate conditional comparison. The Rust harness
checks status, stdout and stderr against both the compiled programs
and the fixture expectations. Implemented so far:
functions of the program over integers, floats (each `f32` operation
rounded to `f32`, as `const_ops.float_op` does for constants), booleans,
`char`, `str`, `String`, and tuples, arrays, views and structs of them
(a struct with invariants among them: its checks are calls the checker
puts in its `pub` methods), and enums of them, `Option` and `Result`
among them (a `()` payload is held as the unit value); boxes, held as
their contents, so that a type can hold itself through one; references,
shared and `mut`, which are the address of their place, as are `ref` and
`mut ref` bindings, with the indices of the place as they were when the
reference was made; views (`[T]`), which are a pointer to their first
element and a length, so that an element of a view, and the variable of
a `for` over one, is the element viewed, to read and (through a `mut`
view, or in `for x in mut xs`) to write; pattern bindings, which are a
copy of the matched part if its type is copy and otherwise the part
itself, where the compiled program binds a pointer (a place matched
without moving, or what a reference refers to); statics, each one object
for the whole run with the value it was checked to have, so that its
address is the same from every function ([items.static]); locals; `main`
returning `Result`, whose `Err` is written as the compiled program
writes it; calls, with `mut` arguments, of functions of the program and
of the standard library (a panic in the library is reported at the call
that entered it, as in the compiled program); checked arithmetic, unary
operators and comparisons; the integer methods (`abs`, `pow`, `min`,
`max`, `wrapping_*`, `checked_*`, `saturating_*`, the bit counts) in
`compiler/src/int_methods.and`, as the runtime's helpers compute them;
`as` and `as!` to integers; `&&` and `||`; `if`, `loop`, `while`, and
`for` over a range, the elements of an array or view, the bytes,
characters (with their offsets) or lines of a `str`, or the pieces of
`split`; `break` (with a value), `continue` and `return`; `defer`, run
on every exit but a panic; `match` and `is` with guards and literal,
range, tuple, struct, variant, or- and binding patterns; reads and
writes of a path into a local, each index checked in order; slicing of
sequences and of text with the runtime's range and boundary checks;
formatted strings and output, with format specifications and `Debug` of
the primitive types, and user `Display` and `Debug` implementations, a
formatter held as the text written to it (the primitive
types'`compiler/src/interp_fmt.and`, which writes what the runtime's
`and_fmt_*` functions write; a float with a precision is rounded from
its exact value); the `String` built-ins, `to_string` of an integer, and
`to_digit`; `panic`; `exit`; contracts, checked at the level the program
is built with (a failed `requires` is reported at the call, as
`and_contract_failed` reports it; `stage0/tests/interpreter.rs` also
compares the contract fixtures at each level); destruction ([own.drop])
at the points and in the order the C emitter destroys values, with the
same frames (`compiler/src/core_drop.and`): a scope runs its `defer`
blocks then destroys its owned locals, last first, on every exit; the
temporaries of a statement, a condition, a guard or an arm are destroyed
when it ends; an assignment destroys the old value after computing the
new one; a match or `is` that owns its value gives its bindings their
parts and destroys the rest; a value is destroyed by its `Drop`
implementation, then its parts in order; raw memory
(`compiler/src/core_mem.and`, `compiler/src/interp_mem.and`), so that
the standard library's own `List` and `Map` code runs unchanged: an
allocation is a sequence of elements and a pointer an allocation and an
element in it, `std.ptr` and `std.mem` operate on them, a `List` is
indexed, sliced and iterated through its pointer and length as the
compiled program does, `size_of` gives the C layout's size, and a debug
build reports the allocations still live when `main` returns (boxes and
raw memory; a box is still held as its contents, and a box of `()` as
an empty aggregate, because `()` in a place means its value has been
moved out); function values
(`compiler/src/core_fn.and`), held as C holds them, a function and an
environment: a closure's body is lifted into a function that takes the
environment first, and the environment points at each captured local, so
the closure reads and changes the local itself; addresses
(`compiler/src/interp_mem.and`): the slots of a call are an allocation
while it runs, a pointer is an allocation, an element of it and the path
from there to a part, and `std.ptr.addr_of` of a local, a field, an
element or what a pointer points at is that address, so a write through
it changes the place from any function; pointers are equal when they are
the same address, and arithmetic moves one within its array or its
allocation; `mut` arguments and `mut ref` values, which are the address
of their place, as the compiled program passes a pointer: a `mut`
parameter names what its address points at, a function returning `mut
ref` returns the address, and the place is chosen when the argument is
passed or the reference made; borrowed arguments the compiled program
passes by pointer (an array, and every borrowed parameter of a function
whose result may borrow from its parameters: the C emitter's own rule,
`emit_types.param_by_pointer`), which are the address of the argument's
place, or of a slot holding a temporary argument for the call, so that a
returned borrow is of the caller's value and the parameter has the
address it has when compiled. Also conversions between integers, `char`
and floats, as the constant evaluator converts; the tag of a C-like enum
and `from_tag`; the float methods (`powi` as the runtime multiplies;
`powf` for both widths); the wrapping operators of `@unchecked` code;
`trim` and its relatives; the `str` and `char` methods that only read
their arguments (`starts_with`, `find`, `strip_prefix`, `to_upper`,
`is_alphabetic`, `char.from_u32` and the rest), each done by the method
of the same name of the language the compiler is written in, which is
the runtime function the compiled program calls, so the two cannot
disagree about Unicode; `to_string` of a float; the runtime functions
behind the standard streams, standard input, `CStr.from_ptr`, `std.fs`,
`std.process` and the target facts of `std.env`, run as host bindings
(below); the built-in methods of an array and a view, over its pointer
and length as the compiled program does them (`contains`, and in place
`reverse`, `fill` and `swap`, whose two indices are checked in order at
the call; `as_ptr` and `as_mut_ptr`, the pointer to the first element);
and `()` passed or exchanged as a value.

The interpreter addresses memory as the compiled program does: a
reference, a view, a borrowed parameter and a pattern binding refer to
the storage the compiled program's pointer does, so a program that
compares addresses sees what it sees compiled. So did the two programs
tried that write through a raw pointer while a borrow is live, which is
undefined ([ub.alias]) and used to print differently.
`stage0/tests/interpreter.rs` compares the two on a program of address
comparisons, since no run fixture can pin an address the language leaves
open. Two things are still held differently: a box is its contents
(which is exact, since it is their only owner), and the text of a
`String` or a `str` is a value, not bytes at an address. The interpreter copies
the supported C string views into read-only buffers. Other addresses
reach guest allocations, statics and live call slots only: what would be undefined behavior in C (a null,
freed or out-of-range access, a pointer to a local of a call that has
returned, a write to a static) stops the interpreter with an error of
its own instead of running on. It also stops, more strictly than the
language requires, at arithmetic on a pointer to a local or a field,
which have no neighbours it knows: one past such an object may be
computed and compared ([ub.bounds]), and the compiled program does so. A
pointer has no numeric value: only `==` and `!=` compare two, and a cast
that changes what is pointed at is refused except for the checked
C storage and opaque pointer conversions below. Where the C program keeps a
drop flag for an owned local or a moved part, the interpreter leaves
`()` in the slot or part, which a destruction skips (no type that needs
destroying is `()`). A `String`'s buffer is not counted as an
allocation, so forgetting a value that owns text is refused rather than
reported differently.

Mutants of each slice's rules (374 so far; two more are equivalent: the
value standing for a `()` part, which nothing reads, and the file
recorded for a `requires` or `ensures` check, which is the checking
function's own in every program the compilers accept today: a program's
traits are declared and implemented in its entry module, since neither
compiler accepts a trait in another module or an import of one (E0200 in
stage0, not yet ported in the self-hosted compiler), and the library's
traits have no clauses) each changed what the interpreter does with a
run fixture or, where no fixture can show the rule (an address the
language leaves open, a stop at undefined behavior, a refusal), with a
program in `stage0/tests/interpreter.rs`. A refusal names the type or
the form it stopped at. An `extern "C" fn` with an Andlang body can be
held and called as a Core function with no environment. Direct calls
to modeled C declarations run as described below. Taking a foreign
declaration as a function value is still refused by symbol name.
A field moved out of a temporary whose type implements `Drop` is also refused: the specification
makes it E0532, which the checker does not yet report for a temporary
([#98](https://github.com/acoliver/andlang/issues/98)), and the compiled
program then skips that `Drop`. The schema in the code
(`compiler/src/core.and`) is the part of section 2 those need: a call is
still an operation, since nothing unwinds. Repository audit: `37063e41`.
The design is for the self-hosted compiler, not Rust stage0. It does not
approve #17(a), D023, or an assurance profile. “Core” below means the
**executable** core of [sem.core], not the smaller ownership proof
calculus or the user-facing `[core]` feature tier. No new surface
syntax.

Foreign functions (`docs/roadmap/formal-plan.md`, section 2.5). A
function of the runtime that `std` declares is a host binding
(`core.HostFn`, `core_host.and`, `interp_host.and`): the interpreter is
an Andlang program linked with the same runtime, so it calls the very
function the compiled program calls, with the same stream buffers, and
output written through it and through `print` stays in order. What
crosses is converted both ways: `text.as_ptr()` with its length crosses
as the text, and a `*mut String` or `*mut usize` argument is read from
the program's memory before the call and written back after it. All 23
of the runtime's functions are bound. The program's arguments are not
the runtime's, which are the interpreter's own: they are the program's
name and what follows `--` on the command line, and the name is the
source file's stem, where the compiled program has the path of its
executable. Environment variables are the interpreter's, read through
the runtime. `and_rt_utf8_string` is given a copy of the bytes, which
are in the program's memory. A list of strings (a command's arguments)
is copied out of the program's memory for the call.
`and_rt_fs_read_bytes` returns a buffer the program must free: the bytes
are copied into an allocation of the program's, counted like any other,
and the runtime's buffer is freed at once. `and_rt_cstr_len` is the one
binding done in the interpreter's own memory, since its argument is a
pointer into it. The process id is the interpreter's own, which is the
process the program runs in. Outside these bindings and the
explicit models below, a foreign call is refused by name. This includes
a program's own declaration of a runtime symbol. An error a binding reports carries the operating system's code and message,
so that path is compared with the compiled program in a test and is not
a fixture. `and_rt_stream_flush` is bound and has no mutant: through a
pipe that is flushed at exit, nothing a test can see depends on it.

A refusal is by function. A function with a form the interpreter does
not run yet is lowered to a function with the same parameters and one
block that refuses (`refuse("...")` in `andlang core`). The run stops
when it calls that function, with status 3 and `not yet ported:
interpreting ...` as the last line of standard error, after whatever the
program had written. A program that has such a function and does not
call it runs to its end. Before slice 33 a program was refused before
running if any function `main` could reach had such a form, which
refused the compiler itself for functions its `lex` command never calls.
Lowering now goes on after a function it could not finish, so what that
function leaves behind must not change another: the blocks, the cleanup
frames and the `mut ref` bindings are made anew for each function; a
loop is taken off the list of enclosing loops whether or not its body
could be lowered; and the lists the functions share (functions waiting,
literals, files, statics, drop glue) only gain whole entries. A function
that was refused part way can leave entries nothing uses, among them
functions only it would have called. The 11 fixtures refused at the time
gave the same bytes and status as before the change: none writes
anything before it reaches its refusal. A test pins a refusal reached
after output, one in a closure, one never reached, and the function that
stands for a refused closure in the core.

A contract clause has an identity in the core
(`docs/design/contract-pilot.md`, decision 2). The program has a table
of clauses, each with what declares it, its kind, its position among the
clauses of that kind there, and its text; `andlang core` prints it as
`clause 2 ensures.0 of u0:lexer:Lexer.bytes_at "..."`, and a failed
check as `contract_fail(clause 2, Lexer.bytes_at)`, where the name is
the one the message gives. The checker records, for each check it
builds, the failure expression and the clause; the lowering finds the
clause by that record, and the checked IR is as before. The checks of
one clause refer to one entry: those of an inherited clause in every
impl, of an invariant in every method, and of a generic function's
clause in every instance. The record also holds the file the clause is
written in, and a failed check is reported there: a method added in one
module checks an invariant declared in another, and the failure's
position is a position in the invariant's file
(`tests/run/contract/invariant_in_module`). The C emitter takes the file
from the same record; it and the lowering used to read the position
against the method's file, and reported a line of the wrong file where
stage0 reported the invariant.

One fixture was neither a match nor a refusal until `Map.remove` was
fixed. `tests/run/std/map_set.and` removes 50000 of a map's 100000
entries, and each removal shifted the entry list and rebuilt the index,
so the compiled program spent 38 seconds on the fixture and the
interpreter was stopped at its 30-second limit. Removal now moves the
last entry into the place of the removed one and keeps the insertion
order in a list of links that exists only once something has been
removed: the compiled fixture takes 0.06 seconds and the interpreted one
5.3, and the list of fixtures too slow to interpret is empty. (A loop over
a sequence did cost its length squared, from a copy of the sequence per
element; with that removed, a `for`, an `iter()` and an indexed `while`
over 8000 elements went from 4.73 seconds to 0.06, and a test runs
50000.) The D029 pair `0.730121374f32` and `1.50217581f32` previously
gave neighboring results when a C compiler folded a power and the
library computed it at runtime. Both emitters route `f32.powf` through
a volatile function pointer to the target library. A test adds a zero
derived from the argument count to both operands, compares the widened
results for constant and dynamic inputs and checks both compilers and
the interpreter in debug and release. Different targets may still use
different math libraries.

### Explicit C library models

Without `--model`, user-declared C calls remain unsupported. For example,
`andlang interp --model=libc.abs.i32 tests/run/cfg/cfg_items.and` selects
one premise. Repeat the flag for additional declarations. The same flags
work for `core` and `test --interp`, including the isolated workers.
Unknown or repeated selections are usage errors. The file commands
`fmt`, `lex` and `parse` reject a model option before opening any file.
After `--`, the interpreter passes the remaining arguments to the guest.

Core names the selected premise, for example `model.libc.abs.i32`.
Selection requires a unique foreign declaration of the right type,
including pointer mutability, C layout for `div` and the comparator
signature for `qsort`. A competing export, a second declaration or a
mismatched link disqualifies the call. A link to a library other than
`c` or `m` disables models for the entire program, even when the
declaration is unused. The actual linked provider remains an assumption.
Conditional results are counted separately from default comparisons.
Model selection also enables pointer casts and snapshots without a
foreign call. Until evidence can record those
premises, `--model` cannot be combined with `--observe` or `--alternative`.
The driver rejects the combination before execution or file creation.
The 23 runtime bindings are independent of these options.

- `libc.abs.i32` and `libc.div.i32` use signed 32-bit integers.
  `libm.ldexp.f64`, `libm.hypot.f64` and `libm.cbrt.f64` pass copied
  scalar values to the target math library.
- `libc.strlen` reads guest bytes. `libc.puts` and `libc.strcmp` pass
  private NUL-terminated UTF-8 copies to the host library and return
  its result. `libc.getenv` copies the result or returns null. Literal
  and library string views use read-only snapshots. Comparing pointers
  from distinct snapshots is refused because they may share an origin.
- `libc.malloc` and `libc.realloc` model successful allocations from
  1 byte through 1 MiB. A resize invalidates the old pointer.
  `libc.free` accepts null or a live allocation base. Opaque pointers
  retain the original type for restoration. The allocation address is
  preserved on a round trip. An array and element zero share the same
  address. If a field offset is unknown, a comparison with its enclosing
  object is refused. Typed cells cannot be read as individual bytes.
- `libc.qsort` checks width and count against a typed array. It accepts
  only read-only comparisons over guest values. The interpreter checks
  every block and direct callee before the first comparison, and refuses
  unsupported effects, indirect calls and ties. A comparator or its helpers
  may recover an existing element type but cannot establish the first cell
  type of fresh C storage through a loaded pointer. Provider-specific callback
  traces and equal-key order cannot be inferred from the sorted result.

## 1. Boundary and decision

**Elaborate once for the interpreter in v0.2; keep the existing C emitter
separate for this gate.** The specification defines one meaning. The compiler
temporarily has two realizations of that meaning. In `compiler/src/check_main.and`,
share `program_sources` and `flowed` with `interp`, and use the same ownership
admission as `run` (`borrow_checked` today). Insert a separate lowering phase at
the checked-body boundary, not in the parser, `flow*`, `borrow_*`, `emit_*`, or
VM. `check_bodies` exhausts the instance/drop worklist before `flow_fn` runs;
`finish_body.and::zonk` fixes types/patterns/literals and
`check_calls.and::finish_generic_call` rewrites concrete `GenericCall` to `Call`.
`instances.and` supplies concrete nominal layouts/types. `flow_walk.and::flow_expr`
marks consuming place reads as `Move` and drop-needing non-consuming rvalues
as `Temp`; `flow_branch.and` handles pattern and structured control effects.
These are inputs, not decisions for the VM to repeat. Flow's temporary marks
are not an exhaustive inventory of storage lifetimes (e.g. rvalue projections,
copy temporaries whose address is taken, and partially assembled arguments).

Add `core.and` (schema, version, validation), `core_lower*.and` (arena builder,
sequencing, pattern and cleanup expansion), `core_prims.and` (typed primitive
and diagnostic-site descriptors), `interp*.and` (machine, memory, host adapter)
and an internal deterministic core dump. Borrow the `Globals` type/signature
and source tables while lowering; freeze/copy the used descriptors into the
program image. Roots are the entry, generated test entry when applicable,
and reachable calls/function values, lifted closures, formatter calls and
destructors. Lower recursive SCCs by reserving IDs before filling bodies.
`emit_walk.and::live_fns` is a useful reachability reference, not the core's
definition. Unknown reachable forms fail at their span, never fall back to C.
An unused template or external declaration isn't executable. Retain warnings,
error formatting, package loading and `cfg` behavior on the shared path.

```
load / resolve / check / instantiate / flow -> post-flow typed bodies
                       -> existing admission -> emit_* -> C
                       -> core lowering + structural validation -> VM
                                    (ordinary interp requires same admission)
```

What we deliberately don't do now: rewrite `emit_def.and`/`emit_split.and`,
`emit_frames.and`, `emit_match.and`, the C ABI/thunks and split-unit generation
while establishing the oracle. That threatens stage2/stage3 C identity and
bootstrap reproducibility and can make a shared lowering bug invisible to a
C/VM comparison. The cost is duplicate sequencing/drop elaboration and drift:
require labeled core traces, fixtures that distinguish evaluation and cleanup
orders, goldens independent of both backends, and an explicit conformance
resolution for any discrepancy. Extract *facts* (resolved primitive identity,
layout, blame-site classification) into backend-neutral descriptors where
possible; don't share generated C strings as semantic rules. After gate 2,
prefer C/LLVM consuming the common core, so there is one elaboration of cleanup,
move and check order. First establish core-to-C parity/simulation on small
slices and bootstrap compatibility; even then, common input doesn't prove
correct backend execution or correct source elaboration. If #17(a)6 is
approved, feed the future checker this CFG (or a validated projection) before
executing/emitting; retaining C as a consumer of the old bodies in this gate
is not approval of any checker design. Ordinary v0.2 builds needn't build an
interpreter image or run proof tooling solely for this gate.

## 2. Core image and judgments (for [sem.core])

An explicitly typed, ordered CFG, not a second expression tree. The sketch
uses compiler-style `u32` arena IDs (distinct sorts in the validator). `Ty`
means a frozen concrete `types.and` descriptor or an interpreter-only type
(place token, cleanup continuation, etc.), never a C type name. Each op and
terminator has `{ file, span, rule, parent_origin? }`. `LitId` indexes typed
constants, including static byte pools. `PrimId` and `CheckId` index **closed**
primitive/check enums plus types/result shapes/payload schemas; not user symbols.
`ValueId` denotes a typed single-assignment *execution* result (defined each
visit, never readable from a prior visit); scratch owners live in slots, not in
an untracked register file. Use slots for phi-like owned joins and normal return.

```andlang
copy enum Base { Slot(u32), Static(u32), Address(u32) } // Address: resolved place token
copy enum Projection { Field(u32), Payload(u32, u32) } // tag ordinal, field ordinal
struct CorePlace { base: Base, path: List[Projection], ty: Ty }
copy enum Access { Shared, Exclusive }
copy enum Input { Copy(u32), Own(u32), Loan(u32), Observe(u32) }
copy enum Output { None, Value(u32), Place(u32) } // Place: existing destination address
copy enum Callee { Direct(u32), Indirect(u32), Foreign(u32) }
copy enum Action { DropSlot(u32), EndSlot(u32), Defer(u32) }

enum CoreOp {
    Live(u32), Dead(u32),                        // allocate/retire a slot incarnation
    Const(u32, u32),                             // out, LitId
    Locate(u32, CorePlace),                      // out address, no payload read
    SeqView(u32, u32),                            // out descriptor, base address/value
    Element(u32, u32, u32),                     // out address, descriptor, checked index
    Deref(u32, u32),                             // address from typed ref, Box or raw ptr
    Copy(u32, u32), Read(u32, u32),              // out, address; Read -> observation
    Move(u32, u32), Init(u32, Input),             // dest address, source address/input
    Borrow(u32, u32, Access), BindAlias(u32, u32), // out loan/address, or alias slot, loan
    Build(u32, u32, List[Input]),                 // dest address, constructor, ordered fields
    Callable(u32, u32, List[u32]),                // out, lifted function, captured loans
    Compute(Output, u32, List[Input]),              // out, pure op or named runtime primitive
    Check(u32, List[u32]),                       // descriptor + evaluated operands
    Drop(u32),                                  // address, consume live parts via DropPlan
    Register(u32, Action),                       // dynamic cleanup scope, action
    Enter(u32),                                  // push lexical/statement cleanup region
}

enum CoreTerm {
    Goto(u32), Branch(u32, u32, u32),             // cond, true bb, false bb
    SwitchTag(u32, List[(u32, u32)], u32),        // tag, alternatives, default
    Call(Callee, List[Input], u32?, u32?),         // result slot?, normal bb? (none for Never)
    Cleanup(u32, u32),                           // keep depth, resume bb
    CleanupRet,                                 // return from defer fragment to cleanup cursor
    Ret(u32?), Abort(u32, List[u32]), Exit(u32),  // result slot?, diagnostic descriptor, i32 code
    Unreachable,
}
struct CoreBlock { ops: List[CoreOp], term: CoreTerm }
struct Slot { ty: Ty, kind: SlotKind, decl: Origin }
struct CoreProgram {
    target: TargetLayout
    mode: RunMode
    fns: List[CoreFn]
    statics: List[StaticDesc]
    types: List[TypeDesc]
    consts: List[ConstDesc]
    entry: u32
}
struct CoreFn {
    sig: SigId
    slots: List[Slot]
    blocks: List[CoreBlock]
    entry: u32
    defers: List[u32]                            // cleanup fragment entry BBs, same frame
    captures: List[CaptureDesc]
}
```

`SlotKind` distinguishes owner (mutable/immutable), alias (mode), and
compiler temporary/return; storage for a descriptor can be owned even though
the referent is borrowed. A descriptor, captured environment or raw pointer
is not ownership of the pointee. Forms like `Move`/`Build` taking addresses mean
both destinations already have storage, not already initialized values.
In `Input`, `Copy` consumes no ownership and carries a copy value ID, `Own`
consumes the initialized storage at an address ID, `Loan` carries a borrow
or view ID, and `Observe` carries a read-only observation ID. Primitive
entries that produce owned results use `Output.Place` (not a bare `ValueId`);
diverging primitives have an abort/exit outcome. Address-only internal
computations such as flags have typed address-token operands; they do not
read the contents first. `LoadFlag(addr)` is a `Compute` yielding a bool for a *sized subtree's root
presence*, and `DropIf(addr)` is the explicit macro
`Branch(LoadFlag(addr), Drop(addr); Goto(next), next)`. Flag updates are explicit
operations of `Live`/`Init`/`Build`/`Move`/`Drop`/`Dead`, atomically with the
storage update, not separately writable user booleans. See §3. For modular
consumers a `Cleanup` edge is expanded to its possible ordered action edges
(returns from defers included); no blanket “kill facts” instruction. Failed
`Check` transfers to a distinct exceptional terminal outcome, never to a
normal cleanup edge in v0.2. No `unwind` mode implied.

Structural validation (not a new ownership verifier):

- All IDs, targets, projection/type pairs and variant fields are valid. Tag
  projection is dominated by a matching test or constructor witness. Layout
  queries require a target descriptor. `Never` has no value or normal successor;
  unit does, even if C erases its storage. No template, `Error`, inference type,
  `FloatLit`, unresolved overload, or unclassified intrinsic in executable code.
- All value/address defs dominate uses; no address can be used as a language
  value except via typed borrow/raw-address construction. Operand types, widths,
  modes and closure environment types agree exactly with the callee/primitive.
  `Copy` requires `Copy(T)`; `Read` of a non-copy owner is an ephemeral,
  read-only observation, not a duplicable owner (below). Consuming inputs
  transfer, rather than clone, one live owned result; each normal exit of a
  construction path consumes or cleans up any prefix owners. No borrowing from
  a synthetic copy where the signature/ABI promises the caller's storage.
- Region stack shapes agree across normal joins. Slot activations, registered
  actions and destination liveness agree with regions; registrations can be
  conditional. A defer fragment returns only to cleanup or terminates; jumps
  cannot leave it except through its prescribed continuation or abort. Re-entry
  through a loop starts a fresh activation. Result slots are outside the
  regions the producing edge pops. No normal edge bypasses needed cleanup.
- Safe move and init premises still come from flow/admission. A partial move is
  through an allowed owned field/payload path, not through a shared/exclusive
  alias, indexed element or an owner whose `Drop` disallows partial moves.
  Mutation requires a writable place/capability, except initial store into a
  `const` slot and compiler-controlled result slots. Never infer `copy` from
  “doesn't need drop.” Preserve D012 scoped bits (including concrete type
  arguments), borrow modes, origin constraints, and the safe/unsafe boundary in
  metadata. Provenance is not the proof of second-class loans or exclusivity.

## 3. Small-step machine

Configuration = image + target/config + environment + stack + store + effect
trace. A frame is `(FnId, bb, instruction index, return continuation, slots,
values, captures, region stack, cleanup cursors, saved caller site)`. Calls
first evaluate all operands; transfer `take` owners, bind borrowed/ref/mut
parameters with the selected representation, leave caller-owned
storage live, then push a frame. `Ret` extracts the prepared result, pops the
frame and initializes the caller result slot; no second cleanup on pop. For
`Never`, returning is malformed. `CleanupRet` is not a function return.
Recursion is VM-stack recursion, not host recursion. Each transition has zero
or more ordered events (`write`, external interaction, and optional diagnostic
trace events such as move, allocation, entry to a defer and destruction).
Divergence is an infinite step sequence. Fuel, user interruption, and host
resource failure have separate tool outcomes; do not report them as a language
panic or successful evidence of divergence.

### Places, lifetime and bytes

`Address = (AllocId, path/byte offset, pointee type, permission, origin)` for
non-null references. A frame activation owns fresh slot incarnations (a fresh
logical allocation at `Live`, not a malloc for every local); statics/literals
are permanent allocations; Box, buffers and manual allocations are heap
allocations. Allocation entries carry kind, extent, alignment, layout,
allocator class/counting policy, read-only bit, initialized contents, and
live/dead with creation and retirement origins. IDs never repeat, even when
an implementation recycles host backing storage. An alias slot resolves to its
referent, not to the slot's own storage; field and active-payload projections
preserve the root ID; index projects into the inline array or the **current
captured backing** of a slice/list. Paths are logical field/variant/element
paths; target offset/size metadata relates them to byte addresses. A view is
`(address, length, stride, kind)` with length in bytes for `str`, in elements
for slices. It never re-fetches a buffer pointer from a binding. An empty null
buffer descriptor is valid without dereference; a non-null empty slice can
be one-past. A reference made before COW-like copying is not redirected to a
new owner. Moving a `String`/`Box` descriptor moves ownership, not the buffer.

Every full typed read checks live allocation, active path, permission to
access, and presence of all required parts (not padding or inactive payloads).
Projection of a present aggregate shell can reach an initialized sibling of a
moved field. A location can be computed for initializing an uninitialized slot
without reading that slot; dereferencing a ref or loading an index descriptor
*does* read the metadata needed. Ordinary `Copy` snapshots the value, including
any view descriptors; shallow read-only operand snapshots used by the current
C ABI may snapshot descriptor/inline bits, never acquire ownership or relocate
a borrowed referent. `Read` produces such a non-owning observation for a
specified consumer only (e.g. comparison, display or ABI snapshot); subsequent
payload access still checks its provenance. Do not turn an observation into
an owned value or take a lasting address of a snapshot in place of its source.
For borrow-mode args use the source storage when required (`emit_types.and::
param_by_pointer`: arrays or result holds references; `mut` slices pass a view).
Where C passes a borrowed value by value, model an immutable non-owning shallow
snapshot in the callee; it doesn't get drop glue. Copies of copy values can be
ordinary inline snapshot values. An explicit ref to a binding always aliases.
Inspect address-observing unsafe cases before coalescing either representation.

Raw pointer = null, tracked allocation/offset with typed provenance, or
explicitly opaque foreign token. Casts preserve allocation/provenance and change
view type, not contents; equality follows target storage identity/offset (never
meaningful ordering of private allocation IDs). Offsets use checked mathematical
byte arithmetic and may form one-past, never read there. Typed raw accesses need
in-range, live bytes, supported layout and appropriate alignment; opaque memory
requires an approved adapter. Use target byte order, field offsets, enum/union
tag representation, size/align and zero-sized conventions from a layout table
matching `emit_types.and`, `emit_names.and` and `emit_misc.and::SizeOf` (no C type
means size 0/align 1; Box of unit still has a live allocation). Do not invent a
portable address-to-integer observable mapping. For raw-visible allocation
storage use bytes + init mask + typed/provenance sidecar for pointer fields;
materialize typed data into that view on first raw exposure, thereafter keep
both coherent (or make it the authoritative view). Copy/move ranges transfer
pointer provenance for complete typed representations; changed/torn pointer
bytes don't acquire forged provenance. `memmove` snapshots the range incl.
mask/tags before writes; `memcpy` requires non-overlap. Reading padding as a
typed scalar is not justified by an aggregate copy. Raw bit loads and stores do
not implicitly run `Drop`. This is a bounded start for the currently exercised
unsafe subset, not a proof-level C provenance model or a claim of full unsafe
or FFI checking.

`Alloc` starts uninitialized; `Free` leaves a tombstone with source origin,
not accessible bytes. Successful growth/reallocation transfers initialized
contents to a new logical allocation and retires old provenance even if an
allocator could reuse its numeric address. No growth means no realloc event.
Model C `malloc`-family null/failure/counting separately from Andlang's checked
allocators (zero-size `and_alloc`/`and_realloc` take at least one physical byte).
Arithmetic for extent calculation is checked before host allocation. Formal
memory observations hide private addresses and unused padding, not the effect
of a user-visible resource or check. Use an explicit allocation-failure input
for deterministic tests; do not test by exhausting the host.

### Flags, drops and cleanup (see [own.init], [own.move], [own.drop], [stmt.defer])

Per storage incarnation track `Uninit | Init | Moved(origin) | Dropped(origin)`
plus recursive shape. The root-presence flag is false for absent whole subtree,
true for a materialized aggregate shell (decodable tag if enum), even if some
children are absent. Whole-value readability additionally requires recursively
initialized leaves. `Live` clears flags and starts fresh tombstone history;
`Init` installs into absent storage and sets the subtree flags for its active
shape; whole restore discards prior child flags and inactive tags. `Move` reads
and transfers initialized content and marks the source subtree moved, clearing
its presence; siblings and ancestors' shells survive. `Drop` is an explicit
one-shot operation on a present place, `DropIf` the ordinary cleanup operation
on maybe-present storage; direct double-drop is distinct from the intentional
no-op on a clear flag. `Dead` retires even a no-drop or uninitialized slot so
aliases to ended stack storage cannot subsequently work. Copy types still
have init state; no destructor is generated for them. The VM does not rely on
its host values' destructors to implement guest destruction.

Generate a `DropPlan` for each concrete type. Enter a private destroying state
(prevents re-entering destruction of the same owner; destructor `mut self`
can still read/write initialized contents). Call user `Drop` first, then visit
current children in declaration order, active variant only, array index
order, skipping absent subtrees; mark dropped and record the cause. End the
owner even when no destructor call is necessary. String frees backing; Box
drops pointee then frees; List/Map execute their resolved std glue, not a
second generic “drop all elements” loop. User `Drop` requires a fully initialized
receiver; partial destruction below a moved-out field is structural only.
`forget` consumes without a drop/free; leaks are not UB. Panic or explicit
process exit during drop stops everything, including enclosing cleanup.

`Enter`/`Register` are runtime operations; an edge cannot run a defer from
an unexecuted suffix. At `Live`, register `EndSlot` even for an uninitialized
slot; register its `DropSlot` when its owner lifetime begins, using `DropIf`
to handle paths never initialized or already moved. Close regions innermost
first. A statement region runs temp drops in reverse construction order and
retires that storage; a lexical region runs reached defers in reverse
registration order, then binding drops in reverse declaration order and
retires storage. For each owner retire immediately after its own drop (pair
its end/drop actions), so a later destructor cannot access an already destroyed
value via a stale alias. A defer body executes in the same frame, sees current
locals, and may create nested regions; pop/mark its action before entering it.
Result/transfer slots do not participate in popped source regions. An aborted
aggregate/call operand sequence on a **normal control jump** cleans up each
already-owned prefix piece in reverse creation order, not uncomputed pieces;
a panic/exit does not. A taken argument becomes callee-owned only at call.
`Cleanup(keep, resume)` drains precisely the regions the edge leaves and then
continues at `resume`; it may invoke user code, panic or diverge. No exceptional
cleanup in D010 abort mode, no host unwinding as the language semantics.

`emit_def.and::em_drop_flags` collects moved field paths; `emit_frames.and`
tracks scopes, temp frames and loop markers, computes `em_steps`/`em_unwind`,
uses root/path flags plus `Except.Static` or `Except.Dynamic` (match arm
selector). `emit_unit.and` prints structural glue. Preserve those observable
obligations, not the emitter's choice of flag density, C lvalues or labels.
For example `const p = Pair { a: A(), b: B() }; const a = p.a` transfers `a`,
leaves `p.b` present, and cleans `a` before `p.b` at scope end, with defers first.

### Checks, outcomes and exact panic rendering

Emit checks on already evaluated operands, never hide evaluation inside a
check. `CheckOverflow` tests signed/unsigned representability of add, subtract,
multiply and negate before writing a result. Division/remainder first reject
zero then signed `MIN` with `-1` (both operations); quotient truncates toward
zero and remainder has dividend sign. Shifts reject negative or `>= width`
counts; valid left shift truncates bits, signed right shift is arithmetic.
`Wrapping*` masks/wraps and does not trap; explicit checked and saturating
methods produce their option/clamped value, and integer `abs`/`pow` use their
runtime check/iteration order. `@unchecked` is already reflected in operators
(`check_ops.and`); it does not disable divide/bounds/contracts. Casts use
resolved lossless or wrapping semantics; float-to-int uses the `and_f2i_*`
NaN/truncate/saturate rules, never a host-language unchecked cast. Round f32
at f32 precision, use pinned target libm-style intrinsics and no FMA contraction.

Index checks `usize i < len`; slice checks form inclusive high via checked
`hi + 1`, then, in order: start-only `lo > len`, `lo > hi`, `hi > len`, then
UTF-8 boundaries low then high for text. Expose distinct check descriptors.
A safe failure is **defined panic**, not [ub.bounds]. Implementation then
validates backing/provenance before the actual access. Never use wrapped
arithmetic in the validator. `ContractsOn(true)` tests mode >=1; `false` >=2;
`--contracts=none/safety/all` chooses 0/1/2 (defaults debug 2, release 1).

D010: panic stops the program, flushes stdout before the diagnostic, no drop,
defer, success check, or return, exit **101**. Bind template IDs and operands
at lowering; render from typed fields, not a guessed host exception string.
Use the following byte protocol from `stage0/runtime/andlang_rt.h`
(`and_panic*`, `and_contract_failed`, `and_index`, `and_check_range`,
`AND_INT_OPS`) and `emit_def.and::em_loc`/`em_line_col`, `emit_call.and`,
`emit_misc.and::em_contract_fail`:

- Plain/formatted: `panic: {message}\n`, then `  at {file}:{line}:{col}\n`
  if there is a location. Use `Sources.file_name` for the entry (basename or
  `src/main.and`), `runtime_path` for other files (including dependency
  mapping), one-based lines and Unicode scalar columns, not byte or display
  columns. Use the original operator/index/clause/call span selected by the
  emitter, including compound assignments and generated bodies. Preserve
  source origin separately from display location. For std sites use the
  runtime caller location when set, otherwise the library site; if both are
  present and `ANDLANG_BACKTRACE=1`, append `  in {lib}:{line}:{col}\n`.
  Mirror `em_fn_call`/`em_library_call`: user-to-std or direct call with
  preconditions sets the caller *after arguments*, nested calls save/restore
  on normal return. Don't add that update to arbitrary indirect/glue calls if
  C doesn't. Default panic is not a VM stack dump.
- Integer reasons are `attempt to {add|subtract|multiply|negate|divide|shift left|shift right} with overflow`,
  `attempt to divide by zero`, `attempt to calculate the remainder with overflow`,
  `attempt to calculate the remainder with a divisor of zero` (braces denote
  substitutions). `index out of bounds: the len is {len} but the index is {i}`;
  `range start index {lo} out of range for slice of length {len}`;
  `slice index starts at {lo} but ends at {hi}`;
  `range end index {hi} out of range for slice of length {len}`;
  `byte index {i} is not a char boundary`. `capacity overflow` carries a site;
  `panic: out of memory\n`, `panic: stack overflow\n`, and
  `panic: failed writing to {stream}\n` have no source location in today's runtime.
  Stack limit is an explicit environment parameter: budget exhaustion for VM
  bookkeeping isn't stack overflow. For the native stack overflow fixture
  use a guest frame budget that produces the defined stack outcome before host
  exhaustion; don't assert an equal native and guest failure depth.
- Contract: `panic: {precondition|postcondition|invariant} failed: {clause}\n`
  then `  in {function}, {how} {file}:{line}:{col}\n`; `how` is `called at`
  with caller site for requires, `at` for ensures, `on entry, at` and
  `on exit, at` for invariant, using clause/site selection from the typed IR.
  If absent, `  in {function}\n`. No extra library backtrace line here. A
  failure *inside evaluation* of a clause has its own panic reason/site.

`Exit(code)` flushes stdout (`and_exit`, write failure can panic), bypasses
language cleanup and debug leak check, and uses the same OS status mapping
as `check_main.and::exit_code` (normal status low byte, signals as applicable
in the driver). In the entry wrapper, `()` or `Ok(())` normal completion flushes
and returns 0; debug `AND_COUNT_ALLOCS` checks the guest count and emits
`error: {n} heap allocations were not freed at exit (checked in debug builds)\n`
with status 102. `Err(e)` is a normal function result, but the wrapper writes
`error: {Display(e)}\n` to stderr and calls `Exit(1)` as in
`emit_unit.and::em_c_main`; no extra destruction of the returned wrapper
value or leak check on that exit. `Never` entry cannot return. Debug count is
of guest runtime-counted allocations, not VM slots or host allocations.

## 4. Elaboration inventory (proposed `sem.desugar.*` rules)

Write these as executable rules in the spec, with typing/evaluation premises
stated independently of the builder. The *implementation input* is typed
IR, not surface syntax. A rule can be discharged upstream; document the IR
form that witnesses that discharge. Tables are exhaustive over `ir.and` at
this revision. Lowering should use exhaustive matches with no default success;
add a new rule or an explicitly unsupported specification case for any added
form. In the tables, **direct** means one core operation *after* evaluating
children/locating operands and allocating result storage, not that cleanup or
checks are implicit. Preserve IR order, even for generated hidden `Let`s;
never sort field operands, re-evaluate indices, or collect effects from
unselected branches. Build arguments/elements left to right, and capture a
value or place at the point its source rule says so, not after a subsequent
defer or sibling operand. Distinguish an lvalue traversal from a read.

### Bindings, places, expressions

| Rule | Typed input | Core rule |
| --- | --- | --- |
| `sem.desugar.literal` | `Int`, `Float`, `Bool`, `Str`, `Char`, `Unit`; `FloatLit` | **Direct** `Const`; bits already typed, str pool is bytes + length (embedded NUL allowed), char is scalar. `FloatLit` is invalid after zonk. C strings arrive as resolved constructors/constant bytes with terminator, not generic `Str` plus host `strlen`. |
| `sem.desugar.place` | `Place`, `Root.Local/Static`, `Proj.Field/Index/Deref`; `Local`, `Static`, `Field`, `Index`, `Deref` | Local/static root and field projection are **direct** `Locate`, aliases followed as above; decode `ir_types.and::variant_field` into `Payload(tag,field)`. Resolve projections left to right; for each index evaluate the index once and capture/check the sequence at the access phase (`emit_fn.and::em_lvalue`, §3), then `Element`; for deref resolve through Box/borrow/raw by type. If `check_borrow.and::place_of` cannot name the base, hold its evaluated owner once and project from that temporary (`emit_expr.and::em_part_of_temp`), leaving the remainder in its temp region on partial move. |
| `sem.desugar.read` | place expressions in value or borrowing contexts | After locate: **direct** `Copy` if copy in value context; `Borrow` for a loan; non-copy non-consuming observation uses `Read`. A bare expression reading an owner is not an implicit `Move`. Ref-value coercions are already represented by `Deref`, `AddrOf`, `Slice` or a resolved call/intrinsic. |
| `sem.desugar.move` | `Move(place)`, `Take(place)` | **Direct** `Move(dest,source)` for consuming non-copy; copy if a checked explicit take of a copy type. Resolve place/index once, preserve source span and explicit-take witness. `take` via a call argument uses the same rule, not an extra move out of the original. |
| `sem.desugar.temp` | `Temp(expr)` and materializations without `Temp` marker | Evaluate into hidden owner, register lifetime/drop; pass observation/loan or transfer a field as required. For projection hold the root (not a second owner of the projected value). Extend to binding scope for checker-held `ref`/`mut ref` temporary; use hidden IR declarations as given. Applies also to intermediate owned results while constructing arguments/aggregates, and match selectors. |
| `sem.desugar.let` / `sem.desugar.let-ref` | `Stmt.Let`, `LetRef`, `LocalKind.{Const,Var,Ref,Param}` | `Let`: activate ordered slot, no initializer leaves it uninitialized; evaluate initializer then transfer/init and register according to scope. `LetRef`: locate once, shared/exclusive `Borrow`, `BindAlias`. Evaluation that exits before binding creates no initialized owner. Params as in call rule; pattern/hidden locals are not implicitly alive from fn entry. |
| `sem.desugar.assign` / `sem.desugar.compound-assign` | `Assign`, `CompoundAssign` | Evaluate RHS, then remaining place indices/location; checker-emitted prefix lets (`check_body.and::assign`) already precede RHS. Hold RHS across LHS evaluation; keep the resulting place token across overwrite drop. `DropIf` old target, then init with RHS; self-move clears old flag, don't destroy twice. Compound: RHS, locate once, read old value once, checked resolved op, overwrite; no intermediate re-resolution. If RHS/index exits, no overwrite; cleanup owns any completed prefix. |
| `sem.desugar.aggregate` / `sem.desugar.repeat` | `Tuple`, `Array`, `Struct`, `Variant`, `Repeat` | `Build` with already evaluated operands and concrete field/variant ordinals. Aggregate children evaluated in IR order, stored by layout order; inactive payload not initialized/read. Repeat evaluates its operand exactly once *even for zero*, duplicates only as admitted by type checking, consumes a single non-copy input where admitted for length one, and a discarded operand still follows its prescribed cleanup. `check_structs.and` spells update/defaults as hidden `Let`/`Block` and field operands, explicit fields before base effects; not a VM merge primitive. |
| `sem.desugar.ops` / `sem.desugar.convert` | `Unary`, `Binary`, `Convert` | For eager operands evaluate left then right, insert typed checks (§3) then **direct** `Compute`. Bool/not, integer bitwise/comparison, char, pointer equality, floating and text operations dispatch by resolved types. `Convert` is **direct** typed `Compute` after operand. `UnOp.Deref` is not a surviving operator (typed `Deref`). User operators/trait comparisons are already resolved calls/control, never dynamic overload lookup. |
| `sem.desugar.logic` | `Binary(And/Or,...)` | Evaluate left; if it decides, forward it; otherwise enter right-operand temp region, evaluate right, capture bool, close region, and join. Successful `is` bindings in a compound condition are visible only on the checker-authorized paths. |
| `sem.desugar.slice` | `Slice(base,lo?,hi?,inclusive)` | Capture base sequence/view before endpoints, evaluate low then high, apply defaults, inclusive conversion/checks (§3); construct a descriptor sharing original backing ID with narrowed span and inherited origin/permission, no copying of elements. Array/list-to-slice coercions belong here or to the corresponding resolved primitive. |
| `sem.desugar.tag` | `Tag`, `FromTag` | Read active variant ordinal and look up declared integral tag (not necessarily ordinal); reverse lookup yields `Some(Variant)` or `None` for the admitted C-like enum; no forged tag. |
| `sem.desugar.layout` / `sem.desugar.static` | `SizeOf(Ty,align?)`, `Static`; global constants | **Direct** target layout constant; static storage initially contains resolved constant value from `consteval.and`, immutable unless declared otherwise. Const references are substituted values; static/view addresses preserve static identity. No default zero-init of an uninitialized local. |

### Control, patterns and exits

| Rule | Typed input | Core rule |
| --- | --- | --- |
| `sem.desugar.block` / `sem.desugar.discard` | `Block`, `Stmt.Expr`, no tail or explicit tail | Enter lexical scope; each statement and tail gets its temp region. Capture result into an outer destination before dropping temps/closing scope. A discarded owning result is an owned temp, not a forgotten value; a discarded observation does not drop the source. D024 is **already lowered** by `check_discard.and` to `Stmt.Expr` (including eligible closure wrappers): only the outer tail of the specified own-unit blocks, before local defers, not branch tails from expected unit, inferred closure types, or instantiation to unit. Preserve W1001/W0501 up front. `Stmt.Expr(Is(...))` may instead be a binding (below). |
| `sem.desugar.defer` / `sem.desugar.drop` | `Stmt.Defer`, implicit lifetime ends, overwrite and moved/partially moved storage | Register fragment at reached statement; cleanup edges and explicit `DropIf`/flags as §3. Match guard, selected arm value, `if`/`while` condition, RHS of short circuit, and block tail have distinct temp regions as [own.drop]; no ad hoc VM jump scanning. |
| `sem.desugar.if` | `If(cond,then,else?)` | Evaluate condition in temp region; capture bool, close temps, branch; condition bindings live on success as appropriate and close on all scope exits. Separate branch scopes, shared outer result slot, no join from `Never`; absent else supplies unit. Distinguish const-else encoding, not every unary not. |
| `sem.desugar.loop` / `sem.desugar.while` | `Loop(id,body)`, `While(id,cond,body)` | Head/body/continue/exit blocks; for while re-evaluate condition with fresh condition region each trip, close temps before branch; end condition bindings on false and after body/continue. Bind resolved loop IDs to cleanup depths and optional break-result slot. |
| `sem.desugar.for.range` | `For(id,var,start,end,inclusive,body)` | Evaluate start then end once; enter if `i < hi` or `i <= hi`. Bind fresh iteration `const`; normal body end/continue closes iteration then advances. For inclusive, stop if `i==hi` before increment; for exclusive, advance only when `i<hi` and test again. At max width never overflow or add one to the bound. Break skips advance. |
| `sem.desugar.for.each` | `ForEach`, `IterSrc.Elems/Chars/Bytes/CharIndices/Lines/Split` | Evaluate and hold source once (then separator once for `Split`); any owning held iterable from `check_for.and` outlives iterations. `Elems`: cache pointer+length, while pos<len bind element alias in requested mode, advance pos after body cleanup; optional enumeration count is an iteration ordinal. Text: byte cursor; `Bytes` takes a byte, `Chars`/`CharIndices` decode a scalar and advance by width, `CharIndices` yields pre-decode byte position. `Lines` scans to LF, strips CR only immediately before LF, no final empty line; `Split` yields pieces including terminal empty piece, empty separator gives original text once (`and_str_next_split`). Pieces preserve backing. Reset iteration scope on every continue. `emit_for.and` is baseline. |
| `sem.desugar.for.protocol` | protocol/`take` iteration lowered by `check_for.and` | Hidden iterator initialized by resolved `iter`/`into_iter`, obtain `next` once per trip with resolved modes; `Some` binds item (including any destructuring prelude), `None` exits; same cleanup/break edges. No implicit cloning or `ForEach` dispatch by method spelling. |
| `sem.desugar.jump` | `Return`, `Break`, `Continue`, normal function tail | Compute operand first, transfer to actual return/loop result slot if operand completes, cleanup to destination depth, then `Ret` or goto. If operand jumps, outer jump never executes. Continue targets step/head, not break exit; respect resolved labels even from indices, guards and loop bounds. Pre-lowered contract return funnel is ordinary CFG. |
| `sem.desugar.pattern` | `Pat.Wild/Bind/Int/Range/Bool/Str/Tuple/Struct/Variant/Or/Deref` | Compile ordered tests with success/fail continuations. Wild succeeds, `Bind` stages a path after its optional subpattern succeeds; scalar literal equality and inclusive resolved `Range` tests, str byte equality. Recurse tuple/struct fields in IR order; test variant before projecting payload. `Deref` switches to a borrowed place, never consumes through it. `Or` tries alternatives in order, resets tentative bindings on failure; successful alternative supplies path for each binding ID. Do not test/copy entire aggregate if only initialized tag/fields are needed. |
| `sem.desugar.match` | `Match(scrut,arms,moves)`, `Arm.guard/body` | Resolve scrutinee once (place or held rvalue). Try patterns in order; guard sees tentative bindings (read-only as checked), with its own temp cleanup. No committed ownership transfer or drop registration on failed pattern/guard; on success commit copy/loan/move by path, mark only transferred parts and register owning binds in arm scope. When IR consumes a place's parts, leave unbound siblings; if scrutinee itself is `Take`/`Move` its new temp owns unmatched parts. Evaluate arm into outer result, then arm temps and locals close; scrutinee remainder follows enclosing temp lifetime as in `emit_match.and::em_drop_selector`. No guard for another alternative of the *same* arm after a successful pattern whose guard fails. Exhaustiveness makes default unreachable for valid values; emitter fallback text is `internal compiler error: no match arm matched`, not a proof premise. |
| `sem.desugar.is` / `sem.desugar.const-else` | `Is`, `Stmt.Expr(Is(..))`, `If(Unary(Not,Is(..)),else,None)` produced by `check_is.and::pattern_binding` | Same single scrutinee and test/commit split. `is` produces bool; scope conditional bindings on success according to the checked region (including `&&`, while and if). An irrefutable binding statement commits into the enclosing scope. Const-else runs diverging else on failure, commits bindings into enclosing scope on success; derive from the checked encoding and binding scope metadata, not a generic re-interpretation of logical negation. Follow the held-temp lifting in `check_is.and`, not AST desugaring in the VM. |
| `sem.desugar.try` | `?` already `Match(..., true)` in `check_try.and` | Success returns payload as expression; None/Err constructs the caller's return type and takes its normal early-return path, including cleanup and enabled normal-return checks. Unwrap/expect/assert/todo/unreachable are checked expansions (`check_expect.and`, `check_assert.and`, etc.); keep exact evaluation order and `Panic` message, not new exception forms. |

### Calls, builtins and non-runtime surface

| Rule | Typed input | Core rule |
| --- | --- | --- |
| `sem.desugar.call` / `sem.desugar.method` | `Call`, `GenericCall`, `FnRef`, `CallValue`; method/trait/operator dispatch | Evaluate callee first for `CallValue`, then args in order (receiver first in resolved methods). **Direct** `Call`/`Callable` after input setup, typed by concrete signature; named function value is `(fn, empty env)`, C ABI code value is marked ABI-typed. `GenericCall` only in non-executable template or diagnosed as uninstantiated, never a runtime dictionary. Record source/method evaluation and autoderef via existing operands (`check_user_methods.and`, `check_methods.and`). No type-directed method search in interpreter. Foreign declaration lowers to `Foreign` with explicit summary; an Andlang body with C ABI still has a body. |
| `sem.desugar.args` | `CallArg.Borrow/Take/Mut/MutView` | `Borrow`: locate/hold once, create shared argument or ABI snapshot (§3). `Take`: evaluate owning argument into scratch and transfer to callee. `Mut`: locate exactly once and pass exclusive place/typed view. `MutView(view,place,span)`: evaluate view once; place is origin/footprint witness, **not** a second runtime evaluation of index expressions. In baseline honor current checker-admitted behavior. Preserve receiver-role metadata from resolution for a conditional future reservation/activation rule; don't infer it from argument zero on an arbitrary call. |
| `sem.desugar.closure` | `Closure(params,body,captures,lo,hi)` | Lift to core fn with remapped local range, explicit environment of shared/mut references to captured places, source and signature retained. Body executes only on call with fresh frame and its own regions/return. Callable descriptor never owns captured storage; no heap boxing/refcount or escaping closure promise. `emit_closure.and` uses lifted C function and pointer array; preserve current capture modes (`check_closure.and`), not C's address representation. |
| `sem.desugar.contract` | `ContractsOn`, `ContractFail`, contract-injected blocks/loops/calls | **Direct** config read or diagnostic `Abort`; `check_contracts.and` precondition checks at entry, guarded `old` values captured before body, normal-return funnel with `result` and ordered ensures; retain invariant checks at generated sites, safety distinction, caller/definition blame (§3). `pure` is static restriction, not an optimizer assumption or declaration of no panic. |
| `sem.desugar.format` / `sem.desugar.print` / `sem.desugar.panic` | `Format`, `Print(Builtin,parts)`, `Panic`, `FmtPart.Text/Value/Debug/User/Spec` | Evaluate parts left to right first, including snapshot values; literal pieces need no evaluation. Resolve User `Display.fmt`/`Debug.fmt` to a direct call with formatter sink, Spec to typed formatter operation. Construct owned String for Format. For Print/Panic with any User part buffer *all* formatting first, then emit (no message prefix written on a formatter panic), otherwise write in part order after operands; `Eprint/Eprintln` flush stdout first, `Println/Eprintln` add LF; Panic finishes with location and abort. See `emit_call.and::em_eval_parts/em_buffer_user_parts/em_write_values`. Do not implement interpolation by recursive source stringification. |
| `sem.desugar.intrinsic` | `StrCall`, `FloatCall`, `Intrinsic` | Resolve existing intrinsic tag strings once into closed typed IDs, never look up source spelling. **Direct** `Compute` when scalar, otherwise descriptor + explicit ordered checks/primitive, typed ownership effects for allocations and destructive operations. See §5 inventory; no fallback for unknown tag. |
| `sem.desugar.raw` | `PtrCast`, `AddrOf(place,bool)`, raw `Deref`, `Ptr*` and `Mem*` intrinsics; unsafe blocks/functions | `PtrCast` **direct** cast, `AddrOf` one locate then typed borrow or raw address according to result type and mut bit. `Deref` checks access at load/store; raw memory ABI operations use allocation model. `MemReplace` transfers old owner out and new one in without dropping old; `MemSwap` exchanges initialized contents; `MemForget` consumes no drop. `unsafe` authorizes checked-front-end operations, not disabling diagnostics or declaring all externs valid; no runtime unsafe block instruction. |
| `sem.desugar.exit` | `Exit` | Operand, then **direct** `Exit` terminator, no cleanup. |
| `sem.desugar.items` / `sem.desugar.instances` / `sem.desugar.test` / `sem.desugar.consteval` | No expression IR for item-only/compile-time surface | Modules/imports/visibility/aliases, impls/associated types, bounds/witness selection, derives/defaults, generics and `cfg` resolve to a closed typed image, concrete IDs, generated bodies or filtered declarations. Repr/link/unsafe and contract attributes become metadata or checks; inline hints don't change meaning. Entry/test uses `check_main.and` + `testgen.and` generated bodies. Constants, enum discriminants, layout and compile-time conditionals have explicit elaboration/target inputs, no run-time “recheck source.” For future executable `comptime` use the same VM with staged primitive/effect admission (below). |

Spec publication inventory: trace each implemented syntax production in
chapters 01–16 to the resolved forms above (including coercions, sugars and
attribute-only constructs) and attach rule-labeled tests. Lexical delimiters,
semi insertion, item order irrelevant to resolution and comments do not add
steps. Distinguish features that already have front-end elaboration from those
only specified/reserved: e.g. no silently accepted templates, ghost/proof,
loop specs without implementation, general lifetime syntax, unwind, parallel
execution, asm, SIMD or GPU op invented for gate 2. For specified foreign or
later full-profile features state the abstract external/effect boundary and
admission/unsupported status explicitly; “not in v0.2 executor” is not
“compiled with unspecified semantics.” Update inventory if release surface
changes (#5/#7/#6 in roadmap (b)5); named `take` syntax and generic punctuation
should not change these runtime rules. No arbitrary new source rewriting in
`core_lower` to compensate for missing checked IR.

## 5. Interpreter and host boundary (for [sem.interp])

`andlang interp [--check-ub] [--release] [--contracts=...] FILE|PKG [-- ARGS]`:
add dispatch in `main.and` and options in `driver.and`. Guest status becomes
CLI status; front-end, unsupported and resource diagnostics are tool
outcomes, not invented guest panics. The machine is an explicit dispatch
loop written in Andlang, with vector arenas and dense IDs, operand/slot
vectors per frame, and resumable cleanup/drop/foreign callback continuations.
Use a tagged value representation with integer bits + type width, float bits,
bool/char/unit, aggregate cell IDs, active tag, string/slice view, tracked/opaque
pointer, callable `(FnId, EnvId?)`, and runtime handles. Value cells carry the
concrete type and init shape; use IDs even for non-copy guest aggregates so
host moves/copies/drops cannot affect guest ownership. Store byte buffers as
host byte arrays/private lists, not one host object per byte; inline small
scalars. Use a shared resolver for copy/move/view/read/write/check/host access.
Program image and guest tables are distinct from host solver/compiler state.

The runtime manifest keys on resolved intrinsic ID or `(provider, symbol,
ABI signature)`, never just `len`, `push`, or a user's extern's spelling.
For each entry record typed inputs/modes, outputs, normal writes (including
ownership/initialized ranges), allocation and invalidation, failure/check
order, source site, and host capabilities. Compare its inventory against
`emit_intrinsic.and`, `emit_text.and`, `emit_misc.and`, and the linked runtime
headers. Required families:

- **Text:** `String` is a move owner of `(ptr,len,cap)`, `str` is a view.
  `and_string_reserve` grows only if extra exceeds remaining capacity;
  first capacity at least 16, thereafter max of doubled capacity and need,
  with runtime overflow/OOM behavior. `StringClear` sets len to zero and
  retains allocation (`emit_text.and`); `truncate` checks UTF-8 boundary when
  it actually truncates; substring/lines/split return views, not clones.
  Byte comparisons, Unicode tables (`andlang_unicode.h`), UTF-8 indexing and
  char transforms follow the pinned runtime; no host locale heuristics.
- **Collections:** execute concrete `stage0/std/list.and`, `map.and`, their
  iterators, Set, Arena, derived/user `Drop`, Hash/Eq and formatter bodies as
  guest functions. List is `ptr/len/cap`, reserve starts at 4 or doubles or
  meets need; compiler indexing/slicing uses the ptr/len pair, not a host List.
  Its `truncate` destroys removed elements last-first; `List.Drop` is
  `truncate(0)` then free. Map is insertion-ordered entries plus an
  open-addressed index; replacing an entry keeps order, removal compacts and
  rebuilds. Do not replace it with a host hash table or assume `Eq`/`Hash`
  effects away. `07-ownership.md` says collection elements drop in index
  order; List's library `Drop` path actually truncates in reverse. Preserve
  baseline behavior in the differential slice; escalate the spec conflict
  explicitly, not by silently rewriting library destruction.
- **Low-level memory and numbers:** include Box new/into_inner (take contents
  then free without second drop), checked allocation/realloc, swap/replace/
  forget, `AsPtr`, pointer null/add/offset/read/write/copy, slice
  `Len/IsEmpty/Contains/Swap/Reverse/Fill`, integer method families and float
  methods/casts. Raw loads copy representation with no implicit destruction
  or source invalidation. For trusted `std` internals that implement ownership
  transfers by raw reads/memmoves (List pop/truncate/remove/insert, etc.),
  attach reviewed operation summaries with explicit transfer/initialized-range
  updates and a callback into guest drop glue when needed. E.g. on tail
  truncation, take slot `len-1` exactly once, mark removed outside initialized
  prefix and drop the extracted `T`; remove shifts retained slots and retires
  the old last slot without dropping a duplicate. Start by interpreting bodies
  with narrowly identified memory annotations/adapters, or implement that
  bounded operation if an annotation can't describe it. No global rule
  that every raw read of non-copy `T` is a safe move; no treating stale tail
  copies as live owners. Differential traces against std bodies are required
  for summaries; they are not proofs of the bodies.
- **Formatting:** share C runtime formatting kernels where practical via a
  narrow host adapter taking only copied scalar bits, validated byte slices and
  a byte sink, not guest pointers/objects. The other option is a literal
  Andlang port of `and_write_*`/`and_fmt_*`, cross-tested against the pinned
  header. No generic `printf("%g")` or `host_value.to_string()` substitute:
  include f32/f64 shortest/precision, exponents, signed zero/NaN/infinity,
  integer bases and original signed width, sign/prefix/zero/fill/alignment,
  string precision in characters, debug escaping/quoting and embedded NUL.
  Test byte matrices including multibyte fill and escaping. Runtime helpers
  return bytes to guest sink; guest String capacity, allocation counts, and
  writes/flushes remain machine events, not native formatter side effects.
- **Host services:** live runner provides stdin byte chunks/EOF, stdout and
  stderr byte writes/flushes, an explicit argv/env, target facts and cwd,
  POSIX-style fs and process capabilities used by `std/{env,io,fs,process}.and`.
  Reuse those checked bodies, adapt `and_rt_*` provider entries rather than
  invent new higher-level semantics. Copy args/env values into guest String
  allocations with the runtime byte/error policy; `env.get` rejects names
  containing NUL or `=`, missing differs from empty. `argv[0]` is an input,
  never the compiler executable: propose logical entry name by default for
  `interp`; harness supplies the same guest `argv[0]` to both runners (existing
  `run` supplies its cache executable path, see §7). Inherit or inject the
  same environment without mutating the parent; compare UTF-8/invalid input,
  process statuses, pipes, stdout-before-stderr flush and fs effects. Use guest
  handles for children/files; no guest pointer to host-runtime structures.
- **FFI needed by the corpus:** include the bounded `malloc`/`realloc`/`free`,
  CStr/CString operations, libc scalar/string/env calls and by-value `div`,
  libm and `qsort` callback cases of `tests/run/{ffi,unsafe}`; audit additional
  reachable symbols (e.g. maturity `bsearch` and parser adapters), not just
  safe entry bodies. Prefer reviewed models for functions over guest memory
  (`strlen` reads checked bytes up to NUL, `puts` writes those bytes and LF,
  allocator operates on tracked storage) and audited host calls for copied
  scalar arguments. For `qsort` use a scoped bridge for supported copy/ABI
  layouts: materialize a pinned scratch buffer, callback converts only valid
  element offsets to guest addresses and invokes the guest comparator, sync
  mutations/permutation back with provenance or restrict the allowed layout;
  no saved callback or address after the call. The covered comparators don't
  observe implementation-specific ordering; test the actual target adapter
  rather than stipulating all sorting or foreign behavior is deterministic.
  If a bridge callback panics, terminate the worker according to the guest
  abort protocol, never unwind through C. No generic dynamic-link escape
  hatch for an unknown ABI/body, and no claim about broad libffi coverage,
  foreign aliasing, Rust interop or assurance; unsupported reachable calls
  are an explicit non-passing bucket. Use trusted summaries/scripts only
  when tied to concrete provider behavior, never to fixture path/output.

`andlang test --interp` uses the same generated dispatch, selection and
reporting as `test`. The listing and each selected test run in separate
`interp --test` workers; each reloads and checks the sources, which must
stay unchanged for the run. The listing reports compile diagnostics once.
Only the generated module's two argument declarations can use the guest
argv bindings outside `std`. The interpreter does not grant bindings to
user externs by symbol name. A worker tags a guest exit with low byte 3
so the parent can distinguish it from an interpreter refusal even when
the guest prints diagnostic-like text. The runner removes that tag.
`should_panic` observes the existing test boundary; the guest never
catches or unwinds. A mode runner returning `Outcome` aids unit tests; CLI
flushes streams and exits. For the eventual `comptime` job of [sem.interp],
reuse the stepper with a const-only primitive/call whitelist, no ambient I/O,
raw foreign access or process effects, explicit target/fuel and reporting as
front-end diagnostics. Start with already resolved scalar/aggregate const
cases as separate differential probes vs `consteval.and`; full replacement
needs an elaboration-time entry point (not only post-flow whole programs) and
cycle/build-dependency policy. Record current const evaluator as still active
until migrated; don't claim full `comptime` on gate-2 runtime evidence. If
read literally as a v0.2 deliverable of D017/[sem.interp], reconcile that
scope at publication rather than silently changing the spec.

**Performance expectation (estimate, not measured):** VM dispatch and
provenance checks dominate tiny arithmetic loops relative to native C;
end-to-end small fixture time may instead be dominated by startup/front end
or C compilation. No native speed target for the interpreter. Report front
end, lowering, dispatch/host time and peak memory separately (with and without
checking); measure large loop, text and recursive fixtures before adding
caches/peepholes. VM bookkeeping allocations aren't guest observations.

## 6. Dynamic oracle (proposed `sem.interp.ub`)

All modes guard host safety and use the same defined checks. `--check-ub`
turns on provenance/use-site validation, detailed tombstones and a VM backtrace
for invalid executions; it is neither `--unchecked` nor a runtime checker for
all of [own.excl]. Where an access cannot safely proceed without validation,
ordinary mode stops too (no unchecked host dereference), but without promising
the detailed UB audit. A report is a distinct `Ub(kind,site,origin,frames)`
outcome, proposed CLI exit **103** (distinct from 101/102); flush output so
far, stop before access and no guest cleanup. Emit `undefined behavior
[ub.KIND]: reason` (for example `[ub.free]`), use source site (not host frame), and note a deterministic
allocation/borrow/move/end chain. Use `own.move` for use-after-move (appendix A
has no separate move label: storage state is [ub.uninit]); keep these distinct
from deliberate safe panic and from normal static rejections.

| Defect on a reached execution | v0.2 check |
| --- | --- |
| Use-after-free / growth / ended frame or subclass of use-after-destruction | Tombstone at allocation/slot lookup, or dropped path in a still-live allocation; [ub.deref] or [ub.drop], report retire/drop cause. |
| Use-after-move; uninitialized scalar/field/bytes | Check root/path presence and recursive initialized payload or byte mask; [ub.uninit] with moved-vs-never-initialized explanation. A stale alias may not resurrect a consumed owner. |
| Out-of-bounds | Preserve checked-index/slice panics as 101. For unchecked/raw/index backing access, validate captured view/subobject span where known, allocation extent and checked offset/size, including one-past dereference; [ub.bounds]. Impossible or missing backing for a nominally valid logical index still fails. |

Also reject obviously null/misaligned supported accesses, bad tags and
certain double frees as part of safely operating this model, without claiming
appendix-A completeness. Excluded checks: a complete raw alias/provenance
calculus, non-dangling overlapping loans, validity of opaque foreign memory or
ABI, data races, unwind, arbitrary transmute, assembly, volatile, target
feature misuse; a passed run says nothing about paths it didn't execute.
Loan creation/origin/capture and use metadata may be traced but do not model
last-use by imposing lexical exclusivity on every reference. Non-reallocating
mutation can be an exclusivity violation without tripping a memory check.

Concrete regression expectations on **legacy-admitted** source (or a frozen
post-flow/core artifact), read-only issues [#15] and [#16]:

- **#15:** `v = s.as_str()` retains the original String buffer ID and len 1.
  A `push_str` exceeds the original capacity and retires the buffer; later
  pushes do not redeem the ID. Evaluating the closure definition doesn't
  affect `v`. `--check-ub` validates a borrowed view even at a semantic use
  that only inspects its descriptor (`v.len()`), so it reports a dangling view
  at `v.len()` in the interpolation, with origin `s.as_str()`, first growth
  at `s.push_str(...)`, and `main` in the backtrace. Native `len` reads only
  the saved length and the issue reports `1 1`; the audit is intentionally
  *stronger than waiting for a payload byte access*, not a premise that C
  `len` dereferences the pointer. Copying/transferring a descriptor as data
  confers no new provenance. No enclosing `println` for the failing parts.
- **#16(1):** overwrite `w` with the view descriptor (not a pointer to the
  binding `s`). `s.clear()` retains allocation; the subsequent long push
  grows past capacity and retires it. Report at `println(w)`'s consumption,
  note `w = s.as_str()` and freeing reallocation in `push_str`. A selected
  `match` arm or an array element store preserves the identical descriptor;
  read/print of that result reports its own source site. Counterpart using
  a fresh view or independent owned text passes. No diagnosis merely from a
  stale bit pattern in an unused slot.
- **#16(2):** evaluate the block result to a saved view before cleanup.
  `defer { xs.clear() }` destroys the String element, retiring its byte
  buffer even if the List backing allocation remains live. The result is
  not a copy of String bytes. Report at `println(v)` (same for a `mut`-param
  callee returning the view), note `xs[0].as_str()` and retirement via
  `List.truncate`/String drop during the deferred clear. Assert the trace
  includes result capture before the defer and the free before use.

The diagnostic use-site may be a formatter/library operation; retain its
call-site and origin chain. Test alongside good variants, checked-index panic,
hand-built malformed-execution fixtures for skipped static move/init errors,
and a grow/reallocate that reuses the same host backing address. Never run
known-invalid programs under the C parity test. Ordinary `interp --check-ub`
does not bypass static checks. Before gate 3, record which legacy specimens
are accepted by the current checked path; after the checker rejects them,
keep their canonical test-only core snapshots (or an internal test entry after
flow, before **only** exclusivity admission) and source/spans. Do not ship a
user-facing bypass, disable flow, or require a reintroduced compiler bug to
run a dynamic test. New checker rejects at the offending conflicting mutation
or loan/cleanup per approved rules; VM reports the later observed fault, so
it is an independent negative oracle, not a competing static error policy.

## 7. Differential harness (for [sem.diff])

Audit the denominator instead of counting `.and` files. The **543** in
`stage0/tests/self_host.rs::stage2_passes_the_run_fixtures` means **505**
applicable `tests/run` programs plus **38** `tests/maturity` at
`fixtures::MILESTONE = v0.09`; the same test serves a sampled one-unit pass
in addition to the split-unit count. Read-only discovery at `37063e41` found
**507** `tests/run` programs (512 `.and` files; packages count once) before
applicability, and **507** applicable at `fixtures::SELF_HOSTED = v0.2`:
`stmt/discarded_tail.and` and `stmt/discarded_tail_drops.and` are the two
additional v0.2 entries. At this snapshot report `run x/507` and separately
`maturity y/38`; optionally give legacy `z/543` and v0.2 combined `x+y/545`.
Do not mistake a file-count, an aggregate that hides run omissions, or
full legacy parity for satisfying the v0.2 gate. Recalculate and record any
legitimate corpus delta explicitly.

Implement a sibling of `stage2_passes_the_run_fixtures` reusing `stage2()`,
`fixtures::collect`, `headers`, `applies_at`, `check_run`'s conventions and
bounded sorted parallel work. Factor observation capture from header checking
so the same decoded stdin, args, expected output/sidecar bytes, stderr and
exit (`stderr-contains` retains header semantics) drive both modes. Header
errors are hard failures, not `ok()?` skips. `// command: test` compares
`test` against `test --interp` including filter/report/status; others compare
`run` vs `interp` (`build` and launch equivalent if needed to set argv[0]).
Require **both** golden agreement and byte-for-byte equality of stdout,
stderr (even for `stderr-contains`) and full process outcome/exit status;
no whitespace, location, path or line-ending normalization. A status shared
with an unsupported/UB/tool diagnostic doesn't count. Capture frontend and
runtime outputs in the same convention; compare warnings too or record them
separately and require equality. Test exact backtrace-enabled `in` frames in
a separate mode like `conformance.rs::library_panic_source_frame`.

Same target/profile, cwd and relative source path, config/contract level,
stdin and argv, fixed documented env (unset `ANDLANG_BACKTRACE` by default,
set locale/PATH explicitly, leave host-dependent inputs named). For a fixture
observing argv[0], use a harness launch hook to pass identical argv[0] to the
native child and VM without string replacement in outputs. Tests using cwd
or fs effects get independent identical workspaces or reset state; use a
shared stable relative path (or serialize and reset if observable absolute
paths matter). Child process fixtures run in same host profile with required
commands, not test-specific output stubs. Preserve split-unit baseline,
repeat a sample one-unit, add release/contract-mode cases as a separate
matrix (many debug header expectations intentionally differ). Timeout,
signal, spawn failure, missing feature and byte mismatch are distinct results;
a watchdog timeout isn't a program result. Run golden baselines on CI against
self-hosted C, not stage0, and retain existing v0.1 conformance/fixed-point
jobs. On failure report first differing byte and escaped windows, expected
and actual statuses/streams, core rule/span and opt-in cleanup trace.

Maintain a checked-in sorted admitted-path manifest for rolling parity plus an
exact count assertion (like `self_host.rs`), and an all-applicable discovery
run reporting the rest as `pending / unsupported(reason,feature,span) /
mismatch / tool-error`, not omitted. Removing an admitted entry fails unless
an explicit applicability/corpus change is reviewed. Keep runtime/FFI cases in
the denominator. At release CI requires `matched == applicable` for run and
zero mismatches/unsupported/timeouts on that set; if current target/deps cannot
execute a fixture, enumerated platform applicability must be approved and
covered on its intended runner, not dynamically guessed from a failure.

## 8. Alignment with Rocq (conditional on #17(a))

The machines share semantic judgments and observable transitions, not memory
layout, opcode encoding or implementation. Per `formal-verification.md`
§1.2 and §6.2/v0.2, define a versioned typed-core interchange/projection with
source-independent rule statements; serialize canonical types, CFG, explicit
checks, paths/actions, origin witnesses, effects and source mappings. An
independent Rocq semantics checks that a projection is in the admitted
fragment. Map allocation/slot IDs bijectively to model roots during their
lifetime, map fields/payloads/slice elements to model paths, carry modes,
scoped contents and origins, project away VM registers and private addresses,
relate initialized leaves/transfer and defer/drop sequences. Expand
`Cleanup` to explicit edges and registered-action tests for proof consumers.
Exclude ops without an approved semantics/summary; don't replace them with
assuming success. Compare finite prefixes and completed traces, including
check and abort distinctions; fuel exhaustion isn't evidence of a new
language outcome. Retain tiny core examples and compare extracted/evaluated
Rocq rules with the VM; test bad projections and dropped edges too.

Candidate shared labels (use identical canonical strings in spec, Rocq rule
comments/IDs, validator/trace and tests):

| Surface-to-core rule | Semantic/proof labels for overlapping transitions |
| --- | --- |
| `sem.desugar.place`, `read`, `let`, `let-ref`, `move`, `assign` | `own.place`, `own.copy`, `own.init`, `own.move`, `own.ref` |
| `sem.desugar.args`, `call`, `closure`, pattern binding, views | `own.param`, `own.pattern`, `own.ref.return`, `own.scoped.types`, `own.excl` where modeled; retain per-parameter place relation and stored descriptors' underlying origins |
| `sem.desugar.block`, `defer`, `drop`, `jump`, `loop`/`for.*`, `match` | `own.drop`, `stmt.defer`, same labels on CFG exit and cleanup transitions; expand predicates/joins rather than dropping the path |
| `sem.desugar.ops`, `slice`, `contract`, `panic`, `exit` | `types.int.overflow`, `expr.index`, `err.panic`, `contract.check`, `err.exit` as admitted; distinguished defined abort, return, resource-limit outcomes |

The proposed (a)3 overlap is places incl. field/index paths, reassignments and
partial moves, `const`/`var`/`ref`/`mut ref`, parameter modes, second-class
borrows/default derived and scoped results, loops/early exits, deferred
cleanup, non-escaping borrowing closures, reverse local drops and abort.
Concrete instances can project only if their bodies and witnesses are admitted;
templates, unsafe/raw, FFI, threads and unwinding are outside proposed (a)3.
Interpreter collection/host effects, formatting, float/layout/FFI can be
larger than the proof fragment; a model summary names its effects and premises,
never “all std is safe.” The lexer pilot can share `len`, `byte_at` and checked
add labels with `lexer.and::bytes_at`/`byte_is` and the meaningful
representability/byte-view premises in §6.1; actual independently checked
AoRTE replay is gate (b)4, not subsumed by these differential tests.

**Pending #17(a):** no decision here on the precise theorem, assurance target
or platforms, D023's replay/LLVM/D019 policy, named origins timing, or Rust
ABI/reentry. Metadata can represent default `self` else borrowed inputs,
static origin and candidate subsets on parameter places without enabling
new syntax or constraining the final relation (D012; (a)4). Keep `Borrow`
mode separate from receiver-role marker: baseline executes existing admitted
IR, no new two-phase admission. If (a)5 approves and proves receiver-only
reservation/activation, add the shared labeled transitions (reserve evaluated
receiver place; finish allowed later reads; activate just before call);
otherwise the approved strict profile has no such alternate edge. Explicit
`mut` arguments don't become two-phase. Track any v0.2 admission change and
rewrite an affected corpus program only through reviewed conformance changes,
not an interpreter exemption. Exceptional terminal edges leave room for
future #10; there is no `Caught` transition or production foreign-loan
machinery in this gate. No implementation of the new static ownership checker
or claim of gate 1/3 before the approved Rocq proof, as the roadmap requires.
Independent source elaboration and backend refinement are separate future
claims, not results of shared labels or a successful test run.

## 9. Delivery slices and measurable acceptance

Counts below are **proposed cumulative milestones**, not runs already
observed. Each slice is one or more small verified commits in the eventual
implementation: first a distinguishing fixture/core trace, then the rule and
VM, then exact manifest increment with green conformance/fixed point. If a
slice needs subdivision, land smaller increments with exact counts; never
claim an aspirational count without a green manifest. For feature batches
below that aren't fully enumerated here, declare the exact new paths before
coding each increment (take identified seeds first, then the first eligible
paths in sorted inventory; document any dependencies). Keep a running
`N/507`, not a percentage or “all supported”.

| Slice | Acceptance on this snapshot |
| --- | --- |
| 1. Smallest vertical path | **1/507:** `tests/run/hello.and`; entry `Live`/literal str/print/normal exit, validated core dump, debug build runs both ways with `Hello, world!\n`, empty stderr, 0. No lists, unsafe or proof policy. Corrupt a block/operand ID in a direct validator test and reject it. |
| 2. Calls, arithmetic and abort | **12/507:** add `hello_multi.and`, `stderr.and`, `expr/{order_calls,order_operands,order_interpolation,process_exit}.and`, `panic/{add_u8,div_zero,rem_overflow,panic_message,todo}.and`. Scalar locals, calls, branches as needed, formatted scalar diagnostics, callee/operand order. Require exact location and prior side-effect bytes. |
| 3. Structured control and ownership | **40/507** including `own/{assigned_later,borrowed_part_of_temporary,else_binding_owned}.and`, `drop/drop_order.and`, `stmt/discarded_tail_drops.and`, `panic/defer_before_panic.and`, `match/is_and_else.and`, and `closure/partial_move.and`. Add String primitives needed here, explicit moves/temps/partial flags, guards/ranges/result joins and defers. Dedicated trace assertions for overwrites, panic skipping cleanup, nested exits and D024; alloc count with `box/forget_reported_in_debug.and`. |
| 4. Views, aggregate exits and library bodies | **200/507** including selected `ref/defer_order_*`, `ref/discard_*`, `ref/return_payload_before_cleanup_in_assignment_index_loop.and`, `std/{slices,list,map_set}.and`, `iter/protocol.and`, string/UTF-8 and generic tests. Implement guest layouts and bounded raw operations for std, hash/eq and destructor callbacks. Run #15/#16 legacy/core replays and safe counterparts, raw/checked bounds distinction and no false UB in admitted ordinary fixtures. |
| 5. Feature closure | **450/507** with remaining view/cleanup shapes plus contracts, user format and float suites, package/static and all `command: test` fixtures; fixtures for `ANDLANG_BACKTRACE=1`, stdin/env/process adapters and pinned bridge probes. All applicable reachable prims mapped or reported with name, site and plan; no unidentified unsupported cases. |
| 6. Release closure | **507/507** with zero pending/unsupported/mismatch, including FFI/callback/layout and all resource/status edge cases; publish [sem.core]/[sem.interp]/[sem.diff] with exhaustive IR/surface inventory and executable trace tests. Also target **38/38** maturity for the expanded port-style ledger (**545/545**, **543/543** on the legacy filter), tracked separately from the literal `tests/run` gate. Any proof projection comparison is evidence for the admitted slice only. |

The large `tests/run/ref` corpus is the pressure test for cleanup/exit order,
not just “supports refs”: selected/nonselected enum payloads, redirected
break operands, returning guard, temporary and previously evaluated copy view
across an index expression, defer registrations before and after multiple
control exits. Diagnose a mismatch from labeled trace and reduced fixture,
not a per-shape VM workaround. Add focused tests for allocation generations,
move/reinitialize flags, visible destruction ordering, signed arithmetic
boundaries, malformed core and primitive effect summaries independently of
source fixture counts. This draft changes no corpus entries and claims no
compiled/interpreted passes.

## 10. Risks and decisions to take to Andrew

1. **Scope and oracle independence.** Recommend keeping C separate until
   parity; if common C lowering is required in v0.2, require independent
   traces/goldens and a bootstrap migration gate. Shared frontend mistakes
   (wrong instance, ordering already erased, invalid source admission) are
   invisible to same-front-end differential testing. Preserve source-rule
   witnesses and negative/adversarial tests independent of either backend.
2. **Spec versus C.** Reconcile the generic collection-order prose vs
   `List.Drop`, any latent C lvalue recomputation or missing partial-construction
   cleanup, and address/snapshot and diagnostic-site discrepancies with
   trace fixtures. The C runtime is a compatibility oracle, not the normative
   definition of UB or all source behavior; a mismatch needs named disposition
   (C bug, VM bug, spec correction or approved fixture change), never a parity
   waiver disguised as normalization. Keep resource-limit policies, argv[0]
   conventions and exact stderr contractual, but don't equate physical C stack
   thresholds, malloc addresses or arbitrary external nondeterminism.
3. **Runtime trust and release surface.** Agree on the pinned runtime/format
   helper packaging and bounded foreign bridge vs broader libffi; land actual
   adapters for existing run fixtures. If a general FFI or executable
   `comptime` requirement is a release prerequisite beyond this corpus,
   decide and track explicitly against the current §20/D017 wording. Do not
   claim full Appendix A, host isolation/sandboxing, or any formal assurance
   from this implementation. Review precise guest stack limit and proposed
   UB CLI status, and whether main-entry argv[0] policy should be unified.
4. **Pending (a), not actioned here.** Andrew's review of the proof calculus,
   ownership acceptance, origins, receiver-only two-phase (or strict),
   target profiles, D023 and interop is authoritative. Adopt only the
   approved projection/rule semantics; keep executable compatibility work
   moving without freezing proof scope or launching checker implementation.

[#15]: https://github.com/acoliver/andlang/issues/15
[#16]: https://github.com/acoliver/andlang/issues/16
