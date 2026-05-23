# llama.cpp Qwen3.5 Windows 快速部署指南

本指南帮助你快速在 Windows 本地部署 llama.cpp Qwen3.5 模型。

## 系统要求

**你的配置**：
- ✅ Python 3.11.4
- ✅ NVIDIA GeForce RTX 3060 Laptop GPU (6GB VRAM)
- ✅ CUDA 12.4 运行时

## 当前配置

**运行环境**：
- **llama.cpp 版本**: b8591 (commit 26dac845c)
- **主模型**: Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf (4.2GB)
- **视觉模型**: mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf (644MB)

**服务配置**：
- **上下文窗口**: 64K tokens
- **并发槽位**: 1个
- **批处理大小**: 8192
- **推理模式**: 禁用

## 快速开始（4 步完成）

### 步骤 1: 下载 llama-server.exe

**自动下载（推荐）**：
```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

**手动下载**：
1. 访问: https://github.com/ggerganov/llama.cpp/releases
2. 下载 `llama-b8591-bin-win-cuda-12.4-x64.zip`
3. 解压并将所有文件复制到 `Bigmodels\bin\llama-b8591-bin-win-cuda-12.4-x64\` 目录

### 步骤 2: 确认模型文件

检查 `models/` 目录下是否有以下文件：
- ✅ Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
- ✅ mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

如果没有，请从 Hugging Face 或其他来源下载模型文件。

### 步骤 3: 确认配置

编辑 `.env` 文件，确认以下配置：

```env
# 主模型
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf

# 视觉模型
LLAMA_MMPPROJ_PATH=models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 上下文长度
LLAMA_CONTEXT_LENGTH=65536

# GPU 层数
LLAMA_GPU_LAYERS=99

# CPU 线程数
LLAMA_THREADS=16

# 并发槽位
LLAMA_PARALLEL_SLOTS=1

# 批处理大小
LLAMA_UBATCH_SIZE=8192

# KV Cache
LLAMA_CACHE_TYPE_K=f16
LLAMA_CACHE_TYPE_V=f16

# 推理模式
LLAMA_REASONING_MODE=off
```

### 步骤 4: 启动服务

运行启动脚本：

```cmd
start_simple.bat
```

等待 30-60 秒让模型加载完成。

## 访问服务

启动成功后，你可以访问：

- **Web UI**: http://localhost:8899
- **健康检查**: http://localhost:8899/health
- **OpenAI 兼容 API**: http://localhost:8899/v1/chat/completions

## 测试 API

### 健康检查

```cmd
curl http://localhost:8899/health
```

预期输出：
```json
{"status":"ok"}
```

### 对话生成

```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

### 多模态（图像识别）

1. 准备一张图片文件
2. 使用 PowerShell 转换为 base64：
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("image.png")) | Out-File -Encoding ascii image_base64.txt
$IMAGE_DATA = Get-Content image_base64.txt -Raw
curl -X POST http://localhost:8899/v1/chat/completions -H "Content-Type: application/json" -d "{\`"messages\`": [{\`"role\`": \`"user\`", \`"content\`": [{\`"type\`": \`"text\`", \`"text\`": \`"这张图片描述了什么？\`"}, {\`"type\`": \`"image_url\`", \`"image_url\`": {\`"url\`": \`"data:image/png;base64,$IMAGE_DATA\`"}}]}], \`"temperature\`": 0.7, \`"max_tokens\`": 512}"
```

## 停止服务

```cmd
stop_services.bat
```

## 脚本说明

### 可用的脚本

| 脚本名称 | 用途 | 适用场景 |
|---------|------|---------|
| `start_simple.bat` | 简化启动（llama-server） | 新手、快速测试 |
| `start_services.bat` | 完整启动（llama-server + FastAPI） | 高级用户、完整部署 |
| `stop_services.bat` | 停止所有服务 | 停止服务 |

### 启动脚本对比

| 特性 | start_simple.bat | start_services.bat |
|------|-------------------|-------------------|
| 启动 llama-server | ✅ | ✅ |
| 启动 FastAPI | ❌ | ✅（可选） |
| 交互式询问 | ❌ | ✅ |
| 多模态支持 | ✅ | ✅ |

### 启动参数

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

### 运行方式

```cmd
# 使用 cmd 运行（推荐）
cmd /c start_simple.bat

# 直接运行（可能遇到编码问题）
start_simple.bat
```

### 故障排除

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
```

详细的脚本说明和参数解释，请参考 [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) 中的"脚本说明"章节。

## 配置说明

### 针对 RTX 3060 6GB 的优化配置

