// The C twin of tests/maturity/json_parse: the same strict JSON parser into
// a heap-allocated value tree, the same statistics and the same output.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define DATA "tests/maturity/json_parse/data/"
#define ROUNDS 40
#define MAX_DEPTH 256

enum kind { J_NULL, J_BOOL, J_NUM, J_STR, J_ARR, J_OBJ };

typedef struct json json;

typedef struct {
    char *ptr;
    size_t len, cap;
} buf;

struct json {
    enum kind kind;
    int b;
    int64_t n;
    buf s;
    json **items;
    buf *keys;
    size_t count, cap;
};

static void buf_push(buf *b, const char *p, size_t n) {
    if (b->len + n > b->cap) {
        size_t cap = b->cap ? b->cap * 2 : 8;
        while (cap < b->len + n) cap *= 2;
        b->ptr = realloc(b->ptr, cap);
        b->cap = cap;
    }
    memcpy(b->ptr + b->len, p, n);
    b->len += n;
}

static void buf_push_char(buf *b, uint32_t c) {
    char out[4];
    size_t n;
    if (c < 0x80) {
        out[0] = (char)c;
        n = 1;
    } else if (c < 0x800) {
        out[0] = (char)(0xC0 | (c >> 6));
        out[1] = (char)(0x80 | (c & 0x3F));
        n = 2;
    } else if (c < 0x10000) {
        out[0] = (char)(0xE0 | (c >> 12));
        out[1] = (char)(0x80 | ((c >> 6) & 0x3F));
        out[2] = (char)(0x80 | (c & 0x3F));
        n = 3;
    } else {
        out[0] = (char)(0xF0 | (c >> 18));
        out[1] = (char)(0x80 | ((c >> 12) & 0x3F));
        out[2] = (char)(0x80 | ((c >> 6) & 0x3F));
        out[3] = (char)(0x80 | (c & 0x3F));
        n = 4;
    }
    buf_push(b, out, n);
}

static json *node(enum kind kind) {
    json *v = calloc(1, sizeof *v);
    v->kind = kind;
    return v;
}

static void push_item(json *v, json *item, buf *key) {
    if (v->count == v->cap) {
        v->cap = v->cap ? v->cap * 2 : 4;
        v->items = realloc(v->items, v->cap * sizeof *v->items);
        if (key) v->keys = realloc(v->keys, v->cap * sizeof *v->keys);
    }
    v->items[v->count] = item;
    if (key) v->keys[v->count] = *key;
    v->count++;
}

static void free_json(json *v) {
    if (!v) return;
    free(v->s.ptr);
    for (size_t i = 0; i < v->count; i++) {
        free_json(v->items[i]);
        if (v->keys) free(v->keys[i].ptr);
    }
    free(v->items);
    free(v->keys);
    free(v);
}

typedef struct {
    const unsigned char *text;
    size_t len, pos, depth;
    char error[128];
} parser;

static int at_end(parser *p) { return p->pos >= p->len; }
static unsigned char peek(parser *p) { return p->pos < p->len ? p->text[p->pos] : 0; }

static void skip_space(parser *p) {
    while (!at_end(p)) {
        unsigned char b = peek(p);
        if (b != ' ' && b != '\n' && b != '\t' && b != '\r') return;
        p->pos++;
    }
}

static int fail(parser *p, const char *what) {
    snprintf(p->error, sizeof p->error, "%s at byte %zu", what, p->pos);
    return 0;
}

static int expect(parser *p, unsigned char b, const char *what) {
    skip_space(p);
    if (at_end(p) || peek(p) != b) return fail(p, what);
    p->pos++;
    return 1;
}

static int hex4(parser *p, uint32_t *out) {
    uint32_t v = 0;
    for (int i = 0; i < 4; i++) {
        unsigned char b = peek(p);
        uint32_t d;
        if (b >= '0' && b <= '9') d = b - '0';
        else if (b >= 'a' && b <= 'f') d = b - 'a' + 10;
        else if (b >= 'A' && b <= 'F') d = b - 'A' + 10;
        else return fail(p, "bad unicode escape");
        v = v * 16 + d;
        p->pos++;
    }
    *out = v;
    return 1;
}

static int unicode(parser *p, uint32_t *out) {
    uint32_t hi, lo;
    if (!hex4(p, &hi)) return 0;
    if (hi >= 0xDC00 && hi <= 0xDFFF) return fail(p, "unpaired surrogate");
    if (hi < 0xD800 || hi > 0xDBFF) {
        *out = hi;
        return 1;
    }
    if (peek(p) != '\\' || p->pos + 1 >= p->len || p->text[p->pos + 1] != 'u') return fail(p, "unpaired surrogate");
    p->pos += 2;
    if (!hex4(p, &lo)) return 0;
    if (lo < 0xDC00 || lo > 0xDFFF) return fail(p, "unpaired surrogate");
    *out = 0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00);
    return 1;
}

