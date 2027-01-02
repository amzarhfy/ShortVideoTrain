-- Episode 101, part C: shots 38 to 52. The warm, fast nights, his father, and New Year's Eve. How a shot is written: top of stage101.luau.
local VC, CFC, AC, rgbC = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local piC = math.pi
local GOLDC, ROSEC, BLUEC, MINTC, VIOLETC = rgbC(255, 150, 60), rgbC(255, 70, 130), rgbC(80, 130, 255), rgbC(60, 220, 180), rgbC(160, 80, 255)

local function withC(pose, more) -- a pose table with some joints changed
	local out = table.clone(pose)
	for k, v in more do out[k] = v end
	return out
end
local FLOORC = { base = "sit", RH = { 86, 8 }, LH = { 86, 8 }, RK = 6, LK = 6, RS = { 40, -8 }, RE = 78, RW = -14, LS = { 8, 12 }, LE = 20, N = { 8 }, W = { -2 } } -- on the floor, a phone in the right hand
local BENCHC = { base = "sit", RH = { 88, 4 }, LH = { 88, 4 }, RK = 88, LK = 88, RS = { 50, -4 }, RE = 52, RW = -8, LS = { 22, 2 }, LE = 52, N = { 2 } } -- phone in the right hand
local BENCHLC = withC(BENCHC, { LS = { 50, -4 }, LE = 52, LW = -8, RS = { 22, 2 }, RE = 52, RW = 0 }) -- in the left hand
local DIVEC = { base = "lie", B = { 86 }, RS = { 158, 34 }, LS = { 168, 10 }, RE = 6, LE = 10, RH = { -6, 6 }, LH = { -12, 8 }, RK = 26, LK = 50, N = { -58, -10 }, W = { -14 } }

-- a hand prop or a phone standing free: screen (or the side to its holder) looks along F, its top along U
local function standC(pos, F, U)
	F = F.Unit
	U = (U - F * U:Dot(F)).Unit
	return CFrame.fromMatrix(pos, U:Cross(F), F, -U)
end
local function screenAtC(p, F, U) -- the same, for a phone: p = middle of the screen. Its palm place is .Position
	local cf = standC(p, F, U or VC(0, 1, 0))
	return cf * CFC(0, -0.02, 0.9)
end
local function hereC(api, piece, offset) api.move(piece, piece:GetAttribute("Here") + (offset or VC())) end -- Greywick's rule
local function dropsC(api) -- rain on her window
	local all = {}
	for _, d in api.set("101_NellRoom").Rain.Glass.Gui:GetChildren() do if d.Name == "Drop" then table.insert(all, { d, d:GetAttribute("X"), d:GetAttribute("Y"), d:GetAttribute("Speed") }) end end
	return function(t) for _, q in all do q[1].Position = UDim2.fromScale(q[2], (q[3] + t * q[4]) % 1.3 - 0.15) end end
end
local function porchC(api, both) -- his porch at night
	local m = require(api.set("101_Porch").Moves)
	return function(t)
		m.show("SeaLeft", not both) m.show("Night", true) m.show("Gulls", false) m.light("Lanterns", true)
		m.waves(t + 20)
	end, m
end
local function pieceC(folder, size, color, clear, ball)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.Color, p.Transparency, p.Material = size, color, clear or 0, Enum.Material.SmoothPlastic
	if ball then local m = Instance.new("SpecialMesh") m.MeshType, m.Parent = Enum.MeshType.Sphere, p end
	p.Parent = folder
	return p
end
local function timeC(api, m, hours, month, day) -- both clocks and both calendars: the two places share one time
	local n, p = api.set("101_NellRoom"), api.set("101_Porch")
	local hour, minute = n.Clock.HourHand, n.Clock.MinuteHand
	m.clock(hours)
	api.move(hour, hour:GetAttribute("Here") * AC(0, 0, -math.rad(hours * 30)))
	api.move(minute, minute:GetAttribute("Here") * AC(0, 0, -math.rad(hours % 1 * 360)))
	for _, g in { n.Calendar.Page.Gui, p.Calendar.Page:FindFirstChildWhichIsA("SurfaceGui") } do g.Month.Text, g.Day.Text = month, tostring(day) end
end
local function savedC(api, m, count) -- coins in both jars
	for i = 1, 6 do
		hereC(api, api.set("101_NellRoom")["Coins" .. i], i > count and VC(0, -200, 0) or nil)
		m.show("Coins" .. i, i <= count)
	end
end
local function homesC(api, folder, hours, month, day) -- both homes at night
	local rain, porch, m = dropsC(api), porchC(api, true)
	pieceC(folder, VC(0.9, 0.1, 3.4), rgbC(150, 92, 56)).Position = VC(2900, -0.055, 6.65) -- closes the gap in the floor in front of the shared wall
	return function(t)
		rain(t) porch(t)
		if hours then timeC(api, m, hours, month, day) savedC(api, m, 6) end
	end, m
end
local function lampsC(api) -- her lamps, on or off
	local lights, bulbs = {}, {}
	for _, n in { "Lamp", "FairyLights", "PaperLantern" } do
		for _, d in api.set("101_NellRoom")[n]:GetDescendants() do
			if d:IsA("Light") then table.insert(lights, d) elseif d:IsA("BasePart") and d.Material == Enum.Material.Neon then table.insert(bulbs, { d, d.Color }) end
		end
	end
	return function(on)
		for _, l in lights do l.Enabled = on end
		for _, b in bulbs do
			b[1].Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			b[1].Color = if on then b[2] else b[2]:Lerp(rgbC(60, 50, 80), 0.6)
		end
	end
end
local function keyC(models) return models[1].Parent.Key:FindFirstChildOfClass("SpotLight") end -- the soft light beside the camera
-- the light of fireworks we do not see: bursts = { { when, color, strength }, ... }; at = a place about 9 studs from the faces
local function flashC(folder, at, bursts, power)
	local p = pieceC(folder, VC(0.1, 0.1, 0.1), rgbC(255, 255, 255), 1)
	local l = Instance.new("PointLight")
	p.Position, l.Range, l.Shadows, l.Parent = at, 40, false, p
	return function(t)
		local sum, r, g, b = 0, 0, 0, 0
		for _, q in bursts do
			local a = t - q[1]
			if a > 0 then
				local v = math.min(1, a / 0.07) * math.exp(-1.5 * a) * (q[3] or 1) * (1 + 0.1 * math.sin(t * 31))
				sum += v r += q[2].R * v g += q[2].G * v b += q[2].B * v
			end
		end
		l.Brightness = sum * (power or 0.6)
		if sum > 0.001 then l.Color = Color3.new(r / sum, g / sum, b / sum):Lerp(Color3.new(1, 1, 1), 0.15) end
	end
end
local function hatC(api, i) -- a party hat on somebody's head
	local hat = api.prop("PartyHat101")
	return function() hat:PivotTo(api.head(i) * CFC(0.12, 0.84, 0) * AC(0, 0, -0.2)) end
