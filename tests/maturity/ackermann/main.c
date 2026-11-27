/* C twin of main.and (same algorithm and types) for the performance suite. */
#include <inttypes.h>
#include <stdio.h>

static uint64_t ack(uint64_t m, uint64_t n) {
    if (m == 0) return n + 1;
    if (n == 0) return ack(m - 1, 1);
    return ack(m - 1, ack(m, n - 1));
}

int main(void) {
    for (uint64_t m = 0; m <= 3; m++) {
        for (uint64_t n = 0; n <= 4; n++) printf("%" PRIu64 " ", ack(m, n));
        printf("\n");
    }
    printf("ack(3, 10) = %" PRIu64 "\n", ack(3, 10));
    return 0;
}
