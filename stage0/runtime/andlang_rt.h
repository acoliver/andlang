/* Andlang runtime for C output (stage0). Included verbatim at the top of
 * every generated C file, so the output is a single self-contained
 * translation unit. C11 plus the GCC/Clang overflow builtins, which every
 * supported C compiler provides. */
#ifndef ANDLANG_RT_H
#define ANDLANG_RT_H

/* POSIX (sigaltstack, sigaction) under -std=c11. */
#if !defined(_WIN32) && !defined(_XOPEN_SOURCE)
#define _XOPEN_SOURCE 700
#endif

#include <math.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if defined(__GNUC__) || defined(__clang__)
#define AND_NORETURN __attribute__((noreturn))
#define AND_UNUSED __attribute__((unused))
#define AND_COLD __attribute__((cold, noinline))
#else
#define AND_NORETURN _Noreturn
#define AND_UNUSED
#define AND_COLD
#endif

/* A borrowed UTF-8 string slice: `str`. */
typedef struct {
    const uint8_t *ptr;
    size_t len;
} and_str;

#define AND_STDOUT 1
#define AND_STDERR 2

#if !defined(_WIN32)
#include <signal.h>
#include <sys/resource.h>
#include <unistd.h>
/* Set while the runtime is inside stdio, so the stack-overflow handler
 * knows whether flushing stdout is safe. */
static volatile sig_atomic_t and_in_io = 0;
#define AND_IO_BEGIN() (and_in_io = 1)
#define AND_IO_END() (and_in_io = 0)
#else
#define AND_IO_BEGIN() ((void)0)
#define AND_IO_END() ((void)0)
#endif

static AND_NORETURN AND_COLD AND_UNUSED void and_io_panic(const char *what) {
    /* No source location: the failure is in the runtime's own I/O. */
    fflush(stdout);
    fprintf(stderr, "panic: failed writing to %s\n", what);
    exit(101);
}

/* Panic: print the message and location to stderr and exit with status 101
 * ([err.panic], decision D010). Stdout is flushed first so that output
 * written before the panic is not lost. */
static AND_NORETURN AND_COLD AND_UNUSED void and_panic(const char *msg, const char *file, int line, int col) {
    fflush(stdout);
    fprintf(stderr, "panic: %s\n  at %s:%d:%d\n", msg, file, line, col);
    fflush(stderr);
    exit(101);
}

/* `std.process.exit(code)` ([err.exit]): flush stdout, exit immediately. */
static AND_NORETURN AND_UNUSED void and_exit(int32_t code) {
    if (fflush(stdout) != 0) and_io_panic("stdout");
    exit(code);
}

/* Normal return from `main`. A failed flush (for example a full disk) is a
 * panic rather than silently lost output. */
static AND_UNUSED int and_exit_ok(void) {
    if (fflush(stdout) != 0) and_io_panic("stdout");
    return 0;
}

/* ---- Output ---------------------------------------------------------- */

static AND_UNUSED FILE *and_stream(int s) { return s == AND_STDERR ? stderr : stdout; }

/* Stderr output is not interleaved out of order with buffered stdout. */
static AND_UNUSED void and_begin_stderr(void) { fflush(stdout); }

static AND_UNUSED void and_write_bytes(int s, const void *p, size_t n) {
    if (n == 0) return;
    AND_IO_BEGIN();
    size_t w = fwrite(p, 1, n, and_stream(s));
    AND_IO_END();
    if (w != n) and_io_panic(s == AND_STDERR ? "stderr" : "stdout");
}

static AND_UNUSED void and_write_str(int s, and_str v) { and_write_bytes(s, v.ptr, v.len); }

static AND_UNUSED void and_write_newline(int s) { and_write_bytes(s, "\n", 1); }

static AND_UNUSED void and_write_bool(int s, bool v) {
    if (v) and_write_bytes(s, "true", 4);
    else and_write_bytes(s, "false", 5);
}

