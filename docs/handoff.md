# Handoff

Everything someone (or a new Claude session) needs to carry on with the Seamstress story. Read `CLAUDE.md` first. For a new story or genre, use `docs/handoff-new-series.md` instead.

## What this is

Short vertical videos in the "In this town" trend, for TikTok and YouTube. Original characters, filmed in Roblox Studio by scripts.
The user owns the accounts and does every upload; Claude writes, records, films and mixes.

| Part | Story | Made from | Finished video |
|---|---|---|---|
| 1 | Juno, the girl who never lied. Ends on "Then where is he?" and "Oh, that one's mine." | `scripts/004` | `renders/post-004/part1.mp4` (approved) |
| 2 | Clara, who sewed other people's lies into herself, until her wedding. Ends as she stops being Clara. | `scripts/005`, shots 1-46 and 80-87 | `renders/post-005/part2.mp4` |
| 3 | The Seamstress: the mayor, Juno's dad and the river, and Juno taking the needle. Ends on two pairs of red eyes. | `scripts/005`, shot 88, four reminder shots, then 47-79 | `renders/post-006/part3.mp4` |

Parts 2 and 3 share one script and one scene file. The JSON is the script that counts; `005-the-seamstress.md` is the version the user approved, with the later lines added at the end. The order of shots in each part is in `src/audio/parts.py`.
Each finished part is under three minutes, so the same file is a YouTube Short too.

## Where it stands (2027-01-02)

- Part 1: approved, ready to post.
- Parts 2 (2:14) and 3 (1:41): finished and sent to the user, who then asked for their covers. Pictures and words are checked; how the sound feels needs a human ear.
- Titles, descriptions and music credits: `docs/youtube-channel.md`, and `post.txt` beside Parts 1 to 3. The covers (`cover.png`) are there too.
- `renders/part2/` holds the old single 3:19 version. Nothing uses it any more.

## How the parts hand over

- Part 1 ends with Juno asking where her father is. Part 2 ends, in the dark, with the same question in her voice.
- Part 3 opens with the Seamstress answering her: "You asked me where your father is." Then four reminder shots, for people who missed Part 2.
- Part 3 ends with Juno's "Hold still." Open for a Part 4: two Seamstresses; the mayor still has the scissors; the water is still dirty; Mom doesn't know.

## Make it again

`PY` is Python 3.13. `VPY` is VoiceStudio's Python, in `%APPDATA%/VoiceStudio/runtime/project/.venv/Scripts`. Set `EPISODE=005` and `PYTHONUTF8=1`.

1. Voices: `PY src/audio/voices.py`. Only new or changed lines are recorded. Then `PY src/audio/check.py`.
2. Part 2 and 3's effects: `VPY src/audio/sounds005.py`. Only needed again if the effects change.
3. Pictures: open `renders/studio/part1.rbxl` in Studio, then `PY src/studio/produce.py --film`. Only changed shots are filmed. Always finish with this full run: with `--shots A-B` the joined film holds only those shots, and `parts.py` refuses it.
4. Each part: `PY src/audio/parts.py 2` and `PY src/audio/parts.py 3`. Add `--sound` when only the sound changed.
5. Check: `VPY src/audio/listen.py VIDEO renders/audio/005/part2/timeline.json`, and look at frames from the video.

Music, atmosphere and effects are lists in `src/audio/mix.py`, by shot number. New shots get new numbers at the end of the script, so that no finished shot has to be filmed again.

## Rules

- **The laptop crashes under load.** Record voices alone, with Roblox and Studio closed. One heavy job at a time.
- While filming, nobody may touch or resize the Studio window. Run `PY src/studio/checkpoint.py --every 5` beside it.
- Narrator lines come from the user's own recording, `renders/audio/005/narrator.mp3`, which holds exactly five lines. A new narrator line needs a new recording.
- Blood is fine if stylised; no gore. No "Follow for the next part" cards and no coloured caption words.
- Music: dark, eerie or sad. The user found the light and playful tracks boring. Credit every track used (`docs/CREDITS.md`).
- Nothing is uploaded, posted, bought or published without the user's clear yes.

## Files that are not in git

`renders/` and `backups/` are only on the laptop: videos, recordings, music and the Studio file. Losing them means recording and filming again.
