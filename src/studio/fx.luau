-- Installs ModuleScript ReplicatedStorage.FX, then checks it. require(FX).KIND(folder, options) builds the effect inside `folder`
-- and returns step(t): a pure function of t seconds, so any t in any order gives the same picture. Everything lives in `folder`:
-- destroy it and nothing is left, take it out of the workspace and the effect is hidden. Options are listed above each kind.
-- Every kind also takes `seed`. Before t = 0 an effect shows its starting picture; after its end it keeps its last, still moving gently.
local rs = game:GetService("ReplicatedStorage")
local old = rs:FindFirstChild("FX")
if old then old:Destroy() end
local m = Instance.new("ModuleScript")
m.Name = "FX"
m.Source = [==[
local V3, CF, ang, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, clamp, noise, exp = math.sin, math.cos, math.pi, math.clamp, math.noise, math.exp
local RED, HOT, CLOTH, BLOOD = rgb(255, 22, 36), rgb(255, 64, 62), rgb(160, 10, 24), rgb(120, 4, 14)
local RUBBER, STRING, GOLD, PORCELAIN = rgb(214, 22, 30), rgb(172, 160, 150), rgb(255, 160, 40), rgb(252, 214, 194)
local Neon, Smooth = Enum.Material.Neon, Enum.Material.SmoothPlastic
local UP = V3(0, 1, 0)
local FX = {}

-- Helpers ---------------------------------------------------------------------------------------------------
local function smooth(u)
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function spring(u) -- quick move with a small overshoot, settling by u = 1
	if u <= 0 then return 0 elseif u >= 1 then return 1 end
	return 1 - exp(-6 * u) * cos(u * 7.5) * (1 - u)
end
local function spin(t, slow, fast, build) -- angle turned while the speed climbs from slow to fast over `build` seconds
	if t <= 0 then return slow * t end
	local b = math.min(t, build)
	return slow * b + (fast - slow) * b * b / (2 * build) + fast * (t - b)
end
local function part(folder, size, color, material, mesh)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material, p.Anchored = size, color, material or Smooth, true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, material ~= Neon
	if mesh then
		local s = Instance.new("SpecialMesh")
		s.MeshType, s.Name, s.Parent = mesh, "Mesh", p
	end
	p.Parent = folder
	return p
end
local Ball = Enum.MeshType.Sphere

-- A run of n beams through n + 1 points. glow = 0 is cloth lit by the scene; above 0 it shines by that much.
local function ribbon(folder, n, color, glow)
	local hub = folder:FindFirstChild("Hub")
	if not hub then -- holds every attachment; it sits at the origin, so their positions are world positions
		hub = part(folder, V3(0.05, 0.05, 0.05), RED)
		hub.Name, hub.Transparency, hub.CFrame = "Hub", 1, CF()
	end
	local r = { n = n, from = {}, to = {}, beam = {} }
	for i = 1, n do
		local b = Instance.new("Beam")
		r.from[i], r.to[i] = Instance.new("Attachment"), Instance.new("Attachment")
		r.from[i].Parent, r.to[i].Parent = hub, hub
		b.Attachment0, b.Attachment1, b.FaceCamera, b.Segments, b.TextureSpeed = r.from[i], r.to[i], true, 12, 0
		b.Color, b.Transparency = ColorSequence.new(color), NumberSequence.new(0)
		b.LightInfluence, b.LightEmission, b.Brightness = glow > 0 and 0 or 1, glow > 0 and 0.5 or 0, math.max(1, glow)
		b.Parent = folder
		r.beam[i] = b
	end
	return r
end
-- p(s) gives the point and w(s) the width, for s = 0 to 1 along the ribbon. Without p it is hidden.
local function draw(r, p, w)
	local n = r.n
	if not p then
		for _, b in r.beam do b.Enabled = false end
		return
	end
	local pts, widths = {}, {}
	for i = 0, n do pts[i], widths[i] = p(i / n), math.max(0, type(w) == "number" and w or w(i / n)) end
	for i = 0, n do
		local d = (pts[math.min(i + 1, n)] - pts[math.max(i - 1, 0)]) / ((i == 0 or i == n) and 3 or 6)
		local size = d.Magnitude
		local x = size > 1e-5 and d / size or UP
		local y = x:Cross(math.abs(x.Y) > 0.95 and V3(1, 0, 0) or UP).Unit
		local lap = x * math.min(widths[i] * 0.15, size * 0.3) -- neighbours overlap a little, or a hairline gap shows at each joint
		if i > 0 then r.to[i].CFrame, r.beam[i].CurveSize1 = CFrame.fromMatrix(pts[i] + lap, x, y), size end
		if i < n then r.from[i + 1].CFrame, r.beam[i + 1].CurveSize0 = CFrame.fromMatrix(pts[i] - lap, x, y), size end
	end
	for i, b in r.beam do
		b.Width0, b.Width1 = widths[i - 1], widths[i]
		b.Enabled = widths[i - 1] + widths[i] > 0.002
	end
end
local function fade(r, f) -- see-through along the ribbon: f(s) from 0 to 1
	for i, b in r.beam do b.Transparency = NumberSequence.new(clamp(f((i - 1) / r.n), 0, 1), clamp(f(i / r.n), 0, 1)) end
end
local function tint(r, c)
	for _, b in r.beam do b.Color = ColorSequence.new(c) end
end

-- The film's red balloon (same as stage.luau). put(cframe, grow, squash) places it and returns where the string is tied.
local function balloon(folder, scale)
	local b = part(folder, V3(1.5, 1.8, 1.5) * scale, RUBBER, nil, Ball)
	b.Name, b.Reflectance = "Balloon", 0.06
	local knot = part(folder, V3(0.22, 0.22, 0.22) * scale, rgb(160, 12, 20), nil, Ball)
	knot.Name = "Knot"
	return function(cf, grow, squash)
		grow = grow or 1
		local seen = grow > 0.01
		b.Transparency, knot.Transparency = seen and 0 or 1, seen and 0 or 1
		b.CFrame, b.Mesh.Scale = cf, (squash or V3(1, 1, 1)) * math.max(0.01, grow)
		local tie = cf * V3(0, -0.95 * scale * grow * (squash and squash.Y or 1), 0)
		knot.Position = tie
		return tie
	end
end

local function spline(points) -- smooth curve through the points: f(s), s = 0 to 1 by length, and the length
	local n, cum = #points, { 0 }
	for i = 2, n do cum[i] = cum[i - 1] + (points[i] - points[i - 1]).Magnitude end
	local total = cum[n]
	return function(s)
		local d, i = clamp(s, 0, 1) * total, 1
		while i < n - 1 and cum[i + 1] < d do i += 1 end
		local u = (d - cum[i]) / math.max(1e-6, cum[i + 1] - cum[i])
		local a, b, c, e = points[i - 1] or points[i], points[i], points[i + 1], points[i + 2] or points[i + 1]
		return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - e) * u * u + (3 * b - a - 3 * c + e) * u ^ 3)
	end, total
