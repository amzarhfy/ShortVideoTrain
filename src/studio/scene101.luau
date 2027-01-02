-- Episode 101, "See you tomorrow": the 52 shots (the format is explained in stage101.luau). Helpers ending in A belong to shots 1-18, B to 19-37, C to 38-52.
local scene = {}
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

-- pages fly, coins drop, and under them the two of them call, night after night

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
		local months = { "APRIL", "MAY", "JUNE", "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER" }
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
			phone:PivotTo(screenAtC(VC(2910.6, 3.6 + 0.03 * math.sin(t * 2.3) - 0.9 * api.ease(t, 1.3, 1.65), 4.5), VC(0.45, 0.02, 1)))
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
	cam = { { 0, VC(2914.6, 0.8, -21), VC(2915.9, 2.6, -7), 44 }, { 0.72, VC(2914.5, -0.1, -22.2), VC(2915.9, 0.4, -13), 52, ease = "linear" }, { 0.74, VC(2915.8, 2.4, -6), VC(2915.6, -0.9, -19), 46, cut = true }, { 1.35, VC(2914.8, 2, -10), VC(2914, 0.9, -24), 50, ease = "linear" }, { 2.2, VC(2913.4, 1.2, -12), VC(2913.2, 2, -28), 58, ease = "out" } },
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
