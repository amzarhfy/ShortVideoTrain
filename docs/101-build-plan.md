# 101 "See you tomorrow": how it is built

Read first: `scripts/101-see-you-tomorrow.md` (the approved story, look and movement), then `src/studio/README.md`. This file wins where they differ.
It is a love story with a light, warm, clean anime look: soft light, clear bright colours, rounded shapes, small lovely details. Not realistic, not empty.
The picture is upright, 1080x1920, so it is narrow: what matters must fit a tall frame, and height (shelves, windows, sky) is as useful as width.

## Rules for everybody
- One owner per file (table below). Never edit somebody else's file. No commits, no pushes, no branches, no stash.
- This folder is copied to a public repository every few minutes. Write no real person's name, place, app, e-mail or private detail anywhere in it. Made-up names only: Greywick, Costa Lume, Gullmail.
- Never: press Play, record, save, publish or close the place; upload or generate anything in the Roblox account (`generate_*`, `upload_image`, `store_image`, `open_cloud_invoke`); buy anything; run `voices.py`, `produce.py`, `play.py film`, `props.luau` or anything else that makes voices or video. This laptop crashes under load: one job at a time, no background jobs, no loops that poll.
- Studio is shared. Use only `mcp.py luau FILE` and `peek101.py`; both wait for a lock, so jobs run one by one. Keep each job under 40 seconds and build in chunks with `task.wait()`. If Studio stops answering, wait a minute, try once more, then stop and report it.
- Roblox is newer than your training. Look up any engine call you are unsure of.
- Free Creator Store models are allowed if they help (`search_asset` / `insert_asset` through `mcp.py call`); delete every `LuaSourceContainer`, anchor everything, keep the triangle count low. Our own parts are fine and often look cleaner. Signs and posters are drawn with SurfaceGuis, never uploaded.
- Only ASCII characters in every `.luau` file.
- Running a build file twice gives the same result: delete your own things, then build. Use `Random.new(seed)`.
- No sounds in Studio, and no scripts, tweens, physics, ParticleEmitters or anything else that moves by itself. Filming runs up to 5 times slower than real time, so anything that moves must be set by a function of `t` (seconds).
- At most about 2,500 parts for each set, fewer if it looks as good.
- Look at your own photos critically and fix what looks wrong before you report: gaps, flicker where two surfaces share a plane, floating things, empty corners, bad scale. Crop, compare, redo. Two or three rounds are normal.

Python, in Git Bash from the repository folder:
```
PY=/c/Users/yifah/AppData/Local/Programs/Python/Python313/python.exe; export PYTHONUTF8=1 MSYS_NO_PATHCONV=1
$PY src/studio/mcp.py luau src/studio/FILE.luau
$PY src/studio/peek101.py 101_NellRoom cosy 101-nellroom=2893,5,14=2893,4,0=45 --who "Nell:2893,0,0,20"     # see its help text
```

## Scale and axes
Blocky people: 5 studs tall with hair, feet on the floor, middle of the head 4.9 above the feet, shoulders 4.1, hips 2.2, body 2 wide and 1 deep, 4 wide with the arms. A seat is 1.5 high and 1.6 deep, a desk or table 2.7 high, a door 7 x 4. A turn of 0 faces +Z, towards the usual camera. Ceilings: 9 or more, or none.

## Where things are
Sets are Models in `ServerStorage.Sets`, built at their final world position. They only stand in the world in the shots that name them, so a build file must leave nothing in `workspace`. Give every Model a PrimaryPart or none, but never move it. Each set starts in the state "Starts as".

| Set (Model name) | Centre, floor | Owner file |
|---|---|---|
| `101_Street` Greywick street | x 2100, y 0 | `greywick101.luau` |
| `101_NellRoof` | x 2300, y 0 (roof floor) | `greywick101.luau` |
| `101_NellRoom` | x 2886 to 2899.7, back wall z -7 | `greywick101.luau` |
| `101_Exam` | x 2450, y 0 | `costa101.luau` |
| `101_Kitchen` | x 2550, y 0 | `costa101.luau` |
| `101_Porch` with steps, beach, bench, sea | x 2900.3 to 2914, back z -7; beach and sea beyond | `costa101.luau` |
| `101_Phone` the giant phone for close-ups | x 2650, y 0 | `phone101.luau` |
| `101_Skies` both benches, one sky | x 3700, y 0 | `skies101.luau` |

**Both homes stand side by side and share one wall** at x = 2900 (from 2899.7 to 2900.3, z -7 to +5, y 0 to 11). `costa101.luau` does not build it; `greywick101.luau` builds it as a separate small Model `101_Wall` with a part named `NellSide` and a part named `TaviSide` (each 0.3 thick, each in the style of its own home). The front (z > 6) is open for the camera on both sides. In the "both homes" shots the camera stands near (2900, 5, 20 to 30) and sees both halves at once, so each person is within 4 studs of the wall. Both floors are y = 0. Nothing of one home may be visible from inside the other.

