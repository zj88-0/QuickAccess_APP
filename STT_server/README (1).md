# SingVoice STT API
### Multilingual Speech-to-Text for Singapore — English, Mandarin & Singlish

---

## What's in this folder

| File | Purpose |
|---|---|
| `main.py` | FastAPI server — the API your Flutter app calls |
| `requirements.txt` | Python packages to install |
| `test_api.py` | Automated test suite (run after server starts) |
| `flutter_client.dart` | Drop-in Dart service class for your Flutter app |

---

## Step-by-Step Setup Guide

### Step 1 — Prerequisites

Make sure you have:
- Python 3.9 or newer (`python --version`)
- `pip` package manager
- `ffmpeg` installed on your system:
  - **Ubuntu/Debian:** `sudo apt install ffmpeg`
  - **macOS:** `brew install ffmpeg`
  - **Windows:** Download from https://ffmpeg.org/download.html and add to PATH

---

### Step 2 — Install Python dependencies

```bash
# Create a virtual environment (recommended)
python -m venv venv
source venv/bin/activate        # macOS/Linux
venv\Scripts\activate           # Windows

# Install all packages
pip install -r requirements.txt
```

The first run will also download the Whisper `small` model (~244 MB). This happens automatically.

---

### Step 3 — Start the API server

```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

- `--host 0.0.0.0` lets your phone (Flutter app) reach the server on your LAN
- `--reload` auto-restarts when you edit `main.py` (remove this in production)

You'll see:
```
INFO: Pre-loading Whisper 'small' model on startup …
INFO: Model loaded successfully.
INFO: Application startup complete.
INFO: Uvicorn running on http://0.0.0.0:8000
```

Visit `http://localhost:8000/docs` for the interactive API playground.

---

### Step 4 — Run the test suite

In a **second terminal** (with venv active):

```bash
python test_api.py
```

All tests should show ✅. To test with a real audio file:

```bash
python test_api.py path/to/your_audio.wav
```

---

### Step 5 — Connect your Flutter app

1. Copy `flutter_client.dart` to your Flutter project at `lib/services/stt_service.dart`

2. Add these dependencies to `pubspec.yaml`:
   ```yaml
   dependencies:
     http: ^1.2.0
     path: ^1.9.0
     flutter_sound: ^9.2.13
     permission_handler: ^11.3.0
   ```

3. Update the server IP in `flutter_client.dart`:
   ```dart
   static const String _baseUrl = 'http://YOUR_SERVER_IP:8000';
   ```
   Find your server IP with `ipconfig` (Windows) or `ifconfig` (Mac/Linux).
   Your phone and server must be on the **same Wi-Fi network**.

4. Call the service in your widget:
   ```dart
   final result = await SingVoiceSTTService.transcribe(
     audioFile,
     elderlyMode: true,
   );
   print(result.text);
   ```

---

## API Reference

### POST `/transcribe`
Upload an audio file and get back the transcription.

**Form fields:**

| Field | Type | Default | Description |
|---|---|---|---|
| `audio` | File | required | WAV, MP3, M4A, OGG, FLAC, WebM |
| `model_size` | string | `small` | `tiny` / `base` / `small` / `medium` / `large` |
| `elderly_mode` | boolean | `true` | Enables SG prompt + better beam search |
| `language` | string | auto | Force `en`, `zh`, etc. or leave blank |
| `task` | string | `transcribe` | `transcribe` or `translate` (to English) |

**Response:**
```json
{
  "transcription_id": "uuid",
  "text": "帮我 book Grab 去 polyclinic lah",
  "detected_language": "zh",
  "confidence": 0.91,
  "processing_time_ms": 1240,
  "segments": [{ "id": 0, "start": 0.0, "end": 3.5, "text": "..." }],
  "singlish_hints": ["Mandarin detected (6 characters)", "Singlish particles detected"],
  "is_code_switched": true
}
```

### GET `/health`
Check if the server and model are running.

### GET `/models`
List all available Whisper model sizes and which are currently loaded.

---

## Ways to Improve Accuracy

### 1. Use a Larger Model
Switch from `small` to `medium` or `large` for significantly better accuracy, especially for elderly voices. Trade-off: slower.

```python
# In main.py startup_event(), change:
get_model("medium")
```

### 2. Add More Singlish Corrections
Edit the `SINGLISH_CORRECTIONS` dictionary in `main.py` to add terms you hear incorrectly transcribed:

```python
SINGLISH_CORRECTIONS = {
    "want a not": "want or not",
    "go ther": "go there",
    # Add more from your users' feedback
}
```

### 3. Fine-Tune with IMDA National Speech Corpus
For production-grade Singlish accuracy, fine-tune Whisper on real Singaporean speech:

```bash
pip install transformers datasets accelerate evaluate jiwer
```

```python
# Pseudocode workflow:
from transformers import WhisperForConditionalGeneration, WhisperProcessor
from datasets import load_dataset

# 1. Load NSC Part 3 (Spontaneous Dialogue) from IMDA
#    Apply at: https://www.imda.gov.sg/how-we-can-help/national-speech-corpus

# 2. Load base Whisper from Hugging Face
model = WhisperForConditionalGeneration.from_pretrained("openai/whisper-small")
processor = WhisperProcessor.from_pretrained("openai/whisper-small")

# 3. Fine-tune using Trainer API (see HuggingFace Whisper fine-tuning notebook)
# 4. Save and load your fine-tuned model in main.py
```

### 4. Language Tagging per Segment
Install `codeswitch` for per-word language identification after transcription:

```bash
pip install codeswitch
```

```python
from codeswitch.codeswitch import LanguageIdentification
lid = LanguageIdentification('en-zh')
result = lid.identify("Book Grab 我要去 polyclinic")
# [{'word': 'Book', 'label': 'en'}, {'word': '我要去', 'label': 'zh'}, ...]
```

### 5. Noise Reduction for Elderly Voices
Add `noisereduce` for cleaner audio, especially from phone microphones:

```bash
pip install noisereduce
```

```python
import noisereduce as nr
# In preprocess_audio():
audio = nr.reduce_noise(y=audio, sr=16000, stationary=True)
```

### 6. NVIDIA GPU Acceleration
If your server has a GPU, install the CUDA version of PyTorch:

```bash
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
```
Whisper will auto-detect and use it — expect 5–10× speedup.

---

## Testing Checklist for Accuracy

| Scenario | Test audio to record |
|---|---|
| Pure English (SG accent) | "I want to go to Tampines MRT" |
| Pure Mandarin | "我要去看医生" |
| Code-switching | "帮我 book Grab, I need to go polyclinic lah" |
| Singlish particles | "Can or not? I very tired already lor" |
| Elderly slow speech | Ask a senior family member to record naturally |
| Noisy background | Record near a TV or fan |
| Phone call quality | Record through a phone microphone |

Track Word Error Rate (WER) across scenarios:
```bash
pip install jiwer
python -c "
from jiwer import wer
reference = 'I want to go to Tampines MRT'
hypothesis = 'I want to go to Tampines'   # what the model returned
print(f'WER: {wer(reference, hypothesis):.1%}')
"
```

---

## Production Deployment Tips

1. **Use HTTPS**: Put Nginx or Caddy in front with a TLS certificate
2. **API key auth**: Add `X-API-Key` header check to protect the endpoint
3. **Rate limiting**: Use `slowapi` to prevent abuse
4. **Docker**: Package everything in a container for easy deployment
5. **Model serving**: For high traffic, use Triton Inference Server instead of loading Whisper in FastAPI directly
