-- Episode 101, part B: shots 19 to 37. They grow closer (voice, photo, call, asleep with the call on), then the hard part.
-- Nell lives left of the wall at x 2900 and Tavi right of it, so in the shots with both homes one pose serves both: his is mirB(hers).
local V, CFB, AB, rgbB, radB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, math.rad
local COOLB = { sat = -0.14, tint = rgbB(238, 243, 255) } -- the hard part: a little cooler and calmer
local BOTHB = { "101_NellRoom", "101_Porch", "101_Wall" }

local function withB(a, b) local o = table.clone(a) for k, v in b do o[k] = v end return o end
local function mirB(p) -- the same pose for somebody on the other side of the wall
	local o = table.clone(p)
	for _, k in { "S", "E", "W", "H", "K", "A" } do o["R" .. k], o["L" .. k] = p["L" .. k], p["R" .. k] end
	for _, k in { "RS", "LS", "RH", "LH" } do if type(o[k]) == "table" then o[k] = { o[k][1], o[k][2], -(o[k][3] or 0) } end end
	for _, k in { "N", "W", "B" } do if p[k] then o[k] = { p[k][1], -(p[k][2] or 0), -(p[k][3] or 0) } end end
	return o
end
local function stepB(t, list) -- { { time, value }, ... }, straight lines in between
	local v = list[1][2]
	for i = 2, #list do
		local a, b = list[i - 1], list[i]
		if t >= a[1] then v = a[2] + (b[2] - a[2]) * math.clamp((t - a[1]) / math.max(0.001, b[1] - a[1]), 0, 1) end
	end
	return v
end

-- rooms
local function putB(x, yes) x:PivotTo(if yes then x:GetAttribute("Here") else x:GetAttribute("Here") - V(0, 200, 0)) end
local function nellB(api) -- rain on the window, and the time on her clock
	local s = api.set("101_NellRoom")
	local drops = {}
	for _, d in s.Rain.Glass.Gui:GetDescendants() do if d.Name == "Drop" then table.insert(drops, d) end end
	return function(t, hours)
		for _, d in drops do d.Position = UDim2.fromScale(d:GetAttribute("X"), (d:GetAttribute("Y") + t * d:GetAttribute("Speed")) % 1.3 - 0.15) end
		if hours then
			s.Clock.HourHand:PivotTo(s.Clock.HourHand:GetAttribute("Here") * AB(0, 0, -radB(hours * 30)))
			s.Clock.MinuteHand:PivotTo(s.Clock.MinuteHand:GetAttribute("Here") * AB(0, 0, -radB(hours % 1 * 360)))
		end
	end
end
local function porchB(api, night, both)
	local m = require(api.set("101_Porch").Moves)
	return function(t, hours)
		if night then m.show("Night", true) m.show("Gulls", false) m.light("Lanterns", true) end
		if both then m.show("SeaLeft", false) end
		m.waves(t + 20)
		if hours then m.clock(hours) end
	end, m
end
local function dayB(api, day) -- weeks go by from one call to the next
	for _, n in { "101_NellRoom", "101_Porch" } do api.set(n).Calendar.Page:FindFirstChildWhichIsA("SurfaceGui").Day.Text = day end
end
local function glowB(api, i, side, on, power) -- the phone's light on a face
	return api.fx("glow", { at = function() return api.held(i, side).Screen.Position end, face = function() return api.head(i).Position end, on = on, power = power or 1 })
end
local function lightB(folder, at, color, bright, range)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.Transparency, p.Size, p.Position, p.Parent = true, false, 1, V(0.2, 0.2, 0.2), at, folder
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows, l.Parent = color, bright, range or 14, false, p
	return l
end
local function coralB(api) for _, p in api.set("101_Phone").Case:GetDescendants() do if p:IsA("BasePart") then p.Color = rgbB(255, 122, 100) end end end
local function glassesB(folder, model, api) -- Tavi's glasses in our own hands: f(up, forward, pitch, roll)
	local real = model.MeshPartAccessory.Handle
	local pin = real:FindFirstChildWhichIsA("Attachment")
	local home = model.Head:FindFirstChild(pin.Name).CFrame * pin.CFrame:Inverse()
	local mine = real:Clone()
	for _, d in mine:GetDescendants() do if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then d:Destroy() end end
	mine.Anchored, mine.CanCollide, mine.Parent, real.Transparency = true, false, folder, 1
	local c = home.Position
	return function(up, out, pitch, roll) mine.CFrame = api.head(1) * CFB(c + V(0, up, -out)) * AB(radB(pitch), 0, radB(roll)) * CFB(-c) * home end
end
local function pigB(i, x) -- where the piggy bank is: over the head, then down on the floor
	return function(t, api)
		local u = math.clamp((t - 0.06) / 0.18, 0, 1) ^ 1.6
		return (api.head(i).Position + V(0, 1.45, 0.25)):Lerp(V(x, 1.5, 1.9), u)
	end
end
local function palmB(i, x, side) -- and the two hands on it
	local pig, yaw = pigB(i, x), if i == 1 then 16 else -16
	return function(t, api) return pig(t, api) + AB(0, radB(yaw), 0) * V(side * 0.75, 0.3, 0) end
end
local function eyeB(i, x, y, z) return function(_, api) return api.head(i) * V(x, y, z) end end -- a point in front of somebody's face
local function waveB(i, side) return function(t, api) return api.head(i) * V(side * (1.04 + 0.12 * math.sin(t * 13)), -0.02, -0.5) end end -- waves beside the face, inside the picture
local function spoonB(t) return V(2554.1, 3.3, 1.55) + V(0.15, -0.75, 0) * math.clamp((t - 1.75) / 1.1, 0, 1) end -- father's hand: stopped halfway to his mouth, then it sinks
local litB = { { 1.4, 0 }, { 1.7, 0 }, { 1.78, 1 }, { 2.5, 1 }, { 2.62, 0 }, { 2.95, 0 }, { 3.02, 0.9 }, { 3.3, 0.9 }, { 3.4, 0 } } -- his phone goes dark and lights up

-- poses, all for Nell's side
local WALLB = { base = "sit", RH = { 116, 4 }, LH = { 90, 8 }, RK = 84, LK = 14, RS = { 34, -6 }, RE = 74, LS = { 4, -6 }, LE = 66, N = { 12 }, W = { -4 } } -- back against the wall, phone in both hands
local WAITB = withB(WALLB, { RS = { 30, -8 }, RE = 62, LS = { 24, 0 }, LE = 40, N = { -14, 0, 4 }, W = { -8 } })
local HUGB = withB(WALLB, { RS = { 20, -34 }, RE = 112, LS = { 6, -36 }, LE = 96, N = { 4, 0, 8 }, W = { -8 } })
local CALLB = { base = "sit", RH = { 90, 12 }, LH = { 90, 10 }, RK = 12, LK = 8, LS = { 54, -12 }, LE = 72, RS = { 14, 10 }, RE = 30, N = { 2 }, W = { -2 } } -- phone near the wall, the other hand free
local HELLOB = withB(CALLB, { LS = { 56, -24 }, LE = 84, RS = { 82, -16 }, RE = 110, N = { 0, 0, 6 } })
local OOPSB = withB(CALLB, { LS = { 56, -24 }, LE = 84, RS = { 44, -14 }, RE = 124, N = { 10, -10, 8 }, W = { 2 } })
local SLEEPB = { base = "sit", RH = { 92, 12 }, LH = { 92, 10 }, RK = 10, LK = 6, LS = { 22, -10 }, LE = 66, RS = { 8, 8 }, RE = 34, N = { 20, 0, 18 }, W = { -2, 0, 8 } }
local STRETCHB = { RS = { 158, 24 }, RE = 40, LS = { 166, 20 }, LE = 64, N = { -18, 0, 6 }, W = { -9 } }
local TALKB = { base = "sit", RH = { 122, 6 }, LH = { 88, 12 }, RK = 96, LK = 14, LS = { 54, -4 }, LE = 64, RS = { 62, 2 }, RE = 22, N = { 6 }, W = { 2 } } -- phone in the left hand, the right arm over a raised knee
local SOUPB = { base = "sit", RH = { 88, 4 }, LH = { 88, 4 }, RK = 88, LK = 88, RS = { 20, 0 }, RE = 60, LS = { 36, -4 }, LE = 88, W = { 8 }, N = { 6 } } -- spoon in the left hand, low enough to see the face

