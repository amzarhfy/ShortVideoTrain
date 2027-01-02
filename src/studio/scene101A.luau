-- Part A of episode 101, shots 1 to 18. How to write it: docs/101-staging.md. Looked at with PART=A, see there.
local VA, CFA, ANGA, rgbA, radA, sinA, clampA = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, math.rad, math.sin, math.clamp
local WARMA = rgbA(255, 186, 104) -- her messages light his grey world in this colour

-- Greywick's pieces wait 200 studs under the set; `Here` is where they belong
local function hereA(api, piece, offset) api.move(piece, piece:GetAttribute("Here") * (offset or CFA())) end
local function awayA(api, piece) api.move(piece, piece:GetAttribute("Here") - VA(0, 200, 0)) end
local function boxA(folder, size, cf, color, shape)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow, p.Material = true, false, false, false, Enum.Material.SmoothPlastic
	p.Size, p.Color, p.CFrame = size, color, cf
	if shape then p.Shape = shape end
	p.Parent = folder
	return p
end
local function paperA(folder, x, z, turn) -- a written exam sheet on a desk
	local cf = CFA(x, 2.725, z) * ANGA(0, turn or 0.06, 0)
	boxA(folder, VA(1.15, 0.02, 1.5), cf, rgbA(252, 250, 244))
	for i = 0, 6 do boxA(folder, VA(0.9 - (i % 3) * 0.16, 0.01, 0.04), cf * CFA(-(i % 3) * 0.08, 0.014, -0.55 + i * 0.17), rgbA(120, 130, 156)) end
end
-- the window in her room: rain runs down the glass
local function paneA(api)
	local drops = {}
	for _, d in api.set("101_NellRoom").Rain.Glass.Gui:GetDescendants() do
		if d.Name == "Drop" then table.insert(drops, { d, d:GetAttribute("X"), d:GetAttribute("Y"), d:GetAttribute("Speed") }) end
	end
	return function(t) for _, d in drops do d[1].Position = UDim2.fromScale(d[2], (d[3] + t * d[4]) % 1.3 - 0.15) end end
end
local function porchA(api, shown, night) -- shown = { Name = true or false }
	local m = require(api.set("101_Porch").Moves)
	return function(t)
		m.waves(t)
		if night then m.show("Night", true) m.show("Gulls", false) end
		for n, on in shown do m.show(n, on) end
	end, m
end
local function greyA(look, bright) -- his world without any colour; the look's own colour and tint are taken out as well
	return { sat = if look == "day" then -1.16 else -1.1, contrast = 0.05, bright = bright, tint = if look == "day" then rgbA(238, 244, 255) else rgbA(224, 236, 255) }
end
local READA = { RS = { 14, -10 }, RE = 86, RW = -36, LS = { 8, 4 }, LE = 20, N = { 8 } }
local TYPEA = { RS = { 14, -10 }, RE = 86, RW = -36, LS = { 12, -22 }, LE = 84, N = { 8 } } -- the other hand taps on it -- the phone held so that its screen really faces the eyes
local function screenA(api, i) return function() return api.held(i, "R").Screen.Position end end
-- water running off a soaked person: n drops, each falling again and again from its own place
local function dripsA(folder, api, i, when, n)
	local r, list = Random.new(7), {}
	for k = 1, n do
		local low = k % 3 == 0
		local p = boxA(folder, VA(0.05, 0.2, 0.05), CFA(0, -50, 0), rgbA(176, 218, 250))
		p.Transparency = 0.25
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		list[k] = { p = p, at = if low then VA((r:NextNumber() - 0.5) * 3.6, -1.9, -0.5 - r:NextNumber() * 0.2) else VA((r:NextNumber() - 0.5) * 1.7, -0.5 - r:NextNumber() * 0.3, -0.7 - r:NextNumber() * 0.15),
			life = r:NextNumber(0.5, 0.95), k = r:NextNumber() }
	end
	return function(t)
		local head = api.head(i)
		for _, d in list do
			local a = ((t - when) / d.life + d.k) % 1 * d.life
			local hang = math.max(0, a - 0.12)
			d.p.CFrame = if t > when then CFA((CFA(head.Position) * ANGA(0, radA(170), 0) * CFA(d.at)).Position - VA(0, 15 * hang * hang, 0)) else CFA(0, -50, 0)
		end
	end
end
local function wetA(model) -- soaked: hair and wool get darker
	local list = {}
	for _, s in model:GetDescendants() do if s:IsA("SurfaceAppearance") then table.insert(list, { s, s.Color }) end end
	return function(u) for _, s in list do s[1].Color = s[2]:Lerp(rgbA(74, 78, 118), 0.55 * u) end end
end
local function studentA(who, row, col, o)
	local a = { who = who, at = { 2437.5 + col * 5, 0, 4.7 - row * 4.6, 0 }, pose = "sit_desk", face = "sweating", hold = { R = "Pen101" }, act = { { "write", 0, 99, 1.6, 1.3 } } }
	for k, v in o or {} do a[k] = v end
	return a
end

local scene = {}
scene[1] = { look = "rain", len = 3.1, sets = { "101_Street" },
	cam = { { 0, VA(2100.6, 21, 4), VA(2100.4, 5, -1.4), 50, -6 }, { 1, VA(2096.7, 19.1, 0.3), VA(2094, 12.6, -9), 46, -3, ease = "in" },
		{ 1.8, VA(2093.6, 17.5, -2.3), VA(2090.5, 16.6, -13), 40, 0, ease = "out" }, { 3.1, VA(2093, 17.3, -3.8), VA(2090.5, 16.7, -13), 38, 0, ease = "linear" } },
	actors = { { who = "Nell", at = { 2089.35, 12.6, -13.9, 15 }, pose = "phone", face = "smile", hold = { R = "PhoneN101" },
		keys = { { 0, part = { RS = { 38, -6 }, RE = 86, RW = -36, N = { 8 } } }, { 2.0, part = { N = { 4, 0, 10 }, W = { -3, 6 } }, look = { 16, 0 }, dur = 0.5 }, { 2.5, part = { LS = { 40, -24 }, LE = 128 }, face = "happy", dur = 0.45 } } } },
	fx = function(f, m, api)
		local set = api.set("101_Street")
		local rain = api.fx("rain", { at = VA(2100, 8, -6), size = VA(26, 20, 26), count = 300 })
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.6 })
		local hearts = api.fx("hearts", { at = function() return VA(2091.5, 17.4, -11.7) end, when = 2.5, every = 0.22, total = 3, size = 0.34, height = 1.2, width = 0.9 })
		local glass = boxA(f, VA(1.9, 2.5, 0.02), CFA(0, -50, 0), rgbA(255, 255, 255)) -- the very potato of shot 5, mirrored in the glass
		glass.Transparency = 1
		local gui, group = Instance.new("SurfaceGui"), Instance.new("CanvasGroup")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.Parent = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 100, 0, glass
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- without it the group is not see-through
		group.Size, group.BackgroundTransparency, group.GroupTransparency, group.Parent = UDim2.fromScale(1, 1), 1, 0.2, gui -- looks like a third in the picture
		require(game.ReplicatedStorage.Screen101).potato(group, 95, 140, 95)
		local people = {}
		for i = 1, 24 do people[i] = set.Umbrellas["U" .. i] end
		return function(t)
			for i, p in people do
				local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
				local way = if col % 2 == 0 then 1 else -1
				local walk = t * 1.7 + i * 0.7
				hereA(api, p)
				api.move(p, CFA(2094.3 + col * 4.1 + (row % 2) * 1.2, 0.1 * math.abs(sinA(walk * 3)), -9.6 + row * 3.9 + way * (1.6 * t - 1)) * p:GetAttribute("Here").Rotation * ANGA(0, 0.1 * sinA(walk), 0.05 * sinA(walk * 3)))
			end
			local up = api.spring(t, 2.25, 0.5)
			api.move(glass, CFA(2091.6, if t > 2.22 then 16.4 - 1.6 * (1 - up) else -50, -11.98) * ANGA(0, math.pi, 0))
			rain(t) glow(t) hearts(t)
		end
	end }
