/* C twin of main.and (same algorithm and types) for the performance suite. */
#include <inttypes.h>
#include <stdio.h>

static uint64_t fib(uint64_t n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }

int main(void) {
    for (uint64_t n = 0; n < 15; n++) printf("%" PRIu64 " ", fib(n));
    printf("\n");
    printf("fib(35) = %" PRIu64 "\n", fib(35));
    return 0;
}