local scene = {}

scene[19] = { look = "cosy", len = 3.4, lamp = 0.8, sets = BOTHB,
	cam = { { 0, V(2895.9, 4.7, 12), V(2896.1, 4.5, 0), 42 }, { 0.5, V(2896.3, 4.7, 12), V(2896.5, 4.5, 0), 42, 0, ease = "in" }, { 1.5, V(2903.4, 4.7, 12), V(2903.2, 4.5, 0), 42, ease = "linear" }, { 2.5, V(2900, 4.2, 17), V(2900, 3.9, 0), 44 }, { 3.4, V(2900, 5.1, 14.6), V(2900, 2.9, 0), 42 } },
	actors = {
		{ who = "Nell", at = { 2896, 0, 0.6, 10 }, pose = STRETCHB, face = "sleepy", hold = { R = "PhoneN101" },
			keys = { { 0.55, pose = "phone", face = "smile", dur = 0.5 }, { 1.7, pose = "idle", look = { 30, 4 } }, { 2.42, pose = WALLB, seat = 0, dur = 0.42, face = "happy", look = { 30, 0 } }, { 3.0, face = "smile", look = { 30, 16 } } },
			moves = { { 1.6, 2.35, { 2898.45, 0, 0, -58 }, gait = "walk" } } },
		{ who = "Tavi", at = { 2904, 0, 0.6, -10 }, pose = mirB(STRETCHB), face = "sleepy", hold = { L = "PhoneT101" },
			keys = { { 1.15, pose = mirB({ RS = { 34, -4 }, RE = 104, LS = { 6, 5 }, LE = 18, N = { 14 } }), face = "smile", dur = 0.5 }, { 1.8, pose = "idle", look = { -30, 4 } }, { 2.42, pose = mirB(WALLB), seat = 0, dur = 0.42, face = "happy", look = { -30, 0 } }, { 3.0, face = "smile", look = { -30, 16 } } },
			moves = { { 1.6, 2.35, { 2901.55, 0, 0, 58 }, gait = "walk" } } },
	},
	fx = function(_, _, api)
		local n, p, m = nellB(api), porchB(api, true, true)
		local a, b = glowB(api, 1, "R", 1, 0.5), glowB(api, 2, "L", 1, 0.5)
		local d = api.fx("puff", { at = V(2898.2, 0.1, 0.7), when = 2.82, size = 0.8 })
		local e = api.fx("puff", { at = V(2901.8, 0.1, 0.7), when = 2.82, size = 0.8 })
		return function(t) n(t, 22.7) p(t, 22.7) dayB(api, 15) m.show("Cushion", false) a(t) b(t) d(t) e(t) end
	end }

scene[20] = { look = "cosy", len = 2.3, lamp = 0.55, sets = BOTHB,
	cam = { { 0, V(2896.9, 3.2, 7.6), V(2897.9, 2.9, 0), 40 }, { 1.2, V(2897.2, 3.2, 7.2), V(2898, 2.9, 0), 40 }, { 1.62, V(2902.8, 3.2, 7.4), V(2902, 2.9, 0), 40 }, { 2.3, V(2902.9, 3.2, 6.8), V(2901.95, 2.95, 0), 40 } },
	actors = {
		{ who = "Nell", at = { 2898.45, 0, 0, -58 }, seat = 0, pose = WALLB, face = "smile", look = { 30, 18 }, hold = { R = "PhoneN101" }, act = { { "type", 0, 1.05, 1.3 } },
			keys = { { 1.2, part = { N = { 2 } }, face = "happy", dur = 0.2 }, { 1.4, pose = HUGB, look = { 30, 2 } } } },
		{ who = "Tavi", at = { 2901.55, 0, 0, 58 }, seat = 0, pose = mirB(WAITB), face = "neutral", look = { -22, -12 }, hold = { L = "PhoneT101" },
			keys = { { 1.62, look = { -30, 18 }, face = "shocked" }, { 1.72, pose = mirB(WALLB), dur = 0.35 }, { 1.95, face = "smile" } } },
	},
	fx = function(_, _, api)
		local n, p, m = nellB(api), porchB(api, true, true)
		local a = glowB(api, 1, "R", 1, 0.45)
		local b = glowB(api, 2, "L", function(t) return api.ease(t, 1.5, 1.62) end, 0.7)
		local wall = api.set("101_Porch").WallGlow:FindFirstChildWhichIsA("PointLight", true)
		return function(t) n(t, 22.8) p(t, 22.8) dayB(api, 15) m.show("Cushion", false) a(t) b(t) m.show("WallGlow", t > 1.45) wall.Brightness = 0.6 * api.spring(t, 1.45, 0.5) end
	end }

scene[21] = { look = "cosy", len = 1.6, sets = { "101_Phone", "101_NellRoom" }, -- the wave on her screen, then the fall
	cam = { { 0, V(2650.9, 10.2, 24), V(2650.3, 9.8, 0), 40, 3 }, { 0.5, V(2650.5, 10.4, 19.6), V(2650.3, 10.3, 0), 40, 1, ease = "out" }, { 0.501, V(2893.4, 4.6, 5), V(2892.8, 4.5, -3.3), 44, cut = true }, { 0.8, V(2893.4, 4.6, 4.6), V(2892.8, 4.7, -3.3), 44 }, { 1.12, V(2894.4, 3.6, 7), V(2892.9, 2, -1), 44, -3, ease = "in" }, { 1.6, V(2894.3, 3.6, 6.6), V(2892.9, 2.2, -1), 44, -2 } },
	actors = { { who = "Nell", at = { 2892.5, 0, -3.4, 6 }, seat = 1.73, pose = "sit_phone", face = "shocked", hold = { R = "PhoneN101" },
		keys = { { 0.52, pose = { base = "sit", RH = { 104, 8 }, LH = { 112, 14 }, RK = 60, LK = 40, RS = { 96, 10 }, RE = 60, LS = { 120, 46 }, LE = 50, N = { -8 }, W = { -14 } }, seat = 1.8, dur = 0.25 },
			{ 0.78, pose = { base = "sit", RH = { 138, 18 }, LH = { 126, 22 }, RK = 30, LK = 56, RS = { 150, 20 }, RE = 20, LS = { 130, 60 }, LE = 30, N = { -10 }, W = { -10 }, B = { -28 } }, seat = 0.1, dur = 0.36 },
			{ 1.25, part = { RH = { 112, 16 }, LH = { 104, 20 }, RK = 20, LK = 16, B = { -6 }, N = { 16 }, LS = { -6, 34 }, LE = 10, RS = { 40, -4 }, RE = 88 }, dur = 0.4 }, { 1.34, face = "happy" } },
		moves = { { 0.78, 1.14, { 2892.9, 0, -1.2, 14 }, hop = 0.5, ease = "in" } } } },
	fx = function(_, _, api)
		local n = nellB(api)
		local s = api.screen(api.set("101_Phone").Screen, "voice", { at = 0.03, play = 0.12, length = 1.2 })
		local g, d = glowB(api, 1, "R", 1, 0.8), api.fx("puff", { at = V(2892.9, 0.15, -0.4), when = 1.12, size = 1.7 })
		return function(t) n(t, 21.2) s(t) g(t) d(t) end
	end }

