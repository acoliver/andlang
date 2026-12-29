/* Experimental Watcom real-mode runtime for the self-hosted compiler.
 * No hosted startup, allocator or DOS dependency for failed checks. */
#if defined(__WATCOMC__) && !defined(__386__)
#define AND_DOS 1
#endif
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
typedef unsigned short usize;
typedef signed short isize;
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

/* `NULL` for pointer comparisons and null-pointer casts. Defined here so the
 * kernel prelude stays header-free; a hosted runtime's stddef.h is not
 * available in the freestanding 8086 translation unit. */
#ifndef NULL
#define NULL ((void *)0)
#endif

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

/* The profile has no unwinder. Fail before evaluating a bad C operation.
 * A Watcom build cannot return from a failed check, even after an NMI.
 * The host build has the same 16-bit integer limits for regression tests. */
static void and_kernel_trap(void) {
#if defined(__WATCOMC__)
    _asm cli;
    for (;;) { _asm hlt; }
#else
    __builtin_trap();
#endif
}

typedef uint8_t and_panic_site;
static AND_UNUSED size_t and_index(size_t i, size_t len, and_panic_site site) {
    (void)site;
    if (i >= len) and_kernel_trap();
    return i;
}

static AND_UNUSED void and_check_range(size_t lo, size_t hi, size_t len,
                                        bool has_lo, bool has_hi, and_panic_site site) {
    (void)site; (void)has_lo; (void)has_hi;
    if (lo > hi || hi > len) and_kernel_trap();
}

/* W is an unsigned type at least as wide as int, even for byte operands.
 * This prevents C's promotions from making a wrapping product or shift
 * signed. Checked operations test the limits before any signed overflow.
 * Negating the minimum value is never used to compute its magnitude. */
#define AND_KERNEL_OPS(S,T,U,W,BITS,SGN,LO,HI) \
static AND_UNUSED T and_wrapping_add_##S(T a,T b) { return (T)((W)a+(W)b); } \
static AND_UNUSED T and_wrapping_sub_##S(T a,T b) { return (T)((W)a-(W)b); } \
static AND_UNUSED T and_wrapping_mul_##S(T a,T b) { return (T)((W)a*(W)b); } \
static AND_UNUSED T and_wrapping_neg_##S(T a) { return (T)((W)0-(W)a); } \
static AND_UNUSED T and_wrapping_shl_##S(T a,uint64_t n) { return (T)((W)a<<(n&(BITS-1))); } \
static AND_UNUSED T and_wrapping_shr_##S(T a,uint64_t n) { return (T)(a>>(n&(BITS-1))); } \
static AND_UNUSED T and_add_##S(T a,T b,and_panic_site s) { \
    (void)s; \
    if (b > 0 ? a > (HI)-b : a < (LO)-b) and_kernel_trap(); \
    return (T)(a+b); \
} \
static AND_UNUSED T and_sub_##S(T a,T b,and_panic_site s) { \
    (void)s; \
    if (b > 0 ? a < (LO)+b : a > (HI)+b) and_kernel_trap(); \
    return (T)(a-b); \
} \
static AND_UNUSED T and_mul_##S(T a,T b,and_panic_site s) { \
    U x, y, limit; \
    (void)s; \
    x = (SGN && a < 0) ? (U)((W)0-(W)a) : (U)a; \
    y = (SGN && b < 0) ? (U)((W)0-(W)b) : (U)b; \
    limit = (SGN && ((a<0)!=(b<0))) ? (U)(LO) : (U)(HI); \
    if (y && x > limit/y) and_kernel_trap(); \
    return (T)(a*b); \
} \
static AND_UNUSED T and_div_##S(T a,T b,and_panic_site s) { \
    (void)s; \
    if (b==0 || (SGN && a==(T)(LO) && b==(T)-1)) and_kernel_trap(); \
    return (T)(a/b); \
} \
static AND_UNUSED T and_rem_##S(T a,T b,and_panic_site s) { \
    (void)s; \
    if (b==0 || (SGN && a==(T)(LO) && b==(T)-1)) and_kernel_trap(); \
    return (T)(a%b); \
} \
static AND_UNUSED T and_neg_##S(T a,and_panic_site s) { \
    (void)s; \
    if (SGN ? a==(T)(LO) : a!=0) and_kernel_trap(); \
    return (T)(0-a); \
} \
static AND_UNUSED T and_shl_##S(T a,uint64_t n,and_panic_site s) { \
    (void)s; if (n>=BITS) and_kernel_trap(); return (T)((W)a<<n); \
} \
static AND_UNUSED T and_shr_##S(T a,uint64_t n,and_panic_site s) { \
    (void)s; if (n>=BITS) and_kernel_trap(); return (T)(a>>n); \
}

