"""Insert the free Creator Store models we use into ServerStorage.Kit, with every script removed."""
import sys

from mcp import Studio

KIT = {"Bench": 741384218, "Lamp": 14534508647, "OrangeTree": 71299636048402, "Car": 12230390682,
       "Balloon": 13551740208, "BuildingsA": 13249439394, "BuildingsB": 5581216695}
CLEAN = """
local kit = game.ServerStorage:FindFirstChild("Kit")
local out = {}
for _, m in kit:GetChildren() do
	local scripts = 0
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1; d:Destroy() end
	end
	local parts = 0
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = true; parts += 1 end
	end
	table.insert(out, ("%s [%s] size=%s parts=%d scriptsRemoved=%d"):format(m.Name, m.ClassName, m:IsA("Model") and tostring(m:GetExtentsSize()) or "-", parts, scripts))
end
return table.concat(out, "\\n")
"""
sys.stdout.reconfigure(encoding="utf-8")
with Studio() as s:
    def luau(code):
        r = s.call("execute_luau", {"datamodel_type": "Edit", "code": code})
        return r["content"][0]["text"]
    luau('local f=game.ServerStorage:FindFirstChild("Kit") or Instance.new("Folder"); f.Name="Kit"; f.Parent=game.ServerStorage; f:ClearAllChildren()')
    for name, id_ in KIT.items():
        r = s.call("insert_asset", {"datamodel_type": "Edit", "assetId": str(id_), "assetName": name,
                                    "assetType": "Model", "parentPath": "game.ServerStorage.Kit"})
        if r.get("isError"):
            print(name, "FAILED", r["content"][0]["text"][:200])
    print(luau(CLEAN))