static AND_UNUSED void and_write_u64(int s, uint64_t v) {
    char buf[20];
    size_t i = sizeof buf;
    do {
        buf[--i] = (char)('0' + v % 10);
        v /= 10;
    } while (v != 0);
    and_write_bytes(s, buf + i, sizeof buf - i);
}

static AND_UNUSED void and_write_i64(int s, int64_t v) {
    if (v < 0) {
        and_write_bytes(s, "-", 1);
        /* Negate in unsigned arithmetic: correct for INT64_MIN. */
        and_write_u64(s, (uint64_t)0 - (uint64_t)v);
    } else {
        and_write_u64(s, (uint64_t)v);
    }
}

/* Display of floats ([std.fmt.spec], same as Rust's `{}`): the shortest
 * decimal digits that convert back to the same value, written positionally
 * (never with an exponent); "NaN", "inf", "-inf"; "-0" for negative zero.
 * snprintf and strtod/strtof are correctly rounded on every supported libc,
 * so trying increasing precisions finds the shortest round-tripping
 * digits. */
static AND_UNUSED void and_write_float_digits(int s, double v, int max_digits, bool is_f32) {
    if (isnan(v)) { and_write_bytes(s, "NaN", 3); return; }
    if (isinf(v)) {
        if (v < 0) and_write_bytes(s, "-inf", 4);
        else and_write_bytes(s, "inf", 3);
        return;
    }
    char buf[40];
    for (int prec = 0; prec < max_digits; prec++) {
        snprintf(buf, sizeof buf, "%.*e", prec, v);
        if (is_f32 ? strtof(buf, NULL) == (float)v : strtod(buf, NULL) == v) break;
    }
    /* buf is [-]d[.ddd]e[+-]xx: split into sign, digits and exponent. */
    const char *p = buf;
    bool neg = false;
    if (*p == '-') { neg = true; p++; }
    char digits[24];
    int nd = 0;
    while (*p != 'e') {
        if (*p != '.') digits[nd++] = *p;
        p++;
    }
    int exp = atoi(p + 1);
    while (nd > 1 && digits[nd - 1] == '0') nd--; /* "1.50e0" -> "15" */
    if (neg) and_write_bytes(s, "-", 1);
    if (exp < 0) {
        and_write_bytes(s, "0.", 2);
        for (int i = 0; i < -exp - 1; i++) and_write_bytes(s, "0", 1);
        and_write_bytes(s, digits, (size_t)nd);
    } else if (exp >= nd - 1) {
        and_write_bytes(s, digits, (size_t)nd);
        for (int i = 0; i < exp - (nd - 1); i++) and_write_bytes(s, "0", 1);
    } else {
        and_write_bytes(s, digits, (size_t)exp + 1);
        and_write_bytes(s, ".", 1);
        and_write_bytes(s, digits + exp + 1, (size_t)(nd - exp - 1));
    }
}

static AND_UNUSED void and_write_f64(int s, double v) { and_write_float_digits(s, v, 17, false); }
static AND_UNUSED void and_write_f32(int s, float v) { and_write_float_digits(s, (double)v, 9, true); }

/* Debug of primitives ([std.fmt.spec]). */
static AND_UNUSED void and_write_debug_f64(int s, double v) {
    and_write_f64(s, v);
    if (isfinite(v) && v == trunc(v)) and_write_bytes(s, ".0", 2);
}

static AND_UNUSED void and_write_debug_f32(int s, float v) {
    and_write_f32(s, v);
    if (isfinite(v) && v == truncf(v)) and_write_bytes(s, ".0", 2);
}

