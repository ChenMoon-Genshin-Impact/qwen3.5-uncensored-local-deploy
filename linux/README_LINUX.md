# Ubuntu/Linux 部署指南

本文档提供在 Ubuntu/Linux 系统上部署 Qwen3.5 模型的完整指南。

## 系统要求

### 硬件要求
- **CPU**: 支持 x86_64 或 aarch64 架构
- **内存**: 最低 8GB（推荐 16GB+）
- **GPU**: NVIDIA GPU（支持 CUDA，最小 4GB VRAM，推荐 6GB+）
- **存储**: 至少 10GB 可用空间

### 软件要求
- **操作系统**: Ubuntu 20.04/22.04/24.04 或其他 Linux 发行版
- **Python**: 3.8 或更高版本（推荐 3.11+）
- **CUDA**: 11.8 或更高版本（推荐 12.4+）
- **工具**: `wget` 或 `curl`，`unzip`

## 快速开始

### 1. 下载 llama-server

```bash
bash linux/download_llama_server.sh
```

脚本会自动：
- 检测系统架构（x86_64/aarch64）
- 检测 CUDA 版本
- 下载对应的 llama-server 二进制
- 安装到 `bin/` 目录

### 2. 准备模型文件

将模型文件放入 `models/` 目录：

```bash
mkdir -p models
# 手动下载或使用工具下载模型文件
```

**推荐模型**：
- **主模型**: `Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf` (4.2GB)
- **视觉模型**: `mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf` (644MB)

### 3. 安装 Python 依赖（可选，仅 FastAPI 模式需要）

```bash
# 创建虚拟环境
python3 -m venv venv
source venv/bin/activate

# 安装依赖
pip install -r requirements.txt
```

### 4. 启动服务

#### 方式 1: 简化启动（推荐新手）

```bash
bash linux/start_simple.sh
```

仅启动 llama-server，不包含 FastAPI 代理层。

#### 方式 2: 完整启动（包含 FastAPI）

```bash
bash linux/start_services.sh
```

启动 llama-server + 可选 FastAPI 服务。

### 5. 访问服务

启动成功后，访问以下地址：

- **llama.cpp API**: http://localhost:8899
- **Web UI**: http://localhost:8899
- **健康检查**: http://localhost:8899/health
- **OpenAI 兼容 API**: http://localhost:8899/v1/chat/completions
- **FastAPI**: http://localhost:8001（如果启动）

### 6. 停止服务

```bash
bash linux/stop_services.sh
```

## 测试服务

### 健康检查

```bash
curl http://localhost:8899/health
```

### 对话生成

```bash
curl -X POST http://localhost:8899/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [{"role": "user", "content": "你好"}],
    "temperature": 0.7,
    "max_tokens": 512
  }'
```

### FastAPI 健康检查（如果启动）

```bash
curl http://localhost:8001/health
```

## 配置说明

### 环境变量

复制示例配置文件：

```bash
cp linux/.env.linux.example .env
```

编辑 `.env` 文件自定义配置。

### 关键启动参数

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `-m` | 主模型路径 | models/Qwen3.5-4B-...-Q8_0.gguf |
| `--mmproj` | 视觉模型路径 | models/mmproj-...-BF16.gguf |
| `--port` | 服务端口 | 8899 |
| `--ctx-size` | 上下文长度 | 131072 (128K) |
| `--n-gpu-layers` | GPU 层数 | 99（全部使用 GPU） |
| `--threads` | CPU 线程数 | 自动检测 |
| `--parallel` | 并发槽位 | 1 |
| `--ubatch-size` | 批处理大小 | 4096 |
| `--flash-attn` | Flash Attention | true |
| `--reasoning` | 推理模式 | off |

## 性能优化

### 针对 RTX 3060 6GB

- 使用 4B Q8_0 模型
- 上下文长度：128K
- GPU 层数：99
- 单会话模式
- 批处理大小：4096
- 启用 Flash Attention

### 显存不足时

1. 减少上下文长度：`LLAMA_CONTEXT_LENGTH=32768`
2. 减少 GPU 层数：`LLAMA_GPU_LAYERS=50`
3. 使用更小的模型（2B）

## 常见问题

### 1. llama-server 未找到

**解决方案**：
```bash
bash linux/download_llama_server.sh
```

### 2. 模型加载失败

- 检查模型文件是否存在
- 确认磁盘空间充足（至少 10GB）
- 检查文件权限：`chmod 644 models/*.gguf`

### 3. CUDA 错误

- 更新 NVIDIA 驱动：`sudo ubuntu-drivers autoinstall`
- 安装 CUDA Toolkit：https://developer.nvidia.com/cuda-downloads
- 减少 GPU 层数或上下文长度
- 使用更小的模型

### 4. 端口被占用

修改 `.env` 文件中的端口配置：
```env
LLAMA_PORT=8899
FASTAPI_PORT=8001
```

或使用命令查找占用端口的进程：
```bash
sudo lsof -i :8899
sudo lsof -i :8001
```

### 5. 权限问题

确保脚本有执行权限：
```bash
chmod +x linux/*.sh
```

### 6. Python 虚拟环境问题

如果虚拟环境不存在：
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

## 日志管理

日志文件位置：`logs/` 目录

- `llama_server.log`: llama-server 主日志
- `fastapi.log`: FastAPI 日志（如果启动）

### 查看日志

```bash
# 查看主日志
tail -f logs/llama_server.log

# 查看 FastAPI 日志
tail -f logs/fastapi.log
```

## 服务管理

### 检查服务状态

```bash
# 检查 llama-server 进程
ps aux | grep llama-server

# 检查端口监听
sudo lsof -i :8899
sudo lsof -i :8001

# 查看 GPU 使用情况
nvidia-smi
```

### 后台运行

脚本默认后台运行服务。如需前台运行（调试用）：

```bash
# 前台运行 llama-server
./bin/llama-server -m models/Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf --host 0.0.0.0 --port 8899
```

## 与 Windows 版本的差异

| 项目 | Windows | Ubuntu/Linux |
|------|---------|--------------|
| 启动脚本 | `.bat` 文件 | `.sh` 文件 |
| 二进制文件 | `llama-server.exe` | `llama-server` |
| 进程管理 | `taskkill` | `pkill` |
| 路径分隔符 | `\` | `/` |
| 虚拟环境 | `venv\Scripts\` | `venv/bin/` |
| 后台运行 | `start /MIN` | `nohup ... &` |

## 卸载

如需卸载服务：

```bash
# 停止服务
bash linux/stop_services.sh

# 删除二进制文件
rm -f bin/llama-server

# 删除日志
rm -rf logs/

# 删除虚拟环境（可选）
rm -rf venv/
```

模型文件会保留在 `models/` 目录。

## 相关资源

- **llama.cpp 官方文档**: https://github.com/ggerganov/llama.cpp
- **Qwen 模型**: https://huggingface.co/Qwen
- **CUDA 下载**: https://developer.nvidia.com/cuda-downloads
- **Windows 部署指南**: 参见项目根目录的 `README_WINDOWS.md`