scene[2] = { look = "rain", len = 2.8, sets = { "101_Street" }, shake = 1.4,
	cam = { { 0, VA(2105.2, 4.6, 11.5), VA(2105.4, 5.4, -3), 46 }, { 1.38, VA(2105.3, 4.6, 10.8), VA(2105.6, 5.3, -3), 45, 0, ease = "linear" }, { 1.5, VA(2105.5, 4.9, 10), VA(2105.9, 5.1, -3), 45, 3, ease = "out" },
		{ 1.95, VA(2106.1, 4.7, 4.6), VA(2106.9, 4.6, -3.4), 40, 0 }, { 2.8, VA(2106.3, 4.7, 3.7), VA(2106.95, 4.6, -3.4), 38, 0, ease = "linear" } },
	actors = { { who = "Extra2", at = { 2108.9, 0, -5.5, -12 }, pose = "sit", look = VA(2101, 4.6, 2), keys = { { 1.5, part = { RS = { 60, -14 }, RE = 130, LS = { 60, -14 }, LE = 130, W = { -8 } }, face = "shocked", look = VA(2107, 4, -3.4) } } },
		{ who = "Extra7", at = { 2109.9, 0, -7.6, -12 } },
		{ who = "Nell", at = { 2106.9, 0, -3.4, -10 }, pose = "idle", face = "neutral", look = VA(2106, 4.4, 20), -- third, so that she really does not blink in this shot
			keys = { { 0.35, look = VA(2101, 4.6, 2) }, { 0.9, look = VA(2106, 4.5, 20) }, { 1.66, part = { W = { -5, 0, -4 }, N = { -6, 0, 0 }, RS = { -4, 12 }, LS = { -4, 12 } }, dur = 0.3 }, { 1.95, part = { W = { 3 }, N = { 4 }, RS = { 4, 14 }, LS = { 4, 14 } }, dur = 0.5 }, { 2.25, look = "cam" } } } },
	fx = function(f, m, api)
		local set = api.set("101_Street")
		local splash = api.fx("splash", { at = VA(2103.2, 0.1, -3.2), to = VA(2106.9, 0.3, -3.4), when = 1.42, reach = 0.24, width = 7, high = 6.4, count = 220 })
		local second = api.fx("splash", { at = VA(2103.6, 0.1, -1.6), to = VA(2106.9, 0.3, -2.6), when = 1.5, reach = 0.24, width = 6, high = 7.4, count = 160, seed = 5 })
		local rain = api.fx("rain", { at = VA(2100, 11, -14), size = VA(34, 22, 40), count = 420 })
		local drips, wet = dripsA(f, api, 3, 1.8, 30), wetA(m[3])
		return function(t)
			awayA(api, set.Umbrellas)
			api.move(set.Bus, CFA(2100.4, 0.06 * sinA(t * 31), -3 + (t - 1.42) * 31))
			splash(t) second(t) rain(t) drips(t) wet(api.ease(t, 1.6, 1.75))
		end
	end }
scene[3] = { look = "cosy", len = 2.2, sets = { "101_NellRoom", "101_Wall" },
	cam = { { 0, VA(2895.6, 4.4, 11.5), VA(2896.8, 3.6, 0.5), 46 }, { 0.55, VA(2894.4, 4.6, 10.4), VA(2893.8, 5.4, -2), 50, 0, ease = "linear" }, { 0.8, VA(2893.8, 4.8, 10), VA(2892.8, 5.8, -3.4), 50, 0, ease = "linear" }, { 1.05, VA(2893.6, 4.6, 8), VA(2892.6, 4, -4.4), 46, 0, ease = "out" }, { 1.42, VA(2893.6, 4.5, 7), VA(2892.6, 4.2, -4.4), 42, 0 },
		{ 1.44, VA(2892.35, 5.85, -3.5), VA(2892.95, 4.25, -2.45), 49, -4, cut = true }, { 2.2, VA(2892.42, 5.75, -3.42), VA(2892.95, 4.25, -2.45), 46, -2, ease = "out" } },
	actors = { { who = "NellTowel", at = { 2898.6, 0, 2.4, -120 }, pose = "idle", face = "happy", hold = { R = "PhoneN101" },
		moves = { { 0, 0.58, { 2893.8, 0, -0.6 }, gait = "run" }, { 0.58, 0.8, { 2892.9, 3.1, -2.6, 24 }, ease = "out" }, { 0.8, 1.0, { 2892.2, 1.73, -4.4, 52 }, ease = "in" }, { 1.02, 1.3, { 2892.3, 1.73, -4.4, 60 }, hop = 0.8, ease = "linear" }, { 1.3, 1.44, { 2892.4, 1.73, -4.4, 60 }, hop = 0.2, ease = "linear" } },
		keys = { { 0.56, pose = { RS = { 158, 16 }, LS = { 158, 16 }, RE = 14, LE = 14, N = { -8 }, RH = { 56, 10 }, LH = { 30, 8 }, RK = 96, LK = 76 }, dur = 0.22 }, { 0.9, pose = "sit_floor", seat = 0, dur = 0.3 }, { 1.2, part = READA, face = "smile", dur = 0.22 } } } },
	fx = function(f, m, api)
		local set, pane = api.set("101_NellRoom"), paneA(api)
		local screen = api.screen(api.held(1, "R").Screen, "home")
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.6 })
		return function(t)
			local b = clampA((t - 1) / 0.45, 0, 1)
			hereA(api, set.Pillow, CFA(0.1 * b, 1.1 * sinA(b * math.pi), 0) * ANGA(0.25 * sinA(b * math.pi), 0, -0.5 * sinA(b * math.pi)))
			pane(t) screen(t - 0.98) glow(t)
		end
	end }
scene[4] = { look = "cosy", len = 1.4, sets = { "101_Phone" }, shake = 2,
	cam = { { 0, VA(2653.4, 7.4, 23), VA(2650.1, 9, 0), 41, 5 }, { 0.4, VA(2652.6, 8, 22.6), VA(2650, 9.1, 0), 41, -2 }, { 0.78, VA(2648, 8.4, 22.4), VA(2650, 9.1, 0), 41, 3 }, { 1.16, VA(2647, 9, 22), VA(2650, 9.2, 0), 41, -3 }, { 1.4, VA(2648.5, 9, 21.6), VA(2650, 9.2, 0), 40, 0 } },
	fx = function(f, m, api)
		local screen = api.screen(api.set("101_Phone").Screen, "swipe", { stop = 1.56 })
		return function(t) screen(t) end
	end }
