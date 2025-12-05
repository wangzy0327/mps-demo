#!/bin/bash
# run.sh

# 设置默认值
LOOP_COUNT=${1:-4}      # 第一个参数：循环次数，默认为 4
GPU_ID=${2:-1}          # 第二个参数：GPU序号，默认为 1

# 打印初始化信息
echo "Starting run with:"
echo "  Loop count: $LOOP_COUNT"
echo "  GPU ID:     $GPU_ID"
echo "------------------------"

# 启动 LOOP_COUNT 个进程，每个都使用指定的 GPU_ID
for ((i=1; i<=LOOP_COUNT; i++)); do
    ./mps_test "$GPU_ID" &
done

# 等待所有后台进程完成
wait

echo "All processes finished."
