#!/usr/bin/env bash
if pgrep -x "ollama" >/dev/null 2>&1; then
  echo "🦙 Ollama"
  echo "---"
  echo "Stop Ollama | bash=/usr/bin/pkill param1=-x param2=ollama terminal=false refresh=true"
fi
