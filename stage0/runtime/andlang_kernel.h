/* Andlang freestanding kernel prelude (stage0). Emitted verbatim at the top
 * of every generated C file when compiling with `--kernel`, in place of the
 * hosted runtime (`andlang_rt.h`). A kernel has no C library: no stdio, no
 * allocator, no process spawn, no signals. This prelude provides only what
 * `@unchecked` andlang code needs to compile as freestanding 8086 real-mode
 * C:
 *
 *   - the fixed-width integer types, defined here rather than pulled from a
 *     header, so the translation unit depends on nothing but the compiler;
 *   - the wrapping integer operations, as `static` functions over C's
 *     well-defined unsigned wraparound (the hosted runtime routes these
 *     through overflow builtins; a kernel takes full responsibility for its
 *     own arithmetic and needs no panic path);
 *   - the 8086 instruction interface (`and_x86_*`), the language's bare-metal
 *     ABI: software interrupts with register state, port I/O, interrupt-vector
 *     install, and flag control. These compile to OpenWatcom's intrinsic
 *     primitives (`int86`, `inp`/`outp`, `_dos_setvect`, `_disable`/`_enable`)
 *     on the DOS target and to `__asm__` elsewhere; the kernel's dispatch,
 *     disk geometry, file management and device drivers are written in andlang
 *     on top of them.
 *
 * The kernel supplies its own entry point and memory layout; this prelude
 * deliberately emits no `main`, no startup and no exit path. */

#ifndef ANDLANG_KERNEL_H
#define ANDLANG_KERNEL_H

/* ---- Fixed-width integer types ---------------------------------------- */
/* Defined directly so the unit needs no header. The widths match the andlang
 * integer types (`u8`..`u64`, `i8`..`i64`); `usize`/`isize` follow the target
 * pointer width, which on the 8086 real-mode target is 16 bits. */
typedef unsigned char uint8_t;
typedef signed char int8_t;
typedef unsigned short uint16_t;
typedef signed short int16_t;
#if defined(__GNUC__) || defined(__clang__)
typedef unsigned int uint32_t;
typedef signed int int32_t;
typedef unsigned long long uint64_t;
typedef signed long long int64_t;
typedef unsigned int usize;
typedef signed int isize;
#else
/* OpenWatcom wcc (16-bit): `long` is 32 bits, `long long` is 64. A pointer is
 * 16 bits (near) in the real-mode model, so `usize`/`isize` are 16 bits. */
typedef unsigned long uint32_t;
typedef signed long int32_t;
typedef unsigned long long uint64_t;
typedef signed long long int64_t;
typedef unsigned short usize;
typedef signed short isize;
#endif

/* `size_t` is the width of a pointer on the target; the andlang type table
 * references it for `str`/`String` lengths even when a kernel never builds a
 * string, so it is defined here rather than pulled from a header. `ptrdiff_t`
 * is its signed counterpart, used by pointer arithmetic. */
typedef usize size_t;
typedef isize ptrdiff_t;

/* `AND_UNUSED` marks a definition the compiler may legitimately leave
 * unreferenced (a kernel calls only the primitives it needs). The hosted
 * runtime uses the GCC/Clang attribute; other compilers, including OpenWatcom
 * wcc, take the empty form. */
#if defined(__GNUC__) || defined(__clang__)
#define AND_UNUSED __attribute__((unused))
#else
#define AND_UNUSED
#endif

/* ---- Boolean ----------------------------------------------------------- */
/* andlang's `bool` lowers to C's `bool`. C89 has no boolean type, but every
 * target andlang supports (`_Bool` in GCC/Clang, a wcc extension) provides
 * `_Bool`, so `bool` is an alias for it and `true`/`false` are defined. A
 * compiler that already has a standard `bool` (C99 and later) is left alone. */
#if !defined(__bool_true_false_are_defined) && !defined(__cplusplus)
#define __bool_true_false_are_defined 1
typedef _Bool bool;
#define false 0
#define true 1
#endif

/* ---- String view types ------------------------------------------------ */
/* The andlang type table emits a C struct for every `str` and `String` a
 * program mentions, and `println` mentions `String` even to format an
 * integer. A kernel that does no formatted output never calls the methods
 * below, but the structs must still be declared for the emitted type
 * definitions to compile. They mirror the hosted runtime's layout exactly. */
typedef struct {
    const uint8_t *ptr;
    size_t len;
} and_str;

typedef struct {
    uint8_t *ptr;
    size_t len;
    size_t cap;
} and_string;

/* ---- Wrapping integer operations -------------------------------------- */
/* `@unchecked` andlang arithmetic lowers to these. Unsigned overflow wraps by
 * definition; signed overflow is formed in the unsigned type and cast back,
 * which is implementation-defined but well-defined on every target andlang
 * supports (two's-complement wraparound). No operation can trap, so there is
 * no panic path and no runtime dependency. */

