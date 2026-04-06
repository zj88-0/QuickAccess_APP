"""
SingVoice STT API v2 - Multilingual Speech-to-Text for Singapore
Fixes: hallucination on short audio, stronger SG context, multi-pass transcription,
       better audio preprocessing, no-speech detection, confidence filtering.
"""

import os
import re
import time
import uuid
import logging
import tempfile
from pathlib import Path
from typing import Optional

import whisper
import torch
import numpy as np
import librosa

from fastapi import FastAPI, File, UploadFile, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)

app = FastAPI(title="SingVoice STT API v2", version="2.0.0")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_credentials=True, allow_methods=["*"], allow_headers=["*"])

MODEL_CACHE: dict = {}

SINGAPORE_PROMPT = (
    "Transcript of a Singapore speaker, possibly elderly, recorded on a phone. "
    "Speaker may code-switch between English and Mandarin mid-sentence. "
    "Common Singlish: lah, leh, lor, meh, hor, sia, walao, aiyo, can or not, never mind. "
    "Common food words: hawker, kopitiam, char kway teow, bak chor mee, laksa, roti prata, teh tarik, kopi, economy rice. "
    "Common places: Toa Payoh, Bedok, Tampines, Jurong, Woodlands, Clementi, Bishan, Ang Mo Kio, Yishun, Sengkang, Punggol. "
    "Common transport: MRT, bus, Grab, taxi, EZ-Link. "
    "Common topics: polyclinic, hospital, doctor, medicine, family, HDB, void deck, market. "
    "Transcribe exactly what is said. Write Mandarin in Chinese characters. "
    "Do NOT add words not spoken. Do NOT guess missing words."
)

SINGLISH_CORRECTIONS = {
    r'\bla\b': 'lah',
    r'\ble\b': 'leh',
    r'(?i)\bamp mo kio\b': 'Ang Mo Kio',
    r'(?i)\bpoly clinic\b': 'polyclinic',
    r'(?i)\bpoly-clinic\b': 'polyclinic',
    r'(?i)\bgrab car\b': 'GrabCar',
    r'(?i)\bmrt station\b': 'MRT station',
    r'(?i)\bez link\b': 'EZ-Link',
    r'(?i)\bmedisave\b': 'Medisave',
    r'(?i)\bcpf\b': 'CPF',
    r'(?i)\bhdb\b': 'HDB',
}

HALLUCINATION_PATTERNS = [
    r"(?i)^thank(s| you)( for watching)?\.?$",
    r"(?i)^(please )?subscribe\.?$",
    r"(?i)^(www\.|http)",
    r"(?i)^[\s\.\,\!\?]+$",
    r"(?i)^(subtitles|captions|transcript)",
    r"(?i)^\[.*\]$",
    r"(?i)^(bye|goodbye|see you)\.?$",
    r"(?i)^(pinings|spy.c|alexa spy)",
]


class TranscriptionResult(BaseModel):
    transcription_id: str
    text: str
    detected_language: str
    confidence: float
    processing_time_ms: int
    segments: list
    singlish_hints: list[str]
    is_code_switched: bool
    warning: Optional[str] = None


class HealthResponse(BaseModel):
    status: str
    model_loaded: bool
    device: str
    cuda_available: bool


def preprocess_audio(audio_bytes: bytes, filename: str) -> tuple[np.ndarray, float]:
    suffix = Path(filename).suffix.lower() or ".wav"
    with tempfile.NamedTemporaryFile(suffix=suffix, delete=False) as tmp:
        tmp.write(audio_bytes)
        tmp_path = tmp.name
    try:
        audio, _ = librosa.load(tmp_path, sr=16000, mono=True)
        audio = librosa.effects.preemphasis(audio, coef=0.95)
        audio_trimmed, _ = librosa.effects.trim(audio, top_db=15)
        if len(audio_trimmed) / 16000 < 0.3:
            audio_trimmed = audio
        peak = np.max(np.abs(audio_trimmed))
        if peak > 0:
            audio_trimmed = audio_trimmed / peak * 0.95
        duration = len(audio_trimmed) / 16000
        logger.info("Audio ready: %.2fs", duration)
        return audio_trimmed, duration
    finally:
        os.unlink(tmp_path)


