/* Andlang runtime for C output (stage0). Included verbatim at the top of
 * every generated C file, so the output is a single self-contained
 * translation unit. Keep it C11 and free of platform-specific code. */
#ifndef ANDLANG_RT_H
#define ANDLANG_RT_H

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if defined(__GNUC__) || defined(__clang__)
#define AND_NORETURN __attribute__((noreturn))
#define AND_UNUSED __attribute__((unused))
#else
#define AND_NORETURN _Noreturn
#define AND_UNUSED
#endif

/* A borrowed UTF-8 string slice: `str`. */
typedef struct {
    const uint8_t *ptr;
    size_t len;
} and_str;

/* Panic: print the message and location to stderr and exit with status 101
 * ([err.panic], decision D010). Stdout is flushed first so that output
 * written before the panic is not lost. */
static AND_NORETURN AND_UNUSED void and_panic(const char *msg, const char *file, int line, int col) {
    fflush(stdout);
    fprintf(stderr, "panic: %s\n  at %s:%d:%d\n", msg, file, line, col);
    fflush(stderr);
    exit(101);
}

static AND_NORETURN AND_UNUSED void and_io_panic(const char *what) {
    /* No source location: the failure is in the runtime's own I/O. */
    fflush(stdout);
    fprintf(stderr, "panic: failed writing to %s\n", what);
    exit(101);
}

static AND_UNUSED void and_write(FILE *f, const char *name, and_str s) {
    if (s.len != 0 && fwrite(s.ptr, 1, s.len, f) != s.len) and_io_panic(name);
}

static AND_UNUSED void and_print(and_str s) { and_write(stdout, "stdout", s); }

static AND_UNUSED void and_println(and_str s) {
    and_write(stdout, "stdout", s);
    if (fputc('\n', stdout) == EOF) and_io_panic("stdout");
}

static AND_UNUSED void and_eprint(and_str s) {
    fflush(stdout);
    and_write(stderr, "stderr", s);
}

static AND_UNUSED void and_eprintln(and_str s) {
    fflush(stdout);
    and_write(stderr, "stderr", s);
    if (fputc('\n', stderr) == EOF) and_io_panic("stderr");
}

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

/* Overflow-checked integer arithmetic ([types.int.overflow], decision D008).
 * Used from v0.02; defined here so the runtime's interface is fixed early. */
#define AND_CHECKED_OP(name, op, T)                                                   \
    static AND_UNUSED T and_##name(T a, T b, const char *file, int line, int col) {   \
        T r;                                                                          \
        if (__builtin_##op##_overflow(a, b, &r))                                      \
            and_panic("attempt to " #op " with overflow", file, line, col);           \
        return r;                                                                     \
    }
AND_CHECKED_OP(add_i64, add, int64_t)
AND_CHECKED_OP(sub_i64, sub, int64_t)
AND_CHECKED_OP(mul_i64, mul, int64_t)
#undef AND_CHECKED_OP

/* Flush stdout at normal exit; a failed flush (for example a full disk) is a
 * panic rather than silently lost output. */
static AND_UNUSED int and_exit_ok(void) {
    if (fflush(stdout) != 0) and_io_panic("stdout");
    return 0;
}

#endif /* ANDLANG_RT_H */