scene[22] = { look = "cosy", len = 3, lamp = 1.1, sets = { "101_NellRoom" },
	cam = { { 0, V(2894.6, 4, 5), V(2893, 2.6, -1.1), 40, -2 }, { 3, V(2894.1, 3.9, 4.1), V(2892.85, 2.7, -1.1), 38, 1, ease = "linear" } },
	actors = { { who = "Nell", at = { 2892.9, 0, -1.3, 16 }, seat = 0, face = "shocked", hold = { R = "PhoneN101" },
		pose = { base = "sit", RH = { 124, 6 }, LH = { 120, 8 }, RK = 104, LK = 96, RS = { 24, -22 }, RE = 98, LS = { 24, -24 }, LE = 98, N = { 8, 0, -4 }, W = { 2 } },
		reach = { { "R", -1, 99, eyeB(1, 0.32, -1.3, -1.15) }, { "L", -1, 99, eyeB(1, -0.45, -1.4, -1.1) } },
		keys = { { 0.45, face = "shy", look = { 26, 10 } }, { 1.25, part = { N = { 8, 4, -14 }, W = { 6, 0, -3 } }, look = { -14, 8 }, soft = true, dur = 0.6 }, { 1.7, face = "smile" }, { 2.35, face = "happy", look = { 4, 4 }, part = { N = { 8, 0, -14 }, W = { 6, 0, -5 }, RS = { 34, -28 }, RE = 116, LS = { 34, -28 }, LE = 116 }, soft = true, dur = 0.5 } }, } },
	fx = function(_, _, api)
		local n, g = nellB(api), glowB(api, 1, "R", 1, 0.9)
		local notes = api.fx("notes", { at = function() return api.head(1) * V(0.9, 0.5, -0.2) end, when = 0.2, every = 0.55, size = 0.3, height = 1.2, width = 0.4 })
		return function(t) n(t, 21.2) g(t) notes(t) end
	end }

scene[23] = { look = "rain", len = 1.9, lamp = 1.6, sets = { "101_Street" }, -- a step in the water every 0.545 s, as in the sound
	cam = { { 0, V(2097.6, 4.4, 11), V(2103.1, 4.6, 0), 52, -2 }, { 1.9, V(2101.4, 5.1, 14.4), V(2104.9, 4.6, -0.5), 54, 2, ease = "linear" } },
	actors = {
		{ who = "Nell", at = { 2101.7, 0, 1.8, -14 }, face = "happy", hold = { R = "PhoneN101", L = "Umbrella101" },
			pose = { RS = { 58, 30, 20 }, RE = 138, LS = { 56, 16 }, LE = 84, N = { 2, 0, -10 } }, act = { { "dance", -0.2, 9, 1, 0.82 } },
			keys = { { 0.62, part = { B = { 0, 360 } }, soft = true, dur = 0.75 }, { 1.4, face = "smile", look = { 0, -6 } } },
			moves = { { 0.62, 1.37, { 2102.3, 0, 1.4, 4 }, hop = 0.35 } } },
		{ who = "Extra1", at = { 2106.1, 0, -1.9, -16 }, face = "neutral", look = V(2102, 4.5, 2), act = { { "dance", 0.5, 9, 0.9, 0.82 } }, keys = { { 0.4, face = "happy", pose = { RS = { 20, 10 }, LS = { 20, 10 }, RE = 80, LE = 80 } } } },
		{ who = "Extra6", at = { 2107.9, 0, -3, -22 }, face = "neutral", look = V(2102, 4.5, 2), hold = { R = "UmbrellaC101" }, pose = "umbrella", act = { { "sway", 0.7, 1.1, 1, 2 }, { "dance", 0.95, 9, 0.7, 0.82 } }, keys = { { 0.75, face = "smile" }, { 1.2, face = "happy" } } },
		{ who = "Extra3", at = { 2109.6, 0, -2, -28 }, face = "shocked", look = V(2102, 4.5, 2), pose = "cross", act = { { "nod", 0.8, 1.5, 0.8 }, { "dance", 1.3, 9, 0.8, 0.82 } }, keys = { { 1.0, face = "smile" }, { 1.3, face = "happy", pose = "hips" } } },
	},
	fx = function(_, _, api)
		local crowd = api.set("101_Street").Umbrellas
		local list = { api.fx("rain", { at = V(2101, 11, -15), size = V(34, 22, 40), count = 360 }), api.fx("ripples", { spots = { { V(2101.2, 0.06, 1.4), 2.6, 0.6 }, { V(2106.6, 0.06, 2), 1.6, 0.6 } }, count = 30 }) }
		for i, x in { 2101.3, 2102.4 } do table.insert(list, api.fx("splash", { at = V(x, 0.05, 1.9), to = V(x + (i % 2 - 0.5) * 2.4, 0.05, 2.9), when = i * 1.09 - 0.545, width = 1.8, high = 1.1, reach = 0.25, count = 26, seed = i })) end
		return function(t) putB(crowd, false) for _, s in list do s(t) end end
	end }

scene[24] = { look = "cosy", len = 3.1, lamp = 0, sets = { "101_Phone" },
	cam = { { 0, V(2649.3, 9.6, 27), V(2650, 9, 0), 40, 3 }, { 1.9, V(2650, 9.4, 22.5), V(2650, 9.2, 0), 40, 0, ease = "out" }, { 3.1, V(2650, 9.9, 17), V(2650, 9.9, 0), 40 } },
	fx = function(_, _, api)
		local s = api.screen(api.set("101_Phone").Screen, "photo", { who = "Tavi", face = "shy", at = 0.25, load = 1.5 })
		local h = api.fx("hearts", { at = V(2650, 4.5, 0.8), when = 2.15, every = 0.16, size = 0.9, height = 9, width = 7, life = 1.5 })
		return function(t) s(t) h(t) end
	end }

