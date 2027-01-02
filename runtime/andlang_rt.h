/* Andlang runtime for C output (stage0). Included verbatim at the top of
 * every generated C file, so the output is a self-contained translation
 * unit (or, split, units that share it; see AND_SECONDARY_UNIT). C11 plus
 * the GCC/Clang overflow builtins, which every supported C compiler
 * provides. */
#ifndef ANDLANG_RT_H
#define ANDLANG_RT_H

/* POSIX (sigaltstack, sigaction) under -std=c11; on macOS also the
 * processor count, which X/Open does not define. */
#if defined(__linux__) && !defined(_GNU_SOURCE)
#define _GNU_SOURCE /* posix_spawn_file_actions_addchdir_np */
#endif
#if !defined(_WIN32) && !defined(_XOPEN_SOURCE)
#define _XOPEN_SOURCE 700
#endif
#if defined(__APPLE__) && !defined(_DARWIN_C_SOURCE)
#define _DARWIN_C_SOURCE
#endif

#include <errno.h>
#include <math.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* A program may be compiled as several C units (`andlang build` splits a
 * large program by module). They share one copy of the runtime's state and
 * of the functions the standard library calls: the primary unit defines
 * them, and every other unit is compiled with AND_SECONDARY_UNIT and only
 * declares the state. */
#ifdef AND_SECONDARY_UNIT
#define AND_SHARED extern
#elif defined(AND_LIBRARY)
/* A library (`andlang build --lib`) is one unit and keeps its copy of the
 * state to itself: another Andlang library in the program has its own. */
#define AND_SHARED static
#else
#define AND_SHARED
#endif

/* State each thread of a library's host needs its own copy of. A program
 * has one thread, so there it is an ordinary variable and costs nothing
 * extra to reach. */
#ifdef AND_LIBRARY
#define AND_PER_THREAD _Thread_local
#else
#define AND_PER_THREAD
#endif

#if defined(__GNUC__) || defined(__clang__)
#define AND_NORETURN __attribute__((noreturn))
#define AND_UNUSED __attribute__((unused))
#define AND_COLD __attribute__((cold, noinline))
#define AND_NOINLINE __attribute__((noinline))
#else
#define AND_NORETURN _Noreturn
#define AND_UNUSED
#define AND_COLD
#define AND_NOINLINE
#endif

/* A borrowed UTF-8 string slice: `str`. */
typedef struct {
    const uint8_t *ptr;
    size_t len;
} and_str;

/* An owned, growable UTF-8 string: `String` ([types.string]). */
typedef struct {
    uint8_t *ptr;
    size_t len;
    size_t cap;
} and_string;

/* Where formatted output goes: stdout (fd 1), stderr (fd 2), or the end of
 * a String (`buf`), so interpolated strings and print share one set of
 * formatting functions. */
typedef struct {
    int fd;
    and_string *buf;
} and_out;

#define AND_STDOUT ((and_out){1, NULL})
#define AND_STDERR ((and_out){2, NULL})

#if !defined(_WIN32)
#include <signal.h>
#include <sys/resource.h>
#include <unistd.h>
/* Set while the runtime is inside stdio, so the stack-overflow handler
 * knows whether flushing stdout is safe. A library installs no handler, so
 * it leaves the flag alone: its host may call it on several threads. */
AND_SHARED volatile sig_atomic_t and_in_io;
#endif
#if !defined(_WIN32) && !defined(AND_LIBRARY)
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

typedef struct { const char *file; int line, col; } and_location;
typedef struct { and_location caller, library; } and_panic_site;
#define AND_LOC and_panic_site site

static AND_COLD AND_UNUSED void and_panic_location(AND_LOC) {
    and_location at = site.caller.line != 0 ? site.caller : site.library;
    if (at.file != NULL) fprintf(stderr, "  at %s:%d:%d\n", at.file, at.line, at.col);
    if (site.caller.line != 0 && site.library.file != NULL) {
        const char *trace = getenv("ANDLANG_BACKTRACE");
        if (trace != NULL && strcmp(trace, "1") == 0)
            fprintf(stderr, "  in %s:%d:%d\n", site.library.file, site.library.line, site.library.col);
    }
}

/* Flush stdout first so output written before the panic is not lost. */
static AND_NORETURN AND_COLD AND_UNUSED void and_panic(const char *msg, AND_LOC) {
    fflush(stdout);
    fprintf(stderr, "panic: %s\n", msg);
    and_panic_location(site);
    fflush(stderr);
    exit(101);
}

/* Contract checks ([contract.check]): 2 checks every clause, 1 only
 * `requires(safety)`, 0 none. Set with -DAND_CONTRACTS when compiling. */
#ifndef AND_CONTRACTS
#define AND_CONTRACTS 2
#endif

/* A failed contract: `what` is precondition, postcondition or invariant;
 * `how` says where `at` is (the call for a precondition, else the clause). */