AND_KERNEL_OPS(i8,int8_t,uint8_t,unsigned,8,1,(-127-1),127)
AND_KERNEL_OPS(u8,uint8_t,uint8_t,unsigned,8,0,0,255U)
AND_KERNEL_OPS(i16,int16_t,uint16_t,unsigned,16,1,(-32767-1),32767)
AND_KERNEL_OPS(u16,uint16_t,uint16_t,unsigned,16,0,0,65535U)
AND_KERNEL_OPS(isize,isize,usize,unsigned,16,1,(-32767-1),32767)
AND_KERNEL_OPS(usize,usize,usize,unsigned,16,0,0,65535U)
AND_KERNEL_OPS(i32,int32_t,uint32_t,uint32_t,32,1,(-2147483647L-1),2147483647L)
AND_KERNEL_OPS(u32,uint32_t,uint32_t,uint32_t,32,0,0,4294967295UL)
AND_KERNEL_OPS(i64,int64_t,uint64_t,uint64_t,64,1,(-9223372036854775807LL-1),9223372036854775807LL)
AND_KERNEL_OPS(u64,uint64_t,uint64_t,uint64_t,64,0,0,18446744073709551615ULL)
#undef AND_KERNEL_OPS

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
 * 8086 exposes to a software interrupt, in the order `int86x` fills them. */
typedef struct {
    uint16_t ax;
    uint16_t bx;
    uint16_t cx;
    uint16_t dx;
    uint16_t si;
    uint16_t di;
} and_regs;

/* OpenWatcom's 16-bit WORDREGS has six general-purpose words followed by
 * the 16-bit carry-flag result. The int86 implementation copies this entire
 * 14-byte union, even though callers normally consume only the first six
 * words. Keep this layout in sync with <i86.h>. */
typedef struct {
    uint16_t ax;
    uint16_t bx;
    uint16_t cx;
    uint16_t dx;
    uint16_t si;
    uint16_t di;
    uint16_t cflag;
} and_regs_w;

union REGS {
    struct {
        uint16_t ax;
        uint16_t bx;
        uint16_t cx;
        uint16_t dx;
        uint16_t si;
        uint16_t di;
        unsigned int cflag;
    } w;
};

struct SREGS {
    unsigned short es;
    unsigned short cs;
    unsigned short ss;
    unsigned short ds;
};

extern int int86x(int nr, const union REGS *in, union REGS *out, struct SREGS *seg);
extern void segread(struct SREGS *seg);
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

/* `std.x86.get_bp()` stages the base pointer through this static, the same
 * way `get_sp` stages SP. Initialized so it lands in _DATA, not _BSS: the
 * BSS size drives cstart's stack-top wrap, and a 2-byte _BSS growth here
 * pushed the kernel's stack into a live static. */
static uint16_t and_bp_tmp = 0;

static uint16_t and_ds_tmp;
static uint16_t and_es_tmp;
static uint16_t and_ss_tmp;
static uint16_t and_x86_ss_tmp;
static uint16_t and_x86_sp_tmp;
static uint16_t and_x86_push_tmp;
static uint16_t and_x86_input_es;
static uint8_t and_x86_es_explicit;
static uint16_t and_x86_restore_ds;
static uint16_t and_x86_restore_es;

/* The kernel's interrupt stack (SS:SP) and data segment, set by the kernel
 * at boot. `and_x86_set_kernel_stack` switches to them when a handler runs
 * with a program's stack (SS != DS). Initialized so the statics land in
 * _DATA, not _BSS: the BSS size drives cstart's stack-top wrap. */
static uint16_t and_x86_kernel_ss = 0;
static uint16_t and_x86_kernel_sp = 0;
static uint16_t and_x86_kernel_ds = 0;
static uint16_t and_x86_saved_ss = 0;
static uint16_t and_x86_saved_sp = 0;

/* Watcom's segread()/int86x() write through pointer arguments using DS-relative
 * addressing (mov [bx],ax). That is only correct when DS==SS, as in a normal
 * Watcom DOS program whose stack lives inside DGROUP. The bare-metal kernel
 * runs with SS==DS==DGROUP (the boot engine places the stack high inside the
 * DGROUP segment, above all statics), so a stack-local SREGS/Regs is written
 * through DS correctly. We still stage SREGS in a DGROUP static because
 * int86x's trampoline stores the *interrupt's* DS/ES back into the SREGS
 * struct on return, and a BIOS handler that leaves DS=0 (e.g. SeaBIOS int 10h
 * teletype) would otherwise collapse the kernel's DGROUP base; the static plus
 * the explicit DS/ES restore below keeps the base stable. */
