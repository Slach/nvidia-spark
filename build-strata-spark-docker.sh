#!/bin/bash
# Build strata:spark-full - the Strata CUDA engine for the DGX Spark (GB10, sm_121) - from the
# alesha-pro/Strata fork that carries the Looped Qwen3.8-Flash-Next adapter support.
#
#   ./build-strata-spark-docker.sh              # pinned commit below
#   STRATA_REF=feat/looped-qwen4exp ./build-strata-spark-docker.sh   # branch tip instead
set -euo pipefail
CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
source "${CUR_DIR}/.env" 2>/dev/null || true

STRATA_REPO_URL=${STRATA_REPO_URL:-https://github.com/alesha-pro/Strata.git}
# 2026-12-01 feat/looped-qwen4exp: looped adapter + Spark build path
STRATA_COMMIT=${STRATA_COMMIT:-aebf1cfa9b408e11e967a2c99fe2da5440665908}
STRATA_REF=${STRATA_REF:-${STRATA_COMMIT}}
STRATA_DIR=${STRATA_DIR:-${HOME}/src/github.com/alesha-pro/Strata}
CUDA_VERSION=${CUDA_VERSION:-13.0.2}

mkdir -p "$(dirname "${STRATA_DIR}")"
git clone "${STRATA_REPO_URL}" "${STRATA_DIR}" 2>/dev/null || true

cd "${STRATA_DIR}"
git fetch origin
git checkout -f "${STRATA_REF}"
git submodule update --init --recursive 2>/dev/null || true

docker build --progress=plain --platform=linux/arm64 \
  -f "${CUR_DIR}/Dockerfile.strata.spark" \
  --build-arg CUDA_VERSION="${CUDA_VERSION}" \
  --build-arg CUDA_DOCKER_ARCH=121 \
  --build-arg BUILD_VISION="${BUILD_VISION:-0}" \
  -t "${STRATA_IMAGE:-strata:spark-full}" .
cd - >/dev/null
