#!/bin/bash
# llama.cpp image with BerryLM support (rwb-ai/BerryLM-OS, ini section
# [rwb-ai/BerryLM-OS], GGUF rwb-ai/BerryLM-OS-GGUF).
# The berrylm arch is NOT in any llama.cpp release: PR #30234 is still open upstream
# (2026-12-10), so this builds the PR head instead of a release tag.
# Image llama.cpp:berrylm-spark - select it in docker-compose via LLAMACPP_IMAGE in .env.
# Update the PR ref with: git fetch origin pull/30234/head:pr-30234 --force
CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
source "${CUR_DIR}/.env"
mkdir -p ~/src/github.com/ggml-org/llama.cpp
git clone git@github.com:ggml-org/llama.cpp.git ~/src/github.com/ggml-org/llama.cpp || true
cd ~/src/github.com/ggml-org/llama.cpp
# always track the latest PR head (force: the ref moves when the PR is updated)
git fetch origin pull/30234/head:pr-30234 --force
git checkout pr-30234
git reset --hard pr-30234
CUDA_VERSION=13.3.1
UBUNTU_VERSION=$(grep 'VERSION_ID' /etc/os-release | cut -d'"' -f2)
CUDA_DOCKER_ARCH=121
docker build --progress=plain --platform=linux/arm64 -f "${CUR_DIR}/Dockerfile.llama.cpp.spark" --build-arg UBUNTU_VERSION=${UBUNTU_VERSION} --build-arg CUDA_VERSION=${CUDA_VERSION} --build-arg CUDA_DOCKER_ARCH=${CUDA_DOCKER_ARCH} --build-arg CMAKE_EXTRA_ARGS=-DLLAMA_USE_PREBUILT_UI=OFF --target full -t llama.cpp:berrylm-spark .
cd -
