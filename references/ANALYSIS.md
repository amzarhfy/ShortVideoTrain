# Reference Video Analysis — "In this town" story compilations

Source: two ~3-minute TikTok compilations by @acertain.editor (WhatsApp-compressed, 360×640, 30fps).
Analyzed: 61 sampled frames each (`references/videos/v1/`, `references/videos/v2/`), audio loudness (EBU R128), and scene-cut timing (`cut-times.txt`).

Both are the **story-drama variant** of the trend — not the gym "huss huss" version. Each ~3-min video packs a full narrative arc (or several) with recurring characters.

---

## 1. Story line structure

**Video 1 — "when you turn ten" (hero arc, comedy-tinged):**
1. Hook: rule stated immediately — *"when you turn ten"* — over a grand town-hall reveal with a giant "10" balloon
2. Ritual/inciting event: the ten-year-old gets his shot at the town basket ("on the first try" — he fails, deadpan)
3. Training montage: lemons basket at home "since the winter"
4. Escalation: town competition in a bullring arena, "Everybody figured", "against... this kid!"
5. Payoff: *"your new champion!"* with a statue reveal and a "NEXT CHAMPION STATUE COMING SOON" sign (series bait)
6. Night epilogue: kid running with a blue object, "to hold it" → cut to black

**Video 2 — continues video 1 (dark turn):** the blue-hoodie boy is the hero; the hat character is the villain who killed his mom.
1. Antagonist: long blue hair, wide-brim hat with white feather, gold-buttoned dark coat, glowing orange eyes
2. Conflict with a town/enforcer — *"Blood is so annoying!"*, blood splatter VFX, an attacker in armor
3. Beaten and bloodied in the night arena — "you were special" (villain line)
4. Fallen hero in coliseum at night, another character in red sitting amid blood-marked blocks
5. Cute-solemn beat: *"Aww,"* close-up
6. Cliffhanger ending: glowing white **vortex/spiral portal** the character walks toward (Part 2 bait)

**Formula:** rule/hook in the first shot → ritual → struggle/underdog grind → public arena moment → twist or statue/portal sequel-bait ending. The "everyone vs one" tension is the engine in both.

## 2. Character design — why it works

- **Blocky Roblox-style bodies**: simple geometry, but *expressive faces carry the emotion* — wide eyes, open mouth (shock), closed eyes with lashes + tiny "o" mouth (endearment), frowns. Face close-ups are used for every emotional beat.
- **One recurring protagonist per series, instantly recognizable silhouette**: v1 = brown spiky hair + bright blue hoodie; v2 = blue hair + huge dark hat with white feather + gold accents. The outfit NEVER changes — free brand identity across episodes.
- **Distinct antagonist silhouettes**: armored figure with weapon (v1 arena), black-hat enforcer with glowing orange eyes (v2). Eyes glow when the character turns "on" — the audience reads power states instantly.
- **Contrast palette rule**: protagonist always in a saturated color (bright blue) that pops against warm neutral town tones (beige walls, terracotta). At night, the hero is the brightest element in frame.
- **Crowds are colorful noise**: multi-color spectator blocks = "whole town" without individual detail.

## 3. Story pacing (measured)

- Cut detection (scene score > 0.3): **v1 = 109 cuts, v2 = 76 cuts** over ~183s.
- **Median cut gap: 1.23–1.37s; mean 1.6s** — one visual change roughly every 1.3 seconds, matching the viral recipe from tools research.
- Bursts as fast as 0.03s apart (impact frames) and holds up to ~5–10s for emotional close-ups (the "Aww" moment, the vortex reveal).
- Punctuation: **cut to black** at video end; night epilogue slows the cadence before it.
- Caption text spans cuts — one sentence flows across several shots ("when you turn ten," → "on the first try."), pulling the viewer forward word-group by word-group.

## 4. Buildings & scenery