end

-- snip: a string is cut. { at = where it is cut, hold = lower end of the string, balloon = middle of the balloon, scale = 1,
--   drift = Vector3 it floats along, studs a second (0.5, 0, -1) }. Cut at t = 0; before that it hangs there whole. ------------------
function FX.snip(folder, o)
	local put, scale, drift = balloon(folder, o.scale or 1), o.scale or 1, o.drift or V3(0.5, 0, -1)
	local upper, lower = ribbon(folder, 16, STRING, 0), ribbon(folder, 5, STRING, 0)
	local seed, rays = o.seed or 1, {}
	for i = 1, 8 do rays[i] = part(folder, V3(0.05, 0.05, 1), GOLD, Neon, Ball) end
	local spark = part(folder, V3(1, 1, 1), rgb(255, 232, 170), Neon, Ball)
	local tie0 = o.balloon - V3(0, 0.95 * scale, 0)
	local len = (tie0 - o.at).Magnitude
	local trail = drift.Magnitude > 0 and drift.Unit or V3(0, 0, 0)
	return function(t)
		local c = math.max(t, 0)
		local rise = 2.6 * (c + (exp(-1.6 * c) - 1) / 1.6) -- starts from rest
		local sway = V3(noise(t * 0.5, seed), noise(t * 0.5, seed + 3) * 0.5, noise(t * 0.45, seed + 6)) * 0.5
		local far = drift * (c + (exp(-c) - 1))
		local tie = put(CF(o.balloon + sway + far + UP * rise) * ang(sway.Z * 0.4, seed, -sway.X * 0.4 - 0.18 * sin(c * 5) * exp(-c * 1.5)))
		-- upper string: slack for a moment, then it winds into a red ribbon
		local k, turn = smooth(c / 0.9), c * 2.2
		local axis = (o.at - tie0).Unit:Lerp(-UP, k)
		draw(upper, function(s)
			local a, r = s * 9 - turn, k * 0.3 * scale * smooth(s * 2) * (1 - 0.35 * s)
			if c == 0 then return tie:Lerp(o.at, s) end
			return tie + axis * (len * s * (1 + 0.25 * k)) + V3(cos(a) * r, 0, sin(a) * r) - trail * (s * s * k * 0.5)
		end, function(s)
			return 0.035 + k * (0.1 + 0.05 * cos(s * 18 - turn)) * smooth((1 - s) * 5) -- the twist shows as it narrows and widens
		end)
		tint(upper, STRING:Lerp(CLOTH, k))
		-- lower string: drops limp from the hold, and slips away
		local f = smooth(c / 0.5)
		local low = (o.at - o.hold).Magnitude * (1 - smooth((c - 0.5) / 0.7))
		draw(lower, low > 0.01 and function(s)
			local up = o.hold:Lerp(o.hold + (o.at - o.hold).Unit * low, s)
			local down = o.hold + V3(0.15 * sin(s * 3), 0.08 * sin(s * pi) - s * 0.9, 0.15 * s) * low
			return up:Lerp(down, f)
		end or nil, 0.035)
		-- flash
		local age = t / 0.3
		local on = age >= 0 and age < 1
		spark.Transparency = on and 0.15 + 0.85 * age or 1
		spark.Mesh.Scale, spark.Position = V3(1, 1, 1) * (on and 0.26 * (1 - age) + 0.03 or 0.01), o.at
		for i, p in rays do
			local cf = CF(o.at) * ang(0, 0, i * pi / 4 + 0.3) * ang(0, pi / 2 + (i % 3 - 1) * 0.4, 0)
			local reach = (i % 2 == 0 and 1.5 or 0.9) * (on and 1 - (1 - age) ^ 3 or 0)
			p.Transparency = on and age ^ 2 or 1
			p.Mesh.Scale, p.CFrame = V3(1.3 * (1 - age * 0.8), 1.3 * (1 - age * 0.8), math.max(0.01, reach * 0.7)), cf * CF(0, 0, -reach * 0.65)
		end
	end
