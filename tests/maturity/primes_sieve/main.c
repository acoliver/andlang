/* C twin of main.and: same algorithm, same operation order. */
#include <stdbool.h>
#include <stdio.h>
#include <stddef.h>

#define N 2000000
#define ROUNDS 20

static size_t sieve(bool *s, size_t len) {
    for (size_t i = 0; i < len; i++) s[i] = true;
    s[0] = false;
    s[1] = false;
    for (size_t i = 2; i * i < len; i++) {
        if (s[i]) {
            for (size_t j = i * i; j < len; j += i) s[j] = false;
        }
    }
    size_t count = 0;
    for (size_t i = 0; i < len; i++) {
        if (s[i]) count++;
    }
    return count;
}

static bool flags[N];

int main(void) {
    size_t total = 0;
    for (int r = 0; r < ROUNDS; r++) total += sieve(flags, N);
    printf("primes below %d: %zu\n", N, total / ROUNDS);
    printf("largest:");
    size_t k = N - 1;
    int shown = 0;
    while (shown < 5) {
        if (flags[k]) {
            printf(" %zu", k);
            shown++;
        }
        k--;
    }
    printf("\nfirst:");
    for (size_t i = 0; i < 30; i++) {
        if (flags[i]) printf(" %zu", i);
    }
    printf("\n");
    return 0;
}
