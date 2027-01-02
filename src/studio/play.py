"""Stage shots from scene.luau in Roblox Studio.

python src/studio/play.py still 1:0.8 9:0.5            photos of shot 1 at 0.8 s and shot 9 at 0.5 s (Edit mode)
python src/studio/play.py film 1-6 renders/out.mp4     plays shots 1 to 6 and records them, trimmed to start exactly on shot 1
                                                       (a number after the file name = seconds to settle first, default 4)
Shot lengths and mouth movement come from the episode's timeline.json when it exists. EPISODE=005 picks the episode, as in
src/audio/voices.py; its shots are in scene005.luau. PART=A reads scene101A.luau, a part of the film that is still being staged.
"""
import json
import os
import subprocess
import sys
import time
from pathlib import Path

from mcp import ROOT, CameraLock, Studio, show

sys.path.append(str(ROOT / "src/audio"))
from voices import EPISODE, TIMELINE

HERE = Path(__file__).parent
SLOW = 5  # the full town draws about 10 frames a second, so film in slow motion and speed the recording up
def slow(jobs):
    """SLOW, or less for a long shot: Studio stops every recording at 30 seconds."""
    return min(SLOW, 28 / (jobs[-1]["stop"] - jobs[0]["start"])) if jobs else SLOW


LOCAL = {"Stage": "stage101.luau" if EPISODE == "101" else "stage.luau", "Scene": "scene.luau" if EPISODE == "004" else f"scene{EPISODE}{os.environ.get('PART', '')}.luau", "Face": "face.luau"}
DIRECTOR = """
local RS, run = game:GetService("ReplicatedStorage"), game:GetService("RunService")
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local Stage, scene, job = require(RS:WaitForChild("Stage")), require(RS:WaitForChild("Scene")), require(RS:WaitForChild("Job"))
local look = require(RS:WaitForChild("Looks"))
local gui = Instance.new("ScreenGui")
gui.IgnoreGuiInset, gui.DisplayOrder = true, 100
local slate = Instance.new("Frame")
slate.Size, slate.BorderSizePixel, slate.BackgroundColor3, slate.Parent = UDim2.fromScale(1, 1), 0, Color3.new(0, 1, 0), gui
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local cam, now, current, currentLook = workspace.CurrentCamera, 0, nil, nil
local SLOW = workspace:GetAttribute("Slow")
local LEAD = 1.2 / SLOW -- green slate first, so the recording can be cut exactly where the story starts
local function enter(i)
	local s = scene[job[i].n]
	s.length = job[i].stop - job[i].start
	for _, a in s.actors or {} do if a.talk then a.mouth = job[i].mouth; a.talkAt, a.talkEnd = job[i].talkAt, job[i].talkEnd end end
	if s.look ~= currentLook then look(s.look); currentLook = s.look end
	Stage.setup(s)
	current = i
end
Stage.keep = true
task.spawn(function() game:GetService("ContentProvider"):PreloadAsync({ RS:WaitForChild("Cast") }) end)
local warm = 0 -- while the slate is up, show every shot once so nothing loads on camera
workspace:GetAttributeChangedSignal("Go"):Connect(function() now = -LEAD end)
run:BindToRenderStep("Director", Enum.RenderPriority.Camera.Value + 1, function(dt)
	cam.CameraType = Enum.CameraType.Scriptable
	if workspace:GetAttribute("Go") then now += dt / SLOW end
	if not workspace:GetAttribute("Go") then
		warm += dt
		local w = math.floor(warm / 1.2) + 1
		if w > #job then w = 1 end
		if w ~= current then enter(w) end
	elseif now < 0 and current ~= 1 then enter(1) end
	local i = current or 1
	while i < #job and now >= job[i].stop - job[1].start do i += 1 end
	if i ~= current then enter(i) end
	local t = now - (job[i].start - job[1].start)
	if not workspace:GetAttribute("Go") then t = warm % 1.2 / 1.2 * (job[i].stop - job[i].start) end -- run through it, so the whole camera move has loaded
	local cf, fov = Stage.step(math.max(0, t))
	cam.CFrame, cam.FieldOfView = cf, fov
	slate.Visible = now < 0 or not workspace:GetAttribute("Go")
end)
"""