end

-- swarm: balloons crowd a window from outside. { cf = middle of the glass's outer face, turned so its LookVector points into the
--   room, width, height, count = 40, from = 8 already there at t = 0, grow = 4 seconds until all have come, scale = 1 }. ------------
function FX.swarm(folder, o)
	local count, from, grow = o.count or 40, o.from or 8, o.grow or 4
	local r = Random.new(o.seed or 3)
	local w, h, all = o.width, o.height, {}
	local R = math.sqrt(w * h / count / 1.9) * (o.scale or 1) -- radius at which they overlap a little
	for i = 1, count do
		all[i] = { x = r:NextNumber(-0.5, 0.5) * w, y = r:NextNumber(-0.5, 0.5) * h, k = r:NextNumber(0.85, 1.2), seed = r:NextNumber(0, 90) }
	end
	for _ = 1, 60 do -- push neighbours apart until they are packed
		for i, a in all do
			for j = i + 1, count do
				local b = all[j]
				local dx, dy = b.x - a.x, (b.y - a.y) * 0.85
				local d, want = math.sqrt(dx * dx + dy * dy) + 1e-4, R * (a.k + b.k) * 0.95
				if d < want then
					local push = (want - d) / d * 0.25
					a.x, a.y, b.x, b.y = a.x - dx * push, a.y - dy * push, b.x + dx * push, b.y + dy * push
				end
			end
			a.x, a.y = clamp(a.x, -w / 2, w / 2), clamp(a.y, -h / 2, h / 2)
		end
	end
	for i, a in all do
		a.scale = R * a.k / 0.75
		a.put, a.string = balloon(folder, a.scale), ribbon(folder, 2, STRING, 0)
		a.glint = part(folder, V3(0.24, 0.4, 0.06) * a.scale, rgb(255, 196, 200), nil, Ball)
		a.born = i <= from and -9 or (i - from) / math.max(1, count - from) * grow - 0.8
		a.deep = R * (0.6 * a.k + (i % 3) * 0.35)
	end
	return function(t)
		local look = V3(noise(t * 0.35, 1), noise(t * 0.3, 2), 0) -- they lean together, as if watching someone
		for _, a in all do
			local u = clamp((t - a.born) / 1.1, 0, 1)
			local come = 1 - (1 - u) ^ 3
			local press = math.max(0, sin(t * 1.3 + a.seed)) ^ 3 * 0.12 * come + 0.5 * sin(u * pi) * (u > 0.6 and 0.3 or 0)
			local nudge = V3(noise(t * 0.6, a.seed), noise(t * 0.5, a.seed + 5), 0) * 0.35 * R
			local squash = V3(1 + press * 0.5, 1 + press * 0.5, 0.6 - press)
			local pos = V3(a.x, a.y, a.deep + R * 0.1) + nudge + V3(a.x * 0.3, -2.5 - h * 0.4, 5) * (1 - come)
			local cf = o.cf * CF(pos) * ang(look.Y * 0.5, look.X * 0.6, nudge.X * 0.5 + noise(a.seed, 1) * 0.5)
			local tie = a.put(cf, u > 0 and 0.35 + 0.65 * come or 0, squash)
			local gx, gy = 0.3 * a.scale * (1 - look.X), 0.42 * a.scale * (1 + look.Y * 0.6)
			a.glint.Transparency = u > 0.5 and 0 or 1 -- anything see-through vanishes behind a Glass pane
			a.glint.CFrame = cf * CF(-gx, gy, -0.63 * a.scale * squash.Z) * ang(0.5, 0.4, -0.45)
			draw(a.string, u > 0 and function(s)
				return tie + V3(noise(t * 0.5, a.seed, s) * s, -s * 2.4 * a.scale, 0) + o.cf.LookVector * (-0.3 * s)
			end or nil, 0.035)
		end
	end
end

