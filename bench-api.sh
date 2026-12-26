#!/bin/bash
# Direct OpenAI-API benchmark: prefill t/s (TTFT) + generation t/s in ONE streaming call.
# Usage: bench-api.sh <base_url> <model> [container] [max_tokens] [prompt_repeat]
# e.g. bench-api.sh http://127.0.0.1:8090 unsloth/Qwen4-35B-A3B nvidia-spark-llama.cpp-1 512 200
BASE_URL="$1"; MODEL="$2"; CONTAINER="$3"; MAX_TOKENS="${4:-512}"; REPEAT="${5:-200}"
SENT="Международная космическая станция продолжает вращаться вокруг Земли на высоте около 400 километров, обеспечивая уникальную платформу для научных экспериментов в условиях микрогравитации."
PROMPT="$(for i in $(seq 1 ${REPEAT}); do echo "Абзац $i: $SENT"; done)

Резюмируй одним абзацем, зачем нужна МКС."

python3 - "$BASE_URL" "$MODEL" "$MAX_TOKENS" <<'EOF'
import json, sys, time, urllib.request
base, model, mx = sys.argv[1], sys.argv[2], int(sys.argv[3])
import subprocess
prompt = sys.stdin.read() if not sys.stdin.isatty() else ""
EOF
# build request json on the shell side
REQ=$(jq -n --arg m "$MODEL" --arg p "$PROMPT" --argjson mx "$MAX_TOKENS" '{
  model: $m, messages: [{role:"user", content:$p}], max_tokens: $mx,
  temperature: 0.6, stream: true, stream_options: {include_usage: true}}')
echo "$REQ" > /tmp/bench-api-req.json

python3 - "$BASE_URL" <<EOF
import json, sys, time, urllib.request
req = urllib.request.Request("$BASE_URL/v1/chat/completions",
    data=open("/tmp/bench-api-req.json","rb").read(),
    headers={"Content-Type":"application/json","Authorization":"Bearer ${BENCH_API_KEY:-dummy}"})
t0 = time.perf_counter()
ttft = None
nc, ntok = 0, 0
usage = {}
with urllib.request.urlopen(req) as r:
    for line in r:
        if not line.startswith(b"data: "): continue
        d = line[6:].strip()
        if d == b"[DONE]": break
        j = json.loads(d)
        if j.get("usage"): usage = j["usage"]
        delta = (j.get("choices") or [{}])[0].get("delta", {}) if j.get("choices") else {}
        if delta.get("content"):
            if ttft is None: ttft = time.perf_counter() - t0
            nc += 1
t1 = time.perf_counter()
pt = usage.get("prompt_tokens", 0); ct = usage.get("completion_tokens", nc)
gen_time = t1 - t0 - (ttft or 0)
print(f"model=$MODEL prompt_tokens={pt} completion_tokens={ct}")
print(f"ttft_s={ttft:.3f} total_s={t1-t0:.3f}" if ttft else "no content received")
if ttft and pt: print(f"prefill_tps={pt/ttft:.0f}")
if ttft and ct and gen_time > 0: print(f"generation_tps={ct/gen_time:.1f}")
EOF

if [[ -n "$CONTAINER" ]]; then
  docker stats --no-stream --format '{{.Name}}: {{.MemUsage}} ({{.MemPerc}})' "$CONTAINER" 2>/dev/null
  free -g | awk 'NR==2{printf "host RAM: used=%dG available=%dG\n", $3, $7}'
fi