def is_hallucination(text: str) -> bool:
    t = text.strip()
    if not t or len(t) < 3:
        return True
    for pattern in HALLUCINATION_PATTERNS:
        if re.search(pattern, t):
            return True
    return False


def apply_corrections(text: str) -> str:
    for pattern, replacement in SINGLISH_CORRECTIONS.items():
        text = re.sub(pattern, replacement, text)
    return text


def detect_code_switching(text: str) -> tuple[bool, list[str]]:
    cjk = re.findall(r'[\u4e00-\u9fff\u3400-\u4dbf]', text)
    latin = re.findall(r'\b[a-zA-Z]{2,}\b', text)
    hints = []
    is_switched = len(cjk) > 0 and len(latin) > 0
    if cjk:
        hints.append(f"Mandarin detected ({len(cjk)} characters)")
    if any(p in text.lower() for p in ["lah", "leh", "lor", "meh", "hor", "sia", "walao", "aiyo"]):
        hints.append("Singlish particles detected")
    if any(w in text.lower() for w in ["polyclinic", "hdb", "mrt", "grab", "hawker", "kopitiam", "void deck"]):
        hints.append("Singapore vocabulary detected")
    return is_switched, hints


def get_model(model_size: str = "small") -> whisper.Whisper:
    if model_size not in MODEL_CACHE:
        device = "cuda" if torch.cuda.is_available() else "cpu"
        logger.info("Loading Whisper '%s' on %s ...", model_size, device)
        MODEL_CACHE[model_size] = whisper.load_model(model_size, device=device)
        logger.info("Model loaded.")
    return MODEL_CACHE[model_size]


def avg_logprob(result: dict) -> float:
    segs = result.get("segments", [])
    if not segs:
        return -999.0
    return float(np.mean([s.get("avg_logprob", -999) for s in segs]))


def transcribe_multipass(model, audio, duration, language, elderly_mode, task) -> dict:
    """
    3-pass strategy to reduce hallucination:
    Pass 1 - Full SG prompt + beam search (best for genuine SG speech)
    Pass 2 - Minimal prompt + greedy (fallback if pass 1 hallucinates)
    Pass 3 - Force detected language, no prompt (last resort)
    """
    base = {
        "task": task,
        "word_timestamps": False,
        "verbose": False,
        "no_speech_threshold": 0.6,
        "logprob_threshold": -1.0,
        "compression_ratio_threshold": 2.4,
    }
    if language:
        base["language"] = language

    # Pass 1
    logger.info("Pass 1: SG prompt + beam search")
    p1 = model.transcribe(audio, **{**base,
        "initial_prompt": SINGAPORE_PROMPT,
        "beam_size": 5, "best_of": 5,
        "temperature": [0.0, 0.2, 0.4],
        "condition_on_previous_text": True,
    })
    t1 = p1.get("text", "").strip()
    logger.info("Pass 1: %r (logprob=%.2f)", t1[:80], avg_logprob(p1))
    if t1 and not is_hallucination(t1):
        return p1

    # Pass 2
    logger.info("Pass 1 suspected hallucination. Pass 2: greedy, minimal prompt")
    p2 = model.transcribe(audio, **{**base,
        "initial_prompt": "Singapore English and Mandarin.",
        "beam_size": 1, "temperature": 0.0,
        "condition_on_previous_text": False,
    })
    t2 = p2.get("text", "").strip()
    logger.info("Pass 2: %r (logprob=%.2f)", t2[:80], avg_logprob(p2))
    if t2 and not is_hallucination(t2):
        return p2

    # Pass 3
    forced_lang = p1.get("language") or p2.get("language") or "en"
    logger.info("Pass 3: forced lang=%s, no prompt", forced_lang)
    p3 = model.transcribe(audio, **{**base,
        "language": forced_lang,
        "beam_size": 3,
        "temperature": [0.0, 0.4, 0.8],
        "condition_on_previous_text": False,
    })
    logger.info("Pass 3: %r (logprob=%.2f)", p3.get("text","")[:80], avg_logprob(p3))

    return p3 if avg_logprob(p3) > avg_logprob(p2) else p2


