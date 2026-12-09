// Capitulo 7: Programación con CUDA para la Serie de Fouier
// para compilación en mi windows con nvcc
// nvcc -arch=sm_75 Fourier_CUDA.cu -o Fourier_CUDA.exe

#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <errno.h>
#include <limits.h>
#include <cuda_runtime.h>

// Parametros originales
#define SALTO 0.1
#define COLUMNAS 65
#define PUNTOS (COLUMNAS - 1)

// Constante PI
#define PI 3.14159265358979323846

// Comprobacion de errores CUDA
#define CUDA_CHECK(call) do { \
    cudaError_t error = call; \
    if (error != cudaSuccess) { \
        fprintf(stderr, "Error CUDA: %s\n", cudaGetErrorString(error)); \
        exit(EXIT_FAILURE); \
    } \
} while (0)

// Kernel: calcula N armonicos en paralelo
__global__ void calcularFourier(double *resultados, int N)
{
    // Cada bloque representa un valor de X
    int idx = blockIdx.x;

    // Cada hilo calcula varios armonicos si N es mayor que 128
    int tid = threadIdx.x;

    // Memoria compartida para la reduccion
    __shared__ double suma[128];

    double x = -PI + (idx * SALTO);
    double suma_local = 0.0;

    if (idx < PUNTOS) {
        double pi2 = PI * PI;
        double pi4 = pi2 * pi2;

        for (long long n = tid + 1; n <= N; n += blockDim.x) {
            double n2 = (double)n * n;
            double n4 = n2 * n2;
            double n5 = n4 * n;

            double AN = (
                2.0 * (
                    ((pi4 + 5.0) * n4
                    - 12.0 * pi2 * n2
                    + 24.0) * sin(PI * n)
                )
                + 4.0 * PI * n * (pi2 * n2 - 6.0)
                * cos(PI * n)
            ) / (5.0 * PI * n5);

            // Bn = 0
            suma_local += AN * cos(n * x);
        }
    }

    suma[tid] = suma_local;

    __syncthreads();

    // Reduccion paralela de los armonicos
    for (int stride = 64; stride > 0; stride /= 2) {

        if (tid < stride) {
            suma[tid] += suma[tid + stride];
        }

        __syncthreads();
    }

    // El hilo 0 obtiene la suma final
    if (tid == 0 && idx < PUNTOS) {

        double A0 = (pow(PI, 4) / 25.0) + 1.0;

        resultados[idx] = A0 + suma[0];
    }
}

int main(int argc, char *argv[])
{
    if (argc != 2) {
        fprintf(stderr, "Uso: %s N\n", argv[0]);
        return 1;
    }

    char *fin_argumento;
    errno = 0;
    long valor_N = strtol(argv[1], &fin_argumento, 10);

    if (errno != 0 || *fin_argumento != '\0' || valor_N <= 0 || valor_N > INT_MAX) {
        fprintf(stderr, "N debe ser un entero entre 1 y %d.\n", INT_MAX);
        return 1;
    }

    long int N = (long int)valor_N;
    double *d_resultados;
    double *h_resultados;

    printf("Calculando %ld armonicos...\n", N);

    // Reservar memoria en CPU
    h_resultados = (double*)malloc(
        PUNTOS * sizeof(double)
    );

    if (h_resultados == NULL) {
        printf("Error al reservar memoria en CPU\n");
        return 1;
    }

    // Reservar memoria en GPU
    CUDA_CHECK(cudaMalloc(
        (void**)&d_resultados,
        PUNTOS * sizeof(double)
    ));

    // Configuracion CUDA
    // 64 bloques y 128 hilos por bloque
    dim3 bloques(PUNTOS);
    dim3 hilos(128);

    // Antes de mandar llamar al kernel, podemos usar cudaEvent para medir el tiempo de ejecución del kernel en la GPU
    cudaEvent_t inicio, fin;

	cudaEventCreate(&inicio);
	cudaEventCreate(&fin);

	cudaEventRecord(inicio);

    // Ejecutar kernel
    calcularFourier<<<bloques, hilos>>>(d_resultados, (int)N);

    cudaEventRecord(fin);
    cudaEventSynchronize(fin);

    float tiempo_ms = 0;
    cudaEventElapsedTime(&tiempo_ms, inicio, fin);

	// Mostramos el tiempo de ejecución del kernel en milisegundos
    printf("Tiempo de ejecución del kernel: %f ms\n", tiempo_ms);

    // Guardamos esta misma salida en un archivo txt
    FILE* file = fopen("salida_CUDA.txt", "w");
    if (file) {
        fprintf(file, "Tiempo de ejecución del kernel: %f ms\n", tiempo_ms);
    }

    cudaEventDestroy(inicio);
    cudaEventDestroy(fin);
    fclose(file);

    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaDeviceSynchronize());

    // Copiar resultados GPU -> CPU
    CUDA_CHECK(cudaMemcpy(
        h_resultados,
        d_resultados,
        PUNTOS * sizeof(double),
        cudaMemcpyDeviceToHost
    ));

    // Crear archivo CSV
    FILE *archivo = fopen("resultados_fourier.csv", "w");

    if (archivo == NULL) {
        perror("Error al crear CSV");
        free(h_resultados);
        CUDA_CHECK(cudaFree(d_resultados));
        return 1;
    }

    // Encabezados
    fprintf(archivo, "x,ernesto\n");

    // Guardar resultados
    for (int i = 0; i < PUNTOS; i++) {

        double x = -PI + (i * SALTO);

        fprintf(
            archivo,
            "%.10f,%.10f\n",
            x,
            h_resultados[i]
        );
    }

    fclose(archivo);

    // Liberar memoria
    free(h_resultados);
    CUDA_CHECK(cudaFree(d_resultados));

    printf("Calculo CUDA finalizado correctamente.\n");
    printf("Archivo generado: resultados_fourier.csv\n");
    printf("Armonicos calculados: %ld\n", N);
    printf("Puntos calculados: %d\n", PUNTOS);

    return 0;
}