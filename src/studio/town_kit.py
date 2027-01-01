"""Insert the extra free Creator Store models the town uses into ServerStorage.TownKit, with every script removed.
Run once before town.luau. ServerStorage.Kit (kit.py) is left alone."""
import sys

from mcp import Studio

KIT = {"Lamp3": 5539252562, "Trough": 4542793421, "Bush": 8344171779, "BushTall": 10842648544,
       "Urn": 9575463814, "Pot": 5135125709}
CLEAN = """
local out = {}
for _, m in game.ServerStorage.TownKit:GetChildren() do
	local scripts, parts, tris = 0, 0, {}
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1; d:Destroy() end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = true; parts += 1; tris[d.ClassName] = (tris[d.ClassName] or 0) + 1 end
	end
	local s = "" for k, v in tris do s ..= k .. "=" .. v .. " " end
	table.insert(out, ("%s [%s] size=%s parts=%d (%s) scriptsRemoved=%d"):format(m.Name, m.ClassName, m:IsA("Model") and tostring(m:GetExtentsSize()) or "-", parts, s, scripts))
end
return table.concat(out, "\\n")
"""
sys.stdout.reconfigure(encoding="utf-8")
with Studio() as s:
    def luau(code):
        return s.call("execute_luau", {"datamodel_type": "Edit", "code": code})["content"][0]["text"]
    luau('local f=game.ServerStorage:FindFirstChild("TownKit") or Instance.new("Folder"); f.Name="TownKit"; f.Parent=game.ServerStorage; f:ClearAllChildren()')
    for name, id_ in KIT.items():
        r = s.call("insert_asset", {"datamodel_type": "Edit", "assetId": str(id_), "assetName": name,
                                    "assetType": "Model", "parentPath": "game.ServerStorage.TownKit"})
        if r.get("isError"):
            print(name, "FAILED", r["content"][0]["text"][:200])
    print(luau(CLEAN))
