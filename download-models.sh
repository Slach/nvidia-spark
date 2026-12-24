pipx upgrade-all
# CODING MODELS
## for llama.cpp GGUF

# hf download --max-workers=$(nproc) unsloth/Qwen-AgentWorld-35B-A3B-GGUF --include="*UD-Q4_K_XL*" --include="*imatrix*"
# hf cache rm -y model/unsloth/Qwen-AgentWorld-35B-A3B-GGUF
# model was removed from huggingface
# hf download --max-workers=$(nproc) protoLabsAI/ThinkingCap-Qwen3.6-27B-heretic-MTP-GGUF --include="*NVFP4*"
hf cache rm -y model/protoLabsAI/ThinkingCap-Qwen3.6-27B-heretic-MTP-GGUF

hf cache rm -y model/mudler/Ornith-1.5-35B-A3B-APEX-MTP-GGUF
ms download --max-workers=$(nproc) --model Tariel/Ornith-1.5-35B-A3B-MTP-GGUF --include "*mtp-head/*" --include "*I-Quality*" --include="*mmproj*"
hf download --max-workers=$(nproc) ornith-ai/Ornith-1.5-35B-A3B-GGUF --include "*Q4_K_M*" --include="*mmproj*"
hf download --max-workers=$(nproc) shisa-ai/Ornith-1.5-35B-A3B-MTP-ONLY

hf download --max-workers=$(nproc) unsloth/Qwen3.8-27B-GGUF --include "*UD-Q4_K_XL*" --include="*mmproj*BF16*" --include="MTP/*mtp*"
# UD-IQ2_S (7.8GB, decoder for the disaggregated prefiller experiment) was fetched 2026-11-18
# and stays in cache - same snapshot as UD-Q4_K_XL, harmless for stock llama.cpp

# disaggregated inference (ISTA-DASLab): NVFP4 prefill blocks are streamed from SSD during
# prefill, decode runs the low-bit IQ2_S GGUF; linear projections only (embeddings/output
# head/norms/GDN state come from the GGUF). Needs IST-DASLab/disaggregated-llama.cpp fork
# (image disaggregated-llama.cpp:spark-full, service disaggregated-llama.cpp:8092)
# card https://huggingface.co/ISTA-DASLab/Qwen3.8-27B-NVFP4-prefiller
# IQ2_S variant only: 64 shards Qwen3.8-27B-ODP-IQ2_S-00001..00064-of-00064.gguf (~13.7GB total)
# NOT USED (experiment failed 2026-11-18: 18 t/s decode / 3-4 t/s wallclock - slower than
# stock UD-Q4_K_XL with MTP), cache cleaned, need fork llama.cpp anyway
# hf download --max-workers=$(nproc) ISTA-DASLab/Qwen3.8-27B-NVFP4-prefiller --include "Qwen3.8-27B-ODP-IQ2_S-*"
hf cache rm -y model/ISTA-DASLab/Qwen3.8-27B-NVFP4-prefiller
# hf download --max-workers=$(nproc) ggml-org/Qwen3.8-27B-GGUF --include "*Q4*" --include="*mmproj*Q8*"
hf cache rm -y model/ggml-org/Qwen3.8-27B-GGUF
# Signal-3.8-27B = token-efficiency fine-tune of Qwen3.8-27B (vision kept, thinking by default)
# hf download --max-workers=$(nproc) agentionai/Signal-3.8-27B-GGUF --include "*Q4_K_XL*" --include "*mmproj*"
hf cache rm -y model/agentionai/Signal-3.8-27B-GGUF
# incoai DFlash2 draft - only consumer was byteshape/Qwen3.8-27B-IQ4_XS-DFlash2 (removed)
# hf download --max-workers=$(nproc) incoai/Qwen3.8-27B-DFlash2-GGUF  --include "*Q4*"
hf cache rm -y model/incoai/Qwen3.8-27B-DFlash2-GGUF
# Altworld Hemmingway-1 = Qwen3.8-27B fine-tune, MTP embedded in every quant, text-only (no mmproj)
hf download --max-workers=$(nproc) bartowski/Altworld_Hemmingway-1-GGUF --include "*Q4_K_M*"
# HemmingwayAI Hemmingway-1.5 = Hemmingway-1 (Qwen3.8-27B) fine-tune, MTP embedded in every quant (Q4_0 draft),
# text-only (no mmproj), quants need llama.cpp b11969+
# hf download --max-workers=$(nproc) bartowski/HemmingwayAI_Hemmingway-1.5-GGUF --include "*Q4_K_M*"
hf cache rm -y model/bartowski/HemmingwayAI_Hemmingway-1.5-GGUF

# GigaChat 4 37B-A4B (Sber): hybrid MoE 37B total / 4B active, 32 layers = 24 GatedDeltaNet
# + 8 sparse-attention (DSA over MLA, 2048 tokens selected per query), 192 routed + 1 shared
# expert top-8, 1M ctx native, recurrent MTP drafter embedded, instant/reasoning in one
# checkpoint (chat_template_kwargs.reasoning), noncommercial license for individuals.
# needs llama.cpp PR #32767 (open 2026-12-01) - stock release build cannot load gigachat4 arch
# card https://huggingface.co/ai-sage/GigaChat4-37B-A4B-GGUF (Q4_K_M single 23.3GB file)
hf download --max-workers=$(nproc) ai-sage/GigaChat4-37B-A4B-GGUF --include "GigaChat4-37B-A4B-Q4_K_M/*.gguf"

# ShapeLearn per-tensor hybrid quants of Qwen3.8-27B, MTP head embedded in every GGUF
# IQ4_XS-3.84bpw = GPU-5 (13.1GB), best quality of the release; mmproj-bf16 for vision
# hf download --max-workers=$(nproc) byteshape/Qwen3.8-27B-GGUF --include "*IQ4*" --include "*mmproj*"
hf cache rm -y model/byteshape/Qwen3.8-27B-GGUF
# hf download --max-workers=$(nproc) webhie/Qwen3.8-27B-Q4-AutoRound-Code-GGUF
hf cache rm -y model/webhie/Qwen3.8-27B-Q4-AutoRound-Code-GGUF

# Qwen3.8-27B-Flash (Claude Opus distill), 1M context via baked YaRN, DSpark draft model in speculative/
# hf download --max-workers=$(nproc) Solstice-AI/Qwopus3.8-27B-Flash-GGUF-1M --include "*UD-Q4_K_XL*" --include "*json*" --include "*speculative*" --include="*mmproj*"
hf cache rm -y model/Solstice-AI/Qwopus3.8-27B-Flash-GGUF-1M
# same model, original 262k quant from the author (no YaRN), embedded MTP head
# hf download --max-workers=$(nproc) Jackrong/Qwopus3.8-27B-Flash-GGUF --include "*MTP-Q4_K_M*"
hf cache rm -y model/Jackrong/Qwopus3.8-27B-Flash-GGUF