static AND_NORETURN AND_COLD AND_UNUSED void and_contract_failed(const char *what, const char *how, const char *text,
                                                                 const char *fn, and_location at) {
    fflush(stdout);
    fprintf(stderr, "panic: %s failed: %s\n", what, text);
    if (at.file != NULL && at.line != 0)
        fprintf(stderr, "  in %s, %s %s:%d:%d\n", fn, how, at.file, at.line, at.col);
    else
        fprintf(stderr, "  in %s\n", fn);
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
static AND_UNUSED void and_check_allocs(void);

static AND_UNUSED int and_exit_ok(void) {
    if (fflush(stdout) != 0) and_io_panic("stdout");
    and_check_allocs();
    return 0;
}

/* ---- Output ---------------------------------------------------------- */

static AND_UNUSED void *and_alloc(size_t size);
static AND_UNUSED void and_string_reserve(and_string *s, size_t extra);

/* Stderr output is not interleaved out of order with buffered stdout. */
static AND_UNUSED void and_begin_stderr(void) { fflush(stdout); }

static AND_UNUSED void and_write_bytes(and_out o, const void *p, size_t n) {
    if (n == 0) return;
    if (o.buf != NULL) {
        and_string_reserve(o.buf, n);
        memcpy(o.buf->ptr + o.buf->len, p, n);
        o.buf->len += n;
        return;
    }
    AND_IO_BEGIN();
    size_t w = fwrite(p, 1, n, o.fd == 2 ? stderr : stdout);
    AND_IO_END();
    if (w != n) and_io_panic(o.fd == 2 ? "stderr" : "stdout");
}

static AND_UNUSED void and_write_str(and_out s, and_str v) { and_write_bytes(s, v.ptr, v.len); }

static AND_UNUSED void and_write_newline(and_out s) { and_write_bytes(s, "\n", 1); }

static AND_UNUSED void and_write_bool(and_out s, bool v) {
    if (v) and_write_bytes(s, "true", 4);
    else and_write_bytes(s, "false", 5);
}

static AND_UNUSED void and_write_u64(and_out s, uint64_t v) {
    char buf[20];
    size_t i = sizeof buf;
    do {
        buf[--i] = (char)('0' + v % 10);
        v /= 10;
    } while (v != 0);
    and_write_bytes(s, buf + i, sizeof buf - i);
}

static AND_UNUSED void and_write_i64(and_out s, int64_t v) {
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
static AND_UNUSED void and_write_float_digits(and_out s, double v, int max_digits, bool is_f32) {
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

static AND_UNUSED void and_write_f64(and_out s, double v) { and_write_float_digits(s, v, 17, false); }
static AND_UNUSED void and_write_f32(and_out s, float v) { and_write_float_digits(s, (double)v, 9, true); }

/* Debug of primitives ([std.fmt.spec]). */
static AND_UNUSED void and_write_debug_f64(and_out s, double v) {
    and_write_f64(s, v);
    if (isfinite(v) && v == trunc(v)) and_write_bytes(s, ".0", 2);
}

static AND_UNUSED void and_write_debug_f32(and_out s, float v) {
    and_write_f32(s, v);
    if (isfinite(v) && v == truncf(v)) and_write_bytes(s, ".0", 2);
}

static AND_UNUSED void and_write_debug_str(and_out s, and_str v) {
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

static AND_NORETURN AND_COLD AND_UNUSED void and_panic_end(AND_LOC) {
    fputc('\n', stderr);
    and_panic_location(site);
    fflush(stderr);
    exit(101);
}

/* ---- Strings --------------------------------------------------------- */

/* `s.byte_at(i)` ([types.string]). */
static AND_UNUSED uint8_t and_str_byte_at(and_str s, size_t i, AND_LOC) {
    if (i >= s.len) {
        and_panic_begin();
        and_write_bytes(AND_STDERR, "index out of bounds: the len is ", 32);
        and_write_u64(AND_STDERR, (uint64_t)s.len);
        and_write_bytes(AND_STDERR, " but the index is ", 18);
        and_write_u64(AND_STDERR, (uint64_t)i);
        and_panic_end(site);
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

static AND_NORETURN AND_COLD AND_UNUSED void and_out_of_memory(void) {
    fflush(stdout);
    fputs("panic: out of memory\n", stderr);
    exit(101);
}

/* Debug builds count live allocations: every allocation the program
 * makes is freed by the destruction the compiler inserts, so a nonzero
 * count at a normal exit is a compiler bug ([own.drop]). A library checks
 * nothing at exit, so it does not count. */
#if defined(AND_COUNT_ALLOCS) && !defined(AND_LIBRARY)
AND_SHARED long and_live_allocs;
#define AND_COUNT(n) (and_live_allocs += (n))
#else
#define AND_COUNT(n) ((void)0)
#endif

/* Allocation that panics instead of returning NULL ([mem.alloc]). */
static AND_UNUSED void *and_alloc(size_t size) {
    void *p = malloc(size == 0 ? 1 : size);
    if (p == NULL) and_out_of_memory();
    AND_COUNT(1);
    return p;
}

static AND_UNUSED void *and_realloc(void *old, size_t size) {
    void *p = realloc(old, size == 0 ? 1 : size);
    if (p == NULL) and_out_of_memory();
    if (old == NULL) AND_COUNT(1);
    return p;
}

static AND_UNUSED void and_free(void *p) {
    if (p != NULL) AND_COUNT(-1);
    free(p);
}

/* The C allocator as declared by `extern "C"` blocks ([ffi.extern]):
 * unchanged behaviour (NULL on failure), counted in debug builds. */
static AND_UNUSED void *and_c_malloc(size_t n) {
    void *p = malloc(n);
    if (p != NULL) AND_COUNT(1);
    return p;
}

static AND_UNUSED void *and_c_calloc(size_t n, size_t size) {
    void *p = calloc(n, size);
    if (p != NULL) AND_COUNT(1);
    return p;
}

static AND_UNUSED void *and_c_realloc(void *old, size_t n) {
    void *p = realloc(old, n);
    if (old == NULL && p != NULL) AND_COUNT(1);
    if (old != NULL && p == NULL && n == 0) AND_COUNT(-1);
    return p;
}

static AND_UNUSED void and_c_free(void *p) {
    if (p != NULL) AND_COUNT(-1);
    free(p);
}

/* The assembler name of a C symbol (`_name` on Mach-O). */
#define AND_XSTR(x) #x
#define AND_STR(x) AND_XSTR(x)
#define AND_SYM(name) AND_STR(__USER_LABEL_PREFIX__) name

static AND_UNUSED void and_check_allocs(void) {
#if defined(AND_COUNT_ALLOCS) && !defined(AND_LIBRARY)
    if (and_live_allocs != 0) {
        fprintf(stderr, "error: %ld heap allocations were not freed at exit (checked in debug builds)\n",
                and_live_allocs);
        exit(102);
    }
#endif
}

/* `std.mem.alloc` / `std.mem.realloc`: room for `n` values of `size`
 * bytes ([mem.manual]). */
static AND_UNUSED void *and_mem_realloc(void *old, size_t n, size_t size, AND_LOC) {
    if (size != 0 && n > SIZE_MAX / size) and_panic("capacity overflow", site);
    return and_realloc(old, n * size);
}

/* ---- Bounds checks ([expr.index], [err.panic]) ------------------------ */

static AND_NORETURN AND_COLD AND_UNUSED void and_panic_index(size_t i, size_t len, AND_LOC) {
    and_panic_begin();
    and_write_bytes(AND_STDERR, "index out of bounds: the len is ", 32);
    and_write_u64(AND_STDERR, (uint64_t)len);
    and_write_bytes(AND_STDERR, " but the index is ", 18);
    and_write_u64(AND_STDERR, (uint64_t)i);
    and_panic_end(site);
}

static AND_UNUSED size_t and_index(size_t i, size_t len, AND_LOC) {
    if (i >= len) and_panic_index(i, len, site);
    return i;
}

static AND_NORETURN AND_COLD AND_UNUSED void and_panic_range(const char *a, uint64_t x, const char *b, uint64_t y,
                                                              AND_LOC) {
    and_panic_begin();
    and_write_bytes(AND_STDERR, a, strlen(a));
    and_write_u64(AND_STDERR, x);
    and_write_bytes(AND_STDERR, b, strlen(b));
    and_write_u64(AND_STDERR, y);
    and_panic_end(site);
}

/* Checks a slicing range `lo..hi` against a length, in Rust's order. */
static AND_UNUSED void and_check_range(size_t lo, size_t hi, size_t len, bool has_lo, bool has_hi, AND_LOC) {
    if (has_lo && !has_hi && lo > len)
        and_panic_range("range start index ", lo, " out of range for slice of length ", len, site);
    if (lo > hi) and_panic_range("slice index starts at ", lo, " but ends at ", hi, site);
    if (hi > len) and_panic_range("range end index ", hi, " out of range for slice of length ", len, site);
}

/* ---- Strings ---------------------------------------------------------- */

static AND_UNUSED and_string and_string_new(void) {
    and_string s = {NULL, 0, 0};
    return s;
}

static AND_UNUSED void and_string_reserve(and_string *s, size_t extra) {
    if (s->cap - s->len >= extra) return;
    if (extra > SIZE_MAX / 2 - s->len) and_out_of_memory();
    size_t need = s->len + extra;
    size_t cap = s->cap * 2;
    if (cap < need) cap = need;
    if (cap < 16) cap = 16;
    s->ptr = (uint8_t *)and_realloc(s->ptr, cap);
    s->cap = cap;
}

static AND_UNUSED and_string and_string_with_capacity(size_t n) {
    and_string s = {NULL, 0, 0};
    if (n > 0) and_string_reserve(&s, n);
    return s;
}

static AND_UNUSED void and_string_push_str(and_string *s, and_str v) {
    if (v.len == 0) return;
    and_string_reserve(s, v.len);
    memcpy(s->ptr + s->len, v.ptr, v.len);
    s->len += v.len;
}

static AND_UNUSED and_string and_string_from(and_str v) {
    and_string s = and_string_with_capacity(v.len);
    and_string_push_str(&s, v);
    return s;
}

static AND_UNUSED and_str and_string_as_str(and_string s) {
    and_str v = {s.ptr, s.len};
    return v;
}

static AND_UNUSED and_string and_string_clone(and_string s) { return and_string_from(and_string_as_str(s)); }

static AND_UNUSED void and_string_drop(and_string *s) { and_free(s->ptr); }

/* UTF-8 encoding of a scalar value; returns the number of bytes. */
static AND_UNUSED size_t and_utf8_encode(uint32_t c, uint8_t *b) {
    if (c < 0x80) {
        b[0] = (uint8_t)c;
        return 1;
    }
    if (c < 0x800) {
        b[0] = (uint8_t)(0xC0 | (c >> 6));
        b[1] = (uint8_t)(0x80 | (c & 0x3F));
        return 2;
    }
    if (c < 0x10000) {
        b[0] = (uint8_t)(0xE0 | (c >> 12));
        b[1] = (uint8_t)(0x80 | ((c >> 6) & 0x3F));
        b[2] = (uint8_t)(0x80 | (c & 0x3F));
        return 3;
    }
    b[0] = (uint8_t)(0xF0 | (c >> 18));
    b[1] = (uint8_t)(0x80 | ((c >> 12) & 0x3F));
    b[2] = (uint8_t)(0x80 | ((c >> 6) & 0x3F));
    b[3] = (uint8_t)(0x80 | (c & 0x3F));
    return 4;
}

/* Decodes the scalar value at `*i` of valid UTF-8 and advances `*i`. */
static AND_UNUSED uint32_t and_utf8_next(const uint8_t *p, size_t *i) {
    uint32_t c = p[*i];
    if (c < 0x80) {
        *i += 1;
        return c;
    }
    if (c < 0xE0) {
        c = ((c & 0x1F) << 6) | (p[*i + 1] & 0x3Fu);
        *i += 2;
        return c;
    }
    if (c < 0xF0) {
        c = ((c & 0x0F) << 12) | ((p[*i + 1] & 0x3Fu) << 6) | (p[*i + 2] & 0x3Fu);
        *i += 3;
        return c;
    }
    c = ((c & 0x07) << 18) | ((p[*i + 1] & 0x3Fu) << 12) | ((p[*i + 2] & 0x3Fu) << 6) | (p[*i + 3] & 0x3Fu);
    *i += 4;
    return c;
}

/* Decodes the scalar value that ends at `*end` and moves `*end` back. */
static AND_UNUSED uint32_t and_utf8_prev(const uint8_t *p, size_t *end) {
    size_t i = *end - 1;
    while ((p[i] & 0xC0) == 0x80) i--;
    *end = i;
    return and_utf8_next(p, &i);
}

typedef enum {
    AND_FS_READ_OK,
    AND_FS_READ_IO_ERROR,
    AND_FS_READ_INVALID_UTF8
} and_fs_read_status;

typedef struct {
    and_fs_read_status status;
    int error_code;
    size_t invalid_at;
    and_string text;
} and_fs_read_result;

/* Sets the valid UTF-8 prefix length (the full length on success), matching
 * String::from_utf8's valid_up_to offset for malformed and truncated input. */
static AND_UNUSED bool and_fs_valid_utf8(const uint8_t *bytes, size_t len, size_t *valid_up_to) {
    size_t i = 0;
    while (i < len) {
        uint8_t lead = bytes[i];
        size_t width;
        if (lead <= 0x7f) width = 1;
        else if (lead >= 0xc2 && lead <= 0xdf) width = 2;
        else if (lead >= 0xe0 && lead <= 0xef) width = 3;
        else if (lead >= 0xf0 && lead <= 0xf4) width = 4;
        else { *valid_up_to = i; return false; }

        if (width > len - i) { *valid_up_to = i; return false; }
        if (width > 1) {
            uint8_t second = bytes[i + 1];
            if ((second & 0xc0) != 0x80 || (lead == 0xe0 && second < 0xa0) ||
                (lead == 0xed && second > 0x9f) || (lead == 0xf0 && second < 0x90) ||
                (lead == 0xf4 && second > 0x8f)) {
                *valid_up_to = i;
                return false;
            }
            for (size_t j = 2; j < width; j++) {
                if ((bytes[i + j] & 0xc0) != 0x80) { *valid_up_to = i; return false; }
            }
        }
        i += width;
    }
    *valid_up_to = len;
    return true;
}

/* Whether a read of `file` stopped only because a signal arrived (EINTR in
 * `error`). If so, the stream is ready to be read again. */
static AND_UNUSED bool and_read_interrupted(FILE *file, int error) {
    if (!ferror(file) || error != EINTR) return false;
    clearerr(file);
    return true;
}

/* Reads the whole file at `path` into `out`. On failure, `out` is left
 * empty and the errno is returned. No partial data on error. */
static AND_UNUSED int32_t and_fs_read_file(and_str path, and_string *out) {
    if (path.len == SIZE_MAX || (path.len != 0 && memchr(path.ptr, 0, path.len) != NULL)) {
        return EINVAL;
    }

    char *c_path = (char *)and_alloc(path.len + 1);
    if (path.len != 0) memcpy(c_path, path.ptr, path.len);
    c_path[path.len] = '\0';
    FILE *file;
    do {
        errno = 0;
        file = fopen(c_path, "rb");
    } while (file == NULL && errno == EINTR);
    int open_error = errno;
    and_free(c_path);
    if (file == NULL) {
        return open_error != 0 ? open_error : EIO;
    }

    uint8_t buffer[8192];
    for (;;) {
        errno = 0;
        size_t count = fread(buffer, 1, sizeof buffer, file);
        int read_error = errno;
        if (count != 0) {
            and_string_push_str(out, (and_str){buffer, count});
        }
        if (count < sizeof buffer) {
            if (and_read_interrupted(file, read_error)) continue;
            if (ferror(file)) {
                int32_t code = read_error != 0 ? read_error : EIO;
                errno = 0;
                fclose(file);
                and_string_drop(out);
                *out = and_string_new();
                return code;
            } else if (!feof(file)) {
                errno = 0;
                fclose(file);
                and_string_drop(out);
                *out = and_string_new();
                return EIO;
            }
            break;
        }
    }
    errno = 0;
    /* An interrupted close has still closed the file. */
    if (fclose(file) != 0 && errno != EINTR) {
        int32_t code = errno != 0 ? errno : EIO;
        and_string_drop(out);
        *out = and_string_new();
        return code;
    }
    return 0;
}

static AND_UNUSED and_fs_read_result and_fs_read_to_string(and_str path) {
    and_fs_read_result result = {AND_FS_READ_OK, 0, 0, and_string_new()};
    int32_t code = and_fs_read_file(path, &result.text);
    if (code != 0) {
        result.status = AND_FS_READ_IO_ERROR;
        result.error_code = code;
        return result;
    }

    if (!and_fs_valid_utf8(result.text.ptr, result.text.len, &result.invalid_at)) {
        result.status = AND_FS_READ_INVALID_UTF8;
        result.error_code = EILSEQ;
        and_string_drop(&result.text);
        result.text = and_string_new();
    }
    return result;
}

#ifndef AND_SECONDARY_UNIT
/* Private ABI for the standard library. out must point to a live owned
 * String. Only replace it after the entire read and validation succeed. */
int32_t and_rt_fs_read_utf8(uint8_t *path, size_t length, and_string *out) {
    and_fs_read_result result = and_fs_read_to_string((and_str){path, length});
    if (result.status != AND_FS_READ_OK) return result.error_code;
    and_string_drop(out);
    *out = result.text;
    return 0;
}

/* Private ABI for the standard library: reads the whole file as bytes.
 * On success *out is a buffer from and_alloc (NULL when the file is empty)
 * that the caller releases with std.mem.free, and *out_length its length.
 * The bytes never become an Andlang String, which must be UTF-8. On
 * failure neither is written. */
int32_t and_rt_fs_read_bytes(uint8_t *path, size_t length, uint8_t **out, size_t *out_length) {
    and_string buf = and_string_new();
    int32_t code = and_fs_read_file((and_str){path, length}, &buf);
    if (code != 0) return code;
    *out = buf.len == 0 ? NULL : buf.ptr;
    *out_length = buf.len;
    if (buf.len == 0) and_string_drop(&buf);
    return 0;
}

/* std.io standard streams. Each returns 0 or an errno value; input that is
 * not UTF-8 is EILSEQ, and leaves `out` as it was. Reading and writing use
 * the C streams, so they interleave in order with `print`. */
static AND_UNUSED int32_t and_stdin_appended(and_string *out, size_t start, size_t *read) {
    size_t invalid_at;
    if (!and_fs_valid_utf8(out->ptr + start, out->len - start, &invalid_at)) {
        out->len = start;
        return EILSEQ;
    }
    *read = out->len - start;
    return 0;
}

/* Appends the next line of stdin, with its '\n' if any; 0 bytes at the end. */
int32_t and_rt_stdin_read_line(and_string *out, size_t *read) {
    size_t start = out->len;
    for (;;) {
        errno = 0;
        int c = getc(stdin);
        if (c == EOF) {
            if (and_read_interrupted(stdin, errno)) continue;
            if (ferror(stdin)) {
                int code = errno != 0 ? errno : EIO;
                clearerr(stdin);
                out->len = start;
                return code;
            }
            break;
        }
        uint8_t byte = (uint8_t)c;
        and_string_reserve(out, 1);
        out->ptr[out->len++] = byte;
        if (byte == '\n') break;
    }
    return and_stdin_appended(out, start, read);
}

/* Appends the rest of stdin. */
int32_t and_rt_stdin_read_to_string(and_string *out, size_t *read) {
    size_t start = out->len;
    uint8_t buffer[8192];
    for (;;) {
        errno = 0;
        size_t count = fread(buffer, 1, sizeof buffer, stdin);
        int read_error = errno;
        if (count != 0) and_string_push_str(out, (and_str){buffer, count});
        if (count < sizeof buffer) {
            if (and_read_interrupted(stdin, read_error)) continue;
            if (ferror(stdin)) {
                int code = read_error != 0 ? read_error : EIO;
                clearerr(stdin);
                out->len = start;
                return code;
            }
            break;
        }
    }
    return and_stdin_appended(out, start, read);
}

/* Writes to stdout (fd 1) or stderr (fd 2). Stderr is unbuffered; writing to
 * it first flushes stdout, as `eprint` does. */
int32_t and_rt_stream_write(int32_t fd, uint8_t *bytes, size_t length) {
    FILE *stream = fd == 2 ? stderr : stdout;
    if (fd == 2) fflush(stdout);
    errno = 0;
    if (length != 0 && fwrite(bytes, 1, length, stream) != length) return errno != 0 ? errno : EIO;
    return 0;
}

int32_t and_rt_stream_flush(int32_t fd) {
    errno = 0;
    if (fflush(fd == 2 ? stderr : stdout) != 0) return errno != 0 ? errno : EIO;
    return 0;
}
#endif

#ifndef AND_SECONDARY_UNIT
/* std.process: runs `program` with `args` (each an owned String), waiting for
 * it. With `capture`, its stdout and stderr are appended to `out`/`err`;
 * otherwise it shares this process's streams. `*status` is the exit code, or
 * minus the signal number. Returns 0, or an errno value if the program could
 * not be run (or EILSEQ if captured output is not UTF-8).
 *
 * The `_ex` variants take the child's working directory and environment
 * (`Command.cwd`, `Command.env`); NULL fields inherit this process's. */
#if !defined(_WIN32)
#include <poll.h>
#include <spawn.h>
#include <sys/wait.h>
extern char **environ;

/* Match the deployment target, not just the SDK used to compile. */
#if defined(__APPLE__)
#if __ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__ >= 260000
#define AND_SPAWN_ADDCHDIR posix_spawn_file_actions_addchdir
#elif __ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__ >= 101500
#define AND_SPAWN_ADDCHDIR posix_spawn_file_actions_addchdir_np
#endif
#elif defined(__GLIBC__)
#if __GLIBC_PREREQ(2, 29)
#define AND_SPAWN_ADDCHDIR posix_spawn_file_actions_addchdir_np
#endif
#elif defined(__linux__)
/* musl 1.1.24 and later */
#define AND_SPAWN_ADDCHDIR posix_spawn_file_actions_addchdir_np
#endif

static AND_UNUSED char *and_c_string(const uint8_t *p, size_t n) {
    if (memchr(p, 0, n) != NULL) return NULL;
    char *s = (char *)and_alloc(n + 1);
    if (n != 0) memcpy(s, p, n);
    s[n] = '\0';
    return s;
}

/* Drains both pipes until each reaches end of file, without deadlocking
 * on a child that fills one while we wait on the other. */
static AND_UNUSED int and_drain_pipes(int fds[2], and_string *outs[2]) {
    struct pollfd p[2] = {{fds[0], POLLIN, 0}, {fds[1], POLLIN, 0}};
    int open = 2;
    uint8_t buffer[8192];
    while (open > 0) {
        if (poll(p, 2, -1) < 0) {
            if (errno == EINTR) continue;
            return errno;
        }
        for (int i = 0; i < 2; i++) {
            if (p[i].fd < 0 || p[i].revents == 0) continue;
            ssize_t n = read(p[i].fd, buffer, sizeof buffer);
            if (n < 0 && errno == EINTR) continue;
            if (n <= 0) {
                close(p[i].fd);
                p[i].fd = -1;
                open--;
                continue;
            }
            and_string_push_str(outs[i], (and_str){buffer, (size_t)n});
        }
    }
    return 0;
}

/* Keep owned overrides first, followed by borrowed entries from environ.
 * Each name occurs only once even for children that read envp directly. */
static bool and_env_has(char **env, size_t count, const char *entry) {
    size_t n = strcspn(entry, "=");
    for (size_t i = 0; i < count; i++) {
        if (strncmp(env[i], entry, n) == 0 && env[i][n] == '=') return true;
    }
    return false;
}

/* The child's environment: `over` ("NAME=value", the last setting of a
 * name winning) followed by the rest of this process's. Sets *env NULL when
 * there are no overrides. The first *owned entries are ours to free. */
static int and_spawn_env(char ***env, size_t *owned, and_string *over, size_t count) {
    *env = NULL;
    *owned = 0;
    if (!count) return 0;
    size_t parent = 0;
    while (environ && environ[parent]) parent++;
    char **made = (char **)and_alloc((parent + count + 1) * sizeof(char *));
    *env = made;
    /* Walk backwards so the last setting wins. Check even shadowed values. */
    while (count) {
        and_string item = over[--count];
        char *entry = and_c_string(item.ptr, item.len);
        if (!entry) return EINVAL;
        if (and_env_has(made, *owned, entry)) and_free(entry);
        else made[(*owned)++] = entry;
    }
    size_t n = *owned;
    for (size_t i = 0; i < parent; i++) {
        if (!and_env_has(made, *owned, environ[i])) made[n++] = environ[i];
    }
    made[n] = NULL;
    return 0;
}

/* A relative program path with a '/' names a file in this process's
 * directory, as on Windows: posix_spawnp would look for it after the
 * child's directory change. Sets *file to argv[0] or an owned path. */
static int and_spawn_program(char **file, char *program, bool moved) {
    *file = program;
    if (!moved || program[0] == '/' || !strchr(program, '/')) return 0;
    char *here = getcwd(NULL, 0);
    if (!here) return errno;
    size_t a = strlen(here), b = strlen(program);
    *file = (char *)and_alloc(a + b + 2);
    memcpy(*file, here, a);
    (*file)[a] = '/';
    memcpy(*file + a + 1, program, b + 1);
    free(here);
    return 0;
}

static int and_spawn_with_options(pid_t *pid, char **argv, posix_spawn_file_actions_t *actions,
                                  uint8_t *cwd, size_t cwd_length, and_string *over, size_t count) {
    if (cwd_length != 0) {
#ifdef AND_SPAWN_ADDCHDIR
        char *path = and_c_string(cwd, cwd_length);
        if (!path) return EINVAL;
        int code = AND_SPAWN_ADDCHDIR(actions, path);
        and_free(path);
        if (code) return code;
#else
        return ENOTSUP;
#endif
    }
    char *file = NULL;
    char **env = NULL;
    size_t owned = 0;
    int code = and_spawn_program(&file, argv[0], cwd_length != 0);
    if (!code) code = and_spawn_env(&env, &owned, over, count);
    if (!code) code = posix_spawnp(pid, file, actions, NULL, argv, env ? env : environ);
    for (size_t i = 0; i < owned; i++) and_free(env[i]);
    if (env) and_free(env);
    if (file && file != argv[0]) and_free(file);
    return code;
}

int32_t and_rt_command_run_ex(uint8_t *program, size_t program_length, and_string *args, size_t arg_count,
                              bool capture, and_string *out, and_string *err, int32_t *status,
                              uint8_t *cwd, size_t cwd_length, and_string *env, size_t env_count);

int32_t and_rt_command_run(uint8_t *program, size_t program_length, and_string *args, size_t arg_count,
                           bool capture, and_string *out, and_string *err, int32_t *status) {
    return and_rt_command_run_ex(program, program_length, args, arg_count, capture, out, err, status, NULL, 0, NULL, 0);
}

int32_t and_rt_command_run_ex(uint8_t *program, size_t program_length, and_string *args, size_t arg_count,
                              bool capture, and_string *out, and_string *err, int32_t *status,
                              uint8_t *cwd, size_t cwd_length, and_string *env, size_t env_count) {
    char **argv = (char **)and_alloc((arg_count + 2) * sizeof(char *));
    int code = 0;
    size_t made = 0;
    argv[made] = and_c_string(program, program_length);
    if (argv[made] == NULL) code = EINVAL;
    for (size_t i = 0; code == 0 && i < arg_count; i++) {
        argv[++made] = and_c_string(args[i].ptr, args[i].len);
        if (argv[made] == NULL) code = EINVAL;
    }
    int pipes[2][2] = {{-1, -1}, {-1, -1}};
    posix_spawn_file_actions_t actions;
    posix_spawn_file_actions_init(&actions);
    if (code == 0 && capture) {
        for (int i = 0; i < 2 && code == 0; i++) {
            if (pipe(pipes[i]) != 0) code = errno;
        }
        if (code == 0) {
            posix_spawn_file_actions_adddup2(&actions, pipes[0][1], 1);
            posix_spawn_file_actions_adddup2(&actions, pipes[1][1], 2);
            for (int i = 0; i < 2; i++) {
                posix_spawn_file_actions_addclose(&actions, pipes[i][0]);
                posix_spawn_file_actions_addclose(&actions, pipes[i][1]);
            }
        }
    }
    pid_t pid = 0;
    if (code == 0) {
        argv[made + 1] = NULL;
        fflush(stdout);
        fflush(stderr);
        code = and_spawn_with_options(&pid, argv, &actions, cwd, cwd_length, env, env_count);
    }
    posix_spawn_file_actions_destroy(&actions);
    for (size_t i = 0; i <= made; i++) {
        if (argv[i] != NULL) and_free(argv[i]);
    }
    and_free(argv);
    size_t out_start = out->len, err_start = err->len;
    if (capture) {
        for (int i = 0; i < 2; i++) {
            if (pipes[i][1] >= 0) close(pipes[i][1]);
        }
        if (code == 0) {
            int fds[2] = {pipes[0][0], pipes[1][0]};
            and_string *outs[2] = {out, err};
            code = and_drain_pipes(fds, outs);
        } else {
            for (int i = 0; i < 2; i++) {
                if (pipes[i][0] >= 0) close(pipes[i][0]);
            }
        }
    }
    if (pid != 0) {
        int wstatus = 0;
        while (waitpid(pid, &wstatus, 0) < 0) {
            if (errno != EINTR) {
                if (code == 0) code = errno;
                break;
            }
        }
        *status = WIFEXITED(wstatus) ? WEXITSTATUS(wstatus) : WIFSIGNALED(wstatus) ? -WTERMSIG(wstatus) : -1;
    }
    size_t invalid_at;
    if (code == 0 && capture
        && (!and_fs_valid_utf8(out->ptr + out_start, out->len - out_start, &invalid_at)
            || !and_fs_valid_utf8(err->ptr + err_start, err->len - err_start, &invalid_at))) {
        code = EILSEQ;
    }
    if (code != 0) {
        out->len = out_start;
        err->len = err_start;
    }
    return code;
}
#endif

/* Private ABI for std.fs and std.process: files, directories and the
 * process id. Each fs function returns 0 or an errno value; a path that
 * contains a NUL byte is EINVAL. */
#if !defined(_WIN32)
#include <dirent.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <time.h>

/* Sets `result` to that of `call`, which is 0 on success, making the call
 * again while a signal interrupts it. */
#define AND_RETRY(result, call) \
    do {                        \
        (result) = (call);      \
    } while ((result) != 0 && errno == EINTR)

/* `open`, again if a signal interrupts it. */
static int and_open(const char *path, int flags, mode_t mode) {
    int fd;
    do {
        fd = open(path, flags, mode);
    } while (fd < 0 && errno == EINTR);
    return fd;
}

/* Writes all of `data`; returns 0 or an errno value. */
static int32_t and_write_all(int fd, const uint8_t *data, size_t length) {
    /* macOS refuses a single write of more than INT_MAX bytes. */
    const size_t most = (size_t)1 << 30;
    while (length != 0) {
        ssize_t n = write(fd, data, length < most ? length : most);
        if (n < 0 && errno == EINTR) continue;
        if (n < 0) return errno;
        data += n;
        length -= (size_t)n;
    }
    return 0;
}

/* Closes a written file. An interrupted close has still closed it. */
static int32_t and_close_written(int fd) {
    return close(fd) != 0 && errno != EINTR ? errno : 0;
}

int32_t and_rt_fs_write(uint8_t *path, size_t length, const uint8_t *data, size_t data_length) {
    char *c_path = and_c_string(path, length);
    if (c_path == NULL) return EINVAL;
    int fd = and_open(c_path, O_WRONLY | O_CREAT | O_TRUNC, 0666);
    int error = errno;
    and_free(c_path);
    if (fd < 0) return error;
    int32_t result = and_write_all(fd, data, data_length);
    int32_t close_error = and_close_written(fd);
    return result != 0 ? result : close_error;
}

/* Copies the bytes and the permission bits of `from` to `to`. */
int32_t and_rt_fs_copy(uint8_t *from, size_t from_length, uint8_t *to, size_t to_length) {
    char *c_from = and_c_string(from, from_length);
    char *c_to = and_c_string(to, to_length);
    int32_t result = 0;
    int in = -1, out = -1, failed = 0;
    struct stat st;
    if (c_from == NULL || c_to == NULL) {
        result = EINVAL;
    } else if ((in = and_open(c_from, O_RDONLY, 0)) < 0) {
        result = errno;
    } else if (fstat(in, &st) != 0) {
        result = errno;
    } else if ((out = and_open(c_to, O_WRONLY | O_CREAT | O_TRUNC, st.st_mode & 07777)) < 0) {
        result = errno;
    } else {
        uint8_t buffer[65536];
        for (;;) {
            ssize_t n = read(in, buffer, sizeof buffer);
            if (n < 0 && errno == EINTR) continue;
            if (n < 0) {
                result = errno;
                break;
            }
            if (n == 0) break;
            result = and_write_all(out, buffer, (size_t)n);
            if (result != 0) break;
        }
        if (result == 0) {
            AND_RETRY(failed, fchmod(out, st.st_mode & 07777));
            if (failed != 0) result = errno;
        }
    }
    if (in >= 0) close(in);
    if (out >= 0) {
        int32_t close_error = and_close_written(out);
        if (result == 0) result = close_error;
    }
    if (c_from != NULL) and_free(c_from);
    if (c_to != NULL) and_free(c_to);
    return result;
}

/* `op`: 0 removes a file, 1 removes an empty directory, 2 creates a
 * directory and every missing one above it, 3 renames `path` to `to`. */
int32_t and_rt_fs_op(int32_t op, uint8_t *path, size_t length, uint8_t *to, size_t to_length) {
    char *c_path = and_c_string(path, length);
    if (c_path == NULL) return EINVAL;
    int32_t result = 0;
    int failed;
    if (op == 0) {
        AND_RETRY(failed, unlink(c_path));
        if (failed != 0) result = errno;
    } else if (op == 1) {
        AND_RETRY(failed, rmdir(c_path));
        if (failed != 0) result = errno;
    } else if (op == 2) {
        for (size_t i = 1; i <= length && result == 0; i++) {
            if (i < length && c_path[i] != '/') continue;
            char saved = c_path[i];
            c_path[i] = '\0';
            struct stat st;
            AND_RETRY(failed, mkdir(c_path, 0777));
            if (failed != 0) {
                if (errno != EEXIST) {
                    result = errno;
                } else {
                    AND_RETRY(failed, stat(c_path, &st));
                    if (failed != 0 || !S_ISDIR(st.st_mode)) result = EEXIST;
                }
            }
            c_path[i] = saved;
        }
    } else {
        char *c_to = and_c_string(to, to_length);
        if (c_to == NULL) {
            result = EINVAL;
        } else {
            AND_RETRY(failed, rename(c_path, c_to));
            if (failed != 0) result = errno;
            and_free(c_to);
        }
    }
    and_free(c_path);
    return result;
}

/* Sets `*exists`: whether something is at `path` (following links). */
int32_t and_rt_fs_exists(uint8_t *path, size_t length, bool *exists) {
    char *c_path = and_c_string(path, length);
    if (c_path == NULL) return EINVAL;
    struct stat st;
    int32_t result = 0;
    int failed;
    AND_RETRY(failed, stat(c_path, &st));
    *exists = failed == 0;
    if (!*exists && errno != ENOENT && errno != ENOTDIR) result = errno;
    and_free(c_path);
    return result;
}

/* Private ABI for the standard library: writes NUL-separated entry names
 * (excluding `.` and `..`) to `out`. Invalid UTF-8 names return EILSEQ;
 * opendir/readdir/closedir failures return the OS error. `out` changes only
 * on success. */
int32_t and_rt_fs_read_dir(uint8_t *path, size_t length, and_string *out) {
    char *c_path = and_c_string(path, length);
    if (c_path == NULL) return EINVAL;

    DIR *dir;
    do {
        errno = 0;
        dir = opendir(c_path);
    } while (dir == NULL && errno == EINTR);
    int open_error = errno;
    and_free(c_path);
    if (dir == NULL) return open_error != 0 ? open_error : EIO;

    and_string buf = and_string_new();
    int32_t result = 0;
    struct dirent *ent;
    for (;;) {
        errno = 0;
        ent = readdir(dir);
        if (ent == NULL) {
            if (errno == EINTR) continue;
            if (errno != 0) result = errno;
            break;
        }
        if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0) continue;
        size_t name_len = strlen(ent->d_name);
        size_t invalid_at;
        if (!and_fs_valid_utf8((const uint8_t *)ent->d_name, name_len, &invalid_at)) {
            result = EILSEQ;
            break;
        }
        and_string_push_str(&buf, (and_str){(const uint8_t *)ent->d_name, name_len});
        and_string_reserve(&buf, 1);
        buf.ptr[buf.len++] = 0;
    }

    errno = 0;
    int close_error = 0;
    if (closedir(dir) != 0) close_error = errno != 0 ? errno : EIO;
    if (result == 0 && close_error != 0) result = close_error;
    if (result != 0) {
        and_string_drop(&buf);
        return result;
    }

    and_string_drop(out);
    *out = buf;
    return 0;
}

uint32_t and_rt_process_id(void) { return (uint32_t)getpid(); }

/* Nanoseconds on a clock that never goes back, from an arbitrary start. */
uint64_t and_rt_monotonic_ns(void) {
    struct timespec now;
    if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) and_panic("cannot read the monotonic clock", (and_panic_site){0});
    return (uint64_t)now.tv_sec * 1000000000u + (uint64_t)now.tv_nsec;
}

/* std.process: starts `program` with `args` without waiting for it, sharing
 * this process's streams, except that its stderr goes to the file at
 * `err_path` (created or truncated) when `err_length` is not 0. Sets
 * `*pid`; returns 0 or an errno value. */
int32_t and_rt_command_spawn_ex(uint8_t *program, size_t program_length, and_string *args, size_t arg_count,
                             uint8_t *err_path, size_t err_length, int64_t *pid,
                             uint8_t *cwd, size_t cwd_length, and_string *env, size_t env_count);

int32_t and_rt_command_spawn(uint8_t *program, size_t program_length, and_string *args, size_t arg_count,
                             uint8_t *err_path, size_t err_length, int64_t *pid) {
    return and_rt_command_spawn_ex(program, program_length, args, arg_count, err_path, err_length, pid, NULL, 0, NULL, 0);
}

int32_t and_rt_command_spawn_ex(uint8_t *program, size_t program_length, and_string *args, size_t arg_count,
                             uint8_t *err_path, size_t err_length, int64_t *pid,
                             uint8_t *cwd, size_t cwd_length, and_string *env, size_t env_count) {
    char **argv = (char **)and_alloc((arg_count + 2) * sizeof(char *));
    int code = 0;
    size_t made = 0;
    argv[made] = and_c_string(program, program_length);
    if (argv[made] == NULL) code = EINVAL;
    for (size_t i = 0; code == 0 && i < arg_count; i++) {
        argv[++made] = and_c_string(args[i].ptr, args[i].len);
        if (argv[made] == NULL) code = EINVAL;
    }
    char *c_err = NULL;
    if (code == 0 && err_length != 0) {
        c_err = and_c_string(err_path, err_length);
        if (c_err == NULL) code = EINVAL;
    }
    posix_spawn_file_actions_t actions;
    posix_spawn_file_actions_init(&actions);
    if (c_err != NULL) posix_spawn_file_actions_addopen(&actions, 2, c_err, O_WRONLY | O_CREAT | O_TRUNC, 0666);
    pid_t child = 0;
    if (code == 0) {
        argv[made + 1] = NULL;
        fflush(stdout);
        fflush(stderr);
        code = and_spawn_with_options(&child, argv, &actions, cwd, cwd_length, env, env_count);
    }
    posix_spawn_file_actions_destroy(&actions);
    for (size_t i = 0; i <= made; i++) {
        if (argv[i] != NULL) and_free(argv[i]);
    }
    and_free(argv);
    if (c_err != NULL) and_free(c_err);
    *pid = (int64_t)child;
    return code;
}

/* std.process: waits for the child `pid`; `*status` as in and_rt_command_run. */
int32_t and_rt_command_wait(int64_t pid, int32_t *status) {
    int wstatus = 0;
    while (waitpid((pid_t)pid, &wstatus, 0) < 0) {
        if (errno != EINTR) return errno;
    }
    *status = WIFEXITED(wstatus) ? WEXITSTATUS(wstatus) : WIFSIGNALED(wstatus) ? -WTERMSIG(wstatus) : -1;
    return 0;
}

/* std.env: the number of processors online (at least 1). */
size_t and_rt_cpu_count(void) {
    long n = sysconf(_SC_NPROCESSORS_ONLN);
    return n > 0 ? (size_t)n : 1;
}
#endif

/* Private ABI for std.env: the target's operating system (0), architecture
 * (1) and family (2), as `@cfg` names them; the C compiler decides. */
void and_rt_target_fact(int32_t which, and_string *out) {
#if defined(__APPLE__)
    const char *os = "macos";
#elif defined(__linux__)
    const char *os = "linux";
#elif defined(_WIN32)
    const char *os = "windows";
#else
    const char *os = "unknown";
#endif
#if defined(__aarch64__)
    const char *arch = "aarch64";
#elif defined(__x86_64__)
    const char *arch = "x86_64";
#else
    const char *arch = "unknown";
#endif
#if defined(_WIN32)
    const char *family = "windows";
#else
    const char *family = "unix";
#endif
    const char *fact = which == 0 ? os : which == 1 ? arch : family;
    and_string_drop(out);
    *out = and_string_new();
    and_string_push_str(out, (and_str){(const uint8_t *)fact, strlen(fact)});
}
#endif

#ifndef AND_SECONDARY_UNIT
size_t and_rt_cstr_len(uint8_t *p) { return strlen((const char *)p); }

/* Replaces *out with `length` bytes at `bytes` and returns true, if they are
 * UTF-8; else leaves it and returns false. For C strings ([ffi.cstr]). */
bool and_rt_utf8_string(uint8_t *bytes, size_t length, and_string *out) {
    size_t invalid_at;
    if (!and_fs_valid_utf8(bytes, length, &invalid_at)) return false;
    and_string_drop(out);
    *out = and_string_new();
    and_string_push_str(out, (and_str){bytes, length});
    return true;
}
#endif

/* Process arguments and environment, for std.env. */
AND_SHARED int and_argc;
AND_SHARED char **and_argv;

#if defined(_WIN32) && !defined(AND_SECONDARY_UNIT)
#define AND_WINDOWS_WIDE_ARGS
static void and_win_args(void);
#endif

static AND_UNUSED void and_rt_args_init(int argc, char **argv) {
#ifdef AND_WINDOWS_WIDE_ARGS
    (void)argc;
    (void)argv;
    and_win_args();
#else
    and_argc = argc;
    and_argv = argv;
#endif
}

#ifndef AND_SECONDARY_UNIT
/* One sequence across the program's C units. A handle can outlive the
 * arena, so never reuse a number. Zero is the exhaustion sentinel.
 * A host may enter a library on several threads. Only uniqueness is
 * needed here, not synchronization of the arenas themselves. */
uint64_t and_rt_arena_generation(void) {
    static uint64_t last;
    uint64_t seen = __atomic_load_n(&last, __ATOMIC_RELAXED);
    while (seen != UINT64_MAX) {
        uint64_t next = seen + 1;
        if (__atomic_compare_exchange_n(&last, &seen, next, false,
                                        __ATOMIC_RELAXED, __ATOMIC_RELAXED))
            return next;
    }
    return 0;
}

int32_t and_rt_arg_count(void) { return (int32_t)and_argc; }

/* Replaces *out with argument i (0 <= i < and_rt_arg_count()). */
void and_rt_arg(int32_t i, and_string *out) {
    const char *arg = and_argv[i];
    and_string_drop(out);
    *out = and_string_new();
    and_string_push_str(out, (and_str){(const uint8_t *)arg, strlen(arg)});
}

/* Replaces *out with the variable's value and returns true if `name` is set.
 * A name containing NUL or '=' is never set. */
#if !defined(_WIN32)
bool and_rt_env_var(uint8_t *name, size_t length, and_string *out) {
    if (memchr(name, 0, length) != NULL || memchr(name, '=', length) != NULL) return false;
    char *c_name = (char *)and_alloc(length + 1);
    memcpy(c_name, name, length);
    c_name[length] = '\0';
    const char *value = getenv(c_name);
    and_free(c_name);
    if (value == NULL) return false;
    and_string_drop(out);
    *out = and_string_new();
    and_string_push_str(out, (and_str){(const uint8_t *)value, strlen(value)});
    return true;
}
#else
#define AND_WINDOWS_WIDE_ENV
#endif

/* Private ABI for std.io: replaces *out with the system's message for an
 * error code. strerror may return a buffer all threads share, except on
 * Windows, where each thread has its own. */
void and_rt_os_error_message(int32_t code, and_string *out) {
#if defined(_WIN32)
    const char *message = strerror(code);
#else
    char buffer[256] = "";
#if defined(__GLIBC__)
    /* _GNU_SOURCE selects the form that returns the message. */
    const char *message = strerror_r(code, buffer, sizeof buffer);
#else
    strerror_r(code, buffer, sizeof buffer);
    const char *message = buffer;
#endif
#endif
    size_t len = strlen(message);
    and_string_drop(out);
    *out = and_string_new();
    and_string_push_str(out, (and_str){(const uint8_t *)message, len});
}
#endif

static AND_UNUSED void and_string_push(and_string *s, uint32_t c) {
    uint8_t b[4];
    size_t n = and_utf8_encode(c, b);
    and_string_reserve(s, n);
    memcpy(s->ptr + s->len, b, n);
    s->len += n;
}

static AND_UNUSED bool and_str_is_char_boundary(and_str s, size_t i) {
    return i == 0 || i == s.len || (i < s.len && (s.ptr[i] & 0xC0) != 0x80);
}

static AND_NORETURN AND_COLD AND_UNUSED void and_panic_boundary(size_t i, AND_LOC) {
    and_panic_begin();
    and_write_bytes(AND_STDERR, "byte index ", 11);
    and_write_u64(AND_STDERR, (uint64_t)i);
    and_write_bytes(AND_STDERR, " is not a char boundary", 23);
    and_panic_end(site);
}

/* `s.truncate(n)`: no effect if `n` is at least the length. */
static AND_UNUSED void and_string_truncate(and_string *s, size_t n, AND_LOC) {
    if (n >= s->len) return;
    if (!and_str_is_char_boundary(and_string_as_str(*s), n)) and_panic_boundary(n, site);
    s->len = n;
}

/* `s.pop()`: the last char, or 0x110000 for `None`. */
static AND_UNUSED uint32_t and_string_pop(and_string *s) {
    if (s->len == 0) return 0x110000;
    size_t end = s->len;
    uint32_t c = and_utf8_prev(s->ptr, &end);
    s->len = end;
    return c;
}

/* `s[lo..hi]` on a `str`: byte offsets, checked against the length and the
 * character boundaries ([types.string]). */
static AND_UNUSED and_str and_str_slice(and_str s, size_t lo, size_t hi, bool has_lo, bool has_hi, AND_LOC) {
    and_check_range(lo, hi, s.len, has_lo, has_hi, site);
    if (!and_str_is_char_boundary(s, lo)) and_panic_boundary(lo, site);
    if (!and_str_is_char_boundary(s, hi)) and_panic_boundary(hi, site);
    and_str r = {s.ptr + lo, hi - lo};
    return r;
}

static AND_UNUSED bool and_str_starts_with(and_str s, and_str p) {
    return p.len <= s.len && (p.len == 0 || memcmp(s.ptr, p.ptr, p.len) == 0);
}

static AND_UNUSED bool and_str_ends_with(and_str s, and_str p) {
    return p.len <= s.len && (p.len == 0 || memcmp(s.ptr + s.len - p.len, p.ptr, p.len) == 0);
}

/* The byte offset of the first `p` at or after `from`, or SIZE_MAX. */
static AND_UNUSED size_t and_str_find_from(and_str s, and_str p, size_t from) {
    if (p.len == 0) return from <= s.len ? from : SIZE_MAX;
    if (p.len > s.len) return SIZE_MAX;
    for (size_t i = from; i + p.len <= s.len; i++) {
        if (s.ptr[i] == p.ptr[0] && memcmp(s.ptr + i, p.ptr, p.len) == 0) return i;
    }
    return SIZE_MAX;
}

static AND_UNUSED size_t and_str_find(and_str s, and_str p) { return and_str_find_from(s, p, 0); }

static AND_UNUSED bool and_str_contains(and_str s, and_str p) { return and_str_find(s, p) != SIZE_MAX; }

/* The White_Space property (Unicode). */
static AND_UNUSED bool and_char_is_whitespace(uint32_t c) {
    if (c <= 0x20) return c == 0x20 || (c >= 0x09 && c <= 0x0D);
    if (c < 0x85) return false;
    return c == 0x85 || c == 0xA0 || c == 0x1680 || (c >= 0x2000 && c <= 0x200A) || c == 0x2028 || c == 0x2029 ||
           c == 0x202F || c == 0x205F || c == 0x3000;
}

static AND_UNUSED and_str and_str_trim_start(and_str s) {
    size_t i = 0;
    while (i < s.len) {
        size_t j = i;
        if (!and_char_is_whitespace(and_utf8_next(s.ptr, &j))) break;
        i = j;
    }
    and_str r = {s.ptr + i, s.len - i};
    return r;
}

static AND_UNUSED and_str and_str_trim_end(and_str s) {
    size_t end = s.len;
    while (end > 0) {
        size_t j = end;
        if (!and_char_is_whitespace(and_utf8_prev(s.ptr, &j))) break;
        end = j;
    }
    and_str r = {s.ptr, end};
    return r;
}

static AND_UNUSED and_str and_str_trim(and_str s) { return and_str_trim_end(and_str_trim_start(s)); }

static AND_UNUSED bool and_str_strip_prefix(and_str s, and_str p, and_str *out) {
    if (!and_str_starts_with(s, p)) return false;
    out->ptr = s.ptr + p.len;
    out->len = s.len - p.len;
    return true;
}

static AND_UNUSED uint8_t and_ascii_lower(uint8_t b) { return b >= 'A' && b <= 'Z' ? (uint8_t)(b + 32) : b; }

static AND_UNUSED bool and_str_eq_ignore_ascii_case(and_str a, and_str b) {
    if (a.len != b.len) return false;
    for (size_t i = 0; i < a.len; i++) {
        if (and_ascii_lower(a.ptr[i]) != and_ascii_lower(b.ptr[i])) return false;
    }
    return true;
}

/* `lines()`: pieces separated by "\n" (a "\r" before it is removed); a final
 * line break does not start another line. Returns false at the end. */
static AND_UNUSED bool and_str_next_line(and_str s, size_t *pos, and_str *out) {
    if (*pos >= s.len) return false;
    size_t i = *pos;
    while (i < s.len && s.ptr[i] != '\n') i++;
    size_t end = i;
    if (end > *pos && s.ptr[end - 1] == '\r' && i < s.len) end--;
    out->ptr = s.ptr + *pos;
    out->len = end - *pos;
    *pos = i < s.len ? i + 1 : s.len;
    return true;
}

/* `split(sep)`: `*pos` is SIZE_MAX after the last piece. */
static AND_UNUSED bool and_str_next_split(and_str s, and_str sep, size_t *pos, and_str *out) {
    if (*pos == SIZE_MAX) return false;
    size_t start = *pos;
    size_t at = sep.len == 0 ? SIZE_MAX : and_str_find_from(s, sep, start);
    if (at == SIZE_MAX) {
        out->ptr = s.ptr + start;
        out->len = s.len - start;
        *pos = SIZE_MAX;
    } else {
        out->ptr = s.ptr + start;
        out->len = at - start;
        *pos = at + sep.len;
    }
    return true;
}

/* ---- char ------------------------------------------------------------- */

static AND_UNUSED void and_write_char(and_out o, uint32_t c) {
    uint8_t b[4];
    and_write_bytes(o, b, and_utf8_encode(c, b));
}

static AND_UNUSED void and_write_escaped(and_out o, uint32_t c, uint32_t quote) {
    static const char hex[] = "0123456789abcdef";
    char esc[8];
    size_t n = 0;
    if (c == quote || c == '\\') {
        esc[0] = '\\';
        esc[1] = (char)c;
        n = 2;
    } else if (c == '\n') {
        esc[0] = '\\';
        esc[1] = 'n';
        n = 2;
    } else if (c == '\r') {
        esc[0] = '\\';
        esc[1] = 'r';
        n = 2;
    } else if (c == '\t') {
        esc[0] = '\\';
        esc[1] = 't';
        n = 2;
    } else if (c < 0x20 || c == 0x7f) {
        esc[0] = '\\';
        esc[1] = 'u';
        esc[2] = '{';
        n = 3;
        if (c >= 0x10) esc[n++] = hex[c >> 4];
        esc[n++] = hex[c & 15];
        esc[n++] = '}';
    } else {
        and_write_char(o, c);
        return;
    }
    and_write_bytes(o, esc, n);
}

static AND_UNUSED void and_write_debug_char(and_out o, uint32_t c) {
    and_write_bytes(o, "'", 1);
    and_write_escaped(o, c, '\'');
    and_write_bytes(o, "'", 1);
}

static AND_UNUSED size_t and_char_len_utf8(uint32_t c) { return c < 0x80 ? 1 : c < 0x800 ? 2 : c < 0x10000 ? 3 : 4; }

/* `char.from_u32(v)`: 0x110000 for `None`. */
static AND_UNUSED uint32_t and_char_from_u32(uint32_t v) {
    return v < 0xD800 || (v >= 0xE000 && v <= 0x10FFFF) ? v : 0x110000;
}

/* `c.to_digit(radix)`: UINT32_MAX for `None`. */
static AND_UNUSED uint32_t and_char_to_digit(uint32_t c, uint32_t radix, AND_LOC) {
    if (radix < 2 || radix > 36) {
        and_panic("to_digit: radix must be between 2 and 36", site);
    }
    uint32_t d;
    if (c >= '0' && c <= '9') d = c - '0';
    else if (c >= 'a' && c <= 'z') d = c - 'a' + 10;
    else if (c >= 'A' && c <= 'Z') d = c - 'A' + 10;
    else return UINT32_MAX;
    return d < radix ? d : UINT32_MAX;
}

static AND_UNUSED uint32_t and_char_to_ascii_lowercase(uint32_t c) { return c >= 'A' && c <= 'Z' ? c + 32 : c; }
static AND_UNUSED uint32_t and_char_to_ascii_uppercase(uint32_t c) { return c >= 'a' && c <= 'z' ? c - 32 : c; }

/* ---- Formatting with a spec ([std.fmt.spec]) ---------------------------- */

typedef struct {
    uint32_t fill;
    char align; /* '<', '>', '^', or 0 for the default */
    bool plus;
    bool alt;
    bool zero;
    int32_t width; /* -1: none */
    int32_t prec;  /* -1: none */
    char kind;     /* ' ', '?', 'x', 'X', 'o', 'b', 'e' */
} and_fmt;

static AND_UNUSED size_t and_utf8_count(const uint8_t *p, size_t n) {
    size_t c = 0;
    for (size_t i = 0; i < n; i++) c += (p[i] & 0xC0) != 0x80;
    return c;
}

static AND_UNUSED void and_write_fill(and_out o, uint32_t fill, size_t n) {
    uint8_t b[4];
    size_t len = and_utf8_encode(fill, b);
    for (size_t i = 0; i < n; i++) and_write_bytes(o, b, len);
}

/* Writes a formatted body padded to the spec's width. A numeric body may
 * start with `prefix` bytes of sign and base prefix, after which `0`
 * padding goes. */
static AND_UNUSED void and_fmt_emit(and_out o, const and_fmt *f, const uint8_t *p, size_t n, size_t prefix,
                                    bool numeric) {
    size_t chars = and_utf8_count(p, n);
    if (f->width < 0 || (size_t)f->width <= chars) {
        and_write_bytes(o, p, n);
        return;
    }
    size_t pad = (size_t)f->width - chars;
    if (numeric && f->zero) {
        and_write_bytes(o, p, prefix);
        and_write_fill(o, '0', pad);
        and_write_bytes(o, p + prefix, n - prefix);
        return;
    }
    char align = f->align != 0 ? f->align : (numeric ? '>' : '<');
    size_t left = align == '<' ? 0 : align == '>' ? pad : pad / 2;
    and_write_fill(o, f->fill, left);
    and_write_bytes(o, p, n);
    and_write_fill(o, f->fill, pad - left);
}

/* Decimal digits of `v` into `buf` (at least 20 bytes); returns the count. */
static AND_UNUSED size_t and_u64_digits(uint64_t v, char *buf) {
    char tmp[20];
    size_t n = 0;
    do {
        tmp[n++] = (char)('0' + v % 10);
        v /= 10;
    } while (v != 0);
    for (size_t i = 0; i < n; i++) buf[i] = tmp[n - 1 - i];
    return n;
}

/* Exponent form of a digit string d[0..n] with decimal exponent `exp` of
 * the first digit: `prec` < 0 for all significant digits, else rounded
 * half to even to `prec` fractional digits. */
static AND_UNUSED void and_write_exp_digits(and_out o, char *d, size_t n, int exp, int32_t prec) {
    if (prec >= 0 && (size_t)prec + 1 < n) {
        size_t keep = (size_t)prec + 1;
        bool up;
        if (d[keep] > '5') up = true;
        else if (d[keep] < '5') up = false;
        else {
            bool rest = false;
            for (size_t i = keep + 1; i < n; i++) rest |= d[i] != '0';
            up = rest || ((d[keep - 1] - '0') & 1);
        }
        n = keep;
        if (up) {
            size_t i = n;
            while (i > 0 && d[i - 1] == '9') d[--i] = '0';
            if (i == 0) {
                d[0] = '1';
                exp++;
            } else {
                d[i - 1]++;
            }
        }
    }
    if (prec < 0) {
        while (n > 1 && d[n - 1] == '0') n--;
    }
    and_write_bytes(o, d, 1);
    size_t frac = n - 1;
    if (prec >= 0 && (size_t)prec > frac) frac = (size_t)prec;
    if (frac > 0) {
        and_write_bytes(o, ".", 1);
        and_write_bytes(o, d + 1, n - 1);
        for (size_t i = n - 1; i < frac; i++) and_write_bytes(o, "0", 1);
    }
    and_write_bytes(o, "e", 1);
    if (exp < 0) {
        and_write_bytes(o, "-", 1);
        and_write_u64(o, (uint64_t)-(int64_t)exp);
    } else {
        and_write_u64(o, (uint64_t)exp);
    }
}

/* An integer: magnitude `mag` and sign; for x/X/o/b, `mag` is the
 * two's-complement bit pattern and `neg` is false. */
static AND_UNUSED void and_fmt_int(and_out o, const and_fmt *f, uint64_t mag, bool neg) {
    and_string b = and_string_new();
    and_out t = {0, &b};
    if (neg) and_write_bytes(t, "-", 1);
    else if (f->plus) and_write_bytes(t, "+", 1);
    char digits[64];
    size_t n = 0;
    unsigned shift = 0;
    const char *base = "";
    switch (f->kind) {
    case 'x': shift = 4; base = "0x"; break;
    case 'X': shift = 4; base = "0x"; break;
    case 'o': shift = 3; base = "0o"; break;
    case 'b': shift = 1; base = "0b"; break;
    default: break;
    }
    if (shift != 0) {
        const char *h = f->kind == 'X' ? "0123456789ABCDEF" : "0123456789abcdef";
        uint64_t mask = ((uint64_t)1 << shift) - 1;
        do {
            digits[n++] = h[mag & mask];
            mag >>= shift;
        } while (mag != 0);
        if (f->alt) and_write_bytes(t, base, 2);
    }
    size_t prefix = b.len;
    if (shift != 0) {
        for (size_t i = 0; i < n; i++) and_write_bytes(t, &digits[n - 1 - i], 1);
    } else if (f->kind == 'e') {
        size_t nd = and_u64_digits(mag, digits);
        and_write_exp_digits(t, digits, nd, (int)nd - 1, f->prec);
    } else {
        n = and_u64_digits(mag, digits);
        and_write_bytes(t, digits, n);
    }
    and_fmt_emit(o, f, b.ptr, b.len, prefix, true);
    and_string_drop(&b);
}

static AND_UNUSED void and_fmt_i64(and_out o, const and_fmt *f, int64_t v) {
    and_fmt_int(o, f, v < 0 ? (uint64_t)0 - (uint64_t)v : (uint64_t)v, v < 0);
}

static AND_UNUSED void and_fmt_u64(and_out o, const and_fmt *f, uint64_t v) { and_fmt_int(o, f, v, false); }

/* A float. Display without a precision is the shortest round-trip form;
 * with a precision, the correctly rounded fixed form (snprintf rounds the
 * exact binary value, as Rust does). */
static AND_UNUSED void and_fmt_float(and_out o, const and_fmt *f, double v, bool is_f32) {
    and_string b = and_string_new();
    and_out t = {0, &b};
    size_t prefix = 0;
    if (isnan(v)) {
        and_write_bytes(t, "NaN", 3);
    } else {
        bool neg = signbit(v) != 0;
        if (neg) and_write_bytes(t, "-", 1);
        else if (f->plus) and_write_bytes(t, "+", 1);
        prefix = b.len;
        double a = fabs(v);
        if (isinf(a)) {
            and_write_bytes(t, "inf", 3);
        } else if (f->kind == 'e') {
            char buf[40];
            if (f->prec >= 0 && f->prec <= 30) {
                snprintf(buf, sizeof buf, "%.*e", (int)f->prec, a);
            } else {
                for (int p = 0; p < (is_f32 ? 9 : 17); p++) {
                    snprintf(buf, sizeof buf, "%.*e", p, a);
                    if (is_f32 ? strtof(buf, NULL) == (float)a : strtod(buf, NULL) == a) break;
                }
            }
            char d[40];
            size_t nd = 0;
            const char *p = buf;
            while (*p != 'e') {
                if (*p != '.') d[nd++] = *p;
                p++;
            }
            int exp = atoi(p + 1);
            and_write_exp_digits(t, d, nd, exp, f->prec >= 0 && f->prec <= 30 ? f->prec : -1);
        } else if (f->prec >= 0) {
            int n = snprintf(NULL, 0, "%.*f", (int)f->prec, a);
            char *buf = (char *)and_alloc((size_t)n + 1);
            snprintf(buf, (size_t)n + 1, "%.*f", (int)f->prec, a);
            and_write_bytes(t, buf, (size_t)n);
            and_free(buf);
        } else {
            and_write_float_digits(t, a, is_f32 ? 9 : 17, is_f32);
            if (f->kind == '?' && a == trunc(a)) and_write_bytes(t, ".0", 2);
        }
    }
    and_fmt_emit(o, f, b.ptr, b.len, prefix, true);
    and_string_drop(&b);
}

static AND_UNUSED void and_fmt_str(and_out o, const and_fmt *f, and_str v) {
    if (f->kind == '?') {
        and_string b = and_string_new();
        and_out t = {0, &b};
        and_write_debug_str(t, v);
        and_fmt_emit(o, f, b.ptr, b.len, 0, false);
        and_string_drop(&b);
        return;
    }
    size_t n = v.len;
    if (f->prec >= 0) {
        size_t chars = 0;
        n = 0;
        while (n < v.len && chars < (size_t)f->prec) {
            and_utf8_next(v.ptr, &n);
            chars++;
        }
    }
    and_fmt_emit(o, f, v.ptr, n, 0, false);
}

static AND_UNUSED void and_fmt_bool(and_out o, const and_fmt *f, bool v) {
    and_str s = {(const uint8_t *)(v ? "true" : "false"), v ? 4u : 5u};
    and_fmt emit = *f;
    emit.kind = ' ';
    and_fmt_str(o, &emit, s);
}

static AND_UNUSED void and_fmt_char(and_out o, const and_fmt *f, uint32_t c) {
    and_string b = and_string_new();
    and_out t = {0, &b};
    if (f->kind == '?') and_write_debug_char(t, c);
    else and_write_char(t, c);
    and_fmt_emit(o, f, b.ptr, b.len, 0, false);
    and_string_drop(&b);
}

/* ---- Checked integer arithmetic ([types.int.overflow], D008) ---------
 * One set of functions per integer type. Panic messages are part of the
 * language's observable behavior ([sem.diff]). */

#define AND_INT_OPS(S, T, SIGNED, MINV, BITS)                                                   \
    static AND_UNUSED T and_add_##S(T a, T b, AND_LOC) {                                        \
        T r;                                                                                    \
        if (__builtin_add_overflow(a, b, &r)) and_panic("attempt to add with overflow", site); \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_sub_##S(T a, T b, AND_LOC) {                                        \
        T r;                                                                                    \
        if (__builtin_sub_overflow(a, b, &r))                                                   \
            and_panic("attempt to subtract with overflow", site);                    \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_mul_##S(T a, T b, AND_LOC) {                                        \
        T r;                                                                                    \
        if (__builtin_mul_overflow(a, b, &r))                                                   \
            and_panic("attempt to multiply with overflow", site);                    \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_div_##S(T a, T b, AND_LOC) {                                        \
        if (b == 0) and_panic("attempt to divide by zero", site);                    \
        if (SIGNED && a == (T)(MINV) && b == (T)-1)                                             \
            and_panic("attempt to divide with overflow", site);                      \
        return (T)(a / b);                                                                      \
    }                                                                                           \
    static AND_UNUSED T and_rem_##S(T a, T b, AND_LOC) {                                        \
        if (b == 0) and_panic("attempt to calculate the remainder with a divisor of zero", site); \
        if (SIGNED && a == (T)(MINV) && b == (T)-1)                                             \
            and_panic("attempt to calculate the remainder with overflow", site);     \
        return (T)(a % b);                                                                      \
    }                                                                                           \
    static AND_UNUSED T and_neg_##S(T a, AND_LOC) {                                             \
        if (SIGNED && a == (T)(MINV)) and_panic("attempt to negate with overflow", site); \
        return (T)(0 - a);                                                                      \
    }                                                                                           \
    static AND_UNUSED T and_shl_##S(T a, uint64_t n, AND_LOC) {                                 \
        if (n >= (uint64_t)(BITS)) and_panic("attempt to shift left with overflow", site); \
        return (T)((uint64_t)a << n);                                                           \
    }                                                                                           \
    static AND_UNUSED T and_shr_##S(T a, uint64_t n, AND_LOC) {                                 \
        if (n >= (uint64_t)(BITS)) and_panic("attempt to shift right with overflow", site); \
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

