/* Includes the library's own C (LIBRARY_C), to look at state that is private
 * to it: each thread has its own caller location, and printing does not
 * write the flag that only a program's stack-overflow handler reads. */
#include LIBRARY_C
#include <pthread.h>
void threads_print(int64_t n);
size_t threads_fill(size_t n);

static void *caller_of_thread(void *out) {
    *(and_location **)out = &and_caller;
    return threads_fill(10) == 66 ? out : NULL;
}

int main(void) {
    /* Taken before the other thread starts: a thread's copy may be allocated
     * at its first use, and could then reuse the address of one whose thread
     * has ended. */
    and_location *volatile mine = &and_caller;
    and_location *other = NULL;
    void *done = NULL;
    pthread_t t;
    if (pthread_create(&t, NULL, caller_of_thread, &other) != 0) return 2;
    if (pthread_join(t, &done) != 0 || done == NULL) return 2;
    if (other == mine) return 3;
#if !defined(_WIN32)
    and_in_io = 7;
    threads_print(1);
    if (and_in_io != 7) return 4;
#endif
    return 0;
}