def lua(v):
    if isinstance(v, dict):
        return "{" + ",".join(f"[{lua(k)}]={lua(x)}" for k, x in v.items()) + "}"
    if isinstance(v, (list, tuple)):
        return "{" + ",".join(map(lua, v)) + "}"
    return json.dumps(v) if v is not None else "nil"


def job(first, last):
    """Start, stop and mouth times per shot; 2 seconds each until the voices exist."""
    if not TIMELINE.exists():
        return [{"n": n, "start": 2.0 * (n - first), "stop": 2.0 * (n - first + 1)} for n in range(first, last + 1)]
    return [shot_times(s) for s in json.loads(TIMELINE.read_text(encoding="utf-8"))["shots"] if first <= s["n"] <= last]


def shot_times(s):
    out = {"n": s["n"], "start": s["start"], "stop": s["end"]}
    if s["mode"] == "dialogue":  # mouths move only for spoken lines, in seconds from the start of the shot
        out |= {"mouth": [[a - s["start"], b - s["start"]] for a, b in s["mouth"]],
                "talkAt": s["clip_start"] - s["start"], "talkEnd": s["clip_end"] - s["start"]}
    return out


def luau(s, code, model="Edit"):
    r = s.call("execute_luau", {"datamodel_type": model, "code": code})
    text = "\n".join(c.get("text", "") for c in r["content"])
    if r.get("isError"):
        raise SystemExit(text)
    return text


def install(s, jobs):
    mods = {n: (HERE / f).read_text(encoding="utf-8") for n, f in LOCAL.items() if (HERE / f).exists()}
    mods["Job"] = "return " + lua(jobs)
    for name, src in mods.items():
        luau(s, f"""local RS = game:GetService("ReplicatedStorage")
for _, o in RS:GetChildren() do if o.Name == {lua(name)} or o.Name:match("Tmp$") then o:Destroy() end end
local m = Instance.new("ModuleScript") m.Name = {lua(name)} m.Source = {lua(src)} m.Parent = RS""")
    luau(s, f"""local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
for _, n in {{"Cast", "Props", "Sets"}} do -- Play can't see ServerStorage, so it gets copies; stills read ServerStorage itself
	if RS:FindFirstChild(n) then RS[n]:Destroy() end
	if {lua(bool(jobs) or EPISODE != "101")} and SS:FindFirstChild(n) then
		local f = Instance.new("Folder")
		f.Name = n
		for _, m in SS[n]:GetChildren() do if {lua(EPISODE != "101")} or RS.Scene.Source:find(m.Name, 1, true) or m.Name == "Nell" or m.Name == "Tavi" then m:Clone().Parent = f end end
		f.Parent = RS
	end
end
game:GetService("ChangeHistoryService"):ResetWaypoints() -- the undo history once grew to 7 GB
local sps = game:GetService("StarterPlayer").StarterPlayerScripts
if sps:FindFirstChild("Director") then sps.Director:Destroy() end
local d = Instance.new("LocalScript") d.Name = "Director" d.Source = {lua(DIRECTOR)} d.Parent = sps
game:GetService("Players").CharacterAutoLoads = false
workspace.StreamingEnabled = false
workspace:SetAttribute("Go", nil)
workspace:SetAttribute("Slow", {slow(jobs)})""")


# Edit mode caches required modules, so each still requires fresh copies.
STILL = """
local RS = game:GetService("ReplicatedStorage")
local copies = {}
local function fresh(n) local c = RS[n]:Clone() c.Name = n == "Face" and "Face" or n .. "Tmp" c.Parent = RS table.insert(copies, c) return require(c) end
local stage, scene = fresh("Stage"), fresh("Scene")
local s, t = scene[%d], %f
s.length = %f
fresh("Looks")(s.look)
stage.setup(s)
local cf, fov = stage.step(t)
workspace.CurrentCamera.FieldOfView = fov
for _, c in copies do c:Destroy() end
task.wait(workspace:GetAttribute("StillLook") == s.look and 0.6 or 4) -- a new light needs seconds to settle
workspace:SetAttribute("StillLook", s.look)
local e, l = cf.Position, cf.Position + cf.LookVector * 10
return game:GetService("HttpService"):JSONEncode({ e.X, e.Y, e.Z, l.X, l.Y, l.Z })
"""
AFTER = """for _, n in {"Actors", "Sets"} do local f = workspace:FindFirstChild(n) if f then f:Destroy() end end
for _, a in workspace.Terrain:GetChildren() do if a:IsA("Attachment") and a.Name == "Hold" then a:Destroy() end end
if workspace.CurrentCamera:FindFirstChild("Tone") then workspace.CurrentCamera.Tone:Destroy() end
game:GetService("ChangeHistoryService"):ResetWaypoints()
workspace.CurrentCamera.FieldOfView = 70"""


