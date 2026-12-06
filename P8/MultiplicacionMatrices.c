// Version alterada de la original que nos dio el profe
#include <stdio.h>
#include <stdlib.h>

#define Filas 10
#define Columnas 10

void imprimirMatriz(float matriz[Filas][Columnas], const char* nombre);

int main()
{
    float A[Filas][Columnas];
    float B[Filas][Columnas];
    float C[Filas][Columnas];

    // Leemos las matrices A y B desde matrices.txt
    FILE* file = fopen("matrices.txt", "r");

    if (file == NULL) {
        printf("Error: No se pudo abrir matrices.txt\n");
        return 1;
    }

    // Leemos la matriz A
    for (int i = 0; i < Filas; i++) {
        for (int j = 0; j < Columnas; j++) {
            if (fscanf(file, "%f", &A[i][j]) != 1) {
                printf("Error al leer la matriz A, posicion [%d][%d]\n", i, j);
                fclose(file);
                return 1;
            }
        }
    }

    // Leemos la matriz B
    for (int i = 0; i < Filas; i++) {
        for (int j = 0; j < Columnas; j++) {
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
    for (i = 0; i < Filas; i++) {
        for (j = 0; j < Columnas; j++) {
            C[i][j] = 0.0f;
        }
    }

    imprimirMatriz(A, "A");
    imprimirMatriz(B, "B");
    imprimirMatriz(C, "C antes de la multiplicacion");

    // Multiplicacion de matrices
    for (i = 0; i < Filas; i++) {
        for (k = 0; k < Columnas; k++) {
            for (j = 0; j < Filas; j++) {
                C[i][k] += A[i][j] * B[j][k];
            }
        }
    }

    imprimirMatriz(C, "C despues de la multiplicacion");

    return 0;
}

void imprimirMatriz(float matriz[Filas][Columnas], const char* nombre)
{
    int i, j;

    printf("\nMatriz %s\n", nombre);

    for (i = 0; i < Filas; i++) {
        for (j = 0; j < Columnas; j++) {
            printf("%f ", matriz[i][j]);
        }
        printf("\n");
    }
}