scene[25] = { look = "day", len = 3.5, sets = { "101_Phone", "101_Porch", "101_Wall" }, -- her photo, he gets up, everything falls
	cam = { { 0, V(2650.5, 9.2, 23), V(2650, 9.2, 0), 40, -2 }, { 0.48, V(2650.2, 9.6, 20), V(2650, 9.7, 0), 40, -1 },
		{ 0.481, V(2901.2, 4.7, 3.4), V(2909.4, 3.2, -1.3), 68, cut = true }, { 1.45, V(2901.4, 4.7, 3.2), V(2909.6, 3.1, -1.1), 67 },
		{ 1.451, V(2911.4, 3.4, -3.3), V(2906, 1.9, -6.2), 50, cut = true }, { 2.8, V(2912.6, 3.1, -3.6), V(2908.3, 1.8, -6.2), 50, ease = "linear" },
		{ 2.801, V(2906.2, 4.6, 4.2), V(2908.2, 4.6, -0.9), 42, cut = true }, { 3.5, V(2906.5, 4.6, 3.4), V(2908.2, 4.65, -0.9), 42 } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, seat = 1.5, pose = mirB({ base = "sit", RH = { 88, 4 }, LH = { 88, 4 }, RK = 88, LK = 88, RS = { 40, -8 }, RE = 96, LS = { 24, 2 }, LE = 54, N = { 16 } }), face = "shocked", hold = { L = "PhoneT101" },
		keys = { { 0.5, pose = mirB({ RS = { 30, -12 }, RE = 100, LS = { -14, 30 }, LE = 30, N = { 10 }, W = { 4 } }), dur = 0.3 }, { 0.98, part = { RS = { -24, 44 }, RE = 50, N = { 4 } }, dur = 0.3 }, { 1.3, part = { RS = { 6, 10 }, RE = 20 } }, { 2.7, face = "shy", look = { -14, 12 } }, { 3.1, part = { N = { 10, 0, 10 } }, soft = true, face = "smile" } },
		moves = { { 0.5, 0.75, { 2908.3, 0, -0.85, -34 } } } } },
	fx = function(_, _, api)
		local p, m = porchB(api)
		local set = api.set("101_Porch")
		local s = api.screen(api.set("101_Phone").Screen, "photo", { who = "Nell", face = "happy", at = -3, load = 0.5 })
		local chair, lamp = set.Chair, set.DeskLamp
		local c0, l0 = chair:GetPivot(), lamp:GetPivot() + V(-1.1, 0, 1) -- at its usual place his hand hides it
		local d = api.fx("puff", { at = V(2908.3, 0.2, -4), when = 0.97, size = 1.6 })
		return function(t)
			p(t, 15.5) s(t) coralB(api) d(t)
			m.show("TextbookOpen", false) m.show("Pile1", false) -- nothing between us and him
			local u = math.clamp((t - 0.66) / 0.31, 0, 1)
			local b = math.clamp((t - 0.97) / 0.22, 0, 1)
			chair:PivotTo(c0 * CFB(0, 0, -0.5 * u) * AB(-radB(84 * u * u - 9 * math.sin(math.pi * b)), 0, 0))
			local v = math.clamp((t - 1.0) / 0.2, 0, 1)
			local k = math.clamp((t - 1.2) / 0.2, 0, 1)
			lamp:PivotTo(l0 * CFB(-0.1 * v, 0.14 * v, 0) * AB(0, 0, radB(86 * v * v - 12 * math.sin(math.pi * k))))
			m.books((t - 1.47) * 2)
		end
	end }

scene[26] = { look = "cosy", len = 2.2, lamp = 0.5, sets = BOTHB,
	cam = { { 0, V(2900, 5, 15.2), V(2900, 2.9, 0), 40 }, { 2.2, V(2900, 4.9, 14.6), V(2900, 2.9, 0), 40, ease = "linear" } },
	actors = {
		{ who = "Nell", at = { 2898.35, 0, 0.3, 12 }, seat = 0, pose = OOPSB, face = "shy", look = { 16, 6 }, reach = { { "L", -1, 9, eyeB(1, -0.35, -1.2, -1) }, { "R", 0.58, 0.95, waveB(1, 1), over = 0.2 }, { "R", 1.66, 9, waveB(1, 1), over = 0.2 } },
			keys = { { 0.45, pose = HELLOB, face = "happy", dur = 0.3 }, { 1.1, pose = OOPSB, face = "shy", dur = 0.25 }, { 1.52, pose = HELLOB, face = "happy", dur = 0.28 } } },
		{ who = "Tavi", at = { 2901.65, 0, 0.3, -12 }, seat = 0, pose = mirB(OOPSB), face = "shy", look = { -16, 6 }, reach = { { "R", -1, 9, eyeB(2, 0.35, -1.2, -1) }, { "L", 0.6, 0.97, waveB(2, -1), over = 0.2 }, { "L", 1.68, 9, waveB(2, -1), over = 0.2 } },
			keys = { { 0.47, pose = mirB(HELLOB), face = "happy", dur = 0.3 }, { 1.12, pose = mirB(OOPSB), face = "shy", dur = 0.25 }, { 1.54, pose = mirB(HELLOB), face = "happy", dur = 0.28 } } },
	},
	fx = function(_, _, api)
		local n, p, m = nellB(api), porchB(api, true, true)
		local on = function(t) return api.ease(t, 0.38, 0.48) end
		local calls = {}
		for i, side in { "L", "R" } do -- phones of their own, turned to the face: in the hand the wall would hide them
			local phone = api.prop(if i == 1 then "PhoneN101" else "PhoneT101")
			local off = phone.Screen.CFrame:ToObjectSpace(phone:GetPivot())
			local glow = api.fx("glow", { at = function() return phone.Screen.Position end, face = function() return api.head(i).Position end, on = on, power = 0.6 })
			calls[i] = function(t)
				local at = api.hand(i, side).Position + V(0, 0.42, 0)
				phone:PivotTo(CFrame.lookAt(at, api.head(i).Position) * AB(0, math.pi, 0) * off)
				glow(t)
			end
		end
		return function(t) n(t, 21) p(t, 21) dayB(api, 24) m.show("Cushion", false) calls[1](t) calls[2](t) end
	end }

scene[27] = { look = "cosy", len = 3.3, lamp = 0.6, sets = BOTHB,
	cam = { { 0, V(2900, 3.4, 14.5), V(2900, 3.3, 0), 40 }, { 0.4, V(2900, 3.5, 14.8), V(2900, 3.4, 0), 40, ease = "in" }, { 2.3, V(2900, 4.9, 19), V(2900, 4.9, 0), 42 }, { 3.3, V(2900, 4.9, 20), V(2900, 4.9, 0), 42 } },
	tone = function(t) local u = math.clamp((t - 0.4) / 2, 0, 1) return { bright = -0.03 * u, tint = Color3.new(1, 1, 1):Lerp(rgbB(226, 226, 255), u) } end,
	actors = {
		{ who = "Nell", at = { 2898, 0, 0.3, 8 }, seat = 0, pose = withB(CALLB, { LS = { 44, -14 }, LE = 84, RS = { 36, -16 }, RE = 96 }), face = "shy", look = { 14, 10 }, hold = { L = "PhoneN101" },
			keys = { { 0.35, look = { -24, 6 } }, { 0.85, look = { 14, 10 }, face = "smile" }, { 1.35, face = "sleepy", part = { N = { 8, 4, 6 } }, soft = true, dur = 0.5 }, { 1.7, part = { N = { -4, 0, 2 } }, dur = 0.3 }, { 2.05, pose = SLEEPB, soft = true, dur = 0.55, look = false } } },
		{ who = "Tavi", at = { 2902, 0, 0.3, -8 }, seat = 0, pose = mirB(withB(CALLB, { LS = { 44, -14 }, LE = 84, RS = { 36, -16 }, RE = 96 })), face = "shy", look = { -14, 10 }, hold = { R = "PhoneT101" },
			keys = { { 0.55, look = { 24, 6 } }, { 1.0, look = { -14, 10 }, face = "smile" }, { 1.55, face = "sleepy", part = { N = { 8, -4, -6 } }, soft = true, dur = 0.5 }, { 1.85, part = { N = { -4, 0, -2 } }, dur = 0.3 }, { 2.15, pose = mirB(SLEEPB), soft = true, dur = 0.55, look = false } } },
	},
	fx = function(_, _, api)
		local n, p, m = nellB(api), porchB(api, true, true)
		local a, b = glowB(api, 1, "L", 1, 1), glowB(api, 2, "R", 1, 1)
		return function(t)
			local h = 21 + 3 * api.ease(t, 0.35, 2.4)
			n(t * 1.5, h) p(t, h) dayB(api, 24) m.show("Cushion", false) a(t) b(t)
		end
	end }

