# Part 2 build brief

Story and shots: `scripts/005-the-seamstress.md` and `.json` (82 shots; `set`, `action` and `camera` say what each needs). House rules: `src/studio/README.md`. Both apply to every job here.

## Rules for this job
- The laptop crashes under load. Never record voices, never film, never run ffmpeg on video. One Luau build at a time; build in chunks with `task.wait()`. Keep each set under about 1,500 parts.
- Studio is shared. Edit only your own files and folders. Part 1 is approved: never rebuild or change `workspace.Town`, `workspace.Interiors`, or Part 1's characters in `ServerStorage.Cast`.
- Photos: `PY src/studio/mcp.py shot NAME eye look LOOK` with LOOK = day, dusk, gloom, night or office. It takes turns and puts daylight back. Look at every photo yourself. Aim for 15 photos or fewer.
- The film is portrait 9:16, so what matters is a tall narrow picture about 6 to 14 studs wide. Captions cover the area just below the middle.
- Free assets only, every script stripped, nothing uploaded or generated. Original designs only.
- Blood is allowed and wanted where the script has it, but stylised: clean dark red shapes, no wounds or gore.
- Don't commit or push. Finish with: what you built, names, positions, good camera spots, photo paths, and anything unfinished or wrong.

## Who builds what
| Job | Files | Lives in |
|---|---|---|
| Cast | `cast.luau` (add to it) | `ServerStorage.Cast` |
| Shop and wedding | `shop.luau`, `wedding.luau` | `workspace.Shop` at x = 1000; `ServerStorage.Sets.Wedding` |
| Roof room and bridge | `roof.luau`, `bridge.luau` | `workspace.Roof` at x = 1200; `workspace.Bridge` at x = 1400 |
| Effects and storybook | `fx.luau`, `legend.luau` | `ReplicatedStorage.FX`; `workspace.Legend` at x = 1600 |
| Lead | everything else | |

Floors are at y = 0 and sets open towards +Z, where the camera is. Keep a clear floor in the middle, at least 8 wide and 6 deep, for the actors.

## Names the lead's code will use
- Cast: `Clara`, `ClaraBride`, `Edmund`, `Boy`, `Baker`, `Doctor`, `DadStitched`, `JunoNext`. R6, pivot and feet as in `cast.luau`, faces X / X_talk / X_blink as `face.luau` expects.
- Cracks: a folder `Cracks` in `Clara`, `ClaraBride` and `JunoNext`, holding SurfaceGuis `1`, `2`, `3`, all off. 1 = one thin crack under the left eye (their own left, -X, the Seamstress's side). 2 = across half the face. 3 = the whole face, bleeding.
- Shop: model `Shop` with `SmallScissors` on a hook by the window (a separate model, so it can vanish), `Window` glass, a `NightLights` and a `DayLights` folder of lamps.
- Effects: `require(FX).KIND(folder, options)` returns `step(t)`. Everything is a pure function of t seconds, so a still in Edit equals the same frame when filmed. No TweenService, no particles that depend on real time.