A thing that moves, opens, lights up or changes is a separately named part or Model directly inside the set, with its closed or normal position as built. List every one of them at the top of your file with its name, position and how to use it: the people who stage the shots only read that list.

### 101_Street (Greywick: always wet, cosy, blue-grey with warm windows)
Street along Z, 26 wide, from z +30 to -90, with pavements, narrow tall houses, shop fronts, wet reflecting ground and puddles. Camera usually near (2100, 5, 12) looking towards -Z. Needs: a bus stop with a shelter, a bench and a round sign GREYWICK at about (2106, 0, -4); `Bus` (a funny small double-decker, parked out of sight at z -80, with open windows so that somebody can be seen sitting inside; also say where a passenger sits); `LampPost` at about (2096, 0, -2), the one she walks into; `Umbrellas` (about 24 umbrellas at head height in varied colours, each a Model, used as a crowd seen from above); a lit window `NellWindow` high in a house (about y 16) with room behind it for her to stand or sit, seen from outside (say where she stands and from where the camera looks in); `NewYear` (bunting, string lights, lanterns; hidden except on New Year's Eve, so it must be easy to hide: one Model).
### 101_NellRoom (small, warm, messy attic room)
Bed along the left or back wall (say where the mattress is, its height, and the pillow), `Pillow`, `Blanket` (flat) and `BlanketOver` (a lump for when she hides under it; hidden at first), bedside table, `Lamp` with its light, a window in the back wall with `Rain` (streaks on the glass) and behind it `SkyDay` and `SkyNight` (each showable alone), fairy lights, books, plants, posters, rubber duck, a shelf with a `Jar` for coins (with about 6 stages `Coins1` to `Coins6`), a wall `Calendar`, a `Clock` with `HourHand` and `MinuteHand` near the shared wall, a small low table near the shared wall for noodles. Free floor of about 5 x 5 beside the shared wall and in front of the bed.
### 101_NellRoof
Flat roof with a low wall, chimneys, water tank, washing line, `RoofDoor` (a little stair hut; the door turns on its hinge), string lights, a bench facing -Z, and the town of Greywick around and below it with hundreds of lit windows, at night. Camera looks from behind the bench and from the front.
### 101_Exam (bright old school hall)
Six rows of four desks facing +Z, tall windows, a big clock with hands, a blackboard behind the camera side, one desk in the front row (say where) for Tavi. Extras sit at some of the others. Camera slides along the desks at z = +8. Must also look good with no colour at all.
### 101_Kitchen (small, warm, tiled, sunny)
Round table with three stools and a soup pot, `Soup1` to `Soup3` bowls, cooker, shelves, window with sun, and one long wall with about 14 framed wedding photos: couple after couple of blocky people in the same two hats (drawn with SurfaceGuis), then one empty `Nail` with a pale empty patch. Camera pans along that wall at 6 studs.
### 101_Porch (Tavi's place: wooden porch by the sea)
Desk and `Chair` facing +Z, with his back to the open railing and the sea; near the shared wall a free floor of 5 x 5 with a cushion. `BookRow` (12 or more separate books on a long low shelf, `Book1`, `Book2` ... that can fall like dominoes), `DeskLamp` with its light, `Books` (piles on the desk that he sweeps off), a `Textbook` that stands open (a separate Model: open and closed versions), a low table for noodles, a wall or post with `Calendar`, `Clock` (same hands as hers), `Jar` with `Coins1` to `Coins6`, a door from the house where his parents come in (`HouseDoor`), lanterns, drying nets, shells, a hammock if there is room. Back: open view of sea and sky. Steps at the right (x about 2914 to 2918) lead down towards -Z to a beach at y -3 and a bench (about x 2912, z -24) facing -Z and the sea. The sea goes to the horizon, so build it wide (x 2901 to 3200, z -30 to -500, y about -3.6), stylised and beautiful, with soft lines of foam; waves move by a function of t (say how). It must look right by day and by night, and may not show in Nell's window.
### 101_Phone
A giant phone, screen about 9 x 16 studs, for full-screen close-ups (shots 4, 5, 15, 16, 24 and video-call close-ups). See "Phone screens".
### 101_Skies
Left: a piece of Nell's roof with a bench facing -Z. Right: a piece of beach with a bench facing -Z and the sea. A dark gap between them. The camera looks towards -Z from behind, and towards +Z from the front. `Left` and `Right` are two Models that can slide together until the two benches become one (say by how much), so that in the last shot the gap is gone; the sky behind is one. Two clocks that reach twelve, `ClockLeft`, `ClockRight`, with `HourHand` and `MinuteHand`. A dark, calm, star-filled sky with much free room above for fireworks.

## People: `cast101.luau` (run `ONLY` for the new ones)
Nell and Tavi are approved: same faces, hair, clothes. New people in the same anime style: `Father101`, `Mother101`, `Teacher101`, and eight extras `Extra1` to `Extra8` (adults of all ages, different hair, skin, clothes; used as students, people at the bus stop, people who clap). Variants: `NellTowel` (towel round her hair), `NellFringe` (a badly cut, crooked, too short fringe), `NellWinter` (the same jumper with a scarf and a party hat, New Year).
Joints are Motor6Ds named Root, Waist, Neck, LeftShoulder, LeftElbow, LeftWrist, RightShoulder ..., LeftHip, LeftKnee, LeftAnkle, RightHip ...

## Props: `phone101.luau` and `props101.luau`, in `ServerStorage.Props`
Never clear that folder; delete and rebuild only your own, whose names all end in 101. Each is a Model whose PrimaryPart `Grip` is invisible and sits in the middle of the palm; other pieces are welded to it with `Weld` (see `props.luau`). In the hand, the grip's +Y points up the arm to the elbow, and -Z points the way the palm faces when the arm hangs forward.
- `phone101.luau`: `Phone101` (0.55 x 1.1 x 0.08, held upright, the screen on the side facing its holder) and the giant `101_Phone`. Tavi's has a coral case, `PhoneT101`; Nell's a lilac one, `PhoneN101`.
- `props101.luau`: Potato101 (the potato in sunglasses, a real 3D one, the mascot of the film, so make it charming), Umbrella101, TinyUmbrella..., Spoon101, NoodleBowl101 with Chopsticks101, PiggyBank101 and PiggyBroken101 with three coins, Textbook101 (MATH), Pen101, Paper99 (an exam paper: 99, with a little potato in the corner), Card99, Medal101 (on a ribbon, lies over a neck), Scissors101 (small, ordinary), Towel, Sparkler101, PartyHat101, Cushion101, Coin101, CalendarPage101, Umbrella for each extra in other colours (Umbrella101 takes a colour), Lamppost not needed.

### Phone screens: ModuleScript `ReplicatedStorage.Screen101` (made by `phone101.luau`)
`require(Screen101)(screenPart, name, options)` draws a screen on any phone (hand phone or giant one) and returns `step(t)`, or nothing if it never moves. Names: `off`, `home` (the Gullmail logo, a small white gull, flies in), `swipe` (profile pictures flying past: a flexed arm, a sports car, a man with a big fish, a man with a bigger fish; options.stop = the time it stops dead on the potato), `potato` (profile with the potato in sunglasses, name TAVI), `chat` (options.messages = list of {from = "me" or "them", text or picture, at = seconds}; `typing` dots; fills and scrolls), `clouds` (photos of clouds, the last shaped like a potato), `voice` (a voice message with a moving sound wave), `photo` (options.who, loads from the top down), `call` (options.who = "Nell" or "Tavi", options.face = an expression, or options.faces = { {time, expression}, ... }, a small picture of yourself in the corner, a timer), `ringing` (options.label = "MATH HOMEWORK"), `deleting` (a message typed and deleted again and again).
People on a screen must be our own anime faces, recognisable at once. ViewportFrames do not show SurfaceGuis, so layer three things: a ViewportFrame with head, body and back hair, then the drawn face (clone the frames of `model.Faces.<expression>`), then a second ViewportFrame with only the front hair and glasses. Mouths can talk (`<expression>_talk`).

## Effects: `skies101.luau` makes ModuleScript `ReplicatedStorage.FX101`
`require(FX101).KIND(folder, options)` builds the effect inside `folder` and returns `step(t)`, a pure function of t, exactly as `fx.luau` explains at its top (read it, reuse its way of working). Kinds: `firework` (at, color, when, size: rises, opens, falls, glows; a light that colours faces and ground), `rain` (box), `ripples` (on puddles), `splash` (from the bus), `steam` (at), `notes` (small music notes), `pages` (calendar pages flying off), `sparks` (for a sparkler, at = function of t), `hearts` (tiny, rare), `coins` (drop from a to b), `puff` (dust), `glow` (a phone's light on a face: at = function, color, on = function of t), `stars` (twinkle), `confetti`.

## Sound: `src/audio/sounds101.py`, and the 101 blocks in `mix.py`, `voices.py`
Additions only: never change a line that episodes 004 and 005 use.

## Staging (later)
`stage101.luau` (movement) and `scene101.luau` (52 shots) come after the sets. Their owners read the lists at the top of your files.
