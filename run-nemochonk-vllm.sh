#!/bin/bash
# Start the nemochonk-vllm compose service: builds the 2-bit head screen (~250MB,
# one time, ~1-2 min) into ~/.cache/nemochonk-vllm BEFORE compose up - compose would
# otherwise create a directory at the q2-head mount point and break the container.
set -euo pipefail
CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
cd "${CUR_DIR}"
source "${CUR_DIR}/.env"

STATE_DIR="${HOME}/.cache/nemochonk-vllm"
Q2_FILE="${STATE_DIR}/q2-head-g64-v1.pt"
mkdir -p "${STATE_DIR}"

if [[ ! -s "${Q2_FILE}" ]]; then
  echo "building the 2-bit head screen in ${STATE_DIR} (one time, ~1-2 minutes)"
  docker run --rm --gpus all --ipc host \
    -v "${HOME}/.cache/huggingface:/models/huggingface:ro" \
    -v "${STATE_DIR}:/out" \
    -w /opt/sglang/lib/python3.12/site-packages/nemo_q2_head \
    --entrypoint python nemochonk-vllm:spark \
    make_q2_head.py "${NEMO_MODEL_DIR}" /out/q2-head-g64-v1.pt
fi

docker compose up -d nemochonk-vllm
echo "started nemochonk-vllm on 127.0.0.1:30005; first start ~5-10 min: docker logs -f nvidia-spark-nemochonk-vllm-1"