scene[5] = { look = "cosy", len = 3.1, sets = { "101_Phone", "101_NellRoom", "101_Wall" },
	cam = { { 0, VA(2650, 9, 21.6), VA(2650, 9.2, 0), 40 }, { 0.74, VA(2650, 9, 21.6), VA(2650, 9.2, 0), 40 }, { 0.9, VA(2650, 10.4, 12.6), VA(2650, 10.5, 0), 40, 0, ease = "out" }, { 1.86, VA(2650, 10.4, 11.6), VA(2650, 10.5, 0), 40, 0, ease = "linear" },
		{ 1.88, VA(2897, 4.6, -1.6), VA(2892.85, 4.95, -4.65), 38, 4, cut = true }, { 3.1, VA(2896.5, 4.65, -1.9), VA(2892.85, 5, -4.65), 36, 0, ease = "linear" } },
	actors = { { who = "NellTowel", at = { 2892.4, 1.73, -4.4, 60 }, seat = 0, pose = "sit_floor", face = "shocked", hold = { R = "PhoneN101" },
		keys = { { 0, part = READA }, { 2.1, part = { N = { 8, 0, 16 }, W = { 6 } }, dur = 0.5 }, { 2.5, face = "smile" } } } },
	fx = function(f, m, api)
		local pane = paneA(api)
		local screen = api.screen(api.set("101_Phone").Screen, "swipe", { stop = 0.2 })
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.35 })
		return function(t) screen(t + 0.13) pane(t) glow(t) end
	end }
scene[6] = { look = "office", len = 3.0, sets = { "101_Exam" }, tone = greyA("office", -0.06), lamp = 2, rim = 1,
	cam = { { 0, VA(2441.4, 4.9, 6.2), VA(2442.3, 4.3, -0.4), 44, 3 }, { 0.45, VA(2442.6, 4.9, 6.2), VA(2442.9, 4.3, -0.4), 44, 2, ease = "in" }, { 1.25, VA(2447.4, 4.8, 7.4), VA(2447.5, 4.3, -0.4), 45, 0, ease = "out" }, { 3.0, VA(2449.2, 4.7, 5.6), VA(2447.4, 4.35, -0.2), 41, 0 } },
	actors = { { who = "Tavi", at = { 2447.5, 0, 0.1, 0 }, pose = "sit_desk", face = "bored_grey", hold = { R = { "Pen101", to = 2.03 } }, act = { { "write", 0, 1.75, 1.2, 1.5 } }, still = true,
			keys = { { 1.78, part = { N = { 6 }, W = { 4 } }, dur = 0.35 }, { 2.08, part = { RS = { 40, 2 }, RE = 58 }, dur = 0.2 }, { 2.3, part = { N = { 2, 0, 3 } }, dur = 0.28 }, { 2.74, part = { N = { -4, 12 } }, dur = 0.4 } },
			reach = { { "R", 2.48, 2.72, function(t, api) return (api.head(1) * CFA(0.84, -0.16 + 0.12 * clampA((t - 2.5) / 0.1, 0, 1), -0.45)).Position end, over = 0.24 } } },
		studentA("Extra1", 1, 1), studentA("Extra8", 1, 3, { keys = { { 2.2, look = VA(2447.5, 4.5, 0), face = "shocked" } } }), studentA("Extra7", 2, 2, { at = { 2446.9, 0, -4.5, 0 } }), studentA("Extra4", 2, 1), studentA("Extra5", 2, 3, { keys = { { 2.15, look = VA(2447.5, 4.5, 0) } } }), studentA("Extra2", 3, 1), studentA("Extra3", 3, 3) },
	fx = function(f, m, api)
		for _, c in { 2442.5, 2447.5, 2452.5 } do paperA(f, c, 1.75) end
		local pen, moves = api.prop("Pen101"), require(api.set("101_Exam").Moves)
		return function(t)
			moves.clock(10.2)
			api.move(pen, CFA(2446.75, 2.8, 1.5) * ANGA(0, 0.5, 0) * ANGA(radA(40), 0, 0))
			api.show(pen, t >= 2.03)
		end
	end }
scene[7] = { look = "office", len = 2.6, sets = { "101_Exam" }, tone = function(t) return greyA("office", -0.05 - 0.1 * clampA((t - 1.5) / 0.6, 0, 1)) end, lamp = 2, rim = 1,
	cam = { { 0, VA(2450, 5.2, 16.4), VA(2450, 4.9, 4.9), 53 }, { 1.4, VA(2450, 5.3, 14), VA(2450, 5.1, 4.9), 45, 0, ease = "linear" }, { 2.6, VA(2450, 5.5, 10.6), VA(2450, 5.3, 4.9), 40 } },
	actors = { { who = "Tavi", at = { 2450, 0.98, 4.9, 0 }, pose = "idle", face = "bored_grey", still = true,
			keys = { { 0.12, part = { N = { 9 }, W = { 3 } }, dur = 0.12 }, { 0.3, part = { N = { 2 } }, dur = 0.25 }, { 0.54, part = { N = { 11 }, W = { 5 }, y = -0.05 }, dur = 0.12 }, { 0.72, part = { N = { 3 } }, dur = 0.25 }, { 0.96, part = { N = { 12 }, W = { 7 }, y = -0.1 }, dur = 0.12 }, { 1.12, part = { N = { 2 } }, dur = 0.25 },
				{ 1.38, part = { N = { 10 }, W = { 8 }, y = -0.16 }, dur = 0.12 }, { 1.56, part = { N = { -4 } }, dur = 0.3 }, { 1.75, look = { -26, 0 } }, { 2.05, look = { 0, 4 }, face = "sad_grey" } } },
		{ who = "Extra2", at = { 2446.5, 0, 6.4, 66 }, pose = "clap", face = "happy", act = { { "clap", 0, 1.35 } }, look = VA(2450, 5.6, 4.9), keys = { { 1.38, pose = "idle", look = false } }, moves = { { 1.42, 2.3, { 2443.6, 0, 7.6 }, gait = "walk" } } },
		{ who = "Extra5", at = { 2453.5, 0, 6.4, -66 }, pose = "clap", face = "happy", act = { { "clap", 0, 1.4, 1, 1.1 } }, look = VA(2450, 5.6, 4.9), keys = { { 1.42, pose = "idle", look = false } }, moves = { { 1.48, 2.35, { 2456.6, 0, 7.4 }, gait = "walk" } } },
		{ who = "Extra1", at = { 2447.3, 0, 1.6, 20 }, pose = "clap", face = "smile", act = { { "clap", 0, 1.45, 1, 0.95 } }, look = VA(2450, 5.6, 4.9), keys = { { 1.5, pose = "idle", look = false } }, moves = { { 1.52, 2.4, { 2443, 0, 2.9 }, gait = "walk" } } },
		{ who = "Extra8", at = { 2452.7, 0, 1.6, -20 }, pose = "clap", face = "smile", act = { { "clap", 0, 1.5, 1, 1.05 } }, look = VA(2450, 5.6, 4.9), keys = { { 1.52, pose = "idle", look = false } }, moves = { { 1.55, 2.4, { 2457, 0, 2.9 }, gait = "walk" } } } },
	fx = function(f, m, api)
		local moves, medals = require(api.set("101_Exam").Moves), {}
		for n, at in { 0.1, 0.48, 0.53, 0.86, 0.94, 1.0, 1.24, 1.3, 1.36, 1.43, 1.5 } do -- the second at which each one hits
			local p, w = api.prop("Medal101"), Instance.new("Weld")
			for _, d in p:GetDescendants() do if d:IsA("BasePart") then d.Anchored = false end end
			w.Part0, w.Part1, w.Parent = m[1].UpperTorso, p.PrimaryPart, p.PrimaryPart
			medals[n] = { w = w, at = at, on = CFA(0, 0.9, 0) * ANGA(radA(6 * (n - 1)), 0, 0) * CFA(0, -0.9, 0) }
		end
		return function(t)
			moves.show("Prize", true)
			for n, d in medals do
				local a = t - d.at
				local high = if a < -0.16 then 60 elseif a < 0 then 200 * a * a else 0 -- fast, so that his eyes are free most of the time
				local swing = if a > 0 then 0.35 * math.exp(-6 * a) * sinA(a * 24) else 0
				d.w.C0 = CFA(0, high, 0) * d.on * CFA(0, 0.9, 0) * ANGA(math.max(0, swing), 0, swing * (n % 2 - 0.5)) * CFA(0, -0.9, 0)
			end
		end
	end }
