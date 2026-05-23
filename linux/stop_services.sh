#!/bin/bash
# llama.cpp Qwen3.5 Ubuntu Stop Script

echo "========================================"
echo "Stop llama.cpp Qwen3.5 Services"
echo "========================================"
echo ""

# Stop llama-server
echo "Stopping llama-server..."
if pkill -f "llama-server"; then
    echo "llama-server stopped"
else
    echo "llama-server not running"
fi

# Stop FastAPI service
echo ""
echo "Stopping FastAPI service..."
if pkill -f "api/main.py"; then
    echo "FastAPI stopped"
else
    echo "FastAPI not running"
fi

echo ""
echo "========================================"
echo "All services stopped"
echo "========================================"
echo ""
