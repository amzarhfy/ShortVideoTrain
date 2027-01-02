-- What happens in each shot of script 005, in the format of scene.luau. fx(folder, models) is explained in stage.luau.
-- Positions come from shop, wedding, roof, bridge and legend.luau.
local V, C, rad, rgb = Vector3.new, CFrame.new, math.rad, Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local FX = setmetatable({}, { __index = function(_, k) return require(RS.FX)[k] end })
local clamp = math.clamp
local scene = {}

---------------------------------------------------------------- helpers
local function ease(t, a, b) -- 0 before a, 1 after b
	local u = clamp((t - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function crack(model, level)
	for _, g in model.Cracks:GetChildren() do g.Enabled = g.Name == tostring(level) end
end
local function cracked(level)
	return function(_, m) crack(m[1], level) return function() end end
end
local function block(folder, size, color, material, shape)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material, p.Shape = size, color, material or Enum.Material.SmoothPlastic, shape or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CastShadow, p.Parent = true, false, false, folder
	return p
end
local function hand(model, side, down) -- the end of an arm
	return model[side .. " Arm"].CFrame * C(0, -(down or 1), 0)
end
local function all(...) -- several effects at once
	local list = { ... }
	return function(t) for _, f in list do f(t) end end
end
local function each(model, fn)
	for _, p in model:GetDescendants() do fn(p) end
end

-- The sets keep their state between shots, so every shot puts its set into a known state first.
local function lamps(folder, on)
	each(folder, function(d)
		if d:IsA("Light") then d.Enabled = on
		elseif d:IsA("BasePart") and d.Name ~= "LightHolder" then d.Transparency = on and 0 or 1 end
	end)
end
local night
local DOOR
local function shop(s)
	local S = workspace.Shop
	if night ~= (s.look == "midnight") then
		night = s.look == "midnight"
		lamps(S.DayLights, not night)
		lamps(S.NightLights, night)
	end
	DOOR = DOOR or S:GetAttribute("DoorClosed") or S.Door:GetPivot()
	S:SetAttribute("DoorClosed", DOOR)
	S.Door:PivotTo(DOOR * CFrame.Angles(0, rad(s.door or 0), 0))
	local hook, glass = s.hook ~= false, s.glass ~= false
	for _, x in { { S.SmallScissors, hook, V(1003.88, 6.3, -6.74) }, { S.MirrorGlass, glass } } do
		local m, on = x[1], x[2]
		local home = m:GetAttribute("Home") or (m:IsA("Model") and m:GetPivot() or m.CFrame)
		m:SetAttribute("Home", home)
		m:PivotTo(on and home or home - V(0, 80, 0))
	end
end
local function roof(s, t)
	local R, open = workspace.Roof, s.open and ease(t, s.open[1], s.open[2]) * 2 or 0
	R.CurtainLeft:PivotTo(C(V(1197.8 - open, 8.35, -8.23)) * R.CurtainLeft:GetPivot().Rotation)
	R.CurtainRight:PivotTo(C(V(1202.2 + open, 8.35, -8.23)) * R.CurtainRight:GetPivot().Rotation)
end
local function bridge(s, t)
	local B, shown = workspace.Bridge, s.blood and s.blood(t) or 0
	for i = 1, 21 do B.BloodTrail[tostring(i)].Transparency = i <= shown * 21 and 0 or 1 end
	B.WaterDark.Transparency = 1 - (s.dark and s.dark(t) or 0)
end
local SETUP = { shop = shop, roof = roof, bridge = bridge }
local CURTAINS_OPEN = { -2, -1 }

---------------------------------------------------------------- 1-4 the legend
local function page(x, from, to)
	return { look = "night", cam = { from = V(x, 8, from), to = V(x, 8, to), look = V(x, 8, 0), fov = 40 } }
end
scene[1] = page(1570, 24, 21)
scene[2] = page(1600, 24, 21)
scene[3] = page(1630, 23, 19.5)
scene[4] = page(1630, 19.5, 19.5)
for n = 3, 4 do
	scene[n].fx = function() return function(t) require(workspace.Legend.Slice)(n == 4 and t or 0) end end
end

---------------------------------------------------------------- 5-18 Clara
local function inShop(cam, actors, more)
	local s = { set = "shop", look = "day", cam = cam, actors = actors }
	for k, v in more or {} do s[k] = v end
	return s
end
local DESK = { 1006.2, -5.9 }
local function clara(more)
	local a = { who = "Clara", at = DESK, pose = "sew", face = "smile" }
	for k, v in more do a[k] = v end
	return a
end
scene[5] = inShop({ from = V(1001, 5.8, 11), to = V(1002.6, 5.4, 6), look = V(1005, 4.8, -6), fov = 46 }, { clara({}) })
scene[6] = inShop({ from = V(1004.4, 5.3, 2.2), to = V(1005, 5.2, 1.2), look = V(1006.2, 4.4, -5.9), fov = 42 }, { clara({}) })
scene[7] = inShop({ from = V(1005.3, 5.3, -0.9), to = V(1005.5, 5.3, -1.2), look = V(1006.2, 4.9, -5.9), fov = 40 }, { clara({ pose2 = "idle", when = 0.25, face = "neutral", face2 = "happy", faceAt = 0.5 }) })
scene[8] = inShop({ from = V(1005.5, 5.3, -1.2), to = V(1005.7, 5.2, -2.1), look = V(1006.2, 5, -5.9), fov = 40 }, { clara({ pose = "idle", face = "happy", face2 = "sad", faceAt = 1.5 }) })

local function boy(at, more)
	local a = { who = "Boy", at = at, y = -0.9, face = "sad", balloons = 1, big = 2, height = 3.1, pose = "sulk" }
	for k, v in more or {} do a[k] = v end
	return a
end
scene[9] = inShop({ from = V(1002.6, 4.8, 9), to = V(1002, 4.8, 8), look = V(996.6, 5, -3.5), fov = 46 }, { boy({ 993.6, -3.9, 55 }, { to = { 997.6, -1.2 }, walk = 2.4, pace = 11 }) }, { door = -100 })
scene[10] = inShop({ from = V(999.9, 4.1, 4.6), to = V(999.7, 4, 3.9), look = V(998.4, 4, -1.2), fov = 42 }, { boy({ 998.4, -1.2, 18 }, { talk = true, pose2 = "clutch", when = 0.4 }) })
local TWO = { from = V(1000.4, 4.8, 12.6), to = V(1000.3, 4.7, 11.6), look = V(1000.1, 4.9, -1.2), fov = 44 }
scene[11] = inShop(TWO, { clara({ at = { 1001.9, -1.2, -72 }, pose = "kneel", prop = "Scissors", talk = true }), boy({ 998.3, -1.2, 62 }, { pose = "idle", face = "worried" }) })
scene[12] = inShop({ from = V(1000.3, 4.7, 11.6), to = V(1000.3, 5.2, 12), look = V(1000.1, 4.9, -1.2), lookTo = V(1000.1, 5.7, -1.2), fov = 44 }, {
	clara({ at = { 1001.9, -1.2, -72 }, pose = "kneel", prop = "Scissors", face2 = "happy", faceAt = 0.5 }),
	boy({ 998.3, -1.2, 62 }, { balloons = 0, pose = "idle", pose2 = "lookup", when = 0.3, face = "worried", face2 = "happy", faceAt = 0.4 }) })
scene[12].fx = function(f)
	local step = FX.snip(f, { at = V(998.5, 5, -1.9), hold = V(998.3, 3.9, -1.6), balloon = V(998.3, 7.4, -2.1), scale = 2, drift = V(0.3, 0, -0.5) })
	return function(t) step(t - 0.25) end
end
scene[13] = { look = "day", cam = { from = V(-4.5, 5, 9), to = V(-3, 8.5, 11), look = V(1.2, 4.6, -6), lookTo = V(1.2, 4.4, -12), fov = 46 }, actors = {
	{ who = "Barber", at = { 1, -4.2, 6 }, balloons = 4, face = "neutral" },
	{ who = "TownB", at = { 1.9, -8.4, -6 }, balloons = 3, face = "happy" }, { who = "TownA", at = { 1.1, -12.6, 4 }, balloons = 2, face = "neutral" },
	{ who = "TownD", at = { 1.8, -16.8 }, balloons = 5, face = "happy" }, { who = "Fishmonger", at = { 1.2, -21 }, balloons = 7, face = "happy" } } }
scene[14] = inShop({ from = V(1001, 5.2, 8.2), to = V(1000.8, 5.2, 7.2), look = V(999.5, 5, -0.6), fov = 50 }, { { who = "Baker", at = { 1000, -0.6, 6 }, pose = "present", face = "happy", face2 = "sly", faceAt = 0.9, talk = true, balloons = 1, balloonAt = 0.6, height = 1.4, offset = 1.3 } })
scene[14].fx = function(f, m)
	local loaf = block(f, V(0.8, 0.7, 1.7), rgb(140, 146, 132), Enum.Material.Slate)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, loaf
	return function() loaf.CFrame = C(hand(m[1], "Right", 1.1).Position + V(0.5, 0.75, 0.2)) * CFrame.Angles(0, 1.2, 0) end
end
scene[15] = inShop({ from = V(1000.9, 5.2, 7.4), to = V(1000.8, 5.2, 6.6), look = V(1000, 5.2, -0.6), fov = 42 }, { { who = "Doctor", at = { 1000, -0.6, 4 }, pose = "behind", face = "sly", talk = true, balloons = 1, balloonAt = 0.8, height = 1.4, offset = 1.2 } })
scene[16] = inShop({ from = V(1005.3, 5.3, -0.6), to = V(1005.5, 5.3, -1), look = V(1006.2, 4.9, -5.9), fov = 40 }, { clara({ pose = "idle", face = "tired", face2 = "neutral", faceAt = 1.6 }) })
scene[17] = inShop({ from = V(1002.6, 5.8, 13.4), to = V(1002, 5.6, 12.4), look = V(999.2, 4.7, -3), fov = 52 }, {
	{ who = "TownA", at = { 999, -1, -40 }, to = { 995, -4 }, turn = -130, turnAt = 0, walk = 3, face = "happy" },
	{ who = "TownB", at = { 997.2, -0.4, 30 }, pose = "wave", act = "wave", face = "happy" },
	clara({ at = { 1002.6, -1.6, -30 }, pose = "idle", pose2 = "wave", when = 0.6, act = "wave" }) }, { door = -100 })
scene[18] = inShop({ from = V(1001.8, 5.1, 4.2), to = V(1001.6, 5.1, 3.6), look = V(1001, 5, -1.8), fov = 42 }, { clara({ at = { 1001, -1.8, 6 }, pose = "idle", pose2 = "wave", when = 0.1, act = "wave", talk = true }) })

---------------------------------------------------------------- 19-25 where lies go
local GLASS = CFrame.lookAt(V(999.2, 5.7, -8.65), V(999.2, 5.7, 0))
local function swarm(from, count, grow)
	return function(f) return FX.swarm(f, { cf = GLASS, width = 6, height = 6, from = from, count = count, grow = grow, scale = 1 }) end
end
local function atNight(cam, actors, more)
	local s = inShop(cam, actors, more)
	s.look, s.lamp = "midnight", #actors == 0 and 0 or 1
	return s
end
scene[19] = atNight({ from = V(1002.4, 5.2, 9.5), to = V(1001, 5.5, 4), look = V(999.8, 5, -8.5), lookTo = V(999.3, 5.7, -8.5), fov = 42 }, { clara({ at = { 1003.4, 0.6, 196 }, pose = "idle", pose2 = "lookup", when = 2.4, face = "worried" }) })
scene[19].fx = swarm(5, 30, 4)
scene[20] = atNight({ from = V(999.6, 5.6, 1.5), to = V(999.3, 5.8, -1.8), look = V(999.2, 5.8, -8.6), fov = 42 }, {})
scene[20].fx = swarm(38, 44, 1)
scene[21] = atNight({ from = V(1001.8, 5, 4.6), to = V(1001.4, 5, 5), look = V(1000.4, 5.1, -4), fov = 42 }, { clara({ at = { 1001, -4.4, 14 }, to = { 1000.8, -1.6 }, walk = 2.6, pace = 5, look = 24, face = "worried", face2 = "shocked", faceAt = 1.2 }) })
scene[21].fx = swarm(44, 44, 1)
scene[22] = atNight({ from = V(1005.6, 6.2, 3.2), to = V(1005.5, 5.8, 2), look = V(1005.5, 4.5, -4.6), fov = 42 }, { clara({ pose = "palms", face = "worried" }) })
scene[22].fx = function(f, m)
	local palm = V(1005.2, 4.3, -4)
	return FX.thread(f, { points = { V(1002.6, 6.6, -5.4), V(1003.6, 5.2, -4.6), V(1004.5, 4.9, -4.1), palm }, length = 0.9, drop = { from = palm - V(0, 0.15, 0), to = V(1005.4, 3.05, -3.5), when = 0.7, size = 0.13 } })
end
scene[23] = atNight({ from = V(1009.1, 4.8, 5.8), to = V(1008.7, 4.85, 5.3), look = V(1004.1, 4.7, 0.2), fov = 64 }, { clara({ at = { 1003.9, 0, 42 }, pose = "sew", face = "worried", talk = true }) }, { glass = false })
scene[23].fx = swarm(44, 44, 1)
scene[24] = atNight({ from = V(1002.2, 5.9, 4.6), to = V(1002, 5.7, 4), look = V(1001, 4.8, -2), fov = 42 }, { clara({ at = { 1001, -2, 12 }, pose = "palms", face = "worried", face2 = "smile", faceAt = 0.8 }) })
scene[25] = inShop({ from = V(1002.2, 5.2, 3.6), to = V(1001.5, 5.1, 0.7), look = V(1001, 5, -2.8), lookTo = V(1001, 5, -2.8), fov = 40 }, { clara({ at = { 1001, -2.8, 8 }, pose = "idle", face = "tired", face2 = "shocked", faceAt = 2.2 }) })
scene[25].fx = cracked(1)

---------------------------------------------------------------- 26-32 Edmund
local function edmund(at, more)
	local a = { who = "Edmund", at = at, face = "happy" }
	for k, v in more or {} do a[k] = v end
	return a
end
scene[26] = inShop({ from = V(999.4, 3, 3.4), to = V(998.4, 3.2, 2), look = V(993.6, 4.5, -4), fov = 42 }, { edmund({ 993, -4.6, 46 }, { to = { 994.4, -3.2 }, walk = 1.3, pace = 7 }) }, { door = -100 })
scene[27] = inShop({ from = V(998.4, 3.2, 2), to = V(998.4, 3.2, 2), look = V(994.4, 4.6, -3.2), lookTo = V(994.2, 7.6, -3.6), fov = 44 }, { edmund({ 994.4, -3.2, 46 }, { pose = "proud" }) }, { door = -100 })
scene[28] = inShop({ from = V(1001.8, 5.2, 3.2), to = V(1001.6, 5.2, 2.7), look = V(1001, 4.9, -2), fov = 40 }, { clara({ at = { 1001, -2, 4 }, pose = "idle", pose2 = "cheek", when = 0.7, face = "smile", face2 = "worried", faceAt = 1.9 }) })
scene[28].fx = cracked(1)
scene[29] = inShop({ from = V(1000.5, 5.4, 11.4), to = V(1000.5, 5.3, 9.8), look = V(1000.55, 5, -1.6), fov = 42 }, { clara({ at = { 1002.3, -1.6, -58 }, pose = "sulk", face = "worried", face2 = "smile", faceAt = 1.2 }), edmund({ 998.8, -1.6, 64 }, { pose = "idle", pose2 = "charm", when = 0.2, talk = true }) })
scene[29].fx = cracked(1)
scene[30] = inShop({ from = V(1000.5, 5.3, 9.8), to = V(1000.5, 5.4, 11.4), look = V(1000.55, 4.9, -1.6), fov = 42 }, { clara({ at = { 1002.3, -1.6, -52 }, pose = "idle", pose2 = "clutch", when = 0.5, face = "happy" }), edmund({ 998.8, -1.6, 58 }, { pose = "present", pose2 = "kneel", when = 2 }) })
scene[30].fx = function(f, m)
	crack(m[1], 1)
	local stems = {}
	for i = 1, 7 do -- roses, red like the balloons
		local a = i * 2.4
		stems[i] = { block(f, V(0.34, 0.34, 0.34), rgb(206, 20, 40), nil, Enum.PartType.Ball), block(f, V(0.06, 0.9, 0.06), rgb(60, 120, 50)), V(math.cos(a), 0, math.sin(a)) * (i == 7 and 0 or 0.26) }
	end
	return function()
		local h = hand(m[2], "Right", 1.05).Position
		for _, s in stems do
			s[1].Position = h + V(0, 0.85, 0) + s[3]
			s[2].Position = h + V(0, 0.4, 0) + s[3] * 0.5
		end
	end
end
scene[31] = atNight({ from = V(1001.4, 5.5, 5), to = V(1000.2, 5.7, 0.6), look = V(999.4, 5.7, -8.6), fov = 42 }, {})
scene[31].fx = swarm(6, 48, 3.6)
scene[32] = atNight({ from = V(1002.6, 5.8, 5.2), to = V(1003, 5.9, 1.6), look = V(1005.4, 4.9, -6.3), lookTo = V(1004.5, 5.8, -6.6), fov = 42 }, { clara({ face = "smile" }) }, { hook = false })
scene[32].fx = function(f, m)
	crack(m[1], 1)
	local lace = {}
	for i = 1, 6 do lace[i] = block(f, V(2.6 - i * 0.14, 0.08, 1.5), i % 2 == 0 and rgb(250, 246, 240) or rgb(236, 230, 226), Enum.Material.Fabric) end
	for i, p in lace do p.CFrame = C(1006.2 + i * 0.04, 3.05 + i * 0.07, -3.6 + i * 0.05) * CFrame.Angles(rad(i * 2), rad(i * 7), 0) end
	return function() end
end

---------------------------------------------------------------- 33-46 the wedding
local ROWS = { { "TownC", -4.7, -8.6 }, { "Barber", 4.7, -8.6 }, { "Baker", -4.7, -4.6 }, { "TownA", 4.7, -4.6 }, { "Doctor", -8.4, -8.6 }, { "TownD", 8.4, -8.6 }, { "TownB", -4.7, -0.6 }, { "Mom", 4.7, -0.6 } }
local function guests(face, some, more)
	local out = {}
	for i, g in ROWS do
		if not some or table.find(some, g[1]) then
			local a = { who = g[1], at = { g[2], g[3], 180 }, face = g[1] == "Mom" and "guarded" or face }
			for k, v in more and more(i, g) or {} do a[k] = v end
			table.insert(out, a)
		end
	end
	return out
end
local function wed(cam, actors, more)
	local s = { look = "dusk", sets = { "Wedding" }, lamp = 0.4, cam = cam, actors = actors } -- a low lamp, as her dress is white
	for k, v in more or {} do s[k] = v end
	return s
end
local function bride(more, at)
	local a = { who = "ClaraBride", at = at or { 1.9, -13.6, -90 }, y = 0.66, face = "smile" }
	for k, v in more or {} do a[k] = v end
	return a
end
local function groom(more, at)
	local a = edmund(at or { -1.9, -13.6, 90 }, more)
	a.y = 0.66
	return a
end
local function with(list, ...)
	for i, a in { ... } do table.insert(list, i, a) end
	return list
end
scene[33] = wed({ from = V(0, 11, 17), to = V(0, 7, 9), look = V(0.2, 6.5, -16), lookTo = V(0.2, 5.6, -16), fov = 46 }, with(guests("happy"), bride(), groom()))
scene[33].fx = cracked(1)
scene[34] = wed({ from = V(3.1, 6.1, -9), to = V(2.9, 6.1, -9.4), look = V(-1.6, 5.7, -13.7), fov = 40 }, { groom({ pose = "hold", talk = true, turn = 76, turnAt = 0 }) })
scene[35] = wed({ from = V(2.9, 6.1, -9.4), to = V(1.5, 6.4, -9.6), look = V(-1.6, 5.9, -13.7), lookTo = V(-1.9, 7, -14), fov = 54 }, { groom({ pose = "hold", face2 = "cold", faceAt = 1.9, turn = 76, turnAt = 0 }) })
scene[35].fx = function(f) return FX.rise(f, { from = V(-2.9, 5, -15), to = V(-2.3, 9.1, -14.6), hold = V(-2.2, 5.4, -14.4), length = 2.3, scale = 1.25 }) end
scene[36] = wed({ from = V(-2.4, 6, -10.4), to = V(-1.9, 6, -10.9), look = V(1.9, 5.7, -13.6), fov = 36 }, { bride({ face = "smile", face2 = "numb", faceAt = 0.35, pose = "idle", pose2 = "lookup", when = 0.5, turn = -62, turnAt = -1 }) })
scene[36].fx = cracked(1)
scene[37] = wed({ from = V(-4.4, 7.4, -13), to = V(-3.8, 7.3, -13.1), look = V(1, 4.9, -13.6), fov = 44 }, { bride({ face = "numb", pose = "palms" }) })
scene[37].fx = function(f, m)
	crack(m[1], 1)
	local marks, r = {}, Random.new(8)
	for _, side in { "Right", "Left" } do
		for _ = 1, 16 do marks[block(f, V(0.05, 0.05, 0.26), rgb(214, 16, 34), Enum.Material.Neon)] = { side, C(r:NextNumber(-0.42, 0.42), r:NextNumber(0.05, 0.9), -0.53) * CFrame.Angles(rad(90), 0, 0) * CFrame.Angles(0, r:NextNumber(0, 3), 0) } end
	end
	return function() for p, k in marks do p.CFrame = hand(m[1], k[1]) * k[2] end end
end
-- every morning, from behind: he smiles at her and cuts his own string with her scissors
scene[38] = inShop({ from = V(1000.4, 5, 12), to = V(1000.6, 4.6, 10.2), look = V(1000.2, 4.9, -1), lookTo = V(1000.4, 4.5, 0), fov = 42 }, { clara({ at = { 1002.2, -3.4, -24 }, pose = "clutch", face = "happy" }), edmund({ 999.2, 0, 160 }, { pose = "behind" }) }, { hook = false })
scene[38].fx = function(f, m)
	crack(m[1], 1)
	local step = FX.snip(f, { at = V(1000.4, 4.4, 1.7), hold = V(1000.3, 2.9, 1.5), balloon = V(1000.4, 7.4, 0.6), scale = 1, drift = V(0.2, 0, -0.1) })
	local stolen = workspace.Shop.SmallScissors:Clone() -- the pair missing from her hook
	stolen:ScaleTo(stolen:GetScale() * 1.5)
	stolen.Parent = f
	local turn = stolen:GetPivot().Rotation
	return function(t)
		step(t - 1)
		local lift = ease(t, 0.3, 0.9) * 0.9 - ease(t, 1.2, 1.9) * 0.7
		stolen:PivotTo(C(hand(m[2], "Right", 1.1).Position + V(0.1, 0.3 + lift, 0.75)) * CFrame.Angles(0, 0, rad(180 + math.sin(clamp(t - 0.9, 0, 0.3) * 20) * 9)) * turn)
	end
end
local function unveil(model)
	local weld = model.Veil.Crown:FindFirstChild("VeilWeld")
	if weld then weld:Destroy() end
	model.Veil:Destroy()
end
scene[39] = wed({ from = V(0.3, 6, -3), to = V(0.2, 5.9, -4), look = V(0, 5.4, -13.6), fov = 44 }, { groom({ pose = "behind", pose2 = "point", when = 0.15, face = "furious", talk = true, look = -34 }, { -1.9, -13.4, 62 }), bride({ face = "shocked", pose = "idle", pose2 = "gasp", when = 0.3 }, { 1.9, -13.8, -34 }) })
scene[39].fx = function(_, m) crack(m[2], 2) unveil(m[2]) return function() end end
scene[40] = wed({ from = V(2.4, 5.8, -14.5), to = V(2, 5.8, -13.8), look = V(-9.4, 4.4, -7.6), lookTo = V(-3.4, 4.4, -6), fov = 44 }, guests("neutral"))
scene[41] = wed({ from = V(0.6, 5.9, -8.4), to = V(0.5, 5.9, -8.8), look = V(0.4, 5.7, -13.6), fov = 38 }, { bride({ face = "numb", face2 = "smile", faceAt = 0.4, pose = "clutch" }, { 0.4, -13.6, 0 }) })
scene[41].fx = function(_, m) crack(m[1], 2) unveil(m[1]) return function() end end
local BOY = { -3.4, -8.8, 168 }
scene[42] = wed({ from = V(-2, 4.3, -13.4), to = V(-2.2, 4.1, -12.8), look = V(-3.5, 4, -8.8), fov = 38 }, { boy(BOY, { balloons = 0, talk = true, face = "worried", pose = "idle", look = -10 }), { who = "TownC", at = { -4.3, -6.6, 168 }, pose = "reach", face = "shocked" } })
scene[43] = wed({ from = V(-2, 5, -14), to = V(1.5, 8.2, -18), look = V(-3.7, 5, -8.8), lookTo = V(-5, 6, -6), fov = 52 }, with(guests("shocked", nil, function(i) return { balloons = 1, balloonAt = 0.35 + i * 0.16, height = 2.2 } end), boy(BOY, { big = 1, height = 2, balloonAt = 0.1, face = "worried" })))
scene[44] = wed({ from = V(0, 17, 4), to = V(1.5, 21, 2), look = V(0, 2, -9), fov = 50 }, with(guests("neutral"), bride({ face = "shocked", pose = "gasp" }, { 0, -13.6, 0 })), { look = "storm", lamp = 1 })
scene[44].fx = function(f, m)
	crack(m[1], 2)
	unveil(m[1])
	local garlands, starts, r = workspace.Sets.Wedding:FindFirstChild("Garlands"), {}, Random.new(5)
	for i = 1, 46 do
		local a = i * 2.39996
		local d = 5 + 1.35 * math.sqrt(i)
		starts[i] = V(math.cos(a) * d * 0.55, r:NextNumber(6.5, 9.5), -10 + math.sin(a) * d * 0.95)
	end
	local step = FX.pull(f, { starts = starts, center = V(0, 5, -13.2), length = 3.2, reach = 0.8, balloon = 0.95 })
	return function(t)
		if garlands then garlands.Parent = nil end
		step(t - 0.3)
	end
end
scene[45] = wed({ from = V(4.5, 5.6, 2.4), to = V(-3, 6.4, 1), look = V(0, 6, -13.6), lookTo = V(0, 6.6, -13.6), fov = 44 }, { bride({ face = "shocked", face2 = "numb", faceAt = 1.7, pose = "idle", pose2 = "open", when = 0.6 }, { 0, -13.6, 0 }) }, { look = "storm", lamp = 1 })
scene[45].fx = function(f, m)
	local b = m[1]
	unveil(b)
	local dress, hair = {}, nil
	for _, p in b.Dress:GetChildren() do table.insert(dress, { p, p.Color, p.Position.Y }) end
	for _, a in b:GetChildren() do
		if a:IsA("Accessory") and a.Handle:FindFirstChild("HairAttachment") then hair = a.Handle:FindFirstChildWhichIsA("SpecialMesh") end
	end
	local brown, white = hair and hair.VertexColor, V(0.96, 0.93, 0.95)
	local heart = block(f, V(0.2, 0.2, 0.2), rgb(255, 0, 0))
	heart.Transparency, heart.Position = 1, V(0, 6, -11)
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Parent = rgb(255, 40, 60), 20, heart
	local storm = FX.storm(f, { center = V(0, 0.66, -13.6), build = 2.4 })
	local marks = {} -- the stitches and red tears of shots 80 and 81
	for i = 1, 7 do marks[block(f, V(0.03, 0.17, 0.025), rgb(226, 10, 30), Enum.Material.Neon)] = C(0.195 - (i - 1) * 0.065, -0.244, -0.63) * CFrame.Angles(0, 0, rad(i % 2 == 0 and 16 or -16)) end
	marks[block(f, V(0.39, 0.03, 0.022), rgb(226, 10, 30), Enum.Material.Neon)] = C(0, -0.244, -0.63)
	for _, x in { -0.2, -0.13, 0.13, 0.2 } do marks[block(f, V(0.035, 0.36, 0.02), rgb(168, 0, 16))] = C(x, -0.23, -0.625) end
	local order = {}
	for _, d in dress do -- red runs down from her face
		table.insert(order, { d[1], d[2], clamp(0.6 + (d[1].Name:match("Skirt(%d)") and tonumber(d[1].Name:match("Skirt(%d)")) or 0) * 0.45, 0, 2.2) })
	end
	return function(t)
		if workspace.Sets.Wedding:FindFirstChild("Garlands") then workspace.Sets.Wedding.Garlands.Parent = nil end
		storm(t + 0.4)
		crack(b, 3)
		for p, at in marks do p.CFrame = b.Head.CFrame * at end
		glow.Brightness = 0.7 * ease(t, 0, 2.2)
		for _, d in order do d[1].Color = d[2]:Lerp(d[2].R > 0.94 and rgb(150, 8, 26) or rgb(112, 6, 20), ease(t, d[3], d[3] + 0.8)) end
		if hair then hair.VertexColor = brown:Lerp(white, ease(t, 1.5, 2.8)) end
	end
end
scene[46] = wed({ from = V(0.4, 5.8, -3), to = V(0.1, 5.9, -7.4), look = V(0, 5.7, -13.6), fov = 42 }, { { who = "Seamstress", at = { 0, -13.6 }, y = 0.66, pose = "sulk", pose2 = "idle", when = 1.4, face = "cold" } }, { look = "storm", lamp = 1.1 })

---------------------------------------------------------------- 47-51 the years
local function office(cam, actors, dressing)
	return { look = "office", cam = cam, actors = actors, dressing = dressing }
end
scene[47] = office({ from = V(899, 4.6, 7.5), to = V(899.4, 4.8, 5.6), look = V(900, 5.2, -5), fov = 42 }, { { who = "Edmund", at = { 900, -6.2 }, pose = "proud", pose2 = "open", when = 0.5, face = "happy" } })
scene[48] = office({ from = V(899, 4.6, 7.5), to = V(899.4, 4.8, 5.6), look = V(900, 5.2, -5), fov = 42 }, { { who = "Mayor", at = { 900, -6.2 }, pose = "open", face = "grin" } })
scene[49] = office({ from = V(898.8, 5.2, 1.6), to = V(899.2, 6, 2.8), look = V(899.2, 5.3, -6), lookTo = V(899.8, 6.4, -8), fov = 50 }, { { who = "Mayor", at = { 900, -6, -8 }, pose = "proud", pose2 = "holdup", when = 0.3, prop = "Scissors", face = "cold", balloons = 1, height = 1.3, offset = 1.4, leave = 1.2 } })
local function onRoof(cam, actors, more)
	local s = { set = "roof", look = "starry", cam = cam, actors = actors }
	for k, v in more or {} do s[k] = v end
	return s
end
local function her(at, more)
	local a = { who = "Seamstress", at = at, face = "cold" }
	for k, v in more or {} do a[k] = v end
	return a
end
scene[50] = onRoof({ from = V(1196, -1, 36), to = V(1199, 6, 24), look = V(1195.5, 1, 9), lookTo = V(1200.4, 5.6, 4), fov = 40 }, { her({ 1201.2, 4.6, -12 }, { pose = "idle", pose2 = "reach", when = 1.1 }) })
scene[50].fx = function(f) return FX.rise(f, { from = V(1194, -5, 10), to = V(1199.6, 8.2, 7.4), hold = V(1199.4, 5, 7), length = 1.9, scale = 1.2 }) end
local CHAIR = { 1195.4, -3, 28 }
scene[51] = onRoof({ from = V(1198.4, 5.2, 4), to = V(1200, 5.6, 15), look = V(1195.6, 4.6, -3), lookTo = V(1198.2, 6.2, -9), fov = 46 }, { her(CHAIR, { y = 0.5, pose = "sit" }) })

---------------------------------------------------------------- 52-64 the man who climbed
scene[52] = onRoof({ from = V(1199.6, 4.8, -0.6), to = V(1199, 4.8, -1.4), look = V(1194.4, 4.4, -8.4), fov = 42 }, { { who = "Dad", at = { 1194, -10.6, 34 }, pose = "present", face = "neutral" } }, { lamp = 0.2 })
scene[52].fx = function(f, m)
	local lamp, frame = block(f, V(0.5, 0.6, 0.5), rgb(255, 196, 96), Enum.Material.Neon), block(f, V(0.7, 0.12, 0.7), rgb(50, 36, 28))
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Parent = rgb(255, 180, 90), 12, 0.2, lamp
	return function()
		local h = hand(m[1], "Right", 1.1).Position
		lamp.Position, frame.Position = h - V(0.6, 1.15, 0), h - V(0.6, 0.8, 0)
	end
end
scene[53] = onRoof({ from = V(1199.9, 5.2, 0.4), to = V(1199.5, 5.2, -0.3), look = V(1197.5, 5, -5), fov = 38 }, { { who = "Dad", at = { 1197.5, -5, 24 }, face = "neutral", pose = "idle", pose2 = "lean", when = 0.5, talk = true } })
scene[54] = onRoof({ from = V(1198.6, 5.4, 3), to = V(1198.2, 5.4, 2), look = V(1195.4, 5.2, -3), fov = 40 }, { her(CHAIR, { y = 0.5, pose = "sit", face = "cold", face2 = "wide-eyed", faceAt = 0.9 }) })
scene[55] = onRoof({ from = V(1200.6, 5.6, 11.6), to = V(1200.5, 5.4, 10), look = V(1200.3, 4.9, -2), fov = 46 }, { her({ 1198.2, -2, 56 }, { pose = "idle", pose2 = "present", when = 1.8, prop = "Scarf", face = "smile" }), { who = "Dad", at = { 1202.5, -2, -56 }, face = "neutral", face2 = "happy", faceAt = 2.6, pose = "idle", pose2 = "hold", when = 2.6 } })
local function atBridge(cam, actors, more)
	local s = { set = "bridge", look = "starry", cam = cam, actors = actors }
	for k, v in more or {} do s[k] = v end
	return s
end
local BANK = { 1393.7, 6.5, 62 }
scene[56] = atBridge({ from = V(1400, 0.2, 14.6), to = V(1399.2, 0.2, 13.6), look = V(1394.2, 0.2, 6), fov = 42 }, { { who = "Dad", at = BANK, y = -3.5, pose = "kneel", face = "neutral", prop = "Glass" } })
scene[57] = atBridge({ from = V(1400.4, 0.4, 11), to = V(1400.7, 1.6, 6.5), look = V(1401, 4.4, -4), lookTo = V(1401, 4.9, -4), fov = 42 }, { { who = "Mayor", at = { 1401, -4, -4 }, pose = "behind", pose2 = "present", when = 1, prop = "Glass", face = "sly" } })
local function gone(t) return 1 end
scene[58] = atBridge({ from = V(1404.6, 3, 8), to = V(1404.9, 2.4, 9), look = V(1400.2, 0, -2.8), lookTo = V(1401, -1.2, -2.2), fov = 44 }, {}, { blood = function(t) return ease(t, 0.3, 1.8) end, dark = function(t) return ease(t, 0.8, 2) end })
scene[58].fx = function(f)
	local g = (RS:FindFirstChild("Props") or game:GetService("ServerStorage").Props).Glass:Clone()
	g.PrimaryPart.Anchored, g.Parent = true, f
	return function(t)
		local u = 1 - (1 - clamp(t / 1.7, 0, 1)) ^ 2
		g:PivotTo(C(1397 + 5 * u, 0.44, -2.7 + 0.2 * u) * CFrame.Angles(rad(90), 0, 0) * CFrame.Angles(0, -u * 11.6, 0))
	end
end
local function lying(m, at, yaw) -- Dad across her lap
	m:PivotTo(C(at) * CFrame.Angles(0, rad(yaw), 0) * CFrame.Angles(rad(78), 0, 0))
end
local function bloody(f, model)
	local cuffs = {}
	for _, side in { "Right", "Left" } do cuffs[side] = block(f, V(1.07, 0.75, 1.07), rgb(122, 6, 16)) end
	return function() for side, p in cuffs do p.CFrame = hand(model, side, 0.68) end end
end
scene[59] = atBridge({ from = V(1400.6, 5.6, 15.6), to = V(1400, 4.6, 14), look = V(1395, -1.6, 6), fov = 42 }, { her({ 1394, 5.4, 52 }, { y = -3.5, pose = "cradle" }), { who = "Dad", at = { 1396, 8 }, y = -3.5, face = "shocked" } }, { blood = gone, dark = gone })
scene[59].fx = function(f, m)
	return all(bloody(f, m[1]), function() lying(m[2], V(1395.4, -2.5, 7.2), -52) require(RS.Face)(m[2], "neutral_blink") end) -- eyes shut
end
scene[60] = atBridge({ from = V(1398.6, 2.6, 11), to = V(1398.2, 2.3, 10.5), look = V(1394.7, -0.3, 6.1), fov = 50 }, { her({ 1394, 5.4, 46 }, { y = -3.5, pose = "cradle", pose2 = "palms", when = 0.2, face = "wide-eyed" }) }, { blood = gone, dark = gone })
scene[60].fx = function(f, m) return bloody(f, m[1]) end
scene[61] = atBridge({ from = V(1398.4, 2, 10.9), to = V(1397.9, 1.8, 10.2), look = V(1394.7, 0, 6.1), fov = 46 }, { her({ 1394, 5.4, 46 }, { y = -3.5, pose = "sew", face = "wide-eyed", face2 = "cold", faceAt = 1.4 }) }, { blood = gone, dark = gone })
scene[61].fx = function(f, m)
	local needle = block(f, V(0.05, 0.8, 0.05), rgb(232, 236, 244), Enum.Material.Metal)
	local red = bloody(f, m[1])
	local thread = FX.thread(f, { points = { V(1396.6, 2.6, 4.6), V(1396.4, 0.9, 5.6), V(1395.9, 0.2, 6.6), V(1395.5, 0.3, 7.1) }, length = 1.6 })
	return function(t)
		red(t)
		thread(t - 0.3)
		needle.CFrame = C(1395.5, 0, 7.1) * CFrame.Angles(0.3, 0, -0.35)
	end
end
-- nothing but the thread
local VOID = V(1800, 20, 0)
scene[62] = { look = "midnight", cam = { from = VOID + V(0, 0, 12), to = VOID + V(0.4, 0, 9.6), look = VOID, fov = 42 }, lamp = 0 }
local function void(f)
	local b = block(f, V(200, 200, 1), rgb(0, 0, 0), Enum.Material.Neon)
	b.Position = VOID - V(0, 0, 4)
	return function() end
end
scene[62].fx = function(f)
	local pts = {}
	for i = 0, 13 do pts[i + 1] = VOID + V(math.sin(i * 0.5) * 0.5 + (i % 2 == 0 and -1.1 or 1.1), 4.4 - i * 0.62, 0) end
	return all(void(f), FX.thread(f, { points = pts, length = 3.2, width = 0.1 }))
end
scene[63] = onRoof({ from = V(1200.2, 5.4, 4.6), to = V(1200, 5.9, 8.8), look = V(1200, 5, -3), lookTo = V(1200, 6.1, -3), fov = 42 }, { her({ 1200, -3 }, { pose = "palms", pose2 = "sulk", when = 1, face = "cold" }) })
scene[63].fx = function(f, m) return all(bloody(f, m[1]), FX.rise(f, { from = V(1201.4, 4.6, -5), to = V(1201.7, 9, -4.6), hold = V(1200.6, 4.6, -4.2), length = 1.8, scale = 1.2 })) end
scene[64] = onRoof({ from = V(1201.6, 5.3, 2.2), to = V(1201.2, 5.3, 1.4), look = V(1200.2, 5.4, -3), fov = 40 }, { her({ 1200, -3, 12 }, { pose = "idle", pose2 = "lookup", when = 0.3, face = "cold", balloons = 1, height = 1.9, offset = 1.5 }) })

---------------------------------------------------------------- 65-79 the roof, now
local function juno(at, more)
	local a = { who = "JunoNext", at = at, face = "sad", balloons = 1, height = 2.4 }
	for k, v in more or {} do a[k] = v end
	return a
end
local function lie(more) -- the Seamstress with her own balloon
	more.balloons, more.height, more.offset = 1, 2.6, -1.2
	return more
end
scene[65] = onRoof({ from = V(1200.2, 5.2, 7.6), to = V(1200.4, 5, 11), look = V(1195.6, 5, -3), lookTo = V(1204.5, 4.9, 2.2), fov = 44 }, { her(CHAIR, lie({ y = 0.5, pose = "sit", talk = true })), juno({ 1204.6, 2.2, -38 }, { pose = "sit", prop = "Scarf" }) })
scene[66] = onRoof({ from = V(1201.6, 6.1, 6.4), to = V(1201.2, 5.9, 4.6), look = V(1200.6, 4.9, -9.6), fov = 42 }, { juno({ 1202.9, -1.4, 200 }, { pose = "idle", talk = true, height = 3.4 }), { who = "DadStitched", at = { 1200, -10.8 }, face = "sad" } }, { open = { 0.1, 1.5 } })
local DAD, GIRL = { 1198.9, -6, 70 }, { 1202.4, -6, -70 }
scene[67] = onRoof({ from = V(1201.2, 5.3, 4), to = V(1201, 5.2, 2.6), look = V(1200.7, 4.8, -6), fov = 42 }, { { who = "DadStitched", at = DAD, face = "sad", face2 = "tear", faceAt = 1, pose = "idle", pose2 = "reach", when = 0.4 }, juno({ 1202.4, -6, -60 }, { pose = "clutch", prop = "Scarf" }) }, { open = CURTAINS_OPEN })
scene[68] = onRoof({ from = V(1199.6, 5.3, 2.6), to = V(1199.2, 5.3, 1.8), look = V(1197, 5, -2), fov = 38 }, { her({ 1197, -2, 34 }, lie({ pose = "idle", face = "cold", talk = true })) })
scene[69] = onRoof({ from = V(1200.5, 5.6, 11.4), to = V(1200.4, 5.4, 10), look = V(1200.3, 5, -1.5), fov = 46 }, { her({ 1198.3, -1.5, 56 }, lie({ pose = "idle", pose2 = "reach", when = 0.3, face = "smile", talk = true })), juno({ 1202.5, -1.5, -58 }, { face = "worried" }) })
-- the hole in her face, `ago` seconds after the piece came loose
local function broken(ago)
	return function(f, m)
		local face = function() return m[1].Head.CFrame * C(-0.36, -0.1, -0.66) end
		local step = FX.shard(f, { at = face(), floor = 0.05 })
		return function(t) step(t + ago, face()) end
	end
end
local HURT = { 1198.4, -1.5, 20 }
scene[70] = onRoof({ from = V(1200.2, 5, 4.4), to = V(1200, 4.4, 4), look = V(1198.4, 4.8, -1.5), lookTo = V(1198.6, 3.8, -1.3), fov = 40 }, { her(HURT, lie({ pose = "reach", face = "smile", face2 = "wide-eyed", faceAt = 0.3 })) })
scene[70].fx = broken(0)
scene[71] = onRoof({ from = V(1199.9, 5.3, 2.4), to = V(1199.6, 5.3, 1.9), look = V(1198.4, 5.1, -1.5), fov = 36 }, { her(HURT, lie({ pose = "idle", face = "wide-eyed", talk = true })) })
scene[71].fx = broken(3)
scene[72] = onRoof({ from = V(1199, 5.9, 6.4), to = V(1199.6, 5.7, 5), look = V(1198.4, 5, -3), lookTo = V(1200.4, 5, -7), fov = 46 }, { her({ 1197.4, -3, 18 }, lie({ pose = "idle", face = "cold", talk = true })), { who = "DadStitched", at = { 1202, -6, -12 }, face = "tear", pose = "sulk" } }, { open = CURTAINS_OPEN })
scene[72].fx = function(f, m)
	local hole, falls, r = broken(5)(f, m), {}, Random.new(3)
	for i = 1, 12 do falls[i] = { block(f, V(0.06, r:NextNumber(0.4, 1), 0.06), rgb(206, 14, 30), Enum.Material.Neon), V(1202 + r:NextNumber(-1.6, 1.6), r:NextNumber(3, 5), -5.3), r:NextNumber(0.8, 3), r:NextNumber(-1, 1) } end
	return function(t)
		hole(t)
		for _, x in falls do -- his stitches slip out
			local d = math.max(0, t - x[3])
			x[1].CFrame = C(x[2] - V(0, math.min(d * d * 5, x[2].Y - 0.1), 0)) * CFrame.Angles(0, 0, x[4] * d * 2)
		end
	end
end
local function needle(f)
	local n = workspace.Roof.Needle:Clone()
	each(n, function(p) if p:IsA("BasePart") then p.Anchored = true end end)
	n.Parent = f
	return n
end
local function holdNeedle(who)
	return function(f, m)
		local n = needle(f)
		return function(t) n:PivotTo(hand(m[who], "Right", 1.15) * CFrame.Angles(rad(-70), 0, 0) * C(0, 0, -0.3)) end
	end
end
scene[73] = onRoof({ from = V(1204.4, 4.9, 4.4), to = V(1204.9, 4.5, 3.6), look = V(1207.4, 3.4, 0.9), fov = 40 }, { juno({ 1209.3, -0.4, -52 }, { pose = "idle", pose2 = "reach", when = 0.3, balloons = 0 }) })
scene[74] = onRoof({ from = V(1199.9, 5.3, 2.8), to = V(1199.6, 5.3, 2.1), look = V(1198, 5, -2), fov = 38 }, { her({ 1198, -2, 26 }, lie({ pose = "idle", pose2 = "plead", when = 0.1, face = "wide-eyed", talk = true })) })
scene[74].fx = broken(6)
scene[75] = onRoof({ from = V(1200.8, 5.5, 2.4), to = V(1200.7, 5.4, 1.4), look = V(1200.7, 4.9, -6), fov = 44 }, { { who = "DadStitched", at = DAD, face = "tear", pose = "sulk" }, juno({ 1202.4, -6, -56 }, { pose = "reach", talk = true }) }, { open = CURTAINS_OPEN })
scene[75].fx = holdNeedle(2)
scene[76] = onRoof({ from = V(1201.4, 5.3, -1.6), to = V(1201.6, 5.3, -2), look = V(1202.4, 5, -6), fov = 36 }, { juno({ 1202.4, -6, -16 }, { pose = "reach", talk = true }) }, { open = CURTAINS_OPEN })
scene[76].fx = holdNeedle(1)
scene[77] = onRoof({ from = V(1201.8, 5.4, 1.6), to = V(1201.6, 5.3, -0.9), look = V(1202.1, 5.5, -6), lookTo = V(1202.2, 5.2, -6), fov = 42 }, { juno({ 1202.4, -6, -6 }, { pose = "idle", face = "sad", face2 = "flat_red", faceAt = 2, offset = -1 }) }, { open = CURTAINS_OPEN })
scene[77].fx = function(f, m)
	local rise = FX.rise(f, { from = V(1203.6, 4.6, -7.6), to = V(1203.7, 8.4, -7.2), hold = V(1202.9, 4.7, -7), length = 1.7, scale = 1.05 })
	return function(t)
		rise(t)
		crack(m[1], t > 1.3 and 1 or 0)
	end
end
scene[78] = onRoof({ from = V(1199, 8, 34), to = V(1198, 7, 58), look = V(1200, 7.5, 0), lookTo = V(1200, 10, 0), fov = 46 }, { her({ 1198, -2, 30 }), juno({ 1202.4, -6 }, { balloons = 0 }), { who = "DadStitched", at = DAD, face = "sad" } }, { open = CURTAINS_OPEN })
scene[78].fx = function(f)
	local a = FX.rise(f, { from = V(1197, 16, 2), to = V(1198.2, 25, 2), hold = V(1198.6, 19, 1), length = 3, scale = 1.5 })
	local b = FX.rise(f, { from = V(1203, 16, 2), to = V(1201.8, 27, 2), hold = V(1201.2, 18.6, 1), length = 3, scale = 1.5, seed = 4 })
	return function(t) a(t + 2.2) b(t + 1.6) end
end
scene[80] = wed({ from = V(0.9, 5.3, -8.5), to = V(0.35, 5.22, -9.5), look = V(0, 5.1, -13.6), fov = 34 }, { bride({ face = "shocked", face2 = "numb", faceAt = 1.3 }, { 0, -13.6, 0 }) }, { look = "storm", lamp = 0.8 })
---------------------------------------------------------------- 80-88 are shown elsewhere: src/audio/parts.py has the order
local function noGarlands()
	if workspace.Sets.Wedding:FindFirstChild("Garlands") then workspace.Sets.Wedding.Garlands.Parent = nil end
end
scene[80].fx = function(f, m) -- in the silence the cracks race over her face, and she cries red
	unveil(m[1])
	local tears = {}
	for _, x in { -0.2, 0.13 } do
		for k = 0, 1 do table.insert(tears, { block(f, V(0.035, 0.01, 0.02), rgb(168, 0, 16)), x + k * 0.07, 0.7 + k * 0.35 + (x > 0 and 0.2 or 0), 0.42 - k * 0.16 }) end
	end
	return function(t)
		noGarlands()
		crack(m[1], t < 0.55 and 2 or 3)
		for _, d in tears do
			local long = math.max(0.01, d[4] * ease(t, d[3], d[3] + 1.1))
			d[1].Size = V(0.035, long, 0.02)
			d[1].CFrame = m[1].Head.CFrame * C(d[2], -0.05 - long / 2, -0.63)
			d[1].Transparency = t > d[3] and 0 or 1
		end
	end
end
scene[81] = wed({ from = V(0.3, 5.06, -10.2), to = V(0.1, 5.02, -10.6), look = V(0, 5, -13.6), fov = 32 }, { bride({ face = "numb" }, { 0, -13.6, 0 }) }, { look = "storm", lamp = 0.8 })
scene[81].fx = function(f, m) -- a needle on glowing thread sews her mouth shut
	unveil(m[1])
	crack(m[1], 3)
	local RED, N = rgb(226, 10, 30), 7
	local needle, tail = block(f, V(0.018, 0.018, 0.34), rgb(226, 226, 232), Enum.Material.Metal), block(f, V(0.02, 0.02, 1), RED, Enum.Material.Neon)
	local sewn, drops = {}, {}
	for i = 1, N do
		sewn[i] = block(f, V(0.022, 0.15, 0.025), RED, Enum.Material.Neon)
		drops[i] = block(f, V(0.03, 0.01, 0.02), rgb(150, 0, 14))
	end
	local seam = block(f, V(0.01, 0.03, 0.022), RED, Enum.Material.Neon)
	local function x(i) return 0.195 - (i - 1) * 0.065 end
	return function(t)
		noGarlands()
		local face = m[1].Head.CFrame * C(0, -0.244, -0.63)
		local u = clamp((t - 0.35) / 2.1, 0, 1) * N
		for i = 1, N do
			local k = ease(u, i - 1, i - 0.4)
			sewn[i].Transparency = k > 0 and 0 or 1
			sewn[i].CFrame = face * C(x(i), 0, 0) * CFrame.Angles(0, 0, rad(i % 2 == 0 and 16 or -16))
			sewn[i].Size = V(0.022, math.max(0.01, 0.15 * k), 0.025)
			local run = i % 2 == 1 and ease(u, i, i + 3) * 0.22 or 0
			drops[i].Transparency = run > 0.01 and 0 or 1
			drops[i].Size = V(0.022, math.max(0.01, run), 0.02)
			drops[i].CFrame = face * C(x(i), -0.07 - run / 2, 0)
		end
		local w = math.max(0.01, 0.39 * u / N)
		seam.Size, seam.CFrame = V(w, 0.022, 0.022), face * C(0.195 - w / 2, 0, 0)
		local swing = math.sin(u * math.pi)
		local hole = face * V(x(math.min(u, N - 1) + 1), swing * 0.06, -0.02 - math.abs(math.cos(u * math.pi)) * 0.12)
		local tip = hole + face:VectorToWorldSpace(V(-0.2, 0.18, -0.2)) -- the needle's eye, where the thread hangs on
		needle.CFrame = CFrame.lookAt((hole + tip) / 2, hole)
		local off = tip + face:VectorToWorldSpace(V(-0.9, 0.9, -0.5))
		tail.Size, tail.CFrame = V(0.02, 0.02, (off - tip).Magnitude), CFrame.lookAt((off + tip) / 2, off)
	end
end
scene[82] = wed({ from = V(0.3, 5.24, -10.5), to = V(0.26, 5.22, -10.9), look = V(0.23, 5.18, -13), fov = 22 }, { { who = "Seamstress", at = { 0, -13.6 }, y = 0.66, face = "wide-eyed" } }, { look = "storm", lamp = 1.1 })
scene[82].fx = function(f) -- two dark lids part over one red eye
	local up, down = block(f, V(4, 2, 0.02), rgb(6, 0, 2), Enum.Material.Neon), block(f, V(4, 2, 0.02), rgb(6, 0, 2), Enum.Material.Neon)
	return function(t)
		noGarlands()
		local open = ease(t, 0.45, 0.62) * 0.12 - ease(t, 0.72, 0.8) * 0.12 + ease(t, 0.9, 1.05) * 0.8
		up.Position, down.Position = V(0.2, 6.2 + open, -12.5), V(0.2, 4.2 - open, -12.5)
	end
end
scene[83] = wed({ from = V(0.6, 2.7, -0.6), to = V(0.4, 2.4, -2.4), look = V(0, 5.9, -13.6), fov = 54, shake = 2 }, {
	{ who = "Seamstress", at = { 0, -13.6 }, y = 2.6, pose = "sulk", pose2 = "open", when = 0.1, face = "cold" },
	{ who = "TownC", at = { -2.7, -9.6, 176 }, pose = "kneel", face = "shocked" }, { who = "Baker", at = { 2.7, -9.2, 184 }, pose = "kneel", face = "shocked" },
}, { look = "storm", lamp = 0.9 })
scene[83].fx = function(f, m) -- the reveal: a red flash, then she hangs over them in the storm
	local flash = block(f, V(12, 12, 0.02), rgb(255, 30, 40), Enum.Material.Neon)
	flash.CFrame = CFrame.lookAt(V(0.6, 2.9, -2.2), V(0.6, 2.7, -0.6))
	local heart = block(f, V(0.2, 0.2, 0.2), rgb(255, 0, 0))
	heart.Transparency, heart.Position = 1, V(0, 5, -10.5)
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Parent = rgb(255, 40, 60), 26, 0.9, heart
	local storm = FX.storm(f, { center = V(0, 1.6, -13.6), build = 0.5, height = 15, radius = 6 })
	return function(t)
		noGarlands()
		flash.Transparency = clamp(0.1 + t / 0.3, 0, 1)
		storm(t + 1.2)
		local neck = m[1].Torso.Neck
		neck.C0 *= CFrame.Angles(rad(28), 0, 0) -- she looks down at us
	end
end
scene[84] = wed({ from = V(1.5, 7.2, -10.6), to = V(1.3, 7.6, -11.2), look = V(0.1, 3.7, -6), fov = 40 }, { edmund({ 0.2, -6.8, 180 }, { pose = "step_back", pose2 = "plead", when = 0.5, y = -0.9, face = "shocked", talk = true, to = { 0.1, -5.8 }, walk = 1.4, pace = 5 }) }, { look = "storm", lamp = 0.2 })
scene[84].fx = function(f) -- seen through a dark red haze: the storm's own light is warm here
	local haze = block(f, V(8, 8, 0.02), rgb(70, 0, 10), Enum.Material.Neon)
	haze.Transparency, haze.CFrame = 0.45, CFrame.lookAt(V(1.1, 6.6, -10), V(1.4, 7.4, -10.9))
	return noGarlands
end
scene[85] = wed({ from = V(0.9, 4.5, -8.3), to = V(0.6, 4.5, -9), look = V(0, 5.15, -13.6), fov = 38 }, { { who = "Seamstress", at = { 0, -13.6 }, y = 0.66, pose = "sulk", pose2 = "idle", when = 0.2, face = "cold", talk = true } }, { look = "storm", lamp = 1.1 })
scene[85].fx = function() return noGarlands end
scene[86] = wed({ from = V(0, 5.2, -8.4), to = V(0, 5.2, -9.3), look = V(0, 5.12, -13.6), fov = 40 }, { { who = "Seamstress", at = { 0, -13.6 }, y = 0.66, pose = "snip", face = "smile" } }, { look = "storm", lamp = 1.1 })
scene[86].fx = function(f) -- two blades slide in from the sides and close on us, at 1.75 s
	local night = block(f, V(40, 40, 0.1), rgb(0, 0, 0), Enum.Material.Neon)
	local blades = {}
	for side = -1, 1, 2 do
		blades[side] = { block(f, V(0.34, 3.4, 0.04), rgb(206, 208, 218), Enum.Material.Metal), block(f, V(0.03, 3.4, 0.05), rgb(190, 192, 204), Enum.Material.SmoothPlastic) }
	end
	return function(t)
		noGarlands()
		local eye = C(0, 5.2, -8.4 - 0.9 * clamp(t / 3, 0, 1))
		local open = 0.95 - 0.25 * ease(t, 0.2, 1.5) - 0.7 * ease(t, 1.62, 1.75)
		for side, b in blades do
			local at = eye * C(side * (0.17 + open * 0.3), -0.35, -1.5) * CFrame.Angles(0, 0, -side * open * 0.5)
			b[1].CFrame, b[2].CFrame = at, at * C(-side * 0.17, 0, 0.01)
		end
		night.Position = t >= 1.78 and eye.Position - V(0, 0, 0.6) or V(0, -90, 0)
	end
end
scene[87] = { look = "midnight", lamp = 0, cam = { from = VOID + V(0, 0, 9), look = VOID, fov = 42 }, fx = void }
scene[88] = onRoof({ from = V(1199.2, 5.9, 4.2), to = V(1198.3, 5.6, 2.2), look = V(1195.5, 5.3, -3), fov = 40 }, { her(CHAIR, lie({ y = 0.5, pose = "sit", face = "cold", talk = true })) })
scene[79] = { look = "midnight", lamp = 0, cam = { from = VOID + V(0, 0, 9), to = VOID + V(0, 0, 8.3), look = VOID, fov = 42 } }
scene[79].fx = function(f) -- her eyes open in the dark, then Juno's; both pairs go out with the snip, at 2.9 s
	void(f)
	local eyes, black = {}, rgb(0, 0, 0)
	for _, pair in { { V(-0.12, 1.15, 0), 0.74, 1.12, 0.75 }, { V(0.3, -0.35, 0), 0.5, 0.76, 1.15 } } do
		for side = -1, 1, 2 do
			local eye, slit, lid = block(f, V(1, 1, 1), rgb(255, 16, 30), Enum.Material.Neon), block(f, V(1, 1, 0.1), black, Enum.Material.Neon), block(f, V(pair[3] * 1.5, pair[3], 0.1), black, Enum.Material.Neon)
			local round = Instance.new("SpecialMesh")
			round.MeshType, round.Parent = Enum.MeshType.Sphere, eye
			lid.CFrame = C(pair[1] + VOID + V(side * pair[2], pair[3] * 0.66, 0.4)) * CFrame.Angles(0, 0, side * 0.3)
			table.insert(eyes, { eye, slit, pair[1] + VOID + V(side * pair[2], 0, 0), pair[3], pair[4] })
		end
	end
	return function(t)
		for _, e in eyes do
			local open = t < 2.9 and ease(t, e[5], e[5] + 0.16) or 0
			e[1].Size, e[1].Position = V(e[4], math.max(0.001, e[4] * 0.8 * open), 0.1), open > 0 and e[3] or VOID - V(0, 90, 0)
			e[2].Size, e[2].Position = V(e[4] * 0.26, math.max(0.001, e[4] * 0.86 * open), 0.1), open > 0 and e[3] + V(0, 0, 0.2) or VOID - V(0, 90, 0)
		end
	end
end

for n, s in scene do -- sets first, then the shot's own effects
	local own, prepare = s.fx, SETUP[s.set]
	s.actors = s.actors or {}
	if prepare then
		s.fx = function(f, m)
			local step = own and own(f, m)
			return function(t)
				prepare(s, t)
				if step then step(t) end
			end
		end
	end
end
return scene
