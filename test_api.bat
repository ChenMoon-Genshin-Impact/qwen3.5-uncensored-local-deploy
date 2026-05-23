@echo off
REM 测试 llama.cpp API 脚本

setlocal enabledelayedexpansion

echo ========================================
echo llama.cpp Qwen3.5 API 测试
echo ========================================
echo.

REM 加载环境变量
set "ENV_FILE=%~dp0.env"
if exist "%ENV_FILE%" (
    for /f "usebackq tokens=1,2 delims==" %%a in ("%ENV_FILE%") do (
        set "%%a=%%b"
    )
) else (
    set "LLAMA_PORT=8899"
)

echo 测试端口: %LLAMA_PORT%
echo.

REM 测试 1: 健康检查
echo 测试 1: 健康检查
echo curl http://localhost:%LLAMA_PORT%/health
echo.
curl http://localhost:%LLAMA_PORT%/health
echo.
echo.

REM 等待用户确认
pause

REM 测试 2: 对话生成
echo 测试 2: 对话生成
echo curl -X POST http://localhost:%LLAMA_PORT%/v1/chat/completions ...
echo.
curl -X POST http://localhost:%LLAMA_PORT%/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
echo.
echo.

REM 完成
echo ========================================
echo 测试完成
echo ========================================
pause