-- thread: a glowing thread draws itself. { points = { Vector3, ... }, length = 2 seconds, width = 0.07, glow = 1.8,
--   drop = { from = Vector3, to = the spot on the cloth, when = 0, size = 0.16 } }. The drop swells, falls, blots (flat, facing up) and
--   is drunk by the nearest bit of thread, which must be drawn by then: that starts about 1.1 s after `when` and takes 1 s. ----------------
function FX.thread(folder, o)
	local length, width, glow = o.length or 2, o.width or 0.07, o.glow or 1.8
	local path, total = spline(o.points)
	local n = clamp(math.ceil(total / 0.35), 8, 40)
	local halo, core = ribbon(folder, n, RED, glow), ribbon(folder, n, HOT, glow * 2)
	local tip = part(folder, V3(1, 1, 1), rgb(255, 90, 80), Neon, Ball)
	local pulse = ribbon(folder, 6, HOT, glow * 1.3)
	local d, bead, blot, sip, near = o.drop, nil, nil, nil, 0
	if d then
		bead, blot, sip = part(folder, V3(1, 1, 1), BLOOD, nil, Ball), part(folder, V3(1, 1, 1), BLOOD, nil, Ball), ribbon(folder, 6, rgb(150, 6, 18), 0)
		bead.Reflectance, blot.Reflectance = 0.1, 0.05
		local best = math.huge
		for i = 0, 60 do
			local gap = (path(i / 60) - d.to).Magnitude
			if gap < best then best, near = gap, i / 60 end
		end
	end
	return function(t)
		local u = clamp(t / length, 0, 1)
		local done = u * u * (3 - 2 * u) * 0.5 + u * 0.5
		local beat = 1 + 0.12 * sin(t * 3)
		local drunk = d and smooth((t - (d.when or 0) - 1.9) / 0.5) or 0
		if done > 0 then
			local at = function(s) return path(s * done) + UP * (noise(t * 0.6, s * done * total * 0.6, 4) * 0.05 * sin(s * pi)) end
			draw(core, at, width * 0.3 * beat * (1 + drunk * 0.4))
			draw(halo, at, width * beat * (1 + drunk * 0.4))
		else
			draw(core) draw(halo)
		end
		local live = done > 0 and 1 - smooth((t - length) / 0.5) or 0
		tip.Transparency = live > 0 and 0 or 1
		tip.Position, tip.Mesh.Scale = path(done), V3(1, 1, 1) * math.max(0.01, width * (1.9 + 0.4 * sin(t * 21)) * live)
		if not d then return draw(pulse) end
		-- drop: swell, fall, blot, drink
		local size, c = d.size or 0.16, t - (d.when or 0)
		local swell, fall = smooth(c / 0.45), clamp((c - 0.45) / 0.35, 0, 1)
		bead.Transparency = c > 0 and fall < 1 and 0 or 1
		bead.Position = d.from:Lerp(d.to, fall * fall) - UP * size * 0.5 * (1 - fall)
		bead.Mesh.Scale = V3(1 - 0.25 * fall, 1 + 0.5 * fall * (1 - fall) * 4, 1 - 0.25 * fall) * size * math.max(0.01, swell)
		local hit, drink = spring((c - 0.8) / 0.4), smooth((c - 1.15) / 0.9)
		local left = hit * (1 - drink)
		blot.Transparency = left > 0.01 and 0 or 1
		blot.Position, blot.Mesh.Scale = d.to, V3(size * 3.4, 0.03, size * 3) * math.max(0.01, left)
		local reach, home = smooth((c - 1) / 0.3), path(near)
		draw(sip, c > 1 and c < 2.15 and function(s)
			local start = d.to:Lerp(home, smooth((c - 1.85) / 0.3))
			return start:Lerp(home, s * reach) + UP * (0.25 * (home - d.to).Magnitude * sin(s * reach * pi) * (1 - smooth((c - 1.85) / 0.3)))
		end or nil, function(s) return size * (0.9 * (1 - s) ^ 2 + 0.22 + 0.25 * math.max(0, sin(s * 14 - c * 16))) * (1 - smooth((c - 1.95) / 0.2)) end)
		-- the swallow runs on along the thread, both ways it ends at the far end
		local run = (c - 1.9) / 0.9
		draw(pulse, run > 0 and run < 1 and function(s)
			return path(near + (1 - near) * run + (s - 0.5) * 0.9 / total)
		end or nil, function(s) return width * 2.2 * sin(s * pi) * sin(clamp(run, 0, 1) * pi) ^ 0.5 end)
	end
end

-- rise: a balloon comes up from behind someone. { from = Vector3 hidden behind them, to = where it stops, hold = where its string is
--   tied (from), length = 4, scale = 1.2 }. Nothing shows before t = 0. --------------------------------------------------------------
function FX.rise(folder, o)
	local scale, length, hold, seed = o.scale or 1.2, o.length or 4, o.hold or o.from, o.seed or 5
	local put, string = balloon(folder, scale), ribbon(folder, 10, STRING, 0)
	local full = (o.to - V3(0, 0.95 * scale, 0) - hold).Magnitude
	return function(t)
		local u = clamp(t / length, 0, 1)
		local e = u * u * u * (u * (u * 6 - 15) + 10)
		local sway = V3(noise(t * 0.45, seed), noise(t * 0.4, seed + 2) * 0.4, noise(t * 0.4, seed + 4)) * 0.6 * e
		local tie = put(CF(o.from:Lerp(o.to, e) + sway + V3(0.25 * sin(e * 5) * (1 - e), 0, 0)) * ang(sway.Z * 0.3, seed, -sway.X * 0.4 - 0.1 * sin(e * 5) * (1 - e)), smooth(t / (length * 0.3)))
		local slack = math.max(0, full - (tie - hold).Magnitude) * 0.45
		draw(string, t > 0 and function(s)
			return hold:Lerp(tie, s) + V3(sin(s * 7 + t * 0.7) * 0.22 * sin(s * pi) * slack, -sin(s * pi) * slack * 0.8, 0)
		end or nil, 0.04)
	end
end

