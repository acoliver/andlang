/* C twin of main.and: same algorithm, same operation order. */
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>

#define SIZE 480
#define MAX_ITER 1000

static bool inside(double cr, double ci) {
    double zr = 0.0, zi = 0.0;
    for (int i = 0; i < MAX_ITER; i++) {
        double tr = zr * zr - zi * zi + cr;
        double ti = 2.0 * zr * zi + ci;
        zr = tr;
        zi = ti;
        if (zr * zr + zi * zi > 4.0) return false;
    }
    return true;
}

int main(void) {
    printf("P1\n%d %d\n", SIZE, SIZE);
    double n = (double)SIZE;
    int black = 0;
    char *row = malloc(SIZE + 1);
    if (row == NULL) abort();
    for (int y = 0; y < SIZE; y++) {
        double ci = 2.0 * (double)y / n - 1.0;
        for (int x = 0; x < SIZE; x++) {
            double cr = 2.0 * (double)x / n - 1.5;
            if (inside(cr, ci)) {
                row[x] = '1';
                black++;
            } else {
                row[x] = '0';
            }
        }
        row[SIZE] = '\n';
        fwrite(row, 1, SIZE + 1, stdout);
    }
    free(row);
    fprintf(stderr, "black pixels: %d\n", black);
    return 0;
}
