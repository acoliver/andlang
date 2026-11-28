/* C twin of main.and: same algorithm, same operation order. A leaf is a
 * node with no children; each child is a separate allocation, like a Box. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define MAX_DEPTH 18

typedef struct Tree Tree;
struct Tree {
    unsigned char tag; /* 0 = Leaf, 1 = Node */
    Tree *left, *right;
};

static Tree *box(Tree t) {
    Tree *p = malloc(sizeof(Tree));
    if (p == NULL) abort();
    *p = t;
    return p;
}

static Tree make(int depth) {
    if (depth == 0) return (Tree){0, NULL, NULL};
    Tree l = make(depth - 1);
    Tree *lb = box(l);
    Tree r = make(depth - 1);
    Tree *rb = box(r);
    return (Tree){1, lb, rb};
}

static void drop(Tree *t) {
    if (t->tag == 1) {
        drop(t->left);
        free(t->left);
        drop(t->right);
        free(t->right);
    }
}

static int64_t check(const Tree *t) {
    if (t->tag == 0) return 1;
    return 1 + check(t->left) + check(t->right);
}

int main(void) {
    int stretch = MAX_DEPTH + 1;
    Tree s = make(stretch);
    printf("stretch tree of depth %d\t check: %lld\n", stretch, (long long)check(&s));
    drop(&s);
    Tree long_lived = make(MAX_DEPTH);
    for (int depth = 4; depth <= MAX_DEPTH; depth += 2) {
        int iterations = 1 << (MAX_DEPTH - depth + 4);
        int64_t sum = 0;
        for (int i = 0; i < iterations; i++) {
            Tree t = make(depth);
            sum += check(&t);
            drop(&t);
        }
        printf("%d\t trees of depth %d\t check: %lld\n", iterations, depth, (long long)sum);
    }
    printf("long lived tree of depth %d\t check: %lld\n", MAX_DEPTH, (long long)check(&long_lived));
    drop(&long_lived);
    return 0;
}
