#include <stdio.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
size_t textstat_words(const uint8_t *p, size_t n);
size_t textstat_lines(const uint8_t *p, size_t n);
size_t textstat_longest_line(const uint8_t *p, size_t n);
size_t textstat_label(size_t n, uint8_t *out, size_t cap);
#ifdef WITH_TOTAL
int64_t other_total(const int64_t *p, size_t n);
#endif
int main(void) {
    const char *text = "one two\nthree four five\n\nsix";
    size_t n = strlen(text);
    char buf[32];
    size_t len = textstat_label(textstat_words((const uint8_t *)text, n), (uint8_t *)buf, sizeof buf);
    printf("%.*s, %zu lines, longest %zu\n", (int)len, buf, textstat_lines((const uint8_t *)text, n),
           textstat_longest_line((const uint8_t *)text, n));
#ifdef WITH_TOTAL
    int64_t xs[] = {1, 2, 3, 40};
    printf("total %lld\n", (long long)other_total(xs, 4));
#endif
    return 0;
}
