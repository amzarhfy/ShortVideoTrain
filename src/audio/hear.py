"""Time every word in recorded clips with VoiceStudio's listening model (faster-whisper small, MIT).

Runs in VoiceStudio's own Python (voices.py starts it):  python hear.py JOBS.json
JOBS.json is the one speak.py takes. Writes [[word, start, end], ...] next to each clip, as .json.
"""
import glob, json, os, sys
from pathlib import Path

from faster_whisper import WhisperModel

path = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\OmniVoice\hf_cache\models--Systran--faster-whisper-small\snapshots\*"))[0]
model = WhisperModel(path, device="cpu", compute_type="int8", cpu_threads=4)
for j in json.load(open(sys.argv[1], encoding="utf-8")):
    out = Path(j["out"]).with_suffix(".json")
    if not out.exists():
        parts, _ = model.transcribe(j["out"], language="en", word_timestamps=True, initial_prompt=j["text"])
        out.write_text(json.dumps([[w.word.strip(), w.start, w.end] for p in parts for w in p.words]), "utf-8")