scene[28] = { look = "seadusk", len = 3.2, sets = { "101_Porch", "101_Wall" },
	cam = { { 0, V(2908.9, 5.3, -1.5), V(2908.3, 3.2, 1), 46, -4 }, { 0.84, V(2908.5, 4.5, -0.7), V(2908.3, 3.2, 1), 42, 0 },
		{ 0.841, V(2906.4, 4.7, 9), V(2908.3, 3.9, -0.5), 42, cut = true }, { 1.15, V(2906.5, 4.7, 8.6), V(2908.4, 3.9, -0.5), 42 }, { 1.38, V(2907, 4.8, 8.6), V(2913, 4.3, 0.8), 42 }, { 2, V(2907.2, 4.8, 8.2), V(2912.8, 4.4, 0.8), 40 },
		{ 2.001, V(2907.8, 5, 8), V(2908.3, 3.7, 0), 42, cut = true }, { 2.42, V(2907.8, 4.9, 7.6), V(2908.3, 3.7, 0), 42 },
		{ 2.421, V(2907.5, 5.3, 8), V(2908.4, 3.25, -0.8), 42, cut = true }, { 3.2, V(2907.6, 5.1, 7.4), V(2908.35, 3.2, -0.8), 42, ease = "out" } },
	actors = {
		{ who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, seat = 1.5, pose = "sit_desk", face = "happy", hide = { 0, 0.84 },
			keys = { { 1.0, face = "shocked", look = { 62, 0 } }, { 1.8, pose = { RS = { 66, 6 }, RE = 20, LS = { 66, 6 }, LE = 20, W = { 14 }, N = { -6 } }, dur = 0.25 }, { 2.1, look = "cam" }, { 2.3, face = "smile" },
				{ 2.42, pose = { base = "sit", RH = { 88, 6 }, LH = { 88, 6 }, RK = 88, LK = 88, RS = { 36, 0 }, LS = { 36, 0 }, RE = 22, LE = 22, N = { -4 }, W = { -5 } }, seat = 1.74, dur = 0.01 }, { 2.75, face = "happy", part = { N = { -2, 0, 8 } }, soft = true } },
			moves = { { 1.8, 2.0, { 2908.3, 0, -0.95, 0 } }, { 2.41, 2.42, { 2908.3, 0, -1.2, 0 } } },
			reach = { { "R", 2.08, 2.38, V(2907.8, 3.1, 0.9), over = 0.12 }, { "L", 2.08, 2.38, V(2908.8, 3.1, 0.9), over = 0.12 }, { "R", 2.43, 9, V(2907.85, 2.5, 0.05), over = 0.01 }, { "L", 2.43, 9, V(2908.75, 2.5, 0.05), over = 0.01 } } },
		{ who = "Mother101", hide = { 2, 2.42 }, at = { 2916.4, 0, 0.4, -90 }, pose = { RS = { 50, 0 }, RE = 44, LS = { 50, 0 }, LE = 44 }, face = "smile", hold = { R = "NoodleBowl101" }, look = V(2907.5, 4.4, 4.5),
			moves = { { 0.95, 1.9, { 2912.9, 0, 0.9, -46 }, gait = "walk" }, { 2.1, 2.11, { 2911.5, 0, 0.3, -80 } } }, keys = { { 1.5, part = { N = { 0, 0, 10 } }, face = "happy" }, { 1.9, look = V(2908.5, 4.6, 1) } } },
	},
	fx = function(f, _, api)
		local p, m = porchB(api)
		local set = api.set("101_Porch")
		local phone = api.prop("PhoneT101")
		local ring = api.screen(phone.Screen, "ringing", { label = "MATH HOMEWORK" })
		local glow = api.fx("glow", { at = V(2908.3, 3.4, 0.7), face = V(2908.3, 4.4, -1), power = 0.5 })
		lightB(f, V(2906, 6, 5), rgbB(255, 214, 190), 0.9, 12)
		lightB(f, V(2911.6, 5.5, -1.5), rgbB(255, 214, 190), 0.45, 9)
		local off = phone.Screen.CFrame:ToObjectSpace(phone:GetPivot())
		local book = set.TextbookClosed
		return function(t)
			p(t, 19.3) ring(t)
			m.door(api.ease(t, 0.85, 1.15))
			local shake = if t % 0.55 < 0.35 and t < 2 then 1 else 0
			phone:PivotTo(CFB(2908.3 + 0.025 * shake * math.sin(t * 70), 3.36, 0.93) * AB(0, math.pi, 0) * AB(radB(-12), 0, radB(2.5 * shake * math.sin(t * 55))) * off)
			if t > 2.28 then phone:PivotTo(CFB(2908.3, -30, 0)) end
			glow(if t < 2.28 then t else 99)
			m.show("TextbookOpen", t < 2.28)
			m.show("TextbookClosed", t >= 2.28)
			for _, n in { "Desk", "DeskLamp", "Books" } do m.show(n, t < 2.42) end -- they would stand between us and the joke
			if t >= 2.42 then book:PivotTo(CFB(2907.12, 1.72, -0.75) * AB(radB(20), 0, 0) * AB(0, radB(-125), 0)) end -- it sticks out from under him
		end
	end }