scene[8] = { look = "day", len = 3.2, sets = { "101_Porch", "101_Wall" },
	tone = function(t) return greyA("day", if t >= 0.56 and t < 1.12 then -0.2 else -0.07) end, lamp = 2, rim = 1,
	cam = { { 0, VA(2908.3, 5.0, 7.6), VA(2908.3, 4.2, -1), 44 }, { 0.54, VA(2908.3, 5.0, 7.4), VA(2908.3, 4.2, -1), 44, 0, ease = "linear" },
		{ 0.56, VA(2901.9, 3.4, 4), VA(2901.9, 1.3, -2.6), 42, 0, cut = true }, { 1.1, VA(2901.9, 3.3, 3.6), VA(2901.9, 1.3, -2.6), 42, 0, ease = "linear" },
		{ 1.12, VA(2908.3, 5.0, 7.6), VA(2908.3, 4.2, -1), 44, 0, cut = true }, { 1.66, VA(2908.3, 5.0, 7.7), VA(2908.3, 4.2, -1), 44, 0, ease = "linear" }, { 3.2, VA(2908.3, 6.6, 15.5), VA(2908.3, 5.2, -1), 47, 0 } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, pose = "sit_desk", face = "bored_grey", still = true, hold = { R = "Pen101" },
			keys = { { 0.03, part = { N = { 20 }, W = { 12 } }, dur = 0.12 }, { 0.2, part = { N = { 15 } } }, { 1.15, part = { N = { 22 }, W = { 14 } }, dur = 0.12 }, { 1.4, part = { N = { 17 } } }, { 2.2, part = { N = { 24 }, W = { 16 } }, dur = 0.9, soft = true } }, act = { { "write", 0.2, 0.56 }, { "write", 1.9, 3.2 } } },
		{ who = "Tavi", at = { 2903.6, 1.1, -2.5, 6 }, seat = 0.55, pose = { base = "lie", B = { 0, 0, -90 }, RS = { 50, -10 }, LS = { 42, -10 }, RE = 90, LE = 70, RH = { 40 }, LH = { 26 }, RK = 60, LK = 50, N = { 10 } }, face = "sleepy", still = true, moves = { { 0.5, 0.62, { 2903.6, 0, -2.5, 6 }, gait = "slide", ease = "in" } }, hide = { 1.11 } } },
	fx = function(f, m, api)
		local step, moves = porchA(api, { Cushion = false })
		local book = api.set("101_Porch").TextbookOpen
		return function(t)
			moves.show("Futon", t > 0.5 and t < 1.11)
			step(t)
			local k = if t < 1 then t else t - 1.12
			api.move(book, CFA(0, 2.2 * math.max(0, 1 - k / 0.06), 0) * api.home(book))
		end
	end }
scene[9] = { look = "cosy", len = 1.6, sets = { "101_NellRoom", "101_Wall" },
	cam = { { 0, VA(2893.4, 4.7, 3), VA(2892.6, 4.5, -3.2), 42, 2 }, { 0.42, VA(2893.3, 4.7, 2.6), VA(2892.6, 4.5, -3.2), 42, 1, ease = "linear" }, { 0.62, VA(2891.6, 4.8, 4), VA(2892.1, 4, -3.1), 43, -2, ease = "out" }, { 1.6, VA(2891.6, 4.8, 3.6), VA(2892.1, 4, -3.1), 42, -1, ease = "linear" } },
	actors = { { who = "Nell", at = { 2892.6, 0, -3.1, 8 }, seat = 1.73, pose = "sit_phone", face = "neutral", hold = { R = { "PhoneN101", from = 0.4 } }, look = { 4, 2 },
		keys = { { 0, part = { RS = { 44, -36 }, RE = 78, LS = { 44, -36 }, LE = 78, W = { -2 } } }, { 0.1, part = { RS = { 56, -40 }, RE = 48, LS = { 56, -40 }, LE = 48, N = { -4, 0, 10 }, W = { -6 } }, face = "smile", dur = 0.22 }, { 0.34, part = { RS = { 18, -20 }, RE = 88, RW = -32, LS = { 26, -42 }, LE = 88 }, look = { -4, 9 }, dur = 0.25 }, { 0.5, part = { W = { 5 }, N = { 8, 0, -6 } }, face = "worried" }, { 1.3, face = "shy" } },
		reach = { { "L", 0.66, 99, function(t, api) return api.held(1, "R").Screen.Position + VA(1.05, -0.85, -0.1 - 0.22 * math.abs(sinA(t * 9))) end, over = 0.2 } } } }, -- she types
	fx = function(f, m, api)
		local pane, screen = paneA(api), api.screen(api.held(1, "R").Screen, "chat", { with = "Tavi", messages = {} })
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.5, on = function(t) return api.ease(t, 0.42, 0.55) end })
		return function(t) pane(t) screen(t) glow(t) end
	end }
