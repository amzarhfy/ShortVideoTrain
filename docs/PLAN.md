# ShortVideoTrain — Production Plan

## Roles

- **Planner agent (this session):** trend analysis, scripts, plans, tickets, review. Does not run heavy rendering.
- **Executor agent:** builds and runs the pipeline, renders videos, reports back.

## Trend: "In this town" (last 30 days)

Tracked since Nov 13, 2026 (origin: @larpniverse, 36M+ views in 6 days). Faceless, small accounts are breaking out (3.9M views on a 17.6K-follower account).

**Winning format:**
1. Open with a one-sentence rule: *"In this town, everybody [does X]. Except me."* (or a strange law / emotional premise)
2. Three escalating examples of the town following the rule
3. Turn: narrator is the exception, punctuated with "huss huss huss" (training panting)
4. Deadpan punchline or Part 2 cliffhanger bait

**Look:** blocky Roblox-style 3D characters, vertical 1080×1920, 30–60s, ~1 cut per second, word-by-word yellow captions, calm deadpan male narrator.

**Chosen directions:** strange-rule story + emotional twist (two scripts drafted in `scripts/`).

## Production route (decided)

Code pipeline, fully local, no paid tools:

1. **3D scenes** — three.js blocky town/characters (draft exists in `src/renderer/`), rendered headless via Puppeteer → PNG frames per shot.
2. **Narration** — edge-tts (Microsoft neural voices, free) per shot; `en-US-ChristopherNeural` chosen for calm deadpan.
3. **Captions** — word-by-word yellow pop captions synced to narration timing.
4. **Assembly** — FFmpeg: frames × audio × captions → 1080×1920 MP4.

Heavy artifacts (frames, MP4s) are gitignored; only code + scripts are committed.

## Status / next steps

See GitHub Issues (labels: `ready-for-agent`, `needs-triage`, etc.). Pipeline tickets have blocking edges: assembly waits on renderer + TTS; video 002 waits on a working assembly pass for 001.

## Script drafts

- `scripts/001-in-this-town-balloons.json` — strange rule: every lie makes a red balloon. 10 shots.
- `scripts/002-in-this-town-brothers.json` — emotional twist: every man keeps one promise. 11 shots.
- `scripts/003-in-this-town-dog.json` — locked-in dog variant: sits still, then scrambles on "huss huss huss". 21 shots.

Each script JSON drives the whole pipeline: `shots[].scene` maps to a scene preset in `src/renderer/render.html`; `shots[].text` drives TTS and captions.
