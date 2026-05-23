# AGENTS.md

This file provides guidance to Qoder (qoder.com) when working with code in this repository.

## 项目概述

本项目是一个基于 llama.cpp 框架的本地大语言模型部署方案，用于在 Windows 本地运行 Qwen3.5 模型。项目提供完整的模型推理服务、RESTful API 接口和 Web 用户界面，支持多模态（文本+图像理解）能力。

### 主要特性

- 支持多种规模的 Qwen3.5 模型（2B、4B）
- 多模态支持（文本+图像理解）
- GPU 加速（支持 CUDA 12.4）
- 长上下文支持（128K tokens）
- OpenAI 兼容 API
- Windows 本地部署，开箱即用

### 技术栈

- **核心框架**: llama.cpp (C++) - 版本 b8591 (commit 26dac845c)
- **后端 API**: FastAPI (Python 3.11.4+)
- **GPU 加速**: CUDA 12.4
- **配置管理**: Python dotenv (.env 文件)
- **日志**: 文本日志输出到 logs/ 目录

### 硬件环境

- **操作系统**: Windows 10/11 (已测试：Windows 10.0.26200)
- **Python 版本**: 3.11.4
- **GPU**: NVIDIA GeForce RTX 3060 Laptop GPU (6GB VRAM)
- **CUDA 版本**: 12.4

### 当前配置

**使用的模型**：
- 主模型: Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf (4.2GB)
- 视觉模型: mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf (644MB)

**服务配置**：
- llama-server 端口: 8899
- FastAPI 端口: 8001
- 上下文窗口: 128K tokens
- 并发槽位: 1 个
- 批处理大小: 4096
- GPU 层数: 99（全部在 GPU）
- 推理模式: 禁用（提升响应速度）
- Flash Attention: 启用

---

## 项目架构

### 系统架构

本项目采用双层服务架构：

```
┌─────────────────────────────────────────────────────────┐
│                        客户端                             │
│              (浏览器 / API 调用方)                         │
└────────────────────────┬────────────────────────────────┘
                         │
          ┌──────────────┴──────────────┐
          │                             │
    Port 8899                     Port 8001
          │                             │
┌─────────▼─────────┐          ┌────────▼────────┐
│   llama-server    │◄─────────│   FastAPI       │
│   (C++ / CUDA)    │  HTTP    │   (Python)      │
│   模型推理引擎      │          │   API 代理层     │
└───────────────────┘          └─────────────────┘
         │
         ▼
┌───────────────────┐
│   GGUF 模型文件    │
│   (本地磁盘)       │
└───────────────────┘
```

**llama-server** 是核心推理引擎，直接加载 GGUF 格式模型文件并提供 OpenAI 兼容 API。**FastAPI** 是可选的代理层，提供额外的 API 端点和业务逻辑。

### 关键模块

**1. llama-server 服务** (bin/llama-b8591-bin-win-cuda-12.4-x64/)
- 基于 llama.cpp 框架的 C++ 推理引擎
- 支持 CUDA GPU 加速
- 内置 Web UI 和 OpenAI 兼容 API
- 通过命令行参数配置

**2. FastAPI 服务** (api/main.py)
- Python FastAPI 应用，作为 llama-server 的代理
- 提供健康检查、对话完成、直接推理等端点
- 通过 HTTP 转发请求到 llama-server
- 使用 httpx 异步客户端

**3. 配置管理** (.env)
- 所有可配置参数集中在 .env 文件
- 批处理脚本直接硬编码配置（不读取 .env）
- FastAPI 通过 python-dotenv 读取 .env

**4. 启动脚本**
- `start_simple.bat`: 仅启动 llama-server（推荐）
- `start_services.bat`: 启动 llama-server + 可选 FastAPI
- `stop_services.bat`: 停止所有服务
- `download_llama_server.ps1`: 下载 llama-server 二进制

### 数据流

**对话请求流程**:
1. 客户端发送请求到 `POST /v1/chat/completions` (端口 8899)
2. llama-server 接收请求，解析消息格式
3. 模型推理生成响应，返回 JSON
4. 客户端接收响应

**FastAPI 代理流程**:
1. 客户端发送请求到 `POST /api/v1/chat/completions` (端口 8001)
2. FastAPI 接收请求，构建转发 payload
3. 通过 httpx 转发请求到 llama-server (端口 8899)
4. 接收 llama-server 响应，原样返回给客户端

---

## 项目结构

