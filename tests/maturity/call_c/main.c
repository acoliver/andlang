// The C twin of tests/maturity/call_c: the same calls into libm and libc,
// with the same comparators and output.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct {
    int32_t id;
    int64_t population;
    double latitude;
} city;

static int ascending(const void *a, const void *b) {
    int64_t x = *(const int64_t *)a, y = *(const int64_t *)b;
    return x < y ? -1 : x > y ? 1 : 0;
}

static int by_magnitude(const void *a, const void *b) {
    int64_t x = *(const int64_t *)a, y = *(const int64_t *)b;
    if (labs(x) != labs(y)) return labs(x) < labs(y) ? -1 : 1;
    return ascending(a, b);
}

static int by_population_desc(const void *a, const void *b) {
    const city *x = a, *y = b;
    if (x->population > y->population) return -1;
    if (x->population < y->population) return 1;
    return x->id - y->id;
}

static void show(const char *label, const int64_t *xs, size_t n) {
    printf("%s:", label);
    for (size_t i = 0; i < n; i++) printf(" %lld", (long long)xs[i]);
    printf("\n");
}

static int64_t *numbers(size_t n, int64_t seed) {
    int64_t *out = malloc(n * sizeof *out);
    uint64_t state = (uint64_t)seed;
    for (size_t i = 0; i < n; i++) {
        state = state * 6364136223846793005ULL + 1442695040888963407ULL;
        out[i] = ((int64_t)state >> 33) % 2001 - 1000;
    }
    return out;
}

static void math(void) {
    printf("sqrt(2) = %.6f\n", sqrt(2.0));
    printf("cbrt(-27) = %.4f\n", cbrt(-27.0));
    printf("hypot(5, 12) = %g\n", hypot(5.0, 12.0));
    printf("floor(-2.5) = %g, fmod(7.5, 2) = %g\n", floor(-2.5), fmod(7.5, 2.0));
    printf("atan2(1, 1) * 4 = %.10f\n", atan2(1.0, 1.0) * 4.0);
    div_t d = div(-17, 5);
    printf("div(-17, 5) = %d rem %d\n", d.quot, d.rem);
}

static void sorting(void) {
    int64_t xs[10] = {31, -4, 15, 9, -26, 5, 3, -5, 8, 0};
    qsort(xs, 10, sizeof xs[0], ascending);
    show("ascending", xs, 10);
    qsort(xs, 10, sizeof xs[0], by_magnitude);
    show("by magnitude", xs, 10);
    qsort(xs, 10, sizeof xs[0], ascending);
    int64_t keys[3] = {15, 16, -26};
    for (int k = 0; k < 3; k++) {
        const int64_t *at = bsearch(&keys[k], xs, 10, sizeof xs[0], ascending);
        if (at) printf("bsearch %lld: index %td\n", (long long)keys[k], at - xs);
        else printf("bsearch %lld: absent\n", (long long)keys[k]);
    }
}

static void cities(void) {
    city cs[4] = {
        {1, 2148000, 48.8566},
        {2, 8982000, 51.5074},
        {3, 3645000, 52.52},
        {4, 8982000, 40.7128},
    };
    qsort(cs, 4, sizeof cs[0], by_population_desc);
    for (int i = 0; i < 4; i++) {
        printf("city %d: %lld at %g\n", cs[i].id, (long long)cs[i].population, cs[i].latitude);
    }
    printf("City is %zu bytes\n", sizeof(city));
}

static void bench(void) {
    uint64_t total = 0;
    for (int round = 0; round < 20; round++) {
        size_t n = 20000;
        int64_t *xs = numbers(n, round + 1);
        qsort(xs, n, sizeof xs[0], ascending);
        for (size_t i = 1; i < n; i++) {
            if (xs[i - 1] > xs[i]) {
                printf("round %d: not sorted\n", round);
                break;
            }
        }
        total += (uint64_t)(xs[0] * 3 + xs[n / 2] * 5 + xs[n - 1] * 7);
        free(xs);
    }
    printf("bench checksum %lld\n", (long long)total);
}

int main(void) {
    math();
    sorting();
    cities();
    bench();
    return 0;
}
