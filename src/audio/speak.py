"""Speak many lines with VoiceStudio's VoxCPM2 engine, in a number format this laptop runs fast.

8-bit weights were tried: the one test ran on for over 30 s on an 8 s line.

Runs in the engine's own Python (voices.py starts it):  python speak.py JOBS.json [THREADS]
JOBS.json: [{"text", "how" (acting direction or voice description), "ref" (voice sample or null), "seed", "out"}]
Finished files are kept, so a stopped run carries on where it was.
"""
import ctypes, glob, json, os, sys, time, wave

import numpy as np
import torch
from voxcpm import VoxCPM
from voxcpm.model import voxcpm2

jobs = [j for j in json.load(open(sys.argv[1], encoding="utf-8")) if not os.path.exists(j["out"])]
voxcpm2.pick_runtime_dtype = lambda device, dtype: "float32"  # this processor has to emulate the default, bfloat16
torch.set_num_threads(int(sys.argv[2]) if len(sys.argv) > 2 else 4)
# Ask Windows for its power-saving mode (EcoQoS) for this process: the laptop crashes under heavy load
kernel = ctypes.WinDLL("kernel32", use_last_error=True)
kernel.GetCurrentProcess.restype = ctypes.c_void_p
eco = (ctypes.c_ulong * 3)(1, 1, 1)  # version, control: execution speed, state: on
if not kernel.SetProcessInformation(ctypes.c_void_p(kernel.GetCurrentProcess()), 4, ctypes.byref(eco), ctypes.sizeof(eco)):
    raise SystemExit(f"power-saving mode refused: {ctypes.get_last_error()}")
if jobs:
    t = time.time()
    path = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\OmniVoice\hf_cache\models--openbmb--VoxCPM2\snapshots\*"))[0]
    model = VoxCPM.from_pretrained(path, load_denoiser=False, optimize=False, device="cpu")
    print(f"loaded in {time.time() - t:.0f} s", flush=True)
for j in jobs:
    t = time.time()
    most = 25 + len(j["text"]) * 7 // 10  # steps of 0.16 s; about twice what the line needs
    torch.manual_seed(j["seed"])
    x = model.generate(text=f"({j['how']}){j['text']}", reference_wav_path=j["ref"], cfg_value=j.get("cfg", 2.0),
                       inference_timesteps=10, max_len=most, retry_badcase=False, retry_badcase_max_times=1)
    with wave.open(j["out"] + ".part", "wb") as w:
        w.setparams((1, 2, model.tts_model.sample_rate, 0, "NONE", ""))
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
    os.replace(j["out"] + ".part", j["out"])
    secs = len(x) / model.tts_model.sample_rate
    print(f"{time.time() - t:4.0f} s for {secs:.1f} s  {j['out']}{'  RAN ON' if secs > most * 0.16 - 0.3 else ''}", flush=True)
    time.sleep(5)  # cool down
