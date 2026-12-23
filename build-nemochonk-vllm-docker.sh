#!/bin/bash
# NemoChonk Nano 95B-A7B Preview on Mistral's vLLM fork (sojufx DGX Spark recipe).
# Server = vLLM (Mistral fork mistral/Mistral5-NemoChonk-Preview, pinned commit + 3
# sm_121 patches), base image = lmsysorg/sglang (env only). Build context = the sojufx
# recipe clone (needs engine/ + patches/ + moe4/ + q2head/ + tuning/), NOT this repo.
# Recipe https://github.com/sojufx/Mistral5-NemoChonk-Nano-NVFP4-DGX-Spark
# (cloned to ~/src/github.com/sojufx/Mistral5-NemoChonk-Nano-NVFP4-DGX-Spark),
# model sojufx/NemoChonk-Nano-95B-A7B-Preview-NVFP4, compose service nemochonk-vllm.
# ~20-30 min build (most of it the FlashInfer MoE JIT). Image nemochonk-vllm:spark
# Update the recipe with: git -C ~/src/github.com/sojufx/Mistral5-NemoChonk-Nano-NVFP4-DGX-Spark pull
CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
RECIPE_DIR="${HOME}/src/github.com/sojufx/Mistral5-NemoChonk-Nano-NVFP4-DGX-Spark"
FORK_COMMIT=16916ca8d880553d3fa46e40715654c1b6d2f2c3

mkdir -p "$(dirname "${RECIPE_DIR}")"
git clone https://github.com/sojufx/Mistral5-NemoChonk-Nano-NVFP4-DGX-Spark "${RECIPE_DIR}" || true
git -C "${RECIPE_DIR}" pull || true

if [[ ! -d "${RECIPE_DIR}/engine" ]]; then
  git clone https://github.com/mistral/Mistral5-NemoChonk-Preview "${RECIPE_DIR}/engine"
fi
git -C "${RECIPE_DIR}/engine" checkout -q --detach "${FORK_COMMIT}"
git -C "${RECIPE_DIR}/engine" reset -q --hard "${FORK_COMMIT}"
git -C "${RECIPE_DIR}/engine" clean -qfd
git -C "${RECIPE_DIR}/engine" apply ../patches/nemochonk-sm121.diff
git -C "${RECIPE_DIR}/engine" apply ../patches/gdp-adaptive-experts.diff
git -C "${RECIPE_DIR}/engine" apply ../patches/sparse-experts.diff

docker build --progress=plain --platform=linux/arm64 \
  -f "${CUR_DIR}/Dockerfile.NemoChonk.spark" \
  -t nemochonk-vllm:spark "${RECIPE_DIR}"