@app.on_event("startup")
async def startup_event():
    logger.info("Pre-loading Whisper 'small'...")
    get_model("small")
    logger.info("API ready.")


@app.get("/health", response_model=HealthResponse)
async def health_check():
    cuda = torch.cuda.is_available()
    return HealthResponse(status="ok", model_loaded="small" in MODEL_CACHE,
                          device="cuda" if cuda else "cpu", cuda_available=cuda)


@app.post("/transcribe", response_model=TranscriptionResult)
async def transcribe_audio(
    audio: UploadFile = File(...),
    model_size: str = Form("small"),
    language: Optional[str] = Form(None),
    elderly_mode: bool = Form(True),
    task: str = Form("transcribe"),
):
    allowed = {".wav", ".mp3", ".m4a", ".ogg", ".flac", ".webm", ".mp4"}
    ext = Path(audio.filename or "audio.wav").suffix.lower()
    if ext not in allowed:
        raise HTTPException(415, f"Unsupported file type '{ext}'")

    start_time = time.time()
    tid = str(uuid.uuid4())
    audio_bytes = await audio.read()
    if not audio_bytes:
        raise HTTPException(400, "Empty audio file.")

    try:
        audio_array, duration = preprocess_audio(audio_bytes, audio.filename or "audio.wav")
    except Exception as e:
        raise HTTPException(422, f"Audio processing error: {e}")

    warning = None
    if duration < 1.0:
        warning = f"Audio is very short ({duration:.1f}s). Accuracy may be low — speak for at least 2 seconds."

    try:
        model = get_model(model_size)
    except Exception as e:
        raise HTTPException(500, f"Model error: {e}")

    try:
        result = transcribe_multipass(model, audio_array, duration, language, elderly_mode, task)
    except Exception as e:
        logger.exception("Transcription failed")
        raise HTTPException(500, f"Transcription error: {e}")

    raw_text = result.get("text", "").strip()
    detected_lang = result.get("language", "unknown")
    segments = result.get("segments", [])

    final_text = apply_corrections(raw_text)
    is_switched, hints = detect_code_switching(final_text)

    if segments:
        lp = np.mean([s.get("avg_logprob", -1.0) for s in segments])
        confidence = round(float(np.clip(1.0 + lp, 0.0, 1.0)), 3)
    else:
        confidence = 0.0

    if confidence < 0.3 and not warning:
        warning = "Low confidence. Audio may be too noisy, quiet, or too short."

    processing_ms = int((time.time() - start_time) * 1000)
    logger.info("[%s] Done %dms | lang=%s | conf=%.2f | %r", tid, processing_ms, detected_lang, confidence, final_text[:80])

    clean_segs = [{
        "id": s.get("id"),
        "start": round(s.get("start", 0), 2),
        "end": round(s.get("end", 0), 2),
        "text": s.get("text", "").strip(),
        "avg_logprob": round(s.get("avg_logprob", 0), 3),
        "no_speech_prob": round(s.get("no_speech_prob", 0), 3),
    } for s in segments]

    return TranscriptionResult(
        transcription_id=tid, text=final_text,
        detected_language=detected_lang, confidence=confidence,
        processing_time_ms=processing_ms, segments=clean_segs,
        singlish_hints=hints, is_code_switched=is_switched, warning=warning,
    )


@app.get("/models")
async def list_models():
    return {"models": [
        {"name": "tiny",   "params": "39M",  "recommended_for": "fastest, quick demo"},
        {"name": "base",   "params": "74M",  "recommended_for": "fast testing"},
        {"name": "small",  "params": "244M", "recommended_for": "production — best balance"},
        {"name": "medium", "params": "769M", "recommended_for": "higher accuracy, slower"},
        {"name": "large",  "params": "1.5B", "recommended_for": "best accuracy, needs GPU"},
    ], "loaded": list(MODEL_CACHE.keys())}