static struct SREGS and_seg_static;
static union REGS  and_regs_static;
/* Initialized so it lands in _DATA, not _BSS: an uninitialized
 * static here lands at the top of _BSS, above the cstart BSS_end
 * that sets the stack top, and the stack grows down through it,
 * aliasing the output frame with the current call frame. */
static union REGS  and_regs_out_static = { { 0 } };

static int and_x86_interrupt(int nr, const union REGS *in, union REGS *out) {
    int status;
    uint16_t ds_before;
    uint16_t es_before;
    _asm mov ax, ds;
    _asm mov and_ds_tmp, ax;
    _asm mov ax, es;
    _asm mov and_es_tmp, ax;
    segread(&and_seg_static);
    ds_before = and_ds_tmp;
    es_before = and_es_tmp;
    if (and_x86_es_explicit) {
        and_seg_static.es = and_x86_input_es;
    }
    and_regs_static = *in;
    status = int86x(nr, &and_regs_static, &and_regs_out_static, &and_seg_static);
    *out = and_regs_out_static;
    and_x86_input_es = es_before;
    and_x86_restore_ds = ds_before;
    and_x86_restore_es = es_before;
    _asm mov ax, and_x86_restore_es;
    _asm mov es, ax;
    _asm mov ax, and_x86_restore_ds;
    _asm mov ds, ax;
    return status;
}

static uint8_t and_interrupt_frame(uint8_t nr, union REGS *r) {
    union REGS out;
    int status;
    out = *r;
    status = and_x86_interrupt(nr, r, &out);
    *r = out;
    return (uint8_t)status;
}

static uint16_t and_ivt_off;
static uint16_t and_ivt_seg;
/* Switch to the kernel's interrupt stack and data segment. An
 * @interrupt handler entered with a program's SS != DS must switch
 * before any near pointer struct is copied: the Watcom frame copy
 * uses DS-defaulted movsw/rep movs, which is only correct when
 * SS==DS, and the handler's own locals are addressed through SS:BP.
 * The interrupted program's SS:SP is saved in file-scope statics
 * first, and the kernel's SS:SP and DS are staged the same way, so
 * no stack local is read through SS:BP after the switch. The
 * caller restores the saved SS:SP before its epilogue's iret: the
 * hardware frame (IP, CS, FLAGS) is still on the program's stack,
 * so the epilogue's pops must run on that stack, not the kernel's. */
static uint16_t and_x86_set_kernel_stack(void) {
    _asm mov ax, ss;
    _asm mov word ptr and_x86_saved_ss, ax;
    _asm mov ax, sp;
    _asm mov word ptr and_x86_saved_sp, ax;
    _asm mov ax, and_x86_kernel_sp;
    _asm mov sp, ax;
    _asm mov ax, and_x86_kernel_ss;
    _asm mov ss, ax;
    _asm mov ax, and_x86_kernel_ds;
    _asm mov ds, ax;
    return and_x86_saved_sp;
}

/* Restore the interrupted program's SS:SP before an @interrupt
 * handler's epilogue runs iret. The hardware frame sits on the
 * program's stack, so the epilogue's pops must run there. The
 * saved values are read from file-scope statics (DS-relative), so
 * the switch is safe even after the handler's DS was moved. */
static void and_x86_restore_program_stack(void) {
    _asm mov ax, and_x86_saved_sp;
    _asm mov sp, ax;
    _asm mov ax, and_x86_saved_ss;
    _asm mov ss, ax;
}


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

/* Install a handler by writing the IVT entry directly (ES:BX = nr*4). The
 * bare-metal kernel has no DOS, so Watcom's `_dos_setvect` (which issues
 * INT 21h AH=25h) silently does nothing: INT 21h falls through to the SeaBIOS
 * default vector. The handler offset/segment are staged through file-scope
 * statics because wcc's inline assembler takes a bare symbol, not a C cast
 * expression; the caller stores the handler pointer into `and_ivt_handler`
 * before calling. */
static void (*and_ivt_handler)(void);
static uint16_t and_ivt_nr;

