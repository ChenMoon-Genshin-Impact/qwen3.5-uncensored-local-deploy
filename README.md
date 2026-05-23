# llama.cpp Qwen3.5 Windows 本地部署

基于 llama.cpp 框架在 Windows 本地运行 Qwen3.5 模型的完整部署方案，支持多模态（文本+图像）理解能力。

## 项目简介

本项目提供了一个完整的 llama.cpp 框架环境，用于在 Windows 本地运行 Qwen3.5 模型。项目支持 2B、4B 等多种规模的模型，提供完整的模型推理服务、RESTful API 接口和 Web 用户界面。

## 当前配置

**运行环境**：
- **操作系统**: Windows 10/11
- **Python 版本**: 3.11.4
- **GPU**: NVIDIA GeForce RTX 3060 Laptop GPU (6GB VRAM)
- **CUDA 版本**: 12.4
- **llama.cpp 版本**: b8591 (commit 26dac845c)

**当前使用的模型**：
- **主模型**: Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf (4.2GB)
- **视觉模型**: mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf (644MB)

**服务配置**：
- **llama-server 端口**: 8899
- **上下文窗口**: 64K tokens
- **并发槽位**: 1个
- **批处理大小**: 8192
- **GPU 层数**: 33/33（全部在 GPU）
- **推理模式**: 禁用（提升响应速度）

## 当前运行配置（优化版）

**当前运行配置**：
- **上下文窗口**: 128K tokens（长文本支持，适合处理长文档和代码）
- **并发槽位**: 1个（单会话模式，确保稳定性）
- **批处理大小**: 4096（优化平衡性能和显存占用）
- **GPU 层数**: 33/33（全部在 GPU）
- **推理模式**: 禁用（提升响应速度）
- **Flash Attention**: 启用（加速推理）

**性能特点**：
- ✅ 支持超长上下文（128K），适合长文档分析
- ✅ Flash Attention 加速推理速度
- ✅ 批处理优化，平衡显存和性能
- ✅ Context Shift 自动清理上下文

**适用场景**：
- 长文档分析和处理
- 代码理解和生成
- 多轮对话（保留更多历史上下文）
- 需要大上下文的应用

## 特性

- ✅ 支持 2B/4B 多种规模模型
- ✅ 多模态支持（文本+图像理解）
- ✅ llama.cpp 框架集成（b8591 版本）
- ✅ GPU 加速（RTX 3060 6GB）
- ✅ 长上下文支持（64K tokens）
- ✅ 推理模式控制（支持启用/禁用推理过程）
- ✅ 上下文自动清理（context-shift）
- ✅ 启动加速（no-warmup）
- ✅ 性能优化（批处理大小 8192）

## 快速开始

### 前置要求

**硬件要求**：
- **CPU**: 支持 SSE4.2 指令集的 x86_64 处理器
- **内存**: 最低 8GB（推荐 16GB+）
- **GPU**: NVIDIA GPU（支持 CUDA）
  - 已测试：NVIDIA GeForce RTX 3060 Laptop GPU (6GB VRAM)
  - 最小要求：4GB VRAM
- **存储**: 至少 10GB 可用空间（取决于选择的模型）

**软件要求**：
- **操作系统**: Windows 10/11
- **Python**: 3.8 或更高版本
  - 当前版本：Python 3.8.6
- **CUDA 运行时**: 12.4 或更高版本
  - 下载地址：https://developer.nvidia.com/cuda-downloads
- **网络**: 稳定的互联网连接（用于下载依赖）

### 安装步骤

#### 步骤 1: 下载 llama-server.exe

**自动下载（推荐）**：
```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

**手动下载**：
1. 访问 llama.cpp GitHub releases: https://github.com/ggerganov/llama.cpp/releases
2. 下载 `llama-b8591-bin-win-cuda-12.4-x64.zip`（或最新版本）
3. 解压 ZIP 文件
4. 将 `bin/llama-server.exe` 复制到 `Bigmodels\bin\llama-b8591-bin-win-cuda-12.4-x64\` 目录

#### 步骤 2: 配置模型

编辑 `.env` 文件，选择要使用的模型：

```env
# 使用 4B Q8_0 模型（推荐，适合 6GB VRAM）
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf

