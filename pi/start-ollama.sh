#!/usr/bin/env bash
set -euo pipefail

# Start Ollama tuned for 16GB Apple Silicon (M5 base) + Pi coding agent
# - Flash attention + q8_0 KV cache halves context memory usage
# - 32k context window for multi-file coding without hitting swap
# - OLLAMA_KEEP_ALIVE=-1 keeps model + prefix cache warm until toggled off

MODEL="${1:-qwen3.5:9b}"

if ! pgrep -x "ollama" >/dev/null 2>&1; then
  echo "Starting Ollama (32k context, flash attention, q8_0 KV cache, keep_alive=-1)..."
  OLLAMA_FLASH_ATTENTION="1" \
  OLLAMA_KV_CACHE_TYPE="q8_0" \
  OLLAMA_CONTEXT_LENGTH="32768" \
  OLLAMA_KEEP_ALIVE="-1" \
  nohup /opt/homebrew/opt/ollama/bin/ollama serve >/tmp/ollama.log 2>&1 &

  for _ in {1..20}; do
    if curl -sf http://127.0.0.1:11434/ >/dev/null 2>&1; then
      break
    fi
    sleep 0.25
  done
fi

if ! /opt/homebrew/bin/ollama list | awk '{print $1}' | grep -qx "$MODEL"; then
  echo "Pulling $MODEL..."
  /opt/homebrew/bin/ollama pull "$MODEL"
fi

# Pre-warm the model into GPU memory in the background
nohup curl -sf http://127.0.0.1:11434/api/generate \
  -d "{\"model\":\"$MODEL\",\"keep_alive\":-1}" >/dev/null 2>&1 &

echo "Ollama is ready with $MODEL."