def still(s, picks):
    for pick in picks:
        n, _, t = pick.partition(":")
        length = next((j["stop"] - j["start"] for j in job(int(n), int(n))), 2.0)
        CameraLock.path.touch()  # a lock older than 60 s counts as abandoned
        e = json.loads(luau(s, STILL % (int(n), float(t or 0.5), length)))
        show(s.call("screen_capture", {"datamodel_type": "Edit", "capture_id": "still",
                                       "camera_position": e[:3], "look_at_position": e[3:]}), ("" if EPISODE == "004" else f"{EPISODE}-") + f"shot{int(n):02d}" + (f"_{t}" if EPISODE == "101" else ""))
        luau(s, AFTER)


def film(s, jobs, out, settle=4):
    def text(tool, **a):
        r = s.call(tool, a)
        t = "\n".join(c.get("text", "") for c in r["content"])
        if r.get("isError"):
            raise SystemExit(f"{tool}: {t}")
        return t
    length = jobs[-1]["stop"] - jobs[0]["start"]
    with CameraLock():
        text("start_stop_play", is_start=True)
        try:
            time.sleep(settle)  # textures and lighting, on the first shot behind the green slate
            CameraLock.path.touch()  # a lock older than 60 s counts as abandoned
            text("video_capture", datamodel_type="Client", is_start=True)
            luau(s, 'workspace:SetAttribute("Go", true)', "Client")
            time.sleep(length * slow(jobs) + 2.5)
            info = json.loads(text("video_capture", datamodel_type="Client", is_start=False))
        finally:
            text("start_stop_play", is_start=False)
    raw = info["artifacts"]["video"]
    print("RAW", raw, info.get("warnings"))
    wide, high = map(int, subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=width,height", "-of", "csv=p=0", raw], capture_output=True, text=True, check=True).stdout.strip().strip(",").split(","))
    if high < wide:
        raise SystemExit(f"recorded {wide}x{high}, which would be blurry: Studio was restarted, so run setup.luau in it first")
    start = slate_end(raw)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{start:.3f}", "-i", raw, "-an", "-frames:v", str(round(length * 30)),
                    "-vf", f"setpts=PTS/{slow(jobs)},fps=30,scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920", "-c:v", "libx264",
                    "-crf", "16", "-preset", "fast", "-threads", "6", "-pix_fmt", "yuv420p", out], check=True)
    print("SAVED", out, f"{length:.2f}s, slate ended at {start:.3f}s")


def slate_end(raw):
    """Time of the first frame after the green slate."""
    w = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "frame=pts_time", "-of", "csv=p=0", raw],
                       capture_output=True, text=True, check=True).stdout.split()
    px = subprocess.run(["ffmpeg", "-v", "error", "-i", raw, "-vf", "scale=1:1", "-fps_mode", "passthrough", "-f", "rawvideo",
                         "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    green = [px[i + 1] > 150 and px[i] < 90 and px[i + 2] < 90 for i in range(0, len(px), 3)]
    if True not in green:
        raise SystemExit("no green slate in the recording, so the start can't be found")
    i = len(green) - green[::-1].index(True)
    return float(w[i].strip(","))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if sys.argv[1] == "still":
        with Studio() as st, CameraLock():  # from the install to the last photo, so nobody swaps the scene in between
            install(st, [])
            still(st, sys.argv[2:])
    else:
        a, _, b = sys.argv[2].partition("-")
        todo = job(int(a), int(b or a))
        with Studio() as st:
            install(st, todo)
            film(st, todo, sys.argv[3], *map(float, sys.argv[4:5]))
