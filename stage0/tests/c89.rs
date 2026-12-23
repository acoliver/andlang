//! `--c89` emit mode: the generated C is post-processed to strict C89.
//!
//! The C emitter targets C11; `--c89` rewrites the output into the subset
//! older toolchains accept (OpenWatcom `wcc`). These tests check the
//! structural rewrite: compound literals, designated initializers,
//! `for`-initializer declarations, and the C99 `inline` keyword are gone,
//! the default path is untouched, and the transform is deterministic.

use std::path::{Path, PathBuf};
use std::process::Command;

const HELLO: &str = "tests/run/hello.and";
const OPTION: &str = "tests/run/option/option_result.and";
const TERNARY: &str = "tests/run/types/int_methods.and";

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

fn cli(args: &[&str]) -> String {
    let out =
        Command::new(env!("CARGO_BIN_EXE_andlang")).current_dir(repo_root()).args(args).output().unwrap();
    assert!(out.status.success(), "{args:?} failed: {}", String::from_utf8_lossy(&out.stderr));
    String::from_utf8(out.stdout).unwrap()
}

/// A C compound literal: `(typename){ ... }`. The emitted runtime uses
/// `(and_out)`, `(and_str)`, `(and_panic_site)`, and per-program types.
fn has_compound_literal(c: &str) -> bool {
    c.lines().any(|line| {
        let masked = strip_string_literals(line);
        contains_compound_literal(&masked)
    })
}

fn contains_compound_literal(masked: &str) -> bool {
    let b = masked.as_bytes();
    for i in 0..b.len().saturating_sub(1) {
        if b[i] == b'(' && is_ident_start(b[i + 1]) {
            // Scan the identifier, then expect `){`.
            let mut j = i + 1;
            while j < b.len() && is_ident_char(b[j]) {
                j += 1;
            }
            if j < b.len() && b[j] == b')' && j + 1 < b.len() && b[j + 1] == b'{' {
                return true;
            }
        }
    }
    false
}

fn is_ident_start(c: u8) -> bool {
    c.is_ascii_alphabetic() || c == b'_'
}

fn is_ident_char(c: u8) -> bool {
    c.is_ascii_alphanumeric() || c == b'_'
}

/// Replace the contents of string literals with spaces so a `{` or `(` inside
/// a literal is not mistaken for code. Length-preserving.
fn strip_string_literals(line: &str) -> String {
    let mut out = String::new();
    let mut in_str = false;
    for ch in line.chars() {
        if in_str {
            out.push(' ');
            if ch == '"' {
                in_str = false;
            }
        } else if ch == '"' {
            in_str = true;
            out.push(' ');
        } else {
            out.push(ch);
        }
    }
    out
}

fn has_designated_init(c: &str) -> bool {
    c.lines().any(|line| {
        let masked = strip_string_literals(line);
        // A C99 designated initializer is `.field = value` inside a brace
        // initializer: the `.` is preceded (ignoring whitespace) by `{` or `,`.
        // A member access such as `o.fd == 2` has an identifier or `)` before
        // the `.`, so requiring `{`/`,` excludes those.
        let b = masked.as_bytes();
        for i in 0..b.len() {
            if b[i] == b'.' && i + 1 < b.len() && is_ident_start(b[i + 1]) {
                if !preceded_by_brace_or_comma(&masked[..i]) {
                    continue;
                }
                let mut j = i + 1;
                while j < b.len() && is_ident_char(b[j]) {
                    j += 1;
                }
                if masked[j..].trim_start().starts_with('=') {
                    return true;
                }
            }
        }
        false
    })
}

fn preceded_by_brace_or_comma(prefix: &str) -> bool {
    matches!(prefix.trim_end().chars().next_back(), Some('{') | Some(','))
}

fn has_for_init_decl(c: &str) -> bool {
    let types = [
        "int ",
        "size_t ",
        "uint",
        "const ",
        "bool ",
        "double ",
        "float ",
        "char ",
        "long ",
        "short ",
        "unsigned ",
    ];
    c.lines().any(|line| {
        let masked = strip_string_literals(line);
        if let Some(pos) = masked.find("for (") {
            let rest = &masked[pos + 5..];
            types.iter().any(|t| rest.starts_with(t))
        } else {
            false
        }
    })
}

