#!/usr/bin/env bash
# Entrypoint for the Qwen4-35B-A3B Single-Spark HyperFlare container.
# Modes:
#   export  - one-time core export/autotune from the NVFP4 checkpoint (~long, GPU-bound)
#   serve   - launch flare with the exported core entry (OpenAI :8000)
set -Eeuo pipefail

MODEL_DIR="${MODEL_DIR:-/models/huggingface/hub/models--local-inference-lab--Qwen4-35B-A3B-NVFP4/snapshots}"
DFLASH2_PATH="${FLARE_DFLASH2_PATH:-/models/huggingface/hub/models--RadixArk--Qwen4-35B-A3B-Dflash2}"
CORE_ENTRY_FILE="${CORE_ENTRY_FILE:-/home/flare/.cache/flare/qwen4.entry}"
# /opt/configs is read-only; ignition export writes a dev signing key next to the
# config - copy the default into the writable cache volume on first use
if [[ ! -f "${CORE_ENTRY_FILE%/*}/qwen4.toml" && -f /opt/configs/qwen4.toml ]]; then
  mkdir -p "${CORE_ENTRY_FILE%/*}"
  cp /opt/configs/qwen4.toml "${CORE_ENTRY_FILE%/*}/qwen4.toml"
fi
CORE_CONFIG="${CORE_CONFIG:-${CORE_ENTRY_FILE%/*}/qwen4.toml}"
RECIPE_VENV=/opt/hyperflare-recipes/.venv

# resolve the snapshot dir (HF cache layout: models--org--name/snapshots/<sha>/)
if [[ -d "${MODEL_DIR}" && ! -f "${MODEL_DIR}/config.json" ]]; then
  MODEL_DIR="$(find "${MODEL_DIR}/snapshots" -mindepth 2 -maxdepth 2 -name config.json 2>/dev/null | head -n1 | xargs dirname)"
fi
export FLARE_DFLASH2_PATH="${DFLASH2_PATH}"
if [[ -d "${FLARE_DFLASH2_PATH}" && ! -f "${FLARE_DFLASH2_PATH}/config.json" ]]; then
  export FLARE_DFLASH2_PATH="$(ls -d "${FLARE_DFLASH2_PATH}"/snapshots/*/ | head -n1)"
fi

# b12x io_uring needs unlimited memlock; in containers ulimit comes from docker run,
# re-exec through systemd-run is a host thing, so just warn instead
if [[ "$(ulimit -l)" != "unlimited" ]]; then
  echo "WARNING: memlock is $(ulimit -l), b12x io_uring may fail. Run with:" >&2
  echo "  docker run --ulimit memlock=-1:-1 ..." >&2
fi

case "${1:-serve}" in
  export)
    shift || true
    exec "$RECIPE_VENV/bin/ignition" export "${MODEL_DIR}" \
      --config "${CORE_CONFIG}" \
      --repo-id "local-inference-lab/Qwen4-35B-A3B-NVFP4" \
      --gpus 0 \
      --verbose \
      --compile-workers 8 \
      --max-concurrency 8 \
      --image-concurrency 4 \
      --speculative-method dflash2 \
      --mtp-draft-tokens 7 \
      --speculative-token-capacity 64 \
      --online-mxfp8 \
      --draft-head-quantization nvfp4 \
      --autotune-effort default \
      "$@"
    ;;
  serve)
    shift || true
    # discover the exported core automatically: newest models/<sha>/<version> dir
    if [[ -z "${CORE_ENTRY:-}" ]]; then
      CORE_ENTRY="$(find "${CORE_ENTRY_FILE%/*}/../flare/qwen4-35b-cache/models" -mindepth 2 -maxdepth 2 -type d 2>/dev/null | sort | tail -n1)"
    fi
    if [[ -z "${CORE_ENTRY}" || ! -d "${CORE_ENTRY}" ]]; then
      echo "ERROR: exported core not found. Run 'export' first." >&2
      exit 1
    fi
    PK="$(dirname "${CORE_ENTRY%/*}")/../flare/development-publisher.json"
    PK="${PK//\/\/}"
    PK="$(find "${CORE_ENTRY_FILE%/*}/.." -maxdepth 2 -name development-publisher.json 2>/dev/null | head -n1)"
    INFO="$(flare inspect "${CORE_ENTRY}" --json --publisher-keys "${PK}" 2>/dev/null || true)"
    FP="$(echo "${INFO}" | python3 -c 'import json,sys; c=json.load(sys.stdin)["core"]; p=c.get("publisher") or {}; print(p.get("fingerprint", c.get("publisher_fingerprint","")))' 2>/dev/null || true)"
    NS="$(echo "${INFO}" | python3 -c 'import json,sys; c=json.load(sys.stdin)["core"]; p=c.get("publisher") or {}; print(p.get("namespace","local-development"))' 2>/dev/null || true)"
    exec flare run "${CORE_ENTRY}" \
      --config "${CORE_CONFIG}" \
      --gpus 0 \
      --host 0.0.0.0 \
      --port 8000 \
      --publisher-keys "${PK}" \
      --trust-store /home/flare/.cache/flare/trust.toml \
      --dangerously-approve-key "${FP}" \
      --dangerously-accept-publisher "${NS}" \
      --mtp-draft-tokens 7 \
      --mtp-adaptive-verification \
      --embedding-table-storage ram \
      --prefix-cache-memory 16G \
      --scheduler-policy throughput \
      "$@"
    ;;
  *)
    exec "$@"
    ;;
esac