static AND_UNUSED void and_write_debug_str(int s, and_str v) {
    static const char hex[] = "0123456789abcdef";
    and_write_bytes(s, "\"", 1);
    size_t run = 0; /* start of the pending unescaped bytes */
    for (size_t i = 0; i < v.len; i++) {
        uint8_t c = v.ptr[i];
        char esc[8];
        size_t n = 0;
        switch (c) {
        case '"': esc[0] = '\\'; esc[1] = '"'; n = 2; break;
        case '\\': esc[0] = '\\'; esc[1] = '\\'; n = 2; break;
        case '\n': esc[0] = '\\'; esc[1] = 'n'; n = 2; break;
        case '\r': esc[0] = '\\'; esc[1] = 'r'; n = 2; break;
        case '\t': esc[0] = '\\'; esc[1] = 't'; n = 2; break;
        default:
            if (c < 0x20 || c == 0x7f) {
                esc[0] = '\\'; esc[1] = 'u'; esc[2] = '{';
                n = 3;
                if (c >= 0x10) esc[n++] = hex[c >> 4];
                esc[n++] = hex[c & 15];
                esc[n++] = '}';
            }
        }
        if (n != 0) {
            and_write_bytes(s, v.ptr + run, i - run);
            and_write_bytes(s, esc, n);
            run = i + 1;
        }
    }
    and_write_bytes(s, v.ptr + run, v.len - run);
    and_write_bytes(s, "\"", 1);
}

/* A panic with a formatted message: `and_panic_begin()`, the parts of the
 * message written to AND_STDERR, then `and_panic_end`. */
static AND_COLD AND_UNUSED void and_panic_begin(void) {
    fflush(stdout);
    and_write_bytes(AND_STDERR, "panic: ", 7);
}

static AND_NORETURN AND_COLD AND_UNUSED void and_panic_end(const char *file, int line, int col) {
    fprintf(stderr, "\n  at %s:%d:%d\n", file, line, col);
    fflush(stderr);
    exit(101);
}

/* ---- Strings --------------------------------------------------------- */

/* `s.byte_at(i)` ([types.string]). */
static AND_UNUSED uint8_t and_str_byte_at(and_str s, size_t i, const char *file, int line, int col) {
    if (i >= s.len) {
        and_panic_begin();
        and_write_bytes(AND_STDERR, "index out of bounds: the len is ", 32);
        and_write_u64(AND_STDERR, (uint64_t)s.len);
        and_write_bytes(AND_STDERR, " but the index is ", 18);
        and_write_u64(AND_STDERR, (uint64_t)i);
        and_panic_end(file, line, col);
    }
    return s.ptr[i];
}

static AND_UNUSED bool and_str_eq(and_str a, and_str b) {
    return a.len == b.len && (a.len == 0 || memcmp(a.ptr, b.ptr, a.len) == 0);
}

/* Lexicographic byte order (= Unicode scalar order for UTF-8). */
static AND_UNUSED int and_str_cmp(and_str a, and_str b) {
    size_t n = a.len < b.len ? a.len : b.len;
    int c = n == 0 ? 0 : memcmp(a.ptr, b.ptr, n);
    if (c != 0) return c < 0 ? -1 : 1;
    return a.len < b.len ? -1 : (a.len > b.len ? 1 : 0);
}

/* ---- Memory ---------------------------------------------------------- */

/* Allocation that panics instead of returning NULL ([mem.alloc]). */
static AND_UNUSED void *and_alloc(size_t size) {
    void *p = malloc(size == 0 ? 1 : size);
    if (p == NULL) {
        fflush(stdout);
        fputs("panic: out of memory\n", stderr);
        exit(101);
    }
    return p;
}

/* ---- Checked integer arithmetic ([types.int.overflow], D008) ---------
 * One set of functions per integer type. Panic messages are part of the
 * language's observable behavior ([sem.diff]). */

#define AND_LOC const char *file, int line, int col

