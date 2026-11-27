/* C twin of main.and (same algorithm and types) for the performance suite. */
#include <inttypes.h>
#include <stdbool.h>
#include <stdio.h>

#define LIMIT 1000000

static bool is_prime(uint64_t n) {
    if (n < 2) return false;
    for (uint64_t d = 2; d * d <= n; d++)
        if (n % d == 0) return false;
    return true;
}

int main(void) {
    uint64_t count = 0, last = 0;
    for (uint64_t n = 0; n < LIMIT; n++) {
        if (is_prime(n)) {
            count++;
            last = n;
        }
    }
    printf("primes below %d: %" PRIu64 "\n", LIMIT, count);
    printf("largest: %" PRIu64 "\n", last);
    return 0;
}