#define AND_KERNEL_INT_METHODS(S, T, UT, BITS)                                          \
    static AND_UNUSED T and_wrapping_add_##S(T a, T b) { return (T)(UT)((UT)a + (UT)b); }    \
    static AND_UNUSED T and_wrapping_sub_##S(T a, T b) { return (T)(UT)((UT)a - (UT)b); }    \
    static AND_UNUSED T and_wrapping_mul_##S(T a, T b) { return (T)(UT)((UT)a * (UT)b); }    \
    static AND_UNUSED T and_wrapping_neg_##S(T a) { return (T)(UT)((UT)0 - (UT)a); }         \
    static AND_UNUSED T and_wrapping_shl_##S(T a, uint32_t n) {                              \
        return (T)(UT)((UT)a << (n & ((uint32_t)(BITS) - 1)));                           \
    }                                                                                   \
    static AND_UNUSED T and_wrapping_shr_##S(T a, uint32_t n) {                              \
        return (T)(a >> (n & ((uint32_t)(BITS) - 1)));                                   \
    }

AND_KERNEL_INT_METHODS(u8, uint8_t, uint8_t, 8)
AND_KERNEL_INT_METHODS(u16, uint16_t, uint16_t, 16)
AND_KERNEL_INT_METHODS(u32, uint32_t, uint32_t, 32)
AND_KERNEL_INT_METHODS(u64, uint64_t, uint64_t, 64)
AND_KERNEL_INT_METHODS(i8, int8_t, uint8_t, 8)
AND_KERNEL_INT_METHODS(i16, int16_t, uint16_t, 16)
AND_KERNEL_INT_METHODS(i32, int32_t, uint32_t, 32)
AND_KERNEL_INT_METHODS(i64, int64_t, uint64_t, 64)
AND_KERNEL_INT_METHODS(usize, usize, usize, 16)
AND_KERNEL_INT_METHODS(isize, isize, usize, 16)

#undef AND_KERNEL_INT_METHODS

/* ---- Checked arithmetic ------------------------------------------------- */
/* Division, remainder, negation and the shift counts that andlang checks for
 * a trap still lower to a call here even inside `@unchecked`, because the
 * check is for a divide-by-zero or an overflow that the *caller* would have to
 * report. A kernel has nowhere to report to and supplies its own well-formed
 * operands, so these are the plain C operations: the check is simply absent.
 * The `site` argument (a panic location) is accepted and ignored, which keeps
 * the emitted call sites unchanged. */
typedef struct { const char *file; int line, col; } and_location;
typedef struct { and_location caller, library; } and_panic_site;

/* The per-program source name the panic sites name. A kernel never reaches a
 * panic path, so an empty name is enough to satisfy the initializer. */
static const char AND_FILE[] = "";

/* Bounds-checked index: a kernel has nowhere to report an out-of-bounds
 * access, so this is the identity. The caller supplies well-formed indices. */
static AND_UNUSED size_t and_index(size_t i, size_t len, and_panic_site site) {
    (void)len;
    (void)site;
    return i;
}

#define AND_KERNEL_CHECKED(S, T, UT, SIGNED, MINV)                                       \
    static AND_UNUSED T and_div_##S(T a, T b, and_panic_site site) {                      \
        (void)site;                                                                      \
        return (T)(a / b);                                                               \
    }                                                                                     \
    static AND_UNUSED T and_rem_##S(T a, T b, and_panic_site site) {                      \
        (void)site;                                                                      \
        return (T)(a % b);                                                               \
    }                                                                                     \
    static AND_UNUSED T and_neg_##S(T a, and_panic_site site) {                           \
        (void)site;                                                                      \
        return (T)(-a);                                                                  \
    }

AND_KERNEL_CHECKED(u8, uint8_t, uint8_t, 0, 0)
AND_KERNEL_CHECKED(u16, uint16_t, uint16_t, 0, 0)
AND_KERNEL_CHECKED(u32, uint32_t, uint32_t, 0, 0)
AND_KERNEL_CHECKED(u64, uint64_t, uint64_t, 0, 0)
AND_KERNEL_CHECKED(i8, int8_t, uint8_t, 1, 0x80)
AND_KERNEL_CHECKED(i16, int16_t, uint16_t, 1, 0x8000)
AND_KERNEL_CHECKED(i32, int32_t, uint32_t, 1, 0x80000000)
AND_KERNEL_CHECKED(i64, int64_t, uint64_t, 1, 0x8000000000000000LL)
AND_KERNEL_CHECKED(usize, usize, usize, 0, 0)
AND_KERNEL_CHECKED(isize, isize, isize, 1, 0x8000)

#undef AND_KERNEL_CHECKED

