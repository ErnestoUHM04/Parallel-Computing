// Practica 8 - CUDA
// Para la compilación en mi windows con Visual Studio 2022, se debe usar el siguiente comando en la terminal de Visual Studio:
// nvcc - arch = sm_75 practica8.cu - o practica8.exe

#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>

//static const int TILE_SIZE = 5; // Tamaño del tile para la multiplicación de matrices en CUDA, se utiliza para definir la cantidad de hilos por bloque en cada dimensión
// Para una matriz de N x N, se recomienda que TILE_SIZE sea un divisor de N para un mejor rendimiento

#define TILE_SIZE 5

/*
Realizar un programa en lenguaje C con CUDA que multiplique dos
matrices llamadas A y B de 10x10 cada una mediante hilos y bloques

Los números que se colocarán en las matrices A y B se generarán de
forma aleatoria

El host debe mostrar las matrices iniciales antes de mandarlas al
dispositivo

El host debe mostrar el resultado de la multiplicación que se
almacenará en una matriz llamada C

*/

// Definimos el kernel de multiplicación de matrices en CUDA
// Nuestro primer parametro es la matriz A en el dispositivo (GPU)
// Nuestro segundo parametro es la matriz B en el dispositivo (GPU)
// Nuestro tercer parametro es la matriz C en el dispositivo (GPU) donde se almacenará el resultado
// Nuestro cuarto parametro es el tamaño de la matriz N
__global__ void MatrixMultiplication(float *A, float *B, float *C, int N) {
    // Definimos los bloques compartidos para almacenar los tiles de las matrices A y B
    // Así ahorramos accesos a memoria global, ya que los tiles se almacenan en memoria compartida más rápida
    __shared__ float tile_A[TILE_SIZE][TILE_SIZE];
    __shared__ float tile_B[TILE_SIZE][TILE_SIZE];
    
    //int TILE_SIZE = 5; // Definimos el tamaño del tile dentro del kernel, ya que no se pasa como parámetro

    // Obtenemos las coordenadas del hilo dentro del bloque
    int tx = threadIdx.x;
    int ty = threadIdx.y;

    // Obtenemos las coordenadas globales del hilo en la matriz
    int row = blockIdx.y * TILE_SIZE + ty;
    int col = blockIdx.x * TILE_SIZE + tx;

    // Inicialiamos la variable que almacenará la suma de los productos de los elementos correspondientes
    float suma = 0.0f;

    // Iteramos sobre los tiles de las matrices A y B
    // (N + TILE_SIZE - 1) / TILE_SIZE es la cantidad de fases necesarias para cubrir toda la matriz
    for (int fase = 0; fase < (N + TILE_SIZE - 1) / TILE_SIZE; ++fase) {
        // Paso 1. Cargamos los tiles de las matrices A y B en la memoria compartida
        // tile_A y tile_B almacenan los subbloques de las matrices A y B respectivamente en la memoria compartida
        // Esto permite que los hilos del bloque accedan rápidamente a los datos necesarios para la multiplicación
        // Usamos el operador ? para manejar los casos en los que los hilos están fuera de los límites de la matriz y asignamos 0.0f en esos casos
        tile_A[ty][tx] = (row < N && fase * TILE_SIZE + tx < N) ? A[row * N + fase * TILE_SIZE + tx] : 0.0f;
        // (row < N && fase * TILE_SIZE + tx < N) verifica si el hilo está dentro de los límites de la matriz A
        // A[row * N + fase * TILE_SIZE + tx] es el elemento correspondiente de la matriz A que se carga en el tile
        tile_B[ty][tx] = (col < N && fase * TILE_SIZE + ty < N) ? B[(fase * TILE_SIZE + ty) * N + col] : 0.0f;
        // (col < N && fase * TILE_SIZE + ty < N) verifica si el hilo está dentro de los límites de la matriz B
        // B[(fase * TILE_SIZE + ty) * N + col] es el elemento correspondiente de la matriz B que se carga en el tile

        // Paso 2. Sincronizamos los hilos para asegurarnos de que todos los datos se hayan cargado en la memoria compartida
        __syncthreads();

        // Paso 3. Realizamos la multiplicación de los elementos del tile
        for (int k = 0; k < TILE_SIZE; ++k) // Un producto punto de toda la vida :)
            suma += tile_A[ty][k] * tile_B[k][tx];
        __syncthreads(); // Sincronizamos los hilos antes de cargar el siguiente tile
    }
    // Paso 4. Al finalizar todas las fases, escribimos el resultado en la matriz C
    if (row < N && col < N)
        C[row * N + col] = suma; // guardamos suma en la posición correspondiente de la matriz C
}

