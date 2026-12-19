# Three Voices on a Potato 🥔🎙️

Run **three modern voice AI (text-to-speech) models** on a small home server —
**no GPU, ~8 GB RAM, CPU only**. Fully offline after setup. No cloud, no subscription.

| Model | Character | Speed on a small CPU |
|---|---|---|
| [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) | Clear, natural, everyday voice | Near-instant (~15–20 s for a long paragraph, incl. load) |
| [Chatterbox Turbo](https://github.com/resemble-ai/chatterbox) | Expressive, can clone a voice from a short sample | ~1–3 minutes per paragraph |
| [Qwen3-TTS 0.6B](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-0.6B-CustomVoice) | Best acting quality, follows emotion directions | Several minutes per paragraph |

## Quick start

```bash
git clone https://github.com/sandeepkumar1101/three-voices-cpu.git
cd three-voices-cpu
./setup.sh            # installs everything (uv + 3 isolated venvs + models)
```

Then make it speak:

```bash
./speak.sh kokoro     "May the Force be with you."            out-kokoro.wav
./speak.sh chatterbox "May the Force be with you."            out-chatterbox.wav
./speak.sh qwen3      "May the Force be with you."            out-qwen3.wav
```

Or the full emotional test — Hamlet:

```bash
./hamlet.sh   # generates hamlet-1-kokoro.wav, hamlet-2-chatterbox.wav, hamlet-3-qwen3.wav
```

## Why three separate environments?

The models pin conflicting library versions (especially PyTorch). `setup.sh`
gives each model its own virtual environment with **CPU-only PyTorch**, so
nothing fights and no multi-GB CUDA download happens. This is the part most
guides skip — and the part that actually breaks.

## Hardware notes

- Tested on: Ubuntu, CPU-only, 7.6 GB RAM.
- Run **one model at a time** on small RAM. Qwen3 alone uses ~4 GB.
- First run downloads model weights (Kokoro ~350 MB; Chatterbox and Qwen3
  fetch from Hugging Face). After that, everything works offline.

## Known quirks handled in the scripts

- Chatterbox pins an old CUDA PyTorch — installed with `--no-deps` against
  CPU-only torch instead.
- Chatterbox's watermark library (`resemble-perth`) can load as `None` and
  crash generation — `speak.py` patches it with a no-op.
- `sox` / `flash-attn` warnings from Qwen3 are harmless on CPU.

## Licenses

This repo's scripts are MIT. The models keep their own licenses:
Kokoro (Apache-2.0), Chatterbox (MIT), Qwen3-TTS (Apache-2.0).
Only clone voices you have permission to clone.
