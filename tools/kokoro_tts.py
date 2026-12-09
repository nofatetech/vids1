#!/usr/bin/env python3
"""Kokoro TTS for Vids1: local, open-weight (Apache-2.0), far more natural than Piper.

    tools/kokoro_tts.py install            # venv + model into ~/Apps/kokoro (GPU build if nvidia-smi works)
    tools/kokoro_tts.py --list             # installed voices
    tools/kokoro_tts.py say af_heart "Hello there." [-o out.wav] [--speed 1.0]   # audition
    tools/kokoro_tts.py sample [-o dir] [--langs abe] ["text with {name}"]      # one wav per voice
    tools/kokoro_tts.py serve              # used by Vids1 (domains/audio/tts.gd), see below

Characters and episodes pick a Kokoro voice with the `kokoro:` prefix, e.g.
`voices = { "en": "kokoro:af_heart" }` or `voices: { narrator: kokoro:bm_george }`.
The voice's first letter is its language: a = US English, b = British English, e = Spanish,
f = French, h = Hindi, i = Italian, p = Brazilian Portuguese (j/z, Japanese/Chinese, need extra
packages and aren't supported here). The second letter is f(emale) / m(ale).

serve: one process per render, so the model loads once (~10 s; then ~0.5 s a line on a GPU).
Reads one JSON request per line on stdin: {"text", "voice", "speed", "out"} plus optional
"blend" ({"bm_george": 0.3}: mixes voices; the base keeps 1 - the rest) and "style_gain" (>1 more
of the voice's character, <1 flatter; scaled from the average voice of its language); writes 16-bit mono
PCM (24 kHz) to "out" and answers one JSON line: {"ok": true, "rate": 24000} or
{"ok": false, "error": "..."}. Library/ONNX logs go to <out dir>/kokoro.log, never to stdout.

Install dir: ~/Apps/kokoro (override with VIDS_KOKORO_DIR). Nothing here goes in the repo.
"""
import json
import os
import shutil
import subprocess
import sys
import urllib.request

DIR = os.environ.get("VIDS_KOKORO_DIR") or os.path.join(os.path.expanduser("~"), "Apps", "kokoro")
MODEL = os.path.join(DIR, "models", "kokoro-v1.0.onnx")
VOICES = os.path.join(DIR, "models", "voices-v1.0.bin")
VOICE_LIST = os.path.join(DIR, "voices.txt")   # read by tts.gd to validate voice names
PY = os.path.join(DIR, "venv", "bin", "python")
RELEASE = "https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0"
SHA256 = {
    "kokoro-v1.0.onnx": "7d5df8ecf7d4b1878015a32686053fd0eebe2bc377234608764cc0ef3636a6c5",
    "voices-v1.0.bin": "bca610b8308e8d99f32e6fe4197e7ec01679264efed0cac9140fe9c29f1fbf7d",
}
LANGS = {"a": "en-us", "b": "en-gb", "e": "es", "f": "fr-fr", "h": "hi", "i": "it", "p": "pt-br"}
GPU_PKGS = ["onnxruntime-gpu", "nvidia-cudnn-cu12", "nvidia-cublas-cu12", "nvidia-cuda-runtime-cu12",
            "nvidia-cufft-cu12", "nvidia-curand-cu12", "nvidia-cuda-nvrtc-cu12"]


def lang_of(voice):
    lang = LANGS.get(voice[:1])
    if lang is None:
        raise ValueError(f"unsupported Kokoro voice '{voice}' (language letter '{voice[:1]}')")
    return lang


# --- install (runs under any python3; builds the venv) ---

def _fetch(name):
    import hashlib
    dest = os.path.join(DIR, "models", name)
    if os.path.exists(dest):
        return
    tmp = dest + ".part"
    req = urllib.request.Request(f"{RELEASE}/{name}", headers={"User-Agent": "vids1-voice-fetch"})
    h = hashlib.sha256()
    with urllib.request.urlopen(req, timeout=600) as r, open(tmp, "wb") as f:
        while chunk := r.read(1 << 20):
            f.write(chunk)
            h.update(chunk)
    if h.hexdigest() != SHA256[name]:
        os.remove(tmp)
        sys.exit(f"checksum mismatch for {name}: download removed")
    os.replace(tmp, dest)


def _has_gpu():
    try:
        return subprocess.run(["nvidia-smi", "-L"], capture_output=True, timeout=10).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def install():
    uv = shutil.which("uv")
    if not uv:
        sys.exit("install needs uv (https://docs.astral.sh/uv/)")
    os.makedirs(os.path.join(DIR, "models"), exist_ok=True)
    env = dict(os.environ, VIRTUAL_ENV=os.path.join(DIR, "venv"))
    if not os.path.exists(PY):
        subprocess.run([uv, "venv", "-q", "--python", "3.12", env["VIRTUAL_ENV"]], check=True)
    subprocess.run([uv, "pip", "install", "-q", "kokoro-onnx", "soundfile"], check=True, env=env)
    if _has_gpu():   # kokoro-onnx pulls the CPU onnxruntime; swap it for the CUDA build
        subprocess.run([uv, "pip", "uninstall", "-q", "onnxruntime"], env=env)
        # both wheels own the same `onnxruntime/` folder: reinstall so no file is left missing
        subprocess.run([uv, "pip", "install", "-q", "--reinstall-package", "onnxruntime-gpu", *GPU_PKGS],
                       check=True, env=env)
    for name in SHA256:
        _fetch(name)
    out = subprocess.run([PY, "-I", os.path.abspath(__file__), "--list"], capture_output=True, text=True, check=True)
    with open(VOICE_LIST, "w") as f:
        f.write(out.stdout)
    print(f"installed Kokoro in {DIR} ({'GPU' if _has_gpu() else 'CPU'}); {len(out.stdout.split())} voices")
    print("license: Apache-2.0 (hexgrad/Kokoro-82M weights and voices): fine for commercial videos")


