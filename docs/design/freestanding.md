# Proposed freestanding profile for 16-bit x86

For #96 and #101. This is an experimental target under D022. Acceptance
would permit a maintained target, without changing the v0.2 or v0.3 gates.
The target consumes checked Andlang through the self-hosted compiler.
The checked-in C seed builds that compiler. Rust stage0 need not compile a
DOS program or recognize a DOS option.

## Build boundary

Use single-unit `emit-c --kernel`, then a separate, versioned Watcom
dialect conversion and OpenWatcom wcc -0 -ms, wasm and wlink. The existing
converter hoists declarations and expands compound literals. Keep it outside
the default compiler, test its output with a C compiler, and eventually move
these choices into typed emission. No public claim of general C89 support.
A user supplies startup and the linker layout. The loader initializes
segments, stack and BSS before calling main. An MZ kernel and a COM tool
need different startup objects. The image builder runs as a normal host tool.

No hosted initialization or dependency on a resident DOS for kernel entry.
List the actual symbols from each linker map, including int86x, segread,
arithmetic helpers and any compiler-generated library calls. A reference to
a DOS service before the kernel provides it is a release blocker. Linking
Watcom helpers means this target does not claim a C-free runtime.

## Proposed admission and diagnostics

* Accept fixed-width integers, booleans, POD structs, arrays, bounded
  slices, direct functions, ordinary control flow and explicit unsafe
  hardware operations. No implicit allocation. Reject unsupported imports,
  allocation, formatting, Unicode services, Drop, closures, unwinding,
  general foreign code and unsupported contracts with E0200 before output.
  Reject unsupported option combinations at argument parsing. A checked
  operation without a target implementation must produce E0200.
* Preserve overflow, divide/remainder by zero, signed minimum divided or
  reduced by minus one, negation, shift-count, range and index checks.
  Check before the C operation. A failed check disables interrupts and
  halts in a loop. It never calls a DOS service, returns or unwinds. The
  host fixture traps. An explicit wrapping operation or @unchecked follows
  [attr.unchecked] only. Neither disables bounds or division checks.
  Recoverable errors in disk structures must be handled before a trap.
* Near data pointers and usize/isize are 16 bits. Code, data and stack
  each have segment limits. Derive constants, casts, array sizes, layout
  and pointer arithmetic from the target. Reject unrepresentable constants
  (E0401) and layouts (E0200). Widen before validating offset plus length.
  Reject ordinary conversions between far addresses and near pointers.
  Segment and offset travel as separate u16 values. Inside unsafe code the
  caller proves ownership, segment validity, lifetime and no wrap for each
  far transfer. Ordinary references cannot cross the boundary.
* Access to static mut, including taking its address or borrowing a part,
  requires unsafe (E0901). Storage is not implicitly synchronized. The
  caller excludes aliases, interrupt re-entry and conflicting DMA for the
  entire access. Copy a snapshot out, compute with safe values, then commit
  under the same exclusion protocol. Do not lend a mutable reference across
  an interrupt or let it escape into ordinary code.
* @interrupt is a distinct hardware entry ABI. Reject ordinary calls,
  function-pointer coercions and installation of ordinary functions.
  The proposed Watcom frame has fourteen u16 fields in saved-register
  order followed by flags (u32). Return AX via the saved frame. Interrupt
  installation, CLI/STI, stack and segment transitions, vector access
  and far copies are unsafe. Diagnose unsupported opcodes, bad frames
  and arguments (E0901 or E0401). Require a register buffer of the
  exact ABI size and writable storage for interrupt results.
* The closed std.x86 operations describe effects that [hw.asm] would
  express with operands, register clobbers, flags and memory effects.
  They do not admit arbitrary assembly strings. Apply [hw.volatile] to
  actual device accesses. A volatile access alone provides no exclusion
  or ordering for the interrupt protocol. Validate DS/SS assumptions and
  the Watcom interrupt prologue against disassembly and emulator probes.

## Assurance and acceptance

D023 ends at pre-optimization LLVM IR for its approved profile. This C
route earns no such claim. Under D028, record any source evidence
conditionally, naming the ABI, trap, static exclusion, unsafe operations,
C conversion, Watcom tools and libraries, startup, firmware and real-mode
environment as assumptions. A DOS program can overwrite kernel memory.
Safe source does not provide process isolation.

Review in stages. First run host arithmetic boundary and negative tests
for every width including wrapping operations. Then build the self-hosted
compiler, compile and run a freestanding fixture without libc, inspect its
undefined symbols, and check diagnostics and the bootstrap fixed point.
For target acceptance, run the six current guest units through the exact
Watcom tools. Check linker maps, BSS, image sizes, stack high-water marks
and operand widths. Exercise failure paths and real interrupt returns on
a disposable boot image, then run the standalone and reference suites.
Host tests do not satisfy the last gate. Keep the profile experimental
until admission, target layout, ABI and these tests are complete.
