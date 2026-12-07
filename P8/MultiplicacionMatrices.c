// Version alterada de la original que nos dio el profe
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define N 1000

void imprimirMatriz(float matriz[N][N], const char* nombre);

int main()
{
    float (*A)[N] = malloc(sizeof(float) * N * N);
    float (*B)[N] = malloc(sizeof(float) * N * N);
    float (*C)[N] = malloc(sizeof(float) * N * N);

    if (A == NULL || B == NULL || C == NULL) {
        printf("Error al reservar memoria para las matrices\n");

        free(A);
        free(B);
        free(C);

        return 1;
    }

    // Leemos las matrices A y B desde matrices.txt
    FILE* file = fopen("matrices.txt", "r");

    if (file == NULL) {
        printf("Error: No se pudo abrir matrices.txt\n");
        return 1;
    }

    // Leemos la matriz A
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
            if (fscanf(file, "%f", &A[i][j]) != 1) {
                printf("Error al leer la matriz A, posicion [%d][%d]\n", i, j);
                fclose(file);
                return 1;
            }
        }
    }

    // Leemos la matriz B
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
            if (fscanf(file, "%f", &B[i][j]) != 1) {
                printf("Error al leer la matriz B, posicion [%d][%d]\n", i, j);
                fclose(file);
                return 1;
            }
        }
    }

    fclose(file);

    // Declaramos las variables de iteracion
    int i, j, k;

    // Inicializamos la matriz C con ceros
    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            C[i][j] = 0.0f;
        }
    }
    if (N <= 10) {
        imprimirMatriz(A, "A");
        imprimirMatriz(B, "B");
        imprimirMatriz(C, "C antes de la multiplicacion");
	}

    // mediremos el tiempo justo antes de empezar la multiplicación de matrices
    clock_t inicio, fin;
    double tiempo;

    inicio = clock();

    // Multiplicacion de matrices
    for (i = 0; i < N; i++) {
        for (k = 0; k < N; k++) {
            for (j = 0; j < N; j++) {
                C[i][k] += A[i][j] * B[j][k];
            }
        }
    }

    fin = clock();

    tiempo = ((double)(fin - inicio) / CLOCKS_PER_SEC) * 1000.0;

    if (N <= 10) {
        imprimirMatriz(C, "C despues de la multiplicacion");
	}

    // Guardamos la matriz de salida en el txt de igual manera
    file = fopen("salida_C.txt", "w");

    if (file == NULL) {
        printf("Error al crear salida_C.txt\n");
        return 1;
    }

    fprintf(file, "Tiempo de ejecución del CPU: %f ms\n", tiempo);

    fprintf(file, "Matriz C:\n");
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
            fprintf(file, "%f ", C[i][j]);
        }
        fprintf(file, "\n");
    }
    fprintf(file, "\n");

    fclose(file);

	// Liberamos la memoria de las matrices
    free(A);
    free(B);
    free(C);

    return 0;
}

void imprimirMatriz(float matriz[N][N], const char* nombre)
{
    int i, j;

    printf("\nMatriz %s\n", nombre);

    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            printf("%f ", matriz[i][j]);
        }
        printf("\n");
    }
}
