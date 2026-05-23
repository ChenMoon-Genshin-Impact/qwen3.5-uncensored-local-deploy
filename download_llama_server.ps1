# llama-server.exe download script
$ErrorActionPreference = "Stop"

Write-Host "Downloading llama-server.exe..." -ForegroundColor Green

# Create bin directory
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$binDir = Join-Path $projectRoot "bin"
if (-not (Test-Path $binDir)) {
    New-Item -ItemType Directory -Path $binDir -Force | Out-Null
    Write-Host "Created directory: $binDir" -ForegroundColor Yellow
}

# Download URL (latest stable release)
$downloadUrl = "https://github.com/ggerganov/llama.cpp/releases/download/b4583/llama-b4583-bin-win-cuda-x64.zip"

Write-Host "Download URL: $downloadUrl" -ForegroundColor Cyan

# Download file
$zipPath = Join-Path $env:TEMP "llama-cpp-bin.zip"
Write-Host "Downloading to: $zipPath" -ForegroundColor Cyan

try {
    Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
    
    Write-Host "Download complete!" -ForegroundColor Green
    Write-Host "Extracting..." -ForegroundColor Yellow
    
    # Extract file
    Expand-Archive -Path $zipPath -DestinationPath $env:TEMP -Force
    
    # Find llama-server.exe
    $extractDir = Join-Path $env:TEMP "llama-b4583-bin-win-cuda-x64"
    $serverPath = Join-Path $extractDir "bin\llama-server.exe"
    
    if (Test-Path $serverPath) {
        Copy-Item -Path $serverPath -Destination $binDir -Force
        Write-Host "llama-server.exe copied to: $binDir" -ForegroundColor Green
    } else {
        throw "llama-server.exe not found"
    }
    
    # Cleanup
    Remove-Item -Path $zipPath -Force -ErrorAction SilentlyContinue
    Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue
    
    Write-Host "`nDownload and installation complete!" -ForegroundColor Green
    Write-Host "llama-server.exe location: $binDir\llama-server.exe" -ForegroundColor Cyan
    
} catch {
    Write-Host "Download failed: $_" -ForegroundColor Red
    Write-Host "`nPlease manually download llama-server.exe:" -ForegroundColor Yellow
    Write-Host "1. Visit: https://github.com/ggerganov/llama.cpp/releases" -ForegroundColor Cyan
    Write-Host "2. Download llama-*-bin-win-cuda-x64.zip" -ForegroundColor Cyan
    Write-Host "3. Extract and copy bin/llama-server.exe to Bigmodels\bin directory" -ForegroundColor Cyan
    exit 1
}