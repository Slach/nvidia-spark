#!/bin/bash

CUR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

cd "$CUR_DIR"

source "${CUR_DIR}/.env"

if [[ "hyperflare" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:8000/
  SERVER_CONTAINER=nvidia-spark-hyperflare-1
elif [[ "llama.cpp" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:8090/
  SERVER_CONTAINER=nvidia-spark-llama.cpp-1
elif [[ "disaggregated-llama.cpp" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:8092/
  SERVER_CONTAINER=nvidia-spark-disaggregated-llama.cpp-1
elif [[ "sglang" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:30000/
  SERVER_CONTAINER=nvidia-spark-sglang-1
elif [[ "vllm" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:30001/
  SERVER_CONTAINER=nvidia-spark-vllm-1
elif [[ "paroquant" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:30002/
  SERVER_CONTAINER=nvidia-spark-paroquant-1
elif [[ "strata" == "${AGENT_INFERENCE_SERVER}" ]]; then
  export ANTHROPIC_BASE_URL=http://127.0.0.1:${STRATA_HTTP_PORT:-30004}/
  SERVER_CONTAINER=nvidia-spark-strata-1
elif [[ "fermion" == "${AGENT_INFERENCE_SERVER}" ]]; then
  # fermion speaks OpenAI-only - go through the ccr gateway (run-claude-code-router.sh
  # must be running, it translates anthropic->openai for the fermion provider)
  export ANTHROPIC_BASE_URL=http://127.0.0.1:3456/
  SERVER_CONTAINER=nvidia-spark-fermion-1
elif [[ "nemochonk-vllm" == "${AGENT_INFERENCE_SERVER}" ]]; then
  # sojufx NemoChonk recipe: Mistral vLLM fork image, compose service nemochonk-vllm
  export ANTHROPIC_BASE_URL=http://127.0.0.1:30005/
  SERVER_CONTAINER=nvidia-spark-nemochonk-vllm-1
fi
export ANTHROPIC_MODEL="${AGENT_MAIN_MODEL}"
export ANTHROPIC_API_KEY=dummy

# RU prompt: объёмный контекст для замера prefill + запрос на развёрнутый ответ для замера генерации
RU_PROMPT='Ниже приведён технический журнал наблюдений за сервером вывода нейросетей на устройстве DGX Spark с объединённой памятью 128 ГБ. Прочитай его внимательно.

'"$(for i in $(seq 1 40); do echo "[$i] Замер $i: температура SoC 51-58°C, потребление 118-134 Вт, утилизация GPU 96-99%, пропускная способность памяти до 273 ГБ/с, узким местом остаётся декодирование токенов при большом контексте из-за последовательного характера генерации авторегрессионной модели."; done)"'

ЗАДАНИЕ: Кратко резюмируй по-русски, какие узкие места наблюдались в журнале, и предложи два способа ускорить генерацию. Ответ дай на русском языке, 8-12 предложений.'

# EN prompt: same structure, English, for language + speed comparison
EN_PROMPT='Below is a technical observation log from a DGX Spark LLM inference server with 128 GB unified memory. Read it carefully.

'"$(for i in $(seq 1 40); do echo "[$i] Run $i: SoC temperature 51-58C, power draw 118-134W, GPU utilization 96-99%, memory bandwidth up to 273 GB/s, the bottleneck remains token decoding at large context sizes due to the sequential nature of autoregressive generation."; done)"'

TASK: Briefly summarize in English which bottlenecks were observed in the log and suggest two ways to speed up generation. Answer in English, 8-12 sentences.'

run_ccr_bench() {
  local label="$1"; shift
  # ~/.claude/settings.json env (e.g. hyperflare gateway on :3456) overrides the exported
  # ANTHROPIC_* vars, so pin model+endpoint via CLI-level settings (highest precedence)
  local bench_settings=/tmp/ccr-bench-settings.json
  cat > "${bench_settings}" <<EOF
{"env":{"ANTHROPIC_BASE_URL":"${ANTHROPIC_BASE_URL}","ANTHROPIC_API_BASE_URL":"${ANTHROPIC_BASE_URL}","ANTHROPIC_MODEL":"${ANTHROPIC_MODEL}","ANTHROPIC_API_KEY":"dummy","NO_PROXY":"127.0.0.1,localhost,::1","no_proxy":"127.0.0.1,localhost,::1"}}
EOF
  echo "=== $label ==="
  claude -p "$1" --model "${ANTHROPIC_MODEL}" --settings "${bench_settings}" --output-format json | jq --arg label "$label" '{
    label: $label,
    input_tokens: .usage.input_tokens,
    cache_read: .usage.cache_read_input_tokens,
    output_tokens: .usage.output_tokens,
    duration_s: (.duration_ms/1000),
    api_duration_s: (.duration_api_ms/1000),
    prefill_tps_approx: (.usage.input_tokens / (.duration_api_ms/1000)),
    output_tps: (.usage.output_tokens / (.duration_api_ms/1000)),
    wallclock_tps: (.usage.output_tokens / (.duration_ms/1000)),
    cost_usd: .total_cost_usd
  }'
}

mem_report() {
  echo "=== memory (${AGENT_INFERENCE_SERVER}, container ${SERVER_CONTAINER}) ==="
  docker stats --no-stream --format '{{.Name}}: MemUsage={{.MemUsage}} MemPerc={{.MemPerc}}' "${SERVER_CONTAINER}" 2>/dev/null
  free -g | awk 'NR==2{printf "host: used=%dG free=%dG available=%dG\n", $3, $4, $7}'
}

case "${BENCH_LANG:-ru,en}" in
  ru)   RUNS="ru" ;;
  en)   RUNS="en" ;;
  *)    RUNS="ru en" ;;
esac

mem_report
for lang in ${RUNS//,/ }; do
  if [[ "ru" == "${lang}" ]]; then
    run_ccr_bench "ru" "${RU_PROMPT}"
  else
    run_ccr_bench "en" "${EN_PROMPT}"
  fi
done
mem_report

cd -