int main() {
    // Para trabajar con matrices de 10 X 10
    int N = 1000;
    //int TILE_SIZE = 5;// Tamaño del tile para la multiplicación de matrices en CUDA, se utiliza para definir la cantidad de hilos por bloque en cada dimensión
    // Para una matriz de N x N, se recomienda que TILE_SIZE sea un divisor de N para un mejor rendimiento

    // Primero declaramos el tamaño en bytes de cada matriz
    size_t bytes_A = N * N * sizeof(float);
    size_t bytes_B = N * N * sizeof(float);
    size_t bytes_C = N * N * sizeof(float);

    // Declaramos las matrices en el host (CPU)
    float *cpu_A = (float*)malloc(bytes_A);
    float *cpu_B = (float*)malloc(bytes_B);
    float *cpu_C = (float*)malloc(bytes_C);

    // Inicializamos las matrices A y B con valores aleatorios
    for (int i = 0; i < N * N; i++) {
        cpu_A[i] = (float)(rand() % 1000)/10.0f;
        cpu_B[i] = (float)(rand() % 1000)/10.0f;
    }

    // Mostramos las matrices iniciales A y B
    printf("Matriz A:\n");
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++)
            printf("%f ", cpu_A[i * N + j]);
        printf("\n");
    }
    printf("\n");

    printf("Matriz B:\n");
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++)
            printf("%f ", cpu_B[i * N + j]);
        printf("\n");
    }
    printf("\n");

    // Guardamos A y B en un txt para pasarselo a MultiplicionMatrices.c, para comparar resultados
    FILE *file = fopen("matrices.txt", "w");
    if (file) {
        for (int i = 0; i < N * N; i++)
            fprintf(file, "%f ", cpu_A[i]);
        fprintf(file, "\n");
        for (int i = 0; i < N * N; i++)
            fprintf(file, "%f ", cpu_B[i]);
        fprintf(file, "\n");
        fclose(file);
    }

    // Declaramos punteros para las matrices en el dispositivo (GPU)
    float *gpu_A, *gpu_B, *gpu_C;

    // Usamos cudaMalloc para asignar memoria en el dispositivo (GPU)
    // Mandamos el puntero y el tamaño de cada matriz al dispositivo (GPU) usando cudaMalloc
    // usamos void** para pasar la dirección del puntero al dispositivo (GPU)
    // Esto permite que cudaMalloc asigne memoria en el dispositivo y actualice el puntero correspondiente en el host
    cudaMalloc((void**)&gpu_A, bytes_A);
    cudaMalloc((void**)&gpu_B, bytes_B);
    cudaMalloc((void**)&gpu_C, bytes_C);

    // Usamos cudaMemcpy para copiar las matrices A y B del host al dispositivo
    cudaMemcpy(gpu_A, cpu_A, bytes_A, cudaMemcpyHostToDevice);
    cudaMemcpy(gpu_B, cpu_B, bytes_B, cudaMemcpyHostToDevice);

    // dim3 define la cantidad de hilos por bloque y la cantidad de bloques por grid
    // Calculamos la cantidad de bloques necesarios en cada dimensión del grid
    dim3 threadsPerBlock(TILE_SIZE, TILE_SIZE);
    dim3 numBlocks((N + TILE_SIZE - 1) / TILE_SIZE, (N + TILE_SIZE - 1) / TILE_SIZE);

	// Antes de mandar llamar al kernel, podemos usar cudaEvent para medir el tiempo de ejecución del kernel en la GPU
    cudaEvent_t inicio, fin;

	cudaEventCreate(&inicio);
	cudaEventCreate(&fin);

	cudaEventRecord(inicio);

    // Llamamos al kernel para realizar la multiplicación de matrices en el dispositivo (GPU)
    MatrixMultiplication<<<numBlocks, threadsPerBlock>>>(gpu_A, gpu_B, gpu_C, N);
    
    cudaEventRecord(fin);
    cudaEventSynchronize(fin);

    float tiempo_ms = 0;
    cudaEventElapsedTime(&tiempo_ms, inicio, fin);

	// Mostramos el tiempo de ejecución del kernel en milisegundos
    printf("Tiempo de ejecución del kernel: %f ms\n", tiempo_ms);

    // Guardamos esta misma salida en un archivo txt
    file = fopen("salida_CUDA.txt", "w");
    if (file) {
        fprintf(file, "Tiempo de ejecución del kernel: %f ms\n", tiempo_ms);
    }

    cudaEventDestroy(inicio);
    cudaEventDestroy(fin);

    // Usamos cudaMemcpy para copiar la matriz C del dispositivo al host
    cudaMemcpy(cpu_C, gpu_C, bytes_C, cudaMemcpyDeviceToHost);

    // Mostramos la matriz resultante C
    // Guardamos la matriz de salida en el txt de igual manera
    printf("Matriz C:\n");
    fprintf(file, "Matriz C:\n");
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) {
            printf("%f ", cpu_C[i * N + j]);
            fprintf(file, "%f ", cpu_C[i * N + j]);
        }
        printf("\n");
        fprintf(file, "\n");
    }
    printf("\n");
    fprintf(file, "\n");

    fclose(file);

    // Liberamos la memoria del host (CPU)
    free(cpu_A);
    free(cpu_B);
    free(cpu_C);

    // Liberamos la memoria del dispositivo (GPU)
    cudaFree(gpu_A);
    cudaFree(gpu_B);
    cudaFree(gpu_C);

    return 0;
}
