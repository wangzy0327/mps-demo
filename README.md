MPS程序执行

1. 启动MPS

   设置GPU compute mode 为 exclusive mode（推荐但非必须）

   ```shell
   sudo nvidia-smi -i 1 -c EXCLUSIVE_PROCESS
   ```

   启动MPS 守护进程，注意这里不设置export CUDA_VISIBLE_DEVICES=0，所以程序执行时用GPU设备序号依旧是1；如果设置了则需要设置GPU设备序号为0，才能连接到MPS。但是如果不设置CUDA_VISIBLE_DEVICES，默认nvidia-cuda-mps-control -d 启动，**MPS 服务会自动绑定到系统中所有可见的 CUDA 设备（GPU）上**

   ```shell
   sudo nvidia-cuda-mps-control –d
   
   nvidia-smi
   
   +-----------------------------------------------------------------------------+
   | NVIDIA-SMI 525.60.13    Driver Version: 525.60.13    CUDA Version: 12.0     |
   |-------------------------------+----------------------+----------------------+
   | GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
   | Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
   |                               |                      |               MIG M. |
   |===============================+======================+======================|
   |   0  Tesla V100-PCIE...  Off  | 00000000:18:00.0 Off |                    0 |
   | N/A   37C    P0    26W / 250W |     34MiB / 32768MiB |      0%      Default |
   |                               |                      |                  N/A |
   +-------------------------------+----------------------+----------------------+
   |   1  Tesla V100-PCIE...  Off  | 00000000:3B:00.0 Off |                    0 |
   | N/A   44C    P0    25W / 250W |     34MiB / 32768MiB |      0%   E. Process |
   |                               |                      |                  N/A |
   +-------------------------------+----------------------+----------------------+
   
   +-----------------------------------------------------------------------------+
   | Processes:                                                                  |
   |  GPU   GI   CI        PID   Type   Process name                  GPU Memory |
   |        ID   ID                                                   Usage      |
   |=============================================================================|
   |    0   N/A  N/A     26758      C   nvidia-cuda-mps-server             30MiB |
   |    1   N/A  N/A     26758      C   nvidia-cuda-mps-server             30MiB |
   +-----------------------------------------------------------------------------+
   
   
   sudo CUDA_VISIBLE_DEVICES=1 nvidia-cuda-mps-control -d
   
   sudo nvidia-smi
   
   Fri Dec  5 03:26:00 2025
   +-----------------------------------------------------------------------------+
   | NVIDIA-SMI 525.60.13    Driver Version: 525.60.13    CUDA Version: 12.0     |
   |-------------------------------+----------------------+----------------------+
   | GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
   | Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
   |                               |                      |               MIG M. |
   |===============================+======================+======================|
   |   0  Tesla V100-PCIE...  Off  | 00000000:18:00.0 Off |                    0 |
   | N/A   40C    P0    38W / 250W |      0MiB / 32768MiB |      1%      Default |
   |                               |                      |                  N/A |
   +-------------------------------+----------------------+----------------------+
   |   1  Tesla V100-PCIE...  Off  | 00000000:3B:00.0 Off |                    0 |
   | N/A   42C    P0    25W / 250W |     34MiB / 32768MiB |      0%   E. Process |
   |                               |                      |                  N/A |
   +-------------------------------+----------------------+----------------------+
   
   +-----------------------------------------------------------------------------+
   | Processes:                                                                  |
   |  GPU   GI   CI        PID   Type   Process name                  GPU Memory |
   |        ID   ID                                                   Usage      |
   |=============================================================================|
   |    1   N/A  N/A     26990      C   nvidia-cuda-mps-server             30MiB |
   +-----------------------------------------------------------------------------+
   
   ```

   

2. 查看MPS

   查看MPS 守护进程是否正在运行。应用程序运行前，只有nvidia-cuda-mps-control进程；应用程序运行后，还有nvidia-cuda-mps-server进程

   ```shell
   sudo ps -ef | grep mps
   
   root     26521     1  0 03:06 ?        00:00:00 nvidia-cuda-mps-control -d
   ```

   程序运行后

   ```shell
   sudo ps -ef | grep mps
   
   root     26521     1  0 03:06 ?        00:00:00 nvidia-cuda-mps-control -d
   root     26533 26521  7 03:08 ?        00:00:02 nvidia-cuda-mps-server
   ```

   

3. 程序运行
   
   可以看到这里并发执行时间与单进程执行时间几乎相同

   ```shell
   bash run-opt.sh 4 0
   Starting run with:
     Loop count: 4
     GPU ID:     0
   ------------------------
   Process 26704: Execution time = 3224.29 ms
   Process 26703: Execution time = 3222.39 ms
   Process 26701: Execution time = 3222.49 ms
   Process 26702: Execution time = 3224.05 ms
   All processes finished.
   ```
   
   
   
4. 停止

   ```shell
   sudo echo quit | nvidia-cuda-mps-control
   
   sudo nvidia-smi -i 1 -c 0
   ```