/* Integer methods ([types.int], core/stdlib.md). `checked_*` return
 * whether the result exists and store it in `*r`. */
#define AND_INT_METHODS(S, T, UT, SIGNED, MINV, MAXV, BITS)                                    \
    static AND_UNUSED T and_abs_##S(T a, AND_LOC) {                                             \
        if (SIGNED && a == (T)(MINV)) and_panic("attempt to negate with overflow", site); \
        return SIGNED && a < (T)0 ? (T)(0 - a) : a;                                             \
    }                                                                                           \
    static AND_UNUSED T and_pow_##S(T a, uint32_t e, AND_LOC) {                                 \
        T r = 1;                                                                                \
        while (e > 0) {                                                                         \
            if (__builtin_mul_overflow(r, a, &r))                                               \
                and_panic("attempt to multiply with overflow", site);               \
            e--;                                                                                \
        }                                                                                       \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED bool and_checked_add_##S(T a, T b, T *r) { return !__builtin_add_overflow(a, b, r); } \
    static AND_UNUSED bool and_checked_sub_##S(T a, T b, T *r) { return !__builtin_sub_overflow(a, b, r); } \
    static AND_UNUSED bool and_checked_mul_##S(T a, T b, T *r) { return !__builtin_mul_overflow(a, b, r); } \
    static AND_UNUSED bool and_checked_div_##S(T a, T b, T *r) {                                \
        if (b == 0 || (SIGNED && a == (T)(MINV) && b == (T)-1)) return false;                   \
        *r = (T)(a / b);                                                                        \
        return true;                                                                            \
    }                                                                                           \
    static AND_UNUSED bool and_checked_rem_##S(T a, T b, T *r) {                                \
        if (b == 0 || (SIGNED && a == (T)(MINV) && b == (T)-1)) return false;                   \
        *r = (T)(a % b);                                                                        \
        return true;                                                                            \
    }                                                                                           \
    static AND_UNUSED bool and_checked_neg_##S(T a, T *r) {                                     \
        if (SIGNED ? a == (T)(MINV) : a != 0) return false;                                     \
        *r = (T)(0 - a);                                                                        \
        return true;                                                                            \
    }                                                                                           \
    static AND_UNUSED bool and_checked_shl_##S(T a, uint32_t n, T *r) {                         \
        if (n >= (uint32_t)(BITS)) return false;                                                \
        *r = (T)((UT)a << n);                                                                   \
        return true;                                                                            \
    }                                                                                           \
    static AND_UNUSED T and_saturating_add_##S(T a, T b) {                                      \
        T r;                                                                                    \
        if (!__builtin_add_overflow(a, b, &r)) return r;                                        \
        return SIGNED && b < (T)0 ? (T)(MINV) : (T)(MAXV);                                      \
    }                                                                                           \
    static AND_UNUSED T and_saturating_sub_##S(T a, T b) {                                      \
        T r;                                                                                    \
        if (!__builtin_sub_overflow(a, b, &r)) return r;                                        \
        return SIGNED && b < (T)0 ? (T)(MAXV) : (T)(MINV);                                      \
    }                                                                                           \
    static AND_UNUSED T and_saturating_mul_##S(T a, T b) {                                      \
        T r;                                                                                    \
        if (!__builtin_mul_overflow(a, b, &r)) return r;                                        \
        return SIGNED && ((a < (T)0) != (b < (T)0)) ? (T)(MINV) : (T)(MAXV);                    \
    }                                                                                           \
    static AND_UNUSED T and_wrapping_add_##S(T a, T b) { return (T)(UT)((UT)a + (UT)b); }        \
    static AND_UNUSED T and_wrapping_sub_##S(T a, T b) { return (T)(UT)((UT)a - (UT)b); }        \
    static AND_UNUSED T and_wrapping_mul_##S(T a, T b) {                                        \
        T r;                                                                                    \
        (void)__builtin_mul_overflow(a, b, &r);                                                 \
        return r;                                                                               \
    }                                                                                           \
    static AND_UNUSED T and_wrapping_neg_##S(T a) { return (T)(UT)((UT)0 - (UT)a); }            \
    static AND_UNUSED T and_wrapping_shl_##S(T a, uint32_t n) {                                 \
        return (T)(UT)((UT)a << (n & ((uint32_t)(BITS)-1)));                                    \
    }                                                                                           \
    static AND_UNUSED T and_wrapping_shr_##S(T a, uint32_t n) { return (T)(a >> (n & ((uint32_t)(BITS)-1))); } \
    static AND_UNUSED uint32_t and_count_ones_##S(T a) {                                        \
        return (uint32_t)__builtin_popcountll((unsigned long long)(UT)a);                       \
    }                                                                                           \
    static AND_UNUSED uint32_t and_leading_zeros_##S(T a) {                                     \
        if ((UT)a == 0) return (uint32_t)(BITS);                                                \
        return (uint32_t)__builtin_clzll((unsigned long long)(UT)a) - (uint32_t)(64 - (BITS));  \
    }                                                                                           \
    static AND_UNUSED uint32_t and_trailing_zeros_##S(T a) {                                    \
        if ((UT)a == 0) return (uint32_t)(BITS);                                                \
        return (uint32_t)__builtin_ctzll((unsigned long long)(UT)a);                            \
    }