# 使用 4B BF16 模型（精度更高，但需要更多显存）
# LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 使用 2B BF16 模型（更快，适合资源受限）
# LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

#### 步骤 3: 启动服务

```cmd
start_simple.bat
```

等待 30-60 秒让模型加载完成。

#### 步骤 4: 访问服务

启动成功后，你可以访问：

- **Web UI**: http://localhost:8899
- **健康检查**: http://localhost:8899/health
- **OpenAI 兼容 API**: http://localhost:8899/v1/chat/completions

### 测试 API

#### 健康检查

```cmd
curl http://localhost:8899/health
```

预期响应：
```json
{"status":"ok"}
```

#### 对话生成

```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

### 停止服务

```cmd
stop_services.bat
```

## 脚本说明

本项目提供了多个批处理脚本（.bat 文件），用于简化部署和管理流程。

### 脚本列表

| 脚本名称 | 用途 | 适用场景 |
|---------|------|---------|
| `start_simple.bat` | 简化启动（llama-server） | 新手、快速测试 |
| `start_services.bat` | 完整启动（llama-server + FastAPI） | 高级用户、完整部署 |
| `stop_services.bat` | 停止所有服务 | 停止服务 |
| `download_llama_server.ps1` | 下载 llama-server.exe | 首次部署 |

### 启动脚本对比

| 特性 | start_simple.bat | start_services.bat |
|------|-------------------|-------------------|
| 启动 llama-server | ✅ | ✅ |
| 启动 FastAPI | ❌ | ✅（可选） |
| 交互式询问 | ❌ | ✅ |
| 多模态支持 | ✅ | ✅ |
| 适用用户 | 新手 | 高级用户 |

### 脚本详细说明

#### 1. start_simple.bat - 简化启动脚本

**启动参数**：

| 参数 | 值 | 说明 |
|------|-----|------|
| `-m` | `models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf` | 主模型 |
| `--mmproj` | `models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf` | 视觉模型 |
| `--port` | `8899` | 服务端口 |
| `--ctx-size` | `65536` | 上下文长度（64K） |
| `--n-gpu-layers` | `99` | GPU 层数 |
| `--parallel` | `1` | 并发槽位（单会话） |
| `--ubatch-size` | `8192` | 批处理大小 |
| `--cache-type-k/v` | `f16` | KV Cache 类型 |
| `--reasoning` | `off` | 推理模式（禁用） |
| `--context-shift` | 启用 | 上下文自动清理 |

**运行方式**：
```cmd
cmd /c start_simple.bat
```

#### 2. start_services.bat - 完整启动脚本

**额外功能**：
- 询问是否启动 FastAPI 服务
- FastAPI 端口：8001
- 提供额外的 API 接口

**运行方式**：
```cmd
cmd /c start_services.bat
```

**交互式提示**：
```
Start FastAPI service? (Y/N): 
```

#### 3. stop_services.bat - 停止脚本

**功能**：
- 停止 llama-server
- 停止 FastAPI 服务

**运行方式**：
```cmd
cmd /c stop_services.bat
```

### 脚本使用建议

**新手用户**：
```cmd
# 启动服务
start_simple.bat

# 停止服务
stop_services.bat
```

**高级用户**：
```cmd
# 启动完整服务（包括 FastAPI）
start_services.bat

# 停止服务
stop_services.bat
```

### 脚本故障排除

**问题：脚本无法运行**

```cmd
# 切换到正确目录
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels

# 使用 cmd 运行
cmd /c start_simple.bat
```

**问题：服务启动失败**

```cmd
# 查看日志
type logs\llama_server.log