static int escape(parser *p, buf *out) {
    unsigned char e = peek(p);
    p->pos++;
    uint32_t c;
    switch (e) {
    case '"': c = '"'; break;
    case '\\': c = '\\'; break;
    case '/': c = '/'; break;
    case 'b': c = 8; break;
    case 'f': c = 12; break;
    case 'n': c = '\n'; break;
    case 'r': c = '\r'; break;
    case 't': c = '\t'; break;
    case 'u':
        if (!unicode(p, &c)) return 0;
        break;
    default:
        p->pos--;
        return fail(p, "bad escape");
    }
    buf_push_char(out, c);
    return 1;
}

static int string(parser *p, buf *out) {
    p->pos++;
    size_t run = p->pos;
    for (;;) {
        if (at_end(p)) return fail(p, "unterminated string");
        unsigned char b = peek(p);
        if (b == '"' || b == '\\') {
            buf_push(out, (const char *)p->text + run, p->pos - run);
            p->pos++;
            if (b == '"') return 1;
            if (!escape(p, out)) return 0;
            run = p->pos;
        } else if (b < 0x20) {
            return fail(p, "control character in string");
        } else {
            p->pos++;
        }
    }
}

static json *number(parser *p) {
    int neg = 0;
    if (peek(p) == '-') {
        neg = 1;
        p->pos++;
    }
    if (peek(p) < '0' || peek(p) > '9') return fail(p, "expected a digit"), NULL;
    if (peek(p) == '0' && p->pos + 1 < p->len) {
        unsigned char next = p->text[p->pos + 1];
        if (next >= '0' && next <= '9') return fail(p, "leading zero"), NULL;
    }
    int64_t n = 0;
    while (peek(p) >= '0' && peek(p) <= '9') {
        int64_t d = peek(p) - '0';
        if (n > (INT64_MAX - d) / 10) return fail(p, "number out of range"), NULL;
        n = n * 10 + d;
        p->pos++;
    }
    if (peek(p) == '.' || peek(p) == 'e' || peek(p) == 'E') {
        return fail(p, "fractions and exponents are not supported"), NULL;
    }
    json *v = node(J_NUM);
    v->n = neg ? -n : n;
    return v;
}

static json *word(parser *p, const char *w, json *v) {
    size_t n = strlen(w);
    if (p->pos + n <= p->len && memcmp(p->text + p->pos, w, n) == 0) {
        p->pos += n;
        return v;
    }
    free_json(v);
    return fail(p, "unknown literal"), NULL;
}

static int enter(parser *p) {
    if (p->depth == MAX_DEPTH) return fail(p, "nesting too deep");
    p->depth++;
    p->pos++;
    return 1;
}

static json *value(parser *p);

static json *array(parser *p) {
    if (!enter(p)) return NULL;
    json *v = node(J_ARR);
    skip_space(p);
    if (peek(p) == ']') {
        p->pos++;
        p->depth--;
        return v;
    }
    for (;;) {
        json *item = value(p);
        if (!item) return free_json(v), NULL;
        push_item(v, item, NULL);
        skip_space(p);
        if (peek(p) == ',') {
            p->pos++;
            continue;
        }
        if (!expect(p, ']', "expected `,` or `]`")) return free_json(v), NULL;
        p->depth--;
        return v;
    }
}

static json *object(parser *p) {
    if (!enter(p)) return NULL;
    json *v = node(J_OBJ);
    skip_space(p);
    if (peek(p) == '}') {
        p->pos++;
        p->depth--;
        return v;
    }
    for (;;) {
        skip_space(p);
        if (at_end(p) || peek(p) != '"') return fail(p, "expected a key"), free_json(v), NULL;
        buf key = {0};
        if (!string(p, &key) || !expect(p, ':', "expected `:`")) return free(key.ptr), free_json(v), NULL;
        json *item = value(p);
        if (!item) return free(key.ptr), free_json(v), NULL;
        push_item(v, item, &key);
        skip_space(p);
        if (peek(p) == ',') {
            p->pos++;
            continue;
        }
        if (!expect(p, '}', "expected `,` or `}`")) return free_json(v), NULL;
        p->depth--;
        return v;
    }
}

