// mps-demo.cu
#include <stdio.h>
#include <cuda_runtime.h>
#include <sys/time.h>
#include <unistd.h>

// 定义 kernel
__global__ void testMaxFlopsKernel(float *pData, int nRepeats, float v1, float v2)
{
    int tid = blockIdx.x * blockDim.x + threadIdx.x;
    float s1 = pData[tid], s2 = 10.0f - s1, s3 = 9.0f - s1, s4 = 9.0f - s2;

    for (int i = 0; i < nRepeats; ++i) {
        s1 = v1 - s1 * v2;
        s2 = v1 - s1 * v2;
        s3 = v1 + s2 * v2;
        s4 = v1 - s3 * v2;
    }
    pData[tid] = ((s1 + s2) + (s3 + s4));
}

#define N_REPEATS 1000000000
#define BLOCK_SIZE 1
#define GRID_SIZE 1

int main(int argc, char* argv[])
{
    // === 关键：指定使用 GPU 1 ===
    int device = 1;
    if(argc >= 2){
      device = atoi(argv[1]);
    }
    cudaError_t err = cudaSetDevice(device);
    if (err != cudaSuccess) {
        fprintf(stderr, "Failed to set device %d: %s\n", device, cudaGetErrorString(err));
        return -1;
    }
    const int size = 1;
    float *d_data;
    float *h_data = new float[size];
    h_data[0] = 1.0f;

    // 分配设备内存
    cudaMalloc(&d_data, size * sizeof(float));
    cudaMemcpy(d_data, h_data, size * sizeof(float), cudaMemcpyHostToDevice);

    // 设置参数
    float v1 = 1.0f, v2 = 2.0f;

    // 记录时间
    struct timeval start, end;
    gettimeofday(&start, NULL);

    // 启动 kernel
    testMaxFlopsKernel<<<GRID_SIZE, BLOCK_SIZE>>>(d_data, N_REPEATS, v1, v2);
    cudaDeviceSynchronize();

    // 获取结果
    cudaMemcpy(h_data, d_data, size * sizeof(float), cudaMemcpyDeviceToHost);

    gettimeofday(&end, NULL);
    double elapsed = (end.tv_sec - start.tv_sec) * 1000.0 + (end.tv_usec - start.tv_usec) / 1000.0;
    printf("Process %d: Execution time = %.2f ms\n", getpid(), elapsed);

    // 清理
    cudaFree(d_data);
    delete[] h_data;

    return 0;
}