scene[10] = { look = "cosy", len = 3.1, sets = { "101_NellRoom", "101_Wall" },
	cam = { { 0, VA(2892.2, 4.6, 4.4), VA(2892.5, 4.1, -3.1), 44, 0 }, { 0.7, VA(2892.2, 4.6, 4.8), VA(2892.4, 4.1, -3.1), 45, 0, ease = "linear" }, { 1.1, VA(2892, 4.8, 6.4), VA(2891.8, 3.6, -3.6), 46, 0 }, { 1.85, VA(2892, 4.7, 6), VA(2891.9, 3.6, -3.8), 46, 0, ease = "linear" }, { 2.25, VA(2891.8, 4.4, 4.9), VA(2892.4, 3, -4.6), 46, 0 }, { 3.1, VA(2892.7, 4.1, 3), VA(2892.7, 2.8, -4.6), 44, 0, ease = "linear" } },
	actors = { { who = "Nell", at = { 2892.6, 0, -3.1, 8 }, seat = 1.73, pose = "sit_phone", face = "shy", hold = { R = { "PhoneN101", to = 0.8 } }, look = { -4, 10 },
		keys = { { 0, part = TYPEA }, { 0.14, part = { W = { -3 }, LS = { 30, 20 }, LE = 60 }, dur = 0.25 }, { 0.3, face = "shocked", look = "cam", part = { N = { -6 }, W = { -8 } }, dur = 0.25 }, { 0.56, part = { RS = { 116, 40 }, RE = 60, RW = 0, W = { -6, -18 } }, face = "worried", dur = 0.22 }, { 0.76, part = { RS = { 74, 24 }, RE = 8, W = { 8, 16 } }, look = { -34, 10 }, dur = 0.2 },
			{ 1.12, part = { RS = { 60, -14 }, RE = 130, LS = { 60, -14 }, LE = 130, W = { 0 } }, face = "shocked", look = { -12, 4 }, dur = 0.3 }, { 1.5, look = { 30, 8 }, part = { W = { 8, 12 } }, dur = 0.3 },
			{ 1.74, pose = { base = "lie", B = { 90 }, RS = { 20, 14 }, RE = 30, LS = { 150, 24 }, LE = 60, N = { -8 }, RK = 20, LK = 50, W = { -6 } }, seat = 1.73, look = false, face = "worried", dur = 0.42 }, { 2.72, part = { N = { -24, -58 } }, dur = 0.3 } },
		moves = { { 1.76, 2.18, { 2891.6, 0, -4.8, 82 }, hop = 1.3, gait = "slide", ease = "linear" } },
		act = { { "kick", 2.2, 3.1, 1, 1.4 } }, reach = { { "L", 2.16, 99, VA(2893.9, 2.95, -5.8), over = 0.12 } } } },
	fx = function(f, m, api)
		local set, pane, phone = api.set("101_NellRoom"), paneA(api), api.prop("PhoneN101")
		local chat = { with = "Tavi", messages = { { from = "me", text = "Hello. Why are you a potato?", at = 0.1 } } }
		local screen, second = api.screen(api.held(1, "R").Screen, "chat", chat), api.screen(phone.Screen, "chat", chat)
		local glow = api.fx("glow", { at = function(t) return if t < 0.8 then api.held(1, "R").Screen.Position else phone.Screen.Position + VA(0, 0.3, 0) end, power = 0.7 })
		return function(t)
			pane(t) screen(t) second(t)
			local u, b = clampA((t - 0.8) / 0.35, 0, 1), clampA((t - 1.15) / 0.22, 0, 1)
			api.move(phone, CFA(VA(2892, 4.9, -1.9):Lerp(VA(2889.5, 1.92, -3.5), u) + VA(0, 4 * u * (1 - u) * 1.3 + 4 * b * (1 - b) * 0.5, 0)) * ANGA(0, 2.7 + 3 * (1 - u), 0) * ANGA(radA(-630 * (1 - u) - 60 * b * (1 - b)), 0, 0))
			api.show(phone, t >= 0.8)
			-- the pillow jumps when she dives, and comes down on her head; a last look from under it
			local up, down = api.ease(t, 1.9, 2.05), api.ease(t, 2.05, 2.2)
			local wag = if t > 2.5 then 0.05 * sinA((t - 2.5) * 21) * clampA((3 - t) * 3, 0, 1) else 0
			local peek = api.ease(t, 2.68, 2.9)
			hereA(api, set.Pillow, CFA(-0.1 * up + wag, 2 * up - 1.35 * down + 0.3 * peek, 0.1 * peek) * ANGA(radA(-22 * up + 16 * down - 14 * peek), wag * 2, wag * 2))
			glow(t)
		end
	end }
scene[11] = { look = "cosy", len = 2.1, sets = { "101_Porch", "101_Wall" }, lamp = 0.7, lampColor = rgbA(255, 220, 190),
	tone = function(t) local u = clampA((t - 0.04) / 0.7, 0, 1) return { sat = -1 + 0.65 * u * u * (3 - 2 * u), contrast = 0.08, bright = -0.03 } end,
	cam = { { 0, VA(2908.9, 4.6, 5.4), VA(2908.3, 4.1, -1), 42, 0 }, { 2.1, VA(2908.7, 4.6, 4), VA(2908.3, 4.3, -1), 40, 0 } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, pose = "sit_desk", face = "bored_grey", still = true, hold = { R = { "PhoneT101", from = 0.56 } }, look = { 6, 2 },
		keys = { { 0, part = { W = { 4 } } }, { 0.08, look = { -6, 13 }, dur = 0.2 }, { 0.26, face = "shocked" }, { 0.56, part = TYPEA, look = { -4, 9 }, dur = 0.3 }, { 0.72, face = "neutral" }, { 1.12, face = "smile" }, { 1.68, face = "sleepy", look = { 16, -4 }, part = { N = { -4, 0, 12 }, W = { -4 }, LS = { 24, 6 }, LE = 60 }, dur = 0.25 } },
		reach = { { "R", 0.3, 0.58, VA(2907.9, 2.95, 0.5), over = 0.2 } }, act = { { "type", 0.85, 1.66, 1.5, 1 } } } },
	fx = function(f, m, api)
		local step = porchA(api, { TextbookOpen = false, Books = true, Lanterns = false }, true)
		local phone = api.prop("PhoneT101")
		local chat = { with = "Nell", messages = { { from = "them", text = "Hello. Why are you a potato?", at = 0 } } }
		local second, screen = api.screen(phone.Screen, "chat", chat), api.screen(api.held(1, "R").Screen, "chat", chat)
		local glow = api.fx("glow", { at = function(t) return if t < 0.56 then VA(2908, 3.3, 0.5) else api.held(1, "R").Screen.Position end, face = function() return api.head(1).Position end, on = function(t) return api.ease(t, 0, 0.16) end, color = WARMA, power = 0.9, range = 7, size = 0.9 })
		return function(t)
			step(t) second(t) screen(t)
			api.move(phone, CFA(2907.9, 2.78, 0.35) * ANGA(0, math.pi, 0))
			api.show(phone, t < 0.56)
			glow(t)
		end
	end }
