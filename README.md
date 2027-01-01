# ShortVideoTrain

Short-form TikTok video project riding the **"In this town"** trend (origin: @larpniverse, Nov 2026). We produce narrated 3D story videos in the trend's blocky-town style, via a fully local, free, code-driven pipeline.

## The format we're making

One rule ("In this town, every lie you tell makes a red balloon...") → escalating examples → the narrator is the exception ("huss huss huss") → arena climax → deadpan punchline → series-bait ending (statue sign / portal / "Part Two"). Vertical 1080×1920, 30fps, cuts every ~1.3s, word-by-word white captions with black outline.

## Two roles

- **Planner agent** (analysis + planning): trend research, script writing, specs, tickets, render review. Does not run heavy builds.
- **Executor agent** (build + render): works the GitHub Issues queue in dependency order, renders videos, reports back.

## Repository map

| Path | What it is |
|---|---|
| `docs/PLAN.md` | Master production plan: trend analysis, locked decisions, pipeline architecture |
| `docs/tools-research.md` | Production route comparison + the measured viral audio recipe (voice, speed, mix levels) |
| `docs/creator-apps.md` | What applications creators actually use: Roblox Studio, Blender, CapCut, RoShot, generators, coding stacks |
| `scripts/*.json` | Video scripts (story beats + scene mappings + pacing). 001 = balloons (strange rule), 002 = brothers (emotional twist), 003 = locked-in dog |
| `references/ANALYSIS.md` | Full breakdown of our two reference videos: story structure, characters, measured cut pacing, scenery kit, lighting, sound |
| `references/screenshots/` | 60 curated, descriptively-named keyframes in 7 categories — the visual targets for every scene |
| `references/videos/` | Raw extracted frames, audio, and scene-cut timing data from the reference videos |
| `src/renderer/` | Draft three.js headless renderer (Puppeteer → PNG frames) — executor finishes it |
| `src/audio`, `src/captions`, `src/assembly` | Pipeline stages: edge-tts narration, synced captions, FFmpeg assembly (to be built) |

## The pipeline

1. **Render** — three.js blocky Mediterranean town (Roblox-style characters), headless via Puppeteer, no GPU needed
2. **Voice** — edge-tts `en-US-AndrewMultilingualNeural`, sped up + pitched up per the viral recipe
3. **Captions** — word-by-word, synced to TTS word timings
4. **Assemble** — FFmpeg: frames × audio × captions → 1080×1920 MP4

## Work tracking

GitHub Issues with `ready-for-agent` labels and native blocking edges. Current order: #6 (environment kit) and #1 (TTS) in parallel → #2 (renderer), #3 (captions) → #4 (assembly, video 001) → #5 (video 002). Heavy artifacts (frames, MP4s) are gitignored — only code, scripts, and research docs are committed.

## Key specs (the short version)

- Pacing: median cut every 1.3s, impact bursts to 0.03s, 5–10s holds only for emotional beats
- Audio: voice dominant, master to −14 to −16 LUFS, silence-slam opening
- Visual: Mediterranean tile town kit, fixed-design protagonist, four lighting presets (day / warm-window night / spot-lit drama / dawn silhouette)
- Captions: white, black outline, bottom-center, clear of the watermark zone (bottom-right)
- Every video ends with series bait
