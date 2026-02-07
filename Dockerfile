# ==============================================================================
# Wine Quality Clustering Analysis - Dockerfile
# ==============================================================================
# Multi-architecture support: Works on x86_64 (Intel/AMD) and ARM64 (Apple Silicon)
# Builds a lightweight (~800 MB) container with scipy stack for Jupyter notebooks
# ==============================================================================

# Use Python 3.10 slim base image
# - Slim variant: Debian-based, smaller than full Python image
# - Multi-arch: Automatically selects correct architecture (amd64/arm64)
FROM python:3.10-slim

# ==============================================================================
# System Dependencies
# ==============================================================================
# Install build tools required for compiling scipy/numpy C extensions
# - gcc: C compiler for numpy/scipy native extensions
# - g++: C++ compiler for certain scipy modules
# - Cleanup apt cache to reduce image size
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# ==============================================================================
# Architecture Detection (Optional - for debugging)
# ==============================================================================
# Uncomment to verify which architecture the image was built for:
# RUN uname -m && python --version

# ==============================================================================
# Working Directory Setup
# ==============================================================================
# Set working directory where notebook and data will reside
WORKDIR /workspace

# ==============================================================================
# Python Dependencies
# ==============================================================================
# Copy requirements.txt first (for Docker layer caching optimization)
# If requirements.txt doesn't change, this layer is cached on rebuilds
COPY requirements.txt .

# Install Python packages
# --no-cache-dir: Don't store pip cache (reduces image size by ~100-200 MB)
RUN pip install --no-cache-dir -r requirements.txt

# ==============================================================================
# Application Files
# ==============================================================================
# Copy notebook into container
# NOTE: If running with volume mount (-v), this gets overridden (which is fine)
COPY ddd_demo.ipynb .

# ==============================================================================
# Container Configuration
# ==============================================================================
# Expose Jupyter's default port
EXPOSE 8888

# ==============================================================================
# Startup Command
# ==============================================================================
# Launch Jupyter Notebook with:
# --ip=0.0.0.0        : Listen on all network interfaces (required for Docker)
# --port=8888         : Use standard Jupyter port
# --no-browser        : Don't attempt to open browser (not available in container)
# --allow-root        : Allow running as root user (container-specific)
#
# SECURITY NOTE: For production, consider creating a non-root user
# DEVELOPMENT NOTE: Token authentication is enabled by default (printed in logs)
CMD ["jupyter", "notebook", \
     "--ip=0.0.0.0", \
     "--port=8888", \
     "--no-browser", \
     "--allow-root"]

# ==============================================================================
# Build & Run Instructions
# ==============================================================================
#
# CROSS-PLATFORM BUILD (Recommended):
# -----------------------------------
# Docker automatically detects your system architecture:
#   docker build -t wine-clustering:slim .
#   docker run -p 8888:8888 -v $(pwd):/workspace wine-clustering:slim
#
# EXPLICIT ARCHITECTURE BUILD:
# ----------------------------
# Intel/AMD (x86_64):
#   docker build --platform linux/amd64 -t wine-clustering:slim .
#
# Apple Silicon (M1/M2/M3):
#   docker build --platform linux/arm64 -t wine-clustering:slim .
#
# MULTI-ARCH BUILD (for distribution):
# ------------------------------------
# Build for both architectures simultaneously:
#   docker buildx create --use
#   docker buildx build --platform linux/amd64,linux/arm64 \
#     -t wine-clustering:slim --push .
#
# RUN OPTIONS:
# -----------
# With volume mount (recommended - edit notebook on host):
#   docker run -p 8888:8888 -v $(pwd):/workspace wine-clustering:slim
#
# Without token (development only - INSECURE):
#   docker run -p 8888:8888 -v $(pwd):/workspace \
#     wine-clustering:slim \
#     jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser --allow-root \
#     --NotebookApp.token='' --NotebookApp.password=''
#
# With custom port:
#   docker run -p 9999:8888 -v $(pwd):/workspace wine-clustering:slim
#   # Access at http://localhost:9999
#
# TROUBLESHOOTING:
# ---------------
# 1. "Address already in use" error:
#    - Port 8888 is occupied. Use different port: -p 9999:8888
#
# 2. "exec format error" on M1/M2 Mac:
#    - Rebuild with explicit ARM platform:
#      docker build --platform linux/arm64 -t wine-clustering:slim .
#
# 3. Slow build on Apple Silicon:
#    - If using --platform linux/amd64, build uses emulation (Rosetta)
#    - Use native arm64 build for best performance
#
# 4. Volume mount not working:
#    - Ensure Docker Desktop has file sharing enabled for your directory
#    - Check path: use $(pwd) on Unix, ${PWD} on Windows PowerShell
#
# ==============================================================================