#define AND_INT_OPS(S, T, SIGNED, MINV, BITS)                                                   \
    static AND_UNUSED T and_add_##S(T a, T b, AND_LOC) {                                        \
        T r;                                                                                    \
        if (__builtin_add_overflow(a, b, &r)) and_panic("attempt to add with overflow", file, line, col); \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_sub_##S(T a, T b, AND_LOC) {                                        \
        T r;                                                                                    \
        if (__builtin_sub_overflow(a, b, &r))                                                   \
            and_panic("attempt to subtract with overflow", file, line, col);                    \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_mul_##S(T a, T b, AND_LOC) {                                        \
        T r;                                                                                    \
        if (__builtin_mul_overflow(a, b, &r))                                                   \
            and_panic("attempt to multiply with overflow", file, line, col);                    \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_div_##S(T a, T b, AND_LOC) {                                        \
        if (b == 0) and_panic("attempt to divide by zero", file, line, col);                    \
        if (SIGNED && a == (T)(MINV) && b == (T)-1)                                             \
            and_panic("attempt to divide with overflow", file, line, col);                      \
        return (T)(a / b);                                                                      \
    }                                                                                           \
    static AND_UNUSED T and_rem_##S(T a, T b, AND_LOC) {                                        \
        if (b == 0) and_panic("attempt to calculate the remainder with a divisor of zero", file, line, col); \
        if (SIGNED && a == (T)(MINV) && b == (T)-1)                                             \
            and_panic("attempt to calculate the remainder with overflow", file, line, col);     \
        return (T)(a % b);                                                                      \
    }                                                                                           \
    static AND_UNUSED T and_neg_##S(T a, AND_LOC) {                                             \
        if (SIGNED && a == (T)(MINV)) and_panic("attempt to negate with overflow", file, line, col); \
        return (T)(0 - a);                                                                      \
    }                                                                                           \
    static AND_UNUSED T and_shl_##S(T a, uint64_t n, AND_LOC) {                                 \
        if (n >= (uint64_t)(BITS)) and_panic("attempt to shift left with overflow", file, line, col); \
        return (T)((uint64_t)a << n);                                                           \
    }                                                                                           \
    static AND_UNUSED T and_shr_##S(T a, uint64_t n, AND_LOC) {                                 \
        if (n >= (uint64_t)(BITS)) and_panic("attempt to shift right with overflow", file, line, col); \
        return (T)(a >> n);                                                                     \
    }

AND_INT_OPS(i8, int8_t, 1, INT8_MIN, 8)
AND_INT_OPS(i16, int16_t, 1, INT16_MIN, 16)
AND_INT_OPS(i32, int32_t, 1, INT32_MIN, 32)
AND_INT_OPS(i64, int64_t, 1, INT64_MIN, 64)
AND_INT_OPS(isize, ptrdiff_t, 1, PTRDIFF_MIN, sizeof(ptrdiff_t) * 8)
AND_INT_OPS(u8, uint8_t, 0, 0, 8)
AND_INT_OPS(u16, uint16_t, 0, 0, 16)
AND_INT_OPS(u32, uint32_t, 0, 0, 32)
AND_INT_OPS(u64, uint64_t, 0, 0, 64)
AND_INT_OPS(usize, size_t, 0, 0, sizeof(size_t) * 8)

#undef AND_INT_OPS

/* `as!` from a float to an integer: truncate toward zero, saturate at the
 * limits, NaN to 0 ([types.conv]). Comparisons use powers of two, which are
 * exact in double, so no out-of-range conversion (undefined in C) happens. */
#define AND_F2I(S, T, SIGNED, BITS)                                                \
    static AND_UNUSED T and_f2i_##S(double x) {                                    \
        if (x != x) return 0;                                                      \
        if (SIGNED) {                                                              \
            double lim = ldexp(1.0, (BITS) - 1);                                   \
            if (x <= -lim) return (T)((uint64_t)1 << ((BITS) - 1)); /* MIN */     \
            if (x >= lim) return (T)(((uint64_t)1 << ((BITS) - 1)) - 1); /* MAX */ \
        } else {                                                                   \
            if (x <= -1.0) return 0;                                               \
            if (x >= ldexp(1.0, (BITS))) return (T)~(T)0;                          \
        }                                                                          \
        return (T)x;                                                               \
    }