# 检查进程
tasklist | findstr llama-server

# 检查端口
netstat -ano | findstr :8899
```

详细的脚本说明和参数解释，请参考 [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) 中的"脚本说明"章节。

## 项目结构

```
Bigmodels/
├── models/                                            # 模型文件
│   ├── Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf        # 2B BF16 模型
│   ├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf         # 4B Q8_0 模型（当前使用）
│   ├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf         # 4B BF16 模型
│   └── mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf   # 4B 视觉模型
├── bin/                                               # 可执行文件
│   └── llama-b8591-bin-win-cuda-12.4-x64/
│       └── llama-server.exe                           # llama.cpp HTTP 服务器
├── api/                                               # FastAPI 服务代码（可选）
│   └── main.py
├── logs/                                              # 日志文件
│   ├── llama_server.log
│   └── llama_server_error.log
├── venv/                                              # Python 虚拟环境（可选）
├── .env                                               # 环境变量配置
├── requirements.txt                                   # Python 依赖（可选）
├── start_simple.bat                                   # 简化启动脚本
├── stop_services.bat                                  # 停止脚本
├── download_llama_server.ps1                          # 下载脚本
└── README.md                                          # 本文档
```

## 模型对比

| 模型 | 大小 | VRAM 需求 | 速度 | 精度 | 推荐场景 |
|------|------|-----------|------|------|----------|
| Qwen3.5-2B-BF16 | ~4GB | 4-5GB | 快 | 高 | 快速测试、资源受限 |
| Qwen3.5-4B-Q8_0 | ~4.2GB | 5-6GB | 中等 | 中等 | 日常使用、平衡性能 |
| Qwen3.5-4B-BF16 | ~7.8GB | 8-9GB | 慢 | 高 | 高精度要求 |

**推荐**: 对于 RTX 3060 6GB，使用 4B-Q8_0 模型

## 性能配置

### 针对 RTX 3060 6GB 的优化配置

```env
# 上下文长度（根据显存调整）
LLAMA_CONTEXT_LENGTH=65536      # 64K tokens

# GPU 层数（全部使用 GPU）
LLAMA_GPU_LAYERS=99            # 33/33 层

# CPU 线程数
LLAMA_THREADS=16               # 16 线程

# 并发会话数（单会话模式，最大性能）
LLAMA_PARALLEL_SLOTS=1         # 1 个槽位

# 批处理大小（提升吞吐量）
LLAMA_UBATCH_SIZE=8192         # 8192

# KV Cache 类型（优化缓存）
LLAMA_CACHE_TYPE_K=f16
LLAMA_CACHE_TYPE_V=f16

# 推理模式（禁用推理，提升速度）
LLAMA_REASONING_MODE=off
```

### 性能优化效果

- **生成速度**: 约 25-30 tokens/秒
- **Prompt 处理速度**: 约 110-120 tokens/秒
- **GPU 利用率**: 99%
- **内存使用**: 约 9GB（包括共享内存）

### 如果遇到显存不足

**方法 1：减少上下文长度**
```env
LLAMA_CONTEXT_LENGTH=32768      # 从 64K 减少到 32K
```

**方法 2：减少 GPU 层数**
```env
LLAMA_GPU_LAYERS=50            # 从 99 减少到 50
```

**方法 3：使用更小的模型**
```env
LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

## 配置说明

### 环境变量配置（.env）

