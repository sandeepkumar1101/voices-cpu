#!/usr/bin/env python3
"""Speak text with one of the two models. Run via speak.sh (picks the venv)."""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def kokoro(text: str, out: str) -> None:
    import soundfile as sf
    from kokoro_onnx import Kokoro

    k = Kokoro(
        os.path.join(HERE, "models/kokoro-v1.0.onnx"),
        os.path.join(HERE, "models/voices-v1.0.bin"),
    )
    samples, sr = k.create(text, voice="af_heart", speed=1.0, lang="en-us")
    sf.write(out, samples, sr)


def chatterbox(text: str, out: str) -> None:
    import soundfile as sf

    # resemble-perth can load as None and crash generation; patch with a no-op.
    import perth

    class _Dummy:
        def apply_watermark(self, wav, sample_rate=None):
            return wav

    if getattr(perth, "PerthImplicitWatermarker", None) is None:
        perth.PerthImplicitWatermarker = _Dummy

    from chatterbox.tts_turbo import ChatterboxTurboTTS

    m = ChatterboxTurboTTS.from_pretrained(device="cpu")
    wav = m.generate(text)
    sf.write(out, wav.squeeze().numpy(), m.sr)


MODELS = {"kokoro": kokoro, "chatterbox": chatterbox}

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("model", choices=MODELS)
    p.add_argument("text")
    p.add_argument("out")
    a = p.parse_args()
    MODELS[a.model](a.text, a.out)
    print(f"OK {a.model} -> {a.out}", file=sys.stderr)
