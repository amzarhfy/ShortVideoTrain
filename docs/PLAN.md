# ShortVideoTrain — Production Plan

## Role

Claude writes, builds and renders the videos. The earlier planner/executor split is over.

## Direction

A continuing story with dialogue, in the "In this town" format, judged against the two reference videos. Characters, town and plot are original.

- **Renderer:** Blender 5.3, scripted in Python (`src/blender/`). Replaces the three.js draft in `src/renderer/`.
- **Voices:** edge-tts, one voice per character, plus music and effects.
- **Captions:** short white phrases with a black outline.
- **Script:** `scripts/004-the-one-who-never-lied.json` (Part 1, about 60s spoken).

## Checkpoints (each needs the user's OK)

1. Script
2. One still frame beside a reference frame
3. 10-second animated test with voices and captions
4. Full video

## Paused

Scripts 001–003 and issues #1–#7 belong to the old direction.