static json *value(parser *p) {
    skip_space(p);
    if (at_end(p)) return fail(p, "unexpected end of input"), NULL;
    unsigned char b = peek(p);
    switch (b) {
    case 'n': return word(p, "null", node(J_NULL));
    case 't': {
        json *v = node(J_BOOL);
        v->b = 1;
        return word(p, "true", v);
    }
    case 'f': return word(p, "false", node(J_BOOL));
    case '"': {
        json *v = node(J_STR);
        if (!string(p, &v->s)) return free_json(v), NULL;
        return v;
    }
    case '[': return array(p);
    case '{': return object(p);
    default:
        if (b == '-' || (b >= '0' && b <= '9')) return number(p);
        return fail(p, "unexpected character"), NULL;
    }
}

static json *parse(const char *text, size_t len, char *error) {
    parser p = {(const unsigned char *)text, len, 0, 0, {0}};
    json *v = value(&p);
    if (v) {
        skip_space(&p);
        if (!at_end(&p)) {
            fail(&p, "trailing characters");
            free_json(v);
            v = NULL;
        }
    }
    if (!v) strcpy(error, p.error);
    return v;
}

typedef struct {
    size_t values, objects, arrays, strings, string_bytes, numbers, bools, nulls, depth;
    int64_t sum;
} stats;

static void walk(const json *v, size_t depth, stats *s) {
    s->values++;
    if (depth > s->depth) s->depth = depth;
    switch (v->kind) {
    case J_NULL: s->nulls++; break;
    case J_BOOL: s->bools++; break;
    case J_NUM:
        s->numbers++;
        s->sum = (int64_t)((uint64_t)s->sum + (uint64_t)v->n);
        break;
    case J_STR:
        s->strings++;
        s->string_bytes += v->s.len;
        break;
    case J_ARR:
        s->arrays++;
        for (size_t i = 0; i < v->count; i++) walk(v->items[i], depth + 1, s);
        break;
    case J_OBJ:
        s->objects++;
        for (size_t i = 0; i < v->count; i++) {
            s->strings++;
            s->string_bytes += v->keys[i].len;
            walk(v->items[i], depth + 1, s);
        }
        break;
    }
}

static char *read_file(const char *name, size_t *len) {
    char path[256];
    snprintf(path, sizeof path, "%s%s", DATA, name);
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "json_parse: %s: cannot open\n", path);
        exit(2);
    }
    buf b = {0};
    char chunk[65536];
    size_t n;
    while ((n = fread(chunk, 1, sizeof chunk, f)) > 0) buf_push(&b, chunk, n);
    fclose(f);
    *len = b.len;
    return b.ptr;
}

static void report(const char *name, const stats *s) {
    printf("%s: %zu values, depth %zu\n", name, s->values, s->depth);
    printf("  %zu objects, %zu arrays, %zu nulls, %zu bools\n", s->objects, s->arrays, s->nulls, s->bools);
    printf("  %zu strings (%zu bytes), %zu numbers (sum %lld)\n", s->strings, s->string_bytes, s->numbers,
           (long long)s->sum);
}

int main(void) {
    static const char *valid[] = {"small.json", "records.json"};
    static const char *invalid[] = {
        "trailing.json", "unterminated.json", "bad_escape.json", "leading_zero.json",
        "fraction.json", "surrogate.json",    "deep.json",       "missing_colon.json",
    };
    char error[128];
    for (size_t i = 0; i < 2; i++) {
        size_t len;
        char *text = read_file(valid[i], &len);
        stats s = {0};
        json *v = parse(text, len, error);
        if (v) {
            walk(v, 1, &s);
            free_json(v);
        } else {
            printf("%s: error: %s\n", valid[i], error);
        }
        report(valid[i], &s);
        free(text);
    }
    for (size_t i = 0; i < 8; i++) {
        size_t len;
        char *text = read_file(invalid[i], &len);
        json *v = parse(text, len, error);
        if (v) {
            printf("%s: unexpectedly valid\n", invalid[i]);
            free_json(v);
        } else {
            printf("%s: error: %s\n", invalid[i], error);
        }
        free(text);
    }
    size_t len;
    char *text = read_file("records.json", &len);
    size_t check = 0;
    for (int r = 0; r < ROUNDS; r++) {
        stats s = {0};
        json *v = parse(text, len, error);
        if (v) {
            walk(v, 1, &s);
            free_json(v);
        }
        check += s.values + s.string_bytes;
    }
    free(text);
    printf("%d rounds: checksum %zu\n", ROUNDS, check);
    return 0;
}