| 参数 | 说明 | 默认值 | 推荐值 |
|------|------|--------|--------|
| LLAMA_HOST | 绑定地址 | 0.0.0.0 | 0.0.0.0 |
| LLAMA_PORT | 服务端口 | 8899 | 8899 |
| LLAMA_MODEL_PATH | 模型路径 | - | models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf |
| LLAMA_MMPPROJ_PATH | 视觉模型路径 | - | models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf |
| LLAMA_CONTEXT_LENGTH | 上下文长度 | 65536 | 65536 |
| LLAMA_GPU_LAYERS | GPU 层数 | 99 | 99 |
| LLAMA_THREADS | CPU 线程数 | 16 | 16 |
| LLAMA_PARALLEL_SLOTS | 并发槽位 | 1 | 1 |
| LLAMA_UBATCH_SIZE | 批处理大小 | 8192 | 8192 |
| LLAMA_CACHE_TYPE_K | KV Cache K 类型 | f16 | f16 |
| LLAMA_CACHE_TYPE_V | KV Cache V 类型 | f16 | f16 |
| LLAMA_REASONING_MODE | 推理模式 | off | off |

### 启动参数说明

启动脚本会自动根据 `.env` 文件构建命令行参数：

```bash
llama-server.exe
  -m models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
  --mmproj models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
  --host 0.0.0.0
  --port 8899
  --ctx-size 65536
  --n-gpu-layers 99
  --threads 16
  --parallel 1
  -b 8192
  --cache-type-k f16
  --cache-type-v f16
  --context-shift
  --no-warmup
  --reasoning off
```

## API 使用

### llama.cpp 原生 API

#### 健康检查

```cmd
curl http://localhost:8899/health
```

#### 对话生成

```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

#### 文本生成

```cmd
curl -X POST http://localhost:8899/completion ^
  -H "Content-Type: application/json" ^
  -d "{\"prompt\": \"你好\", \"n_predict\": 100, \"temperature\": 0.7}"
```

#### 多模态（图像+文本）

```cmd
# 将图片转为 base64
base64 -w 0 image.png > image_base64.txt
IMAGE_DATA=$(cat image_base64.txt)

# 调用多模态 API
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": [{\"type\": \"text\", \"text\": \"这张图片描述了什么？\"}, {\"type\": \"image_url\", \"image_url\": {\"url\": \"data:image/png;base64,$IMAGE_DATA\"}}]}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

### Python 示例

#### 安装依赖

```cmd
pip install requests
```

#### 对话示例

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

#### 多模态示例

```python
import requests
import json
import base64

API_URL = "http://localhost:8899/v1/chat/completions"

# 读取图片并转为 base64
with open("image.png", "rb") as f:
    image_data = base64.b64encode(f.read()).decode('utf-8')

response = requests.post(
    API_URL,
    headers={"Content-Type": "application/json"},
    json={
        "messages": [
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": "这张图片描述了什么？"},
                    {"type": "image_url", "image_url": {"url": f"data:image/png;base64,{image_data}"}}
                ]
            }
        ],
        "temperature": 0.7,
        "max_tokens": 512
    }
)

result = response.json()
print(result["choices"][0]["message"]["content"])
```

## 故障排除

### 问题 1: llama-server.exe 未找到

**错误信息**:
```
错误: 未找到 llama-server.exe
```

**解决方案**:
```cmd
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

### 问题 2: 模型加载失败

**错误信息**:
```
error: model file not found
```

**检查项**:
1. 模型文件是否存在
2. 磁盘空间是否充足
3. 内存是否足够

**解决方案**:
- 检查 `models/` 目录下是否有对应的模型文件
- 确保至少有 10GB 可用磁盘空间
- 确保至少有 8GB 可用内存

### 问题 3: CUDA 错误

**错误信息**:
```
error: CUDA out of memory
```

**解决方案**:
1. 更新 NVIDIA 驱动
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=32768`
4. 使用更小的模型（2B）

### 问题 4: 响应速度慢

**优化方案**:
1. 减少 `max_tokens` 参数
2. 降低 `temperature` 参数
3. 使用更小的模型（2B）
4. 减少上下文长度

### 问题 5: 端口被占用

**错误信息**:
```
error: bind() failed: address already in use
```

**解决方案**:
1. 修改 `.env` 文件中的端口配置
2. 或停止占用端口的程序

### 问题 6: GPU 无法识别

**错误信息**:
```
error: no devices with dedicated memory found
```