scene[29] = { look = "seadusk", len = 2, sets = { "101_Porch", "101_Wall" },
	cam = { { 0, V(2910.5, 4.7, 11.8), V(2909.9, 4.2, 2.5), 46 }, { 1.1, V(2910.6, 4.7, 11), V(2910, 4.3, 2.5), 45 }, { 1.101, V(2910.4, 3.9, 13.5), V(2910.6, 2.8, 2.6), 43, cut = true }, { 2, V(2911.9, 3.9, 13.5), V(2912.4, 2.8, 2.2), 43, ease = "linear" } },
	actors = {
		{ who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, seat = 1.5, pose = withB({ base = "sit", RH = { 88, 4 }, LH = { 88, 4 }, RK = 88, LK = 88 }, { RS = { 60, -10 }, LS = { 60, -10 }, RE = 62, LE = 62, W = { 12 }, N = { 4 } }), face = "smile", look = { 0, 14 },
			keys = { { 0.7, face = "happy", part = { N = { 10, 0, 8 } }, soft = true } } },
		{ who = "Father101", at = { 2911.6, 0, 3.2, -100 }, pose = { RS = { 6, 6 }, RE = 20, LS = { 34, 4 }, LE = 92, W = { 12, 0, 6 }, N = { -8 } }, face = "smile", look = V(2908.4, 3.8, 0.4), hold = { L = "Spoon101" },
			keys = { { 0.28, pose = { RS = { 46, -36 }, RE = 112, LS = { 34, 4 }, LE = 92, W = { -6 }, N = { -6, 0, 8 } }, dur = 0.26, face = "proud", look = { 0, -4 } }, { 1.1, pose = { RS = { 4, 10 }, RE = 100, LS = { 34, 4 }, LE = 104, W = { 6 }, N = { -6 }, RH = { 46 }, RK = { 50 } }, dur = 0.05, look = { -34, -6 } }, { 1.32, part = { RH = 0, RK = 0, LH = 46, LK = 50 }, dur = 0.2 }, { 1.78, part = { RH = 46, RK = 50, LH = 0, LK = 0 }, dur = 0.2 } }, armsFree = true,
			moves = { { 0, 0.22, { 2910.4, 0, 3.1, -60 }, gait = "tiptoe" }, { 0.26, 0.5, { 2910.4, 0, 3.1, -8 } }, { 1.09, 1.1, { 2910.3, 0, 3, 90 } }, { 1.1, 2.1, { 2913.1, 0, 2.4, 90 }, gait = "tiptoe", stride = 1.27 } },
			reach = { { "R", 0.5, 1.05, eyeB(2, -0.2, -1.3, -0.75), over = 0.22 } } },
	},
	fx = function(f, _, api)
		local p, m = porchB(api)
		local g = api.fx("glow", { at = V(2908.3, 3.5, 0.5), face = V(2908.3, 4.4, -0.8), power = 2.4, size = 2.4 })
		lightB(f, V(2907.5, 6, 6), rgbB(255, 214, 190), 1.3, 14)
		local pot = {} -- a plant in front of his feet
		for _, d in api.set("101_Porch"):GetDescendants() do
			if d:IsA("BasePart") and (d.Position - V(2912.9, d.Position.Y, 4.9)).Magnitude < 0.9 and d.Position.Y > 0.1 and d.Position.Y < 3.2 then table.insert(pot, d) end
		end
		return function(t)
			p(t, 19.5) m.door(1) g(t)
			for _, d in pot do d.Transparency = 1 end
		end
	end }

scene[30] = { look = "office", len = 2.6, tone = COOLB, sets = { "101_Kitchen" },
	cam = { { 0, V(2538, 5.1, -0.4), V(2538, 5.1, -7), 45 }, { 1.95, V(2548.6, 5, 1.2), V(2548.5, 5, -7), 45, ease = "out" }, { 2.6, V(2549.1, 5.2, 0), V(2549.1, 5.3, -7), 44 } } }

scene[31] = { look = "office", len = 2.1, lamp = 1.2, sets = { "101_Kitchen" },
	tone = function(t) for i, a in scene[31].actors do a.mouthing = if i == 3 then t > 0.85 and t < 1.6 else t < 1.1 + i * 0.1 end return COOLB end, -- everybody talks; then nobody
	cam = { { 0, V(2555.6, 5.7, 11.4), V(2555.6, 4.6, -1), 44 }, { 1.75, V(2555.6, 5.5, 9.6), V(2555.6, 4.6, -1), 43 }, { 2.1, V(2555.6, 5.5, 9.5), V(2555.6, 4.6, -1), 43 } },
	actors = {
		{ who = "Father101", at = { 2553.8, 0, -0.9, 26 }, seat = 1.5, pose = "sit_eat", face = "happy", hold = { R = "Spoon101" }, act = { { "eat", 0, 1.74, 1, 1.5 } }, look = V(2557, 4.8, 4),
			keys = { { 0.9, look = { 30, 2 } }, { 1.72, face = "shocked", part = { W = { 2 } }, dur = 0.2 } } },
		{ who = "Mother101", at = { 2557.4, 0, -0.9, -26 }, seat = 1.5, pose = SOUPB, face = "smile", hold = { L = "Spoon101" }, look = V(2554, 4.6, 4),
			keys = { { 0.1, part = { LE = 104 } }, { 0.5, face = "happy", part = { LE = 84 } }, { 0.95, part = { LE = 102 } }, { 1.1, look = { -30, 2 } }, { 1.75, face = "shocked", part = { W = { 2 } }, dur = 0.2 } } },
		{ who = "Tavi", at = { 2555.6, 0.25, -2, 0 }, seat = 1.5, pose = "sit_desk", face = "worried", look = { 0, 4 },
			keys = { { 0.45, look = { 44, 6 } }, { 0.7, look = { -44, 6 } }, { 0.9, look = { 0, 8 }, face = "shy", part = { RS = { 40, -16 }, RE = 104 } }, { 1.7, face = "worried", look = { -40, 4 }, part = { W = { -4 } } } } },
	},
	fx = function(_, _, api)
		local s = api.fx("steam", { at = V(2555.6, 3.7, 0.4), height = 2, width = 0.5, strength = 0.35 })
		local k = api.set("101_Kitchen")
		k.Stool2:PivotTo(CFB(2553.8, 0, -0.9)) k.Stool3:PivotTo(CFB(2557.4, 0, -0.9)) -- closer together than the table needs
		return function(t) s(t) end
	end }

scene[32] = { look = "office", len = 3.1, lamp = 1.2, tone = COOLB, sets = { "101_Kitchen" },
	cam = { { 0, V(2557.8, 4.6, 2.2), V(2553.1, 4.1, 0.7), 44 }, { 2.3, V(2557.2, 4.6, 2), V(2553.1, 4.1, 0.7), 42, ease = "linear" }, { 2.301, V(2554, 4.25, 8.2), V(2556.5, 3.9, -0.2), 50, cut = true }, { 3.1, V(2554.1, 4.2, 7.7), V(2556.5, 3.9, -0.2), 50 } },
	actors = {
		{ who = "Father101", at = { 2552.9, 0, 0.6, 72 }, seat = 1.5, pose = withB({ base = "sit", RH = { 88, 4 }, LH = { 88, 4 }, RK = 88, LK = 88 }, { RS = { 54, -14 }, RE = 96, LS = { 40, -6 }, LE = 70, W = { 8 }, N = { 4 } }), face = "worried", look = V(2556.4, 4.5, 0.5), talk = true,
			reach = { { "R", -1, 99, spoonB } },
			keys = { { 0.75, face = "stern", part = { W = { 2 }, N = { 0 } }, dur = 0.35 }, { 1.85, face = "worried", look = V(2556.4, 4, 1) } } },
		{ who = "Mother101", at = { 2558.3, 0, 0.6, -38 }, seat = 1.5, hide = { -1, 2.3 }, pose = SOUPB, face = "worried", hold = { L = "Spoon101" }, look = V(2554, 4.4, 2), keys = { { 2.42, look = V(2556.4, 2.6, 2.4), part = { W = { 13 }, LS = { 26, -2 }, LE = 72 }, soft = true, dur = 0.5 } } },
		
		{ who = "Tavi", at = { 2555.6, 0, -2.2, 0 }, seat = 1.5, pose = "sit_desk", face = "worried", look = V(2553, 4.4, 2), keys = { { 1.5, face = "sad" }, { 2.5, look = { -6, 14 }, part = { W = { 14 } }, soft = true, dur = 0.5 } } },
	},
	fx = function(_, _, api)
		local s = api.fx("steam", { at = V(2555.6, 3.7, 0.4), height = 2, width = 0.5, strength = 0.3 })
		local spoon = api.prop("Spoon101") -- held level, with soup in it, so it is not one of his `hold` props
		local soup = Instance.new("Part")
		soup.Shape, soup.Anchored, soup.CanCollide, soup.Material, soup.Color, soup.Size, soup.Parent = Enum.PartType.Ball, true, false, Enum.Material.SmoothPlastic, rgbB(255, 170, 70), V(0.1, 0.1, 0.1), spoon
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, V(3, 4.3, 1.5), soup
		return function(t)
			s(t)
			local h, bowl = api.hand(1, "R").Position, spoonB(t) + V(-0.1, 0.55, -0.9)
			local y = (bowl - h).Unit
			local x = y:Cross(V(0, 1, 0)).Unit
			local at = CFrame.fromMatrix(h, x, y, x:Cross(y))
			spoon:PivotTo(at * AB(math.pi / 2, 0, 0))
			soup.CFrame = at * CFB(0, 1.34, 0.25)
		end
	end }