AND_INT_METHODS(i8, int8_t, uint8_t, 1, INT8_MIN, INT8_MAX, 8)
AND_INT_METHODS(i16, int16_t, uint16_t, 1, INT16_MIN, INT16_MAX, 16)
AND_INT_METHODS(i32, int32_t, uint32_t, 1, INT32_MIN, INT32_MAX, 32)
AND_INT_METHODS(i64, int64_t, uint64_t, 1, INT64_MIN, INT64_MAX, 64)
AND_INT_METHODS(isize, ptrdiff_t, size_t, 1, PTRDIFF_MIN, PTRDIFF_MAX, (int)(sizeof(ptrdiff_t) * 8))
AND_INT_METHODS(u8, uint8_t, uint8_t, 0, 0, UINT8_MAX, 8)
AND_INT_METHODS(u16, uint16_t, uint16_t, 0, 0, UINT16_MAX, 16)
AND_INT_METHODS(u32, uint32_t, uint32_t, 0, 0, UINT32_MAX, 32)
AND_INT_METHODS(u64, uint64_t, uint64_t, 0, 0, UINT64_MAX, 64)
AND_INT_METHODS(usize, size_t, size_t, 0, 0, SIZE_MAX, (int)(sizeof(size_t) * 8))

#undef AND_INT_METHODS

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