scene[12] = { look = "cosy", len = 2.1, sets = { "101_Porch", "101_Wall" }, lamp = 0.8, lampColor = rgbA(255, 220, 190), tone = { sat = -0.3, contrast = 0.06, bright = -0.01 }, shake = 0.7,
	cam = { { 0, VA(2908, 4.5, 5.4), VA(2908.3, 4.6, -1), 38, 0 }, { 2.1, VA(2908.1, 4.5, 4.7), VA(2908.3, 4.6, -1), 37, 0, ease = "linear" } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, pose = "sit_phone", face = "neutral", still = true, hold = { R = "PhoneT101" }, look = { -4, 4 },
		keys = { { 0, part = READA }, { 0, part = { N = { 2 } } }, { 0.5, face = "smile" }, { 0.8, look = { 7, 3 } }, { 1.12, face = "shocked" }, { 1.42, face = "shy" }, { 1.72, face = "smile", look = { -4, 5 } } },
		reach = { { "L", 0.98, 99, function(t, api) return (api.head(1) * CFA(-0.58 + 0.05 * sinA(t * 9), -0.42, -0.72)).Position end, over = 0.34 } } } },
	fx = function(f, m, api)
		local step = porchA(api, { TextbookOpen = false, Lanterns = false }, true)
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, color = WARMA, power = 0.8, range = 7 })
		return function(t) step(t) glow(t) end
	end }
scene[13] = { look = "cosy", len = 2.0, sets = { "101_NellRoom", "101_Wall" }, shake = 0.5,
	tone = function(t) local day = t >= 0.68 and t < 1.32 return { sat = if day then -0.05 else 0, bright = if day then 0.07 else -0.03, tint = if day then rgbA(226, 240, 255) else rgbA(244, 236, 255) } end,
	cam = { { 0, VA(2892.7, 4.5, 3.4), VA(2892.4, 4, -5), 48, 0 }, { 2, VA(2892.8, 4.4, 2.8), VA(2892.5, 3.9, -5), 47, 0, ease = "linear" } },
	actors = { { who = "Nell", at = { 2891.3, 1.73, -5.4, 16 }, seat = 0, pose = "sit_floor", face = "smile", look = { 22, 8 }, hide = { 0.68 }, keys = { { 0, part = { RS = { 20, -20 }, RE = 50, LS = { 20, -20 }, LE = 50, W = { 10 } } }, { 0.2, part = { W = { 12, 0, 6 }, N = { 0, 0, 5 } }, dur = 0.4 } } },
		{ who = "Nell", at = { 2891.5, 1.73, -5.4, 20 }, seat = 0, pose = "sit_floor", face = "worried", look = { 24, 10 }, hide = { 0, 0.68 }, moves = { { 1.31, 1.32, { 2891.5, -60, -5.4, 20 }, gait = "slide" } },
			keys = { { 0, part = { RS = { 20, 6 }, RE = 20, LS = { 20, 6 }, LE = 20, W = { 2 } } }, { 0.7, part = { W = { 10, 0, 7 }, N = { 0, 0, 7 } }, dur = 0.5 } } },
		{ who = "Nell", at = { 2891.5, 1.73, -5.4, 14 }, seat = 0, pose = "sit_floor", face = "sad", look = { 14, 6 }, hide = { 0, 1.32 }, keys = { { 0, part = { RS = { 20, 6 }, RE = 20, LS = { 20, 6 }, LE = 20, W = { 6 } } }, { 1.4, part = { W = { 8, 0, 11 }, N = { 4, 0, 16 } }, dur = 0.6, soft = true }, { 1.62, face = "sleepy" } } } },
	fx = function(f, m, api)
		local set, pane, phone = api.set("101_NellRoom"), paneA(api), api.prop("PhoneN101")
		local moon, sun = set.SkyNight.Panel.Gui.Moon, set.SkyDay.Panel.Gui.Sun
		return function(t)
			local day = t >= 0.68 and t < 1.32
			if day then awayA(api, set.SkyNight) hereA(api, set.SkyDay) else hereA(api, set.SkyNight) awayA(api, set.SkyDay) end
			local u = (if t < 0.68 then t / 0.68 elseif day then (t - 0.68) / 0.64 else (t - 1.32) / 0.68)
			local at = UDim2.fromOffset(440 - 400 * u, 190 - 130 * sinA(u * math.pi))
			moon.Position, sun.Position = at, at
			for _, d in set.FairyLights:GetDescendants() do if d:IsA("Light") then d.Enabled = not day end end
			pane(t * 2.5)
			api.move(phone, CFA(2893.75, 2.75, -4) * ANGA(0, -0.1, 0) * ANGA(radA(56), 0, 0))
		end
	end }
scene[14] = { look = "rain", len = 3.1, sets = { "101_Street" }, shake = 1.5,
	cam = { { 0, VA(2106.6, 5.2, 0.1), VA(2100.9, 4.6, -2.3), 42, 0 }, { 0.9, VA(2106.3, 5.2, 4), VA(2100.9, 4.6, 1.7), 40, 0, ease = "linear" },
		{ 0.92, VA(2103.9, 3.6, 7.6), VA(2102.3, 4.9, 0), 48, -4, cut = true }, { 1.48, VA(2103.9, 3.6, 8.2), VA(2102.3, 4.8, 1.6), 48, -2, ease = "linear" },
		{ 1.5, VA(2101.2, 5, 2.6), VA(2096.3, 4.8, -3.6), 46, 0, cut = true }, { 2.34, VA(2100.9, 4.9, 1.3), VA(2096.1, 4.8, -2.5), 44, 0, ease = "linear" }, { 2.42, VA(2100.5, 4.9, 1), VA(2096.1, 4.9, -2.5), 41, 5, ease = "out" }, { 3.1, VA(2100.4, 4.9, 0.9), VA(2096.1, 4.8, -2.8), 41, 0 } },
	actors = { { who = "Nell", at = { 2096.25, 0, -8, 0 }, pose = "phone", face = "neutral", hold = { R = "PhoneN101" }, hide = { 0, 1.49 }, moves = { { 1.5, 2.34, { 2096.15, 0, -2.86, 0 }, gait = "walk" }, { 2.46, 2.7, { 2096.15, 0, -3.35, 4 }, gait = "slide", ease = "out" } },
			keys = { { 0, part = READA }, { 1.6, face = "smile" }, { 2.33, part = { N = { -12 }, W = { 6 }, LS = { 30, 30 }, LE = 40 }, face = "shocked", dur = 0.08 }, { 2.46, part = { N = { -14 }, W = { -12 } }, dur = 0.2 }, { 2.62, part = { N = { 0 }, W = { 0 } }, look = { 12, -24 }, dur = 0.3 }, { 2.82, face = "shy", look = { 46, 0 }, dur = 0.25 } } },
		{ who = "Nell", at = { 2102.5, 0, -1.2, 4 }, pose = "umbrella", face = "neutral", hold = { L = "Umbrella101", R = "PhoneN101" }, moves = { { 0.9, 1.5, { 2102.5, 0, 1.4, 4 }, gait = "walk" } }, hide = { 0, 0.91 },
			keys = { { 0, part = { RS = { 40, -4 }, RE = 90, RW = -42, LS = { 58, 6 }, LE = 78, N = { 12 } } }, { 1.12, face = "sad", part = { N = { 14, 0, 6 } } } } },
		{ who = "Nell", at = { 2100.8, 0.9, -2.4, 46 }, seat = 1.7, pose = "sit_phone", face = "neutral", hold = { L = "PhoneN101" }, moves = { { 0, 0.9, { 2100.8, 0.9, 1.6, 46 }, gait = "slide", ease = "linear" } }, hide = { 0.91 },
			keys = { { 0, part = { LS = { 40, -8 }, LE = 88, LW = -36, RS = { 30, -20 }, RE = 86, N = { 8 } } }, { 0.42, face = "sad", part = { N = { 12, 0, 8 }, W = { 6 } }, dur = 0.3 }, { 0.7, look = { -30, 0 } } }, act = { { "type", 0.12, 0.45, 1.6, 0.8 } } } },
	fx = function(f, m, api)
		local set = api.set("101_Street")
		local rain = api.fx("rain", { at = VA(2100, 11, -16), size = VA(34, 22, 36), count = 420 })
		local rings = api.fx("ripples", { spots = { { set:FindFirstChild("Puddle1", true).Position + VA(0, 0.04, 0), 1.6, 0.6 } }, count = 30 })
		local petals, r = {}, Random.new(4)
		for i = 1, 12 do petals[i] = { p = boxA(f, VA(0.12, 0.02, 0.09), CFA(0, -50, 0), if i % 2 == 0 then rgbA(255, 150, 160) else rgbA(255, 214, 90)), at = VA(2096 + (if i % 2 == 0 then 1 else -1) * r:NextNumber(0.9, 1.9), 6.2, -2 + r:NextNumber(-0.6, 0.8)), v = r:NextNumber(3.4, 5), k = r:NextNumber(0, 6) } end
		return function(t)
			awayA(api, set.Umbrellas)
			api.move(set.Bus, if t < 0.91 then CFA(2100.4, 0.04 * sinA(t * 33), -2 + t / 0.9 * 4) else CFA(2100.4, 0, -60 - t * 3))
			local a = t - 2.35
			hereA(api, set.LampPost, if a > 0 then ANGA(radA(3.4) * math.exp(-3.5 * a) * math.cos(a * 30), 0, radA(1.2) * math.exp(-3.5 * a) * sinA(a * 26)) else CFA())
			for _, q in petals do
				local b = math.max(0, a - 0.02)
				q.p.CFrame = if a > 0 then CFA(q.at + VA(0.3 * sinA(b * 7 + q.k), -math.min(q.v * b, 6.15), 0.2 * sinA(b * 5 + q.k))) * ANGA(b * 7 + q.k, q.k, b * 5) else CFA(0, -50, 0)
			end
			rain(t) rings(t)
		end
	end }
