#!/usr/bin/env bash
# The emotional-range test: Hamlet's "To be, or not to be" in all three voices.
# Runs sequentially — on small RAM, never run these models in parallel.
set -euo pipefail
cd "$(dirname "$0")"
TEXT="To be, or not to be, that is the question. Whether it is nobler in the mind to suffer the slings and arrows of outrageous fortune, or to take arms against a sea of troubles, and by opposing, end them. To die, to sleep, no more. And by a sleep to say we end the heartache, and the thousand natural shocks that flesh is heir to. It is a consummation devoutly to be wished. To die, to sleep. To sleep, perchance to dream. Ay, there is the rub!"
mkdir -p samples
time ./speak.sh kokoro     "$TEXT" samples/hamlet-1-kokoro.wav
time ./speak.sh chatterbox "$TEXT" samples/hamlet-2-chatterbox.wav
time ./speak.sh qwen3      "$TEXT" samples/hamlet-3-qwen3.wav
ls -lh samples/hamlet-*
