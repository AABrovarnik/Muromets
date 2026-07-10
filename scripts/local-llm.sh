#!/usr/bin/env bash
set -euo pipefail

OLLAMA_HOST="${OLLAMA_HOST:-http://127.0.0.1:11434}"
CHAT_MODEL="${LOCAL_LLM_CHAT_MODEL:-llama3.2:3b}"
CODE_MODEL="${LOCAL_LLM_CODE_MODEL:-qwen2.5-coder:1.5b}"
EMBED_MODEL="${LOCAL_LLM_EMBED_MODEL:-nomic-embed-text}"

usage() {
  cat <<'USAGE'
Usage:
  scripts/local-llm.sh status
  scripts/local-llm.sh models
  scripts/local-llm.sh chat "prompt"
  scripts/local-llm.sh code "prompt"
  scripts/local-llm.sh embed "text"

Environment overrides:
  OLLAMA_HOST=http://127.0.0.1:11434
  LOCAL_LLM_CHAT_MODEL=llama3.2:3b
  LOCAL_LLM_CODE_MODEL=qwen2.5-coder:1.5b
  LOCAL_LLM_EMBED_MODEL=nomic-embed-text
USAGE
}

json_escape() {
  python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))'
}

generate() {
  local model="$1"
  local prompt="$2"
  local escaped
  escaped="$(printf '%s' "$prompt" | json_escape)"
  curl -fsS "$OLLAMA_HOST/api/generate" \
    -H 'Content-Type: application/json' \
    -d "{\"model\":\"$model\",\"prompt\":$escaped,\"stream\":false}" \
    | python3 -c 'import json,sys; print(json.load(sys.stdin).get("response",""), end="")'
  printf '\n'
}

embed() {
  local text="$1"
  local escaped
  escaped="$(printf '%s' "$text" | json_escape)"
  curl -fsS "$OLLAMA_HOST/api/embed" \
    -H 'Content-Type: application/json' \
    -d "{\"model\":\"$EMBED_MODEL\",\"input\":$escaped}" \
    | python3 -c 'import json,sys; d=json.load(sys.stdin); e=d.get("embeddings") or []; print({"count": len(e), "dim": len(e[0]) if e else 0})'
}

cmd="${1:-}"
case "$cmd" in
  status)
    curl -fsS "$OLLAMA_HOST/api/version"
    printf '\n'
    ;;
  models)
    ollama list
    ;;
  chat)
    [ "$#" -ge 2 ] || { usage; exit 2; }
    generate "$CHAT_MODEL" "$2"
    ;;
  code)
    [ "$#" -ge 2 ] || { usage; exit 2; }
    generate "$CODE_MODEL" "$2"
    ;;
  embed)
    [ "$#" -ge 2 ] || { usage; exit 2; }
    embed "$2"
    ;;
  -h|--help|help|"")
    usage
    ;;
  *)
    usage
    exit 2
    ;;
esac
