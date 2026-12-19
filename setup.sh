#!/usr/bin/env bash
# Set up Kokoro + Chatterbox Turbo + Qwen3-TTS on a CPU-only machine.
# Each model gets its own venv because they pin conflicting versions.
set -euo pipefail
cd "$(dirname "$0")"

# 1. uv (fast Python package manager) ---------------------------------------
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

mkdir -p models samples

# 2. Kokoro (ONNX, lightest) -------------------------------------------------
echo "== Kokoro =="
[ -d venv-kokoro ] || uv venv venv-kokoro --python 3.12
uv pip install --python venv-kokoro/bin/python kokoro-onnx soundfile
[ -f models/kokoro-v1.0.onnx ] || curl -L -o models/kokoro-v1.0.onnx \
  https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
[ -f models/voices-v1.0.bin ] || curl -L -o models/voices-v1.0.bin \
  https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin

# CPU-only PyTorch wheel index (avoids multi-GB CUDA downloads)
TORCH_INDEX="https://download.pytorch.org/whl/cpu"

# 3. Chatterbox Turbo ---------------------------------------------------------
echo "== Chatterbox =="
[ -d venv-chatterbox ] || uv venv venv-chatterbox --python 3.12
uv pip install --python venv-chatterbox/bin/python --index-url "$TORCH_INDEX" torch torchaudio
# chatterbox-tts pins torch==2.6.0 (CUDA); install without deps, add the rest manually
uv pip install --python venv-chatterbox/bin/python --no-deps chatterbox-tts soundfile
uv pip install --python venv-chatterbox/bin/python \
  "numpy>=1.24,<2.0" librosa pyloudnorm transformers diffusers conformer \
  safetensors s3tokenizer spacy-pkuseg pykakasi omegaconf huggingface-hub tokenizers
uv pip install --python venv-chatterbox/bin/python --no-deps resemble-perth

# 4. Qwen3-TTS ----------------------------------------------------------------
echo "== Qwen3-TTS =="
[ -d venv-qwen ] || uv venv venv-qwen --python 3.12
uv pip install --python venv-qwen/bin/python --index-url "$TORCH_INDEX" torch torchaudio
uv pip install --python venv-qwen/bin/python qwen-tts soundfile

echo
echo "Done. Try:  ./speak.sh kokoro \"Hello from a potato server.\" hello.wav"
echo "Note: Chatterbox/Qwen3 download weights from Hugging Face on first run."
