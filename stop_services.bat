@echo off
chcp 65001 >nul
REM llama.cpp Qwen3.5 Windows Stop Script

echo ========================================
echo Stop llama.cpp Qwen3.5 Services
echo ========================================
echo.

REM Stop llama-server
echo Stopping llama-server...
taskkill /F /IM llama-server.exe 2>nul
if errorlevel 1 (
    echo llama-server not running
) else (
    echo llama-server stopped
)

REM Stop FastAPI service
echo.
echo Stopping FastAPI service...
taskkill /F /FI "WINDOWTITLE eq FastAPI*" 2>nul
if errorlevel 1 (
    echo FastAPI not running
) else (
    echo FastAPI stopped
)

echo.
echo ========================================
echo All services stopped
echo ========================================
echo.
pause