/* Keep constant and dynamic f32 powers on the same host libm path.
 * Folding via double pow and narrowing can change the last bit. */
static AND_UNUSED float and_pow_f32(float x, float y) {
    float (*volatile power)(float, float) = powf;
    return power(x, y);
}

/* `x.powi(n)`: square-and-multiply in the float's own precision, then the
 * reciprocal for a negative exponent. This is compiler-rt's __powidf2, so
 * results match C compilers' __builtin_powi and Rust's powi. */
#define AND_POWI(S, T)                                                         \
    static AND_UNUSED T and_powi##S(T a, int32_t b) {                          \
        const bool recip = b < 0;                                              \
        T r = 1;                                                               \
        for (;;) {                                                             \
            if (b & 1) r *= a;                                                 \
            b /= 2;                                                            \
            if (b == 0) break;                                                 \
            a *= a;                                                            \
        }                                                                      \
        return recip ? 1 / r : r;                                              \
    }
AND_POWI(f, float)
AND_POWI(, double)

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

/* Windows x64 host ABI. Also usable after the older generated C seed.
 * Only the primary translation unit defines the external symbols. */
#if defined(_WIN32) && !defined(AND_SECONDARY_UNIT) && !defined(AND_WINDOWS_RT)
#define AND_WINDOWS_RT
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <shellapi.h>
#include <direct.h>
#include <io.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <locale.h>

