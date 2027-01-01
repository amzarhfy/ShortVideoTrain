# What applications creators actually use for "In this town" videos

Researched Jan 1, 2027 (sources: RoShot, Clico, Vhoo, Townrule, Our Code World, playinthistown.com). Companion: `tools-research.md` (route comparison), `references/ANALYSIS.md` (visual spec).

Key fact from the origin investigation: **the meme's creator @larpniverse works in Blender**; the channel GreenBroRants uses **Roblox Studio + Blender + CapCut**; other remixes are hand-animated. "Roblox style" ≠ "made in Roblox."

## The toolchain by function

### 3D scene creation
- **Roblox Studio** (free, Win/Mac) — the classic route: town map + avatars. Animation via built-in **Animation Editor** or the **Moon Animator 2** plugin. HUD hidden with Shift+F5.
- **Blender** (free) — blocky R6/R15 rigs via Python (`bpy`), rendered locally with EEVEE. What the original meme creator uses. Technical creators drive it with an LLM coding agent (Claude Code) to spawn procedural characters and keyframe camera cuts.
- **Browser 3D engines** — Vhoo, Clico, Townrule Studio: no install, render in the cloud.

### Filming/capture
- **OBS Studio** (free) — window capture of Roblox Studio's device emulator (portrait, custom 1080×1920), or screen recording of the game on mobile.
- Roblox Studio **Device emulator** (Test tab → phone portrait) provides the 9:16 viewport.

### Voices
- **ElevenLabs** (paid) — "Adam" is the de-facto viral narrator voice.
- **Kokoro** (free, local) — the free voice in DIY coding stacks.
- **CapCut built-in TTS** (free) — the budget option.
- **Edge TTS** (free) — what our pipeline uses; equivalent specs documented in `tools-research.md`.
- RoShot ships 18 narrators including six "Adam" variants (deeper/classic/brighter/quick/smooth).

### Assembly/editing
- **CapCut** (free) — the default editor: cut-to-voice, auto-captions, music ducking, phone or desktop.
- **Premiere Pro** — the pro alternative for the same job.
- **FFmpeg / Remotion** (free, code) — what coding-stack creators use to stitch frames + audio + word-by-word captions. Our pipeline's assembler (issue #4) sits here.

### AI coding agents (the 2026/27 addition)
- **Claude Code / Codex + Roblox Studio MCP server** — the "DIY coding stack" taught in viral tutorials: AI builds the low-poly town and export scripts.
- **Claude skills** — `laSenu/roblox-in-this-town` (free, MIT, ~75 pitfalls solved), `bourinou/video-making` (open-source pipeline we already borrow the voice recipe from), Townrule Studio (subscription skill).
- Reference repo `nikoaluksic-cyber/roblox-shorts`: full working example — Python story generator → browser preview renderer → Luau in-Studio playback → OBS record → CapCut/Premiere finish; daily automation via scheduled task + Metricool.

### All-in-one generators (newest lane)
- **RoShot Studio** — Roblox Studio *plugin*: paste a script, it films in-engine with 46 characters, 18 voices, caption styles ("Viral" = classic look); re-films individual scenes; ~$0.59–0.88/video on plans, free weekly with watermark.
- **Vhoo / Clico / MakeViral / inthistown.io / Townrule Studio** — browser generators: script → 9:16 MP4 with captions; scene edits re-render without redoing audio; 5–10 min renders.
- **Clip-by-clip video AI** (Veo, Kling, Seedance, Runway) — mostly a trap for this format: 30–40 shots × multi-second billing = $20–112+ per episode with face/sign drift between cuts.

## The four canonical stacks (cost/time comparison)

| Stack | Apps | Cost | Time per video |
|---|---|---|---|
| Manual Roblox | Roblox Studio + Moon Animator 2 + OBS + CapCut | Free | 2–7 hours |
| DIY coding | Roblox Studio (MCP) + Blender/Python + Claude Code + Kokoro/ElevenLabs + FFmpeg/Remotion | Low API bill, high setup (3–6 hrs) | Hours, but automated after setup |
| All-in-one | RoShot / Vhoo / Clico / Townrule | ~$0.59–0.88/video or subscription | 5–15 minutes |
| Clip AI | Veo/Kling/Seedance + ElevenLabs + CapCut | $20–112+/episode | 2–5 hours, inconsistent look |

## Where our pipeline sits

Our three.js + Puppeteer + edge-tts + FFmpeg code pipeline is a variant of the **DIY coding stack** with one swap: three.js headless render instead of Blender/Roblox Studio, so the executor needs no GPU, no Roblox install, and everything stays in the repo. Validation from the research: deterministic 3D scene graphs (consistent character/town across cuts) is exactly why this format holds 75%+ retention vs 2D AI slideshows at <45%.

Steal-worthy specifics for the executor:
- RoShot's caption style presets map 1:1 to scene moods: "Viral" (classic look), "Creepy" (night, fog, bad ending), "Feel-good" (warm sunset), "Funny" (bright day, punchline) — matches our four lighting presets.
- The repo `nikoaluksic-cyber/roblox-shorts` is the best open reference for timeline-driven playback (story.json → camera shots, faces, captions, lighting) — same architecture as our script-JSON pipeline.
- Townrule's editing rule: **cut the shots to the voice track, never the reverse** — drop audio first, then cut. Same as our assembly spec.
- Safe zone: keep captions/faces out of the bottom fifth and right edge (app buttons) — consistent with our caption placement spec.
