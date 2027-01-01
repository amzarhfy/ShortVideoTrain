# Building in Roblox Studio

One Studio window is shared by everyone working on this. Python: `/c/Users/yifah/AppData/Local/Programs/Python/Python313/python.exe` (plain `python` is a broken stub).

```
PY src/studio/mcp.py luau FILE.luau              run a Luau file in the open place (Edit mode)
PY src/studio/mcp.py shot NAME 0,6,12 0,3,0      photo: camera position, look-at point -> renders/NAME-*.jpeg
PY src/studio/mcp.py call TOOL '{"json": 1}'     any Studio tool; PY src/studio/mcp.py list shows them
PY src/studio/produce.py [--shots A-B] [-o OUT]  film in short sections, join and mix; run it again after a crash
```
In Git Bash, prefix a command with `MSYS_NO_PATHCONV=1` if an argument gets mangled. WARN lines about WebSocket resets are harmless.

## Space and scale
- Blocky R6 characters, standard size: 5 studs tall, feet at y = 0.
- The street runs along Z. The camera stands near z = +12 looking towards -Z. Juno stands near (2, 0, 0), facing +Z.
- Street surface top is y = 0. Street is x = -13 to 13, z = +30 to -130. Houses stand beyond x = -13 and x = +13.
- Test areas, so photos don't overlap: cast at x = 300, villain at x = 500, bakery at x = 700, lead at x = 800, office at x = 900. Nothing else goes there.

## Who owns what
| Part | File | Lives in |
|---|---|---|
| Town | `src/studio/town.luau` | `workspace.Town` |
| Cast | `src/studio/cast.luau` | `ServerStorage.Cast` (one R6 Model per character) |
| Seamstress | `src/studio/seamstress.luau` | `ServerStorage.Cast.Seamstress` |
| Office and bakery | `src/studio/interiors.luau` | `workspace.Interiors` |
| Lighting, animation, camera, recording | `setup.luau`, `light.luau`, `stage.luau`, `scene.luau`, `play.py` | `Lighting`, `ReplicatedStorage` |
| Voices, captions, mix | `src/audio/` | files only |

## Rules
- Each Luau file rebuilds its own part from nothing: delete your own folder, then build. Running it twice gives the same result. Use `Random.new(seed)`.
- Touch only your own file and folder. Never change Lighting, the camera, the device simulator or another part.
- Never press Play, record, save or publish the place, and never upload to or generate assets in the user's Roblox account (`generate_*`, `upload_image`, `open_cloud_invoke`, `store_image`).
- Free assets only. Delete every `LuaSourceContainer` in anything you insert, and anchor scenery.
- Build in chunks of a few hundred parts with `task.wait()` between them, or Studio freezes.
- Original characters: no blue hoodie with brown hair, and no hat-and-navy-coat villain, as those belong to the reference videos.
- Don't commit or push; the lead does that.