static void __attribute__((constructor)) and_win_streams(void) {
    setlocale(LC_CTYPE, ".UTF8");
    _setmode(0, _O_BINARY);
    _setmode(1, _O_BINARY);
    _setmode(2, _O_BINARY);
}

#ifdef AND_WINDOWS_WIDE_ARGS
/* The CRT created narrow argv before we could set the locale. Read the
 * original command line instead. This storage lives until process exit
 * and is independent of the guest allocation counter, like CRT argv. */
static void and_win_free_args(void) { free(and_argv); }

static void and_win_args(void) {
    wchar_t **args = CommandLineToArgvW(GetCommandLineW(), &and_argc);
    if (!args) abort();
    size_t bytes = 0;
    for (int i = 0; i < and_argc; ++i)
        bytes += WideCharToMultiByte(CP_UTF8, 0, args[i], -1, NULL, 0, NULL, NULL);
    and_argv = malloc((and_argc + 1) * sizeof *and_argv + bytes);
    if (!and_argv || atexit(and_win_free_args)) abort();
    char *next = (char *)(and_argv + and_argc + 1);
    for (int i = 0; i < and_argc; ++i) {
        and_argv[i] = next;
        int n = WideCharToMultiByte(CP_UTF8, 0, args[i], -1, next, (int)bytes, NULL, NULL);
        if (!n) abort();
        next += n;
        bytes -= n;
    }
    and_argv[and_argc] = NULL;
    LocalFree(args);
}
#endif