static void and_x86_set_vector(uint16_t nr, void (*handler)(void)) {
    and_ivt_handler = handler;
    and_ivt_nr = nr;
    _asm push es;
    _asm push bx;
    _asm xor ax, ax;
    _asm mov es, ax;
    _asm mov bx, and_ivt_nr;
    _asm shl bx, 1;
    _asm shl bx, 1;
    _asm mov ax, word ptr and_ivt_handler;
    _asm mov word ptr es:[bx], ax;
    _asm mov ax, cs;
    _asm mov word ptr es:[bx+2], ax;
    _asm pop bx;
    _asm pop es;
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

/* Copy between DS and an explicit real-mode segment. `rep movsb` uses
 * DS:SI -> ES:DI, and DS must keep pointing at kernel statics for every
 * compiler-generated access, so the two directions need different handling.
 * Callers must reject offset wrap. */
/* Far -> near: the SOURCE must be DS:SI, so DS is temporarily loaded with the
 * far segment and the kernel segment moves to ES (the destination side). All
 * C parameters are read into registers BEFORE DS changes, because an _asm
 * operand naming a C variable may resolve through whatever DS holds at that
 * moment. DS is restored before returning so kernel statics stay reachable. */
static void and_x86_far_copy_from_seg(uint16_t segment, uint16_t offset_value, uint8_t *dst, uint16_t len) {
    uint16_t dst_off;
    if (len == 0) return;
    dst_off = (uint16_t)dst;
    _asm push es;
    _asm push ds;
    _asm push si;
    _asm push di;
    _asm push cx;
    _asm mov si, offset_value;
    _asm mov di, dst_off;
    _asm mov cx, len;
    _asm mov ax, segment;
    _asm push ax;
    _asm mov ax, ds;
    _asm mov es, ax;
    _asm pop ax;
    _asm mov ds, ax;
    _asm cld;
    _asm rep movsb;
    _asm pop cx;
    _asm pop di;
    _asm pop si;
    _asm pop ds;
    _asm pop es;
}

static void and_x86_far_copy_to_seg(uint16_t segment, uint16_t offset_value, const uint8_t *src, uint16_t len) {
    uint16_t src_off;
    uint16_t dst_off;
    if (len == 0) return;
    src_off = (uint16_t)src;
    dst_off = offset_value;
    _asm push es;
    _asm push si;
    _asm push di;
    _asm push cx;
    _asm mov ax, segment;
    _asm mov es, ax;
    _asm mov si, src_off;
    _asm mov di, dst_off;
    _asm mov cx, len;
    _asm cld;
    _asm rep movsb;
    _asm pop cx;
    _asm pop di;
    _asm pop si;
    _asm pop es;
}

/* Probe one byte at ES=segment:DI=offset: read it, write its complement,
 * re-read, and report whether the toggle stuck (1 = real RAM, 0 = ROM/mirror).
 * The whole toggle happens inside this routine through ES, so the kernel's DS
 * is never disturbed and there is no per-byte C-call overhead: this is the
 * fast path the boot memory scan uses to walk thousands of segments. The
 * original byte is restored before returning so the probe is side-effect free.
 * The boolean result is staged through a file-scope static because wcc cannot
 * move FLAGS into a C value directly. */
static uint16_t and_probe_ok;
static uint16_t and_probe_orig;
static uint16_t and_probe_back;
static uint16_t and_x86_mem_probe(uint16_t segment, uint16_t offset_value) {
    uint16_t res;
    _asm push es;
    _asm push bx;
    _asm push ax;
    _asm push dx;
    _asm mov ax, segment;
    _asm mov es, ax;
    _asm mov bx, offset_value;
    _asm mov al, es:[bx];      /* al = orig */
    _asm mov ah, al;
    _asm not ah;               /* ah = ~orig */
    _asm mov es:[bx], ah;      /* write complement */
    _asm mov dl, es:[bx];      /* dl = read-back */
    _asm not ah;               /* ah = orig */
    _asm mov es:[bx], ah;      /* restore original */
    _asm mov ah, 0;            /* zero-extend al -> ax = orig */
    _asm mov word ptr and_probe_orig, ax;
    _asm xor ah, ah;           /* zero-extend dl -> ax = read-back */
    _asm mov word ptr and_probe_back, ax;
    _asm pop dx;
    _asm pop ax;
    _asm pop bx;
    _asm pop es;
    /* toggle stuck iff read-back == complement of orig, i.e. orig != back */
    if (and_probe_orig != and_probe_back) { res = 1; } else { res = 0; }
    return res;
}
#endif /* AND_DOS */

#endif /* ANDLANG_KERNEL_H */