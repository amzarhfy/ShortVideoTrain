"""Hears a finished video without being told the words, and lists every line that came out differently from the timeline.

    VOICESTUDIO_PY src/audio/listen.py VIDEO TIMELINE.json        (about a minute and a half for a three-minute video)
"""
import glob,json,os,re,sys,difflib
from faster_whisper import WhisperModel
m=WhisperModel(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\OmniVoice\hf_cache\models--Systran--faster-whisper-small\snapshots\*"))[0],device="cpu",compute_type="int8",cpu_threads=3)
c=lambda s:re.sub(r"[^a-z0-9 ]","",s.lower().replace("’","").replace("'","")).split()
W=[(x,w.start) for s in m.transcribe(sys.argv[1],language="en",beam_size=3,word_timestamps=True,condition_on_previous_text=False)[0] for w in s.words for x in c(w.word)]
T=[(x,w["start"],s["n"],s["line"]) for s in json.load(open(sys.argv[2],encoding="utf-8"))["shots"] for w in s["words"] for x in c(w.get("word") or w.get("text") or w.get("w"))]
bad={};off=[]
for op,a,b,i,j in difflib.SequenceMatcher(None,[t[0] for t in T],[w[0] for w in W],False).get_opcodes():
    if op=="equal": off+=[(abs(W[i+k][1]-T[a+k][1]),T[a+k][2]) for k in range(b-a)]
    else:
        for n in {(t[2],t[3]) for t in T[a:b]} or {(T[min(a,len(T)-1)][2],"(extra)")}: bad.setdefault(n,[]).append(" ".join(w[0] for w in W[i:j]))
print(len(T),"words,",len(off),"heard the same; late/early by >0.6s in shots",sorted({n for d,n in off if d>.6}))
for (n,l),h in sorted(bad.items()): print(n,"|",l,"| heard instead:",h)