```env
LLAMA_CONTEXT_LENGTH=65536      # 64K tokens
LLAMA_GPU_LAYERS=99            # 33/33 层
LLAMA_THREADS=16               # 16 线程
LLAMA_PARALLEL_SLOTS=1         # 1 个槽位
LLAMA_UBATCH_SIZE=8192         # 8192
LLAMA_CACHE_TYPE_K=f16         # F16 优化
LLAMA_CACHE_TYPE_V=f16         # F16 优化
LLAMA_REASONING_MODE=off       # 禁用推理
```

### 当前运行配置（优化版 - 128K 上下文）

当前使用的是优化配置，提供超长上下文支持：

```env
LLAMA_CONTEXT_LENGTH=131072     # 128K tokens（长文本支持）
LLAMA_GPU_LAYERS=99            # 33/33 层
LLAMA_THREADS=16               # 16 线程
LLAMA_PARALLEL_SLOTS=1         # 1 个槽位
LLAMA_UBATCH_SIZE=4096         # 4096（平衡性能和显存）
LLAMA_CACHE_TYPE_K=f16         # F16 优化
LLAMA_CACHE_TYPE_V=f16         # F16 优化
LLAMA_REASONING_MODE=off       # 禁用推理
LLAMA_FLASH_ATTN=true          # Flash Attention 加速
```

**优化特点**：
- ✅ 128K 超长上下文，适合长文档处理
- ✅ Flash Attention 加速推理
- ✅ 平衡显存占用和性能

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

## 性能参考

**预期性能（RTX 3060 6GB + 4B Q8_0）**：
- **Prompt 处理速度**: 约 110-120 tokens/秒
- **生成速度**: 约 25-30 tokens/秒
- **13K tokens 请求**: 约 8-10 秒（prompt）+ 5-10 秒（生成）

## 项目结构

```
Bigmodels/
├── models/                                         # 模型文件
│   ├── Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
│   ├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf         # 当前使用
│   ├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
│   └── mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf   # 视觉模型
├── bin/                                            # 可执行文件
│   └── llama-b8591-bin-win-cuda-12.4-x64/
│       └── llama-server.exe                        # llama.cpp HTTP 服务器
├── logs/                                           # 日志文件
│   ├── llama_server.log
│   └── llama_server_error.log
├── .env                                            # 环境变量配置
├── README.md                                       # 项目主文档
├── DEPLOYMENT_GUIDE.md                             # 详细部署指南
├── README_WINDOWS.md                               # Windows 部署指南
├── QUICK_START.md                                  # 本文档
├── start_simple.bat                                # 简化启动脚本
├── stop_services.bat                               # 停止脚本
└── download_llama_server.ps1                       # 下载脚本
```

## Python 示例

### 安装 requests

```cmd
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
1. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=32768`
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 使用更小的模型（2B）

### Q3: llama-server.exe 未找到？

**解决方案**：
```cmd
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

### Q4: 支持多模态吗？

**回答**: ✅ 支持

当前配置已包含视觉模型，支持图像识别、图像描述、视觉问答等功能。

### Q5: 如何配置 OpenClaw？

**推荐配置**:
```json
{
  "contextWindow": 32768,
  "maxTokens": 1024
}
```

这样可以避免请求超过 64K 上下文窗口。

## 更多信息

- **DEPLOYMENT_GUIDE.md** - 详细部署指南（小白友好）
- **README.md** - 项目主文档
- llama.cpp 官方文档: https://github.com/ggerganov/llama.cpp

---

**版本**: 1.0.0 (Windows 快速部署版)
**最后更新**: 2026-04-01
**适用系统**: Windows 10/11
**GPU**: NVIDIA RTX 3060 6GB (已测试)
**llama.cpp 版本**: b8591 (commit 26dac845c)

## Python 示例

### 安装 requests

```cmd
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

**方法**：
1. 减少 `max_tokens` 参数
2. 降低 `temperature` 参数
3. 使用 2B 模型
4. 减少上下文长度

### Q2: 如何处理显存不足？

**方法**：
1. 减少上下文长度: `LLAMA_CONTEXT_LENGTH=4096`
2. 减少 GPU 层数: `LLAMA_GPU_LAYERS=50`
3. 使用 2B 模型

### Q3: llama-server.exe 未找到？

**解决方案**：
```cmd
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

## 更多信息

- llama.cpp 官方文档: https://github.com/ggerganov/llama.cpp
- 项目文档目录: `Bigmodels/`

---

**版本**: 1.0.0 (Windows 简化部署版)
**最后更新**: 2026-03-31
**适用系统**: Windows 10/11
**GPU**: NVIDIA RTX 3060 6GB (已测试)