AND_F2I(i8, int8_t, 1, 8)
AND_F2I(i16, int16_t, 1, 16)
AND_F2I(i32, int32_t, 1, 32)
AND_F2I(i64, int64_t, 1, 64)
AND_F2I(isize, ptrdiff_t, 1, (int)(sizeof(ptrdiff_t) * 8))
AND_F2I(u8, uint8_t, 0, 8)
AND_F2I(u16, uint16_t, 0, 16)
AND_F2I(u32, uint32_t, 0, 32)
AND_F2I(u64, uint64_t, 0, 64)
AND_F2I(usize, size_t, 0, (int)(sizeof(size_t) * 8))
#undef AND_F2I

/* ---- Float methods ([types.float], std.math) ------------------------
 * sqrt, floor, ceil, trunc, round and fabs come from <math.h> and are exact
 * (or correctly rounded) on every IEEE 754 platform. min/max are defined
 * here because C leaves fmin(-0.0, 0.0) unspecified: Andlang's min prefers
 * -0.0 and max prefers +0.0, and a NaN operand yields the other operand. */
#define AND_MINMAX(S, T)                                                       \
    static AND_UNUSED T and_min_##S(T a, T b) {                                \
        if (a != a) return b;                                                  \
        if (b != b) return a;                                                  \
        if (a == b) return signbit(a) ? a : b;                                 \
        return a < b ? a : b;                                                  \
    }                                                                          \
    static AND_UNUSED T and_max_##S(T a, T b) {                                \
        if (a != a) return b;                                                  \
        if (b != b) return a;                                                  \
        if (a == b) return signbit(a) ? b : a;                                 \
        return a > b ? a : b;                                                  \
    }
AND_MINMAX(f32, float)
AND_MINMAX(f64, double)

/* ---- Stack overflow ([err.panic]) -------------------------------------
 * Overflowing the stack is a panic: "panic: stack overflow", exit 101. The
 * guard-page fault is caught on an alternate signal stack. A fault outside
 * the main stack's range is not a stack overflow (that cannot happen in
 * safe code) and gets the default signal behavior. */
#if !defined(_WIN32)
static char *and_stack_top;
static rlim_t and_stack_limit;
static char and_altstack[1 << 16];

static void and_fault_handler(int sig, siginfo_t *info, void *ctx) {
    (void)ctx;
    char *addr = (char *)info->si_addr;
    rlim_t lim = and_stack_limit == RLIM_INFINITY ? (rlim_t)1 << 40 : and_stack_limit;
    bool on_stack = addr <= and_stack_top && (size_t)(and_stack_top - addr) <= (size_t)lim + ((size_t)1 << 20);
    if (!on_stack) {
        signal(sig, SIG_DFL);
        raise(sig);
        return;
    }
    /* Flushing stdio is only safe if the overflow did not happen inside it. */
    if (!and_in_io) fflush(stdout);
    static const char msg[] = "panic: stack overflow\n";
    if (write(2, msg, sizeof msg - 1) < 0) { /* nothing more can be done */ }
    _exit(101);
}

static AND_UNUSED void and_runtime_init(void) {
    char here;
    and_stack_top = &here;
    struct rlimit rl;
    and_stack_limit = getrlimit(RLIMIT_STACK, &rl) == 0 ? rl.rlim_cur : (rlim_t)8 << 20;
    stack_t ss;
    memset(&ss, 0, sizeof ss);
    ss.ss_sp = and_altstack;
    ss.ss_size = sizeof and_altstack;
    if (sigaltstack(&ss, NULL) != 0) return;
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_sigaction = and_fault_handler;
    sa.sa_flags = SA_SIGINFO | SA_ONSTACK;
    sigemptyset(&sa.sa_mask);
    sigaction(SIGSEGV, &sa, NULL);
    sigaction(SIGBUS, &sa, NULL);
}
#else
static AND_UNUSED void and_runtime_init(void) {}
#endif
#undef AND_LOC

#endif /* ANDLANG_RT_H */
