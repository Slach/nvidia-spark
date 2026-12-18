#!/bin/bash
# llama.cpp image with NemoChonk support (Nu0p/NemoChonk-Nano-95B-A7B-Preview-NVFP4-GGUF,
# ini section [Nu0p/NemoChonk-Nano-95B-A7B]).
# The nemochonk arch is NOT in any llama.cpp release: PR #35028 (arch) and #35052
# (built-in MTP) merged into master 2026-12-17/18, AFTER release v1.2.0 (2026-12-16),
# so this builds master instead of a release tag. Open PR #35025 (recurrent replay in
# GDP layers) is not required to load/run.
# Image llama.cpp:nemochonk-spark - select it in docker-compose via LLAMACPP_IMAGE in .env.
# Update with: git checkout master && git pull
CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
source "${CUR_DIR}/.env"
mkdir -p ~/src/github.com/ggml-org/llama.cpp
git clone git@github.com:ggml-org/llama.cpp.git ~/src/github.com/ggml-org/llama.cpp || true
cd ~/src/github.com/ggml-org/llama.cpp
git checkout master
git pull
CUDA_VERSION=13.3.1
UBUNTU_VERSION=$(grep 'VERSION_ID' /etc/os-release | cut -d'"' -f2)
CUDA_DOCKER_ARCH=121
docker build --progress=plain --platform=linux/arm64 -f "${CUR_DIR}/Dockerfile.llama.cpp.spark" --build-arg UBUNTU_VERSION=${UBUNTU_VERSION} --build-arg CUDA_VERSION=${CUDA_VERSION} --build-arg CUDA_DOCKER_ARCH=${CUDA_DOCKER_ARCH} --target full -t llama.cpp:nemochonk-spark .
cd -