```
Bigmodels/
├── models/                                          # 模型文件目录
│   ├── Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf        # 2B 模型
│   ├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf         # 4B Q8_0 模型（当前使用）
│   ├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf         # 4B BF16 模型
│   └── mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf   # 视觉模型
├── bin/                                             # 可执行文件目录
│   ├── llama-b8591-bin-win-cuda-12.4-x64/
│   │   ├── llama-server.exe                        # llama.cpp HTTP 服务器
│   │   ├── ggml-*.dll                              # 核心库文件
│   │   └── libomp140.x86_64.dll                    # OpenMP 库
│   └── llama-b8595-bin-win-cuda-12.4-x64/          # 新版本（可选）
├── api/                                             # FastAPI 服务代码
│   └── main.py                                     # FastAPI 主程序
├── logs/                                            # 日志文件目录
│   ├── llama_server.log                            # llama-server 日志
│   └── llama_server_error.log                      # 错误日志
├── venv/                                            # Python 虚拟环境
│   ├── Scripts/                                    # Python 可执行文件
│   └── Lib/site-packages/                          # Python 包
├── .env                                             # 环境变量配置文件
├── requirements.txt                                # Python 依赖（严格版本）
├── start_simple.bat                                # 简化启动脚本（推荐新手）
├── start_services.bat                              # 完整启动脚本（包含 FastAPI）
├── stop_services.bat                               # 停止服务脚本
├── download_llama_server.ps1                       # llama-server 下载脚本
├── README.md                                       # 项目主文档
├── README_WINDOWS.md                               # Windows 部署指南
├── QUICK_START.md                                  # 快速开始指南
└── DEPLOYMENT_GUIDE.md                             # 详细部署指南（小白友好）
```

---

## 构建和运行

### 前置要求

**硬件要求**：
- CPU: 支持 SSE4.2 指令集的 x86_64 处理器
- 内存: 最低 8GB（推荐 16GB+）
- GPU: NVIDIA GPU（支持 CUDA，最小 4GB VRAM，推荐 6GB+）
- 存储: 至少 10GB 可用空间

**软件要求**：
- Windows 10/11 64位
- Python 3.8 或更高版本（已测试：3.11.4）
- CUDA 运行时 11.8 或更高版本（已测试：12.4）

### 安装步骤

1. **下载 llama-server.exe**
   ```cmd
   cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
   powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
   ```

2. **下载模型文件**
   - 从 Hugging Face 下载 Qwen3.5 模型
   - 将模型文件放入 `models/` 目录
   - 确保主模型和视觉模型版本匹配

3. **配置环境变量**
   - 编辑 `.env` 文件
   - 设置模型路径、端口等配置

4. **安装 Python 依赖**（如使用 FastAPI）
   ```cmd
   venv\Scripts\activate
   pip install -r requirements.txt
   ```

### 启动服务

#### 方式 1: 简化启动（推荐新手）

```cmd
cmd /c start_simple.bat
```

#### 方式 2: 完整启动（包含 FastAPI）

```cmd
cmd /c start_services.bat
```

### 停止服务

```cmd
cmd /c stop_services.bat
```

### 访问服务

启动成功后，可以访问：

- **llama.cpp API**: http://localhost:8899
- **Web UI**: http://localhost:8899
- **健康检查**: http://localhost:8899/health
- **OpenAI 兼容 API**: http://localhost:8899/v1/chat/completions
- **FastAPI**: http://localhost:8001（如果启动）

### 测试服务

**健康检查**：
```cmd
curl http://localhost:8899/health
```

**对话生成**：
```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

---

## 开发约定

### 代码规范

1. **Python 代码**：
   - 遵循 PEP 8 规范
   - 使用类型提示（Type Hints）
   - 函数和类使用 docstring 文档

2. **批处理脚本**：
   - 使用 UTF-8 编码（`chcp 65001`）
   - 在脚本开头添加注释说明功能
   - 使用相对路径（`%~dp0`）

3. **配置管理**：
   - 使用 `.env` 文件管理环境变量
   - 敏感信息不提交到版本控制
   - 使用相对路径而不是绝对路径

### 启动脚本说明

**start_simple.bat** - 简化启动脚本：
- 直接启动 llama-server
- 不启动 FastAPI
- 适合新手和快速测试
- 配置已针对 RTX 3060 6GB 优化

**start_services.bat** - 完整启动脚本：
- 启动 llama-server
- 可选启动 FastAPI 服务
- 交互式询问用户
- 适合高级用户和完整部署

**关键启动参数**：
- `-m`: 主模型路径
- `--mmproj`: 视觉模型路径（多模态支持）
- `--port`: 服务端口（默认 8899）
- `--ctx-size`: 上下文长度（128K）
- `--n-gpu-layers`: GPU 层数（99 表示全部使用 GPU）
- `--parallel`: 并发槽位（1 表示单会话模式）
- `--reasoning off`: 禁用推理模式（提升速度）
- `--flash-attn`: 启用 Flash Attention

### 配置文件说明

**.env 文件**关键配置：

```env
# 项目路径
PROJECT_ROOT=D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels

# llama.cpp 配置
LLAMA_HOST=0.0.0.0
LLAMA_PORT=8899
LLAMA_DEBUG=false
LLAMA_LOG_LEVEL=INFO

# 模型配置
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
LLAMA_MMPPROJ_PATH=models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 性能配置（针对 RTX 3060 6GB 优化）
LLAMA_CONTEXT_LENGTH=131072
LLAMA_GPU_LAYERS=99
LLAMA_THREADS=16
LLAMA_PARALLEL_SLOTS=1
LLAMA_UBATCH_SIZE=4096
LLAMA_CACHE_TYPE_K=f16
LLAMA_CACHE_TYPE_V=f16
LLAMA_FLASH_ATTN=true
LLAMA_REASONING_MODE=off
```

### 模型选择指南

| 显存大小 | 推荐模型 | VRAM 需求 | 速度 | 精度 | 多模态 |
|---------|---------|-----------|------|------|--------|
| 4GB | Qwen3.5-2B-BF16 | 4-5GB | 快 | 高 | ❌ |
| 6GB | Qwen3.5-4B-Q8_0 | 5-6GB | 中等 | 中等 | ✅ |
| 8GB+ | Qwen3.5-4B-BF16 | 8-9GB | 慢 | 高 | ✅ |

### 性能优化建议

**针对 RTX 3060 6GB**：
- 使用 4B Q8_0 模型（平衡性能和精度）
- 上下文长度设置为 128K（可根据需要调整）
- GPU 层数设置为 99（全部使用 GPU）
- 单会话模式（`--parallel 1`）
- 批处理大小 4096（提升吞吐量）
- 启用 Flash Attention

**如果遇到显存不足**：
1. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=32768`
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 使用更小的模型（2B）

### API 使用

**llama.cpp 原生 API**（端口 8899）：
- 健康检查: `GET /health`
- 对话完成: `POST /v1/chat/completions`
- 文本完成: `POST /completion`
- 模型信息: `GET /models`

**FastAPI API**（端口 8001）：
- 健康检查: `GET /health`
- 对话完成: `POST /api/v1/chat/completions`
- 直接推理: `POST /api/v1/inference`
- 模型状态: `GET /model/status`

### 日志管理

日志文件位置：`logs/` 目录

- `llama_server.log`: llama-server 主日志
- `llama_server_error.log`: 错误日志

**查看日志**：
```cmd
# 查看主日志
type logs\llama_server.log

# 实时查看日志（PowerShell）
Get-Content logs\llama_server.log -Wait
```

### 故障排除

**常见问题**：

1. **llama-server.exe 未找到**
   - 解决方案: 运行 `download_llama_server.ps1`

2. **模型加载失败**
   - 检查模型文件是否存在
   - 确认磁盘空间充足（至少 10GB）

3. **CUDA 错误**
   - 更新 NVIDIA 驱动
   - 减少 GPU 层数或上下文长度
   - 使用更小的模型

4. **端口被占用**
   - 修改 `.env` 文件中的端口配置
   - 停止占用端口的程序

5. **响应速度慢**
   - 减少 `max_tokens` 参数
   - 降低 `temperature` 参数
   - 使用更小的模型

### Python 依赖管理

**requirements.txt** - 严格版本控制：
- fastapi==0.104.1
- uvicorn[standard]==0.24.0
- httpx==0.25.2
- requests==2.32.5
- pydantic==2.5.0
- pydantic-settings==2.1.0
- python-dotenv==1.0.0
- python-json-logger==2.0.7
- psutil==5.9.6

### 测试规范

- 启动服务后，先测试健康检查
- 测试对话生成功能
- 验证多模态功能（如使用）
- 检查日志文件是否有错误
- 使用不同参数测试性能

---