end
-- her scissors in shot 40: along the fringe, then they sink
local function cutC(head, t, api)
	local down = api.ease(t, 0.3, 0.56)
	return standC(head * VC(0.98 + 0.25 * down, 0.12 - 0.82 * down, -0.9 - 0.2 * down), head:VectorToWorldSpace(VC(0, 0, 1)), head:VectorToWorldSpace(VC(-1, 0.1 + 0.9 * down, 0)))
end
local function cardC(t, api) return VC(2902.3, -0.3 + 1.15 * api.spring(t, 0.62, 0.34), 2) end -- where his hand holds the 99 in shot 40
local function allC(list) return function(t) for _, f in list do f(t) end end end

local scene = {}
-- pages fly, coins drop, and under them the two of them call, night after night
scene[38] = { look = "cosy", len = 1.8, sets = { "101_NellRoom", "101_Wall", "101_Porch" }, shake = 0.6,
	tone = function(t) local k = t % 0.45 return { bright = -0.1 * math.exp(-k * 14) } end,
	cam = { { 0, VC(2899.2, 5.1, 24.6), VC(2899.5, 4.9, -6.5), 27 }, { 0.95, VC(2900.7, 5.1, 24), VC(2900.4, 4.9, -6.5), 27 }, { 1.8, VC(2899.8, 5.1, 23.2), VC(2899.9, 4.9, -6.5), 27 } },
	actors = {
		{ who = "Nell", at = { 2897.5, 0, -0.6, 14 }, seat = 0, pose = FLOORC, face = "smile", hold = { R = "PhoneN101" },
			keys = { { 0.45, part = { W = { 12, 0, 6 }, N = { -8 } }, dur = 0.16, face = "happy" }, { 0.9, part = { W = { -2 }, N = { 4 }, LS = { 20, 112 }, LE = 48 }, dur = 0.16, face = "smile" }, { 1.35, part = { N = { 8, 0, -22 }, W = { 0, 0, -5 }, LS = { 8, 12 }, LE = 20 }, dur = 0.2, face = "sleepy" } },
			act = { { "laugh", 0.45, 0.9 }, { "wave_left", 0.95, 1.35 } } },
		{ who = "Tavi", at = { 2902.5, 0, -0.6, -14 }, seat = 0, pose = FLOORC, face = "shy", hold = { R = "PhoneT101" },
			keys = { { 0.47, part = { LS = { 60, -16 }, LE = 118, N = { 4 } }, dur = 0.18, face = "smile" }, { 0.92, part = { LS = { 8, 12 }, LE = 20, W = { 12, 0, -6 }, N = { -8 } }, dur = 0.16, face = "happy" }, { 1.37, part = { N = { 10, 0, 22 }, W = { 0, 0, 5 } }, dur = 0.2, face = "sleepy" } },
			act = { { "laugh", 0.92, 1.37 } } },
	},
	fx = function(folder, models, api)
		local home, m = homesC(api, folder)
		local months = { "MARCH", "APRIL", "MAY", "JUNE", "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER" }
		local all = { home,
			api.fx("pages", { at = CFrame.lookAt(VC(2897.65, 5.48, -6.76), VC(2897.65, 5.48, 0)), size = Vector2.new(1.44, 1.6), count = 9, every = 0.19, first = 12, wind = VC(-1.6, 4.2, 5) }),
			api.fx("pages", { at = CFrame.lookAt(VC(2901.1, 5.05, -6.48), VC(2901.1, 5.05, 0)), size = Vector2.new(1.3, 1.7), count = 9, every = 0.19, first = 12, wind = VC(1.6, 4.2, 5) }),
			api.fx("coins", { a = VC(2898.85, 7.2, -5.6), b = VC(2898.85, 4, -6.1), count = 7, every = 0.24, fall = 0.34, size = 1.3 }),
			api.fx("coins", { a = VC(2902.45, 7.4, -5.6), b = VC(2902.45, 4.3, -6.28), count = 7, every = 0.24, when = 0.1, fall = 0.34, size = 1.3 }) }
		return function(t)
			for _, f in all do f(t) end
			local k = math.max(0, math.floor(t / 0.19))
			timeC(api, m, 21 + t * 5, months[math.min(#months, k + 1)], (11 + k * 5) % 30 + 1)
			savedC(api, m, math.clamp(math.floor((t - 0.1) / 0.25), 0, 6))
		end
	end }
-- the same noodles: he slurps, his glasses steam up, she falls over backwards
scene[39] = { look = "cosy", len = 1.1, sets = { "101_NellRoom", "101_Wall", "101_Porch" },
	cam = { { 0, VC(2900, 5.1, 15.4), VC(2900, 2.8, 0), 42 }, { 1.1, VC(2900, 4.9, 14.2), VC(2900, 2.8, 0), 42 } },
	actors = {
		{ who = "Nell", at = { 2897.7, 0, -0.9, 12 }, seat = 0.4, pose = { base = "sit", RH = { 86, 8 }, LH = { 86, 8 }, RK = 4, LK = 4, RS = { 52, -4 }, RE = 74, LS = { 46, 4 }, LE = 50, W = { 6 }, N = { 4 } }, face = "smile", hold = { R = "Chopsticks101" }, look = { 16, 4 },
			keys = { { 0.42, face = "happy", look = { 24, -6 }, part = { W = { 14 }, LS = { 40, -24 }, LE = 96 }, dur = 0.2 }, { 0.68, pose = { base = "sit", B = { -72 }, y = 0.1, RH = { 104, 12 }, LH = { 92, 14 }, RK = 12, LK = 34, RS = { 70, 50 }, LS = { 40, 46 }, RE = 20, LE = 30, N = { 24 } }, dur = 0.34, look = false } },
			act = { { "laugh", 0.45, 0.8, 1.3 }, { "kick", 0.82, 1.2, 1, 2.2 } } },
		{ who = "Tavi", at = { 2902.3, 0, -0.9, -12 }, seat = 0.4, pose = { base = "sit", RH = { 86, 8 }, LH = { 86, 8 }, RK = 4, LK = 4, RS = { 66, -18 }, RE = 112, LS = { 50, 0 }, LE = 56, W = { 16 }, N = { 14 } }, face = "neutral", hold = { R = "Chopsticks101" },
			keys = { { 0.42, face = "shy", part = { W = { 0 }, N = { -6 }, RS = { 50, 6 }, RE = 84 }, dur = 0.2 }, { 0.72, face = "worried", look = { 18, 2 } } } },
	},
	fx = function(folder, models, api)
		local home = homesC(api, folder, 19.5, "NOVEMBER", 24)
		local b1, b2 = api.prop("NoodleBowl101"), api.prop("NoodleBowl101")
		b1:PivotTo(CFC(2897.8, 1.79, 1.5)) b2:PivotTo(CFC(2902.2, 1.21, 1.4))
		local steam, mist = api.fx("steam", { at = VC(2902.2, 1.9, 1.4), height = 2.4, width = 0.7, strength = 0.4 }), {}
		local steam1 = api.fx("steam", { at = VC(2897.8, 2.4, 1.5), height = 1.8, width = 0.6, strength = 0.3 })
		for i, s in { -1, 1 } do mist[i] = pieceC(folder, VC(0.44, 0.4, 0.03), rgbC(255, 255, 255), 1, true) end
		local hub, strands = pieceC(folder, VC(0.05, 0.05, 0.05), rgbC(255, 255, 255), 1), {}
		hub.CFrame = CFC()
		for i = 1, 4 do
			local a, b, q = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
			a.Parent, b.Parent, q.Attachment0, q.Attachment1 = hub, hub, a, b
			q.Width0, q.Width1, q.FaceCamera, q.Segments, q.LightInfluence, q.Color, q.Transparency = 0.1, 0.1, true, 8, 0, ColorSequence.new(rgbC(255, 190, 84)), NumberSequence.new(0)
			q.Parent = folder
			strands[i] = { a, b, q }
		end
		local phones = { api.prop("PhoneN101"), api.prop("PhoneT101") }
		phones[1]:PivotTo(screenAtC(VC(2898.75, 2.3, 1.7), VC(-0.4, 0.3, -1))) phones[2]:PivotTo(screenAtC(VC(2901.2, 1.72, 1.7), VC(0.4, 0.3, -1)))
		return function(t)
			home(t) steam(t) steam1(t)
			hereC(api, api.set("101_NellRoom").LowTable, VC(0.5, 0, 0))
			local porch = api.set("101_Porch")
			local m = require(porch.Moves)
			m.show("LowTable", true)
			porch.LowTable:PivotTo(m.home[porch.LowTable] + VC(-0.5, 0, 0))
			local head = api.head(2)
			local fog = api.ease(t, 0.42, 0.6)
			for i, s in { -1, 1 } do mist[i].CFrame = head * CFC(s * 0.22, -0.02, -0.74) mist[i].Transparency = 1 - 0.92 * fog end
			local mouth, up = head * VC(0, -0.27, -0.64), math.clamp(t / 0.4, 0, 1) ^ 2
			for i, s in strands do
				local low = VC(2902.2 + (i - 2.5) * 0.12, 1.75, 1.3):Lerp(mouth, up)
				s[3].Enabled = t < 0.4
				s[1].CFrame = CFrame.fromMatrix(mouth, VC(0, -1, 0), VC(0, 0, 1))
				s[2].CFrame = CFrame.fromMatrix(low + VC(math.sin(t * 46 + i) * 0.25 * up * 2 * (1 - up) * 2, 0, 0), VC(0, -1, 0), VC(0, 0, 1))
				s[3].CurveSize0, s[3].CurveSize1 = 0.5 * (1 - up), 0.4 * math.sin(t * 40 + i) * up
			end
		end
	end }
-- snip; then the two-shot with his verdict
scene[40] = { look = "cosy", len = 1.1, sets = { "101_NellRoom", "101_Wall", "101_Porch" },
	cam = { { 0, VC(2898.3, 3.1, 7.6), VC(2897.75, 2.95, 0), 32 }, { 0.6, VC(2898.2, 3.1, 6.6), VC(2897.75, 2.95, 0), 32 }, { 0.62, VC(2900.2, 3.9, 16.4), VC(2900.2, 3.1, 0), 40, cut = true }, { 1.1, VC(2900.2, 3.8, 15.2), VC(2900.2, 3.1, 0), 40 } },
	actors = {
		{ who = "Nell", at = { 2897.75, 0, -0.4, 8 }, seat = 0, pose = withC(FLOORC, { RS = { 60, 10 }, RE = 110 }), face = "neutral", hide = { 0.22 }, look = { 0, 2 },
			reach = { { "R", -1, 9, function(t, api) return cutC(api.head(1), t, api).Position end } } },
		{ who = "NellFringe", at = { 2897.75, 0, -0.4, 8 }, seat = 0, pose = withC(FLOORC, { RS = { 60, 10 }, RE = 110 }), face = "neutral", hide = { -9, 0.22 }, look = { 0, 2 },
			keys = { { 0.42, face = "shocked", part = { RS = { 40, 20 }, RE = 70, N = { -4 } }, dur = 0.24, look = { 0, -4 } }, { 0.72, part = { LS = { 72, -16 }, LE = 124 }, dur = 0.26, look = { 18, 0 } } },
			reach = { { "R", -1, 9, function(t, api) return cutC(api.head(2), t, api).Position end } } },
		{ who = "Tavi", at = { 2902.1, 0, -0.4, -8 }, seat = 0, pose = withC(FLOORC, { LS = { 50, 10 }, LE = 70 }), face = "worried", hold = { R = "PhoneT101" }, look = { -14, 2 },
			keys = { { 0.6, face = "smile" }, { 0.86, face = "happy" } }, reach = { { "L", -1, 9, function(t, api) return cardC(t, api) end } } },
	},
	fx = function(folder, models, api)
		local home = homesC(api, folder, 21.25, "DECEMBER", 2)
		local bits, r = {}, Random.new(40)
		for i = 1, 11 do bits[i] = { p = pieceC(folder, VC(0.03, r:NextNumber(0.08, 0.16), 0.02), rgbC(110, 58, 42)), x = r:NextNumber(-0.42, 0.42), d = r:NextNumber(0, 0.1), s = r:NextNumber(-5, 5) } end
		local phone = api.prop("PhoneN101")
		phone:PivotTo(screenAtC(VC(2898.9, 0.62, 2.3), VC(-0.35, 0.5, -1)))
		local snip, card = api.prop("Scissors101"), api.prop("Card99")
		return function(t)
			home(t)
			require(api.set("101_Porch").Moves).show("Cushion", false)
			local a = if t < 0.05 then 0.35 elseif t < 0.13 then 0.35 * (1 - (t - 0.05) / 0.08) else 0.2 * api.ease(t, 0.3, 0.45)
			snip.HalfA.Weld.C0 = snip.HalfA:GetAttribute("Shut") * AC(0, 0, a)
			snip.HalfB.Weld.C0 = snip.HalfB:GetAttribute("Shut") * AC(0, 0, -a)
			local head = api.head(if t < 0.22 then 1 else 2)
			snip:PivotTo(cutC(head, t, api))
			card:PivotTo(standC(cardC(t, api), VC(0.1, 0.1, -1), VC(-0.1, 1, 0)))
			for _, b in bits do
				local k = t - 0.1 - b.d
				b.p.Transparency = if k > 0 and k < 0.6 then 0 else 1
				b.p.CFrame = CFC(head * VC(b.x, 0.2, -0.78)) * CFC(b.s * 0.05 * k, -9 * math.max(0, k) ^ 2 - 1.5 * k, 0.5 * k) * AC(0, 0, b.s * k * 1.6)
			end
		end
	end }
-- a silent dance. Creak. Dark. And on.
scene[41] = { look = "cosy", len = 1.6, sets = { "101_NellRoom", "101_Wall", "101_Porch" },
	tone = function(t) return if t >= 0.45 and t < 1.4 then { bright = -0.07, tint = rgbC(150, 170, 255), contrast = 0.1 } else nil end,
	cam = { { 0, VC(2895.4, 6.4, 17), VC(2899.4, 3.9, 0), 42 }, { 0.43, VC(2899.6, 5.2, 18.6), VC(2900, 3.9, 0), 42, ease = "out" }, { 1.4, VC(2900, 5, 16.6), VC(2900, 3.9, 0), 42 }, { 1.6, VC(2900.6, 5.2, 17), VC(2900.1, 4.1, 0), 43 } },
	actors = {
		{ who = "NellFringe", at = { 2897.6, 0, 0.6, 16 }, pose = { RS = { 156, 10 }, RW = -84, LS = { 130, 40 }, RE = 20, LE = 50, N = { -8 } }, face = "happy", hold = { R = "PhoneN101" },
			keys = { { 0.3, pose = { RS = { 50, -26 }, RE = 120, LS = { 50, -26 }, LE = 120, W = { 4 }, N = { 4 }, y = -0.5 }, dur = 0.16, face = "shocked" }, { 0.75, look = { 50, 0 } }, { 1.05, look = { -40, 0 } }, { 1.38, pose = { RS = { 158, 8 }, RW = -84, LS = { 150, 34 }, RE = 16, LE = 30, N = { -10 } }, dur = 0.16, face = "happy", look = false } },
			act = { { "dance", -1, 0.34, 1.3, 1.7 }, { "dance", 1.4, 2, 1.3, 1.7 } } },
		{ who = "Tavi", at = { 2902.4, 0, 0.6, -16 }, pose = { LS = { 155, 20 }, RS = { 148, 12 }, RW = -84, RE = 24, LE = 20, N = { -8 } }, face = "happy", hold = { R = "PhoneT101" },
			keys = { { 0.28, pose = { RS = { 50, -26 }, RE = 120, LS = { 50, -26 }, LE = 120, W = { 4 }, N = { 4 }, y = -0.5 }, dur = 0.16, face = "shocked", look = { 55, 0 } }, { 0.95, look = { -10, 0 } }, { 1.38, pose = { RS = { 150, 14 }, RW = -84, LS = { 165, 12 }, RE = 24, LE = 16, N = { -10 } }, dur = 0.16, face = "happy", look = false } },
			act = { { "dance", -1, 0.32, 1.3, 1.7 }, { "dance", 1.4, 2, 1.3, 1.7 } } },
	},
	fx = function(folder, models, api)
		local home, m = homesC(api, folder, 23.6, "DECEMBER", 11)
		local key, lamps = keyC(models), lampsC(api)
		local full, glows = key.Brightness, {}
		for i = 1, 2 do glows[i] = api.fx("glow", { at = function() return api.held(i, "R").Screen.Position end, face = function() return api.head(i).Position end, on = function(t) return if t >= 0.45 and t < 1.4 then 0.8 else 0 end, size = 1.4 }, Instance.new("Folder", folder)) end
		return function(t)
			home(t)
			local on = t < 0.45 or t >= 1.4
			m.show("Cushion", false)
			m.light("Lanterns", on)
			lamps(on)
			key.Brightness = if on then full else full * 0.3
			for _, g in glows do g(t) end
		end
	end }
-- caught: he dives for the book, the phone slides on to his father's shoe
scene[42] = { look = "cosy", len = 2.8, sets = { "101_Wall", "101_Porch" },
	cam = { { 0, VC(2908, 4.4, 17), VC(2909.8, 3.6, 1.5), 50 }, { 0.5, VC(2908.4, 4.2, 16.2), VC(2909.8, 3.4, 1.5), 50 }, { 1.1, VC(2911.6, 2.3, 12.4), VC(2910.1, 1.8, 3.4), 46 }, { 1.5, VC(2912.1, 1.9, 11), VC(2910.9, 1.2, 3.6), 44 }, { 2.2, VC(2910.7, 2, 8.6), VC(2911.75, 0.9, 3.5), 38 }, { 2.8, VC(2910.5, 2.1, 7.6), VC(2911.75, 0.9, 3.5), 36 } },
	actors = {
		{ who = "Tavi", at = { 2906.9, 0, 3, 24 }, pose = { RS = { 150, 16 }, LS = { 140, 30 }, RE = 30, LE = 40, N = { -6 } }, face = "happy",
			keys = { { 0.14, pose = { RS = { 62, -10 }, RE = 110, LS = { 50, 30 }, LE = 90, W = { -8 }, N = { -6 }, y = -0.3 }, dur = 0.2, face = "shocked", look = { 40, -4 } }, { 0.5, pose = "idle", dur = 0.2, look = VC(2910, 1, 6) }, { 0.84, pose = DIVEC, seat = 0, dur = 0.3, look = false }, { 1.5, part = { N = { -64, -18 } }, face = "worried" }, { 2.2, face = "shocked" } },
			moves = { { 0.46, 0.84, { 2907.5, 0, 3.1, 70 }, gait = "run" }, { 0.84, 1.14, { 2908.2, 0, 3.3, 64 }, hop = 1.3, ease = "linear" } },
			act = { { "dance", -1, 0.16, 1, 1.7 } } },
		{ who = "Father101", at = { 2914.6, 0, 0.7, -80 }, pose = { RS = { 10, 10 }, LS = { 90, 10 }, RE = 20, LE = 20, W = { 6 } }, face = "shocked", look = VC(2907.8, 3.8, 3.8),
			keys = { { 0.35, pose = { RS = { -18, 46, 30 }, LS = { -18, 46, -30 }, RE = 96, LE = 96 }, dur = 0.5, face = "stern" }, { 1.3, look = VC(2910, 0.5, 3.4) }, { 2.1, look = VC(2912.3, 0.3, 3.5) } },
			moves = { { 0.02, 0.8, { 2912.7, 0, 2.3, -46 }, gait = "walk" } } },
	},
	fx = function(folder, models, api)
		local night, m = porchC(api)
		local phone = api.prop("PhoneT101")
		local screen = api.screen(phone.Screen, "call", { who = "Nell", faces = { { 0, "happy" }, { 0.5, "smile" }, { 1.5, "shocked" } }, start = 5400, self = false })
		local thud = api.fx("puff", { at = VC(2910.6, 0.2, 3.6), when = 1.13, size = 1.5 })
		local book = api.set("101_Porch").TextbookOpen
		return function(t)
			night(t) screen(t) thud(t)
			m.door(api.spring(t, -0.12, 0.5))
			local fall = math.clamp((t - 1.12) / 0.3, 0, 1) ^ 2
			local place = CFC(2910.1, 0.02, 6.1)
			book:PivotTo(place * AC(-fall * piC / 2, 0, 0) * CFC(2908.3, 2.7, 1.1):ToObjectSpace(m.home[book]))
			local hand = api.hand(1, "R") * CFC(0, -0.06, 0)
			local from, land, stop = hand.Position, VC(2910.9, 0.12, 3.8), VC(2911.8, 0.12, 3.55)
			if t < 1 then phone:PivotTo(hand) return end
			local u, v = math.clamp((t - 1) / 0.28, 0, 1), 1 - (1 - math.clamp((t - 1.28) / 0.85, 0, 1)) ^ 2
			local p = from:Lerp(land, u) + VC(0, 1.2 * u * (1 - u), 0)
			if t > 1.28 then p = land:Lerp(stop, v) end
			local flat = standC(p, VC(0, 1, 0), VC(math.sin(v * 9 + 0.3), 0, -math.cos(v * 9 + 0.3))) -- face up, turning as it slides
			flat = flat * CFC(0, -0.02, 0.9)
			local lean = screenAtC(VC(2911.85, 0.5, 3.6), VC(-0.15, 0.62, 1), VC(0.1, 1, -0.5))
			phone:PivotTo(if t < 1.28 then hand:Lerp(flat, u) else flat:Lerp(lean, api.ease(t, 1.95, 2.18)))
		end
	end }
-- far too close
scene[43] = { look = "cosy", len = 2.2, sets = { "101_Wall", "101_Porch" },
	cam = { { 0, VC(2910.9, 4, 10), VC(2911.5, 3.9, 3), 36 }, { 0.5, VC(2910.7, 4, 9.1), VC(2911.2, 3.9, 3), 35 }, { 1.38, VC(2910.6, 4, 8.8), VC(2911.15, 3.9, 3), 35 }, { 1.6, VC(2909.6, 4, 13.8), VC(2909.9, 3.1, 3), 43 }, { 2.2, VC(2909.5, 4, 13.3), VC(2909.8, 3.1, 3), 43 } },
	actors = {
		{ who = "Father101", at = { 2912.1, 0, 3, -36 }, talk = true, pose = { RS = { 60, -4 }, RE = 60, LS = { -6, 8 }, LE = 16, N = { 0 } }, face = "neutral", look = VC(2910.7, 3.9, 4.3),
			keys = { { 0.08, part = { W = { 20 }, N = { -12 } }, dur = 0.5, soft = true }, { 0.3, face = "stern" }, { 1.34, part = { W = { 4 }, N = { 2 } }, look = VC(2909, 2.9, 5), dur = 0.35 } },
			reach = { { "R", -1, 9, function(t, api) return VC(2910.75, 2.95 - 0.9 * api.ease(t, 1.3, 1.65), 4.1) end } } },
		{ who = "Tavi", at = { 2908.5, 0, 4.6, 24 }, seat = 0, pose = { base = "sit", RH = { 110, 8 }, LH = { 96, 10 }, RK = 90, LK = 40, RS = { -30, 20 }, LS = { -30, 20 }, RE = 20, LE = 20, W = { -14 }, N = { -6 } }, face = "worried", look = { 24, -14 },
			keys = { { 1.5, face = "shy", part = { RS = { 66, -16 }, RE = 130, W = { 0 }, N = { 6 } }, dur = 0.26 }, { 1.95, part = { RS = { 30, 0 }, RE = 90 }, face = "smile" } },
			reach = { { "R", 1.7, 1.92, function(t, api) return api.head(2) * VC(0.74, -0.2, -0.85) end, over = 0.22 } }, act = { { "nod", 1.9, 2.5, 1, 1.4 } } },
	},
	fx = function(folder, models, api)
		local night, m = porchC(api)
		local phone = api.prop("PhoneT101")
		local screen = api.screen(phone.Screen, "call", { who = "Nell", faces = { { 0, "shocked" }, { 0.75, "shy" } }, start = 5402, self = false })
		local glow = api.fx("glow", { at = function() return phone.Screen.Position end, face = function() return api.head(1).Position end, power = 0.8 })
		return function(t)
			night(t) m.door(1)
			phone:PivotTo(screenAtC(VC(2910.65, 3.7 + 0.03 * math.sin(t * 2.3) - 0.9 * api.ease(t, 1.3, 1.65), 4.15), VC(0.45, 0.02, 1)))
			screen(t) glow(t)
		end
	end }
-- almost a yes
scene[44] = { look = "cosy", len = 2.7, sets = { "101_Wall", "101_Porch" },
	cam = { { 0, VC(2907.9, 3.9, 14.6), VC(2910.3, 3.3, 2), 42 }, { 1.02, VC(2908, 3.8, 13.8), VC(2910.3, 3.3, 2), 42 }, { 1.04, VC(2909.2, 2.9, 10.4), VC(2909.05, 2.75, 3), 36, cut = true }, { 2.08, VC(2909.2, 2.9, 9.8), VC(2909.05, 2.75, 3), 36 }, { 2.22, VC(2909.35, 2.9, 9.2), VC(2909.15, 2.85, 3), 37, ease = "out" }, { 2.7, VC(2909.35, 2.9, 9), VC(2909.15, 2.85, 3), 37 } },
	actors = {
		{ who = "Tavi", at = { 2908.5, 0, 2.9, 24 }, seat = 0, pose = { base = "sit", RH = { 110, 12 }, LH = { 110, 12 }, RK = 90, LK = 90, RS = { 46, -10 }, RE = 70, LS = { 46, -10 }, LE = 70, N = { 4 } }, face = "worried", look = { 44, -6 },
			keys = { { 1.0, face = "shocked", look = VC(2909.6, 2.7, 4.3), dur = 0.2 }, { 2.1, face = "happy", part = { W = { -5 }, N = { -8 }, RS = { 70, 30 }, RE = 130 }, dur = 0.22, look = { 6, -8 } } },
			reach = { { "L", -1, 9, VC(2909.85, 1.86, 3.95) } },
			act = { { "shiver", 2.14, 3, 1.5 } } },
		{ who = "Father101", at = { 2911.9, 0, 2.2, 110 }, pose = { RS = { -24, 0, 30 }, LS = { -24, 0, -30 }, RE = 60, LE = 60, W = { -4 } }, armsFree = true, face = "proud",
			keys = { { 0.1, look = { 40, 4 } }, { 0.45, look = false } }, moves = { { 0.02, 0.78, { 2915.2, 0, 0.6, 105 }, gait = "walk", stride = 0.8 } }, hide = { 0.92 } },
	},
	fx = function(folder, models, api)
		local night, m = porchC(api)
		local phone = api.prop("PhoneT101")
		local screen = api.screen(phone.Screen, "call", { who = "Nell", faces = { { 0, "shocked" }, { 2.12, "happy" } }, talk = { { 2.14, 3 } }, start = 5410, self = false })
		local glow = api.fx("glow", { at = function() return phone.Screen.Position end, face = function() return api.head(1).Position end, power = 0.8 })
		return function(t)
			night(t) screen(t) glow(t)
			m.door(1 - api.ease(t, 0.62, 0.92))
			local k = if t > 2.14 then 0.03 else 0
			phone:PivotTo(screenAtC(VC(2909.9 + k * math.sin(t * 61), 2.72 + k * math.sin(t * 47), 4), VC(-0.4, 0.02, 1)))
		end
	end }
-- against the stream
scene[45] = { look = "starry", len = 2.4, sets = { "101_Street" }, lamp = 1.3, shake = 1.6,
	cam = { { 0, VC(2100.1, 4.7, -10), VC(2099.75, 5.1, -22), 47 }, { 2.4, VC(2099.6, 4.4, 9.6), VC(2099.8, 5.1, -2), 47, ease = "linear" } },
	actors = {
		{ who = "NellWinter", at = { 2100.6, 0, -21.5, 0 }, pose = { RS = { 152, 2 }, RE = 22, RW = -80 }, face = "happy", hold = { R = { "PhoneN101", grip = CFC(0, -0.16, 0) * AC(0, 0, piC) } },
			moves = { { -0.6, 0.9, { 2100, 0, -13.6, 0 }, gait = "run" }, { 0.9, 2.6, { 2100.6, 0, 0, 0 }, gait = "run" } },
			keys = { { 0.5, face = "smile", look = { -16, -14 } }, { 1.1, look = false, face = "happy" }, { 1.8, look = { -14, -12 } } } },
		{ who = "Extra1", at = { 2097.2, 0, -13, 180 }, pose = "up", moves = { { -1, 2.6, { 2097.5, 0, -28, 180 }, gait = "walk" } }, armsFree = true },
		{ who = "Extra2", at = { 2104, 0, -10, 180 }, pose = { RS = { 130, 20 }, RE = 20, LS = { 10, 6 } }, hold = { R = "Sparkler101" }, moves = { { -1, 2.6, { 2103.7, 0, -24, 180 }, gait = "run" } } },
		{ who = "Extra5", at = { 2096.9, 0, 0, 180 }, moves = { { -1, 2.6, { 2097.4, 0, -18, 180 }, gait = "run" } } },
		{ who = "Extra4", at = { 2104, 0, 4, 180 }, pose = "up", armsFree = true, moves = { { -1, 2.6, { 2103.6, 0, -13, 180 }, gait = "run" } } },
		{ who = "Extra8", at = { 2095.9, 0, -23, 40 }, pose = { RS = { 120, 30 }, RE = 30, LS = { 60, -14 }, LE = 90 }, face = "happy", hold = { R = "Sparkler101" }, look = "cam", act = { { "sway", -1, 9, 1.4, 1.6 } } },
		{ who = "Extra3", at = { 2104.9, 0, -18, -40 }, pose = "clap", face = "smile", look = "cam", act = { { "clap", -1, 9 } } },
		{ who = "Extra6", at = { 2095.7, 0, -7.5, 50 }, pose = "clap", face = "happy", look = "cam", act = { { "clap", -1, 9 } } },
		{ who = "Extra7", at = { 2104.8, 0, -5, -45 }, pose = "up", face = "happy", look = "cam", act = { { "sway", -1, 9, 1.5, 2 } } },
	},
	fx = function(folder, models, api)
		local set = api.set("101_Street")
		local all = { api.screen(api.held(1, "R").Screen, "call", { who = "Tavi", place = "beach", faces = { { 0, "shocked" }, { 0.7, "happy" } }, start = 3600 * 2, self = false }) }
		for _, i in { 2, 3, 5, 6, 7, 9 } do table.insert(all, hatC(api, i)) end
		for _, i in { 3, 6 } do table.insert(all, api.fx("sparks", { at = function() return api.held(i, "R").Tip.Position end, size = 0.9, count = 40, power = 0.4 }, Instance.new("Folder", folder))) end
		table.insert(all, api.fx("confetti", { at = VC(2100.4, 11, -6), floor = 0.05, up = 0, spread = VC(12, 9, 34), when = -1.5, count = 110, length = 3 }))
		return function(t)
			hereC(api, set.NewYear) hereC(api, set.Umbrellas, VC(0, -200, 0))
			for _, f in all do f(t) end
		end
	end }
-- out of the door, and the whole town for him
scene[46] = { look = "starry", len = 1.7, sets = { "101_NellRoof" }, shake = 1.2,
	cam = { { 0, VC(2303.2, 4.7, -6), VC(2304.5, 4.3, 4), 46 }, { 0.3, VC(2302.4, 4.7, -6.3), VC(2303.9, 4.4, 2), 46, ease = "linear" }, { 0.68, VC(2299.6, 4.7, -6.7), VC(2300.6, 4.6, -0.6), 48 }, { 0.84, VC(2296.4, 5, -4), VC(2300.2, 4.8, -0.8), 48, ease = "in" }, { 1, VC(2296.4, 5.4, 0.4), VC(2300.4, 5, -2), 52, ease = "linear" }, { 1.24, VC(2299.3, 5.2, 7), VC(2300.5, 5.4, -14), 52, ease = "out" }, { 1.7, VC(2299.8, 5.3, 8), VC(2300.6, 5.9, -14), 53 } },
	actors = { { who = "NellWinter", at = { 2304.7, 0, 6.4, 180 }, pose = { RS = { 50, -4 }, RE = 50, RW = -10, LS = { 90, 10 }, LE = 10, W = { 10 } }, face = "happy", hold = { R = "PhoneN101" },
		keys = { { 0.2, part = { LS = { 20, 40 }, LE = 50, W = { 2 } }, dur = 0.4 }, { 0.45, face = "smile" }, { 0.66, part = { RS = { 112, -2 }, RE = 14, RW = -36, LS = { 6, 8 }, LE = 14, W = { -4 } }, dur = 0.34, look = VC(2303, 7, -30), face = "happy" } },
		moves = { { -0.1, 0.3, { 2304.5, 0, 2.4, 186 }, gait = "run" }, { 0.3, 0.74, { 2300, 0, -0.8, 184 }, gait = "run" } } } },
	fx = function(folder, models, api)
		local set = api.set("101_NellRoof")
		local phone = api.held(1, "R")
		local screen = api.screen(phone.Screen, "call", { who = "Tavi", place = "beach", faces = { { 0, "smile" }, { 0.7, "shocked" } }, start = 7260, self = false })
		local weld = phone.Grip:FindFirstChildOfClass("Weld")
		local stars = api.fx("stars", { from = VC(2262, 22, -90), to = VC(2338, 70, -90), count = 50 })
		return function(t)
			screen(t) stars(t)
			weld.C0 = CFC(0, -0.16, 0) * AC(0, 0, piC * api.ease(t, 0.68, 0.98))
			api.move(set.RoofDoor, set.RoofDoor:GetAttribute("Here") * AC(0, math.rad(82 * api.spring(t, 0.04, 0.5)), 0))
		end
	end }
-- down the steps, over the sand, on to the bench: the sea
scene[47] = { look = "starry", len = 2.2, sets = { "101_Wall", "101_Porch" }, shake = 1.3, lamp = 0.3,
	cam = { { 0, VC(2914.6, 0.8, -21), VC(2915.9, 2.6, -7), 44 }, { 0.72, VC(2914.4, -0.4, -24), VC(2915.9, 0.4, -13), 46, ease = "linear" }, { 0.74, VC(2915.8, 2.4, -6), VC(2915.6, -0.9, -19), 46, cut = true }, { 1.35, VC(2914.8, 2, -10), VC(2914, 0.9, -24), 50, ease = "linear" }, { 2.2, VC(2913.4, 1.2, -12), VC(2913.2, 2, -28), 58, ease = "out" } },
	actors = { { who = "Tavi", at = { 2916, 0, -5.4, 180 }, pose = { RS = { 50, 0 }, RE = 60, RW = -20, LS = { 10, 10 } }, face = "happy", hold = { R = "PhoneT101" },
		keys = { { 0.1, look = VC(2912, -2, -40) }, { 0.95, look = false }, { 1.34, pose = { RS = { 156, 8 }, RE = 10, RW = -76, LS = { 30, 40 }, LE = 20, N = { -12 }, W = { -4 } }, dur = 0.5 } },
		moves = { { -0.15, 0.74, { 2916, -3, -13.8 }, gait = "run" }, { 0.74, 1.24, { 2915.6, -3, -21.4 }, gait = "run" }, { 1.24, 1.54, { 2913.3, -1.5, -24.1, 180 }, hop = 2, ease = "linear" } } } },
	fx = function(folder, models, api)
		local night, m = porchC(api)
		local phone = api.held(1, "R")
		local screen = api.screen(phone.Screen, "call", { who = "NellWinter", place = "roof", face = "happy", start = 7300, self = false })
		local glow = api.fx("glow", { at = function() return phone.Screen.Position end, power = 0.35, size = 1.2 })
		return function(t) night(t) m.door(1) screen(t) glow(t) end
	end }
-- a breath before midnight
scene[48] = { look = "starry", len = 3.3, sets = { "101_Skies" }, shake = 0.15,
	cam = { { 0, VC(3699.7, 8, 32), VC(3699.7, 9, 0), 50 }, { 2.7, VC(3699.7, 8, 30.4), VC(3699.7, 8.9, 0), 50 } },
	actors = {
		{ who = "NellWinter", at = { 3694.9, 0, 0.25, 180 }, seat = 1.5, still = true, pose = BENCHC, face = "smile", hold = { R = "PhoneN101" },
			keys = { { 0.5, look = { -36, -4 } }, { 1.15, look = false }, { 1.5, part = { N = { -8, 0, -4 } }, soft = true, dur = 0.8 } } },
		{ who = "Tavi", at = { 3704.3, 0, 0.25, 180 }, seat = 1.5, still = true, pose = BENCHLC, face = "smile", hold = { L = "PhoneT101" },
			keys = { { 0.2, part = { RS = { 66, -16 }, RE = 130 }, dur = 0.4 }, { 0.75, part = { RS = { 22, 2 }, RE = 52 }, dur = 0.4 }, { 1, look = { 34, 2 } }, { 1.7, look = false, part = { N = { -8, 0, 4 } }, soft = true, dur = 0.8 } } },
	},
	fx = function(folder, models, api)
		local set = api.set("101_Skies")
		local potato = api.prop("Potato101")
		potato:PivotTo(CFC(3697.45, 1.5, 0.25))
		local sea = api.fx("sea", { y = -2.9, z0 = -16, z1 = -150, x0 = 3660, x1 = 3740, eyeZ = 31 })
		local all = {}
		for i, side in { "R", "L" } do
			local s = api.held(i, side).Screen
			table.insert(all, api.screen(s, "call", if i == 1 then { who = "Tavi", place = "beach", self = false, start = 10790 } else { who = "NellWinter", place = "roof", self = false, start = 10790 }))
			table.insert(all, api.fx("glow", { at = function() return s.Position end, face = function() return api.head(i).Position end, power = 0.35, size = 1.5 }, Instance.new("Folder", folder)))
		end
		local clocks = {}
		for _, q in { { set.Left.ClockLeft, { 1.485, 1.89, 2.295, 2.7 } }, { set.Right.ClockRight, { 1.62, 1.98, 2.34, 2.7 } } } do table.insert(clocks, { q[1].HourHand, q[1].MinuteHand, q[2] }) end
		return function(t)
			sea(math.min(t, 2.7) + 5)
			for _, f in all do f(t) end
			for _, c in clocks do
				local left = 4 -- steps before twelve
				for _, at in c[3] do left -= api.spring(t, at, 0.16) end
				local a = math.rad(left * 6)
				c[2]:PivotTo(api.home(c[2]) * AC(0, 0, a)) -- not api.turn: these are parts whose pivot is not their middle
				c[1]:PivotTo(api.home(c[1]) * AC(0, 0, a / 12))
			end
		end
	end }
-- the same second, in both places
scene[49] = { look = "starry", len = 2.2, sets = { "101_Skies" }, lamp = 0.5,
	cam = { { 0, VC(3699.6, 3.6, -27), VC(3699.6, 7.6, 0), 50 }, { 1.02, VC(3699.6, 4.8, -28.5), VC(3699.6, 9.4, 0), 50 }, { 1.04, VC(3704.5, 4, -7.6), VC(3704.3, 4.5, 0), 42, cut = true }, { 1.6, VC(3704.5, 4, -7.1), VC(3704.3, 4.6, 0), 42 }, { 1.62, VC(3694.7, 4, -7.6), VC(3694.9, 4.5, 0), 42, cut = true }, { 2.2, VC(3694.7, 4, -7.1), VC(3694.9, 4.6, 0), 42 } },
	actors = {
		{ who = "NellWinter", at = { 3694.9, 0, 0.25, 180 }, seat = 1.5, pose = withC(BENCHC, { N = { -8 } }), face = "shocked", hold = { R = "PhoneN101" }, look = VC(3698, 14, -40),
			keys = { { 0.1, part = { W = { -5 }, LS = { 46, -20 }, LE = 126 }, dur = 0.4 }, { 0.5, face = "smile" }, { 1.5, look = VC(3696, 9, -30) }, { 1.95, face = "happy" } } },
		{ who = "Tavi", at = { 3704.3, 0, 0.25, 180 }, seat = 1.5, pose = withC(BENCHLC, { N = { -8 } }), face = "shocked", hold = { L = "PhoneT101" }, look = VC(3702, 14, -40),
			keys = { { 0.14, part = { W = { -5 } }, dur = 0.4 }, { 1.2, face = "smile" }, { 1.36, look = VC(3703.5, 3.4, -4), dur = 0.3 } } },
	},
	fx = function(folder, models, api)
		local set = api.set("101_Skies")
		local potato = api.prop("Potato101")
		potato:PivotTo(CFC(3697.45, 1.5, 0.25))
		local clocks = { set.Left.ClockLeft, set.Right.ClockRight }
		local all = {}
		for i, q in { { VC(3688, 37, 90), GOLDC, BLUEC, 0, 19, VC(3694, 9, -9) }, { VC(3711.5, 38, 90), GOLDC, ROSEC, 0, 19, VC(3705, 9, -9) }, { VC(3700, 55, 96), ROSEC, GOLDC, 1.1, 17, VC(3700, 9, -10) } } do
			table.insert(all, api.fx("firework", { at = q[1], color = q[2], color2 = q[3], when = q[4], size = q[5], light = q[6], power = 0.55, seed = i, rise = 0.8, stars = 76 }, Instance.new("Folder", folder)))
		end
		for i, side in { "R", "L" } do
			local s = api.held(i, side).Screen
			table.insert(all, api.screen(s, "call", if i == 1 then { who = "Tavi", place = "beach", self = false } else { who = "NellWinter", place = "roof", self = false }))
		end
		return function(t)
			for _, f in all do f(t) end
			local close = t >= 1.03
			for _, c in clocks do api.show(c, not close) end
		end
	end }
-- he looks at her, not at the sky
scene[50] = { look = "starry", len = 2.6, sets = { "101_Wall", "101_Porch" }, shake = 0.7, lamp = 0.5,
	cam = { { 0, VC(2916.3, 1, -30), VC(2913, 1.3, -24.2), 32 }, { 2.6, VC(2915.7, 1, -29.4), VC(2913, 1.35, -24.2), 30, ease = "linear" } },
	actors = { { who = "Tavi", at = { 2913, -3, -24.2, 164 }, seat = 1.5, talk = true, pose = BENCHLC, face = "smile", hold = { L = "PhoneT101" }, look = VC(2914.9, 0.75, -27.8),
		keys = { { 1.25, face = "shy", part = { N = { 2, 0, 5 } }, soft = true, dur = 0.6 }, { 1.75, face = "smile" } },
		reach = { { "L", -1, 9, VC(2913.9, -0.95, -26.1) } } } },
	fx = function(folder, models, api)
		local night = porchC(api)
		local s = api.held(1, "L").Screen
		local all = { night, api.screen(s, "call", { who = "NellWinter", place = "roof", self = false }), api.fx("glow", { at = function() return s.Position end, face = function() return api.head(1).Position end, power = 0.35 }),
			flashC(folder, VC(2914, 7, -33), { { -0.5, ROSEC, 0.8 }, { 0.3, GOLDC, 1.2 }, { 1.05, BLUEC, 0.8 }, { 1.6, ROSEC, 1.1 } }, 0.3) }
		for k, q in { { 0.3, rgbC(255, 130, 10), rgbC(255, 30, 90), 0.09, 0.08 }, { 1.05, rgbC(0, 170, 200), rgbC(40, 80, 255), -0.09, 0.07 }, { 1.6, rgbC(255, 20, 90), rgbC(255, 130, 10), 0.07, 0.09 }, { -0.6, rgbC(50, 90, 255), rgbC(140, 40, 255), -0.07, 0.08 } } do
			for _, x in { -0.23, 0.23 } do
				local lens = Instance.new("Folder", folder)
				local burst = api.fx("firework", { at = function() return (api.head(1) * CFC(x + q[4], q[5], -0.76)).Position end, color = q[2], color2 = q[3], when = q[1], size = 0.17, rise = 0.01, stars = 22, glitter = 0, seed = k, bright = 1.3 }, lens)
				local lines = {}
				for _, b in lens:GetChildren() do
					if b:IsA("Beam") then
						if b.Texture ~= "" then b.Parent = nil else b.LightEmission = 0.15 table.insert(lines, b) end -- without its glow, which would hide his eyes
					end
				end
				table.insert(all, function(t) burst(t) for _, b in lines do if b.Enabled then b.Width0 *= 2 b.Width1 *= 2 end end end)
			end
		end
		return allC(all)
	end }
-- and she sees him
scene[51] = { look = "starry", len = 2.7, sets = { "101_NellRoof" }, shake = 0.7, lamp = 0.5,
	cam = { { 0, VC(2300.5, 4.1, -9.2), VC(2299.6, 4.4, -2.9), 31 }, { 2.7, VC(2300.3, 4.1, -8.4), VC(2299.6, 4.45, -2.9), 29, ease = "linear" } },
	actors = { { who = "NellWinter", at = { 2299.6, 0, -2.9, 180 }, seat = 1.5, talk = true, pose = BENCHC, face = "smile", hold = { R = "PhoneN101" }, look = VC(2300.2, 3.75, -7),
		keys = { { 1.2, face = "shy", part = { N = { 0, 0, -2 }, LS = { 46, -20 }, LE = 118 }, soft = true, dur = 0.6 }, { 1.7, face = "smile" } },
		reach = { { "R", -1, 9, VC(2300.2, 2.35, -4.9) } } } },
	fx = function(folder, models, api)
		local s = api.held(1, "R").Screen
		return allC({ api.screen(s, "call", { who = "Tavi", place = "beach", self = false }), api.fx("glow", { at = function() return s.Position end, face = function() return api.head(1).Position end, power = 0.35 }),
			flashC(folder, VC(2302.5, 10, -11), { { -0.4, GOLDC, 0.8 }, { 0.3, MINTC, 1 }, { 1, GOLDC, 1.1 }, { 1.6, VIOLETC, 1.2 }, { 2.2, ROSEC, 1 } }, 0.3),
			api.fx("firework", { at = VC(2291, 30, 74), color = GOLDC, color2 = ROSEC, when = 0.3, size = 10, rise = 0.6 }, Instance.new("Folder", folder)),
			api.fx("firework", { at = VC(2285, 25, 70), color = VIOLETC, color2 = BLUEC, when = 1.6, size = 9, rise = 0.6, seed = 3 }, Instance.new("Folder", folder)) })
	end }
-- one bench, one sky
scene[52] = { look = "starry", len = 3, sets = { "101_Skies" }, shake = 0.5,
	cam = { { 0, VC(3699.6, 6.9, 22), VC(3699.6, 8.6, 0), 44 }, { 3, VC(3699.6, 7.8, 25.5), VC(3699.6, 10.4, 0), 54 } },
	actors = {
		{ who = "NellWinter", at = { 3696.9, 0, 0.25, 180 }, seat = 1.5, pose = withC(BENCHC, { N = { -10 } }), face = "happy", hold = { R = "PhoneN101" },
			keys = { { 0.9, part = { N = { -4, 0, 6 }, W = { 0, 0, 3 } }, soft = true, dur = 0.9 }, { 1.7, look = { -38, 4 } } } },
		{ who = "Tavi", at = { 3702.3, 0, 0.25, 180 }, seat = 1.5, pose = withC(BENCHLC, { N = { -10 } }), face = "happy", hold = { L = "PhoneT101" },
			keys = { { 1, part = { N = { -4, 0, -6 }, W = { 0, 0, -3 } }, soft = true, dur = 0.9 }, { 1.85, look = { 38, 4 } } } },
	},
	fx = function(folder, models, api)
		local set = api.set("101_Skies")
		local potato = api.prop("Potato101")
		potato:PivotTo(CFC(3699.45, 1.5, 0.25))
		local eye = VC(3699.6, 7.5, 24)
		local finale, sea = api.fx("finale", { eye = eye, seam = 3700, power = 0.55 }, Instance.new("Folder", folder)), api.fx("sea", { y = -2.9, z0 = -16, z1 = -150, x0 = 3660, x1 = 3740, eyeZ = 24 }, Instance.new("Folder", folder))
		local all = {}
		for i, side in { "R", "L" } do
			local s = api.held(i, side).Screen
			table.insert(all, api.screen(s, "call", if i == 1 then { who = "Tavi", place = "beach", self = false, face = "happy" } else { who = "NellWinter", place = "roof", self = false, face = "happy" }))
			table.insert(all, api.fx("glow", { at = function() return s.Position end, face = function() return api.head(i).Position end, power = 0.35, size = 1.6, on = function(t) return 0.6 + 0.6 * api.ease(t, 1.8, 2) end }, Instance.new("Folder", folder)))
		end
		return function(t)
			api.move(set.Left, api.home(set.Left) + VC(2, 0, 0))
			api.move(set.Right, api.home(set.Right) - VC(2, 0, 0))
			finale(t + 2.3) sea(t + 5)
			for _, f in all do f(t) end
		end
	end }
return scene
