#!/usr/bin/env bash
# ==============================================================================
# PIXELFORGE 98 — Native C++17 Build Script for WSL Ubuntu (20.04 / 22.04 / 24.04)
# Supports WSLg Wayland/X11 & Linux Desktop natively
# ==============================================================================
set -e

echo "[PIXELFORGE 98] Checking WSL Ubuntu build dependencies..."
if ! dpkg -s libsdl2-dev cmake build-essential >/dev/null 2>&1; then
    echo "[PIXELFORGE 98] Installing build-essential, cmake, and libsdl2-dev..."
    sudo apt-get update
    sudo apt-get install -y build-essential cmake libsdl2-dev pkg-config
fi

mkdir -p build
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"

echo "=================================================================="
echo " Build Complete! Launching PIXELFORGE 98 Native Studio..."
echo " Or run './build/pixelforge98' anytime in your WSL terminal."
echo "=================================================================="