#[test]
fn c89_emits_no_compound_literals_designated_inits_or_for_init_decls() {
    for path in [HELLO, OPTION, TERNARY] {
        let c89 = cli(&["emit-c", "--c89", path]);
        assert!(!has_compound_literal(&c89), "{path}: --c89 output still has a compound literal");
        assert!(!has_designated_init(&c89), "{path}: --c89 output still has a designated initializer");
        assert!(!has_for_init_decl(&c89), "{path}: --c89 output still has a for-init declaration");
    }
}

#[test]
fn c89_strips_inline_keyword() {
    // The default path may emit the C99 `inline` keyword for `inline` fns;
    // the C89 path must not. Scan a fixture known to use closures/fn values.
    let c89 = cli(&["emit-c", "--c89", TERNARY]);
    for line in c89.lines() {
        if line.trim_start().starts_with('#') {
            continue;
        }
        let masked = strip_string_literals(line);
        assert!(
            !contains_word(&masked, "inline"),
            "--c89 output still contains the `inline` keyword: {line}"
        );
    }
}

/// True if `word` appears as a whole word in `s`.
fn contains_word(s: &str, word: &str) -> bool {
    let b = s.as_bytes();
    let w = word.as_bytes();
    for i in 0..b.len().saturating_sub(w.len() - 1) {
        if &b[i..i + w.len()] == w {
            let before_ok = i == 0 || !is_ident_char(b[i - 1]);
            let after_ok = i + w.len() >= b.len() || !is_ident_char(b[i + w.len()]);
            if before_ok && after_ok {
                return true;
            }
        }
    }
    false
}

#[test]
fn default_emit_c_is_unaffected_by_c89_flag() {
    // Without `--c89`, the C11 path still emits compound literals (the
    // runtime header alone contains them), so the default output differs
    // from the C89 output and retains the constructs the rewrite removes.
    let default = cli(&["emit-c", HELLO]);
    let c89 = cli(&["emit-c", "--c89", HELLO]);
    assert_ne!(default, c89, "default and --c89 output should differ");
    assert!(has_compound_literal(&default), "default output should still contain compound literals");
}

#[test]
fn c89_output_is_deterministic() {
    let a = cli(&["emit-c", "--c89", TERNARY]);
    let b = cli(&["emit-c", "--c89", TERNARY]);
    assert_eq!(a, b, "--c89 output is not deterministic across runs");
    let root = repo_root();
    assert!(!a.contains(&*root.to_string_lossy()), "--c89 output contains an absolute repository path");
}

/// `--target=dos` implies `--c89` and defines `AND_DOS`, so the runtime drops
/// its POSIX-only facilities and compiles against the OpenWatcom 16-bit DOS
/// C library. The define must precede the runtime header, and the output must
/// still be strict C89.
#[test]
fn target_dos_defines_and_dos_and_is_c89() {
    let dos = cli(&["emit-c", "--target=dos", HELLO]);
    let plain = cli(&["emit-c", "--c89", HELLO]);

    assert!(dos.lines().any(|l| l.trim() == "#define AND_DOS 1"), "--target=dos output must define AND_DOS");
    // The define must come before the runtime header so AND_NO_POSIX is set
    // while the runtime's guards are evaluated.
    let dos_line = dos.lines().position(|l| l.trim() == "#define AND_DOS 1").unwrap();
    let rt_line = dos.lines().position(|l| l.contains("ANDLANG_RT_H")).unwrap();
    assert!(dos_line < rt_line, "AND_DOS must be defined before the runtime header");

    // Apart from the AND_DOS define, the DOS output matches the plain C89
    // output: the same rewrite ran.
    let dos_stripped: String = dos
        .lines()
        .filter(|l| *l != "#define AND_DOS 1")
        .map(|l| {
            format!(
                "{l}
"
            )
        })
        .collect();
    assert_eq!(dos_stripped, plain, "--target=dos differs from --c89 beyond the AND_DOS define");

    // No C99 `inline` keyword survives, same as the --c89 path.
    for line in dos.lines() {
        if line.trim_start().starts_with('#') {
            continue;
        }
        let masked = strip_string_literals(line);
        assert!(
            !contains_word(&masked, "inline"),
            "--target=dos output still contains the `inline` keyword: {line}"
        );
    }
}

