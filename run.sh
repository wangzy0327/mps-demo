#!/bin/bash
# run.sh

# 启动 4 个进程
#for i in {1..4}; do
for i in {1..2}; do
    ./mps_test 0 &
done

# 等待所有进程完成
wait

echo "All processes finished."