scene[33] = { look = "cosy", len = 2, lamp = 1.2, tone = COOLB, sets = BOTHB,
	cam = { { 0, V(2900, 4.4, 19.6), V(2900, 3.6, 0), 47 }, { 0.45, V(2900, 4, 19), V(2900, 2.7, 0), 47, ease = "in" }, { 2, V(2900, 5.6, 25.5), V(2900, 3.9, 0), 44 } },
	actors = {
		{ who = "Nell", at = { 2897.2, 0, 0, 16 }, pose = { RS = { 158, -8 }, RE = 30, LS = { 158, -8 }, LE = 30, N = { -8 }, W = { -8 } }, face = "worried", reach = { { "R", -1, 0.26, palmB(1, 2896.9, -1) }, { "L", -1, 0.26, palmB(1, 2896.9, 1) } }, moves = { { 1.0, 1.6, { 2896.45, 0, -0.3, 22 }, gait = "walk" } },
			keys = { { 0.1, pose = { RS = { 62, -8 }, RE = 20, LS = { 62, -8 }, LE = 20, W = { 30 }, N = { 6 }, y = -0.7 }, dur = 0.22 }, { 0.75, pose = { RS = { 30, 0 }, RE = 40, LS = { 30, 0 }, LE = 40, W = { 18 }, N = { 16 }, y = -0.5 }, face = "sad", soft = true }, { 1.2, pose = "droop", look = { 16, 2 }, soft = true, dur = 0.6 } } },
		{ who = "Tavi", at = { 2902.8, 0, 0, -16 }, pose = { RS = { 158, -8 }, RE = 30, LS = { 158, -8 }, LE = 30, N = { -8 }, W = { -8 } }, face = "worried", reach = { { "R", -1, 0.26, palmB(2, 2903.1, -1) }, { "L", -1, 0.26, palmB(2, 2903.1, 1) } }, moves = { { 1.05, 1.65, { 2903.55, 0, -0.3, -22 }, gait = "walk" } },
			keys = { { 0.1, pose = { RS = { 62, -8 }, RE = 20, LS = { 62, -8 }, LE = 20, W = { 30 }, N = { 6 }, y = -0.7 }, dur = 0.22 }, { 0.75, pose = { RS = { 30, 0 }, RE = 40, LS = { 30, 0 }, LE = 40, W = { 18 }, N = { 16 }, y = -0.5 }, face = "sad", soft = true }, { 1.2, pose = "droop", look = { -16, 2 }, soft = true, dur = 0.6 } } },
	},
	fx = function(f, _, api)
		local n, p, m = nellB(api), porchB(api, true, true)
		local wall = api.set("101_Wall")
		local sides = {}
		for s, x in { [-1] = 2896.9, [1] = 2903.1 } do
			local o = { s = s, x = x, pig = api.prop("PiggyBank101"), at = pigB(if s < 0 then 1 else 2, x), broken = api.prop("PiggyBroken101"), coins = {}, puff = api.fx("puff", { at = V(x, 0.2, 2.2), when = 0.28, size = 1.6, color = rgbB(255, 210, 218) }) }
			for _, d in o.broken:GetDescendants() do if d.Name:match("^Coin") then d.Transparency = 1 end end
			for i = 1, 3 do
				local c = {}
				for k, q in { { 0.09, 0.62, rgbB(236, 162, 40) }, { 0.11, 0.46, rgbB(255, 212, 86) } } do
					local d = Instance.new("Part")
					d.Shape, d.Anchored, d.CanCollide, d.Material, d.Size, d.Color, d.Parent = Enum.PartType.Cylinder, true, false, Enum.Material.SmoothPlastic, V(q[1], q[2], q[2]), q[3], f
					c[k] = d
				end
				o.coins[i] = c
			end
			table.insert(sides, o)
		end
		return function(t)
			n(t, 23.2) p(t, 23.2) dayB(api, 31) m.show("Cushion", false)
			local width = 3 * api.ease(t, 0.4, 1.7)
			m.darkSea(width, t)
			api.show(wall, width < 0.7)
			for _, o in sides do
				o.puff(t)
				local c = o.at(t, api)
				o.pig:PivotTo(CFB(c.X, if t < 0.28 then c.Y - 0.5 - 1.1 * api.ease(t, 0.22, 0.29) else -40, c.Z) * AB(0, math.pi + radB(-16 * o.s), 0))
				o.broken:PivotTo(CFB(o.x, if t >= 0.28 then 0.03 else -40, 2.2) * AB(0, math.pi, 0))
				for i, c in o.coins do -- each rolls away towards us, slows down and tips over
					local u = math.clamp((t - 0.3) / (0.75 + i * 0.2), 0, 1)
					local go = 1 - (1 - u) ^ 2
					local a = o.s * (i - 1.4) * 0.5
					local far = (1.1 + i * 0.35) * go
					local lie = api.ease(t, 0.9 + i * 0.2, 1.15 + i * 0.2)
					local cf = CFB(o.x + math.sin(a) * far, if t < 0.28 then -40 else 0.33 - 0.26 * lie, 2.5 + math.cos(a) * far * 0.8) * AB(0, a, 0) * AB(0, 0, radB(86) * lie) * AB(far / 0.31, 0, 0)
					c[1].CFrame, c[2].CFrame = cf, cf
				end
			end
		end
	end }

