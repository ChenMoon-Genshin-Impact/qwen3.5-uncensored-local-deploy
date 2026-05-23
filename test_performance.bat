@echo off
chcp 65001 >nul
REM llama.cpp Performance Test Script
REM 测试模型输出速度

echo ========================================
echo llama.cpp Performance Test
echo ========================================
echo.

set "LLAMA_PORT=8899"

echo Testing model response speed...
echo.

REM 测试 1: 短对话
echo [Test 1] Short conversation
echo ----------------------------------------
curl -s -X POST http://localhost:%LLAMA_PORT%/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好，请简单介绍一下你自己\"}], \"temperature\": 0.7, \"max_tokens\": 200}"

echo.
echo.

REM 测试 2: 中等长度生成
echo [Test 2] Medium generation (500 tokens)
echo ----------------------------------------
curl -s -X POST http://localhost:%LLAMA_PORT%/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"请写一段关于人工智能发展的500字文章\"}], \"temperature\": 0.7, \"max_tokens\": 500}"

echo.
echo.

REM 测试 3: 代码生成
echo [Test 3] Code generation
echo ----------------------------------------
curl -s -X POST http://localhost:%LLAMA_PORT%/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"写一个 Python 函数来计算斐波那契数列\"}], \"temperature\": 0.7, \"max_tokens\": 300}"

echo.
echo.

echo ========================================
echo Performance test complete!
echo ========================================
echo.
echo Check the 'timings' section in the response for tokens/second
echo Look for: "predicted_per_second": XX.X
echo.
pause