A consistent **warm Mediterranean/Spanish town kit** appears across both videos:
- Grand central building: twin towers with blue domes, golden spires, clock faces, arched entrance, circular emblem
- Houses: beige/cream walls, terracotta red-tile roofs, blue shutters, arched windows with black iron bars, flower boxes with red/pink flowers
- Decorative **blue-and-yellow patterned tiles** on facades, borders, and plaza edges (signature motif)
- Bullring/coliseum arena with tiered spectator stands, statues of past champions, red-and-white bunting, flags
- Cobbles and geometric tiled plazas; palm trees; street lamps with multiple warm bulbs; terracotta pots with flowers
- Home interiors: wooden table, striped tablecloth, wicker basket, barred window with garden view

Nothing is generic gray-box: every surface has a color accent (tile band, bunting, flowers). The town itself reads as a character.

## 5. Sound & special effects

- **Loudness (measured):** v1 integrated **−18.7 LUFS**, v2 **−16.5 LUFS**, LRA 5–6 LU, true peak ~0 dBFS — heavily compressed, loud, narrow dynamic range. Voice is the loudest element.
- v2 opens with near-silence then voice slams in (~−15 LUFS within 400ms) — silence-to-voice contrast is a hook device.
- Music sits well under voice throughout (no music spikes in the loudness trace).
- Visual SFX: blood splatters (red decal blocks) for impact moments, glowing white vortex with spiral motion for the portal, glowing eyes, mist/fog layer at ground level, warm window glow at night, birds in day skies.
- The dramatic beats (fall, hit, reveal) coincide with the fastest cuts — audiovisual sync of impact.

## 6. Environment lighting & VFX

- **Day scenes:** bright saturated high-noon look — vivid blue sky, white puffy clouds, everything saturated; strong warm/cool contrast (orange roofs vs blue sky).
- **Night scenes:** deep navy sky + **warm practical lights** (yellow windows, lamplight) — cool/warm split lighting. Character is rim/brightest-lit. Stars visible, ground-level mist adds depth.
- **Dramatic scenes:** dark backgrounds with the character spot-lit; glowing orange eyes as the only saturated accent.
- **Dawn/silhouette look:** warm orange background, character in near-black (used for gate scenes in our own scripts — validated).
- Depth of field: backgrounds blurred on close-ups (fake bokeh) to isolate emotion.
- Camera: back-view tracking shots, low angles for arena scale, close-ups on faces, drone-like establishing glides.

## 7. Extra findings (format-level)

- **Compilation strategy:** 3-minute multi-story edits (not single 60–90s stories) — longer watch time, TikTok-length exception that still retains the 1.3s-cut language. Both routes are viable; the cut cadence is the constant.
- **Series-bait endings:** statue "COMING SOON" sign, portal cliffhanger — both videos end promising more.
- **Caption style:** small white lowercase text with black outline, **bottom-center**, sentence fragment per shot. NOT big yellow center-screen — this creator's variant uses subtle flow captions. (For our launch videos, the big white bold style from the viral recipe is safer for retention; this subtle style is the "story compilation" variant.)
- Same editor handle on both (@acertain.editor) — reposted TikTok saves; the original creators are Roblox Studio story channels.
- Watermark always bottom-right; captions never collide with it.

## 8. Concrete specs for our pipeline (deltas vs current tickets)

1. **Environment kit**: build the Mediterranean tile town (terracotta roofs, blue/yellow tile borders, bunting, palms, lamps, flower boxes) instead of generic boxes — this is the trend's signature look. Add a grand twin-tower town hall and a coliseum arena preset.
2. **Protagonist**: one fixed design (blue hoodie or blue-hair hat look) with expressive face states (shock, sad, endearing, determined). Antagonist gets a distinct silhouette + optional glowing eyes.
3. **Pacing**: median 1.3s cuts, 0.03s impact bursts, 5–10s holds only for emotional close-ups and final reveals. End with cut-to-black.
4. **Lighting presets**: day saturated noon; night navy+warm windows; drama spot-lit; dawn silhouette; ground fog for night.
5. **SFX kit**: blood decals, glowing portal, mist layer, window glow.
6. **Audio**: master louder than our earlier spec — target **−14 to −16 LUFS** integrated, LRA ≤ 6, voice dominant; use a silence→voice slam opening.
7. **Series bait**: every script ends with a statue-sign, portal, or cliffhanger. Update both scripts' final beats.
8. **Captions**: keep bold white/black-outline; place bottom-center, sentence fragments spanning shots.
