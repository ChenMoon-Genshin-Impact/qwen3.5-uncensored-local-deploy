@echo off
REM llama.cpp Qwen3.5 Windows 安装脚本
REM 创建虚拟环境并安装依赖

setlocal enabledelayedexpansion

echo ========================================
echo llama.cpp Qwen3.5 Windows 安装脚本
echo ========================================
echo.

REM 获取脚本所在目录
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

REM 检查 Python
python --version >nul 2>&1
if errorlevel 1 (
    echo 错误: 未找到 Python
    echo 请安装 Python 3.8 或更高版本
    pause
    exit /b 1
)

echo 检测到 Python:
python --version
echo.

REM 检查虚拟环境
if exist "venv" (
    echo 虚拟环境已存在
    set /p RECREATE="是否重新创建虚拟环境? (Y/N): "
    if /i "%RECREATE%"=="Y" (
        echo 删除旧虚拟环境...
        rmdir /s /q venv
    ) else (
        echo 跳过虚拟环境创建
        goto :INSTALL_DEPS
    )
)

REM 创建虚拟环境
echo.
echo 创建虚拟环境...
python -m venv venv
if errorlevel 1 (
    echo 错误: 虚拟环境创建失败
    pause
    exit /b 1
)

echo 虚拟环境创建成功！

:INSTALL_DEPS
REM 激活虚拟环境
echo.
echo 激活虚拟环境...
call venv\Scripts\activate.bat

REM 升级 pip
echo.
echo 升级 pip...
python -m pip install --upgrade pip

REM 安装依赖
echo.
echo 安装依赖包...
if exist requirements.txt (
    pip install -r requirements.txt
    if errorlevel 1 (
        echo 错误: 依赖安装失败
        pause
        exit /b 1
    )
    echo 依赖安装成功！
) else (
    echo 警告: 未找到 requirements.txt
)

REM 创建必要的目录
echo.
echo 创建必要的目录...
if not exist "logs" mkdir logs
if not exist "bin" mkdir bin

REM 检查 llama-server.exe
if exist "bin\llama-server.exe" (
    echo.
    echo llama-server.exe 已存在
) else (
    echo.
    echo llama-server.exe 未找到
    echo.
    echo 请运行以下命令下载 llama-server.exe:
    echo   powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
    echo.
)

REM 完成
echo.
echo ========================================
echo 安装完成！
echo ========================================
echo.
echo 下一步:
echo 1. 下载 llama-server.exe（如果还没有）
echo    运行: powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
echo.
echo 2. 启动服务
echo    运行: start_services.bat
echo.
pause