/// An unknown `--target=` value is rejected with a clear message rather than
/// silently ignored.
#[test]
fn unknown_target_is_rejected() {
    let out = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .current_dir(repo_root())
        .args(["emit-c", "--target=linux", HELLO])
        .output()
        .unwrap();
    assert!(!out.status.success(), "--target=linux should be rejected");
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(err.contains("unknown target"), "expected an unknown-target error, got: {err}");
}

/// `--kernel` emits freestanding 8086 real-mode C (issue #96): the hosted
/// runtime and the C `main` are gone, the kernel prelude takes the runtime's
/// place, and the standard prelude is not imported (so no `String`/`List`
/// drop glue drags the allocator back in). The user's own functions remain.
#[test]
fn kernel_emits_freestanding_without_runtime_or_main() {
    let kernel = cli(&["emit-c", "--kernel", HELLO]);

    // The kernel prelude replaces the hosted runtime.
    assert!(kernel.contains("ANDLANG_KERNEL_H"), "--kernel output must emit the kernel prelude");
    assert!(!kernel.contains("ANDLANG_RT_H"), "--kernel output must not emit the hosted runtime");

    // The kernel emits a minimal C `main` entry that calls the kernel's own
    // entry function, so the linker can resolve an entry point. It is not the
    // hosted startup (no argc/argv, no runtime init).
    let main_line = kernel
        .lines()
        .find(|l| l.contains("int main("))
        .expect("--kernel output must emit a C main entry for the linker");
    assert!(main_line.contains("void"), "--kernel main entry must take no arguments: {main_line}");

    // The standard prelude is not imported, so its drop glue (which calls the
    // allocator) is absent.
    assert!(
        !kernel.contains("and_free("),
        "--kernel output must not pull in the standard prelude's drop glue"
    );

    // It is still strict C89 apart from the `_Bool` alias the prelude defines.
    for line in kernel.lines() {
        if line.trim_start().starts_with('#') {
            continue;
        }
        let masked = strip_string_literals(line);
        assert!(
            !contains_word(&masked, "inline"),
            "--kernel output still contains the `inline` keyword: {line}"
        );
    }
}

