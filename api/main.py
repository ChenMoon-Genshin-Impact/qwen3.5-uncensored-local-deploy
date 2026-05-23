"""
FastAPI 服务 for llama.cpp Qwen3.5
Windows 本地部署版本
"""

import os
import sys
from pathlib import Path
from typing import Optional, Dict, Any
import httpx
from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from dotenv import load_dotenv

# 加载环境变量
load_dotenv()

# 获取项目根目录
PROJECT_ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(PROJECT_ROOT))

# 配置
LLAMA_HOST = os.getenv("LLAMA_HOST", "127.0.0.1")
LLAMA_PORT = int(os.getenv("LLAMA_PORT", "8899"))
LLAMA_BASE_URL = f"http://{LLAMA_HOST}:{LLAMA_PORT}"

# 创建 FastAPI 应用
app = FastAPI(
    title="llama.cpp Qwen3.5 API",
    description="Windows 本地部署的 Qwen3.5 模型 API",
    version="1.0.0"
)

# CORS 配置
origins = os.getenv("LLAMA_ALLOWED_ORIGINS", "http://localhost:3000,http://127.0.0.1:3000").split(",")
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# 数据模型
class ChatMessage(BaseModel):
    role: str
    content: str


class ChatCompletionRequest(BaseModel):
    messages: list[ChatMessage]
    temperature: float = 0.7
    max_tokens: int = 2048
    top_p: float = 0.9
    stream: bool = False


class ChatCompletionResponse(BaseModel):
    choices: list[Dict[str, Any]]
    usage: Optional[Dict[str, int]] = None


# 健康检查
@app.get("/health")
async def health_check():
    """健康检查端点"""
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            response = await client.get(f"{LLAMA_BASE_URL}/health")
            if response.status_code == 200:
                return {
                    "status": "ok",
                    "fastapi": "running",
                    "llama_server": "running",
                    "llama_base_url": LLAMA_BASE_URL
                }
            else:
                return {
                    "status": "warning",
                    "fastapi": "running",
                    "llama_server": "not responding",
                    "llama_base_url": LLAMA_BASE_URL
                }
    except Exception as e:
        return {
            "status": "error",
            "fastapi": "running",
            "llama_server": "error",
            "error": str(e)
        }


# 对话完成 API
@app.post("/api/v1/chat/completions")
async def chat_completions(request: ChatCompletionRequest):
    """对话完成 API（OpenAI 兼容）"""
    try:
        # 转换消息格式
        messages = [
            {"role": msg.role, "content": msg.content}
            for msg in request.messages
        ]

        # 构建请求体
        payload = {
            "messages": messages,
            "temperature": request.temperature,
            "max_tokens": request.max_tokens,
            "top_p": request.top_p,
            "stream": request.stream
        }

        # 调用 llama.cpp API
        async with httpx.AsyncClient(timeout=300.0) as client:
            response = await client.post(
                f"{LLAMA_BASE_URL}/v1/chat/completions",
                json=payload
            )
            response.raise_for_status()
            return response.json()

    except httpx.HTTPError as e:
        raise HTTPException(
            status_code=500,
            detail=f"llama.cpp 服务器错误: {str(e)}"
        )
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"内部错误: {str(e)}"
        )


# 直接推理 API
@app.post("/api/v1/inference")
async def direct_inference(request: Request):
    """直接推理 API（转发到 llama.cpp）"""
    try:
        payload = await request.json()
        
        async with httpx.AsyncClient(timeout=300.0) as client:
            response = await client.post(
                f"{LLAMA_BASE_URL}/completion",
                json=payload
            )
            response.raise_for_status()
            return response.json()

    except httpx.HTTPError as e:
        raise HTTPException(
            status_code=500,
            detail=f"llama.cpp 服务器错误: {str(e)}"
        )
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"内部错误: {str(e)}"
        )


# 模型状态 API
@app.get("/model/status")
async def model_status():
    """获取当前模型状态"""
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            response = await client.get(f"{LLAMA_BASE_URL}/health")
            if response.status_code == 200:
                return {
                    "status": "ok",
                    "model_info": response.json()
                }
            else:
                raise HTTPException(
                    status_code=503,
                    detail="llama.cpp 服务器不可用"
                )
    except Exception as e:
        raise HTTPException(
            status_code=503,
            detail=f"无法连接到 llama.cpp 服务器: {str(e)}"
        )


if __name__ == "__main__":
    import uvicorn
    
    host = os.getenv("FASTAPI_HOST", "0.0.0.0")
    port = int(os.getenv("FASTAPI_PORT", "8001"))
    
    print(f"Starting FastAPI server on {host}:{port}")
    print(f"llama.cpp server: {LLAMA_BASE_URL}")
    
    uvicorn.run(app, host=host, port=port)