# 101: staging the 52 shots

Read, in this order: `scripts/101-see-you-tomorrow.md` (the whole story), the matching shots in `scripts/101-see-you-tomorrow.json`, the rules in `docs/101-build-plan.md`, and the comments at the top of `src/studio/stage101.luau`, `greywick101.luau`, `costa101.luau`, `skies101.luau`, `phone101.luau`, `props101.luau`, `cast101.luau`. Those comments hold every name, seat and tested camera. Use them as a start and make the shot better.

| Part | Shots | Your file |
|---|---|---|
| A | 1 to 18 | `src/studio/scene101A.luau` |
| B | 19 to 37 | `src/studio/scene101B.luau` |
| C | 38 to 52 | `src/studio/scene101C.luau` |

## The file
```
-- helpers first; every name you define at the top ends in your letter (handA, GREYB ...), because the parts are joined into one file
local scene = {}
scene[1] = { ... }
return scene
```
- `local scene = {}` stands alone on its line, everything above `scene[` is shared, each `scene[n] = ` starts at the beginning of a line, and nothing but shots follows the first one. Inside a shot only use helpers from the top and `script`-free code. ASCII only. At most 50 helpers at the top.
- Write ONLY your own file. If something in another file is wrong, work round it if that is easy; otherwise report it with the exact fix.
- Everything is a function of `t`: no state between frames, no random without a seed. Any t must give the right picture at once.
- Change a set ONLY inside the `function(t)` that `fx` returns, with `api.move / turn / show / home`, `m = require(api.set("101_Porch").Moves)` (require it while setting up, call it in `function(t)`) or plain properties (Color, Enabled, Text). Everything is taken back before the next shot, and what you change while setting up is gone before the first picture. Every thing that is "hidden at first" follows the rule in its file's header.

## Shot lengths (write `len`)
1:3.1 2:2.8 3:2.2 4:1.4 5:3.1 6:3.0 7:2.6 8:3.2 9:1.6 10:3.1 11:2.1 12:2.1 13:2.0 14:3.1 15:2.4 16:3.3 17:3.4 18:3.5 |
19:3.4 20:2.3 21:1.6 22:3.0 23:1.9 24:3.1 25:3.5 26:2.2 27:3.3 28:3.2 29:2.0 30:2.6 31:2.1 32:3.1 33:2.0 34:3.5 35:4.1 36:4.1 37:3.7 |
38:1.8 39:1.1 40:1.1 41:1.6 42:2.8 43:2.2 44:2.7 45:2.4 46:1.7 47:2.2 48:3.3 49:2.2 50:2.6 51:2.7 52:3.0
They will change by a few tenths when the voices are recorded; the stage stretches your times.

## Sounds are already timed
In the `CUES` list of the 101 block in `src/audio/mix.py`: `(14, 0.2, "tap")` is 0.2 s after shot 14 begins, `last(14, 0.75, "bonk")` is 0.75 s before it ends, `word(5, 3, "potato")` is on a spoken word. What is seen must happen then. Shot 8: three hard cuts at about 0, 0.55 and 1.1 s. Shot 48: both clocks meet 0.6 s before the end, then complete stillness. Shot 49: the first firework opens at exactly 0. Shot 41: lights off at 0.45 s, on at 1.4 s. If a better moment exists, keep yours and report the new time.

## What makes it good (this is what the user asked for)
- **As natural as possible.** No frozen people. Everybody in the picture breathes, looks at something, shifts weight, reacts; eyes and head lead, body follows. Hands touch what they use (`reach`). Nobody slides, floats, sinks into furniture or holds thin air. Small beats: a look before an action, a hold after it.
- **Fast paced.** Something changes in every second, and the camera is always a little alive: a slow push or drift in quiet shots, a whip or a crash zoom in funny ones. Inside a shot use `cut = true` where the script asks for quick cuts. Nothing may be confusing: one clear thing to look at, in the middle 80 percent of the picture, and big enough for a phone screen.
- **Keep the lowest fifth free of important things** (subtitles) and faces out of the top tenth.
- **Faces carry the story.** Prefer medium and close. When the emotion is the point, the face fills a third of the picture. Use the expressions listed in `cast101.luau`. Fringe and glasses must not hide the eyes: check the camera height (eye level or slightly below).
- **Vary** sizes and angles from one shot to the next; two neighbouring shots never have the same framing, unless it is the same joke.
- **Colour tells the story.** Shots 6, 7, 8: no colour at all in Tavi's world (`tone = { sat = -1 }`, darker, a little contrast). 11: the phone's glow is the first warm colour (sat from -1 to about -0.35). 12: -0.3. 17: -0.15. 18: it comes back fully as the paper goes up. 30 to 37 are a little cooler and calmer, never ugly. From 38 on full and warm.
- **Costumes** as in `cast101.luau`: towel in shot 3, `NellFringe` from the moment her fringe is cut in shot 40 and in 41, `NellWinter` from shot 45 to 52.
- **Phones.** Nell holds `PhoneN101`, Tavi `PhoneT101`. A lit phone gets `api.fx("glow", ...)` on the face in dark places. Screens that matter are shown on the giant phone (`101_Phone`), filling the picture; on Tavi's side recolour its `Case` coral, in `function(t)`: `for _, p in api.set("101_Phone").Case:GetDescendants() do if p:IsA("BasePart") and p.Color == lilac then p.Color = coral end end`.
- Night shots: give people a soft key light with `lamp`, or Tavi's hair goes black.
- Looks: `rain` for Greywick by day, `cosy` for her room at night and for both homes at night, `day` for his porch by day, `seadusk` for his porch at dusk (not `dusk`), `office` for exam hall and kitchen, `starry` for New Year's Eve.

## Seeing your work
Python is in the plan; in Git Bash from the repository folder:
```
D=src/studio
PART=A EPISODE=101 python $D/sheet101.py renders/A1.png 1:0.2 1:1.5 1:2.9 2:0.4        then open the picture with Read
```
- It is the only way you touch Studio; it waits its turn (other agents and a backup use Studio too), so a call can take one to three minutes: at most 8 stills in one call, give the command a long timeout, never run two at once. If it stops answering, wait a minute and try once more; then report.
- Write a whole run of shots first, then look. For every shot look at the start, the key moment and the end at least once; for walks and quick actions at the moments in between. Look critically, as the user would on a phone, and fix: cut-off heads, hidden faces, hands through things, phones facing the wrong way, people facing away from what they look at, empty or dull pictures, things that cover the face. Two or three rounds are normal. Crop a detail if unsure.
- A drawing (sign, screen, photo) that is blank in the first still is usually just loading; take the still again. In filming everything is shown once beforehand.

## Report (short)
Which shots you have looked at and at which times; which are weakest and why; cue times that changed (shot, old, new); fixes needed in other files; 6 stills that show your best work. Nothing about how hard it was.

## State, 2027-01-02

Finished and approved by the user: 52 shots, 2:31. Files in `renders/post-101/` (`see-you-tomorrow.mp4`, `cover.png`, `post.txt`).

- To change a shot, edit it in `scene101A`, `B` or `C.luau`, run `python src/studio/join101.py`, then `EPISODE=101 PY src/studio/produce.py`. It films only what changed, as long as the edit stays inside that one shot; a changed helper or any other `.luau` file films everything again (about an hour).
- After Studio restarts, run `setup.luau` first, or it records a wide picture that turns out blurry. `play.py` stops if that happens.
