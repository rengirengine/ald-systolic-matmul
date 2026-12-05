/* Reference model and test vector generator.
   input.txt holds N, W and the number of tests, then A and B of every test;
   expected.txt holds C of every test. Five directed corner cases come first,
   followed by T random tests.

       golden N W T SEED [prefix] */
#include <stdio.h>
#include <stdlib.h>

static FILE *fi, *fe;
static int N;

/* write one A,B pair and its product C */
static void emit(long *A, long *B)
{
    for (int x = 0; x < N*N; x++) fprintf(fi, "%ld\n", A[x]);
    for (int x = 0; x < N*N; x++) fprintf(fi, "%ld\n", B[x]);
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            long s = 0;
            for (int k = 0; k < N; k++) s += A[i*N+k] * B[k*N+j];
            fprintf(fe, "%ld\n", s);
        }
}

int main(int argc, char **argv)
{
    N = argc > 1 ? atoi(argv[1]) : 4;
    int W = argc > 2 ? atoi(argv[2]) : 8;
    int T = argc > 3 ? atoi(argv[3]) : 20;
    srand(argc > 4 ? (unsigned)atoi(argv[4]) : 1u);
    const char *pre = argc > 5 ? argv[5] : "";   /* output file prefix */
    char fni[256], fne[256];
    snprintf(fni, sizeof fni, "%sinput.txt", pre);
    snprintf(fne, sizeof fne, "%sexpected.txt", pre);

    long lo = -(1L << (W-1)), span = 1L << W;
    long hi = (1L << (W-1)) - 1;   /* largest positive, e.g. 127 */
    long mn = -(1L << (W-1));      /* largest magnitude negative, e.g. -128 */
    int D = 5;                     /* directed corner cases */

    long *A = malloc(sizeof(long) * N * N);
    long *B = malloc(sizeof(long) * N * N);

    fi = fopen(fni, "w");
    fe = fopen(fne, "w");
    fprintf(fi, "%d\n%d\n%d\n", N, W, D + T);

    /* 1) all zeros -> C = 0 */
    for (int x = 0; x < N*N; x++) { A[x] = 0; B[x] = 0; }
    emit(A, B);

    /* 2) identity * identity -> C = identity */
    for (int x = 0; x < N*N; x++) { A[x] = 0; B[x] = 0; }
    for (int i = 0; i < N; i++) { A[i*N+i] = 1; B[i*N+i] = 1; }
    emit(A, B);

    /* 3) all max positive -> C(i,j) = N*hi*hi (accumulator high stress) */
    for (int x = 0; x < N*N; x++) { A[x] = hi; B[x] = hi; }
    emit(A, B);

    /* 4) all min negative -> C(i,j) = N*mn*mn (largest positive magnitude) */
    for (int x = 0; x < N*N; x++) { A[x] = mn; B[x] = mn; }
    emit(A, B);

    /* 5) max * min -> C(i,j) = N*hi*mn (most negative, sign stress) */
    for (int x = 0; x < N*N; x++) { A[x] = hi; B[x] = mn; }
    emit(A, B);

    /* random vectors */
    for (int t = 0; t < T; t++) {
        for (int x = 0; x < N*N; x++) A[x] = lo + rand() % span;
        for (int x = 0; x < N*N; x++) B[x] = lo + rand() % span;
        emit(A, B);
    }

    free(A); free(B);
    fclose(fi); fclose(fe);
    printf("golden: N=%d W=%d directed=%d random=%d total=%d\n", N, W, D, T, D + T);
    return 0;
}
