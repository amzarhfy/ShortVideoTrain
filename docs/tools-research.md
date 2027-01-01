# AI Tool Landscape: "In this town" videos (last 30 days)

How creators are actually making these videos as of Dec 2026, and what it means for our pipeline.

## TL;DR for our project

Our chosen route (code pipeline: three.js render → TTS → captions → FFmpeg) matches the **Learn with Kor / Bourinou** approach — the proven route for a full-control, zero-cost, faceless channel. Two concrete upgrades for the executor's tickets:

1. **Voice fix (critical):** the viral narrator is *sped up and pitched up*. Our `en-US-ChristopherNeural` plan is close, but the measured closest free match is **`en-US-AndrewMultilingualNeural` (or fallback `en-US-AndrewNeural`) + 1.4× speed + 5 semitones up + EQ/compression** (highpass 90 Hz, presence EQ, compressor, loudnorm to about −14 LUFS). Reference implementation exists in `bourinou/video-making` → `town/tools/voice.py` on GitHub. Word timings for captions come free from edge-tts `WordBoundary` events.
2. **Format fix (from the viral recipe):** word-by-word captions are **bold white with black outline, center screen** (not yellow/lower-third); one cut every ~1.3–1.6s; camera glides like a drone with characters always moving; the **hook line + "Huss, huss, huss" must land in the first 2 seconds**; music loop ~8–12 dB under the voice, dropping out for the silent beat; length 60–90s.

## The routes creators use

| Route | Stack | Time per video | Cost | Notes |
|---|---|---|---|---|
| **All-in-one web generators** | MakeViral, inthistown.io, Renoise Agent, Vhoo | 3–10 min | $4–8/video or credits | Type one rule, get finished MP4. Less control; 15–30s sweet spot |
| **Claude skill + Roblox Studio** | laSenu/roblox-in-this-town skill (free, 661★) | ~76 min for 74s video (after hours of one-time setup) | Claude plan | Real Roblox renders, closest to the viral look. Studio must stay visible during renders |
| **Claude + three.js (our route)** | Learn with Kor course ($10–80), Bourinou open-source repo (free) | Episodic, hours | Free tools, no GPU | Full control, reusable cast/sets, MacBook-class hardware. The route for a series |
| **Claude + Google Flow + CapCut** | RoyDMedia tutorial | ~1–2 hrs | Flow credits | Character reference image + Omni 1.2 Flash, 9:16, 360p upscaled in CapCut. Manual editing burden |
| **Blender** | Claude + Town Story Engine | 15 min setup + renders | Claude plan | 33 blocky characters included; needs GPU for good renders |

## The viral audio recipe (measured from the hits)

- Voice: ElevenLabs "Adam" (paid) — or free Edge TTS `en-US-AndrewMultilingualNeural` with the same treatment
- Processing: **1.3–1.4× speed with pitch raised (helium-lite, +5 semitones)**, NOT "keep pitch" — 3.8–4.7 words/second, 170–213 Hz
- Pauses capped at ~0.28s; longest pause allowed 0.28s
- Mix: music 17–20 dB under voice; master to −14 LUFS, peaks at −1 dBFS
- "Huss huss huss" is the narrator panting, in bursts of three, at every grind beat and the end

## Key free/open references

- **`bourinou/video-making`** (GitHub) — open-source pipeline: edge-tts + FFmpeg voice treatment, word timings, 33-char cast, timeline.json. Closest match to what we're building.
- **`laSenu/roblox-in-this-town`** (GitHub, MIT) — free Claude skill with ~75 solved pitfalls, measured viral numbers, style menus. Worth mining for our `viral_patterns`-style checklist even though we don't drive Roblox Studio.
- **MakeViral / inthistown.io** — best reference pages for what the winning format looks like beat-by-beat (hook structure, cast lines, twist mechanics).

## Decision for us

Stay on the code pipeline. Steal the measured recipe (voice treatment, caption style, cut cadence, mix levels) from the references above instead of guessing. Update tickets #1 and #3 with the specific settings so the executor doesn't have to research.
