# 脚本使用说明

本目录包含校园网系统后端服务的启动、停止、重启和状态查看脚本。

## 脚本文件说明

- **start.sh** - 启动后端服务
- **stop.sh** - 停止后端服务
- **restart.sh** - 重启后端服务
- **status.sh** - 查看服务状态

## 使用方法

### 1. 上传脚本到服务器

将脚本文件上传到服务器的 `/opt/netsystem/backend/` 目录：

```bash
# 在本地Windows PowerShell中执行
scp scripts/*.sh root@47.98.46.145:/opt/netsystem/backend/
```

### 2. 设置执行权限

在服务器上执行：

```bash
cd /opt/netsystem/backend
chmod +x *.sh
```

### 3. 使用脚本

#### 启动服务
```bash
cd /opt/netsystem/backend
./start.sh
```

#### 停止服务
```bash
cd /opt/netsystem/backend
./stop.sh
```

#### 重启服务
```bash
cd /opt/netsystem/backend
./restart.sh
```

#### 查看服务状态
```bash
cd /opt/netsystem/backend
./status.sh
```

## 脚本功能说明

### start.sh（启动脚本）

- 检查jar文件是否存在
- 检查Java是否安装
- 检查服务是否已在运行
- 检查端口9090是否被占用
- 创建日志目录
- 使用nohup后台启动服务
- 保存PID到文件
- 验证启动是否成功

**启动参数**:
- `-Dspring.profiles.active=prod` - 使用生产环境配置
- `-Dserver.port=9090` - 指定端口
- `-Xms512m -Xmx1024m` - JVM内存设置
- `-XX:+UseG1GC` - 使用G1垃圾收集器

**日志文件**: `/opt/netsystem/logs/backend.log`

### stop.sh（停止脚本）

- 通过PID文件优雅停止服务
- 如果PID文件不存在，通过进程名查找并停止
- 等待进程正常退出（最多30秒）
- 如果未正常退出，执行强制停止（kill -9）
- 检查端口是否释放
- 清理PID文件

### restart.sh（重启脚本）

- 先执行stop.sh停止服务
- 等待2秒
- 再执行start.sh启动服务

### status.sh（状态脚本）

- 检查PID文件和进程状态
- 通过进程名查找服务
- 检查端口9090监听状态
- 显示日志文件信息和最后10行日志

## 注意事项

1. **目录结构**: 脚本假设jar文件位于 `/opt/netsystem/backend/springboot.jar`
2. **日志目录**: 日志文件保存在 `/opt/netsystem/logs/backend.log`
3. **PID文件**: PID文件保存在 `/opt/netsystem/backend/springboot.pid`
4. **权限**: 确保脚本有执行权限，建议使用root用户运行
5. **Java版本**: 需要JDK 21或更高版本

## 故障排查

### 服务无法启动

1. 检查jar文件是否存在：
   ```bash
   ls -l /opt/netsystem/backend/springboot.jar
   ```

2. 检查Java是否安装：
   ```bash
   java -version
   ```

3. 查看启动日志：
   ```bash
   tail -f /opt/netsystem/logs/backend.log
   ```

4. 检查端口是否被占用：
   ```bash
   lsof -i:9090
   ```

### 服务无法停止

1. 查看进程：
   ```bash
   ps aux | grep springboot.jar
   ```

2. 手动停止：
   ```bash
   kill -9 <PID>
   ```

3. 清理PID文件：
   ```bash
   rm -f /opt/netsystem/backend/springboot.pid
   ```

## 快速部署脚本到服务器

在本地Windows PowerShell中执行：

```powershell
# 上传所有脚本
scp scripts\*.sh root@47.98.46.145:/opt/netsystem/backend/

# SSH登录服务器后设置权限
ssh root@47.98.46.145 "cd /opt/netsystem/backend && chmod +x *.sh"
```

## 集成到系统服务（可选）

如果需要使用systemd管理服务，可以参考 `DEPLOYMENT.md` 中的systemd配置，脚本可以与systemd配合使用，或者作为systemd服务的替代方案。

