# llama.cpp Qwen3.5 Windows 本地部署指南

本指南帮助你将 llama.cpp Qwen3.5 模型部署到 Windows 本地环境。

## 系统要求

### 硬件要求
- **CPU**: 支持 SSE4.2 指令集的 x86_64 处理器
- **内存**: 最低 8GB（推荐 16GB+）
- **GPU**: NVIDIA GPU（支持 CUDA）
  - 你的配置：NVIDIA GeForce RTX 3060 Laptop GPU (6GB VRAM)
  - CUDA 版本：12.4
- **存储**: 至少 10GB 可用空间

### 软件要求
- **操作系统**: Windows 10/11
- **Python**: 3.8 或更高版本
  - 当前版本：Python 3.11.4
- **CUDA 运行时**: 12.4 或更高版本
  - 下载地址：https://developer.nvidia.com/cuda-downloads
- **网络**: 稳定的互联网连接（用于下载依赖）

## 当前配置

**运行环境**：
- **llama.cpp 版本**: b8591 (commit 26dac845c)
- **主模型**: Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf (4.2GB)
- **视觉模型**: mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf (644MB)

**服务配置**：
- **llama-server 端口**: 8899
- **上下文窗口**: 64K tokens
- **并发槽位**: 1个
- **批处理大小**: 8192
- **GPU 层数**: 33/33（全部在 GPU）
- **推理模式**: 禁用

## 快速开始

### 步骤 1: 安装依赖

运行安装脚本：

```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
install.bat
```

这个脚本会：
- 创建 Python 虚拟环境
- 安装所有必需的 Python 包
- 创建必要的目录

### 步骤 2: 下载 llama-server.exe

如果还没有 llama-server.exe，运行下载脚本：

```cmd
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

或者手动下载：
1. 访问: https://github.com/ggerganov/llama.cpp/releases
2. 下载最新的 `llama-*-bin-win-cuda-x64.zip`
3. 解压并将 `bin/llama-server.exe` 复制到 `Bigmodels\bin` 目录

### 步骤 3: 配置模型

编辑 `.env` 文件，选择要使用的模型：

```env
# 使用 4B 模型（推荐，适合 6GB VRAM）
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf

# 或使用 2B 模型（更快）
# LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

根据你的硬件调整配置：

```env
# 针对 RTX 3060 6GB 的优化配置
LLAMA_CONTEXT_LENGTH=8192
LLAMA_GPU_LAYERS=99
LLAMA_THREADS=8
LLAMA_PARALLEL_SLOTS=1
LLAMA_UBATCH_SIZE=512
```

### 步骤 4: 启动服务

```cmd
start_services.bat
```

服务启动后，你可以访问：
- **llama.cpp API**: http://localhost:8899
- **FastAPI API**: http://localhost:8001
- **Web UI**: http://localhost:8899
- **健康检查**: http://localhost:8899/health

### 步骤 5: 测试 API

测试健康检查：

```cmd
curl http://localhost:8899/health
```

测试对话 API：

```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

## 管理命令

### 启动服务

**方式 1: 简化启动（推荐新手）**

```cmd
start_simple.bat
```

**方式 2: 完整启动（包含 FastAPI）**

```cmd
start_services.bat
```

**启动脚本对比**：

| 脚本 | llama-server | FastAPI | 交互式 | 适用用户 |
|------|-------------|---------|--------|---------|
| start_simple.bat | ✅ | ❌ | ❌ | 新手 |
| start_services.bat | ✅ | ✅（可选） | ✅ | 高级用户 |

### 停止服务

```cmd
stop_services.bat
```

### 查看日志

```cmd
# 查看 llama-server 日志
type logs\llama_server.log

# 实时查看日志
type logs\llama_server.log | more
```

### 脚本说明

**启动参数**：

| 参数 | 值 | 说明 |
|------|-----|------|
| `-m` | `models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf` | 主模型 |
| `--mmproj` | `models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf` | 视觉模型 |
| `--port` | `8899` | 服务端口 |
| `--ctx-size` | `65536` | 上下文长度（64K） |
| `--n-gpu-layers` | `99` | GPU 层数 |
| `--parallel` | `1` | 并发槽位（单会话） |
| `--reasoning` | `off` | 推理模式（禁用） |
| `--context-shift` | 启用 | 上下文自动清理 |

**运行方式**：

```cmd
# 使用 cmd 运行（推荐）
cmd /c start_simple.bat

# 直接运行（可能遇到编码问题）
start_simple.bat
```

详细的脚本说明和参数解释，请参考 [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) 中的"脚本说明"章节。

## API 使用

### 健康检查

```cmd
curl http://localhost:8899/health
```

### 对话生成

```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

### FastAPI 端点

```cmd
# 健康检查
curl http://localhost:8001/health

# 对话生成
curl -X POST http://localhost:8001/api/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

## 性能优化

### 针对 RTX 3060 6GB 的优化配置

```env
# 上下文长度（根据显存调整）
LLAMA_CONTEXT_LENGTH=8192

