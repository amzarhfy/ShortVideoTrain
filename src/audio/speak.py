"""Speak many lines with VoiceStudio's VoxCPM2 engine, its weights squeezed to 8 bits so this laptop can keep up.

Runs in the engine's own Python (voices.py starts it):  python speak.py JOBS.json [THREADS]
JOBS.json: [{"text", "how" (acting direction or voice description), "ref" (voice sample or null), "seed", "out"}]
Finished files are kept, so a stopped run carries on where it was.
"""
import glob, json, os, sys, time, wave

import numpy as np
import torch
from voxcpm import VoxCPM
from voxcpm.model import voxcpm2

jobs = [j for j in json.load(open(sys.argv[1], encoding="utf-8")) if not os.path.exists(j["out"])]
voxcpm2.pick_runtime_dtype = lambda device, dtype: "float32"  # this processor has to emulate the default, bfloat16
torch.set_num_threads(int(sys.argv[2]) if len(sys.argv) > 2 else 10)  # the 2 low-power cores hold the others up
if jobs:
    t = time.time()
    path = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\OmniVoice\hf_cache\models--openbmb--VoxCPM2\snapshots\*"))[0]
    model = VoxCPM.from_pretrained(path, load_denoiser=False, optimize=False, device="cpu")
    torch.backends.quantized.engine = "onednn"
    for part in ("base_lm", "residual_lm", "feat_encoder", "feat_decoder"):
        torch.ao.quantization.quantize_dynamic(getattr(model.tts_model, part), {torch.nn.Linear}, torch.qint8, inplace=True)
    print(f"loaded in {time.time() - t:.0f} s", flush=True)
for j in jobs:
    t = time.time()
    torch.manual_seed(j["seed"])
    x = model.generate(text=f"({j['how']}){j['text']}", reference_wav_path=j["ref"], cfg_value=j.get("cfg", 2.0),
                       inference_timesteps=10, max_len=max(60, len(j["text"]) * 2), retry_badcase=False, retry_badcase_max_times=1)
    with wave.open(j["out"] + ".part", "wb") as w:
        w.setparams((1, 2, model.tts_model.sample_rate, 0, "NONE", ""))
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
    os.replace(j["out"] + ".part", j["out"])
    secs = len(x) / model.tts_model.sample_rate
    print(f"{time.time() - t:4.0f} s for {secs:.1f} s  {j['out']}", flush=True)