scene[34] = { look = "cosy", len = 3.5, lamp = 0.14, tone = function(t) return { sat = COOLB.sat, tint = COOLB.tint, bright = if t > 1.4 then -0.06 * (1 - stepB(t, litB)) else 0 } end, sets = { "101_Phone", "101_Porch", "101_Wall" }, -- what he types, then what it does to him
	cam = { { 0, V(2650.3, 8, 22), V(2650, 8, 0), 40, 2 }, { 1.4, V(2650.1, 7.4, 20), V(2650, 7.3, 0), 40, 1, ease = "linear" }, { 1.401, V(2907.1, 4, 5.9), V(2908.3, 4.4, -1), 42, cut = true }, { 3.5, V(2907.2, 4, 5.2), V(2908.3, 4.4, -1), 42, ease = "linear" } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, seat = 1.5, still = true, pose = withB({ base = "sit", RH = { 88, 4 }, LH = { 88, 4 }, RK = 88, LK = 88 }, { RS = { 46, -12 }, RE = 78, LS = { 46, -12 }, LE = 78, N = { 12 }, W = { 8 } }), face = "worried", look = { 0, 16 }, hold = { R = "PhoneT101" }, act = { { "type", 1.7, 2.4, 1 } },
		keys = { { 2.5, face = "sad", soft = true, part = { W = { 12 }, N = { 16 } }, dur = 0.5 }, { 2.95, look = { 26, 2 } } } } },
	fx = function(_, _, api)
		local p, m = porchB(api, true)
		local s = api.screen(api.set("101_Phone").Screen, "deleting", { texts = { "They said no.", "I'm sorry" }, messages = { { from = "them", text = "So? How did it go?", at = -9 }, { from = "them", text = "Tavi?", at = -5 } } })
		local g = glowB(api, 1, "R", function(t) return stepB(t, litB) end, 2.2)
		return function(t)
			p(t, 23.5) coralB(api) g(t)
			s(stepB(t, { { 0.08, 0 }, { 0.8, 0.93 }, { 0.93, 1.53 }, { 1.38, 1.94 } })) -- typed and deleted when it is heard
			m.show("TextbookOpen", false) m.show("Books", false)
		end
	end }

scene[35] = { look = "cosy", len = 4.1, lamp = 0.9, tone = COOLB, sets = { "101_Porch", "101_Wall" },
	cam = { 
{ 0, V(2904.9, 3.1, 7), V(2902.4, 3.1, 0), 40 }, { 4.1, V(2904.5, 3, 5.1), V(2902.4, 3.2, 0), 38, ease = "linear" } },
	actors = { { who = "Tavi", at = { 2902.2, 0, 0, 14 }, seat = 0, pose = mirB(TALKB), face = "worried", look = { -20, 20 }, hold = { R = "PhoneT101" }, talk = true,
		keys = { { 0.35, look = { 16, 10 } }, { 0.8, look = { 30, 8 }, face = "sad", part = { N = { 2, 2, 4 } }, soft = true, dur = 0.5 }, { 2.0, look = { 24, 14 }, part = { W = { 7 } }, soft = true, dur = 0.7 }, { 2.9, part = { RS = { 44, -6 }, RE = 52 }, soft = true, dur = 0.6 }, { 3.2, look = { 8, 12 }, face = "worried" }, { 3.65, look = { 28, 13 }, face = "sad" } } } },
	fx = function(_, _, api)
		local p, m = porchB(api, true)
		local g = glowB(api, 1, "R", 1, 0.6)
		return function(t) p(t, 23.6) m.show("Cushion", false) g(t) api.set("101_Porch").Calendar.Page:FindFirstChildWhichIsA("SurfaceGui").Day.Text = 31 end
	end }

scene[36] = { look = "cosy", len = 4.1, lamp = 1, tone = COOLB, sets = { "101_NellRoom", "101_Wall", "101_Phone" }, -- she says it; his face on her phone gives in; then she laughs
	cam = { { 0, V(2895.5, 3.5, 6.4), V(2897.7, 3.15, 0), 40 }, { 2.3, V(2895.9, 3.4, 5.2), V(2897.75, 3.25, 0), 38, ease = "linear" }, { 2.301, V(2650, 9.4, 21), V(2650, 9.5, 0), 40, cut = true }, { 3.3, V(2650, 9.6, 18.8), V(2650, 9.7, 0), 40, ease = "linear" }, { 3.301, V(2896, 3, 5.6), V(2897.95, 3.05, 0), 38, cut = true }, { 4.1, V(2896.1, 3, 5.1), V(2897.95, 3.05, 0), 38 } },
	actors = { { who = "Nell", at = { 2897.8, 0, 0, -14 }, seat = 0, pose = TALKB, face = "neutral", look = { 8, 5 }, hold = { L = "PhoneN101" }, talk = true, act = { { "laugh", 3.42, 4.3, 0.9 } },
		keys = { { 0.5, part = { N = { 4, 0, 8 }, W = { 6 } }, soft = true, dur = 0.7 }, { 1.5, face = "smile" }, { 3.3, look = { -2, 0 } }, { 3.4, face = "happy", part = { W = { 7 }, N = { -2, 0, 8 }, RS = { 44, -24 }, RE = 124 }, dur = 0.4 } } } },
	fx = function(_, _, api)
		local n = nellB(api)
		local g = glowB(api, 1, "L", 1, 1)
		local s = api.screen(api.set("101_Phone").Screen, "call", { who = "Tavi", faces = { { 0, "sad" }, { 2.6, "shocked" }, { 2.85, "smile" }, { 3.05, "happy" } }, start = 4412, selfFace = "smile", bright = 0.8 })
		return function(t) n(t, 23.6) g(t) s(t) api.set("101_NellRoom").Calendar.Page:FindFirstChildWhichIsA("SurfaceGui").Day.Text = 31 end
	end }

scene[37] = { look = "cosy", len = 3.7, lamp = 0.9, tone = function(t) local u = math.clamp((t - 2.4) / 0.8, 0, 1) return { sat = -0.14 * (1 - u), tint = COOLB.tint:Lerp(Color3.new(1, 1, 1), u) } end, sets = { "101_Porch", "101_Wall" },
	cam = { { 0, V(2904.2, 3.1, 6), V(2902.3, 3.15, 0), 38 }, { 2.4, V(2903.5, 3.05, 4.3), V(2902.3, 3.2, 0), 38 }, { 3.7, V(2903.35, 3.05, 3.8), V(2902.3, 3.25, 0), 37, ease = "out" } },
	actors = { { who = "Tavi", at = { 2902.2, 0, 0, 16 }, seat = 0, pose = withB(TALKB, { RS = { 30, 0 }, RE = 60, LS = { 70, 22 }, LE = 30 }), face = "tear", look = { 10, 18 }, talk = true,
		keys = { { 0.28, part = { N = { 12, 0, 4 } }, soft = true }, { 0.85, look = "cam", part = { N = { 2 } }, soft = true, dur = 0.5 }, { 2.3, face = "shy" }, { 2.6, face = "smile", part = { N = { 2, 0, 7 } }, soft = true, dur = 0.6 } },
		reach = { { "R", 0.04, 0.24, eyeB(1, 0.66, 0.2, -0.7), over = 0.12 }, { "R", 0.3, 0.76, function(t, api) return api.head(1) * V(0.52 + 0.14 * math.cos(t * 9), 0.02, -0.72) end, over = 0.12 }, { "R", 0.8, 0.94, eyeB(1, 0.66, 0.15, -0.7), over = 0.14 } } } },
	fx = function(f, models, api)
		local p, m = porchB(api, true)
		local glasses = glassesB(f, models[1], api)
		local g = api.fx("glow", { at = V(2903.2, 2.9, 3.2), face = function() return api.head(1).Position end, power = 1 })
		return function(t)
			p(t, 23.7) m.show("Cushion", false) g(t)
			local up = api.ease(t, 0.04, 0.24) * (1 - api.ease(t, 0.78, 0.94))
			local off = api.ease(t, 0.78, 0.94)
			glasses(0.52 * up - 0.05 * off, 0.1 * up, 22 * up, 9 * off)
		end
	end }

return scene
