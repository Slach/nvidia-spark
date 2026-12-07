#!/bin/bash
# Build the Qwen4-35B-A3B "Single-Spark" HyperFlare + DFlash2 serving image (GB10 / SM121).
# Recipe: github.com/sxuff/qwen4-35b-a3b-single-spark (v2)
#
# Same flow as build-llama.cpp-cuda13-docker.sh: fresh git clone into ~/src/github.com/<org>/<repo>,
# checkout the recipe-pinned commits, apply our patch files (qwen4/patches/*.patch, reconstructed
# from the flattened originals - see qwen4/patches/README.md), then docker build.
#
#   patch01 = Helios scheduler env tuning (FLARE_PREFILL_PRIORITY / FLARE_COLD_CHECKPOINT_PRIOR /
#             FLARE_SPEC_WIDTH_BY_BATCH)
#   patch02 = SM121 Triton kernels for H=2048 (_combine_norm_4x512, _ple_gate_norm_4x512,
#             _ple_combine_output_4x512) + gate/PLE call-site dispatch + top_k SamplingRange
#
# Output image: qwen4-spark:latest (entrypoint modes: export / serve, OpenAI API on :8000)
set -euo pipefail

CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
source "${CUR_DIR}/.env"

HYPERFLARE_REPO="https://github.com/NVIDIA/hyperflare-inference"
RECIPES_REPO="https://github.com/local-inference-lab/hyperflare-recipes"
# recipe-pinned commits (sxuff/qwen4-35b-a3b-single-spark v2)
HYPERFLARE_COMMIT="6de4d169"
RECIPES_COMMIT="31b3156c"

# fresh clone into ~/src/github.com/<org>/<repo> like build-llama.cpp-cuda13-docker.sh
mkdir -p ~/src/github.com/NVIDIA ~/src/github.com/local-inference-lab

HYPERFLARE_DIR=~/src/github.com/NVIDIA/hyperflare-inference
RECIPES_DIR=~/src/github.com/local-inference-lab/hyperflare-recipes

git clone "${HYPERFLARE_REPO}" "${HYPERFLARE_DIR}" 2>/dev/null || true
git -C "${HYPERFLARE_DIR}" fetch origin
git -C "${HYPERFLARE_DIR}" checkout -f "${HYPERFLARE_COMMIT}"
git -C "${HYPERFLARE_DIR}" checkout -- . && git -C "${HYPERFLARE_DIR}" clean -fd helios

git clone "${RECIPES_REPO}" "${RECIPES_DIR}" 2>/dev/null || true
git -C "${RECIPES_DIR}" fetch origin
git -C "${RECIPES_DIR}" checkout -f "${RECIPES_COMMIT}"
git -C "${RECIPES_DIR}" checkout -- . && git -C "${RECIPES_DIR}" clean -fd hyperflare_recipes

# apply our patches (fail loudly if they no longer apply - pinned commits drifted)
git -C "${HYPERFLARE_DIR}" apply --check "${CUR_DIR}/qwen4/patches/01-hyperflare-helios-scheduler.patch"
git -C "${HYPERFLARE_DIR}" apply "${CUR_DIR}/qwen4/patches/01-hyperflare-helios-scheduler.patch"
git -C "${RECIPES_DIR}" apply --check "${CUR_DIR}/qwen4/patches/02-hyperflare-recipes-qwen4-dflash2-sm121.patch"
git -C "${RECIPES_DIR}" apply "${CUR_DIR}/qwen4/patches/02-hyperflare-recipes-qwen4-dflash2-sm121.patch"

echo "patched:"
git -C "${HYPERFLARE_DIR}" diff --stat | tail -2
git -C "${RECIPES_DIR}" diff --stat | tail -2

# sanity: python files must still parse before wasting a docker build on them
python3 -m py_compile \
  "${RECIPES_DIR}/hyperflare_recipes/components/hyperconnection_combine.py" \
  "${RECIPES_DIR}/hyperflare_recipes/components/hyperconnection_gate.py" \
  "${RECIPES_DIR}/hyperflare_recipes/recipes/qwen38/ple.py" \
  "${RECIPES_DIR}/hyperflare_recipes/recipes/qwen38/recipe.py"

# docker build context = a staging dir with the two source trees (no .git) + dockerfile assets
# build with explicit build-contexts pointing at the two cloned repos
# (compose v5.2 additional_contexts didn't reach BuildKit on this box - it tried to
# PULL "hyperflare"/"recipes" as images; buildx --build-context is reliable)
docker buildx build --load \
  --build-context "hyperflare=${HYPERFLARE_DIR}" \
  --build-context "recipes=${RECIPES_DIR}" \
  -f "${CUR_DIR}/Dockerfile.qwen4.spark" \
  -t qwen4-spark:latest "${CUR_DIR}" "$@"