/* ---- 8086 instruction interface --------------------------------------- */
/* The bare-metal operations andlang's `std.x86` intrinsics lower to
 * ([unsafe.x86], issue #96). On the DOS target these are OpenWatcom's own
 * primitives: `int86` issues a software interrupt with a register frame,
 * `inp`/`outp`/`inpw`/`outpw` do port I/O, `_dos_setvect`/`_dos_getvect`
 * read and write the interrupt vector table, and `_disable`/`_enable`
 * control the interrupt flag. They are declared here so the emitted calls
 * compile; the kernel's dispatch, geometry and drivers are written in andlang
 * on top of them. The register frame matches OpenWatcom's `union REGS`: the
 * general-purpose registers as words, in AX BX CX DX SI DI order. */
#if defined(AND_DOS)
/* One general-purpose register set, word-wise: the six 16-bit registers the
 * 8086 exposes to a software interrupt, in the order `int86` fills them. */
typedef struct {
    uint16_t ax;
    uint16_t bx;
    uint16_t cx;
    uint16_t dx;
    uint16_t si;
    uint16_t di;
} and_regs;

/* OpenWatcom's register frame, laid out to match its own `union REGS`: the
 * six word registers, in the order `int86` fills them. `int86` reads the
 * input frame and writes the results into the output frame; the andlang
 * kernel passes an `and_regs` (or a `@repr(C)` struct with the same word
 * order) cast to this type. OpenWatcom's `union REGS` is exactly these six
 * words (its `x`/`w`/`h` members are aliases over the same 12 bytes), so the
 * frame must not grow a flags field: a wider struct makes the copy in and out
 * of the frame read and write past what `int86` expects. */
typedef struct {
    uint16_t ax;
    uint16_t bx;
    uint16_t cx;
    uint16_t dx;
    uint16_t si;
    uint16_t di;
} and_regs_w;

union REGS {
    struct {
        uint16_t ax;
        uint16_t bx;
        uint16_t cx;
        uint16_t dx;
        uint16_t si;
        uint16_t di;
    } w;
};

extern int int86(int nr, const union REGS *in, union REGS *out);
extern unsigned inp(unsigned port);
extern unsigned outp(unsigned port, unsigned value);
extern unsigned inpw(unsigned port);
extern unsigned outpw(unsigned port, unsigned value);
extern void _dos_setvect(unsigned nr, void (*handler)(void));
extern void (*_dos_getvect(unsigned nr))(void);
extern void _disable(void);
extern void _enable(void);

/* `std.x86.get_sp()` stages the stack pointer through this static: wcc's
 * inline assembler writes a named symbol, which C then reads back. */
static uint16_t and_sp_tmp;

/* `std.x86.get_ds()` stages the data segment the same way. */
static uint16_t and_ds_tmp;

/* Interrupt-vector access for a kernel that replaces DOS. The interrupt
 * vector table lives at physical address 0; entry `nr` holds the far
 * pointer (offset, then segment) of handler `nr`. `and_x86_read_vector`
 * returns `(segment << 16) | offset`, reading the table through ES with the
 * segment registers it clobbers saved and restored. A kernel uses this to
 * save the vector it is about to replace. */
static uint16_t and_ivt_off;
static uint16_t and_ivt_seg;

static uint32_t and_x86_read_vector(uint16_t nr) {
    _asm push es;
    _asm xor ax, ax;
    _asm mov es, ax;
    _asm push bx;
    _asm mov bx, nr;
    _asm shl bx, 1;
    _asm shl bx, 1;
    _asm mov ax, es:[bx];
    _asm mov word ptr and_ivt_off, ax;
    _asm mov ax, es:[bx+2];
    _asm mov word ptr and_ivt_seg, ax;
    _asm pop bx;
    _asm pop es;
    return ((uint32_t)and_ivt_seg << 16) | (uint32_t)and_ivt_off;
}

/* Far control transfer for a kernel that installs its own interrupt vectors
 * and dispatches through the vector table. wcc's inline assembler rejects
 * `call far ptr <symbol>` and `call far ptr [symbol]` (E1156), but accepts
 * `call dword ptr [<array>]` where the array holds the far pointer's two
 * words: [0] the offset, [1] the segment (verified in DOSBox). The pointer is
 * staged into a file-scope array first because the assembler takes a bare
 * symbol, not a C expression. A kernel uses `std.x86.far_call` to jump to a
 * handler whose segment and offset it read from the vector table. */
static uint16_t and_far_ptr[2];

static void and_x86_far_call(uint16_t seg, uint16_t off) {
    and_far_ptr[0] = off;
    and_far_ptr[1] = seg;
    _asm call dword ptr [and_far_ptr];
}

/* A far jump through a far pointer staged the same way. `jmp dword ptr
 * [<array>]` is the form wcc accepts (verified in DOSBox); a near jump would
 * not leave the caller's segment, which a vector-table dispatch must. */
static void and_x86_far_jump(uint16_t seg, uint16_t off) {
    and_far_ptr[0] = off;
    and_far_ptr[1] = seg;
    _asm jmp dword ptr [and_far_ptr];
}
#endif /* AND_DOS */

#endif /* ANDLANG_KERNEL_H */