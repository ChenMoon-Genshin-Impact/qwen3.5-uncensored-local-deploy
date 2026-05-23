#!/bin/bash
# llama-server download script for Ubuntu/Linux

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"

echo "Downloading llama-server for Linux..."

# Create bin directory
mkdir -p "$BIN_DIR"

# Detect system architecture
ARCH=$(uname -m)
if [ "$ARCH" = "x86_64" ]; then
    ARCH_LABEL="x64"
elif [ "$ARCH" = "aarch64" ]; then
    ARCH_LABEL="arm64"
else
    echo "Warning: Unsupported architecture $ARCH, trying x64 anyway..."
    ARCH_LABEL="x64"
fi

# Detect CUDA version (if available)
CUDA_VERSION=""
if command -v nvcc &> /dev/null; then
    CUDA_VERSION=$(nvcc --version | grep "release" | awk '{print $6}' | cut -d'.' -f1,2 | tr -d ',')
    echo "Detected CUDA version: $CUDA_VERSION"
elif [ -d "/usr/local/cuda" ]; then
    CUDA_VERSION=$(cat /usr/local/cuda/version.json 2>/dev/null | grep -o '"version"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | cut -d'"' -f4 | cut -d'.' -f1,2)
    echo "Detected CUDA version: $CUDA_VERSION"
else
    echo "Warning: CUDA not detected. CPU-only version will be downloaded."
fi

# Download URL (latest stable release)
if [ -n "$CUDA_VERSION" ]; then
    # Format CUDA version for URL (e.g., 12.4 -> cuda-12.4)
    CUDA_URL_VERSION="cuda-$CUDA_VERSION"
    DOWNLOAD_URL="https://github.com/ggerganov/llama.cpp/releases/latest/download/llama-b${ARCH_LABEL}-${CUDA_URL_VERSION}.zip"
else
    DOWNLOAD_URL="https://github.com/ggerganov/llama.cpp/releases/latest/download/llama-b${ARCH_LABEL}-cpu.zip"
fi

echo "Download URL: $DOWNLOAD_URL"

# Download file
ZIP_PATH="/tmp/llama-cpp-bin.zip"
echo "Downloading to: $ZIP_PATH"

if command -v wget &> /dev/null; then
    wget -O "$ZIP_PATH" "$DOWNLOAD_URL"
elif command -v curl &> /dev/null; then
    curl -L -o "$ZIP_PATH" "$DOWNLOAD_URL"
else
    echo "Error: Neither wget nor curl found. Please install one of them."
    exit 1
fi

echo "Download complete!"
echo "Extracting..."

# Extract file
EXTRACT_DIR="/tmp/llama-cpp-extract"
mkdir -p "$EXTRACT_DIR"
unzip -o "$ZIP_PATH" -d "$EXTRACT_DIR"

# Find llama-server binary
FOUND_SERVER=$(find "$EXTRACT_DIR" -name "llama-server" -type f 2>/dev/null | head -n 1)

if [ -n "$FOUND_SERVER" ]; then
    cp -f "$FOUND_SERVER" "$BIN_DIR/llama-server"
    chmod +x "$BIN_DIR/llama-server"
    echo ""
    echo "llama-server copied to: $BIN_DIR/llama-server"
else
    echo ""
    echo "Error: llama-server binary not found in archive"
    echo "Please manually download from: https://github.com/ggerganov/llama.cpp/releases"
    rm -f "$ZIP_PATH"
    rm -rf "$EXTRACT_DIR"
    exit 1
fi

# Cleanup
rm -f "$ZIP_PATH"
rm -rf "$EXTRACT_DIR"

echo ""
echo "Download and installation complete!"
echo "llama-server location: $BIN_DIR/llama-server"
echo ""
echo "You can now run:"
echo "  bash linux/start_simple.sh"
