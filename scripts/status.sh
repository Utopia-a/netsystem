#!/bin/bash

# 校园网系统后端状态查看脚本
# 使用方法: ./status.sh

BACKEND_DIR="/opt/netsystem/backend"
PID_FILE="$BACKEND_DIR/springboot.pid"
JAR_FILE="springboot.jar"

echo "=========================================="
echo "后端服务状态检查"
echo "=========================================="

# 检查PID文件
if [ -f "$PID_FILE" ]; then
    PID=$(cat $PID_FILE)
    echo "PID文件: $PID_FILE"
    echo "PID: $PID"
    
    if ps -p $PID > /dev/null 2>&1; then
        echo "状态: ✓ 运行中"
        echo ""
        echo "进程信息:"
        ps aux | grep $PID | grep -v grep
    else
        echo "状态: ✗ 进程不存在（PID文件可能过期）"
        echo "建议: 清理PID文件并重新启动"
    fi
else
    echo "PID文件: 不存在"
fi

echo ""

# 通过进程名查找
PID_BY_NAME=$(ps aux | grep "[s]pringboot.jar" | awk '{print $2}')
if [ -z "$PID_BY_NAME" ]; then
    echo "通过进程名查找: ✗ 未找到运行中的服务"
else
    echo "通过进程名查找: ✓ 找到进程 PID: $PID_BY_NAME"
    echo ""
    echo "进程详细信息:"
    ps aux | grep "[s]pringboot.jar" | grep -v grep
fi

echo ""

# 检查端口
if lsof -Pi :9090 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "端口9090: ✓ 正在监听"
    echo ""
    echo "端口占用情况:"
    lsof -Pi :9090 -sTCP:LISTEN
else
    echo "端口9090: ✗ 未监听"
fi

echo ""

# 检查日志文件
LOG_FILE="/opt/netsystem/logs/backend.log"
if [ -f "$LOG_FILE" ]; then
    echo "日志文件: $LOG_FILE"
    echo "文件大小: $(du -h $LOG_FILE | cut -f1)"
    echo "最后修改: $(stat -c %y $LOG_FILE | cut -d. -f1)"
    echo ""
    echo "最后10行日志:"
    echo "----------------------------------------"
    tail -n 10 $LOG_FILE
    echo "----------------------------------------"
else
    echo "日志文件: ✗ 不存在"
fi

echo ""
echo "=========================================="
echo "检查完成"
echo "=========================================="