scene[15] = { look = "cosy", len = 2.4, sets = { "101_Phone" }, shake = 1.5,
	cam = { { 0, VA(2656, 11, 22.5), VA(2650.2, 9, 0), 42, -7 }, { 0.5, VA(2655, 10.4, 22.5), VA(2650.1, 9, 0), 42, -4 }, { 0.94, VA(2653, 9.6, 22.6), VA(2650, 9, 0), 42, 3 }, { 1.44, VA(2651.4, 9, 22.6), VA(2650, 9, 0), 42, -2 }, { 1.68, VA(2650.4, 8.6, 18), VA(2650, 8.6, 0), 42, 0, ease = "out" }, { 2.4, VA(2650.2, 8.6, 16.6), VA(2650, 8.6, 0), 42, 0, ease = "linear" } },
	fx = function(f, m, api)
		local screen = api.screen(api.set("101_Phone").Screen, "clouds", { every = 0.42 })
		return function(t)
			api.set("101_Phone").Backdrop.Color = rgbA(150, 206, 240)
			screen(if t < 1.1 then t - 0.12 else math.max(1.0, t - 0.34))
		end
	end }
scene[16] = { look = "cosy", len = 3.3, sets = { "101_Phone", "101_NellRoom", "101_Wall" },
	cam = { { 0, VA(2650, 9, 24.5), VA(2650, 9, 0), 40, 0 }, { 1.38, VA(2650, 8.4, 18.6), VA(2650, 7.6, 0), 40, 2, ease = "in" },
		{ 1.4, VA(2892.2, 4.7, 3.6), VA(2892.4, 4.4, -4), 44, 0, cut = true }, { 2.2, VA(2892.3, 4.7, 3.1), VA(2892.4, 4.4, -4), 43, 0, ease = "linear" }, { 2.6, VA(2892.5, 4.5, 5.4), VA(2892.4, 3.9, -4), 45, 0, ease = "out" }, { 3.3, VA(2892.5, 4.5, 5), VA(2892.4, 3.9, -4), 44, 0, ease = "linear" } },
	actors = { { who = "Nell", at = { 2892.4, 1.73, -4.7, 4 }, seat = 0, pose = "sit_floor", face = "shocked", hold = { R = { "PhoneN101", to = 2.3 } },
		keys = { { 0, part = { RS = { 36, -10 }, RE = 90, RW = -36, LS = { 30, -14 }, LE = 90, N = { 8 }, RH = { 116, 6 }, LH = { 116, 6 }, RK = 120, LK = 120 } }, { 1.75, face = "worried", look = "cam", part = { N = { 0 } }, dur = 0.3 }, { 2.0, face = "shy", look = { 16, 10 } }, { 2.1, part = { RS = { 30, 10 }, RE = 40, LS = { 30, 10 }, LE = 40, W = { 10 } }, dur = 0.2 }, { 2.3, pose = { base = "sit", RH = { 116, 4 }, LH = { 116, 4 }, RK = 120, LK = 120, RS = { 16, -24 }, RE = 130, LS = { 16, -24 }, LE = 130, N = { 16 }, W = { 8 } }, seat = -0.6, dur = 0.3 } } } },
	fx = function(f, m, api)
		local set, pane = api.set("101_NellRoom"), paneA(api)
		local list = { { from = "them", text = "Hi.", at = -2 }, { from = "me", text = "Hi! It is raining here. Is it raining there?", at = -1 }, { from = "me", text = "It is always raining here.", at = -1 } }
		for i, text in { "I saw a dog in boots today! I have boots too!", "Do potatoes dream? I think they dream about soup.", "Not in a bad way!! Nice soup.", "What is your favourite cloud?", "Mine is the one shaped like you.", "Sorry, that is a lot of messages." } do
			table.insert(list, { from = "me", text = text, at = ({ 0.05, 0.4, 0.68, 0.9, 1.08, 1.22 })[i] })
		end
		local screen = api.screen(api.set("101_Phone").Screen, "chat", { with = "Tavi", size = 92, messages = list })
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.7, on = function(t) return 1 - api.ease(t, 2.3, 2.5) end })
		return function(t)
			pane(t) screen(t) glow(t)
			awayA(api, set.Blanket)
			local up = api.spring(t, 2.28, 0.45)
			local shake = if t > 2.7 then 0.03 * sinA((t - 2.7) * 26) * math.exp(-3 * (t - 2.7)) else 0
			hereA(api, set.BlanketOver, CFA(0, -2 * (1 - up) + 0.03 * sinA(t * 4), 0) * ANGA(0, 0, shake))
		end
	end }