## 常用命令速查

### 服务管理

```cmd
# 启动服务（简化）
cmd /c start_simple.bat

# 启动服务（完整）
cmd /c start_services.bat

# 停止服务
cmd /c stop_services.bat

# 查看日志
type logs\llama_server.log

# 检查进程
tasklist | findstr llama-server

# 检查端口
netstat -ano | findstr :8899

# 查看 GPU 使用情况
nvidia-smi
```

### API 测试

```cmd
# 健康检查
curl http://localhost:8899/health

# 对话生成
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"

# FastAPI 健康检查
curl http://localhost:8001/health
```

### Python 环境

```cmd
# 激活虚拟环境
venv\Scripts\activate

# 安装依赖
pip install -r requirements.txt

# 升级 pip
python -m pip install --upgrade pip
```

---

## 性能参考

**预期性能（RTX 3060 6GB + 4B Q8_0）**：
- Prompt 处理速度: 约 110-120 tokens/秒
- 生成速度: 约 25-30 tokens/秒
- 13K tokens 请求: 约 8-10 秒（prompt）+ 5-10 秒（生成）
- GPU 利用率: 99%
- 内存使用: 约 9GB（包括共享内存）

---

## 注意事项

1. **编码问题**：批处理脚本使用 UTF-8 编码，在 cmd 中运行时使用 `cmd /c` 避免编码问题
2. **路径问题**：所有路径使用相对路径，避免硬编码绝对路径
3. **端口占用**：确保 8899 和 8001 端口未被占用
4. **显存管理**：根据显卡显存调整模型和配置
5. **日志管理**：定期清理日志文件，避免占用过多磁盘空间
6. **模型兼容性**：主模型和视觉模型必须版本匹配
7. **网络访问**：服务默认绑定到 0.0.0.0，可通过局域网访问
8. **配置同步**：.env 文件配置仅供参考，实际启动脚本使用硬编码值

---

## 相关资源

- **llama.cpp 官方文档**: https://github.com/ggerganov/llama.cpp

- **Qwen 模型**: https://huggingface.co/Qwen

- **CUDA 下载**: https://developer.nvidia.com/cuda-downloads

- **项目文档**:
  - README.md - 项目主文档
  - README_WINDOWS.md - Windows 部署指南
  - QUICK_START.md - 快速开始指南
  - DEPLOYMENT_GUIDE.md - 详细部署指南

     📦 开源前做了什么
     │ 步骤 │ 操作                      │ 目的                   │
     │ 1    │ 创建 linux/ 目录          │ 适配 Ubuntu/Linux 系统 │
     │ 2    │ 创建 .gitignore           │ 排除不需要提交的文件   │
     │ 3    │ 创建 .env.example         │ 给用户配置模板         │
     │ 4    │ 创建 LICENSE              │ MIT 开源协议           │
     │ 5    │ 删除 logs/、nul、*.zip 等 │ 清理敏感和临时文件     │
     │ 6    │ git init                  │ 初始化本地 Git 仓库    │
     │ 7    │ git add . + git commit    │ 提交所有文件           │

     🚫 不会被提交的文件（已排除）
     │ 文件/目录         │ 原因                      │
     │ bin/              │ 二进制文件，用户自行下载  │
     │ models/           │ 模型文件太大（几个 GB）   │
     │ logs/             │ 包含个人路径，已删除      │
     │ .env              │ 包含个人绝对路径          │
     │ venv/             │ Python 虚拟环境，平台特定 │
     │ nul、*.zip、*.whl │ 临时文件，已删除          │

     ✅ 会被提交的文件
     │ 文件/目录        │ 说明             │
     │ .gitignore       │ Git 排除规则     │
     │ .env.example     │ 配置模板         │
     │ LICENSE          │ MIT 协议         │
     │ README.md        │ 项目说明         │
     │ api/main.py      │ FastAPI 代码     │
     │ linux/           │ Ubuntu 启动脚本  │
     │ *.bat            │ Windows 启动脚本 │
     │ *.ps1            │ Windows 下载脚本 │
     │ *.md             │ 文档             │
     │ requirements.txt │ Python 依赖      │

---

**版本**: 1.1.0 (Windows 本地部署版)
**最后更新**: 2026-04-22
**适用系统**: Windows 10/11
**Python 版本**: 3.8+
**GPU**: NVIDIA RTX 3060 6GB (已测试)
**llama.cpp 版本**: b8591 (commit 26dac845c)