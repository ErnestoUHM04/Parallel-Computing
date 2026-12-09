NVCC = nvcc
CFLAGS = -Wall -Wextra

all: Fourier_CUDA

Fourier_CUDA: Fourier_CUDA.cu
	$(NVCC) $(CFLAGS) Fourier_CUDA.cu -o Fourier_CUDA

clean:
	rm -f Fourier_CUDA resultados_fourier.csv salida_CUDA.txt