# GPU 层数（全部使用 GPU）
LLAMA_GPU_LAYERS=99

# CPU 线程数
LLAMA_THREADS=8

# 并发会话数（单会话模式）
LLAMA_PARALLEL_SLOTS=1

# 批处理大小
LLAMA_UBATCH_SIZE=512

# KV Cache 类型
LLAMA_CACHE_TYPE_K=f16
LLAMA_CACHE_TYPE_V=f16
```

### 如果遇到显存不足

减少上下文长度：

```env
LLAMA_CONTEXT_LENGTH=4096
```

或者减少 GPU 层数：

```env
LLAMA_GPU_LAYERS=50
```

## 故障排除

### 问题 1: llama-server.exe 未找到

**解决方案**:
```cmd
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

### 问题 2: 模型加载失败

**检查项**:
1. 模型文件是否存在
2. 磁盘空间是否充足
3. 内存是否足够

### 问题 3: CUDA 错误

**解决方案**:
1. 更新 NVIDIA 驱动
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=4096`

### 问题 4: 响应速度慢

**优化方案**:
1. 减少 `max_tokens` 参数
2. 降低 `temperature` 参数
3. 使用更小的模型（2B）

### 问题 5: 端口被占用

**解决方案**:
1. 修改 `.env` 文件中的端口配置
2. 或停止占用端口的程序

## 项目结构

```
Bigmodels/
├── models/                      # 模型文件
│   ├── Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
│   └── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
├── api/                         # FastAPI 服务
│   └── main.py
├── bin/                         # 可执行文件
│   └── llama-server.exe         # 需要下载
├── logs/                        # 日志文件
│   └── llama_server.log
├── venv/                        # Python 虚拟环境
├── .env                         # 环境变量配置
├── requirements.txt             # Python 依赖
├── install.bat                  # 安装脚本
├── start_services.bat           # 启动脚本
├── stop_services.bat            # 停止脚本
└── download_llama_server.ps1    # 下载脚本
```

## 配置说明

### 模型选择

| 模型 | 大小 | VRAM 需求 | 速度 | 精度 | 推荐场景 |
|------|------|-----------|------|------|----------|
| Qwen3.5-2B-BF16 | ~4GB | 4-5GB | 快 | 高 | 快速测试、资源受限 |
| Qwen3.5-4B-Q8_0 | ~5GB | 5-6GB | 中等 | 中等 | 日常使用、平衡性能 |

**推荐**: 对于 RTX 3060 6GB，使用 4B-Q8_0 模型

### 性能权衡

| 配置 | 上下文 | 并发 | 适用场景 |
|------|--------|------|----------|
| 低显存 | 4096 | 1 | 显存受限 |
| 平衡 | 8192 | 1 | 日常使用（推荐） |
| 高性能 | 16384 | 1 | 长文本处理 |

## Python 示例

### 安装依赖

```cmd
venv\Scripts\activate
pip install requests
```

### 对话示例

```python
import requests
import json

API_URL = "http://localhost:8899/v1/chat/completions"

response = requests.post(
    API_URL,
    headers={"Content-Type": "application/json"},
    json={
        "messages": [
            {"role": "user", "content": "你好，请介绍一下自己"}
        ],
        "temperature": 0.7,
        "max_tokens": 512
    }
)

result = response.json()
print(result["choices"][0]["message"]["content"])
```

## 常见问题

### Q1: 如何提高响应速度？

**方法**:
1. 减少 `max_tokens` 参数
2. 降低 `temperature` 参数
3. 使用更小的模型（2B）
4. 减少上下文长度

### Q2: 如何处理显存不足？

**方法**:
1. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=4096`
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 使用更小的模型（2B）

### Q3: 如何提高输出质量？

**方法**:
1. 使用 4B 模型
2. 设置合适的温度参数（0.7）
3. 提供清晰的提示词
4. 添加系统提示

### Q4: 支持多模态吗？

**当前版本**: ✅ 支持多模态（图像识别）

**已配置视觉模型**: mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf (644MB)

**使用方法**: 在 OpenAI 兼容 API 中，使用 `image_url` 类型参数上传图片即可进行图像识别和描述。

## 更新日志

### 2026-03-31 - Windows 本地部署版本

**主要更新**:
- 适配 Windows 环境
- 创建启动/停止脚本
- 适配 RTX 3060 6GB GPU
- 优化配置参数
- 添加完整的部署文档

## 支持与反馈

如有问题或建议，请检查：
1. 日志文件: `logs\llama_server.log`
2. 配置文件: `.env`
3. 系统要求

---

**版本**: 1.0.0 (Windows 本地部署版)
**最后更新**: 2026-03-31
**适用系统**: Windows 10/11
**Python 版本**: 3.8+
**GPU**: NVIDIA RTX 3060 6GB (已测试)