static int and_win_error(DWORD e) {
    switch (e) {
        case ERROR_FILE_NOT_FOUND: case ERROR_PATH_NOT_FOUND: return ENOENT;
        case ERROR_ALREADY_EXISTS: case ERROR_FILE_EXISTS: return EEXIST;
        case ERROR_ACCESS_DENIED: case ERROR_SHARING_VIOLATION: return EACCES;
        case ERROR_DISK_FULL: return ENOSPC;
        case ERROR_DIRECTORY: return ENOTDIR;
        case ERROR_DIR_NOT_EMPTY: return ENOTEMPTY;
        case ERROR_NOT_SAME_DEVICE: return EXDEV;
        case ERROR_INVALID_NAME: return EINVAL;
        default: return EIO;
    }
}

static wchar_t *and_win_wide(const uint8_t *p, size_t n) {
    if (!n || n > INT_MAX || memchr(p, 0, n)) return NULL;
    int count = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)p, (int)n, NULL, 0);
    if (!count) return NULL;
    wchar_t *v = and_alloc(((size_t)count + 1) * sizeof *v);
    MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)p, (int)n, v, count);
    v[count] = 0;
    return v;
}

#ifdef AND_WINDOWS_WIDE_ENV
/* CRT getenv reads a narrow copy made before we select the UTF-8 locale.
 * Read the child's Unicode environment directly, including empty values. */
bool and_rt_env_var(uint8_t *name, size_t length, and_string *out) {
    if (!length || memchr(name, '=', length)) return false;
    wchar_t *key = and_win_wide(name, length);
    if (!key) return false;
    DWORD n = GetEnvironmentVariableW(key, NULL, 0);
    if (!n) { and_free(key); return false; }
    wchar_t *value = and_alloc(n * sizeof *value);
    SetLastError(ERROR_SUCCESS);
    DWORD len = GetEnvironmentVariableW(key, value, n);
    bool found = len < n && (len || GetLastError() == ERROR_SUCCESS);
    and_free(key);
    if (found) {
        int bytes = WideCharToMultiByte(CP_UTF8, 0, value, -1, NULL, 0, NULL, NULL);
        out->len = 0;
        and_string_reserve(out, bytes);
        WideCharToMultiByte(CP_UTF8, 0, value, -1, (char *)out->ptr, bytes, NULL, NULL);
        out->len = (size_t)bytes - 1;
    }
    and_free(value);
    return found;
}
#endif

static int and_win_pair(int op, uint8_t *p, size_t n, uint8_t *q, size_t m) {
    wchar_t *a = and_win_wide(p, n), *b = and_win_wide(q, m);
    int err = EINVAL;
    if (a && b) {
        BOOL ok = op == 3 ? MoveFileExW(a, b, MOVEFILE_REPLACE_EXISTING) : CopyFileW(a, b, FALSE);
        err = ok ? 0 : and_win_error(GetLastError());
    }
    if (a) and_free(a);
    if (b) and_free(b);
    return err;
}

int32_t and_rt_fs_copy(uint8_t *p, size_t n, uint8_t *q, size_t m) {
    return and_win_pair(4, p, n, q, m);
}

int32_t and_rt_fs_write(uint8_t *p, size_t n, const uint8_t *data, size_t len) {
    wchar_t *path = and_win_wide(p, n);
    if (!path) return EINVAL;
    FILE *f = _wfopen(path, L"wb");
    int err = f ? 0 : errno;
    and_free(path);
    if (f) {
        if (len && fwrite(data, 1, len, f) != len) err = EIO;
        if (fclose(f)) err = EIO;
    }
    return err;
}

int32_t and_rt_fs_op(int32_t op, uint8_t *p, size_t n, uint8_t *q, size_t m) {
    if (op == 3) return and_win_pair(op, p, n, q, m);
    wchar_t *a = and_win_wide(p, n);
    if (!a) return EINVAL;
    int err = 0;
    if (op == 0 || op == 1) {
        if (!(op == 0 ? DeleteFileW(a) : RemoveDirectoryW(a))) err = and_win_error(GetLastError());
    } else {
        for (size_t i = 1; ; ++i) {
            wchar_t ch = a[i];
            if (ch && ch != '/' && ch != '\\') continue;
            if (ch && i == 2 && a[1] == ':') continue;
            a[i] = 0;
            if (!CreateDirectoryW(a, NULL)) {
                DWORD e = GetLastError(), attr = GetFileAttributesW(a);
                if (attr == INVALID_FILE_ATTRIBUTES || !(attr & FILE_ATTRIBUTE_DIRECTORY))
                    err = and_win_error(e);
            }
            a[i] = ch;
            if (err || !ch) break;
        }
    }
    and_free(a);
    return err;
}

int32_t and_rt_fs_exists(uint8_t *p, size_t n, bool *exists) {
    wchar_t *a = and_win_wide(p, n);
    if (!a) return EINVAL;
    /* Attributes alone describe a symlink even when its target is absent.
     * Open for metadata, following reparse points including directories. */
    HANDLE h = CreateFileW(a, 0, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                           NULL, OPEN_EXISTING, FILE_FLAG_BACKUP_SEMANTICS, NULL);
    *exists = h != INVALID_HANDLE_VALUE;
    int err = *exists ? 0 : and_win_error(GetLastError());
    if (*exists) CloseHandle(h);
    and_free(a);
    return err == ENOENT || err == ENOTDIR ? 0 : err;
}

int32_t and_rt_fs_read_dir(uint8_t *p, size_t n, and_string *out) {
    wchar_t *a = and_win_wide(p, n);
    if (!a) return EINVAL;
    wchar_t *pattern = and_alloc((wcslen(a) + 3) * sizeof *a);
    wcscat(wcscpy(pattern, a), L"/*");
    and_free(a);
    WIN32_FIND_DATAW entry;
    HANDLE h = FindFirstFileW(pattern, &entry);
    DWORD e = GetLastError();
    and_free(pattern);
    and_string names = and_string_new();
    int err = 0;
    if (h == INVALID_HANDLE_VALUE) {
        if (e != ERROR_FILE_NOT_FOUND) err = and_win_error(e);
    } else {
        do {
            if (!wcscmp(entry.cFileName, L".") || !wcscmp(entry.cFileName, L"..")) continue;
            uint8_t name[4 * MAX_PATH];
            int len = WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, entry.cFileName,
                                          -1, (char *)name, sizeof name, NULL, NULL);
            if (!len) { err = EILSEQ; break; }
            and_string_push_str(&names, (and_str){name, (size_t)len});
        } while (FindNextFileW(h, &entry));
        if (!err && GetLastError() != ERROR_NO_MORE_FILES) err = and_win_error(GetLastError());
        FindClose(h);
    }
    if (err) and_string_drop(&names);
    else { and_string_drop(out); *out = names; }
    return err;
}

/* Foreign calls in compiler/packages.and and interp_evidence.and. */
char *realpath(const char *path, char *buf) {
    HANDLE f = CreateFileA(path, 0, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                           NULL, OPEN_EXISTING, FILE_FLAG_BACKUP_SEMANTICS, NULL);
    if (f == INVALID_HANDLE_VALUE) { errno = and_win_error(GetLastError()); return NULL; }
    char tmp[4096];
    DWORD n = GetFinalPathNameByHandleA(f, tmp, sizeof tmp, FILE_NAME_NORMALIZED);
    CloseHandle(f);
    if (!n || n >= sizeof tmp) { errno = EINVAL; return NULL; }
    char *s = !strncmp(tmp, "\\\\?\\", 4) && tmp[5] == ':' ? tmp + 4 : tmp;
    for (char *p = s; *p; ++p) if (*p == '\\') *p = '/';
    return buf ? strcpy(buf, s) : _strdup(s);
}
int link(const char *src, const char *dst) {
    if (CreateHardLinkA(dst, src, NULL)) return 0;
    errno = and_win_error(GetLastError());
    return -1;
}
char *mkdtemp(char *s) {
    if (_mktemp_s(s, strlen(s) + 1) || _mkdir(s)) return NULL;
    return s;
}

