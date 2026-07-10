# Local LLM Starter

This workspace has a conservative Ollama setup for cheap local first passes.

## Installed Service

- Service: `ollama.service`
- API: `http://127.0.0.1:11434`
- Version checked: `0.31.2`
- Mode: CPU-only, no visible GPU
- Conservative drop-in: `/etc/systemd/system/ollama.service.d/10-muromets-conservative.conf`

Configured environment:

```text
OLLAMA_HOST=127.0.0.1:11434
OLLAMA_KEEP_ALIVE=0
OLLAMA_MAX_LOADED_MODELS=1
OLLAMA_NUM_PARALLEL=1
OLLAMA_NO_CLOUD=true
```

## Installed Models

```text
llama3.2:3b
qwen2.5-coder:1.5b
nomic-embed-text
```

Use local models for:

- cheap first-pass summaries;
- extraction and classification;
- simple drafting;
- simple code hints;
- local embeddings and small RAG experiments.

Do not use them as the final authority for:

- architecture decisions;
- security-sensitive work;
- billing/admin actions;
- complex repository-wide coding;
- anything where an error is expensive and hard to verify.

## Wrapper

From the repository root:

```bash
scripts/local-llm.sh status
scripts/local-llm.sh models
scripts/local-llm.sh chat "Reply with exactly: ok"
scripts/local-llm.sh code "Write a tiny bash function that trims whitespace."
scripts/local-llm.sh embed "Muromets local embeddings check"
```

Override models when needed:

```bash
LOCAL_LLM_CHAT_MODEL=llama3.2:3b scripts/local-llm.sh chat "Summarize this..."
LOCAL_LLM_CODE_MODEL=qwen2.5-coder:1.5b scripts/local-llm.sh code "Explain this diff..."
```

## Policy

Default to local LLM only when the task is low-risk and easy to verify. Escalate to Codex/cloud models when quality, context, reliability, or risk requires it.
