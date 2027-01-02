#include <pthread.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
void threads_print(int64_t n);
size_t threads_fill(size_t n);

static void *rounds(void *wrong) {
    for (int i = 0; i < 200; i++) {
        threads_print(i);
        /* "item 0" to "item 9", and the last one again. */
        if (threads_fill(10) != 66) *(int *)wrong = 1;
    }
    return NULL;
}

int main(void) {
    pthread_t a, b;
    int wrong[2] = {0, 0};
    if (pthread_create(&a, NULL, rounds, &wrong[0]) != 0) return 2;
    if (pthread_create(&b, NULL, rounds, &wrong[1]) != 0) return 2;
    pthread_join(a, NULL);
    pthread_join(b, NULL);
    return wrong[0] || wrong[1] ? 3 : 0;
}
