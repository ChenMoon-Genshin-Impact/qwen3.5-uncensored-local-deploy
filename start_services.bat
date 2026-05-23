@echo off
chcp 65001 >nul
REM llama.cpp Qwen3.5 Windows Start Script
REM Start llama-server with FastAPI support

setlocal enabledelayedexpansion

echo ========================================
echo llama.cpp Qwen3.5 Windows Start
echo ========================================
echo.

REM Get script directory (already includes trailing backslash)
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

REM Set paths using SCRIPT_DIR directly
set "LLAMA_SERVER=%SCRIPT_DIR%bin\llama-b8591-bin-win-cuda-12.4-x64\llama-server.exe"
set "LOGS_DIR=%SCRIPT_DIR%logs"

REM Set model paths (using two models: text + vision)
set "MODEL_PATH=%SCRIPT_DIR%models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf"
set "MMPROJ_PATH=%SCRIPT_DIR%models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf"

REM Set server configuration
set "LLAMA_HOST=0.0.0.0"
set "LLAMA_PORT=8899"
set "FASTAPI_PORT=8001"
set "LLAMA_CONTEXT_LENGTH=131072"
set "LLAMA_GPU_LAYERS=99"
set "LLAMA_THREADS=16"
set "LLAMA_PARALLEL_SLOTS=1"
set "LLAMA_UBATCH_SIZE=4096"
set "LLAMA_CACHE_TYPE_K=f16"
set "LLAMA_CACHE_TYPE_V=f16"
set "LLAMA_REASONING_MODE=off"
set "LLAMA_FLASH_ATTN=true"

REM Check llama-server.exe
if not exist "%LLAMA_SERVER%" (
    echo Error: llama-server.exe not found
    echo Location: %LLAMA_SERVER%
    echo.
    echo Please run the following command to download llama-server.exe:
    echo   powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
    echo.
    pause
    exit /b 1
)

REM Check model files
if not exist "%MODEL_PATH%" (
    echo Error: Model file not found
    echo Location: %MODEL_PATH%
    echo.
    pause
    exit /b 1
)

if not exist "%MMPROJ_PATH%" (
    echo Error: Vision model file not found
    echo Location: %MMPROJ_PATH%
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
taskkill /F /IM python.exe /FI "WINDOWTITLE eq FastAPI*" 2>nul
timeout /t 2 /nobreak >nul

REM Start llama.cpp server
echo.
echo Starting llama.cpp server...
echo Model: %MODEL_PATH%
echo Vision Model: %MMPROJ_PATH%
echo Port: %LLAMA_PORT%
echo GPU layers: %LLAMA_GPU_LAYERS%
echo Context length: %LLAMA_CONTEXT_LENGTH%
echo Parallel slots: 1
echo Reasoning mode: off
echo Context shift: enabled
echo.

REM Build llama-server command with all parameters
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

REM Start llama-server (background)
start "llama-server" /MIN cmd /c "%LLAMA_CMD% > %LOGS_DIR%\llama_server.log 2>&1"

echo llama-server started
echo PID: 
tasklist | findstr llama-server.exe

REM Wait for llama.cpp to load model
echo.
echo Waiting for llama.cpp to load model (about 30-60 seconds)...
timeout /t 15 /nobreak >nul

REM Check if llama-server is running
tasklist | findstr llama-server.exe >nul
if errorlevel 1 (
    echo Error: llama-server failed to start
    echo Please check log: %LOGS_DIR%\llama_server.log
    pause
    exit /b 1
)

echo llama-server is running!

REM Ask if user wants to start FastAPI service
echo.
set /p START_FASTAPI="Start FastAPI service? (Y/N): "
if /i "%START_FASTAPI%"=="Y" (
    echo.
    echo Starting FastAPI service...
    set "FASTAPI_CMD=python api\main.py"
    start "FastAPI" cmd /k "%FASTAPI_CMD%"
    echo FastAPI service started, port: %FASTAPI_PORT%
    echo Access http://localhost:%FASTAPI_PORT%/health to check status
)

REM Show access information
echo.
echo ========================================
echo Service started successfully!
echo ========================================
echo.
echo Access URLs:
echo - llama.cpp API: http://localhost:%LLAMA_PORT%
echo - FastAPI API: http://localhost:%FASTAPI_PORT%
echo - Health check: http://localhost:%LLAMA_PORT%/health
echo - Web UI: http://localhost:%LLAMA_PORT%
echo - OpenAI compatible API: http://localhost:%LLAMA_PORT%/v1/chat/completions
echo.
echo Log files:
echo - llama-server: %LOGS_DIR%\llama_server.log
echo.
echo Stop service: run stop_services.bat
echo.
pause