# Qwen3.8-Flash-Next Uncensored LoRA + MTP draft add-ons (theJuice85), base = ISTA-DASLab GSQ-RCO
# card https://huggingface.co/theJuice85/Qwen3.8-Flash-Next-Uncensored-MTP, measured end-to-end on GB10:
#   v9-t29-lora.gguf 91MB rank-1 uncensoring LoRA (heretic-gguf ablation on quantized GGUF,
#     hard refusals 47/90 -> 5/90, 0 collateral, first-token KL 0.0100, recommended strength 1.5)
#   flash-next-mtp.gguf 7.8GB standalone MTP draft head (vendor mtp.1 block repacked, no training,
#     37.7 -> 58.7 t/s long-CoT decode (+55%), acceptance 82.7% at depth 2, depth 4 = best average)
# base ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF quants (2 shards each, llama.cpp loads split natively):
#   Q2_0 66.4GB (fastest prefill 367 t/s) / IQ2_XS 68GB / IQ3_XXS 75.8GB (99.4% of BF16, card preset)
#   / IQ3_S 83.6GB (best quality per ISTA card); shard 2 = shared 51.2B n-gram embedding IQ4_NL 28.8GB,
#   keep it mmap'd on disk: load-mode = mmap + lazy-mode = on in llama.cpp.models.ini
#   https://huggingface.co/ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF
# hf download --max-workers=$(nproc) theJuice85/Qwen3.8-Flash-Next-Uncensored-MTP --include "*.gguf"
hf cache rm -y model/theJuice85/Qwen3.8-Flash-Next-Uncensored-MTP
hf download --max-workers=$(nproc) ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF --include "IQ3_XXS/*"

# Recursive Flint 39.8B MoE (2.5B active), 256K ctx, Apache-2.0, strongest <50B MoE on agentic coding
# needs llama.cpp release with flint arch support, see https://unsloth.ai/docs/models/flint
# hf download --max-workers=$(nproc) unsloth/flint-GGUF --include "*UD-Q4_K_XL*" --include "*imatrix*"
hf cache rm -y model/unsloth/flint-GGUF

