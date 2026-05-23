@echo off
chcp 65001 >nul
REM llama.cpp Qwen3.5 Windows Performance Optimized Start Script
REM Optimization goal: Maximize tokens/second output speed
REM 
REM IMPORTANT: Run with cmd /c, do NOT double click!
REM Example: cmd /c start_performance.bat

setlocal enabledelayedexpansion

echo ========================================
echo llama.cpp Qwen3.5 Performance Optimized
echo ========================================
echo.

REM Get script directory
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

REM Set paths
set "LLAMA_SERVER=%SCRIPT_DIR%bin\llama-b8591-bin-win-cuda-12.4-x64\llama-server.exe"
set "LOGS_DIR=%SCRIPT_DIR%logs"

REM Set model paths
set "MODEL_PATH=%SCRIPT_DIR%models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf"
set "MMPROJ_PATH=%SCRIPT_DIR%models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf"

REM ========================================
REM Performance optimized config for RTX 3060 6GB
REM ========================================
set "LLAMA_HOST=0.0.0.0"
set "LLAMA_PORT=8899"

REM Context length: reduced to 16K for 6GB VRAM
set "LLAMA_CONTEXT_LENGTH=16384"

REM GPU layers: all on GPU
set "LLAMA_GPU_LAYERS=99"

REM CPU threads: match physical cores
set "LLAMA_THREADS=16"

REM Parallel slots: single user mode
set "LLAMA_PARALLEL_SLOTS=1"

REM Batch size: reduced to 512 for faster response
set "LLAMA_UBATCH_SIZE=512"

REM KV Cache type: f16 for balance
set "LLAMA_CACHE_TYPE_K=f16"
set "LLAMA_CACHE_TYPE_V=f16"

REM Enable Flash Attention
set "LLAMA_FLASH_ATTN=true"

REM Disable reasoning mode for speed
set "LLAMA_REASONING_MODE=off"

REM Check llama-server.exe
if not exist "%LLAMA_SERVER%" (
    echo Error: llama-server.exe not found
    echo Location: %LLAMA_SERVER%
    echo.
    echo Please run: powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
    echo.
    pause
    exit /b 1
)

REM Check model file
if not exist "%MODEL_PATH%" (
    echo Error: Model file not found
    echo Location: %MODEL_PATH%
    echo.
    pause
    exit /b 1
)

REM Create logs directory
if not exist "%LOGS_DIR%" (
    echo Creating logs directory: %LOGS_DIR%
    mkdir "%LOGS_DIR%"
)

REM Stop existing services
echo Stopping existing services...
taskkill /F /IM llama-server.exe 2>nul
timeout /t 2 /nobreak >nul

REM Start llama.cpp server
echo.
echo Starting llama.cpp server (Performance Optimized)...
echo Model: %MODEL_PATH%
echo Port: %LLAMA_PORT%
echo GPU layers: %LLAMA_GPU_LAYERS%
echo Context length: %LLAMA_CONTEXT_LENGTH% (16K - Optimized for 6GB VRAM)
echo CPU threads: %LLAMA_THREADS%
echo Batch size: %LLAMA_UBATCH_SIZE% (Optimized for speed)
echo Flash Attention: %LLAMA_FLASH_ATTN%
echo.

REM Build llama-server command
set "LLAMA_CMD=%LLAMA_SERVER%"
set "LLAMA_CMD=%LLAMA_CMD% -m %MODEL_PATH%"
set "LLAMA_CMD=%LLAMA_CMD% --mmproj %MMPROJ_PATH%"
set "LLAMA_CMD=%LLAMA_CMD% --host %LLAMA_HOST%"
set "LLAMA_CMD=%LLAMA_CMD% --port %LLAMA_PORT%"
set "LLAMA_CMD=%LLAMA_CMD% --ctx-size %LLAMA_CONTEXT_LENGTH%"
set "LLAMA_CMD=%LLAMA_CMD% --n-gpu-layers %LLAMA_GPU_LAYERS%"
set "LLAMA_CMD=%LLAMA_CMD% --threads %LLAMA_THREADS%"
set "LLAMA_CMD=%LLAMA_CMD% --parallel %LLAMA_PARALLEL_SLOTS%"
set "LLAMA_CMD=%LLAMA_CMD% --ubatch-size %LLAMA_UBATCH_SIZE%"
set "LLAMA_CMD=%LLAMA_CMD% --cache-type-k %LLAMA_CACHE_TYPE_K%"
set "LLAMA_CMD=%LLAMA_CMD% --cache-type-v %LLAMA_CACHE_TYPE_V%"
set "LLAMA_CMD=%LLAMA_CMD% --flash-attn %LLAMA_FLASH_ATTN%"
set "LLAMA_CMD=%LLAMA_CMD% --context-shift"
set "LLAMA_CMD=%LLAMA_CMD% --no-warmup"
set "LLAMA_CMD=%LLAMA_CMD% --reasoning %LLAMA_REASONING_MODE%"

REM Start llama-server (window visible for logs)
start "llama-server" cmd /c "%LLAMA_CMD% > %LOGS_DIR%\llama_server.log 2>&1"

echo llama-server started
echo.

REM Wait for model to load
echo Waiting for model to load (about 15-30 seconds)...
timeout /t 15 /nobreak >nul

REM Check process
tasklist | findstr llama-server.exe >nul
if errorlevel 1 (
    echo Error: llama-server failed to start
    echo Please check log: %LOGS_DIR%\llama_server.log
    echo.
    pause
    exit /b 1
)

echo llama-server is running!

REM Show access information
echo.
echo ========================================
echo Service started successfully!
echo ========================================
echo.
echo Access URLs:
echo - llama.cpp API: http://localhost:%LLAMA_PORT%
echo - Web UI: http://localhost:%LLAMA_PORT%
echo - Health check: http://localhost:%LLAMA_PORT%/health
echo - OpenAI compatible API: http://localhost:%LLAMA_PORT%/v1/chat/completions
echo.
echo Log files:
echo - llama-server: %LOGS_DIR%\llama_server.log
echo.
echo Stop service: run stop_services.bat
echo.
echo Press any key to exit (service will continue running)...
pause >nul