scene[17] = { look = "day", len = 3.4, sets = { "101_Porch", "101_Wall" }, tone = { sat = -0.15, contrast = 0.03 },
	cam = { { 0, VA(2908, 5.4, 11), VA(2908.3, 3.5, 0), 46, 0 }, { 0.3, VA(2908, 5.4, 10.8), VA(2908.3, 3.5, 0), 46, 0, ease = "linear" }, { 0.9, VA(2908.1, 5.2, 9.6), VA(2908.3, 3.6, 0), 45, 1, ease = "out" }, { 1.35, VA(2908.8, 4.6, 4.8), VA(2908.3, 4.2, -0.8), 42, 0 }, { 3.4, VA(2908.6, 4.5, 3.6), VA(2908.3, 4.35, -0.8), 39, 0, ease = "linear" } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, pose = "sit_desk", face = "neutral", still = true, hold = { R = { "PhoneT101", from = 0.98 } },
		keys = { { 0, part = { RS = { 60, -10 }, LS = { 60, -10 }, RE = 50, LE = 50 } }, { 0.02, face = "neutral", look = { 0, 8 } }, { 0.9, part = { RS = { 30, -12 }, RE = 86, RW = -36, LS = { 26, -22 }, LE = 84, W = { 8 } }, face = "shocked", look = { -3, 10 }, dur = 0.35 }, { 1.45, face = "smile" }, { 2.1, face = "happy", part = { W = { 4 }, N = { 0, 0, 7 } }, dur = 0.4 }, { 2.55, face = "smile" }, { 2.95, look = { 2, 2 }, part = { N = { 0, 0, 4 } } } },
		reach = { { "R", 0.1, 0.5, function(t) return VA(2907.6 - 1.7 * clampA((t - 0.1) / 0.3, 0, 1), 3.3, 1.0) end, over = 0.14 }, { "L", 0.1, 0.5, function(t) return VA(2909 + 1.7 * clampA((t - 0.1) / 0.3, 0, 1), 3.3, 1.0) end, over = 0.14 },
			{ "R", 0.86, 1.0, VA(2908, 3.0, 0.5), over = 0.2 } }, act = { { "type", 2.3, 2.9, 1.4, 1 } } } },
	fx = function(f, m, api)
		local step = porchA(api, { TextbookOpen = false })
		local phone, books = api.prop("PhoneT101"), {}
		local list = { { from = "them", text = "I saw a dog in boots today!", at = -1 }, { from = "them", text = "Do potatoes dream?", at = -1 }, { from = "them", text = "What is your favourite cloud?", at = -1 }, { from = "them", text = "Sorry. I send too many messages.", at = -1 }, { from = "me", text = "Keep going.", at = 0.3 } }
		local one, two = api.screen(phone.Screen, "chat", { with = "Nell", messages = list }), api.screen(api.held(1, "R").Screen, "chat", { with = "Nell", messages = list })
		for side, name in { [-1] = "Pile1", [1] = "Pile2" } do
			for _, b in api.set("101_Porch").Books[name]:GetChildren() do
				if b:IsA("Model") then
					local i = tonumber(b.Name:match("%d+")) or 1
					table.insert(books, { b = b, side = side, i = i, go = 0.24 + 0.02 * (5 - i), vx = side * (3.6 + i * 0.9), vy = 1.5 + i * 0.7, vz = (i % 3 - 1) * 1.3 + 0.6, spin = side * (if i % 2 == 0 then -1 else -2) * math.pi })
				end
			end
		end
		return function(t)
			step(t) one(t) two(t)
			api.move(phone, CFA(2908.1, 2.78, 0.4) * ANGA(0, math.pi, 0))
			api.show(phone, t < 0.98)
			for _, q in books do
				local home, a = api.home(q.b), math.max(0, t - q.go)
				local high = home.Position.Y - 0.25 - 0.1 * (q.i % 3)
				local land = (q.vy + math.sqrt(q.vy ^ 2 + 2 * 34 * high)) / 34
				local k = math.min(a, land)
				api.move(q.b, CFA(home.Position + VA(q.vx * k, q.vy * k - 17 * k * k, q.vz * k)) * ANGA(0, 0.7 * q.side * k / land, 0) * ANGA(0, 0, q.spin * k / land) * home.Rotation)
			end
		end
	end }
scene[18] = { look = "office", len = 3.5, sets = { "101_Exam" }, tone = function(t) local u = clampA((t - 0.05) / 0.5, 0, 1) return { sat = -0.3 + 0.38 * u, bright = -0.04 + 0.05 * u, contrast = 0.03 } end,
	cam = { { 0, VA(2449.5, 5.2, 10.9), VA(2450, 4.95, 4.4), 45, 0 }, { 1.5, VA(2449.5, 5.2, 10.1), VA(2450, 5, 4.4), 44, 0, ease = "linear" }, { 1.72, VA(2449.6, 4.7, 7.9), VA(2449.62, 4.5, 5.4), 42, -4, ease = "out" }, { 2.24, VA(2449.6, 4.7, 7.6), VA(2449.62, 4.5, 5.4), 41, -4, ease = "linear" },
		{ 2.4, VA(2447.6, 5.1, 9.4), VA(2447.5, 4.6, 0), 44, 0 }, { 2.75, VA(2447.6, 5.0, 8.8), VA(2447.5, 4.6, 0), 43, 0, ease = "linear" }, { 2.95, VA(2447.6, 4.8, 5.8), VA(2447.5, 4.5, 0), 42, 2, ease = "out" }, { 3.5, VA(2447.6, 4.8, 5.4), VA(2447.5, 4.5, 0), 42, 1, ease = "linear" } },
	actors = { { who = "Tavi", at = { 2447.5, 0, 0.1, 0 }, pose = "sit_desk", face = "shy", look = VA(2450, 5, 5), keys = { { 2.45, look = "cam", part = { N = { 0 }, W = { 2 } } }, { 2.8, face = "happy", part = { N = { -6, 0, 8 }, W = { -4 }, RS = { 52, -12 }, RE = 138 }, dur = 0.35 } }, act = { { "laugh", 2.95, 3.5, 0.5 } } },
		{ who = "Extra8", at = { 2445.8, 0, -1.3, 24 }, pose = "idle", face = "neutral", look = VA(2450, 5, 5), keys = { { 2.38, pose = "gasp", face = "shocked" } } },
		{ who = "Teacher101", at = { 2451.2, 0, 4.4, -10 }, pose = { RS = { 46, 0, 20 }, RE = 60, LS = { 44, -26 }, LE = 70 }, face = "stern", hold = { R = "Paper99" }, look = VA(2450, 4.8, 9),
			keys = { { 0.04, part = { RS = { 84, 2 }, RE = 20, RW = -14 }, dur = 0.34 }, { 0.5, look = "cam" }, { 1.15, look = { -20, 6 }, face = "shocked" } } },
		{ who = "Extra1", at = { 2449.2, 0, -1.3, -12 }, pose = "idle", face = "neutral", look = VA(2450, 5, 5), keys = { { 2.44, pose = "gasp", face = "shocked" } } },
		{ who = "Extra2", at = { 2447.9, 0, -4, 0 }, pose = "idle", face = "neutral", look = VA(2450, 5, 5), keys = { { 2.41, pose = "gasp", face = "shocked" } } } },
	fx = function(f, m, api) return function(t) end end }
return scene