# Thinking Machines Inkling 2 Mini = first looped transformer (26.4B total / 5.4B effective active:
# 24 phys layers, middle 12 looped 3x = 48 cache slots each with own KV, 128 experts top-8,
# hybrid local/global attention + short conv, relative position bias (no rope -> 1M ctx native),
# multimodal ViT (mmproj), released 2026-11-20, Apache-2.0
# card https://huggingface.co/unsloth/Inkling-2-Mini-GGUF
# root GGUFs = unsloth looped layout (need unsloth fork build b12588-mix-c0c3de8, NOT this repo);
# Mainline_Support/*.gguf_file = SAME tensors in inkling2_loop layout for mainline llama.cpp
# (PR #32694, merged 2026-11-20 AFTER the b12360 tag) - the .gguf_file suffix is intentional,
# rename to .gguf after download (mv keeps the blob symlink intact; a later hf download re-check
# may re-create the .gguf_file symlink, rerun the mv loop then)
# needs llama.cpp PR #32704 (open 2026-11-21) until merged: without it the 2nd/3rd loop passes
# lose per-expert NVFP4 scales -> PPL 130 instead of 7.65; draft-dspark IS in mainline already
hf download --max-workers=$(nproc) unsloth/Inkling-2-Mini-GGUF --include "Mainline_Support/*UD-IQ4_XS.gguf_file" --include "Mainline_Support/*UD-Q4_K_XL.gguf_file" --include "dspark*" --include "mmproj-BF16*"
for f in ${HOME}/.cache/huggingface/hub/models--unsloth--Inkling-2-Mini-GGUF/snapshots/*/Mainline_Support/*.gguf_file; do
  [ -e "${f}" ] && mv "${f}" "${f%.gguf_file}.gguf"
done
# ROOT files = unsloth looped layout for the unsloth fork image llama.cpp:inkling2-spark
# (Dockerfile.Inkling2-Mini.spark, prebuilt b12588-mix-c0c3de8) - this is the recipe from
# https://unsloth.ai/docs/models/inkling-2-mini: UD-Q4_K_XL + mmproj-F16 + dspark Q8_0 drafter.
# NOT loadable in stock llama.cpp (NVFP4 scales, ggml type 142); mainline alternative is the
# Mainline_Support block above for llama.cpp:spark-full
hf download --max-workers=$(nproc) unsloth/Inkling-2-Mini-GGUF --include "Inkling-2-Mini-UD-Q4_K_XL.gguf" --include "mmproj-F16.gguf" --include "dspark-Inkling-2-Mini-Q8_0.gguf"

# ORIGINAL checkpoint thinkingmachines/Inkling-2-Mini for lmsysorg/sglang:inkling-2-mini:
# single safetensors 19.5GB (NVFP4/MXFP8) + mtp.safetensors 636MB + tiktoken/configs.
# REGION-BLOCKED 2026-11-22: HF CDN answers "This model is not available in your region"
# (hf-mirror.com passes the block through too) - keep the line for when the block lifts or
# a VPN/proxy is up.
# hf download --max-workers=$(nproc) thinkingmachines/Inkling-2-Mini
# hf cache rm -y model/thinkingmachines/Inkling-2-Mini
# nativ-community mirror = the SAME tensors but MLX layout (fused w13_weight split into
# gate/up_proj, attn_res.attn_queries dropped, model.llm.* -> language_model.model.*) -
# UNSUITABLE for lmsysorg/sglang:inkling-2-mini (KeyError on first tensor, original names
# required); mirror deleted from cache 2026-11-22
# hf download --max-workers=$(nproc) nativ-community/Inkling-2-Mini-nvfp4
# hf cache rm -y model/nativ-community/Inkling-2-Mini-nvfp4

# Blackfrost-AI/Inkling-2-Mini-Derisked = "behaviorally modified derivative" (DWM direction
# ablation on some tensors) BUT structurally the ORIGINAL inkling2_loop checkpoint: single
# 19.5GB safetensors + mtp.safetensors + hf_quant_config.json with fused w13 and original
# tensor names -> loads in sglang:inkling-2-mini. Not byte-identical to thinkingmachines
# original (region-blocked) - perf comparison valid, quality slightly differs
# benchmark DGX Spark 2026-11-22 vs llama.cpp:inkling2-spark (see llama.cpp.models.ini):
#   sglang prefill 3005 t/s @59k (llama.cpp 510 - 5.9x), decode 28.4 t/s @59k (llama.cpp 26.9
#   with dspark spec, sglang plain), decode short ctx 37.4 (llama.cpp 33.9-39.8),
#   RAM 105-117GB (KV pool 1.5M tokens auto-sized; llama.cpp 81GB holds a 1M-token slot),
#   multimodal disabled by default in sglang (--enable-multimodal); compose SGLANG_SERVE_ARGS
hf download --max-workers=$(nproc) Blackfrost-AI/Inkling-2-Mini-Derisked --include "model*.safetensors" --include "mtp.safetensors" --include "*.json" --include "*.jinja" --include "tokenizer*"

# Nanbeige4.3-33B dense agent/reasoning (Llama arch, ChatML, thinking on default, native 131k ctx)
# quantization-sensitive model: AD-Q4_K_M (Atomic Dynamic imatrix, top-1 92.6%) >> plain Q4_K_M (89.9%)
# card https://huggingface.co/AtomicChat/Nanbeige4.3-33B-GGUF
# hf download --max-workers=$(nproc) AtomicChat/Nanbeige4.3-33B-GGUF --include "Nanbeige4.3-33B-AD-Q4_K_M*" --include "Nanbeige4.3-33B-Q4_K_M*"
hf cache rm -y model/AtomicChat/Nanbeige4.3-33B-GGUF

# hf download --max-workers=$(nproc) unsloth/Laguna-S-2.1-GGUF --include "*UD-Q4_K_XL*"
hf cache rm -y model/unsloth/Laguna-S-2.1-GGUF
# hf download --max-workers=$(nproc) unsloth/Muse-Glimmer-30B-GGUF --include "*UD-Q4_K_XL*" --include "*kquant*"
hf cache rm -y model/unsloth/Muse-Glimmer-30B-GGUF

# Muse Glimmer 1.5-30B (Meta, Apache-2.0, 2026-12): dense transformer + Perception Encoder
# (~1.8B ViT-G/14), 52 layers, GQA 32/2, hidden 6656, SWA 2048, vocab 202k, 1M ctx native
# (1,048,576), knowledge cutoff 2026-02-28, reasoning effort low/medium/high/xhigh (default
# xhigh) via chat_template_kwargs; sampling temp 1.0 / top-p 0.95 / top-k 64
# card https://huggingface.co/unsloth/Muse-Glimmer-1.5-30B-GGUF
# NVFP4 = near-lossless conversion of Meta's INT4/NVFP4 QAT checkpoint (16.4GB, single file);
# vision/video (1.5 mmproj BF16) needs llama.cpp PR #35153 - in release b13525 (2026-12-19)
# together with #35170 (video frame sampling) and #35195 (BF16 muse-glimmer mtmd accumulation)
# DFlash2 draft (~2.8B, 5 layers, top-level dflash-*-Q4_K_M 1.9GB) via --model-draft +
# spec-type draft-dflash (variant dflash2 auto-detected from GGUF metadata)
hf download --max-workers=$(nproc) unsloth/Muse-Glimmer-1.5-30B-GGUF --include "*NVFP4*" --include "dflash-Muse-Glimmer-1.5-30B-Q4_K_M*" --include "mmproj-Muse-Glimmer-1.5-30B-BF16*"

# aimlapi Muse-Glimmer-1.5-30B-Uncensored: rank-1 refusal-direction edit baked into weights
# (removed at ~0.6 depth, all 105 residual write points: embedding + attn/FFN outputs of 52
# blocks, EN+RU calibration, strength 1.0); standalone Muse-Glimmer-1.5-30B-Uncensored-LoRA.gguf
# (8.6MB, --lora alternative) NOT downloaded - merged quants are the primary files
# card https://huggingface.co/aimlapi/Muse-Glimmer-1.5-30B-Uncensored-GGUF
# card tested llama.cpp af0cdb0 (inside our b13525); no drafter provided - reuse the unsloth
# dflash DFlash2 draft (vocab unchanged by the rank-1 residual edit), mmproj BF16 included
hf download --max-workers=$(nproc) aimlapi/Muse-Glimmer-1.5-30B-Uncensored-GGUF --include "*Q4_K_M*" --include "*IQ4_XS*" --include "mmproj-Muse-Glimmer-1.5-30B-Uncensored-BF16*"

# Ora Computing Muse-Glimmer-1.5-30B-Ora-GGUF: 2-stage PTQ (per-layer sensitivity allocation
# + quantization), mixed GGUF formats per layer within a size budget, stock llama.cpp v1.2.0
# 3.1bpw 10.74GB = 100.1% accuracy retention vs BF16 original (KL 0.050; beats unsloth
# UD-IQ2_XXS 10.74GB at 99.2% and ISTA GSQ-RCO IQ2_XS 11GB at 97.8%)
# 2.5bpw 8.88GB = 98.9% retention (level with UD-IQ2_XXS, +1.0 vs ISTA IQ2_XS)
# card https://huggingface.co/oracomputing/Muse-Glimmer-1.5-30B-Ora-GGUF
# drafter dflash-*INT4-Q4_K = unmodified copy of Meta's DFlash-2 drafter (same as unsloth
# dflash-*-Q4_K_M), card speedup 1.5-1.6x on RTX 4090 @spec-draft-n-max 4; vision = the
# unsloth mmproj-BF16 (not in this repo); KV q8_0 ~7KB/token (SWA)
hf download --max-workers=$(nproc) oracomputing/Muse-Glimmer-1.5-30B-Ora-GGUF --include "*3.1bpw*" --include "*2.5bpw*" --include "*INT4-Q4_K*"

hf download --max-workers=$(nproc) unsloth/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-GGUF --include "*UD-Q4_K_XL*"

# Sakura = abliterated edit (refusal direction removed, 128 language tensors) of NVIDIA-Nemotron-3.5-Bolt-74B-A9B-24GB,
# nemotron_h_moe Mamba-hybrid MoE, mixed IQ2_XXS/NVFP4/Q8_0 expert quants + Q8_0-edited 128 tensors,
# Q8_0-edited closer to NVIDIA original than F16-edited (KLD 0.019 vs 0.154), text-only, no MTP, needs llama.cpp b11681+
# card https://huggingface.co/webmp3/Sakura-Nemotron-3.5-Bolt-74B-A9B-24GB-Uncensored-GGUF
# removed 2026-12-02 (obsolete), cache cleaned
# hf download --max-workers=$(nproc) webmp3/Sakura-Nemotron-3.5-Bolt-74B-A9B-24GB-Uncensored-GGUF --include "*Q8_0*"
hf cache rm -y model/webmp3/Sakura-Nemotron-3.5-Bolt-74B-A9B-24GB-Uncensored-GGUF

# DavidAU Qwen3-48B-A4B-Savant-Commander-Distill-12X (Qwen3 MoE 48B, 12X expert-expanded
# distill + Closed-Open-Heretic uncensoring), Q4_K_M 20.4GB, no MTP head -> plain decode
# MANDATORY llama.cpp override (model card is WRONG, see discussion
# https://huggingface.co/DavidAU/Qwen3-48B-A4B-Savant-Commander-Distill-12X-Closed-Open-Heretic-Uncensored-GGUF/discussions/2):
#   --override-kv qwen3moe.expert_used_count=int:6
# hf download --max-workers=$(nproc) DavidAU/Qwen3-48B-A4B-Savant-Commander-Distill-12X-Closed-Open-Heretic-Uncensored-GGUF --include "*Q4_K_M*"
hf cache rm -y model/DavidAU/Qwen3-48B-A4B-Savant-Commander-Distill-12X-Closed-Open-Heretic-Uncensored-GGUF

# 403 suki pidarasi ;)
# hf download --max-workers=$(nproc) meta-models/Muse-Glimmer-30B-GGUF --include="*dynamic*" --include="*kquant*"
hf cache rm -y model/meta-models/Muse-Glimmer-30B-GGUF
# phucngodev/Qwen3.5-9B-MTP - never had a download line here, cache leftover
hf cache rm -y model/phucngodev/Qwen3.5-9B-MTP


# wait when resolve https://github.com/ggml-org/llama.cpp/pull/26608
# hf download --max-workers=$(nproc) AtomicChat/Ling-3.0-flash-NVFP4-GGUF --include "*AD-NVFP4*"

# need fork llama.cpp
# Bonsai 1 27B, still in cache (17.8G)
# hf download --max-workers=$(nproc) prism-ml/Ternary-Bonsai-27B-gguf --include="*Q8*" --include="*Q4*" --include="*Q2_0*" --include="*BF16*"

# Bonsai 2 27B ternary g128 (98.2% of FP16 avg at 1.72 bpw), needs PrismML-Eng/llama.cpp fork (service bonsai, image llama.cpp:prism-full)
# PQ2_0 = 2-bit slots 7.21GB (Blackwell pick), PTQ1_0 = dense trits 5.95GB; stock llama.cpp rejects both (ggml types 142/143)
# no plain Q2_0 in this repo - stock loads Q2_0 silently producing garbage without Hadamard activation runtime
hf download --max-workers=$(nproc) prism-ml/Ternary-Bonsai-2-27B-gguf --include="*PQ2_0*" --include="*mmproj-Q8_0*"
# Bonsai 1 not used anymore (superseded by Bonsai 2)
hf cache rm -y model/prism-ml/Ternary-Bonsai-27B-gguf

# qwen3.5 for programming
hf download --max-workers=$(nproc) deepreinforce-ai/Ornith-1.0-35B-GGUF --include="*Q8*" --include="*Q4*"
hf download --max-workers=$(nproc) a4lg/Qwen3.5-35B-A3B-MTP-ONLY-GGUF --include="*BF16*"
hf download --max-workers=$(nproc) juan1995-dev/Qwen3.5-35B-A3B-mmproj-BF16-GGUF
hf download --max-workers=$(nproc) froggeric/Qwen-Fixed-Chat-Templates

# gemma4 removed 2026-12-02 (user decision), cache cleaned
# hf download --max-workers=$(nproc) unsloth/gemma-4-31B-it-qat-GGUF
hf cache rm -y model/unsloth/gemma-4-31B-it-qat-GGUF
# gemma-4-12B ini section commented (looks stupid, acceptance 0.5) - cache cleaned 2026-12-01
# hf download --max-workers=$(nproc) unsloth/gemma-4-12B-it-qat-GGUF
hf cache rm -y model/unsloth/gemma-4-12B-it-qat-GGUF
# hf download --max-workers=$(nproc) unsloth/gemma-4-26B-A4B-it-qat-GGUF
hf cache rm -y model/unsloth/gemma-4-26B-A4B-it-qat-GGUF
# yuxinlu1 gemma-4-12B-coder-fable5: no ini section, cache cleaned 2026-12-01
# hf download --max-workers=$(nproc) yuxinlu1/gemma-4-12B-coder-fable5-composer2.5-v1-GGUF --include="*Q8*"
# removed 2026-12-02 (gemma4 dropped), cache cleaned
# hf download --max-workers=$(nproc) mradermacher/Gemma-4-Novelist-31B-i1-GGUF --include="*Q4_K_M*"
hf cache rm -y model/mradermacher/Gemma-4-Novelist-31B-i1-GGUF
# obsolete Qwen3.6 (superseded by Qwen3.8), cache cleaned 2026-12-02
# hf download --max-workers=$(nproc) unsloth/Qwen3.6-27B-MTP-GGUF  --include="*UD-Q4_K_XL*" --include="*mmproj*"
# hf download --max-workers=$(nproc) unsloth/Qwen3.6-35B-A3B-MTP-GGUF --include="*UD-Q4_K_XL*" --include="*mmproj*"
# empero-ai/Qwen3.8-35B-A3B-Distill = Qwen3.8 frontier distill into Qwen3.6-35B-A3B MoE arch
# (30 Gated DeltaNet + 10 full-attn layers, 256 experts top-8), reasoning model, vision inherited from Qwen3.6 base
# block_count=41 = 40 trunk + 1 full MTP block (blk.40 own attn+MoE + nextn.* tensors) -> embedded draft-mtp works,
# same tensor layout as unsloth/Qwen3.6-35B-A3B-MTP-GGUF, no external draft needed
# hf download --max-workers=$(nproc) empero-ai/Qwen3.8-35B-A3B-Distill-GGUF --include="*Q4_K_M*" --include="*mmproj*"
hf cache rm -y model/empero-ai/Qwen3.8-35B-A3B-Distill-GGUF
# hf download --max-workers=$(nproc) empero-ai/Qwythos-9B-Claude-Mythos-5-1M-GGUF --include="*MTP*Q8*" --include="*mmproj*"
hf cache rm -y model/empero-ai/Qwythos-9B-Claude-Mythos-5-1M-GGUF

hf cache rm -y model/MaralGPT/MaralGPT-Mythos-9B-2606-GGUF
hf cache rm -y model/Guilherme34/Firefly-v4-BetterGGUF
hf cache rm -y model/llmfan46/Qwen3.5-35B-A3B-uncensored-heretic-v2-Native-MTP-Preserved-NVFP4-GGUF
hf cache rm -y model/catlilface/Gemma-4-26B-A4B-NVFP4-GGUF

# medicine
# medgemma-2-26B-A4B-it (Google, MoE 26B / 4B active, multimodal), unsloth UD-Q4_K_XL + BF16 mmproj
# card https://huggingface.co/unsloth/medgemma-2-26B-A4B-it-GGUF
hf download --max-workers=$(nproc) unsloth/medgemma-2-26B-A4B-it-GGUF --include "medgemma-2-26B-A4B-it-UD-Q4_K_XL.gguf" --include "mmproj-BF16.gguf"
# not used in any serving config, cache cleaned 2026-11-09
# hf download --max-workers=$(nproc) mradermacher/AntAngelMed-i1-GGUF --include="*Q4_K_M*" --include="*imatrix*"
hf cache rm -y model/mradermacher/AntAngelMed-i1-GGUF

# hf download --max-workers=$(nproc) CISCai/gemma-4-31B-it-NVFP4-turbo-GGUF
hf cache rm -y model/CISCai/gemma-4-31B-it-NVFP4-turbo-GGUF
# hf download --max-workers=$(nproc) mudler/Qwen3.6-35B-A3B-APEX-GGUF --include="*mmproj*" --include="*I-Quality*" --include="*I-Mini*"
hf cache rm -y model/mudler/Qwen3.6-35B-A3B-APEX-GGUF

hf cache rm -y model/noctrex/Qwen3.6-35B-A3B-MXFP4_MOE-GGUF
hf cache rm -y model/noctrex/Qwen3.5-35B-A3B-MXFP4_MOE-GGUF

hf cache rm -y model/noctrex/Qwen3.5-35B-A3B-Claude-4.6-Opus-Reasoning-Distilled-MXFP4_MOE-GGUF
hf cache rm -y model/noctrex/LFM2-24B-A2B-MXFP4_MOE-GGUF


hf cache rm -y model/unsloth/Qwen3.6-35B-A3B-GGUF
hf cache rm -y model/unsloth/Qwen3.6-27B-GGUF

hf cache rm -y model/unsloth/Qwen3.5-35B-A3B-GGUF
hf cache rm -y model/unsloth/Qwen3.5-27B-GGUF


hf cache rm -y model/danielcherubini/Qwen3.5-DeltaCoder-9B-GGUF
hf cache rm -y model/mradermacher/Nemotron-Cascade-2-30B-A3B-i1-GGUF
hf cache rm -y model/Exil01/Qwen3.5-35B-Uncensored-YaRN-1M
hf cache rm -y model/Ex0bit/Qwen3.5-122B-A10B-PRISM-LITE-GGUF
# Ex0bit PRISM-PRO GGUF: no ini section, cache cleaned 2026-12-01 (was models--Ex0bit--Qwen3.5-122B-A10B-PRISM-PRO-GGUF)
hf cache rm -y model/unsloth/gemma-4-31B-it-GGUF
hf cache rm -y model/OpenMOSE/Qwen3.5-REAP-97B-A10B-GGUF
hf cache rm -y model/Exil01/Qwen3.5-27B-Opus-v2-YaRN-1M
hf cache rm -y model/Biomanticus/RYS-Qwen3.5-27B-gguf
hf cache rm -y model/unsloth/Qwen3.5-122B-A10B-GGUF
hf cache rm -y model/Qwen/Qwen3-Coder-Next-GGUF

# hf download --max-workers=$(nproc) mradermacher/Strand-Rust-Coder-14B-v1-GGUF --include "*Q8_0*"
hf cache rm -y model/mradermacher/Strand-Rust-Coder-14B-v1-GGUF

hf cache rm -y model/dinerburger/Qwen3.5-27B-GGUF
hf cache rm -y model/lmstudio-community/Qwen3.5-27B-GGUF

hf cache rm -y model/unsloth/GLM-4.7-Flash-GGUF
hf cache rm -y model/DavidAU/GLM-4.7-Flash-Uncensored-Heretic-NEO-CODE-Imatrix-MAX-GGUF
hf cache rm -y model/cturan/IQuest-Coder-V1-40B-Instruct-GGUF


hf cache rm -y model/noctrex/MiniMax-M2-REAP-139B-A10B-MXFP4_MOE-GGUF
hf cache rm -y model/rushyrush/MiniMax-M2.1-REAP-139B-A10B-GGUF

hf cache rm -y model/noctrex/Qwen3-Next-80B-A3B-Instruct-1M-MXFP4_MOE-GGUF


hf cache rm -y model/noctrex/GLM-4.6V-MXFP4_MOE-GGUF
hf cache rm -y model/unsloth/Devstral-2-123B-Instruct-2512-GGUF

hf cache rm -y model/mradermacher/GLM-4.6-REAP-218B-A32B-Derestricted-i1-GGUF

hf cache rm -y model/bartowski/zai-org_GLM-4.7-GGUF
hf cache rm -y model/AaryanK/MiniMax-M2.1-GGUF

# just for fun, Russian Chat models
# hf download --max-workers=$(nproc) ai-sage/GigaChat3.1-10B-A1.8B-GGUF --include="*q8*"
hf cache rm -y model/ai-sage/GigaChat3.1-10B-A1.8B-GGUF
# hf download --max-workers=$(nproc) t-tech/T-pro-it-2.1-GGUF --include="*Q4_K_M*"
hf cache rm -y model/t-tech/T-pro-it-2.1-GGUF

## for vllm & sglang safetensors
# chisel-nvfp4-dflash2-replay recipe (https://github.com/yuanlin2004/chisel-spark-recipes),
# 65.1 t/s decode on DGX Spark: unsloth NVFP4 target 13GB + Chisel DFlash2 NVFP4 drafter 1.3GB
# vllm:chisel image + docker/vllm-configs/qwen3.8-27b-chisel-nvfp4.yaml
# removed 2026-12-02: chisel draft vocab is English-only (ASCII), Russian draft
# acceptance collapses - upstream issue https://github.com/yuanlin2004/chisel-spark-recipes/issues/1
# (details: https://github.com/bidual/awesome-dgx-spark/issues/12) ;
# cache cleaned, vllm config yaml kept
# hf download --max-workers=$(nproc) unsloth/Qwen3.8-27B-NVFP4
hf cache rm -y model/unsloth/Qwen3.8-27B-NVFP4
# removed 2026-12-02 (obsolete), cache cleaned - vllm config yaml kept
# hf download --max-workers=$(nproc) yuanlin2004/Qwen3.8-27B-Chisel-DFlash2-NVFP4-drafter
hf cache rm -y model/yuanlin2004/Qwen3.8-27B-Chisel-DFlash2-NVFP4-drafter
# Recursive Flint for vLLM (vllm/vllm-openai:flint-arm64-cu130 image, vllm PR #62938):
# NVFP4 GGUF 23GB runs W4A16 via Marlin on GB10/sm_120 (custom SM100 kernels don't apply),
# config+tokenizer come from the BF16 repo (--hf-config-path/--tokenizer RecursiveSI/flint)
# flint-nvfp4-gguf: cache cleaned 2026-12-02 (config dormant, image dies on weight load; re-download if vllm PR #62938 gets fixed)
# hf download --max-workers=$(nproc) RecursiveSI/flint-nvfp4-gguf
hf download --max-workers=$(nproc) RecursiveSI/flint --include "*.json" --include "*.jinja" --include "sglang/*"
# https://github.com/MiaAI-Lab/Qwen3.8-Flash-Next-Single-DGX-Spark single DGX Spark recipe
# needs patches from MiaAI-Lab repo + packed PLE table (~27GB extra, built on first launch)
# hf download --max-workers=$(nproc) Mia-AiLab/Qwen3.8-Flash-Next-NVFP4
hf cache rm -y model/Mia-AiLab/Qwen3.8-Flash-Next-NVFP4
# obsolete Qwen3.6/3.5 batch removed 2026-12-02 (user decision)
hf cache rm -y model/AEON-7/Qwen3.6-27B-AEON-Ultimate-Uncensored-Multimodal-NVFP4-MTP-XS
hf cache rm -y model/z-lab/Qwen3.6-27B-DFlash
hf cache rm -y model/z-lab/Qwen3.6-35B-A3B-DFlash
hf cache rm -y model/Qwen/Qwen3.6-35B-A3B-FP8
hf cache rm -y model/RedHatAI/Qwen3.6-35B-A3B-NVFP4
hf cache rm -y model/nvidia/Qwen3.6-35B-A3B-NVFP4
hf cache rm -y model/unsloth/Qwen3.6-27B-MTP-GGUF
hf cache rm -y model/unsloth/Qwen3.6-35B-A3B-MTP-GGUF
# hf download --max-workers=$(nproc) AEON-7/Qwen3.6-27B-AEON-Ultimate-Uncensored-Multimodal-NVFP4-MTP-XS
# hf download --max-workers=$(nproc) z-lab/Qwen3.6-27B-DFlash
# hf download --max-workers=$(nproc) AEON-7/Qwen3.6-35B-A3B-heretic-NVFP4
hf cache rm -y model/AEON-7/Qwen3.6-35B-A3B-heretic-NVFP4
# hf download --max-workers=$(nproc) z-lab/Qwen3.6-35B-A3B-DFlash
hf cache rm -y model/nvidia/NVIDIA-Nemotron-Labs-3-Puzzle-75B-A9B-NVFP4

# Ricursive Ripple-65B-Preview (dense 65B, 80 layers = 4 SWA-1024 + 1 NoPE full-attn per 5,
# native 2M ctx), TerminalBench 2.1 = 80.52 - strongest <100B agentic coder
# NVFP4 checkpoint 57.2GB (ModelOpt: NVFP4 MLP + BF16 attention/KV, no fp8 KV allowed)
# + BF16 DFlash2 drafter 4GB (acceptance 7.34 mean @15 draft tokens, GSM8K)
# native vLLM support via vllm PR #65745 (merged 2026-11-05, needs vllm >= 0.33.0 nightly;
# no trust-remote-code - RicursiveConfig is built-in), official recipe recipes/models/ricursiveAI/
# config docker/vllm-configs/ripple-65b-preview-nvfp4.yaml
# removed 2026-12-02 (user decision), cache cleaned - vllm config yaml kept
# hf download --max-workers=$(nproc) ricursiveAI/Ripple-65B-Preview-NVFP4
# hf download --max-workers=$(nproc) ricursiveAI/Ripple-65B-Preview-DFlash2
hf cache rm -y model/ricursiveAI/Ripple-65B-Preview-NVFP4
hf cache rm -y model/ricursiveAI/Ripple-65B-Preview-DFlash2

# KRAFTON Raon-1-mini (28.8B MoE, 4.3B active = 6 routed + 1 shared of 128 experts, 25 layers =
# 18 Raon Delta Attention + 7 gated MLA, NoPE, 262K ctx), NVFP4 checkpoint 17.5GB + DFlash2
# draft 1.4GB, needs the krafton-ai/vllm fork (vllm:raon, Dockerfile.vllm.raon.spark)
# config docker/vllm-configs/raon-1-mini-nvfp4.yaml
hf download --max-workers=$(nproc) KRAFTON/Raon-1-mini-nvfp4
hf download --max-workers=$(nproc) KRAFTON/Raon-1-mini-dflash2

# todo 1M context - doesn't work (stuck/OOMKilled per .env), cache cleaned 2026-11-09
# hf download --max-workers=$(nproc) poolside/Laguna-S-2.1-NVFP4
# hf download --max-workers=$(nproc) poolside/Laguna-S-2.1-DFlash-NVFP4
hf cache rm -y model/poolside/Laguna-S-2.1-NVFP4
hf cache rm -y model/poolside/Laguna-S-2.1-DFlash-NVFP4
# 256k context
# hf download --max-workers=$(nproc) nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-NVFP4
hf cache rm -y model/nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-NVFP4
# removed 2026-12-02 (NVFP4 path dropped), cache cleaned - vllm config yaml kept
# hf download --max-workers=$(nproc) nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-NVFP4-DSpark
hf cache rm -y model/nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-NVFP4-DSpark
# 1-3 t/s generation, why so slow? - dead experiment, cache cleaned 2026-11-09
# hf download --max-workers=$(nproc) nvidia/Gemma-4-31B-IT-NVFP4
hf cache rm -y model/nvidia/Gemma-4-31B-IT-NVFP4

# 131k context
# hf download --max-workers=$(nproc) Inferact/Muse-Glimmer-30B-NVFP4-W4A4
hf cache rm -y model/Inferact/Muse-Glimmer-30B-NVFP4-W4A4


# https://github.com/Avarok-Cybersecurity/atlas/issues/106
# hf download --max-workers=$(nproc) Qwen/Qwen3.6-35B-A3B-FP8
# https://github.com/Avarok-Cybersecurity/atlas/issues/106
# hf download --max-workers=$(nproc) RedHatAI/Qwen3.6-35B-A3B-NVFP4 --exclude="*score*" --exclude="*eval_ever*"
# https://github.com/Avarok-Cybersecurity/atlas/issues/107
# hf download --max-workers=$(nproc) nvidia/Qwen3.6-35B-A3B-NVFP4
hf cache rm -y model/Qwen/Qwen3.5-35B-A3B-FP8
hf cache rm -y model/Qwen/Qwen3.5-27B-FP8
# hf download --max-workers=$(nproc) selimaktas/Qwen3.5-27B-Claude-4.6-Opus-Reasoning-Distilled-v2-NVFP4A16


# hf download --max-workers=$(nproc) LilaRest/gemma-4-31B-it-NVFP4-turbo
hf cache rm -y model/LilaRest/gemma-4-31B-it-NVFP4-turbo
hf cache rm -y model/sakamakismile/Huihui-Qwen3.6-27B-abliterated-NVFP4-MTP

# hf download --max-workers=$(nproc) AxionML/Qwen3.5-35B-A3B-NVFP4
hf cache rm -y model/AxionML/Qwen3.5-35B-A3B-NVFP4
hf cache rm -y model/ig1/Qwen3-Next-80B-A3B-Instruct-NVFP4

# hf download --max-workers=$(nproc) cyankiwi/GLM-4.7-Flash-AWQ-8bit
hf cache rm -y model/cyankiwi/GLM-4.7-Flash-AWQ-8bit
# vLLM only - require polarquant
# removed 2026-12-02 (obsolete Qwen3.5), cache cleaned - vllm config yaml kept
# hf download --max-workers=$(nproc) caiovicentino1/Qwopus3.5-27B-v3-PolarQuant-Q5
hf cache rm -y model/caiovicentino1/Qwopus3.5-27B-v3-PolarQuant-Q5
# vLLM only - require paroquant
# removed 2026-12-02 (obsolete), cache cleaned - vllm config yaml kept
# hf download --max-workers=$(nproc) z-lab/gemma-4-31B-it-PARO
hf cache rm -y model/z-lab/gemma-4-31B-it-PARO

# hf download --max-workers=$(nproc) unsloth/Qwen3-Next-80B-A3B-Instruct-bnb-4bit
hf cache rm -y model/unsloth/Qwen3-Next-80B-A3B-Instruct-bnb-4bit
# hf download --max-workers=$(nproc) nvidia/NVIDIA-Nemotron-3-Nano-30B-A3B-FP8
hf cache rm -y model/nvidia/NVIDIA-Nemotron-3-Nano-30B-A3B-FP8
# rnj-1 not used anywhere (noctrex rnj GGUF already removed), cache cleaned 2026-11-09
# hf download --max-workers=$(nproc) EssentialAI/rnj-1-instruct
hf cache rm -y model/EssentialAI/rnj-1-instruct

# hf download --max-workers=$(nproc) ArliAI/GLM-4.5-Air-Derestricted-GPTQ-Int4-Int8-Mixed
hf cache rm -y model/ArliAI/GLM-4.5-Air-Derestricted-GPTQ-Int4-Int8-Mixed

# hf download --max-workers=$(nproc) Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8
hf cache rm -y model/Qwen/Qwen3-Coder-30B-A3B-Instruct-FP8

## single GGUF can be used with vLLM + llama.cpp

# hf download --max-workers=$(nproc) noctrex/Nemotron-3-Nano-30B-A3B-MXFP4_MOE-GGUF
hf cache rm -y model/noctrex/Nemotron-3-Nano-30B-A3B-MXFP4_MOE-GGUF

# hf download --max-workers=$(nproc) noctrex/MiroThinker-v1.5-30B-MXFP4_MOE-GGUF
hf cache rm -y model/noctrex/MiroThinker-v1.5-30B-MXFP4_MOE-GGUF

# hf download --max-workers=$(nproc) noctrex/HyperNova-60B-MXFP4_MOE-GGUF
hf cache rm -y model/noctrex/HyperNova-60B-MXFP4_MOE-GGUF

# hf download --max-workers=$(nproc) juanml82/Huihui-Qwen3-Next-80B-A3B-Thinking-abliterated-gguf
hf cache rm -y model/juanml82/Huihui-Qwen3-Next-80B-A3B-Thinking-abliterated-gguf

# hf download --max-workers=$(nproc) bartowski/Nanbeige_Nanbeige4-3B-Thinking-2511-GGUF --include "*Q8_0*"
hf cache rm -y model/bartowski/Nanbeige_Nanbeige4-3B-Thinking-2511-GGUF

## embedding models
# ini section [endyjasmi/Qwen3-Embedding-8B] commented - cache cleaned 2026-12-01
# hf download --max-workers=$(nproc) endyjasmi/Qwen3-Embedding-8B-Q4_K_M-GGUF
hf cache rm -y model/endyjasmi/Qwen3-Embedding-8B-Q4_K_M-GGUF
# aiteza Qwen3-VL-Embedding-8B: no ini section, cache cleaned 2026-12-01
# hf download --max-workers=$(nproc) aiteza/Qwen3-VL-Embedding-8B-GGUF
hf download --max-workers=$(nproc) sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2

# decision system1 models
# native decision models (embedding-model wrappers with decision head) from llama.cpp PR #29818
# https://github.com/ggml-org/llama.cpp/pull/29818 (merged 2026-10-02), served via POST /v1/systemone
# classification only - NO text generation; three question types: choice / score / noul
# needs llama.cpp with server-decision.cpp (image llama.cpp:spark-full rebuilt from b12360 2026-11-13)
# laya = convaiinnovations/laya (BERT-like), 0.42GB Q8_0, up to 255 choice options,
#   whole prompt evaluated in ONE ubatch -> ubatch-size must cover the full prompt
# ai-games uses LiquidAI/d1-2B (compose default LLM_DECISION_MODEL) - ggml-org sections commented, cache cleaned 2026-12-02
# hf download --max-workers=$(nproc) ggml-org/Laya-GGUF --include "*Q8_0*"
# julia-1 = SupersonicLabs/Julia-1, smallest one, 0.16GB Q8_0
# DOESN'T LOAD in stock llama.cpp (checked b12202/b12360): "metaspace prepend_scheme 'always'
# is not supported for BPE vocab" - ini section commented until upstream fix, cache cleaned 2026-12-01
# hf download --max-workers=$(nproc) ggml-org/Julia-1-GGUF --include "*Q8_0*"
hf cache rm -y model/ggml-org/Julia-1-GGUF
# lev = interfaze-ai/lev (Qwen3.5-4B base), zero-shot classification, 4.17GB Q8_0
# hf download --max-workers=$(nproc) ggml-org/lev-GGUF --include "*Q8_0*"
# openjev = openjev/openjev, MULTIMODAL decision model (vision via mmproj, CC BY-NC 4.0 - non-commercial),
#   26.6GB Q8_0 + mmproj 0.59GB, up to 52 choice options
# hf download --max-workers=$(nproc) ggml-org/OpenJev-GGUF --include "*Q8_0*"
# kev-4b = jaredpalmer/kev-4b (Qwen3.5-4B-Base), text classification, 4.18GB Q8_0
# hf download --max-workers=$(nproc) ggml-org/Kev-4B-GGUF --include "*Q8_0*"
# d1-2b = LiquidAI/d1-2B (LFM3-VL-2B hybrid conv/attention), MULTIMODAL decision model
#   (text+images, mmproj for vision), 128k ctx (reliable to ~64k), 1.85GB Q8_0 + mmproj 0.20GB
hf download --max-workers=$(nproc) LiquidAI/d1-2B-GGUF --include "*Q8_0*"

## image models ComfyUI
# hf download --max-workers=$(nproc) Comfy-Org/Qwen-Image-Edit_ComfyUI --include "*2511_fp8*" --include "*loras*"
# hf download --max-workers=$(nproc) Comfy-Org/Qwen-Image-Layered_ComfyUI
hf cache rm -y model/Comfy-Org/Qwen-Image-Layered_ComfyUI
# hf download --max-workers=$(nproc) Comfy-Org/flux2-dev --exclude "*bf16*"
# hf download --max-workers=$(nproc) lightx2v/Qwen-Image-Edit-2511-Lightning --exclude "*bf16*"
# hf download --max-workers=$(nproc) unsloth/Qwen-Image-Edit-2511-GGUF --include="*Q4_K_M*"

## video+image models ComfyUI + diffusers custom nodes
# hf download --max-workers=$(nproc) kandinskylab/Kandinsky-5.0-I2V-Pro-distilled-5s-Diffusers
# hf download --max-workers=$(nproc) kandinskylab/Kandinsky-5.0-T2V-Pro-distilled-5s-Diffusers
# hf download --max-workers=$(nproc) kandinskylab/Kandinsky-5.0-I2I-Lite-sft-Diffusers
# hf download --max-workers=$(nproc) kandinskylab/Kandinsky-5.0-T2I-Lite-sft-Diffusers

# animation + video
# hf download --max-workers=$(nproc) Wan-AI/Wan2.2-Animate-14B
hf cache rm -y model/Wan-AI/Wan2.2-Animate-14B
# hf download --max-workers=$(nproc) lightx2v/Wan2.2-Lightning

# ComfyUI media models cleanup 2026-11-09 (not used, ~495GB freed):
hf cache rm -y model/kandinskylab/Kandinsky-5.0-T2V-Pro-distilled-5s-Diffusers
hf cache rm -y model/kandinskylab/Kandinsky-5.0-I2V-Pro-distilled-5s-Diffusers
hf cache rm -y model/kandinskylab/Kandinsky-5.0-T2I-Lite-sft-Diffusers
hf cache rm -y model/kandinskylab/Kandinsky-5.0-I2I-Lite-sft-Diffusers
hf cache rm -y model/microsoft/TRELLIS.2-4B
hf cache rm -y model/inclusionAI/LLaDA-Image-Turbo
hf cache rm -y model/h94/IP-Adapter
hf cache rm -y model/ResembleAI/chatterbox
hf cache rm -y model/ResembleAI/chatterbox-turbo
# LLM leftovers: no active download line / ini section, vllm profile dead (sglang issue #20973)
hf cache rm -y model/Qwen/Qwen3-Next-80B-A3B-Instruct-GGUF
hf cache rm -y model/Kbenkhaled/Qwen3.5-35B-A3B-NVFP4

# guard models to avoid inference attacks
hf download --max-workers=$(nproc) geoffmunn/Qwen3Guard-Stream-8B --include="*Q4_K_M*"

#VLM
# long horizon text
# (typo fix 2026-11-09: repo id was missing the noctrex/ prefix, rm never fired)
hf cache rm -y model/noctrex/Jan-v2-VL-max-MXFP4_MOE-GGUF
hf cache rm -y model/noctrex/Qwen3-VL-30B-A3B-Thinking-1M-MXFP4_MOE-GGUF

# Voice
hf download --max-workers=$(nproc) onnx-community/chatterbox-multilingual-ONNX

# OCR
# hf download --max-workers=$(nproc) deepseek-ai/DeepSeek-OCR
hf cache rm -y model/deepseek-ai/DeepSeek-OCR
hf download --max-workers=$(nproc) deepseek-ai/DeepSeek-OCR-2
hf download --max-workers=$(nproc) PaddlePaddle/PaddleOCR-VL-1.5

# small interesting LLMs
# LiquidAI LFM2.5-24B-A2B = hybrid MoE (24B total / 2.45B active, 64 experts top-4,
# 40 layers = 30 double-gated short conv + 10 GQA, native 131k ctx), agentic post-train
# (RL inside OpenClaw/Hermes/Pi/OpenCode), card https://huggingface.co/LiquidAI/LFM2.5-24B-A2B
# + harness-hub claude-code LoRA (RL inside Claude Code, 37MB F16 adapter GGUF, 18.7M params),
# applied via lora-scaled in llama.cpp.models.ini - card pairs it with Q8_0 ("good default"),
# Q4_K_M "works but drifts further from what the adapter learned against"
hf download --max-workers=$(nproc) LiquidAI/LFM2.5-24B-A2B-GGUF --include "LFM2.5-24B-A2B-Q4_K_M.gguf" --include "LFM2.5-24B-A2B-Q8_0.gguf"
hf download --max-workers=$(nproc) harness-hub/LFM2.5-24B-A2B-claude-code-GGUF --include "*.gguf"
hf cache rm -y model/LiquidAI/LFM2-2.6B-Exp-GGUF
# (typo fix 2026-11-09: missing trailing F, rm never fired)
hf cache rm -y model/noctrex/rnj-1-instruct-GGUF
hf cache rm -y model/tiiuae/Falcon-H1R-7B-GGUF


# to have the same /models in all configs outside docker and inside docker
sudo mkdir -p /models
sudo ln -sfn ${HOME}/.cache/huggingface /models/huggingface
sudo chown -R ${USER}:${USER} /models

hf cache prune
hf cache ls

# ─── Qwen4-35B-A3B (2026-12-04, three-engine benchmark) ───
# GGUF: unsloth UD-Q4_K_XL + engram Q8_0 (--ple table upgrade) + mmproj-BF16 + embedded MTP
# needs llama.cpp PR #33626 (b12973+); card recipe: --ple -ngl 999 -fa on --jinja,
# draft-mtp n-max 2 (DGX card: 62.8 plain / 81.3 n-max1 / 84.9 code n-max3)
hf download --max-workers=$(nproc) unsloth/Qwen4-35B-A3B-GGUF --include "UD-Q4_K_XL/*" --include "MTP/*" --include "mmproj-BF16.gguf" --include "engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file"
for f in ${HOME}/.cache/huggingface/hub/models--unsloth--Qwen4-35B-A3B-GGUF/snapshots/*/engram/*.gguf_file; do
  [ -e "${f}" ] && mv "${f}" "${f%.gguf_file}.gguf"
done
# NVFP4 safetensors for sglang (RadixArk, experts-only W4A4 + FP8 PLE, 46.9GB) and
# vllm (local-inference-lab, modelopt_mixed NVFP4/MXFP8/FP8, 45.7GB incl 19.1GB PLE table)
# configs: docker/sglang-configs/qwen4-35b-a3b-nvfp4.yaml + docker/vllm-configs/qwen4-35b-a3b-nvfp4.yaml
hf download --max-workers=$(nproc) RadixArk/Qwen4-35B-A3B-NVFP4
hf download --max-workers=$(nproc) local-inference-lab/Qwen4-35B-A3B-NVFP4
# Chungulus Q8_0 removed 2026-12-07 (60GB): A/B on GB10 (FA q8_0-q8_0 whitelist build vs
# FORCE_MMQ build, identical args, uncached 7.4k prompt) showed NO gain - prefill 1700-1749
# vs 1681-1718 t/s, decode 50.7 vs 49.3-50.7 t/s, within noise. Q8_0 has no embedded MTP.
# hf download --max-workers=$(nproc) Chungulus/Qwen4-35B-A3B-Q8_0-GGUF --include "*.gguf"

# ─── BerryLM-OS (rwb-ai, ru/en, Apache-2.0, 256k ctx) ───
# Q4_K_M 11.3GB + DFlash2-BF16 drafter 0.8GB (card: 1.6-2.05x decode, n-max MUST be 7)
# needs llama.cpp PR #30234 (BerryLM support, OPEN 2026-12-10) - stock build cannot load it
# card https://huggingface.co/rwb-ai/BerryLM-OS-GGUF
hf download --max-workers=$(nproc) rwb-ai/BerryLM-OS-GGUF --include "BerryLM-OS-Q4_K_M.gguf" --include "BerryLM-OS-DFlash2-BF16.gguf"

# sojufx NVFP4 checkpoint (safetensors, mistral load-format) for the nemochonk-vllm
# compose service - Mistral's vLLM fork image (build-nemochonk-vllm-docker.sh), recipe
# https://github.com/sojufx/Mistral5-NemoChonk-Nano-NVFP4-DGX-Spark (card: ~87 t/s
# single / ~200 t/s @4 users, prefill ~4540 t/s @22k, 1M ctx)
hf download --max-workers=$(nproc) sojufx/NemoChonk-Nano-95B-A7B-Preview-NVFP4

# ─── NemoChonk Nano 95B-A7B Preview (Nu0p, Mistral 5 Nano derivative) ───
# nemochonk arch: MoE 95.2B total / ~6.7B active (10 of 512 routed experts + 1 shared),
# MXFP4 routed experts converted to GGML NVFP4 (per-expert F32 scales), 1M ctx native,
# vision (BF16 mmproj) + native MTP draft block embedded, Tekken tokenizer (262k vocab)
# card https://huggingface.co/Nu0p/NemoChonk-Nano-95B-A7B-Preview-NVFP4-GGUF (66.2GB total)
# needs llama.cpp master (nemochonk arch PR #35028 + built-in MTP PR #35052, merged
# 2026-12-17/18 - NOT in release v1.2.0) -> image llama.cpp:nemochonk-spark
# (build-llama.cpp-nemochonk-cuda13-docker.sh); open PR #35025 = recurrent replay in GDP
# layers (not required to load/run)
# card recipe: --jinja --reasoning-effort low --spec-type draft-mtp --spec-draft-n-max 3
# commented 2026-12-19: lost the A/B to the unsloth UD-Q4_K_XL quant (prefill 645 vs
# 774 t/s, decode 49.8 vs 74.5 t/s @9.8k), cache cleaned
# hf download --max-workers=$(nproc) Nu0p/NemoChonk-Nano-95B-A7B-Preview-NVFP4-GGUF --include "NemoChonk-Nano-95B-A7B-Preview-NVFP4-MTP.gguf" --include "mmproj-NemoChonk-Nano-95B-A7B-Preview-BF16.gguf"
hf cache rm -y model/Nu0p/NemoChonk-Nano-95B-A7B-Preview-NVFP4-GGUF
# unsloth UD-Q4_K_XL re-quant of the same model (53.4GB, 2 shards) + external MTP draft
# Q8_0 3.5GB + mmproj-BF16 - A/B vs the Nu0p NVFP4 single-file conversion above
hf download --max-workers=$(nproc) unsloth/NemoChonk-Nano-95B-A7B-Preview-GGUF --include "UD-Q4_K_XL/*" --include "mtp-NemoChonk-Nano-95B-A7B-Preview-Q8_0.gguf" --include "mmproj-BF16.gguf"

# ─── Nemotron-Labs-Cascade-3-30B-A3B GGUF (netprojects) ───
# finetune of nvidia/Nemotron-3-Nano-30B-A3B-Base for agentic coding/tool use/reasoning,
# nemotron_h_moe: 52 layers = 23 Mamba-2 + 23 MoE (128 experts top-6) + 6 attention,
# ~30B total / ~3B active, 1M ctx native, thinking on by default (qwen3_coder XML tool calls),
# OpenMDW license. Q4_K_XL = unsloth UD-Q4_K_XL tensor layout with the repo's own imatrix
# (calibrated on coding/agent/debug/math answers), single 22.8GB file, no mmproj/draft
# card https://huggingface.co/netprojects/Nemotron-Labs-Cascade-3-30B-A3B-GGUF
hf download --max-workers=$(nproc) netprojects/Nemotron-Labs-Cascade-3-30B-A3B-GGUF --include "*Q4_K_XL*"

# ─── picom-codenv Qwen4-35B SGLang Spark bundle (2026-12-13) ───
# KL-QAT top-4 NVFP4 target + retrained DFlash2 drafter + 64K Marlin shortlist (~45GB)
# recipe https://github.com/picom-codenv/qwen4-35b-dgx-spark-sglang (cloned to
# ~/src/github.com/picom-codenv/qwen4-35b-dgx-spark-sglang), compose service sglang-qwen4-spark
hf download --max-workers=$(nproc) piconv/Qwen4-35B-A3B-NVFP4-DGX-Spark

# ─── RedHatAI/Qwen4-35B-A3B-NVFP4 for vllm (2026-12-23) ───
# ModelOpt NVFP4 (standard W4A16-ish MoE quant, unlike local-inference-lab mixed / piconv QAT)
# config docker/vllm-configs/qwen4-35b-a3b-nvfp4-redhat.yaml
hf download --max-workers=$(nproc) RedHatAI/Qwen4-35B-A3B-NVFP4
