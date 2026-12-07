CC = gcc
NVCC = nvcc
CFLAGS = -Wall -Wextra

all: practica8 MultiplicacionMatrices

practica8: practica8.cu
	$(NVCC) $(CFLAGS) practica8.cu -o practica8

matrices.txt: practica8
	./practica8 > matrices.txt

MultiplicacionMatrices: MultiplicacionMatrices.c
	$(CC) $(CFLAGS) MultiplicacionMatrices.c -o MultiplicacionMatrices

clean:
	rm -f practica8 MultiplicacionMatrices matrices.txt salida_C.txt salida_CUDA.txt