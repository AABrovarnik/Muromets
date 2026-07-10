# OpenClaw Environment Review - 2026-07-10

## Summary

This OpenClaw workspace is a small Ubuntu VM suitable for orchestration, light coding tasks, reports, web/API work, and small local LLM experiments. It is not a strong local inference machine.

Recommendation: do not build a heavy local AI stack here yet. Add a minimal Ollama setup only if we want cheap/offline triage, summarization, simple code hints, embeddings, or privacy-preserving first passes. Keep cloud/Codex models for serious coding, architecture, long-context work, and high-risk tasks.

## Hardware And OS

- OS: Ubuntu 24.04.4 LTS.
- Kernel: Linux 6.8.0-134-generic.
- CPU: 4 vCPU, AMD EPYC-Rome under KVM.
- RAM: 7.8 GiB total, about 6.0 GiB available during the check.
- Swap: none.
- Disk: 77 GiB filesystem, about 73 GiB free.
- GPU: no `nvidia-smi` detected; no visible NVIDIA GPU.

## Installed Tooling

Available:

- Python 3.12.3.
- pip 24.0.
- Node.js v22.23.1.
- npm 10.9.8.
- git 2.43.0.
- OpenClaw gateway and Codex app-server are running through OpenClaw-managed installation paths.

Not found in `PATH`:

- `docker`, `docker-compose`.
- `ollama`.
- `llama-server`, `llama-cli`.
- `lmstudio`.
- `litellm`.
- `codex`.
- `openai`.
- `uv`, `pnpm`.

## Running Services / Network Notes

Observed listeners:

- OpenClaw gateway on `127.0.0.1:18789`.
- Internal uvicorn service on `127.0.0.1:8091`.
- SSH on `0.0.0.0:22` and `[::]:22`.
- Zabbix agent on `0.0.0.0:10050`.
- Local DNS resolver ports.

Recommendation: before broader use, do a separate host exposure/security check for SSH and Zabbix. I did not change firewall or service configuration during this review.

## Resource Observations

OpenClaw-related processes were active. Several `openclaw-hooks` processes showed high CPU during the review window. This may be transient tool activity, but it is worth watching during heavier automation.

Suggested follow-up check:

```bash
ps aux --sort=-%cpu | head -n 15
free -h
ss -tulpn
```

## Local LLM Feasibility

This VM can run small quantized CPU models. It should not be treated as a local high-performance model server.

Reasonable local model size:

- 1B-3B models: practical for cheap triage.
- 7B Q4 models: possible, but likely slow and memory-sensitive.
- 14B+ models: not recommended on this VM.
- GPU-oriented serving stacks like vLLM: not recommended without GPU.

No swap is configured. That is good for avoiding disk-thrashing surprises, but it also means oversized local models can fail hard instead of degrading slowly.

## Local LLM Deployment

Implemented after the initial review:

- Installed Ollama `0.31.2`.
- Enabled `ollama.service`.
- API available on `127.0.0.1:11434`.
- Added conservative systemd drop-in: `/etc/systemd/system/ollama.service.d/10-muromets-conservative.conf`.
- Confirmed CPU-only mode.

Configured environment:

```text
OLLAMA_HOST=127.0.0.1:11434
OLLAMA_KEEP_ALIVE=0
OLLAMA_MAX_LOADED_MODELS=1
OLLAMA_NUM_PARALLEL=1
OLLAMA_NO_CLOUD=true
```

Installed starter models:

- `qwen2.5-coder:1.5b` or another small coder model: quick code hints, simple scripts, low-risk refactors.
- `llama3.2:3b` or similar small instruct model: summaries, extraction, draft reports.
- `nomic-embed-text` or another small embedding model: local semantic search/RAG experiments.

```text
llama3.2:3b
qwen2.5-coder:1.5b
nomic-embed-text
```

Added wrapper and docs:

- `scripts/local-llm.sh`
- `docs/local-llm/ollama-starter.md`

Verification:

- `ollama --version` returned `0.31.2`.
- `/api/version` returned `0.31.2`.
- `scripts/local-llm.sh chat ...` returned `wrapper-ok`.
- `scripts/local-llm.sh code ...` returned `coder-ok`.
- `scripts/local-llm.sh embed ...` returned one embedding with dimension `768`.

## What Not To Add Yet

- Do not add a full Docker-based AI stack unless we need isolated services.
- Do not add vLLM on this VM without GPU.
- Do not keep many local models; disk is available, but model sprawl creates maintenance noise.
- Do not route sensitive/private data into third-party model APIs without explicit approval.
- Do not make local LLM mandatory for every task; it should be an optional cheap path.

## Recommended Decision Policy

Use local LLM when:

- The task is low-risk.
- The output is easy to verify.
- The task is summarization, extraction, draft generation, simple code hints, or classification.
- Privacy/offline/local-first matters.
- A rough first pass is useful before using a stronger model.

Use cloud/Codex model when:

- The task needs reliable coding across a repo.
- The task is architectural or ambiguous.
- The context is large.
- The cost of error is high.
- Tool use and verification are central.
- The work involves security, billing, secrets, or external actions.

Escalate model strength when:

- A cheap pass fails twice.
- The result is not easily verifiable.
- The task blocks important work.
- Weekly review shows repeated rework from underpowered model choices.

## Concrete Next Steps

Done:

- Installed Ollama.
- Pulled one small instruct model, one small coder model, and one embedding model.
- Added `scripts/local-llm.sh`.
- Added local LLM docs.

Still not done:

- No firewall/service config changed.
- No GitHub push performed.
- No swap configured.
- No security hardening of SSH/Zabbix performed.
