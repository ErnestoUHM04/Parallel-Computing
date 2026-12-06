#include <stdio.h>
#include <cuda_runtime.h>

__global__ void kernel() {
    printf("CUDA funcionando en la GPU!\n");
}

int main() {
    kernel << <1, 1 >> > ();

    cudaError_t error = cudaDeviceSynchronize();

    if (error != cudaSuccess) {
        printf("Error: %s\n", cudaGetErrorString(error));
        return 1;
    }

    return 0;
}