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
-- the left hand types on the phone that the right hand holds: one tap every `every` seconds
local function tapA(i, every, from)
	return function(t, api)
		local h = api.hand(i, "R")
		if not h then return VA() end
		local k = ((t - (from or 0)) % every) / every
		local up = 0.3 * math.abs(math.cos(k * math.pi)) ^ 0.7
		return (h * CFA(-0.12 + 0.1 * sinA(math.floor((t - (from or 0)) / every) * 2.4), 0.3 + up, -0.5)).Position
	end
end
local function screenA(api, i) return function() return api.held(i, "R").Screen.Position end end
-- water running off a soaked person: n drops, each falling again and again from its own place
local function dripsA(folder, api, i, when, n)
	local r, list = Random.new(7), {}
	for k = 1, n do
		local low = k % 3 == 0
		list[k] = { p = boxA(folder, VA(0.07, 0.15, 0.07), CFA(0, -50, 0), rgbA(186, 224, 255), Enum.PartType.Ball), at = if low then VA((r:NextNumber() - 0.5) * 3.6, -1.9, -0.5 - r:NextNumber() * 0.2) else VA((r:NextNumber() - 0.5) * 1.7, -0.5 - r:NextNumber() * 0.3, -0.7 - r:NextNumber() * 0.15),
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
	cam = { { 0, VA(2100.6, 21, 4), VA(2100.4, 5, -1.4), 50, -6 }, { 0.75, VA(2100, 19.6, 3), VA(2099, 6, -4), 50, -3, ease = "in" },
		{ 1.75, VA(2093.6, 17.6, -2.6), VA(2090.9, 16.5, -13), 38, 0, ease = "out" }, { 3.1, VA(2093, 17.4, -4.2), VA(2090.8, 16.5, -13), 37, 0, ease = "linear" } },
	actors = { { who = "Nell", at = { 2089.7, 12.6, -13.9, 15 }, pose = "phone", face = "smile", hold = { R = "PhoneN101" },
		keys = { { 2.05, part = { N = { 12, 0, 7 } }, dur = 0.5 }, { 2.45, pose = "shy", face = "happy", look = VA(2091.4, 16.6, -12), dur = 0.5 } } } },
	fx = function(f, m, api)
		local set = api.set("101_Street")
		local rain = api.fx("rain", { at = VA(2100, 8, -6), size = VA(26, 20, 26), count = 300 })
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.6 })
		local hearts = api.fx("hearts", { at = function() return VA(2091.5, 17.4, -11.7) end, when = 2.5, every = 0.22, total = 3, size = 0.34, height = 1.2, width = 0.9 })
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
			if t > 2.22 then hereA(api, set.PotatoReflection, CFA(0, -1.6 * (1 - up), 0)) end
			rain(t) glow(t) hearts(t)
		end
	end }
scene[2] = { look = "rain", len = 2.8, sets = { "101_Street" }, shake = 1.4,
	cam = { { 0, VA(2105.2, 4.6, 11.5), VA(2105.4, 5.4, -3), 46 }, { 1.38, VA(2105.3, 4.6, 10.8), VA(2105.6, 5.3, -3), 45, 0, ease = "linear" }, { 1.5, VA(2105.5, 4.9, 10), VA(2105.9, 5.1, -3), 45, 3, ease = "out" },
		{ 1.95, VA(2106.1, 4.7, 4.6), VA(2106.9, 4.6, -3.4), 40, 0 }, { 2.8, VA(2106.3, 4.7, 3.7), VA(2106.95, 4.6, -3.4), 38, 0, ease = "linear" } },
	actors = { { who = "Extra2", at = { 2109.5, 0, -4.1, -20 }, pose = "umbrella", hold = { R = "UmbrellaA101" }, keys = { { 1.5, pose = "gasp", face = "shocked", look = VA(2107, 4, -3.4) } } },
		{ who = "Extra5", at = { 2110.6, 0, -2.6, -40 }, pose = "umbrella", hold = { R = "UmbrellaC101" } },
		{ who = "Nell", at = { 2106.9, 0, -3.4, -10 }, pose = "idle", face = "neutral", look = VA(2106, 4.4, 20), -- third, so that she really does not blink in this shot
			keys = { { 0.35, look = VA(2101, 4.6, 2) }, { 0.9, look = VA(2106, 4.5, 20) }, { 1.66, part = { W = { -5, 0, -4 }, N = { -6, 0, 0 }, RS = { -4, 12 }, LS = { -4, 12 } }, dur = 0.3 }, { 1.95, part = { W = { 3 }, N = { 4 }, RS = { 4, 14 }, LS = { 4, 14 } }, dur = 0.5 }, { 2.25, look = "cam" } } } },
	fx = function(f, m, api)
		local set = api.set("101_Street")
		local splash = api.fx("splash", { at = VA(2103.2, 0.1, -3.2), to = VA(2106.9, 0.3, -3.4), when = 1.42, reach = 0.26, width = 5, high = 5.4 })
		local rain = api.fx("rain", { at = VA(2100, 11, -14), size = VA(34, 22, 40), count = 420 })
		local drips, wet = dripsA(f, api, 3, 1.8, 30), wetA(m[3])
		return function(t)
			awayA(api, set.Umbrellas)
			api.move(set.Bus, CFA(2100.4, 0.06 * sinA(t * 31), -3 + (t - 1.42) * 31))
			splash(t) rain(t) drips(t) wet(api.ease(t, 1.6, 1.75))
		end
	end }
