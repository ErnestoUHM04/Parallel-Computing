#include<stdio.h>
#define Filas 10
#define Columnas 10

void imprimirMatriz(int matriz[Filas][Columnas], const char *nombre);

int main()
{
	int A[Filas][Columnas];
	int B[Filas][Columnas];
	int C[Filas][Columnas];

	// AGARRAMOS LAS MATRICES A y B desde el archivo matrices.txt
	FILE *file = fopen("matrices.txt", "r");
	if (file) {
		for (int i = 0; i < Filas; i++)
			for (int j = 0; j < Columnas; j++)
				fscanf(file, "%d", &A[i][j]); // Leemos los elementos de la matriz A desde el archivo
		for (int i = 0; i < Filas; i++)
			for (int j = 0; j < Columnas; j++)
				fscanf(file, "%d", &B[i][j]); // Leemos los elementos de la matriz B desde el archivo
		fclose(file);
	}

	// Declaramos las variables de iteración
	int i,j,k;

	// Inicializamos la matriz C con ceros
	for(i=0;i<Filas;i++)
		for(j=0;j<Columnas;j++)
			C[i][j] = 0;

	imprimirMatriz(A, "A");
	imprimirMatriz(B, "B");
	imprimirMatriz(C, "C antes de la multiplicacion");

	for(i=0;i<Filas;i++){
    	for(k=0;k<Columnas;k++){
        	for(j=0;j<Filas;j++)
            	C[i][k]=C[i][k]+A[i][j]*B[j][k];
        }
	}

	imprimirMatriz(C, "C despues de la multiplicacion");
	return 0;
}

void imprimirMatriz(int matriz[Filas][Columnas], const char *nombre) {
    int i, j;
    printf("\nMatriz %s", nombre);
    for(i=0;i<Filas;i++){
        printf("\n");
        for(j=0;j<Columnas;j++)
            printf("%d ", matriz[i][j]);
    }
}
