"""Photos of episode 101's sets, which live in ServerStorage.Sets and only stand in the world while they are filmed.

PY src/studio/peek101.py SET[,SET] LOOK NAME=ex,ey,ez=lx,ly,lz[=fov] ...    -> renders/NAME-1.jpeg
   --who "Nell:2893,0,0,20;Tavi:2906,0,0"     people standing there for scale: x, y of the feet, z, turn (0 faces +Z)
   --run FILE.luau                            runs first; gets `sets` (name -> the clone) and `folder`, to open doors, test effects ...
"""
import argparse
import json
import sys
from pathlib import Path

from mcp import CameraLock, Studio, show

CODE = """
local SS, old = game:GetService("ServerStorage"), workspace:FindFirstChild("Peek")
if old then old:Destroy() end
local folder, sets = Instance.new("Folder"), {}
folder.Name, folder.Parent = "Peek", workspace
for _, n in %s do sets[n] = assert(SS.Sets:FindFirstChild(n), "no set " .. n):Clone() sets[n].Parent = folder end
for who, x, y, z, yaw in string.gmatch(%s, "(%%w+):([%%-%%d.]+),([%%-%%d.]+),([%%-%%d.]+),?([%%-%%d.]*)") do
	local m = SS.Cast[who]:Clone()
	m:PivotTo(CFrame.new(tonumber(x), tonumber(y) + m.Humanoid.HipHeight + m.HumanoidRootPart.Size.Y / 2, tonumber(z)) * CFrame.Angles(0, math.rad(180 + (tonumber(yaw) or 0)), 0))
	m.Parent = folder
end
local look = game.ReplicatedStorage.Looks:Clone()
look.Parent = game.ReplicatedStorage
require(look)(%s)
look:Destroy()
do
%s
end
task.wait(3)
"""
END = """if workspace:FindFirstChild("Peek") then workspace.Peek:Destroy() end
workspace.CurrentCamera.FieldOfView = 70
local look = game.ReplicatedStorage.Looks:Clone() look.Parent = game.ReplicatedStorage require(look)("day") look:Destroy()"""

if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sets"), ap.add_argument("look"), ap.add_argument("photos", nargs="+")
    ap.add_argument("--who", default=""), ap.add_argument("--run")
    a = ap.parse_args()
    names = "{" + ",".join(json.dumps(n) for n in a.sets.split(",")) + "}"
    extra = Path(a.run).read_text("utf-8") if a.run else ""
    with Studio() as s:
        def luau(code):
            r = s.call("execute_luau", {"datamodel_type": "Edit", "code": code})
            if r.get("isError"):
                raise SystemExit("\n".join(c.get("text", "") for c in r["content"]))
        with CameraLock():
            try:
                luau(CODE % (names, json.dumps(a.who), json.dumps(a.look), extra))
                for p in a.photos:
                    name, eye, look, *fov = p.split("=")
                    luau(f"workspace.CurrentCamera.FieldOfView = {float(fov[0]) if fov else 45} task.wait(0.3)")
                    CameraLock.path.touch()
                    show(s.call("screen_capture", {"datamodel_type": "Edit", "capture_id": name, "camera_position": [float(v) for v in eye.split(",")],
                                                   "look_at_position": [float(v) for v in look.split(",")]}), name)
            finally:
                luau(END)