**解决方案**:
1. 检查 CUDA 是否正确安装
2. 检查 NVIDIA 驱动是否正确安装
3. 重新安装 CUDA 运行时

### 问题 7: 多模态功能不可用

**错误信息**:
```
error: failed to load multimodal model
```

**解决方案**:
1. 检查视觉模型文件是否存在
2. 检查启动参数中是否包含 `--mmproj`
3. 确保视觉模型与主模型版本匹配

## 查看日志

### 实时查看日志

```cmd
# 查看主日志
type logs\llama_server.log

# 查看错误日志
type logs\llama_server_error.log

# 或使用 PowerShell
Get-Content logs\llama_server.log -Wait
```

### 检查 GPU 使用情况

```cmd
nvidia-smi
```

### 检查进程

```cmd
tasklist | findstr llama-server
```

### 检查端口

```cmd
netstat -ano | findstr :8899
```

## 性能监控

### 查看性能统计

性能统计信息会输出到日志中，包括：

- **prompt eval time**: 提示处理时间（毫秒）
- **eval time**: 生成时间（毫秒）
- **tokens per second**: 每秒生成的 token 数

### 预期性能

对于 4B Q8_0 模型：
- **Prompt 处理速度**: 约 110-120 tokens/秒
- **生成速度**: 约 25-30 tokens/秒
- **13K tokens 请求**: 约 8-10 秒（prompt）+ 5-10 秒（生成）

## 常见问题

### Q1: 如何提高响应速度？

**方法**:
1. 减少 `max_tokens` 参数
2. 降低 `temperature` 参数
3. 使用更小的模型（2B）
4. 减少上下文长度

### Q2: 如何处理显存不足？

**方法**:
1. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=32768`
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 使用更小的模型（2B）

### Q3: 如何提高输出质量？

**方法**:
1. 使用 4B BF16 模型（如果显存充足）
2. 设置合适的温度参数（0.7）
3. 提供清晰的提示词
4. 添加系统提示

### Q4: 支持多模态吗？

**回答**: ✅ 支持

本项目已配置多模态功能，支持图像识别、图像描述、视觉问答等。需要确保视觉模型文件正确配置。

### Q5: 如何切换模型？

**方法**:
1. 编辑 `.env` 文件，修改 `LLAMA_MODEL_PATH` 参数
2. 停止服务: `stop_services.bat`
3. 重新启动: `start_simple.bat`

### Q6: 支持远程访问吗？

**回答**: ✅ 支持

服务默认绑定到 `0.0.0.0`，可以通过局域网访问。访问地址为：`http://你的IP:8899`

### Q7: 如何配置 OpenClaw？

**推荐配置**:
```json
{
  "contextWindow": 32768,
  "maxTokens": 1024
}
```

这样可以避免请求超过 64K 上下文窗口。

## 更多文档

- **DEPLOYMENT_GUIDE.md** - 详细部署指南（小白友好）
- **README_WINDOWS.md** - Windows 本地部署指南
- **QUICK_START.md** - 快速开始指南

## 外部资源

- **llama.cpp 官方文档**: https://github.com/ggerganov/llama.cpp
- **Qwen 模型**: https://huggingface.co/Qwen
- **CUDA 下载**: https://developer.nvidia.com/cuda-downloads

## 许可证

本项目遵循 Apache 2.0 许可证。详见 llama.cpp 项目许可证。

## 贡献

欢迎提交 Issue 和 Pull Request 来改进本项目。

## 支持

如有问题，请检查：
1. 日志文件: `logs\llama_server.log`
2. 配置文件: `.env`
3. 故障排除章节

---

**版本**: 1.0.0 (Windows 本地部署版)
**最后更新**: 2026-04-01
**适用系统**: Windows 10/11
**Python 版本**: 3.8+
**GPU**: NVIDIA RTX 3060 6GB (已测试)
**llama.cpp 版本**: b8591 (commit 26dac845c)