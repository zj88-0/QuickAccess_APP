"""
test_simple.py — Simple test for SingVoice STT API
Run this AFTER starting your server with: uvicorn main:app --host 0.0.0.0 --port 8000
"""

import requests

BASE_URL = "http://localhost:8000"

# ── Test 1: Is server alive? ───────────────────────────────────────────────────
print("\n[1] Checking if server is running...")
try:
    r = requests.get(f"{BASE_URL}/health", timeout=5)
    data = r.json()
    print("    ✅ Server is UP")
    print(f"    Model loaded : {data['model_loaded']}")
    print(f"    Device       : {data['device']}")
except Exception as e:
    print(f"    ❌ Server not reachable: {e}")
    print("    → Make sure you ran: uvicorn main:app --host 0.0.0.0 --port 8000")
    exit()

# ── Test 2: Transcribe a real audio file ──────────────────────────────────────
print("\n[2] Transcribing audio file...")
print("    ⏳ This takes 1–3 minutes on CPU. Please wait...")

AUDIO_FILE = "p001-2.wav"   # ← PUT YOUR AUDIO FILE NAME HERE (same folder)

try:
    with open(AUDIO_FILE, "rb") as f:
        audio_bytes = f.read()

    r = requests.post(
        f"{BASE_URL}/transcribe",
        files={"audio": (AUDIO_FILE, audio_bytes, "audio/wav")},
        data={
            "model_size": "tiny",       # use tiny for fastest test
            "elderly_mode": "true",
            "task": "transcribe",
        },
        timeout=300,                    # 5 min timeout — enough for CPU
    )

    if r.status_code == 200:
        data = r.json()
        print(f"\n    ✅ Done!")
        print(f"    Text          : {data['text']}")
        print(f"    Language      : {data['detected_language']}")
        print(f"    Confidence    : {round(data['confidence'] * 100)}%")
        print(f"    Time taken    : {data['processing_time_ms']}ms")
        print(f"    Code-switched : {data['is_code_switched']}")
        if data['singlish_hints']:
            print(f"    Singlish hints: {', '.join(data['singlish_hints'])}")
    else:
        print(f"    ❌ Error {r.status_code}: {r.text}")

except FileNotFoundError:
    print(f"    ❌ File '{AUDIO_FILE}' not found.")
    print(f"    → Put a .wav file in the same folder as this script")
    print(f"    → Then change AUDIO_FILE at line 25 to match your filename")
except Exception as e:
    print(f"    ❌ Failed: {e}")

print("\nDone.\n")