-- storm: red thread whips round `center` (the floor under her). { center, height = 17, radius = 5, build = 4, face = 4.6 studs above
--   the floor, a band the threads keep thin so her face shows, balloons = 9 }. It builds for `build` seconds, then goes on for ever. ----
function FX.storm(folder, o)
	local c, H, R, build, face = o.center, o.height or 17, o.radius or 5, o.build or 4, o.face or 4.6
	local r = Random.new(o.seed or 7)
	local function radius(y) -- narrow at her feet, open at the top
		return R * (0.5 + 0.5 * clamp(y / H, 0, 1) ^ 1.2)
	end
	local function clear(y) return 0.16 + 0.84 * smooth((math.abs(y - face) - 0.7) / 1.3) end
	local function ends(y) return smooth((y + 0.2) / 1) * smooth((H - y) / 3) end
	local function at(a, rad, y) return c + V3(cos(a) * rad, y, sin(a) * rad) end

	local rings = {} -- the wide bands: each level is two arcs, tilted, chasing each other
	for i, y in { 0.5, 1.7, 2.6, 7.4, 8.8, 10.4, 12.2, 14.2 } do
		for side = 0, 1 do
			local k = { y = y * H / 17, a = i * 1.9 + side * pi, arc = r:NextNumber(1.9, 2.7), tilt = r:NextNumber(0.1, 0.3), lean = r:NextNumber(0, 6),
				fast = r:NextNumber(0.85, 1.25), born = build * (0.08 * i + side * 0.06), wide = r:NextNumber(0.2, 0.42), seed = r:NextNumber(0, 50) }
			k.halo, k.core = ribbon(folder, 7, RED, 1.8), ribbon(folder, 7, HOT, 4)
			fade(k.halo, function(s) return 0.3 + 0.7 * s ^ 1.3 end)
			fade(k.core, function(s) return s ^ 2 end)
			table.insert(rings, k)
		end
	end
	local climbers = {} -- threads winding up the whole column
	for i = 1, 12 do
		local k = { a = i * 2.4, phase = i * 0.618 % 1, span = r:NextNumber(3, 6), twist = r:NextNumber(0.55, 0.9), rate = r:NextNumber(0.5, 0.9),
			out = r:NextNumber(0.75, 1.25), born = build * i * 0.035, wide = i % 3 == 0 and 0.15 or 0.06, seed = i * 7 }
		k.line = ribbon(folder, 8, i % 3 == 0 and RED or HOT, 4)
		fade(k.line, function(s) return 0.9 * s ^ 2 end)
		climbers[i] = k
	end
	local bits = {} -- needles of light carried round
	for i = 1, 56 do
		bits[i] = { part = part(folder, V3(0.045, 0.045, r:NextNumber(0.3, 1)), i % 4 == 0 and rgb(255, 50, 60) or RED, Neon), a = r:NextNumber(0, 7), phase = r:NextNumber(),
			out = r:NextNumber(0.7, 1.35), fast = r:NextNumber(0.9, 1.5), rate = r:NextNumber(0.3, 0.9), born = r:NextNumber(0.1, 0.8) * build }
	end
	local pulled = {} -- balloons dragged in by their strings until they burst into ribbon
	for i = 1, o.balloons or 9 do
		local k = { a = i * 2.39996, y = H * (0.45 + 0.42 * (i * 0.618 % 1)), burst = build * (0.35 + 0.65 * (i / (o.balloons or 9))), seed = i * 11 }
		k.scale = r:NextNumber(0.9, 1.25)
		k.put, k.string, k.flash = balloon(folder, k.scale), ribbon(folder, 5, RED, 1.8), part(folder, V3(1, 1, 1), rgb(255, 40, 50), Neon, Ball)
		k.tails, k.scraps = {}, {}
		for j = 1, 3 do
			k.tails[j] = ribbon(folder, 8, j == 2 and RED or CLOTH, j == 2 and 1.2 or 0)
			k.scraps[j] = part(folder, V3(0.4, 0.06, 0.3), RUBBER, nil, Ball)
		end
		pulled[i] = k
	end

	return function(t)
		local turn = spin(t, 0.7, 3.4, build)
		for _, k in rings do
			local u = (t - k.born) / (build * 0.3)
			local come, rad = smooth(u), radius(k.y)
			local a0 = k.a + turn * k.fast
			local function p(s)
				local a = a0 - s * k.arc * (0.25 + 0.75 * come)
				local rr = rad * (1 + 1.6 * (1 - come) + 0.1 * sin(a * 2 + k.seed) + 0.12 * s)
				return at(a, rr, k.y + k.tilt * rr * sin(a - k.lean) + noise(t * 0.8, k.seed, s) * 0.5)
			end
			local function w(s) return k.wide * (1 - s) ^ 0.6 * smooth(s * 7 + 0.12) * come * clear(p(s).Y - c.Y) end
			draw(k.halo, u > 0 and p or nil, w)
			draw(k.core, u > 0 and p or nil, function(s) return w(s) * 0.3 end)
		end
		for _, k in climbers do
			local come = smooth((t - k.born) / (build * 0.35))
			local head = ((spin(t, 0.15, 0.55, build) * k.rate + k.phase) % 1) * (H + k.span)
			draw(k.line, come > 0 and function(s)
				local y = head - s * k.span
				local a = k.a + turn * 0.9 + y * k.twist
				return at(a, radius(y) * k.out * (1 + 2 * (1 - come)) + noise(t, k.seed, s * 3) * 0.5, y)
			end or nil, function(s)
				local y = head - s * k.span
				return k.wide * come * ends(y) * clear(y) * smooth(s * 6 + 0.1) * (1 - s * 0.7)
			end)
		end
		for _, k in bits do
			local come = smooth((t - k.born) / 0.8)
			local y = ((spin(t, 0.1, 0.5, build) * k.rate + k.phase) % 1) * H
			local a, rad = k.a + turn * k.fast, radius(y) * k.out
			local show = come * ends(y)
			k.part.Transparency = show > 0.05 and 1 - math.min(1, show) * 0.9 or 1
			local pos = at(a, rad * (1 + 1 - come), y)
			k.part.CFrame = CFrame.lookAt(pos, pos + V3(-sin(a), 0.35, cos(a)))
		end
		for _, k in pulled do
			local u, age = clamp(t / k.burst, 0, 1), t - k.burst
			local function where(time) -- path of the balloon until it bursts
				local v = clamp(time / k.burst, 0, 1)
				local a = k.a + spin(time, 0.1, 2, build) * 0.8
				return at(a, R * (1.5 - 0.95 * v ^ 2.2), k.y - 1.2 * v * v), a
			end
			local pos, a = where(math.min(t, k.burst))
			local pull = (c + V3(0, 2.4, 0) - pos).Unit
			local shake = V3(noise(t * 6, k.seed), noise(t * 6, k.seed + 2), noise(t * 6, k.seed + 4)) * 0.5 * u ^ 3
			local tie = k.put(CF(pos + shake) * CFrame.fromMatrix(V3(), (-pull):Cross(V3(0.1, 0.2, 1)).Unit, -pull), age < 0 and 1 or 0, V3(1 - 0.18 * u ^ 3, 1 + 0.3 * u ^ 3, 1 - 0.18 * u ^ 3))
			-- its string runs to her, bowed by the wind
			local whip = clamp(age / 0.3, 0, 1)
			local chest = c + V3(cos(a) * 0.7, 2.4, sin(a) * 0.7)
			local function line(s)
				local e = smooth(t / (build * 0.25))
				local free = tie - UP * (s * 3) + V3(sin(s * 4 + t * 3) * 0.3, 0, 0)
				local q = tie:Lerp(chest, whip + (1 - whip) * s)
				return free:Lerp(q + V3(-sin(a), 0.2, cos(a)) * (-1.6 * sin(s * pi) * (1 - u ^ 2) + noise(t * 4, s * 3, k.seed) * 0.4 * sin(s * pi)), e)
			end
			draw(k.string, whip < 1 and line or nil, function(s) return 0.055 * clear(line(s).Y - c.Y) end)
			local hot = age >= 0 and age < 0.16 and age / 0.16 or nil
			k.flash.Transparency = hot and 0 or 1
			k.flash.Position, k.flash.Mesh.Scale = pos, V3(1, 1, 1) * (hot and (1 - hot) ^ 0.5 + 0.02 or 0.01)
			local after = math.max(age, 0)
			local open = 1 - exp(-4 * after)
			for j, tail in k.tails do -- ribbons spring out of the burst, then join the whirl
				local rad0 = R * 0.55
				local a1 = a + (spin(math.max(t, k.burst), 0.7, 3.4, build) - spin(k.burst, 0.7, 3.4, build)) * 0.8 + (j - 2) * 0.5 * open
				local y1 = k.y - 1.2 + (j - 2) * 1.7 * open + sin(after * 0.8 + k.seed) * 0.7 * open
				local grow = rad0 + (radius(y1) * (0.85 + 0.2 * j) - rad0) * open
				draw(tail, age > 0 and function(s)
					local ca = s * 8 + after * 3 + j
					local curl = 0.32 * open * smooth(s * 3)
					return at(a1 - s * 1.35 * open, grow + cos(ca) * curl, y1 + sin(ca) * curl - s * 0.5 * open)
				end or nil, function(s) return (0.16 + 0.1 * cos(s * 8 + after * 2 + j)) * smooth((1 - s) * 4) * smooth(s * 8 + 0.2) * open * clear(y1 - s * 0.5) end)
				local scrap = k.scraps[j]
				local sa = a + (j - 2) * 2
				scrap.Transparency = age > 0 and age < 1.1 and 0 or 1
				scrap.CFrame = CF(pos + V3(cos(sa) * 5, 3 - j, sin(sa) * 5) * (1 - exp(-2 * after)) * 0.6 - UP * 5 * after * after) * ang(after * 9 + j, after * 7, j)
				scrap.Mesh.Scale = V3(1, 1, 1) * math.max(0.01, 1 - (after / 1.1) ^ 3)
			end
		end
	end
