# Qwen4 Single-Spark patches

Recipe source: https://github.com/sxuff/qwen4-35b-a3b-single-spark (v2, GB10/SM121).

The patch files shipped in that repo (`patches/01-*.patch`, `patches/02-*.patch`) are
**flattened - all newlines were lost**, so `git apply` rejects them ("No valid patches
in input"). They were reconstructed as proper unified diffs:

- `01-hyperflare-helios-scheduler.patch` - applied by hand to `helios/src/scheduler*.rs`
  (scheduler.rs, checkpoints.rs, policy.rs, rounds.rs, utility.rs), then exported with
  `git diff` at commit 6de4d169. Adds env-gated behavior:
  - `FLARE_PREFILL_PRIORITY=<float>` - weight prefill lane in the scheduler utility fn
  - `FLARE_COLD_CHECKPOINT_PRIOR=1` - allow prefix snapshot capture on turn 1 after boot
  - `FLARE_SPEC_WIDTH_BY_BATCH=8:3,...` - pin speculative graph width per batch size
- `02-hyperflare-recipes-qwen4-dflash2-sm121.patch` - SM121 enablement for Qwen4-35B-A3B
  (H=2048) at commit 31b3156c:
  - new Triton kernels `_combine_norm_4x512`, `_ple_gate_norm_4x512`,
    `_ple_combine_output_4x512` (unmasked 512-chunk 4-CTA variants of the 5x512 kernels)
  - `hyperconnection_gate.py`: `_is_sm120` accepts (12,1); rank 256 eligible at rows>=1
  - PLE/gate call-site dispatch between 4x512 / 5x512 kernels by `hidden_size`
  - `recipe.py`: add `top_k: SamplingRange(1, 20)` sampling range

If the pinned upstream commits change, regenerate:
apply the changes by hand (or by hunk-aligner), then `git diff > <patchfile>`.
