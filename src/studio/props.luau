-- Hand props in ServerStorage.Props: Scissors, Fish, Glass, Scarf, Strings. Each is a Model whose PrimaryPart sits in the hand.
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local folder = game.ServerStorage:FindFirstChild("Props") or Instance.new("Folder")
folder.Name, folder.Parent = "Props", game.ServerStorage
folder:ClearAllChildren()

local function prop(name)
	local m = Instance.new("Model")
	m.Name, m.Parent = name, folder
	local grip = Instance.new("Part")
	grip.Name, grip.Size, grip.Transparency, grip.CanCollide, grip.Massless, grip.Parent = "Grip", V(0.2, 0.2, 0.2), 1, false, true, m
	m.PrimaryPart = grip
	return function(size, cf, color, material, shape, mesh)
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material, p.CanCollide, p.Massless = size, color, material or M.SmoothPlastic, false, true
		if shape then p.Shape = shape end
		if mesh then
			local s = Instance.new("SpecialMesh")
			s.MeshType, s.Parent = mesh, p
		end
		p.CFrame, p.Parent = grip.CFrame * cf, m
		local w = Instance.new("Weld") -- a WeldConstraint would leave the piece behind when the grip jumps to a hand
		w.Part0, w.Part1, w.C0, w.Parent = grip, p, cf, p
		return p
	end
end
local cf, ang = CFrame.new, CFrame.Angles
local Cyl, Ball, Sphere = Enum.PartType.Cylinder, Enum.PartType.Ball, Enum.MeshType.Sphere

do -- golden scissors: the mesh of catalog item 5063334612
	local add = prop("Scissors")
	local d = Instance.new("HumanoidDescription")
	d.BackAccessory = "5063334612"
	local body = game.Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R6)
	local mesh = body:FindFirstChildOfClass("Accessory").Handle:FindFirstChildOfClass("SpecialMesh"):Clone()
	body:Destroy()
	local p = add(V(0.4, 1.6, 1), cf(0, -0.5, -0.5), rgb(255, 255, 255))
	mesh.Scale *= 0.36
	mesh.Parent = p
end
do -- a fish that has clearly been out for a while
	local add = prop("Fish")
	local skin = rgb(146, 138, 116)
	add(V(0.5, 0.95, 2.5), cf(0, 0.1, 0), skin, M.SmoothPlastic, nil, Sphere)
	add(V(0.52, 0.5, 1.9), cf(0, -0.1, -0.05), rgb(196, 188, 162), M.SmoothPlastic, nil, Sphere)
	add(V(0.12, 0.9, 0.5), cf(0, 0.35, 1.35) * ang(math.rad(-35), 0, 0), rgb(118, 108, 88))
	add(V(0.12, 0.9, 0.5), cf(0, -0.15, 1.35) * ang(math.rad(35), 0, 0), rgb(118, 108, 88))
	add(V(0.1, 0.4, 0.9), cf(0, 0.6, 0.05) * ang(math.rad(12), 0, 0), rgb(118, 108, 88))
	for _, x in { -0.25, 0.25 } do -- crossed-out eyes
		add(V(0.3, 0.34, 0.34), cf(x * 0.72, 0.22, -0.85), rgb(240, 236, 220), nil, Ball)
		for _, r in { 45, -45 } do add(V(0.04, 0.3, 0.06), cf(x * 1.36, 0.22, -0.85) * ang(math.rad(r), 0, 0), rgb(30, 26, 24)) end
	end
end
do
	local add = prop("Glass")
	local up = ang(0, 0, math.rad(90))
	add(V(1.15, 0.86, 0.86), cf(0, 0.1, 0) * up, rgb(222, 240, 250), M.Glass, Cyl).Transparency = 0.7
	add(V(0.85, 0.74, 0.74), cf(0, -0.02, 0) * up, rgb(112, 72, 30), M.SmoothPlastic, Cyl)
	for i, o in { V(0.1, 0.42, 0.08), V(-0.16, 0.41, -0.1), V(0.02, 0.42, -0.2) } do add(V(0.14, 0.05, 0.1) * (0.7 + i * 0.2), cf(o), rgb(64, 42, 22)) end
end
do
	local add = prop("Scarf")
	local wool, dark = rgb(206, 150, 40), rgb(168, 112, 24)
	for i = 0, 5 do
		add(V(0.75, 0.42, 0.2), cf(math.sin(i * 1.1) * 0.06, -0.15 - i * 0.4, 0) * ang(0, math.sin(i) * 0.25, 0), i % 2 == 0 and wool or dark, M.Fabric)
	end
	for x = -2, 2 do add(V(0.08, 0.3, 0.1), cf(x * 0.15, -2.45, 0), dark, M.Fabric) end
	add(V(0.95, 0.5, 0.6), cf(0, 0.1, 0), wool, M.Fabric, nil, Sphere)
end
do -- cut balloon strings, each with a knot of red rubber
	local add, r = prop("Strings"), Random.new(4)
	for _ = 1, 26 do
		local len = r:NextNumber(1.2, 2.6)
		local a = ang(r:NextNumber(-0.5, 0.5), 0, r:NextNumber(-0.5, 0.5))
		add(V(0.05, len, 0.05), a * cf(0, -len / 2, 0), rgb(240, 232, 222))
		add(V(0.2, 0.24, 0.2), a * cf(0, -len, 0), rgb(200, 20, 28), nil, nil, Sphere)
	end
end
return #folder:GetChildren() .. " props"
