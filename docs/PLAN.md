# ShortVideoTrain — Production Plan

## Role

Claude writes, builds and renders the videos. The earlier planner/executor split is over.

## Direction

A continuing story with dialogue, in the "In this town" format, judged against the two reference videos. Characters, town and plot are original.

- **Renderer:** Roblox Studio, driven through its official Claude connection and screen-recorded live. Chosen for its asset library. The Blender still (`src/blender/`) is the fallback.
- **Villain:** the Seamstress, an original design (`docs/characters/seamstress.svg`). She collects the balloons of people's lies.
- **Voices:** VoiceStudio (VoxCPM2), one voice per character; the narrator is the user's own recording. Plus music and effects.
- **Captions:** short white phrases with a black outline.
- **Script:** `scripts/004-the-one-who-never-lied.json` (Part 1, a little over 1 minute).

## Checkpoints (each needs the user's OK)

1. Script
2. One still frame beside a reference frame
3. 10-second animated test with voices and captions
4. Full video

## Paused

Scripts 001–003 and issues #1–#7 belong to the old direction.