# --- runtime (runs under the venv's python) ---

def _load():
    import onnxruntime as ort
    from kokoro_onnx import Kokoro
    providers = ["CPUExecutionProvider"]
    if "CUDAExecutionProvider" in ort.get_available_providers():
        try:
            ort.preload_dlls()   # CUDA/cuDNN from the nvidia-* wheels
        except Exception:
            pass
        providers.insert(0, "CUDAExecutionProvider")
    opts = ort.SessionOptions()
    opts.log_severity_level = 3
    sess = ort.InferenceSession(MODEL, sess_options=opts, providers=providers)
    return Kokoro.from_session(sess, VOICES)


def style_for(k, voice, blend=None, style_gain=1.0, _avg={}):
    """A voice's style vector, optionally blended with others and pushed from its language's average."""
    v = k.get_voice_style(voice)
    if blend:
        rest = sum(float(w) for w in blend.values())
        if not 0.0 <= rest < 1.0:
            raise ValueError(f"blend weights must add up to less than 1, got {rest}")
        v = (1.0 - rest) * v
        for name, w in blend.items():
            v = v + float(w) * k.get_voice_style(name)
    if abs(style_gain - 1.0) > 1e-3:
        letter = voice[:1]
        if letter not in _avg:
            import numpy as np
            _avg[letter] = np.mean([k.get_voice_style(n) for n in k.get_voices() if n[:1] == letter], axis=0)
        v = _avg[letter] + style_gain * (v - _avg[letter])
    return v


def _pcm16(samples):
    import numpy as np
    return (np.clip(samples, -1.0, 1.0) * 32767.0).astype("<i2").tobytes()


def serve():
    out = sys.stdout
    log = os.environ.get("VIDS_KOKORO_LOG")
    if log:   # keep ONNX/C++ chatter off the reply pipe (and off an undrained stderr pipe)
        fd = os.open(log, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o644)
        os.dup2(fd, 2)
    sys.stdout = sys.stderr
    k = _load()
    for line in sys.stdin:
        if not line.strip():
            continue
        try:
            req = json.loads(line)
            voice = req["voice"]
            style = style_for(k, voice, req.get("blend"), float(req.get("style_gain", 1.0)))
            samples, rate = k.create(req["text"], voice=style, speed=float(req.get("speed", 1.0)), lang=lang_of(voice))
            tmp = req["out"] + ".part"
            with open(tmp, "wb") as f:
                f.write(_pcm16(samples))
            os.replace(tmp, req["out"])
            reply = {"ok": True, "rate": rate}
        except Exception as e:   # one bad line must not kill the render's voice process
            reply = {"ok": False, "error": f"{type(e).__name__}: {e}"}
        out.write(json.dumps(reply) + "\n")
        out.flush()


def say(argv):
    import argparse
    import soundfile as sf
    p = argparse.ArgumentParser(prog="kokoro_tts.py say")
    p.add_argument("voice")
    p.add_argument("text")
    p.add_argument("-o", "--out", default="kokoro_say.wav")
    p.add_argument("--speed", type=float, default=1.0)
    a = p.parse_args(argv)
    samples, rate = _load().create(a.text, voice=a.voice, speed=a.speed, lang=lang_of(a.voice))
    sf.write(a.out, samples, rate)
    print(a.out)


def sample(argv):
    """A casting sampler: every voice of the chosen languages says a line, one wav each."""
    import argparse
    import soundfile as sf
    p = argparse.ArgumentParser(prog="kokoro_tts.py sample")
    p.add_argument("text", nargs="?", help="line to say; {name} becomes the voice's name")
    p.add_argument("-o", "--out", default="kokoro-sampler")
    p.add_argument("--langs", default="abe", help="language letters, e.g. abe = US, UK, Spanish")
    a = p.parse_args(argv)
    default = {"e": "¡Hola! Soy {name}. ¿Quién se comió la última galleta?"}
    os.makedirs(a.out, exist_ok=True)
    k = _load()
    for v in sorted(k.get_voices()):
        if v[:1] not in a.langs or v[:1] not in LANGS:
            continue
        line = (a.text or default.get(v[:1], "Hi, I'm {name}. You took the last cookie, didn't you?"))
        samples, rate = k.create(line.format(name=v.split("_", 1)[1].capitalize()), voice=v, lang=lang_of(v))
        sf.write(os.path.join(a.out, v + ".wav"), samples, rate)
        print(v)


def list_voices():
    for v in sorted(_load().get_voices()):
        if v[:1] in LANGS:
            print(v)


def _reexec_in_venv():
    """Runtime commands need the venv's packages: re-run there if we're on another python."""
    if os.path.realpath(sys.prefix) != os.path.realpath(os.path.join(DIR, "venv")):
        if not os.path.exists(PY):
            sys.exit("Kokoro isn't installed: run tools/kokoro_tts.py install")
        os.execv(PY, [PY, "-I", os.path.abspath(__file__), *sys.argv[1:]])


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "-h"
    if cmd == "install":
        install()
    elif cmd in ("serve", "say", "sample", "--list"):
        _reexec_in_venv()
        {"serve": serve, "--list": list_voices, "say": lambda: say(sys.argv[2:]),
         "sample": lambda: sample(sys.argv[2:])}[cmd]()
    else:
        print(__doc__)
        sys.exit(0 if cmd in ("-h", "--help") else 1)


if __name__ == "__main__":
    main()
