#!/usr/bin/env bash
# Usage: ./speak.sh <kokoro|chatterbox|qwen3> "text" output.wav
set -euo pipefail
cd "$(dirname "$0")"
MODEL="${1:?model required}"; TEXT="${2:?text required}"; OUT="${3:?output file required}"
case "$MODEL" in
  kokoro)     PY=venv-kokoro/bin/python ;;
  chatterbox) PY=venv-chatterbox/bin/python ;;
  qwen3)      PY=venv-qwen/bin/python ;;
  *) echo "unknown model: $MODEL" >&2; exit 1 ;;
esac
exec "$PY" speak.py "$MODEL" "$TEXT" "$OUT"
