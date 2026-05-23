# 性能优化指南

## 当前性能问题

模型输出 tokens/秒 数值过低的主要原因：

### 1. 上下文窗口过大 (128K)
- **问题**: 128K 上下文占用大量显存，导致推理速度下降
- **影响**: 对于 RTX 3060 6GB，128K 上下文会占用约 3-4GB 显存用于 KV Cache
- **解决**: 减少到 32K 或 16K

### 2. 批处理大小过大 (4096)
- **问题**: 批处理太大会增加显存压力和计算延迟
- **影响**: 响应延迟增加，tokens/秒 下降
- **解决**: 减少到 512 或 256

### 3. 视觉模型占用显存
- **问题**: mmproj 模型占用约 644MB 额外显存
- **影响**: 减少可用显存用于推理
- **解决**: 如果不需要多模态功能，可以移除 `--mmproj` 参数

## 优化方案

### 方案 1: 速度优先（推荐）

**适用场景**: 日常对话、代码生成、快速响应

**配置**:
```batch
LLAMA_CONTEXT_LENGTH=32768        # 32K 上下文（足够大多数场景）
LLAMA_UBATCH_SIZE=512             # 减小批处理提升响应速度
LLAMA_FLASH_ATTN=true             # 启用 Flash Attention
LLAMA_GPU_LAYERS=99               # 全部使用 GPU
LLAMA_CACHE_TYPE_K=f16            # f16 缓存类型
LLAMA_CACHE_TYPE_V=f16
```

**预期性能**: 40-50 tokens/秒

### 方案 2: 极速模式（不需要多模态）

**适用场景**: 纯文本对话，追求最高速度

**配置**:
```batch
# 移除视觉模型
# --mmproj 参数不添加

LLAMA_CONTEXT_LENGTH=16384        # 16K 上下文
LLAMA_UBATCH_SIZE=256             # 更小的批处理
LLAMA_FLASH_ATTN=true
LLAMA_GPU_LAYERS=99
```

**预期性能**: 50-60+ tokens/秒

### 方案 3: 平衡模式（保留长上下文）

**适用场景**: 需要较长上下文但可以接受稍低速度

**配置**:
```batch
LLAMA_CONTEXT_LENGTH=65536        # 64K 上下文
LLAMA_UBATCH_SIZE=1024            # 中等批处理
LLAMA_FLASH_ATTN=true
LLAMA_GPU_LAYERS=99
```

**预期性能**: 30-40 tokens/秒

## 使用优化后的启动脚本

我已经创建了 `start_performance.bat` 脚本，使用方案 1 的配置：

```cmd
cmd /c start_performance.bat
```

## 手动调整配置

如果你想自己调整，可以编辑 `start_simple.bat` 或创建新的启动脚本，修改这些参数：

### 关键参数说明

| 参数 | 说明 | 当前值 | 推荐值（速度） | 影响 |
|------|------|--------|---------------|------|
| `--ctx-size` | 上下文长度 | 131072 | 32768 | 减少 75% 显存占用 |
| `--ubatch-size` | 批处理大小 | 4096 | 512 | 减少延迟，提升响应速度 |
| `--flash-attn` | Flash Attention | true | true | 加速 10-20% |
| `--n-gpu-layers` | GPU 层数 | 99 | 99 | 保持全部在 GPU |
| `--threads` | CPU 线程 | 16 | 16 | 匹配物理核心 |

## 性能监控

### 查看实时 tokens/秒

在 API 响应中会包含性能统计：

```json
{
  "timings": {
    "prompt_n": 100,
    "prompt_ms": 850,
    "prompt_per_second": 117.6,
    "predicted_n": 500,
    "predicted_ms": 12500,
    "predicted_per_second": 40.0
  }
}
```

关注 `predicted_per_second` - 这就是输出 tokens/秒。

### 使用 nvidia-smi 监控

```cmd
# 实时查看 GPU 使用情况
nvidia-smi -l 1

# 查看显存使用
nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv
```

## 常见问题

### Q: 为什么 tokens/秒 还是很低？

**检查项**:
1. 确认使用的是优化后的配置
2. 检查 GPU 利用率: `nvidia-smi`
3. 查看日志是否有错误: `type logs\llama_server.log`
4. 确认没有其他程序占用 GPU

### Q: 减少上下文会影响对话质量吗？

**回答**: 
- 32K 上下文 = 约 24000 个中文字符
- 对于大多数对话场景已经足够
- 如果需要处理长文档，可以临时增加到 64K

### Q: 可以同时运行多个请求吗？

**回答**:
- 当前配置为单会话模式 (--parallel 1)
- RTX 3060 6GB 不建议增加并发
- 多并发会降低每个请求的速度

## 进一步优化建议

### 1. 使用更小的模型
如果速度仍然不够，可以考虑：
```batch
# 使用 2B 模型
MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

**预期性能**: 60-80 tokens/秒（但质量略有下降）

### 2. 关闭日志输出
减少 I/O 开销：
```batch
# 启动时不输出日志到文件
start "llama-server" /MIN cmd /c "%LLAMA_CMD%"
```

### 3. 使用 llama.cpp 更新版本
新版本通常有性能优化，可以考虑更新到最新的 llama.cpp 版本。

## 配置对比表

| 配置 | 上下文 | 批处理 | 显存占用 | 预期速度 | 适用场景 |
|------|--------|--------|----------|----------|----------|
| 原始 | 128K | 4096 | ~5.5GB | 15-25 t/s | 长文档分析 |
| 方案1 | 32K | 512 | ~3.5GB | 40-50 t/s | 日常对话（推荐）|
| 方案2 | 16K | 256 | ~3.0GB | 50-60+ t/s | 极速响应 |
| 方案3 | 64K | 1024 | ~4.5GB | 30-40 t/s | 平衡模式 |

## 测试你的配置

启动服务后，运行以下命令测试：

```cmd
# 测试对话生成速度
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"请写一段100字的话\"}], \"temperature\": 0.7, \"max_tokens\": 200}"
```

响应中会包含 `timings` 字段，查看 `predicted_per_second` 值。
