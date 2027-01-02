# Handoff: a new series, with another story and genre

For a new Claude session that will make videos like Parts 1 to 3, but with a new story in a new genre. The Seamstress story has its own handoff, `docs/handoff.md`; leave its files alone.

To start, the user opens a new session in this folder and pastes:

```
Read docs/handoff-new-series.md and follow it. I want a new series made the same way, with a different story and genre. Ask me its questions first, and don't build anything until I approve the script.
```

## 1. Ask first

The genre is not chosen yet. Ask these, a few at a time, each with two or three suggestions:

1. Which genre, and what should people feel at the end?
2. Who is the hero, what do they want, and what stands in the way?
3. Is there one strange rule the story runs on? (Part 1's was: every lie gives you a balloon.)
4. Keep the "In this town" opening and the same town, or a new place?
5. Any video to use as a reference?
6. How long, and one video or several parts? What is the last picture or line?
7. Which music and mood? What must not be in it, and is blood allowed?
8. The same narrator? They have to record the lines themselves (step 3 below).

## 2. What stays and what goes

**Stays, whatever the genre.** The user asked for these:
- Claude writes, records, films and mixes. The user approves and does every upload.
- Original characters only, each known by their outline and colours, with faces that act.
- Voices full of expression, never robotic. A child must sound like a child of the right sex.
- Room between lines. Twice the user said the lines were too fast or too close together.
- Full sound: music, a background atmosphere and many effects. They called a thin mix "boring and empty". Music must fit the moment; one cheerful track in a tense scene spoiled it.
- A strong ending.
- Over 1 minute, and under 3 so that the same file is a YouTube Short.
- White captions with a black outline. No coloured words. No "Follow for the next part" card.

**Belongs to the Seamstress only.** Don't carry it over unless the user asks: dark and sad music, blood, red thread, balloons, "Hold still. This won't hurt.", and her characters. Saved memory also lists these as the user's choices; they were made for that story.

## 3. The order of work

Stop for the user's OK after each step marked ✋.

1. Questions, then the script ✋
2. Characters and places, shown as still pictures ✋
3. Voices. The narrator is the user's own recording, so give them the lines as a text file, like `scripts/005-narrator-lines.txt`.
4. A filmed test of about 10 seconds, with sound ✋
5. The whole film, checks, then the video ✋
6. Cover, text to paste, credits

**The laptop crashes under load, and recording voices is the worst.** Record with nothing else running, and with Roblox and Studio both closed. Ask the user to close them; never close Studio yourself. Save and back up first. One heavy job at a time, always.

## 4. Setting up the episode

Use the number **101** (then 102, and so on). 006 would clash with `renders/post-006`, which is Part 3. Only one `scripts/101-*.json` may exist.

**Put `EPISODE=101` in front of every command.** Without it, the tools work on Part 1, which is approved.

### Script: `scripts/101-name.json`

```json
{"id": "101", "title": "...",
 "cast": {"narrator": {"look": "never seen", "voice": "Middle-aged American man, very deep voice"},
          "hero": {"look": "what they look like", "voice": "what they sound like: age, sex, accent, mood"}},
 "shots": [{"speaker": "narrator", "line": "In this town, ...", "set": "street", "action": "what happens", "camera": "slow push in", "hold_s": 0.2},
           {"speaker": "hero", "line": "Me?", "set": "street", "action": "...", "camera": "close", "hold_s": 0.5, "act": "surprised, small voice"},
           {"speaker": "", "line": "", "set": "street", "action": "a silent shot", "camera": "wide", "hold_s": 2.0}]}
```

- Every shot needs `speaker`, `line`, `set`, `action`, `camera` and `hold_s` (silence after the line, in seconds). A silent shot lasts `hold_s`.
- Optional: `act` (how to say it), `say` (what the voice reads, if it must be spelled differently), `vo` (true: heard, but the mouth stays shut), `lead_s` (silence before), `pause_s` (longest pause inside), `tempo`, `db`.
- In `cast`, `"as": "other"` borrows another character's voice. `"voice": null` is for someone who never speaks.
- Number new shots at the end once filming has begun, so finished shots stay finished.

### Voices: `src/audio/voices.py`

- Each new speaker needs a line in `STYLE`, and in `SEED` unless they borrow a voice. Anyone with more than one line also needs `SAMPLE`, or the voice changes from line to line.
- Add new names only. Changing an old `SAMPLE` or `SEED` changes the voices of Parts 1 to 3.
- The narrator goes in `renders/audio/101/narrator.mp3`: all the narrator lines in script order, one clear pause between them, at normal speed (the tool speeds it up). Until it exists, a stand-in voice is used.

### Sound: `src/audio/mix.py`

**Give the episode its own block, next to `if EPISODE == "005":`. Without one it gets Part 1's music and effects, and with 35 shots or more nothing warns you.** With fewer, `check.py` stops with "Marty Gots a Plan is not credited" or something similar.

```python
if EPISODE == "101":
    MUSIC = [(1, 12, "Track Name", 0, -5)]       # first shot, last shot, track, start in the track (s), dB
    BEDS = [(1, 12, "amb_night", 0, -12)]        # atmosphere under the music
    CUES = [(1, 0.3, "whoosh", -13)]             # shot, seconds into it, effect, dB
```

- Music is by Kevin MacLeod (incompetech.com), free with credit. Use the exact file name; it downloads by itself. Add every track to `docs/CREDITS.md`.
- Effects are in `renders/audio/sounds/`. Most are dark. A funny, sweet or action story needs new ones: they are made in code, as in `src/audio/sounds005.py`.

### Shots: `src/studio/scene101.luau`

```lua
local V = Vector3.new
local scene = {}
scene[1] = { look = "day", cam = { from = V(0.6, 4.6, 11.5), to = V(0.4, 4.8, 9), look = V(0.2, 5.1, 0), fov = 48 }, actors = {
	{ who = "TownD", at = { 0, 0, 8 }, pose = "shrug", face = "happy", talk = true },
} }
return scene
```

- One `scene[n]` for every shot in the script. `at` is x, z and the turn in degrees; 0 faces the camera. Feet are at y = 0, the middle of the head at 4.5.
- `talk = true` makes the mouth move. Without it a speaking actor keeps the mouth shut.
- Looks are in `light.luau`: day, dusk, gloom, storm, night, midnight, starry, office. Poses are at the top of `stage.luau`, faces in `cast.luau` (`FACES`), magic effects in `fx.luau`.
- For more, copy from `scene.luau` (walking, props) and `scene005.luau` (effects, sets that change).

### New people and places

- Read `src/studio/README.md` first. Give the series its own files, such as `cast101.luau` and `village101.luau`.
- People are drawn by `cast.luau`. To add some, use a scratch copy of it with the new people added and `ONLY` naming just them, so the approved ones are not rebuilt. Keep that copy as `cast101.luau`.
- Places stand side by side in one Studio file, `renders/studio/part1.rbxl`. x = 0 to 1630 is taken; start at x = 2000.
- Free models only, with every script removed. Save the place after building.
- **Finish people and places before filming.** A change to any `.luau` file that isn't a scene file makes every shot film again. It does so for Parts 1 to 3 too, so don't run `produce.py` for 004 or 005 afterwards without need. Their finished videos and `joined.mp4` are safe.

## 5. Commands

Run these in Git Bash, from the project folder:

```bash
export EPISODE=101 PYTHONUTF8=1
PY=/c/Users/yifah/AppData/Local/Programs/Python/Python313/python.exe
VPY=/c/Users/yifah/AppData/Roaming/VoiceStudio/runtime/project/.venv/Scripts/python.exe
```

| Step | Command |
|---|---|
| Still pictures: shot 1 at 0.5 s, shot 4 at 1 s | `$PY src/studio/play.py still 1:0.5 4:1` (works before the voices exist) |
| Run a build file in Studio | `$PY src/studio/mcp.py luau FILE.luau` |
| Backups, beside all Studio work | `$PY src/studio/checkpoint.py --every 5` |
| Voices and timing (only new lines are recorded) | `$PY src/audio/voices.py` |
| Check timing, captions, credits | `$PY src/audio/check.py` (wants over 61 s) |
| Film a test | `$PY src/studio/produce.py --shots 1-5 -o renders/test.mp4` |
| Film everything, with sound | `$PY src/studio/produce.py` → `renders/final-101.mp4` |
| Only the sound changed | `$PY src/audio/mix.py renders/sections/101/joined.mp4 -o renders/final-101.mp4` |
| Hear whether the words came out right | `$VPY src/audio/listen.py renders/final-101.mp4 renders/audio/101/timeline.json` |

- While it films, nobody may touch or resize the Studio window. After a crash, run the same command again; finished shots are kept.
- "Only the sound changed" needs the film joined by a full run. A run with `--shots` replaces it with just those shots.
- `src/audio/parts.py` only knows Parts 2 and 3. Write one script for each new part, and it isn't needed.
- Claude can't hear. Check loudness and words with the tools, look at frames from the finished video, and ask the user how the sound feels.

## 6. Finishing

Put `video.mp4`, `cover.png` and `post.txt` (caption, hashtags, music credits) in `renders/post-101/`. Add the title, description and credits to `docs/youtube-channel.md`. Its channel name and description are written for "In this town", so check with the user whether the new series fits there.

Cover: a clean frame from `joined.mp4`, which has no captions, with the face in the upper half and up to three short lines of text below it.

```bash
cp /c/Windows/Fonts/ariblk.ttf .
F="fontfile=ariblk.ttf:fontcolor=white:bordercolor=black:x=(w-text_w)/2"
ffmpeg -ss 12.5 -i renders/sections/101/joined.mp4 -frames:v 1 -vf "drawtext=$F:text='first line':fontsize=120:borderw=12:y=1275,drawtext=$F:text='second line':fontsize=120:borderw=12:y=1410,drawtext=$F:text='part 1':fontsize=64:borderw=8:y=1565" cover.png
rm ariblk.ttf
```

Crop in closer first if the face is small, and look at it at phone size. Commit and push scripts and docs. `renders/` and `backups/` are only on the laptop.

Nothing is uploaded, posted, bought or published without the user's clear yes.