size_t and_rt_cpu_count(void) {
    SYSTEM_INFO info;
    GetSystemInfo(&info);
    return info.dwNumberOfProcessors;
}
uint32_t and_rt_process_id(void) { return GetCurrentProcessId(); }
uint64_t and_rt_monotonic_ns(void) {
    LARGE_INTEGER now, rate;
    QueryPerformanceCounter(&now);
    QueryPerformanceFrequency(&rate);
    uint64_t t = (uint64_t)now.QuadPart, f = (uint64_t)rate.QuadPart;
    return t / f * 1000000000u + t % f * 1000000000u / f;
}

/* Quote a single argument for the Microsoft C startup parser. A run of
 * backslashes is doubled just before a quote, including the closing one. */
static void and_win_arg(and_string *line, const uint8_t *p, size_t n) {
    const and_str slash = {(const uint8_t *)"\\", 1}, quote = {(const uint8_t *)"\"", 1};
    and_string_push_str(line, quote);
    for (size_t i = 0; i < n; ) {
        size_t start = i;
        while (i < n && p[i] == '\\') ++i;
        size_t count = i - start;
        if (i == n || p[i] == '"') count *= 2;
        while (count--) and_string_push_str(line, slash);
        if (i == n) break;
        if (p[i] == '"') and_string_push_str(line, slash);
        and_string_push_str(line, (and_str){p + i, 1});
        i++;
    }
    and_string_push_str(line, quote);
}

/* Avoid the application-directory and current-directory search performed
 * by CreateProcessW with a null application name. Only PATH selects a
 * bare name. Explicit paths may omit the executable suffix. */
static int and_win_program(uint8_t *p, size_t n, wchar_t **out) {
    wchar_t *name = and_win_wide(p, n);
    if (!name) return EINVAL;
    if (wcspbrk(name, L"\\/:")) {
        wchar_t *base = name;
        for (wchar_t *c = name; *c; ++c)
            if (*c == '/' || *c == '\\' || *c == ':') base = c + 1;
        if (!wcschr(base, '.')) {
            wchar_t *exe = and_alloc((wcslen(name) + 5) * sizeof *exe);
            wcscat(wcscpy(exe, name), L".exe");
            and_free(name);
            name = exe;
        }
        /* Resolve against this process's directory, not the child's. */
        DWORD full = GetFullPathNameW(name, 0, NULL, NULL);
        wchar_t *path = full ? and_alloc(full * sizeof *path) : NULL;
        if (!path || !GetFullPathNameW(name, full, path, NULL)) {
            int err = and_win_error(GetLastError());
            and_free(path);
            and_free(name);
            return err ? err : EINVAL;
        }
        and_free(name);
        *out = path;
        return 0;
    }
    DWORD size = GetEnvironmentVariableW(L"PATH", NULL, 0);
    int err = ENOENT;
    if (size > 1) {
        wchar_t *path = and_alloc(size * sizeof *path);
        DWORD len = GetEnvironmentVariableW(L"PATH", path, size);
        if (len && len < size) {
            wchar_t *exe = and_alloc(32768 * sizeof *exe);
            DWORD found = SearchPathW(path, name, L".exe", 32768, exe, NULL);
            if (found && found < 32768) {
                *out = exe;
                err = 0;
            } else {
                err = found ? ENAMETOOLONG : and_win_error(GetLastError());
                and_free(exe);
            }
        }
        and_free(path);
    }
    and_free(name);
    return err;
}

static int and_win_start(uint8_t *p, size_t n, and_string *args, size_t count,
                         FILE *out, FILE *err, uint8_t *err_path, size_t err_len,
                         int64_t *pid, const wchar_t *cwd, wchar_t *envblock) {
    if (!n || memchr(p, 0, n)) return EINVAL;
    and_string line = and_string_new();
    and_win_arg(&line, p, n);
    for (size_t i = 0; i < count; ++i) {
        and_string_push_str(&line, (and_str){(const uint8_t *)" ", 1});
        and_win_arg(&line, args[i].ptr, args[i].len);
    }
    wchar_t *cmd = and_win_wide(line.ptr, line.len);
    and_string_drop(&line);
    if (!cmd) return EINVAL;
    wchar_t *exe = NULL;
    int rc = and_win_program(p, n, &exe);
    if (rc) { and_free(cmd); return rc; }
    /* Validate all arguments and resolve the program before truncating. */
    if (err_len) {
        wchar_t *name = and_win_wide(err_path, err_len);
        if (!name) { and_free(exe); and_free(cmd); return EINVAL; }
        err = _wfopen(name, L"wb");
        int code = errno;
        and_free(name);
        if (!err) { and_free(exe); and_free(cmd); return code; }
    }
    STARTUPINFOW si = {0};
    si.cb = sizeof si;
    si.dwFlags = STARTF_USESTDHANDLES;
    si.hStdInput = GetStdHandle(STD_INPUT_HANDLE);
    si.hStdOutput = out ? (HANDLE)_get_osfhandle(_fileno(out)) : GetStdHandle(STD_OUTPUT_HANDLE);
    si.hStdError = err ? (HANDLE)_get_osfhandle(_fileno(err)) : GetStdHandle(STD_ERROR_HANDLE);
    if (out) SetHandleInformation(si.hStdOutput, HANDLE_FLAG_INHERIT, HANDLE_FLAG_INHERIT);
    if (err) SetHandleInformation(si.hStdError, HANDLE_FLAG_INHERIT, HANDLE_FLAG_INHERIT);
    PROCESS_INFORMATION pi;
    fflush(NULL);
    BOOL ok = CreateProcessW(exe, cmd, NULL, NULL, TRUE,
                             envblock ? CREATE_UNICODE_ENVIRONMENT : 0,
                             envblock, cwd, &si, &pi);
    rc = ok ? 0 : and_win_error(GetLastError());
    if (err_len) fclose(err);
    and_free(exe);
    and_free(cmd);
    if (ok) { CloseHandle(pi.hThread); *pid = (int64_t)(intptr_t)pi.hProcess; }
    return rc;
}

int32_t and_rt_command_wait(int64_t pid, int32_t *status) {
    HANDLE h = (HANDLE)(intptr_t)pid;
    DWORD code;
    BOOL ok = WaitForSingleObject(h, INFINITE) == WAIT_OBJECT_0 && GetExitCodeProcess(h, &code);
    CloseHandle(h);
    if (!ok) return EIO;
    *status = (int32_t)code;
    return 0;
}

/* Windows also has hidden drive entries such as "=C:=C:\dir". */
static int and_win_env_name_length(const wchar_t *entry) {
    const wchar_t *eq = wcschr(entry + (*entry == L'='), L'=');
    return eq ? (int)(eq - entry) : (int)wcslen(entry);
}

static int and_win_env_compare(const void *left, const void *right) {
    const wchar_t *a = *(wchar_t *const *)left, *b = *(wchar_t *const *)right;
    return CompareStringOrdinal(a, and_win_env_name_length(a),
                                b, and_win_env_name_length(b), TRUE) - CSTR_EQUAL;
}

/* CreateProcessW takes one sorted, double-NUL-terminated UTF-16 block.
 * Borrow inherited entries and keep the converted overrides until copied. */
static int and_win_env(and_string *over, size_t count, wchar_t **out) {
    if (!count) return 0;
    wchar_t *parent = GetEnvironmentStringsW();
    if (!parent) return and_win_error(GetLastError());
    size_t n = 0;
    for (wchar_t *p = parent; *p; p += wcslen(p) + 1) n++;
    wchar_t **entries = and_alloc((n + count) * sizeof *entries);
    wchar_t **owned = and_alloc(count * sizeof *owned);
    n = 0;
    for (wchar_t *p = parent; *p; p += wcslen(p) + 1) entries[n++] = p;
    size_t made = 0;
    for (; made < count; made++) {
        owned[made] = and_win_wide(over[made].ptr, over[made].len);
        if (!owned[made]) break;
        size_t j = 0;
        while (j < n && and_win_env_compare(&entries[j], &owned[made])) j++;
        entries[j] = owned[made];
        if (j == n) n++;
    }
    if (made == count) {
        qsort(entries, n, sizeof *entries, and_win_env_compare);
        size_t units = 1;
        for (size_t i = 0; i < n; i++) units += wcslen(entries[i]) + 1;
        wchar_t *next = *out = and_alloc(units * sizeof *next);
        for (size_t i = 0; i < n; i++) {
            size_t len = wcslen(entries[i]) + 1;
            memcpy(next, entries[i], len * sizeof *next);
            next += len;
        }
        *next = 0;
    }
    for (size_t i = 0; i < made; i++) and_free(owned[i]);
    and_free(owned);
    and_free(entries);
    FreeEnvironmentStringsW(parent);
    return made == count ? 0 : EINVAL;
}

static int and_win_launch(uint8_t *p, size_t n, and_string *args, size_t count,
                          FILE *out, FILE *err, uint8_t *err_path, size_t err_len, int64_t *pid,
                          uint8_t *cwd, size_t cwd_len, and_string *env, size_t env_count) {
    wchar_t *dir = cwd_len ? and_win_wide(cwd, cwd_len) : NULL;
    if (cwd_len && !dir) return EINVAL;
    wchar_t *block = NULL;
    int rc = and_win_env(env, env_count, &block);
    if (!rc) rc = and_win_start(p, n, args, count, out, err, err_path, err_len, pid, dir, block);
    and_free(block);
    and_free(dir);
    return rc;
}

int32_t and_rt_command_spawn_ex(uint8_t *p, size_t n, and_string *args, size_t count,
                             uint8_t *err_path, size_t err_len, int64_t *pid,
                             uint8_t *cwd, size_t cwd_len, and_string *env, size_t env_count);

int32_t and_rt_command_spawn(uint8_t *p, size_t n, and_string *args, size_t count,
                             uint8_t *err_path, size_t err_len, int64_t *pid) {
    return and_rt_command_spawn_ex(p, n, args, count, err_path, err_len, pid, NULL, 0, NULL, 0);
}

int32_t and_rt_command_spawn_ex(uint8_t *p, size_t n, and_string *args, size_t count,
                             uint8_t *err_path, size_t err_len, int64_t *pid,
                             uint8_t *cwd, size_t cwd_len, and_string *env, size_t env_count) {
    return and_win_launch(p, n, args, count, NULL, NULL, err_path, err_len, pid, cwd, cwd_len, env, env_count);
}

static int and_win_capture(FILE *f, and_string *dest) {
    uint8_t buf[8192];
    size_t start = dest->len, invalid, n;
    if (fseek(f, 0, SEEK_SET)) return EIO;
    while ((n = fread(buf, 1, sizeof buf, f)))
        and_string_push_str(dest, (and_str){buf, n});
    if (ferror(f)) return EIO;
    if (start != dest->len && !and_fs_valid_utf8(dest->ptr + start, dest->len - start, &invalid))
        return EILSEQ;
    return 0;
}

/* The Microsoft CRT tmpfile can require write access to the drive root.
 * Keep capture files in the user's temp directory and delete on close. */
static FILE *and_win_temp(void) {
    wchar_t dir[MAX_PATH], file[MAX_PATH];
    DWORD n = GetTempPathW(MAX_PATH, dir);
    if (!n || n >= MAX_PATH || !GetTempFileNameW(dir, L"and", 0, file)) return NULL;
    FILE *f = _wfopen(file, L"w+bTD");
    if (!f) DeleteFileW(file);
    return f;
}

int32_t and_rt_command_run_ex(uint8_t *p, size_t n, and_string *args, size_t count,
                           bool capture, and_string *out, and_string *err, int32_t *status,
                           uint8_t *cwd, size_t cwd_len, and_string *env, size_t env_count);

int32_t and_rt_command_run(uint8_t *p, size_t n, and_string *args, size_t count,
                           bool capture, and_string *out, and_string *err, int32_t *status) {
    return and_rt_command_run_ex(p, n, args, count, capture, out, err, status, NULL, 0, NULL, 0);
}

int32_t and_rt_command_run_ex(uint8_t *p, size_t n, and_string *args, size_t count,
                           bool capture, and_string *out, and_string *err, int32_t *status,
                           uint8_t *cwd, size_t cwd_len, and_string *env, size_t env_count) {
    FILE *a = NULL, *b = NULL;
    if (capture) {
        a = and_win_temp();
        b = and_win_temp();
        if (!a || !b) {
            if (a) fclose(a);
            if (b) fclose(b);
            return EIO;
        }
    }
    int64_t pid;
    int rc = and_win_launch(p, n, args, count, a, b, NULL, 0, &pid, cwd, cwd_len, env, env_count);
    if (!rc) rc = and_rt_command_wait(pid, status);
    if (capture) {
        if (!rc) rc = and_win_capture(a, out);
        if (!rc) rc = and_win_capture(b, err);
        fclose(a);
        fclose(b);
    }
    return rc;
}
#endif /* AND_WINDOWS_RT */