scene[3] = { look = "cosy", len = 2.2, sets = { "101_NellRoom" },
	cam = { { 0, VA(2895.6, 4.4, 11.5), VA(2896.8, 3.6, 0.5), 46 }, { 0.55, VA(2894.6, 4.2, 9.6), VA(2894, 4.6, -2), 46, 0, ease = "linear" }, { 1.0, VA(2893.6, 4.4, 8), VA(2892.6, 4, -4.4), 44, 0, ease = "out" }, { 1.42, VA(2893.6, 4.5, 7), VA(2892.6, 4.2, -4.4), 42, 0 },
		{ 1.44, VA(2890.9, 5.5, -4.5), VA(2893.1, 4.3, -3.1), 34, -4, cut = true }, { 2.2, VA(2891.3, 5.3, -4.3), VA(2893.1, 4.3, -3.1), 30, -2, ease = "out" } },
	actors = { { who = "NellTowel", at = { 2898.6, 0, 2.4, -120 }, pose = "idle", face = "happy", hold = { R = "PhoneN101" },
		moves = { { 0, 0.58, { 2893.8, 0, -0.6 }, gait = "run" }, { 0.58, 1.0, { 2892.2, 1.73, -4.4, 60 }, hop = 2.4, ease = "linear" }, { 1.02, 1.3, { 2892.3, 1.73, -4.4, 60 }, hop = 0.8, ease = "linear" }, { 1.3, 1.44, { 2892.4, 1.73, -4.4, 60 }, hop = 0.2, ease = "linear" } },
		keys = { { 0.56, pose = "up", dur = 0.25 }, { 0.9, pose = "sit_floor", seat = 0, dur = 0.3 }, { 1.25, part = { RS = { 46, -8 }, RE = 92, N = { 18 } }, face = "smile", dur = 0.25 } } } },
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
scene[5] = { look = "cosy", len = 3.1, sets = { "101_Phone", "101_NellRoom" },
	cam = { { 0, VA(2650, 9, 21.6), VA(2650, 9.2, 0), 40 }, { 0.74, VA(2650, 9, 21.6), VA(2650, 9.2, 0), 40 }, { 0.9, VA(2650, 10.4, 12.6), VA(2650, 10.5, 0), 40, 0, ease = "out" }, { 1.86, VA(2650, 10.4, 11.6), VA(2650, 10.5, 0), 40, 0, ease = "linear" },
		{ 1.88, VA(2895.5, 4.5, -2.4), VA(2892.5, 4.75, -4.3), 40, 4, cut = true }, { 3.1, VA(2895, 4.55, -2.7), VA(2892.5, 4.8, -4.3), 37, 0, ease = "linear" } },
	actors = { { who = "NellTowel", at = { 2892.4, 1.73, -4.4, 60 }, seat = 0, pose = "sit_floor", face = "shocked", hold = { R = "PhoneN101" },
		keys = { { 0, part = { RS = { 46, -8 }, RE = 92, N = { 14 } } }, { 2.1, part = { N = { 8, 0, 16 }, W = { 6 } }, dur = 0.5 }, { 2.5, face = "smile" } } } },
	fx = function(f, m, api)
		local pane = paneA(api)
		local screen = api.screen(api.set("101_Phone").Screen, "swipe", { stop = 0.2 })
		local glow = api.fx("glow", { at = screenA(api, 1), face = function() return api.head(1).Position end, power = 0.8 })
		return function(t) screen(t + 0.13) pane(t) glow(t) end
	end }
return scene
