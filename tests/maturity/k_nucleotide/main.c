/* C twin of main.and: same generator and counting. The table is open
 * addressing with linear probing and the same 64-bit FNV-1a hash over the
 * key's eight bytes, at most half full, as in the Andlang library's Map. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define LENGTH 2500000
#define IM 139968u
#define IA 3877u
#define IC 29573u

static uint32_t last = 42;

static double next_random(double max) {
    last = (last * IA + IC) % IM;
    return max * (double)last / (double)IM;
}

typedef struct { uint64_t key; int64_t count; int used; } Slot;
typedef struct { Slot *slots; size_t cap, len; } Table;

static uint64_t hash(uint64_t v) {
    uint64_t h = 14695981039346656037ull;
    for (int i = 0; i < 8; i++) {
        h = (h ^ (v & 255)) * 1099511628211ull;
        v >>= 8;
    }
    return h;
}

static Slot *find(Table *t, uint64_t key) {
    size_t i = (size_t)hash(key) & (t->cap - 1);
    while (t->slots[i].used && t->slots[i].key != key) i = (i + 1) & (t->cap - 1);
    return &t->slots[i];
}

static void grow(Table *t) {
    Slot *old = t->slots;
    size_t old_cap = t->cap;
    t->cap = old_cap ? old_cap * 2 : 8;
    t->slots = calloc(t->cap, sizeof(Slot));
    for (size_t i = 0; i < old_cap; i++)
        if (old[i].used) *find(t, old[i].key) = old[i];
    free(old);
}

static void add(Table *t, uint64_t key) {
    if ((t->len + 1) * 2 > t->cap) grow(t);
    Slot *s = find(t, key);
    if (!s->used) {
        s->used = 1;
        s->key = key;
        s->count = 0;
        t->len++;
    }
    s->count++;
}

static Table count(const uint8_t *seq, size_t n, size_t k) {
    Table t = { NULL, 0, 0 };
    grow(&t);
    uint64_t mask = (1ull << (2 * k)) - 1, key = 0;
    for (size_t i = 0; i < n; i++) {
        key = ((key << 2) | seq[i]) & mask;
        if (i + 1 >= k) add(&t, key);
    }
    return t;
}

typedef struct { char name[4]; int64_t count; } Entry;

static int by_count(const void *a, const void *b) {
    const Entry *x = a, *y = b;
    if (x->count != y->count) return x->count > y->count ? -1 : 1;
    return strcmp(x->name, y->name);
}

static void frequencies(const uint8_t *seq, size_t n, size_t k) {
    Table t = count(seq, n, k);
    Entry *es = malloc(t.len * sizeof(Entry));
    size_t m = 0;
    for (size_t i = 0; i < t.cap; i++) {
        if (!t.slots[i].used) continue;
        for (size_t j = 0; j < k; j++) es[m].name[j] = "ACGT"[(t.slots[i].key >> (2 * (k - 1 - j))) & 3];
        es[m].name[k] = 0;
        es[m].count = t.slots[i].count;
        m++;
    }
    qsort(es, m, sizeof(Entry), by_count);
    double total = (double)(n + 1 - k);
    for (size_t i = 0; i < m; i++) printf("%s %.3f\n", es[i].name, 100.0 * (double)es[i].count / total);
    printf("\n");
    free(es);
    free(t.slots);
}

static uint64_t encode(const char *s) {
    uint64_t key = 0;
    for (; *s; s++) key = (key << 2) | (uint64_t)(*s == 'A' ? 0 : *s == 'C' ? 1 : *s == 'G' ? 2 : 3);
    return key;
}

int main(void) {
    const double probs[4] = { 0.3029549426680, 0.1979883004921, 0.1975473066391, 0.3015094502008 };
    double cumulative[4], acc = 0.0;
    for (int i = 0; i < 4; i++) {
        acc += probs[i];
        cumulative[i] = acc;
    }
    uint8_t *seq = malloc(LENGTH);
    for (size_t i = 0; i < LENGTH; i++) {
        double r = next_random(1.0);
        uint8_t code = 3;
        for (int j = 0; j < 4; j++) {
            if (r < cumulative[j]) {
                code = (uint8_t)j;
                break;
            }
        }
        seq[i] = code;
    }
    frequencies(seq, LENGTH, 1);
    frequencies(seq, LENGTH, 2);
    const char *seqs[5] = { "GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT" };
    for (int i = 0; i < 5; i++) {
        Table t = count(seq, LENGTH, strlen(seqs[i]));
        Slot *s = find(&t, encode(seqs[i]));
        printf("%lld\t%s\n", (long long)(s->used ? s->count : 0), seqs[i]);
        free(t.slots);
    }
    free(seq);
    return 0;
}
