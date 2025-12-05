#!/bin/bash

# 校园网系统后端启动脚本
# 使用方法: ./start.sh

# 获取脚本所在目录的绝对路径
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
BACKEND_DIR="/opt/netsystem/backend"
JAR_FILE="springboot.jar"
PID_FILE="$BACKEND_DIR/springboot.pid"
LOG_FILE="/opt/netsystem/logs/backend.log"
LOG_DIR="/opt/netsystem/logs"

# 检查jar文件是否存在
if [ ! -f "$BACKEND_DIR/$JAR_FILE" ]; then
    echo "错误: jar文件不存在: $BACKEND_DIR/$JAR_FILE"
    echo "请确保已将springboot.jar上传到 $BACKEND_DIR/"
    exit 1
fi

# 检查Java是否安装
if ! command -v java &> /dev/null; then
    echo "错误: 未找到Java命令，请先安装JDK 21"
    exit 1
fi

# 创建日志目录
if [ ! -d "$LOG_DIR" ]; then
    mkdir -p "$LOG_DIR"
    echo "已创建日志目录: $LOG_DIR"
fi

# 检查服务是否已经在运行
if [ -f "$PID_FILE" ]; then
    PID=$(cat $PID_FILE)
    if ps -p $PID > /dev/null 2>&1; then
        echo "服务已在运行中，PID: $PID"
        echo "如需重启，请先执行 stop.sh"
        exit 1
    else
        echo "清理过期的PID文件"
        rm -f $PID_FILE
    fi
fi

# 检查端口9090是否被占用
if lsof -Pi :9090 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "警告: 端口9090已被占用，请检查是否有其他服务正在运行"
    lsof -Pi :9090 -sTCP:LISTEN
    exit 1
fi

# 启动服务
echo "正在启动后端服务..."
echo "JAR文件: $BACKEND_DIR/$JAR_FILE"
echo "日志文件: $LOG_FILE"

cd "$BACKEND_DIR"

# 使用nohup在后台启动
nohup java -jar \
    -Dspring.profiles.active=prod \
    -Dserver.port=9090 \
    -Xms512m \
    -Xmx1024m \
    -XX:+UseG1GC \
    $JAR_FILE \
    > $LOG_FILE 2>&1 &

# 保存PID
echo $! > $PID_FILE
PID=$(cat $PID_FILE)

echo "=========================================="
echo "后端服务启动中..."
echo "PID: $PID"
echo "日志文件: $LOG_FILE"
echo "=========================================="

# 等待几秒检查服务是否成功启动
sleep 3

# 检查进程是否还在运行
if ps -p $PID > /dev/null 2>&1; then
    echo "✓ 服务启动成功！"
    echo ""
    echo "查看日志命令: tail -f $LOG_FILE"
    echo "停止服务命令: ./stop.sh"
    echo "检查状态命令: ps aux | grep springboot.jar"
else
    echo "✗ 服务启动失败，请查看日志文件: $LOG_FILE"
    rm -f $PID_FILE
    exit 1
fi