end

-- pull: strings turn to point at one centre. { starts = { Vector3, ... } the end that stays put (a balloon's knot), center, hang = 2.5
--   studs of loose string below it, length = 2 until all are taut, reach = 0.35: how much of the way to the centre they stretch by
--   then, 1 touches it, balloon = scale to draw a balloon on every start }. At t = 0 they hang loose and grey. ---------------------------
function FX.pull(folder, o)
	local hang, length, reach = o.hang or 2.5, o.length or 2, o.reach or 0.35
	local r, all = Random.new(o.seed or 9), {}
	for i, p in o.starts do
		all[i] = { p = p, line = ribbon(folder, 4, STRING, 2.5), late = r:NextNumber(0, 0.45) * length, seed = r:NextNumber(0, 90), put = o.balloon and balloon(folder, o.balloon) }
	end
	return function(t)
		for _, k in all do
			local u = (t - k.late) / (length * 0.55)
			local turned, hot = spring(u), smooth(u * 1.2)
			local sway = V3(noise(t * 0.5, k.seed), 0, noise(t * 0.45, k.seed + 3)) * 0.5 * (1 - hot)
			local to = o.center - k.p
			local dir = (-UP + sway):Lerp(to.Unit, turned).Unit
			local long = hang + (math.max(hang, to.Magnitude * reach) - hang) * smooth(u - 0.15)
			if k.put then k.put(CF(k.p + dir * 0 + to.Unit * 0.25 * hot + UP * 0.95 * o.balloon) * ang(0, k.seed, 0)) end
			draw(k.line, function(s)
				local bow = (1 - hot) * sin(s * 5 + t * 1.2 + k.seed) * 0.2 + hot * sin(s * pi) * sin(t * 38 + k.seed) * 0.03
				return k.p + to.Unit * 0.25 * hot + dir * (long * s) + V3(bow, 0, bow * 0.6)
			end, 0.035 + 0.05 * hot)
			tint(k.line, rgb(110, 98, 92):Lerp(RED, hot))
		end
	end
end

-- shard: a piece of her porcelain face falls and breaks. { at = CFrame on the face with LookVector pointing out of it (a head's own
--   front), floor = y of the floor, size = 0.55, color = the Seamstress's skin, fall = 0.9 seconds in the air, threads = 7 }. It comes loose over the first 0.35 s.
--   Her head sways, so pass its face along: step(t, at) with the same kind of CFrame keeps the hole and threads on it. -------------------
function FX.shard(folder, o)
	local size, fall, r = o.size or 0.55, o.fall or 0.9, Random.new(o.seed or 2)
	local top = typeof(o.at) == "Vector3" and CF(o.at) * ang(0, pi, 0) or o.at
	local rim, pieces, hole = {}, {}, {}
	for i = 0, 7 do -- a jagged outline, cut into 8 slices from an off-centre point
		local a = i * pi / 4 + r:NextNumber(-0.22, 0.22)
		rim[i] = V3(cos(a), sin(a) * 1.2, 0) * size * 0.5 * r:NextNumber(0.72, 1.15)
	end
	local heart, thick = V3(0.06, 0.05, 0) * size, 0.07 * size + 0.02
	for i = 0, 7 do
		local a, b, c = heart, rim[i], rim[(i + 1) % 8]
		local k = { mid = (a + b + c) / 3, wedges = {}, flip = i % 3 == 2 and pi or 0, spin = r:NextNumber(-7, 7), turn = r:NextNumber(-2, 2), speed = r:NextNumber(0.7, 1.9) * size * 1.2, hop = r:NextNumber(0.2, 0.34) }
		k.out = ((b + c) / 2 - heart).Unit
		-- a triangle is two wedges standing on its longest side
		local ab, ac, bc = b - a, c - a, c - b
		if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
		ab, ac, bc = b - a, c - a, c - b
		local right = ac:Cross(ab).Unit
		local up, back = bc:Cross(right).Unit, bc.Unit
		for j, e in { ab, ac } do
			for layer = 0, 2 do -- white outside, dark red inside; 2 is the hole left in her face
				local w = Instance.new("WedgePart")
				w.Size = V3(layer == 0 and thick or layer == 1 and thick * 0.3 or 0.02, math.abs(ab:Dot(up)), math.abs(e:Dot(back)))
				w.Color, w.Material, w.Anchored, w.CanCollide, w.CanTouch, w.CanQuery = layer == 0 and (o.color or PORCELAIN) or layer == 1 and BLOOD or rgb(34, 2, 8), Smooth, true, false, false, false
				w.Reflectance = layer == 0 and 0.04 or 0
				w.Parent = folder
				local s = j == 1 and 1 or -1
				local lie = CFrame.fromMatrix(a + e / 2, right * s, up, back * s)
				if layer == 2 then table.insert(hole, { w, lie }) else table.insert(k.wedges, { w, CF(-k.mid + V3(0, 0, layer * thick * 0.6)) * lie }) end
			end
		end
		pieces[i + 1] = k
	end
	local threads, drips = {}, {}
	for i = 1, o.threads or 7 do
		local a = i * 2.39996
		threads[i] = { root = V3(cos(a), sin(a), 0) * size * 0.28 * math.sqrt(i / 7), long = size * r:NextNumber(0.7, 1.7), seed = i * 5, line = ribbon(folder, 5, RED, 1.3) }
	end
	for i = 1, 2 do drips[i] = part(folder, V3(0.07, 0.1, 0.07), BLOOD, nil, Ball) end
	local start = top.Position + top.LookVector * thick
	local land = V3(start.X, o.floor + thick, start.Z) + top.LookVector * size * 1.6
	local flat = CF(land) * top.Rotation * ang(pi / 2, 0, 0.5) -- face up on the floor
	return function(t, live)
		local top = live or top
		for _, h in hole do h[1].CFrame = top * h[2] end
		local loose, drop, hit = smooth(t / 0.35), clamp((t - 0.35) / fall, 0, 1), t - 0.35 - fall
		local whole = top * CF(0, 0, -0.01 - thick * (0.5 + loose * 1.5)) * ang(-0.35 * loose, 0, 0.12 * loose)
		local pos = V3(0, 0, 0)
		if drop > 0 then
			local a, b = whole.Position, land
			pos = V3(a.X + (b.X - a.X) * drop, a.Y + (b.Y - a.Y) * drop * drop, a.Z + (b.Z - a.Z) * drop)
			whole = CF(pos) * whole.Rotation:Lerp(flat.Rotation, smooth(drop)) * ang(2 * pi * smooth(drop), 0, 0)
		end
		for _, k in pieces do
			local cf = whole * CF(k.mid)
			if hit > 0 then
				local u = math.min(hit / (k.hop * 2), 1) -- one hop, then a short slide
				local slide = k.speed * (1 - exp(-3.5 * hit)) * 0.6
				local p = flat * (k.mid + k.out * slide)
				local settle = 1 - (1 - u) ^ 2
				cf = CF(p + UP * (4 * k.hop * u * (1 - u) * size * 2.2)) * ang(k.spin * u * (1 - u) + k.flip * settle, k.turn * settle, k.spin * 0.7 * u * (1 - u)) * flat.Rotation
			end
			for _, w in k.wedges do w[1].CFrame = cf * w[2] end
		end
		local bare = smooth((t - 0.15) / 0.6) -- the thread ends spill out of the hole
		for _, k in threads do
			draw(k.line, bare > 0.02 and function(s)
				local q = top * (k.root + V3(0, 0, -s * size * 0.35 * (1.6 - s)))
				return q + V3(noise(t * 0.7, k.seed, s * 1.5) * s * size * 0.7, -s * s * k.long * bare, noise(t * 0.6, k.seed + 3, s) * s * size * 0.3)
			end or nil, function(s) return (0.04 - 0.02 * s) * (size / 0.55) * bare end)
		end
		for i, p in drips do
			local age = (t - 0.9 - i * 0.55) % 1.3
			local k = threads[(i * 2 - 1) % #threads + 1]
			local from = top * (k.root + V3(0, 0, -size * 0.21)) - UP * k.long
			local y = from.Y - 9 * math.max(0, age - 0.3) ^ 2
			p.Transparency = t > 0.9 + i * 0.55 and y > o.floor and 0 or 1
			p.Position = V3(from.X, y, from.Z)
			p.Mesh.Scale = V3(1, 1, 1) * math.max(0.01, smooth(age / 0.3))
		end
	end
end

return FX
]==]
m.Parent = rs

-- Self-check: the same t gives the same picture in any order and in a fresh copy ------------------------------------------------
local fx = m:Clone()
fx.Parent = rs
local FX = require(fx)
fx:Destroy()
local V = Vector3.new
local O = V(1700, 0, 0)
local KINDS = {
	snip = { at = O + V(0, 6, 0), hold = O + V(0, 4, 0), balloon = O + V(0, 9, 0) },
	swarm = { cf = CFrame.new(O), width = 4, height = 5 },
	thread = { points = { O, O + V(1, 1, 0), O + V(3, 1, 0) }, drop = { from = O + V(2, 1, 0), to = O + V(2, 0, 0.5) } },
	rise = { from = O, to = O + V(0, 6, 0) },
	storm = { center = O },
	pull = { starts = { O + V(5, 8, 0), O + V(-5, 7, 2), O + V(0, 9, -6) }, center = O, balloon = 1 },
	shard = { at = O + V(0, 4.5, 0), floor = 0 },
}
local function picture(folder) -- everything that can be seen, as text
	local out = {}
	local function add(...)
		for _, v in { ... } do
			for _, n in if typeof(v) == "CFrame" then { v:GetComponents() } elseif typeof(v) == "Vector3" then { v.X, v.Y, v.Z } else { v } do
				table.insert(out, if type(n) == "number" then string.format("%.3f", n + 1e-7) else tostring(n))
			end
		end
	end
	for _, d in folder:GetChildren() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			add(d.Name, d.CFrame, d.Transparency, d.Color)
			if d:FindFirstChild("Mesh") then add(d.Mesh.Scale) end
		elseif d:IsA("Beam") and d.Enabled then
			add("Beam", d.Attachment0.CFrame, d.Attachment1.CFrame, d.CurveSize0, d.CurveSize1, d.Width0, d.Width1, d.Color, d.Transparency)
		else
			add("hidden")
		end
	end
	return table.concat(out, " ")
end
local report = {}
for kind, options in KINDS do
	local function fresh()
		local f = Instance.new("Folder")
		f.Name, f.Parent = "FXCheck", workspace
		return f, FX[kind](f, options)
	end
	local a, stepA = fresh()
	local times, first = { -1, 0, 1e-12, 0.13, 0.7, 1.5, 2.3, 3.1, 4.4, 9 }, {}
	for i, t in times do
		stepA(t)
		first[i] = picture(a)
		assert(not first[i]:find("nan") and not first[i]:find("inf"), kind .. " has a bad number at t = " .. t)
	end
	local b, stepB = fresh()
	for _, i in { 8, 2, 5, 1, 9, 10, 3, 7, 4, 6, 1, 8 } do
		stepA(times[i])
		stepB(times[i])
		assert(picture(a) == first[i], kind .. " depends on what was shown before, t = " .. times[i])
		assert(picture(b) == first[i], kind .. " differs in a fresh copy, t = " .. times[i])
	end
	local parts, beams = 0, 0
	for _, d in a:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 elseif d:IsA("Beam") then beams += 1 end
	end
	table.insert(report, `{kind} {parts} parts {beams} beams`)
	a:Destroy()
	b:Destroy()
	task.wait()
end
return "FX ok: " .. table.concat(report, "; ")
