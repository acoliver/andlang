/* Andlang runtime for C output (stage0). Included verbatim at the top of
 * every generated C file, so the output is a single self-contained
 * translation unit. C11 plus the GCC/Clang overflow builtins, which every
 * supported C compiler provides. */
#ifndef ANDLANG_RT_H
#define ANDLANG_RT_H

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
    if (n != 0 && fwrite(p, 1, n, and_stream(s)) != n) and_io_panic(s == AND_STDERR ? "stderr" : "stdout");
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

/* ---- Strings --------------------------------------------------------- */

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
#undef AND_LOC

#endif /* ANDLANG_RT_H */
