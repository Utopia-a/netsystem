#!/bin/bash

# 校园网系统后端停止脚本
# 使用方法: ./stop.sh

BACKEND_DIR="/opt/netsystem/backend"
PID_FILE="$BACKEND_DIR/springboot.pid"
JAR_FILE="springboot.jar"

echo "正在停止后端服务..."

# 方法1: 使用PID文件停止
if [ -f "$PID_FILE" ]; then
    PID=$(cat $PID_FILE)
    echo "找到PID文件，PID: $PID"
    
    if ps -p $PID > /dev/null 2>&1; then
        echo "正在停止进程 $PID..."
        kill $PID
        
        # 等待进程结束，最多等待30秒
        for i in {1..30}; do
            if ! ps -p $PID > /dev/null 2>&1; then
                echo "✓ 服务已成功停止"
                rm -f $PID_FILE
                exit 0
            fi
            sleep 1
        done
        
        # 如果还在运行，强制杀死
        if ps -p $PID > /dev/null 2>&1; then
            echo "进程未正常退出，执行强制停止..."
            kill -9 $PID
            sleep 1
            if ! ps -p $PID > /dev/null 2>&1; then
                echo "✓ 服务已强制停止"
                rm -f $PID_FILE
            else
                echo "✗ 强制停止失败"
                exit 1
            fi
        fi
    else
        echo "进程不存在，清理PID文件"
        rm -f $PID_FILE
    fi
else
    echo "PID文件不存在，尝试查找进程..."
fi

# 方法2: 通过进程名查找并停止
PID=$(ps aux | grep "[s]pringboot.jar" | awk '{print $2}')

if [ -z "$PID" ]; then
    echo "未找到运行中的后端服务进程"
    exit 0
fi

echo "找到进程 PID: $PID"
echo "正在停止进程..."

# 尝试优雅停止
kill $PID

# 等待进程结束
for i in {1..30}; do
    if ! ps -p $PID > /dev/null 2>&1; then
        echo "✓ 服务已成功停止"
        # 清理可能存在的PID文件
        rm -f $PID_FILE
        exit 0
    fi
    sleep 1
done

# 强制停止
if ps -p $PID > /dev/null 2>&1; then
    echo "进程未正常退出，执行强制停止..."
    kill -9 $PID
    sleep 1
    if ! ps -p $PID > /dev/null 2>&1; then
        echo "✓ 服务已强制停止"
        rm -f $PID_FILE
    else
        echo "✗ 停止失败，请手动检查进程"
        exit 1
    fi
fi

# 最后检查端口是否释放
if lsof -Pi :9090 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "警告: 端口9090仍被占用"
    lsof -Pi :9090 -sTCP:LISTEN
else
    echo "✓ 端口9090已释放"
fi