/// `@interrupt` marks a function as an 8086 interrupt handler: the emitter
/// gives it the target's interrupt calling convention (OpenWatcom's
/// `interrupt` keyword), which restores the registers and returns with `iret`
/// ([unsafe.x86], issue #96). The handler takes no parameters and returns
/// nothing.
#[test]
fn interrupt_emits_the_target_interrupt_convention() {
    let dir = std::env::temp_dir().join("andlang-c89-interrupt");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("isr.and");
    std::fs::write(
        &src,
        "@interrupt @unchecked
fn isr() {
    var x: u8 = 1
    x = x + 1
}

@unchecked
fn main() {
    isr()
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);

    // The handler is declared and defined with the `interrupt` keyword and an
    // empty parameter list, not the hosted C signature.
    assert!(
        out.contains("interrupt ") && out.contains("(void)"),
        "--interrupt output must use the interrupt calling convention with no parameters"
    );
    assert!(
        !out.lines().any(|l| l.contains("interrupt") && l.contains("int main(")),
        "main must not be an interrupt handler"
    );
}

/// An `@interrupt` handler that reads the saved-register frame and returns a
/// value (issue #96): the handler takes a `@repr(C)` struct laid out like the
/// target's frame, and its return value is written into the frame's saved-AX
/// slot by inline assembly, because the handler epilogue restores every
/// register from the frame after the body runs (a C `return` would be
/// overwritten before `iret`).
#[test]
fn interrupt_with_frame_param_and_return_writes_ax_slot() {
    let dir = std::env::temp_dir().join("andlang-c89-interrupt-frame");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("isr_frame.and");
    std::fs::write(
        &src,
        "@repr(C)
struct Frame {
    gs: u16
    fs: u16
    es: u16
    ds: u16
    di: u16
    si: u16
    bp: u16
    sp: u16
    bx: u16
    dx: u16
    cx: u16
    ax: u16
    ip: u16
    cs: u16
    flags: u32
}

@interrupt @unchecked
fn isr(r: Frame) -> u16 {
    r.ax + r.bx
}

@unchecked
fn main() {
    unsafe {
        std.x86.set_vector(0x60, isr)
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);

    // The handler keeps the `interrupt` keyword but takes the frame struct by
    // value (not `void`).
    assert!(
        out.lines().any(|l| l.contains("interrupt ") && l.contains("Frame") && !l.contains("(void)")),
        "the handler must take the frame struct by value: {out}"
    );
    // The return value is written into the saved-AX slot, not returned.
    assert!(
        out.contains("_asm mov ax,") && out.contains("[bp+22]"),
        "the handler return must be written to the saved-AX frame slot: {out}"
    );
    assert!(
        !out.lines().any(|l| l.trim_start().starts_with("return ") && l.contains("isr")),
        "the handler must not use a C `return` for its result"
    );
}
/// The segment and stack primitives (issue #96) lower to inline assembly
/// that stages each value through a temporary, because wcc's assembler takes
/// a bare symbol rather than a C cast expression. The kernel prelude must
/// also enable its DOS block (the register frame and primitives) by
/// defining `AND_DOS`.
#[test]
fn segment_intrinsics_emit_inline_asm_and_enable_dos() {
    let dir = std::env::temp_dir().join("andlang-c89-segment");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("seg.and");
    std::fs::write(
        &src,
        "@unchecked
fn main() {
    unsafe {
        std.x86.set_ds(0x1234)
        std.x86.set_es(0x5678)
        const es = std.x86.get_es()
        std.x86.set_ss_sp(0x9ABC, 0xDEF0)
        const sp = std.x86.get_sp()
        if sp == 0 {
        }
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);

    assert!(out.contains("#define AND_DOS 1"), "the kernel must enable the DOS prelude block");
    assert!(out.contains("_asm mov ds, ax;"), "set_ds must load DS via inline asm");
    assert!(out.contains("_asm mov es, ax;"), "set_es must load ES via inline asm");
    assert!(out.contains("and_es_tmp"), "get_es must stage ES through the prelude static");
    assert!(out.contains("_asm mov ss, ax;"), "set_ss_sp must load SS via inline asm");
    assert!(out.contains("_asm mov sp, ax;"), "set_ss_sp must load SP via inline asm");
    assert!(out.contains("and_sp_tmp"), "get_sp must stage SP through the prelude static");
}

/// `std.x86.get_ss()` reads the stack segment register the same way
/// `get_ds` reads DS: wcc's assembler cannot move a segment register into a
/// C local directly, so the value is staged through a file-scope static.
#[test]
fn get_ss_reads_ss_via_inline_asm() {
    let dir = std::env::temp_dir().join("andlang-c89-getss");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("getss.and");
    std::fs::write(
        &src,
        "@unchecked
fn main() {
    unsafe {
        const ss = std.x86.get_ss()
        if ss == 0 {
        }
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);

    assert!(out.contains("_asm mov ax, ss;"), "get_ss must load SS into AX via inline asm: {out}");
    assert!(
        out.contains("_asm mov word ptr [and_ss_tmp], ax;"),
        "get_ss must stage SS through the prelude static: {out}"
    );
    assert!(out.contains("and_ss_tmp"), "get_ss must read back the prelude static: {out}");
    // The read must be of SS, not DS or ES: the `mov ax, ss` line must
    // immediately precede the staging store.
    let lines: Vec<&str> = out.lines().collect();
    assert!(
        lines
            .windows(2)
            .any(|w| w[0].trim() == "_asm mov ax, ss;" && w[1].trim() == "_asm mov word ptr [and_ss_tmp], ax;"),
        "get_ss must load SS and then stage it through and_ss_tmp: {out}"
    );
}

/// `std.x86.set_vector` installs a handler whose C signature is
/// `void (*)(void)`, but an andlang `@interrupt` handler takes a register
/// frame by value. The emitter casts the handler to the C-ABI
/// function-pointer type at the call site so the parameter types agree (wcc
/// E1071 otherwise). The vector is written directly into the IVT by
/// `and_x86_set_vector` rather than through DOS's `_dos_setvect`, which is a
/// no-op on bare metal.
#[test]
fn set_vector_casts_handler_to_c_abi_function_pointer() {
    let dir = std::env::temp_dir().join("andlang-c89-setvector");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("vec.and");
    std::fs::write(
        &src,
        "@repr(C)
struct Frame {
    gs: u16
    fs: u16
    es: u16
    ds: u16
    di: u16
    si: u16
    bp: u16
    sp: u16
    bx: u16
    dx: u16
    cx: u16
    ax: u16
    ip: u16
    cs: u16
    flags: u32
}

@interrupt @unchecked
fn isr(r: Frame) -> u16 {
    r.ax
}

@unchecked
fn main() {
    unsafe {
        std.x86.set_vector(0x60, isr)
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    assert!(
        out.contains("and_x86_set_vector(") && out.contains("(void (*)(void))"),
        "set_vector must cast the handler to a C-ABI function pointer: {out}"
    );
}

/// `std.x86.interrupt` lowers to OpenWatcom's `int86`, which does not support
/// aliasing its input and output register frames: the frame is split into a
/// private output frame and copied back, so the two `int86` frame arguments
/// are never the same object.
#[test]
fn interrupt_uses_separate_in_out_frames() {
    let dir = std::env::temp_dir().join("andlang-c89-int86");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("intr.and");
    std::fs::write(
        &src,
        "@repr(C)
struct Regs {
    ax: u16
    bx: u16
    cx: u16
    dx: u16
    si: u16
    di: u16
}

@unchecked
fn main() {
    unsafe {
        var r: Regs = Regs { ax: 0, bx: 0, cx: 0, dx: 0, si: 0, di: 0 }
        const p = std.ptr.addr_of_mut(mut r)
        const _ = std.x86.interrupt(0x21, p)
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    // int86x is called through the segment-preserving helper with a private
    // output frame, not the same pointer twice.
    assert!(out.contains("and_x86_interrupt("), "interrupt must lower to and_x86_interrupt: {out}");
    // The input and output frame arguments must differ: there is a separate
    // `union REGS` output temp whose address is passed to the helper.
    assert!(
        out.lines().any(|l| l.trim_start().starts_with("union REGS t") && l.trim_end().ends_with(";")),
        "interrupt must declare a private output frame: {out}"
    );
    assert!(
        out.contains("&t") && out.contains("and_x86_interrupt("),
        "and_x86_interrupt must receive the address of the private output frame: {out}"
    );
}

#[test]
fn kernel_dos_regs_matches_openwatcom_wordregs_size() {
    let dir = std::env::temp_dir().join("andlang-c89-dos-regs-layout");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("regs.and");
    std::fs::write(&src, "@unchecked\nfn main() {}\n").unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    assert!(
        out.contains("unsigned int cflag;"),
        "OpenWatcom WORDREGS includes a trailing cflag word: {out}"
    );
}

/// `std.x86.read_vector` reads the raw far vector from the interrupt vector
/// table (physical address 0), returning `(segment << 16) | offset`. A kernel
/// uses it to save the vector it is about to replace.
#[test]
fn read_vector_emits_the_ivt_read() {
    let dir = std::env::temp_dir().join("andlang-c89-readvector");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("rv.and");
    std::fs::write(
        &src,
        "@unchecked
fn main() {
    unsafe {
        const v = std.x86.read_vector(0x21)
        if v == 0 {
        }
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    assert!(out.contains("and_x86_read_vector("), "read_vector must lower to the prelude's IVT read: {out}");
    assert!(
        out.contains("static uint32_t and_x86_read_vector("),
        "the kernel prelude must define the IVT read: {out}"
    );
}

/// An `@interrupt` handler that returns a constant stages the value through a
/// local before writing it to the saved-AX slot. wcc's inline assembler takes
/// a bare symbol, not a C cast expression, so `_asm mov ax, ((uint16_t)0)`
/// would be rejected (E1156); the emitter declares `uint16_t tN = ...` first.
#[test]
fn interrupt_constant_return_stages_through_a_local() {
    let dir = std::env::temp_dir().join("andlang-c89-interrupt-const");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("isr_const.and");
    std::fs::write(
        &src,
        "@repr(C)
struct Frame {
    gs: u16
    fs: u16
    es: u16
    ds: u16
    di: u16
    si: u16
    bp: u16
    sp: u16
    bx: u16
    dx: u16
    cx: u16
    ax: u16
    ip: u16
    cs: u16
    flags: u32
}

@interrupt @unchecked
fn isr(r: Frame) -> u16 {
    0
}

@unchecked
fn main() {
    unsafe {
        std.x86.set_vector(0x60, isr)
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    // The constant is staged into a local, and the inline asm reads the local.
    assert!(
        out.lines().any(|l| l.trim_start().starts_with('t') && l.contains("= ((uint16_t)0ULL);")),
        "the constant return must be staged into a local: {out}"
    );
    assert!(
        !out.lines().any(|l| l.contains("_asm mov ax, ((uint16_t)")),
        "the inline asm must not read a C cast expression directly: {out}"
    );
    assert!(out.contains("[bp+22]"), "the staged value must still be written to the saved-AX slot: {out}");
}

/// An explicit early `return` in an `@interrupt` handler returning `u16`
/// must take the same path as the tail return: restore the program's
/// SS:SP, stage the value through a local, and write it to the saved-AX
/// slot at `[bp+22]`. A plain C `return` is discarded by Watcom's `iret`
/// epilogue, so the early return must not emit one.
#[test]
fn interrupt_early_return_writes_ax_slot() {
    let dir = std::env::temp_dir().join("andlang-c89-interrupt-early-return");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("isr_early.and");
    std::fs::write(
        &src,
        "@repr(C)
struct Frame {
    gs: u16
    fs: u16
    es: u16
    ds: u16
    di: u16
    si: u16
    bp: u16
    sp: u16
    bx: u16
    dx: u16
    cx: u16
    ax: u16
    ip: u16
    cs: u16
    flags: u32
}

@interrupt @unchecked
fn isr(r: Frame) -> u16 {
    if r.ax == 0 {
        return 0x42
    }
    r.bx
}

@unchecked
fn main() {
    unsafe {
        std.x86.set_vector(0x60, isr)
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    // Returning across a stack switch would pop the wrong return address.
    assert!(!out.contains("and_x86_restore_program_stack();"));
    assert!(!out.contains("and_x86_set_kernel_stack();"));
    assert_eq!(
        out.matches("_asm mov word ptr [bp+22], ax;").count(),
        2,
        "early and tail returns must each write the saved-AX slot: {out}"
    );
    // The early return's value must be staged through a local before the
    // inline asm reads it (0x42 renders as the decimal literal 66).
    assert!(
        out.lines().any(|l| l.contains("= ((uint16_t)66ULL);")),
        "the early return must stage its value through a local: {out}"
    );
    // The early return must not hand its value to a C `return`: it exits
    // with a bare `return;` after the saved-AX write instead.
    assert!(
        !out.lines().any(|l| l.contains("return ((uint16_t)")),
        "an interrupt handler must not emit a C return carrying its value: {out}"
    );
    assert_eq!(
        out.lines().filter(|l| l.trim() == "return;").count(),
        1,
        "the early return must exit with a bare return after the AX write: {out}"
    );
}

/// The inline-assembly escape (`asm "..."`, [hw.asm]) emits the template's
/// instructions verbatim as OpenWatcom `_asm` statements on the DOS target,
/// one per `;`-separated instruction. It is only allowed inside an `unsafe`
/// block: outside one it is E0901.
#[test]
fn asm_escape_emits_verbatim_and_requires_unsafe() {
    let dir = std::env::temp_dir().join("andlang-c89-asm");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("asm.and");
    let q = '\u{22}';
    let program = format!(
        "@unchecked
fn main() {{
    unsafe {{
        asm {q}mov ax, ds; mov word ptr [and_ds_tmp], ax{q}
        asm {q}cli{q}
    }}
}}
"
    );
    std::fs::write(&src, program).unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    // Each instruction becomes one `_asm` statement, split on `;`.
    assert!(out.contains("_asm mov ax, ds;"), "the template's first instruction must be emitted: {out}");
    assert!(
        out.contains("_asm mov word ptr [and_ds_tmp], ax;"),
        "the template's second instruction must be emitted: {out}"
    );
    assert!(out.contains("_asm cli;"), "a second asm statement must be emitted: {out}");

    // Outside an `unsafe` block the escape is rejected (E0901).
    let bad = dir.join("asm_bad.and");
    let bad_program = format!(
        "@unchecked
fn main() {{
    asm {q}cli{q}
}}
"
    );
    std::fs::write(&bad, bad_program).unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .current_dir(repo_root())
        .args(["emit-c", "--kernel", bad.to_str().unwrap()])
        .output()
        .unwrap();
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success(), "asm outside unsafe must fail: {stderr}");
    assert!(stderr.contains("E0901"), "asm outside unsafe must report E0901: {stderr}");
}

/// `std.x86.far_call` and `std.x86.far_jump` lower to the prelude's far
/// transfer helpers. wcc's inline assembler rejects `call far ptr <expr>`
/// (E1156) but accepts `call dword ptr [<array>]` over a far pointer staged
/// into a file-scope array, so the helpers stage the segment and offset into
/// `and_far_ptr` before the transfer. Both are unsafe (E0901 outside `unsafe`).
#[test]
fn far_transfer_intrinsics_lower_to_prelude_helpers() {
    let dir = std::env::temp_dir().join("andlang-c89-far");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("far.and");
    std::fs::write(
        &src,
        "@unchecked
fn main() {
    unsafe {
        std.x86.far_call(0x1234, 0x5678)
        std.x86.far_jump(0xABCD, 0xEF01)
    }
}
",
    )
    .unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    // The call sites lower to the prelude helpers, not to inline `call far`.
    assert!(
        out.contains("and_x86_far_call(") && out.contains("and_x86_far_jump("),
        "far transfer must lower to the prelude helpers: {out}"
    );
    // The prelude defines the helpers and stages through the far-pointer array.
    assert!(
        out.contains("static void and_x86_far_call(uint16_t seg, uint16_t off)"),
        "the prelude must define the far-call helper: {out}"
    );
    assert!(
        out.contains("_asm call dword ptr [and_far_ptr];"),
        "the far-call helper must use the verified `call dword ptr [<array>]` form: {out}"
    );
    assert!(
        out.contains("_asm jmp dword ptr [and_far_ptr];"),
        "the far-jump helper must use the verified `jmp dword ptr [<array>]` form: {out}"
    );
    assert!(
        out.contains("static uint16_t and_far_ptr[2];"),
        "the prelude must stage the far pointer through a two-word array: {out}"
    );
}
#[test]
fn segmented_copy_intrinsics_lower_to_ds_es_copy_helpers() {
    let dir = std::env::temp_dir().join("andlang-c89-segmented-copy");
    std::fs::create_dir_all(&dir).unwrap();
    let src = dir.join("copy.and");
    std::fs::write(&src, "@unchecked\nfn main() {\n    var bytes: [u8; 16] = [0; 16]\n    unsafe {\n        std.x86.far_copy_from_seg(0x1234, 0x0100, bytes.as_mut_ptr(), 16)\n        std.x86.far_copy_to_seg(0x1234, 0x0100, bytes.as_ptr(), 16)\n    }\n}\n").unwrap();
    let out = cli(&["emit-c", "--kernel", src.to_str().unwrap()]);
    assert!(out.contains("and_x86_far_copy_from_seg("), "from-segment intrinsic missing: {out}");
    assert!(out.contains("and_x86_far_copy_to_seg("), "to-segment intrinsic missing: {out}");
    assert!(out.contains("_asm rep movsb;"), "helpers must emit the byte-copy instruction: {out}");
    assert!(out.contains("_asm push es;"), "helpers must preserve ES: {out}");
}
