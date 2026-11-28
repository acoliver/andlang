/* C twin of main.and: same algorithm, same operation order. */
#include <stdint.h>
#include <stdio.h>

#define N 10

int main(void) {
    int32_t perm1[N], perm[N], count[N];
    for (int i = 0; i < N; i++) perm1[i] = i;
    int64_t checksum = 0, perm_count = 0;
    int max_flips = 0;
    int r = N;
    for (;;) {
        while (r != 1) {
            count[r - 1] = r;
            r--;
        }
        for (int i = 0; i < N; i++) perm[i] = perm1[i];
        int flips = 0;
        int32_t k = perm[0];
        while (k != 0) {
            for (int i = 0, j = k; i < j; i++, j--) {
                int32_t t = perm[i];
                perm[i] = perm[j];
                perm[j] = t;
            }
            flips++;
            k = perm[0];
        }
        if (flips > max_flips) max_flips = flips;
        if (perm_count % 2 == 0) checksum += flips; else checksum -= flips;
        for (;;) {
            if (r == N) {
                printf("%lld\nPfannkuchen(%d) = %d\n", (long long)checksum, N, max_flips);
                return 0;
            }
            int32_t first = perm1[0];
            for (int i = 0; i < r; i++) perm1[i] = perm1[i + 1];
            perm1[r] = first;
            count[r]--;
            if (count[r] > 0) break;
            r++;
        }
        perm_count++;
    }
}
