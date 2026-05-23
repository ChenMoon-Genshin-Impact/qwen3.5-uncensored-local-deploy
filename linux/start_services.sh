#!/bin/bash
# llama.cpp Qwen3.5 Ubuntu Start Script
# Start llama-server with FastAPI support

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "========================================"
echo "llama.cpp Qwen3.5 Ubuntu Start"
echo "========================================"
echo ""

# Detect llama-server binary
LLAMA_SERVER_BIN="$SCRIPT_DIR/bin/llama-server"
if [ ! -f "$LLAMA_SERVER_BIN" ]; then
    FOUND_BIN=$(find "$SCRIPT_DIR/bin" -name "llama-server" -type f 2>/dev/null | head -n 1)
    if [ -n "$FOUND_BIN" ]; then
        LLAMA_SERVER_BIN="$FOUND_BIN"
    else
        echo "Error: llama-server binary not found"
        echo "Please run the following command to download llama-server:"
        echo "  bash linux/download_llama_server.sh"
        exit 1
    fi
fi

# Make executable
chmod +x "$LLAMA_SERVER_BIN"

# Model paths (use relative paths)
MODEL_PATH="$SCRIPT_DIR/models/Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf"
MMPROJ_PATH="$SCRIPT_DIR/models/mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf"

# Server configuration
LLAMA_HOST="0.0.0.0"
LLAMA_PORT=8899
FASTAPI_PORT=8001
LLAMA_CONTEXT_LENGTH=131072
LLAMA_GPU_LAYERS=99
LLAMA_THREADS=$(nproc 2>/dev/null || echo 16)
LLAMA_PARALLEL_SLOTS=1
LLAMA_UBATCH_SIZE=4096
LLAMA_CACHE_TYPE_K="f16"
LLAMA_CACHE_TYPE_V="f16"
LLAMA_REASONING_MODE="off"
LLAMA_FLASH_ATTN="true"

LOGS_DIR="$SCRIPT_DIR/logs"

# Check model files
if [ ! -f "$MODEL_PATH" ]; then
    echo "Error: Model file not found"
    echo "Location: $MODEL_PATH"
    exit 1
fi

if [ ! -f "$MMPROJ_PATH" ]; then
    echo "Error: Vision model file not found"
    echo "Location: $MMPROJ_PATH"
    exit 1
fi

# Create logs directory
mkdir -p "$LOGS_DIR"

# Stop existing services
echo "Stopping existing services..."
pkill -f "llama-server" 2>/dev/null || true
pkill -f "api/main.py" 2>/dev/null || true
sleep 2

# Start llama.cpp server
echo ""
echo "Starting llama.cpp server..."
echo "Model: $MODEL_PATH"
echo "Vision Model: $MMPROJ_PATH"
echo "Port: $LLAMA_PORT"
echo "GPU layers: $LLAMA_GPU_LAYERS"
echo "Context length: $LLAMA_CONTEXT_LENGTH"
echo "Parallel slots: 1"
echo "Reasoning mode: off"
echo "Context shift: enabled"
echo ""

# Start llama-server in background
nohup "$LLAMA_SERVER_BIN" \
    -m "$MODEL_PATH" \
    --mmproj "$MMPROJ_PATH" \
    --host "$LLAMA_HOST" \
    --port "$LLAMA_PORT" \
    --ctx-size "$LLAMA_CONTEXT_LENGTH" \
    --n-gpu-layers "$LLAMA_GPU_LAYERS" \
    --threads "$LLAMA_THREADS" \
    --parallel "$LLAMA_PARALLEL_SLOTS" \
    --ubatch-size "$LLAMA_UBATCH_SIZE" \
    --cache-type-k "$LLAMA_CACHE_TYPE_K" \
    --cache-type-v "$LLAMA_CACHE_TYPE_V" \
    --flash-attn "$LLAMA_FLASH_ATTN" \
    --context-shift \
    --no-warmup \
    --reasoning "$LLAMA_REASONING_MODE" \
    > "$LOGS_DIR/llama_server.log" 2>&1 &

LLAMA_PID=$!
echo "llama-server started with PID: $LLAMA_PID"

# Wait for llama.cpp to load model
echo ""
echo "Waiting for llama.cpp to load model (about 30-60 seconds)..."
sleep 15

# Check if llama-server is running
if ! kill -0 "$LLAMA_PID" 2>/dev/null; then
    echo "Error: llama-server failed to start"
    echo "Please check log: $LOGS_DIR/llama_server.log"
    exit 1
fi

echo "llama-server is running!"

# Ask if user wants to start FastAPI service
echo ""
read -p "Start FastAPI service? (y/n): " START_FASTAPI
if [[ "$START_FASTAPI" =~ ^[Yy]$ ]]; then
    echo ""
    echo "Starting FastAPI service..."
    
    # Check if Python virtual environment exists
    if [ -f "$SCRIPT_DIR/venv/bin/activate" ]; then
        source "$SCRIPT_DIR/venv/bin/activate"
    fi
    
    # Start FastAPI in background
    cd "$SCRIPT_DIR"
    nohup python api/main.py > "$LOGS_DIR/fastapi.log" 2>&1 &
    FASTAPI_PID=$!
    
    echo "FastAPI service started with PID: $FASTAPI_PID, port: $FASTAPI_PORT"
    echo "Access http://localhost:$FASTAPI_PORT/health to check status"
fi

# Show access information
echo ""
echo "========================================"
echo "Service started successfully!"
echo "========================================"
echo ""
echo "Access URLs:"
echo "- llama.cpp API: http://localhost:$LLAMA_PORT"
echo "- FastAPI API: http://localhost:$FASTAPI_PORT"
echo "- Health check: http://localhost:$LLAMA_PORT/health"
echo "- Web UI: http://localhost:$LLAMA_PORT"
echo "- OpenAI compatible API: http://localhost:$LLAMA_PORT/v1/chat/completions"
echo ""
echo "Log files:"
echo "- llama-server: $LOGS_DIR/llama_server.log"
echo "- FastAPI: $LOGS_DIR/fastapi.log"
echo ""
echo "Stop service: run bash linux/stop_services.sh"
echo ""
