"""
test_stt_api.py  —  Test suite for SingVoice STT API
Run: python test_stt_api.py
Requires: requests, numpy, soundfile
"""

import io
import time
import json
import struct
import math
import requests
import numpy as np

BASE_URL = "http://localhost:8000"

# ── Helper: generate a synthetic WAV in memory ─────────────────────────────────

def generate_sine_wav(frequency=440, duration=2.0, sample_rate=16000) -> bytes:
    """Create a simple sine-wave WAV (silent placeholder for tests without real audio)."""
    num_samples = int(sample_rate * duration)
    t = np.linspace(0, duration, num_samples, endpoint=False)
    wave = (np.sin(2 * math.pi * frequency * t) * 32767 * 0.3).astype(np.int16)

    buf = io.BytesIO()
    # WAV header
    data_size = num_samples * 2
    buf.write(b"RIFF")
    buf.write(struct.pack("<I", 36 + data_size))
    buf.write(b"WAVE")
    buf.write(b"fmt ")
    buf.write(struct.pack("<IHHIIHH", 16, 1, 1, sample_rate, sample_rate * 2, 2, 16))
    buf.write(b"data")
    buf.write(struct.pack("<I", data_size))
    buf.write(wave.tobytes())
    return buf.getvalue()


def print_result(label: str, ok: bool, detail: str = ""):
    icon = "✅" if ok else "❌"
    print(f"  {icon}  {label}", f"— {detail}" if detail else "")


# ── Test 1: Health check ───────────────────────────────────────────────────────

def test_health():
    print("\n── Test 1: Health Check ──────────────────────────────────")
    r = requests.get(f"{BASE_URL}/health", timeout=5)
    ok = r.status_code == 200 and r.json()["status"] == "ok"
    print_result("API is alive", ok, f"status={r.status_code}")
    data = r.json()
    print_result("Model loaded", data.get("model_loaded", False))
    print_result("Device info received", "device" in data, data.get("device"))


# ── Test 2: Transcription with synthetic audio ─────────────────────────────────

def test_transcription_synthetic():
    print("\n── Test 2: Transcription (synthetic audio) ──────────────")
    wav_bytes = generate_sine_wav()
    r = requests.post(
        f"{BASE_URL}/transcribe",
        files={"audio": ("test.wav", wav_bytes, "audio/wav")},
        data={"model_size": "small", "elderly_mode": "true"},
        timeout=60,
    )
    ok = r.status_code == 200
    print_result("HTTP 200 received", ok, str(r.status_code))
    if ok:
        data = r.json()
        print_result("transcription_id present", "transcription_id" in data)
        print_result("text field present", "text" in data)
        print_result("processing_time_ms present", "processing_time_ms" in data,
                     f"{data.get('processing_time_ms')}ms")
        print_result("segments present", isinstance(data.get("segments"), list))
        print(f"     Detected language : {data.get('detected_language')}")
        print(f"     Confidence        : {data.get('confidence')}")
        print(f"     Transcribed text  : {data.get('text', '')[:80]!r}")


# ── Test 3: Transcription with a real audio file (optional) ───────────────────

def test_transcription_real_file(path: str):
    print(f"\n── Test 3: Real Audio File — {path} ─────────────────────")
    with open(path, "rb") as f:
        audio_bytes = f.read()
    ext = path.rsplit(".", 1)[-1]
    mime = {"wav": "audio/wav", "mp3": "audio/mpeg", "m4a": "audio/mp4"}.get(ext, "audio/wav")

    start = time.time()
    r = requests.post(
        f"{BASE_URL}/transcribe",
        files={"audio": (f"audio.{ext}", audio_bytes, mime)},
        data={"elderly_mode": "true", "model_size": "small"},
        timeout=120,
    )
    elapsed = int((time.time() - start) * 1000)

    ok = r.status_code == 200
    print_result("HTTP 200 received", ok, str(r.status_code))
    if ok:
        data = r.json()
        print(f"     Text              : {data['text']}")
        print(f"     Language          : {data['detected_language']}")
        print(f"     Code-switched     : {data['is_code_switched']}")
        print(f"     Singlish hints    : {data['singlish_hints']}")
        print(f"     Round-trip time   : {elapsed}ms (server: {data['processing_time_ms']}ms)")
    else:
        print(f"     Error: {r.text[:200]}")


# ── Test 4: Invalid file type ──────────────────────────────────────────────────

def test_invalid_file_type():
    print("\n── Test 4: Invalid File Type ────────────────────────────")
    r = requests.post(
        f"{BASE_URL}/transcribe",
        files={"audio": ("doc.pdf", b"fake pdf content", "application/pdf")},
        data={"model_size": "small"},
        timeout=15,
    )
    ok = r.status_code == 415
    print_result("Returns 415 Unsupported Media Type", ok, str(r.status_code))


# ── Test 5: Empty audio ────────────────────────────────────────────────────────

def test_empty_audio():
    print("\n── Test 5: Empty Audio ──────────────────────────────────")
    r = requests.post(
        f"{BASE_URL}/transcribe",
        files={"audio": ("empty.wav", b"", "audio/wav")},
        data={"model_size": "small"},
        timeout=15,
    )
    ok = r.status_code == 400
    print_result("Returns 400 for empty file", ok, str(r.status_code))


# ── Test 6: Model listing ──────────────────────────────────────────────────────

def test_model_list():
    print("\n── Test 6: Model List ───────────────────────────────────")
    r = requests.get(f"{BASE_URL}/models", timeout=5)
    ok = r.status_code == 200
    print_result("Returns model list", ok)
    if ok:
        models = r.json().get("models", [])
        print_result(f"Returns {len(models)} model entries", len(models) >= 4)
        print(f"     Currently loaded : {r.json().get('loaded')}")


# ── Benchmark: latency across model sizes ─────────────────────────────────────

def benchmark_latency():
    print("\n── Benchmark: Latency by Model Size ─────────────────────")
    wav_bytes = generate_sine_wav(duration=5.0)
    for model in ["tiny", "base", "small"]:
        start = time.time()
        r = requests.post(
            f"{BASE_URL}/transcribe",
            files={"audio": ("bench.wav", wav_bytes, "audio/wav")},
            data={"model_size": model, "elderly_mode": "false"},
            timeout=120,
        )
        elapsed = int((time.time() - start) * 1000)
        if r.status_code == 200:
            srv = r.json()["processing_time_ms"]
            print(f"     {model:8s} — round-trip: {elapsed}ms  server: {srv}ms")
        else:
            print(f"     {model:8s} — FAILED ({r.status_code})")


# ── Main ───────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    import sys

    print("=" * 60)
    print("  SingVoice STT API — Test Suite")
    print("=" * 60)

    test_health()
    test_transcription_synthetic()
    test_invalid_file_type()
    test_empty_audio()
    test_model_list()
    benchmark_latency()

    # Optional: pass a real audio file path as argument
    if len(sys.argv) > 1:
        test_transcription_real_file(sys.argv[1])

    print("\n" + "=" * 60)
    print("  Done. Fix any ❌ above before deploying.")
    print("=" * 60)
