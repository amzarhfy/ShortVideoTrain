-- Builds workspace.Legend: three pages of a dark storybook as layered paper cut-outs, and the giant shears that cut the last one.
-- Page1, Page2, Page3 stand at x = 1570, 1600 and 1630, middle at y = 8, facing +Z. The opening is 7.6 x 13.6, in a parchment frame.
-- Page3 is only Page3Left + Page3Right, already cut along a slanting line, so moving them apart needs no swap.
-- require(workspace.Legend.Slice)(t) plays the cut: a pure function of t. It poses whatever Legend model the script sits in.
local V, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local P2 = Vector2.new
local old = workspace:FindFirstChild("Legend")
if old then old:Destroy() end
local legend = Instance.new("Model")
legend.Name = "Legend"
legend.Parent = workspace

local RED, INK, PAPER, AGED = rgb(190, 12, 24), rgb(16, 9, 12), rgb(222, 186, 130), rgb(150, 100, 58)
local THICK = 0.12
local origin, group, cut -- the page being drawn: its middle, the model parts go into, and { left model, right model } while cutting
local CUT_A, CUT_B = P2(-0.55, -12), P2(0.75, 12) -- the cut, from below the page to above it (page coordinates, middle = 0, 0)

-- Paper: every shape is flat polygons in page coordinates at depth z ----------------------------------------------
local function dress(p, color, into)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Material, p.Color, p.Parent = true, false, false, false, Enum.Material.SmoothPlastic, color, into or group
	return p
end
local made = { {}, {} } -- wedges of the shape being cut, for each half of the page
local function wedges(a, b, c, z, color, into, half) -- a flat triangle is two wedges on its longest side
	local A, B, C = V(a.X, a.Y, 0), V(b.X, b.Y, 0), V(c.X, c.Y, 0)
	local ab, ac, bc = B - A, C - A, C - B
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then A, C = C, A elseif ac:Dot(ac) > bc:Dot(bc) then A, B = B, A end
	ab, ac, bc = B - A, C - A, C - B
	local n = ac:Cross(ab)
	if n.Magnitude < 1e-3 then return end
	local right = n.Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	for i, e in { ab, ac } do
		local long = math.abs(e:Dot(back))
		if long > 0.004 then
			local w = Instance.new("WedgePart")
			w.Size = V(THICK, math.abs(ab:Dot(up)), long)
			local s = i == 1 and 1 or -1
			w.CFrame = CF(origin + V(0, 0, z)) * CFrame.fromMatrix(A + e / 2, right * s, up, back * s)
			dress(w, color, into)
			table.insert(made[half or 1], w)
		end
	end
end
local function side(p) -- above 0 is left of the cut
	local d, q = CUT_B - CUT_A, p - CUT_A
	return (d.X * q.Y - d.Y * q.X) / d.Magnitude
end
local function triangle(a, b, c, z, color)
	if not cut then return wedges(a, b, c, z, color) end
	for half = 1, 2 do
		local sign, keep, pts = half == 1 and 1 or -1, {}, { a, b, c }
		for i, p in pts do
			local q = pts[i % 3 + 1]
			local dp, dq = side(p) * sign, side(q) * sign
			if dp >= 0 then table.insert(keep, p) end
			if dp * dq < 0 then table.insert(keep, p:Lerp(q, dp / (dp - dq))) end
		end
		for i = 3, #keep do wedges(keep[1], keep[i - 1], keep[i], z, color, cut[half], half) end
	end
end
local function merge(made) -- one shape, many wedges: join them into a single part
	if #made < 3 then return end
	local into, color = made[1].Parent, made[1].Color
	local ok, u = pcall(function() return made[1]:UnionAsync({ table.unpack(made, 2) }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise) end)
	if not ok or not u then return end -- the wedges look the same, they only cost more
	for _, w in made do w:Destroy() end
	u.Name, u.UsePartColor = "Paper", true
	dress(u, color, into)
end
local function cross(a, b, c) return (b.X - a.X) * (c.Y - a.Y) - (b.Y - a.Y) * (c.X - a.X) end
local function poly(flat, z, color) -- { x1, y1, x2, y2, ... }, any simple outline; ears are cut off one at a time
	local pts, area = {}, 0
	for i = 1, #flat, 2 do table.insert(pts, P2(flat[i], flat[i + 1])) end
	for i, p in pts do
		local q = pts[i % #pts + 1]
		area += p.X * q.Y - q.X * p.Y
	end
	made = { [1] = {}, [2] = {} }
	if area < 0 then
		local r = {}
		for i = #pts, 1, -1 do table.insert(r, pts[i]) end
		pts = r
	end
	while #pts > 2 do
		local n, best, size = #pts, nil, -1
		for i = 1, n do
			local a, b, c = pts[(i - 2) % n + 1], pts[i], pts[i % n + 1]
			local turn = cross(a, b, c)
			if turn > -1e-9 then
				local clean = true
				for _, p in pts do
					if p ~= a and p ~= b and p ~= c and cross(a, b, p) >= 0 and cross(b, c, p) >= 0 and cross(c, a, p) >= 0 then clean = false break end
				end
				local fat = turn / ((c - a).Magnitude + (b - a).Magnitude + 1e-6)
				if clean and fat > size then best, size = i, fat end
			end
		end
		assert(best, "a paper outline crosses itself")
		triangle(pts[(best - 2) % n + 1], pts[best], pts[best % n + 1], z, color)
		table.remove(pts, best)
	end
	merge(made[1])
	merge(made[2])
end
local function round(flat, steps) -- rounds off an outline
	local out, n = {}, #flat / 2
	local function at(i) i = (i - 1) % n return P2(flat[i * 2 + 1], flat[i * 2 + 2]) end
	for i = 1, n do
		local a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
		for k = 0, steps - 1 do
			local u = k / steps
			local p = (b * 2 + (c - a) * u + (a * 2 - b * 5 + c * 4 - d) * (u * u) + (b * 3 - a - c * 3 + d) * (u * u * u)) * 0.5
			table.insert(out, p.X)
			table.insert(out, p.Y)
		end
	end
	return out
end
local function oval(x, y, w, h, z, color, n, tilt)
	local pts = {}
	for i = 1, n or 16 do
		local a = i / (n or 16) * 2 * math.pi
		local px, py = math.cos(a) * w / 2, math.sin(a) * h / 2
		local c, s = math.cos(tilt or 0), math.sin(tilt or 0)
		table.insert(pts, x + px * c - py * s)
		table.insert(pts, y + px * s + py * c)
	end
	poly(pts, z, color)
end
local function disc(x, y, d, z, color)
	if cut then return oval(x, y, d, d, z, color, 20) end
	local p = Instance.new("Part")
	p.Shape, p.Size, p.CFrame = Enum.PartType.Cylinder, V(THICK, d, d), CF(origin + V(x, y, z)) * CFrame.Angles(0, math.pi / 2, 0)
	dress(p, color)
end
local function stroke(flat, w, z, color, w2) -- a line through the points, width w tapering to w2
	local n = #flat / 2
	for i = 1, n - 1 do
		local a, b = P2(flat[i * 2 - 1], flat[i * 2]), P2(flat[i * 2 + 1], flat[i * 2 + 2])
		local d = (b - a).Unit
		local s = P2(-d.Y, d.X) / 2
		local wa, wb = w + ((w2 or w) - w) * (i - 1) / (n - 1), w + ((w2 or w) - w) * i / (n - 1)
		a, b = a - d * wa * 0.25, b + d * wb * 0.25
		local p, q, r, t = a + s * wa, a - s * wa, b - s * wb, b + s * wb
		poly({ p.X, p.Y, q.X, q.Y, r.X, r.Y, t.X, t.Y }, z, color)
	end
end
local function bend(x1, y1, cx, cy, x2, y2, n) -- points along a curve, for stroke
	local out = {}
	for i = 0, n do
		local u = i / n
		table.insert(out, (1 - u) ^ 2 * x1 + 2 * u * (1 - u) * cx + u * u * x2)
		table.insert(out, (1 - u) ^ 2 * y1 + 2 * u * (1 - u) * cy + u * u * y2)
	end
	return out
end
local function candle(x, y, z, brightness, range, color, into) -- warm light between the layers of paper
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency, p.CastShadow, p.Position = "Candle", V(0.2, 0.2, 0.2), 1, false, origin + V(x, y, z)
	dress(p, INK, into)
	local l = Instance.new("PointLight")
	l.Brightness, l.Range, l.Color, l.Shadows, l.Parent = brightness, range, color or rgb(255, 170, 92), true, p
end
-- Paper shears: hinge at x, y, pointing along `angle`, blades opened by `open` (degrees), `long` from hinge to tip
local function shears(x, y, angle, open, long, z, color)
	for _, s in { -1, 1 } do
		local a = math.rad(angle + s * open / 2)
		local function at(f, o) return x + math.cos(a) * f * long - math.sin(a) * o * long * s, y + math.sin(a) * f * long + math.cos(a) * o * long * s end
		local pts = {}
		for _, q in { { -0.05, -0.035 }, { 0.12, -0.03 }, { 1, -0.01 }, { 0.6, 0.05 }, { 0.1, 0.07 }, { -0.05, 0.04 } } do
			local px, py = at(q[1], q[2])
			table.insert(pts, px)
			table.insert(pts, py)
		end
		poly(pts, z + s * 0.02, color)
		local b = math.rad(angle + 180 + s * (open / 2 + 9)) -- its handle, on the other side of the hinge
		local rx, ry, r = x + math.cos(b) * long * 0.3, y + math.sin(b) * long * 0.3, long * 0.095
		stroke({ x, y, x + math.cos(b) * long * 0.21, y + math.sin(b) * long * 0.21 }, long * 0.05, z + s * 0.02, color)
		local ring = {}
		for i = 0, 10 do
			table.insert(ring, rx + math.cos(i * math.pi / 5) * r)
			table.insert(ring, ry + math.sin(i * math.pi / 5) * r * 1.1)
		end
		stroke(ring, long * 0.04, z + s * 0.02, color)
	end
end

local rand
local function rough(x1, y1, x2, y2, n, amount) -- a torn edge
	local out, d = {}, P2(x2 - x1, y2 - y1)
	local s = P2(-d.Y, d.X).Unit
	for i = 0, n do
		local o = (i == 0 or i == n) and 0 or rand:NextNumber(-amount, amount)
		table.insert(out, x1 + d.X * i / n + s.X * o)
		table.insert(out, y1 + d.Y * i / n + s.Y * o)
	end
	return out
end
local function join(...)
	local out = {}
	for _, t in { ... } do for _, v in t do table.insert(out, v) end end
	return out
end
local function frame(back) -- backing sheet, parchment border with a running stitch, and a button sewn on each corner
	poly({ -7, -11, 7, -11, 7, 11, -7, 11 }, -3.4, back)
	for i, lay in { { 0, PAPER, 0 }, { 0.28, rgb(92, 54, 32), -0.35 } } do -- a darker sheet shows inside the torn edge
		local w, h, c, z = 3.8 - lay[1], 6.8 - lay[1], lay[2], lay[3]
		poly(join({ -7, 11, -7, -11 }, rough(-w, -11, -w, 11, 12, 0.09)), z, c)
		poly(join({ 7, -11, 7, 11 }, rough(w, 11, w, -11, 12, 0.09)), z, c)
		poly(join({ w + 0.1, 11, -w - 0.1, 11 }, rough(-w - 0.1, h, w + 0.1, h, 7, 0.09)), z - 0.01, c)
		poly(join({ -w - 0.1, -11, w + 0.1, -11 }, rough(w + 0.1, -h, -w - 0.1, -h, 7, 0.09)), z - 0.01, c)
	end
	for y = -6.6, 6.6, 0.62 do
		for _, x in { -4.12, 4.12 } do stroke({ x, y, x + rand:NextNumber(-0.02, 0.02), y + 0.34 }, 0.07, 0.07, AGED) end
	end
	for x = -3.5, 3.3, 0.62 do
		for _, y in { -7.15, 7.15 } do stroke({ x, y, x + 0.34, y + rand:NextNumber(-0.02, 0.02) }, 0.07, 0.07, AGED) end
	end
	for _, x in { -4.1, 4.1 } do
		for _, y in { -7.15, 7.15 } do
			disc(x, y, 0.62, 0.1, rgb(70, 36, 26))
			disc(x, y, 0.42, 0.15, rgb(112, 62, 38))
			for _, o in { { -0.07, -0.07 }, { 0.07, 0.07 }, { -0.07, 0.07 }, { 0.07, -0.07 } } do stroke({ x + o[1], y + o[2] - 0.02, x + o[1], y + o[2] + 0.03 }, 0.06, 0.2, INK) end
		end
	end
end
local function page(name, x)
	origin, cut, rand = V(x, 8, 0), nil, Random.new(x)
	group = Instance.new("Model")
	group.Name, group.Parent = name, legend
	return group
end
local function balloon(x, y, w, z, color, tilt)
	oval(x, y, w, w * 1.2, z, color, 18, tilt)
	local a = (tilt or 0) - math.pi / 2
	local kx, ky = x + math.cos(a) * w * 0.63, y + math.sin(a) * w * 0.63
	poly({ kx - w * 0.09, ky - w * 0.06, kx + w * 0.09, ky - w * 0.06, kx, ky + w * 0.08 }, z, color)
	return kx, ky
end

local function topknot(x, y, d, z, color, lean) -- her hair, pinned up with two long needles
	oval(x, y, d, d * 0.9, z, color, 14)
	for _, s in { -1, 1 } do
		local a = lean + math.rad(s * 52)
		local dx, dy = math.sin(a) * d * 1.25, math.cos(a) * d * 1.25
		stroke({ x - dx * 0.8, y - dy * 0.8, x + dx, y + dy }, d * 0.11, z - 0.02, color)
		disc(x + dx, y + dy, d * 0.28, z - 0.02, color)
	end
end

-- Page 1: a red figure with giant shears over crooked roofs ----------------------------------------------------------
page("Page1", 1570)
frame(rgb(112, 62, 38))
disc(-0.1, 2.6, 8.4, -3.1, rgb(146, 86, 46))
disc(-0.1, 2.6, 6.6, -2.8, rgb(238, 190, 112))
-- far roofs, then nearer and darker ones
poly({ -5, -9, -5, -1.6, -4.2, -0.4, -3.4, -1.7, -3.1, -1.6, -3, -0.5, -2.7, -0.5, -2.65, -1.3, -2.2, -0.1, -1.4, -1.9, -0.7, -1.9, 0.1, -0.9, 0.8, -2, 1.5, -1.8, 2.1, -0.3, 2.4, -0.9, 2.45, -0.2, 2.75, -0.2, 2.8, -1.5, 3.6, 0, 5, -2, 5, -9 }, -2.3, rgb(104, 54, 34))
poly({ -5, -9, -5, -2.4, -4.1, -1.2, -3.1, -3, -2.2, -2.9, -1.7, -3.6, -1.1, -3.5, 0.1, -2.2, 1.2, -3.6, 1.9, -3.5, 2.7, -1.9, 3, -2.5, 3.05, -1.7, 3.4, -1.7, 3.45, -3, 5, -2.6, 5, -9 }, -1.6, rgb(56, 26, 22))
task.wait()
-- the figure: torn cloak, tall collar, two buns
local Z = -1.25
poly({ -2, -2.9, -1.55, -2.3, -1.3, -2.9, -0.85, -2.35, -0.5, -3, -0.1, -2.4, 0.35, -3, 0.7, -2.4, 1.1, -2.9, 1.4, -2.3, 1.95, -2.7, 1.45, -1, 0.72, 0.5, 0.95, 1.5, 0.62, 2, 1.25, 3.2, 0.4, 2.35,
	-0.4, 2.35, -1.25, 3.2, -0.62, 2, -0.95, 1.5, -0.72, 0.5, -1.45, -1 }, Z, RED)
poly({ 0.62, 1.95, 1, 1.4, 1.9, 1.5, 2.3, 2.3, 2.05, 2.5, 1.6, 2.1 }, Z + 0.05, RED) -- raised arm
poly({ -0.6, 1.95, -0.95, 1.5, -1.9, 0.2, -2.5, -0.9, -2.2, -0.2, -2.5, -0.3, -2.1, 0.3, -1.7, 0.9 }, Z + 0.05, RED) -- the other, fingers spread
oval(0, 2.95, 0.95, 1.15, Z + 0.1, INK, 14)
poly({ 0.5, 2.9, 0.52, 3.35, 0.25, 3.68, -0.2, 3.72, -0.9, 3.95, -1.7, 3.85, -2.5, 4.25, -1.9, 3.6, -2.7, 3.55, -1.8, 3.25, -2.2, 2.95, -1.3, 2.95, -0.75, 2.6, -0.5, 2.9, -0.3, 3.3 }, Z + 0.12, INK) -- hair streaming in the wind
for _, s in { -1, 1 } do poly({ s * 0.1, 2.9, s * 0.32, 3.06, s * 0.26, 2.86 }, Z + 0.2, rgb(255, 226, 160)) end
stroke({ -0.95, -1.2, -0.45, 1.6 }, 0.05, Z + 0.1, rgb(110, 6, 16))
stroke({ 0.95, -1.2, 0.45, 1.6 }, 0.05, Z + 0.1, rgb(110, 6, 16))
shears(2.1, 2.9, 116, 30, 4.2, Z + 0.25, INK)
-- near roofs, black, with chimneys, a weathervane and the town's balloons
poly({ -5, -9, -5, -4.4, -4.2, -3.2, -3.2, -4.5, -2.8, -4.4, -2.7, -3.3, -2.25, -3.3, -2.2, -4.2, -1, -2.75, 0.2, -2.7, 1.5, -4.5, 2, -4.4, 2.9, -3.1, 3.9, -4.6, 5, -4.2, 5, -9 }, -0.8, INK)
stroke({ 2.9, -3.2, 2.95, -2 }, 0.06, -0.8, INK)
poly({ 2.4, -2.2, 3.3, -2.3, 3.3, -2, 2.4, -2.1 }, -0.8, INK)
for _, w in { { -3.6, -5.4 }, { -1.3, -4.6 }, { 0.3, -4.3 }, { 2.9, -4.7 }, { -0.5, -6 }, { 2, -6.1 } } do
	poly({ w[1] - 0.17, w[2] - 0.28, w[1] + 0.17, w[2] - 0.25, w[1] + 0.16, w[2] + 0.28, w[1] - 0.19, w[2] + 0.24 }, -0.76, rgb(255, 176, 74))
	stroke({ w[1], w[2] - 0.26, w[1], w[2] + 0.26 }, 0.05, -0.7, INK)
end
for _, b in { { -3, -1.3, -2.5, -3.3 }, { 1.5, -2.8, 1.4, -4.4 } } do
	local kx, ky = balloon(b[1], b[2], 0.72, -0.7, INK)
	stroke(bend(kx, ky, kx + 0.25, (ky + b[4]) / 2, b[3], b[4], 4), 0.045, -0.7, INK)
end
candle(-0.1, 2.6, -1.9, 1.6, 12)
candle(0, -3, 3.2, 1.1, 16)
task.wait()

-- Page 2: a child in bed, and on the wall a shadow with shears ---------------------------------------------------------
page("Page2", 1600)
frame(rgb(150, 92, 48))
disc(1.6, -1.6, 9.5, -3.2, rgb(188, 122, 62)) -- candlelight on the wall
disc(2.2, -2.4, 6, -3.1, rgb(226, 162, 86))
local SHADE = rgb(44, 20, 20)
poly({ 4.6, -6, 4.5, 0, 4, 2.6, 3.75, 4.9, 2.8, 3.8, 2.95, 4.8, 2.35, 5.55, 1.45, 5.5, 1, 4.95, 0.3, 4.3, 0.85, 4.2, 0.68, 3.98, 0.85, 3.85, 0.55, 3.35, 1.3, 3.25, 1.6, 2.95,
	0.7, 2.85, -0.7, 2.75, -0.75, 2.2, 0.1, 1.9, 0.55, 0.6, 1.25, 1.3, 1.5, 0.9, 1.3, -1, 0.9, -3.5, 0.4, -6 }, -2.9, SHADE) -- she bends over the bed: nose, chin, collar, one long sleeve
topknot(2.55, 5.75, 0.8, -2.88, SHADE, -0.35)
poly({ 1.2, 4.95, 1.62, 4.85, 1.35, 4.72 }, -2.8, rgb(240, 180, 100))
for i, y in { 2.75, 2.5, 2.25 } do stroke({ -0.6, y, -1, y + 0.12, -1.25, y - 0.1 }, 0.19, -2.7 + i * 0.01, SHADE, 0.07) end
shears(-1.45, 2.45, 176, 36, 2.2, -2.75, SHADE)
-- floor, bed, child
poly({ -5, -9, 5, -9, 5, -5.1, -5, -4.9 }, -2, rgb(62, 30, 24))
stroke({ -3.35, -6.4, -3.35, -1.4 }, 0.34, -1.3, INK)
disc(-3.35, -1.25, 0.55, -1.3, INK)
poly(round({ -3.3, -2.1, -2.2, -1.5, -1.1, -2.1, -1.1, -4, -3.3, -4 }, 3), -1.45, rgb(34, 16, 18)) -- headboard
poly(round({ -2.9, -3.3, -2.5, -2.7, -1.2, -2.7, -0.7, -3.3, -1.2, -3.8, -2.6, -3.8 }, 3), -1.2, rgb(206, 168, 120)) -- pillow
oval(-1.6, -2.85, 1.15, 1.2, -1.05, rgb(238, 200, 150), 16)
poly({ -2.25, -2.75, -2.2, -2.2, -1.8, -1.95, -1.75, -1.75, -1.5, -2, -1.2, -1.85, -1.2, -2.1, -0.95, -2.3, -1, -2.75, -1.25, -2.45, -1.55, -2.5, -1.7, -2.35, -1.95, -2.5 }, -0.95, INK) -- tousled hair
for _, x in { -1.85, -1.35 } do
	oval(x, -2.88, 0.27, 0.34, -0.9, rgb(255, 246, 226), 10)
	oval(x + 0.03, -2.84, 0.12, 0.15, -0.8, INK, 8)
end
poly(round({ -3.1, -3.5, -2.3, -3.25, -1, -3.3, 0.3, -2.9, 1.6, -2.95, 2.5, -3.5, 2.7, -5.2, 2.2, -5.5, -3.1, -5.5 }, 3), -0.85, rgb(50, 22, 26)) -- blanket pulled up to the nose
for _, x in { -2.15, -1.05 } do oval(x, -3.28, 0.36, 0.24, -0.7, rgb(238, 200, 150), 10) end
for _, q in { { -2.2, -4.5 }, { -1.1, -4.1 }, { 0, -4.6 }, { 1, -3.9 }, { 1.9, -4.7 } } do poly({ q[1] - 0.32, q[2] - 0.3, q[1] + 0.3, q[2] - 0.33, q[1] + 0.33, q[2] + 0.28, q[1] - 0.29, q[2] + 0.33 }, -0.72, rgb(86, 40, 34)) end
stroke({ -3.5, -5.4, 2.7, -5.4 }, 0.42, -0.9, INK)
stroke({ 2.65, -6.4, 2.65, -3 }, 0.3, -0.9, INK)
disc(2.65, -2.85, 0.46, -0.9, INK)
-- the child's own balloon, tied to the bedpost: its string runs between the blades
local kx, ky = balloon(-2.35, 5, 1.7, -1.3, RED, -0.06)
stroke(bend(kx, ky, -2.9, 1.5, -3.35, -1.3, 7), 0.06, -1.3, RED)
oval(-2.65, 5.45, 0.2, 0.42, -1.2, rgb(255, 150, 130), 8, -0.5)
-- candle on a stool
poly({ 3, -6.6, 3.15, -4.7, 2.9, -4.6, 2.9, -4.4, 4.3, -4.4, 4.3, -6.6 }, -0.5, INK)
poly({ 3.2, -4.4, 3.2, -3.5, 3.3, -3.4, 3.5, -3.5, 3.5, -4.4 }, -0.5, rgb(232, 206, 164))
poly(round({ 3.34, -3.45, 3.2, -3.15, 3.36, -2.65, 3.48, -3.15 }, 3), -0.45, rgb(255, 214, 110))
candle(3.1, -2.6, -1.9, 2.2, 15)
candle(-0.8, -1, 3.4, 0.9, 15)
task.wait()

-- Page 3: a stitched mouth and a cut string. Every piece is split along the cut, half by half --------------------------------
local whole = page("Page3", 1630)
local left, right = Instance.new("Model"), Instance.new("Model")
left.Name, left.Parent, right.Name, right.Parent = "Page3Left", whole, "Page3Right", whole
cut = { left, right }
frame(rgb(96, 50, 34))
oval(-0.2, 1.2, 8.6, 11, -3.1, rgb(140, 82, 46), 22)
oval(-0.2, 1.4, 7, 9.2, -2.9, rgb(184, 120, 64), 22)
-- shoulders, hair behind, face
poly(round({ -4.4, -9, -4.3, -4.4, -2.9, -3.3, -1.1, -2.9, -0.9, -1.8, 0.7, -1.8, 0.9, -2.9, 2.7, -3.3, 4.1, -4.4, 4.2, -9 }, 2), -2.1, INK)
poly(round({ -3, -0.5, -3.3, 2.4, -2.6, 4.6, -0.3, 5.6, 2.1, 4.7, 2.9, 2.4, 2.6, -0.5, 1.6, 0, -2, 0 }, 3), -2.3, INK)
local SKIN = rgb(214, 172, 118)
poly(round({ -2.35, 2.6, -2.3, 0.4, -1.5, -1.5, -0.2, -2.3, 1.1, -1.5, 1.9, 0.4, 1.95, 2.6, 1, 4.1, -1.4, 4.1 }, 3), -1.5, SKIN)
poly({ -2.7, 1.4, -2.75, 3.6, -1.7, 4.9, -0.2, 5.3, 1.5, 4.8, 2.35, 3.6, 2.3, 1.4, 1.9, 2.9, 1.2, 3.5, 0.7, 2.9, 0.1, 3.6, -0.5, 3, -1.1, 3.6, -1.7, 2.9, -2.2, 2.8 }, -1.2, INK) -- fringe
for _, s in { -1, 1 } do
	local x = -0.2 + s * 1.05
	oval(x, 1.35, 0.95, 1.15, -1.05, rgb(255, 244, 220), 14)
	oval(x - 0.02, 1.45, 0.55, 0.7, -0.95, INK, 12)
	oval(x + 0.1, 1.66, 0.16, 0.18, -0.85, rgb(255, 250, 236), 8)
	stroke({ x - 0.55, 1.5, x - 0.25, 1.95, x + 0.25, 1.97, x + 0.55, 1.5 }, 0.1, -0.9, INK)
	stroke({ x + s * 0.6, 2.25, x - s * 0.4, 2.65 }, 0.14, -0.9, INK, 0.08) -- worried brows
	poly(round({ x + s * 0.1, 0.65, x + s * 0.3, 0.1, x + s * 0.16, -0.18, x - s * 0.02, 0.1 }, 2), -0.95, rgb(255, 250, 236)) -- tears
end
stroke({ -0.3, 0.45, -0.42, 0.05, -0.15, 0 }, 0.07, -1, rgb(150, 92, 62))
task.wait()
-- the mouth, sewn shut, with the needle still hanging from the thread
local mouth = bend(-1.45, -1.05, -0.2, -0.35, 1.05, -1.05, 8)
stroke(mouth, 0.1, -1, rgb(70, 20, 22))
for i = 1, 8 do
	local u = (i - 0.5) / 8
	local x, y = -1.45 + 2.5 * u, -1.05 + 1.4 * u * (1 - u)
	local o = i % 2 == 0 and 0.12 or -0.12
	stroke({ x - o, y - 0.36, x + o, y + 0.36 }, 0.12, -0.85, RED)
end
stroke(bend(1.05, -1.05, 2.5, -1.5, 2.3, -3.6, 8), 0.07, -0.8, RED)
poly({ 2.22, -3.5, 2.38, -3.5, 2.46, -5.1 }, -0.8, rgb(236, 226, 214))
-- the balloon, already cut free
kx, ky = balloon(2.55, 5.35, 1.5, -0.75, RED, 0.16)
oval(2.25, 5.75, 0.18, 0.36, -0.65, rgb(255, 150, 130), 8, -0.4)
stroke(join(bend(kx, ky, kx + 0.5, ky - 0.6, kx + 0.1, ky - 1.1, 4), bend(kx + 0.1, ky - 1.15, kx - 0.3, ky - 1.6, kx + 0.15, ky - 2, 4)), 0.06, -0.75, RED)
for half, x in { -2, 1.8 } do
	local m = cut[half]
	candle(x * 1.6, -2.5, 4, 0.55, 15, nil, m)
	candle(x * 1.5, 2, -2.5, 1, 9, nil, m)
	local foot = Instance.new("Part") -- each half turns about its bottom outer corner
	foot.Name, foot.Size, foot.Transparency, foot.CastShadow = "Foot", V(0.2, 0.2, 0.2), 1, false
	foot.Position = origin + V(half == 1 and -7 or 7, -11, 0)
	dress(foot, INK, m)
	m.PrimaryPart = foot
end
cut = nil
task.wait()

-- The giant shears: two blades that both pivot at the hinge, pointing up ------------------------------------------------
local tool = Instance.new("Model")
tool.Name, tool.Parent = "Shears", legend
THICK = 0.3
for half, name in { "BladeA", "BladeB" } do
	local s = half == 1 and -1 or 1
	group = Instance.new("Model")
	group.Name, group.Parent = name, tool
	local z = s * 0.17
	poly({ s * -0.75, -0.6, s * 0.75, -0.9, s * 1.05, 1.2, s * 0.05, 12.5, s * -0.35, 11.4, s * -0.3, 1.2 }, z, rgb(196, 202, 216)) -- blade
	THICK = 0.08
	poly({ s * -0.3, 1.2, s * 0.05, 1.2, s * -0.05, 11.9, s * -0.35, 11.4 }, z + 0.18, rgb(248, 250, 255)) -- honed edge
	poly({ s * 0.5, 1.4, s * 0.62, 1.4, s * 0.16, 9.5 }, z + 0.18, rgb(120, 126, 146))
	THICK = 0.3
	local grip = { s * -0.6, -0.5, s * 0.5, -0.9, s * -0.9, -2.6, s * -1.5, -3.6, s * -2.2, -3.2, s * -1.5, -1.8 }
	poly(grip, z, rgb(214, 150, 44))
	local ring = Instance.new("Part") -- finger ring, same mesh as the Seamstress's own shears
	ring.Size = V(3.4, 4.6, 0.8)
	ring.CFrame = CF(origin + V(s * -2.4, -5.3, z)) * CFrame.Angles(0, 0, math.rad(s * 10))
	dress(ring, rgb(222, 156, 40))
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.MeshId, mesh.Scale, mesh.Parent = Enum.MeshType.FileMesh, "rbxassetid://3270017", V(3.4, 4.6, 5), ring
	local hinge = Instance.new("Part")
	hinge.Name, hinge.Shape, hinge.Size, hinge.CFrame = "Hinge", Enum.PartType.Cylinder, V(half == 2 and 1 or 0.7, half == 2 and 1 or 0.6, half == 2 and 1 or 0.6), CF(origin)
	dress(hinge, half == 2 and RED or rgb(214, 150, 44))
	hinge.CFrame = CF(origin) -- pivot frame: X right, Y to the tips, Z to the camera
	hinge.Transparency = 1
	group.PrimaryPart = hinge
	local cap = hinge:Clone()
	cap.Name, cap.Transparency, cap.CFrame, cap.Parent = "Cap", 0, CF(origin) * CFrame.Angles(0, math.pi / 2, 0), group
end

-- The cut, as a function of t -----------------------------------------------------------------------------------------
local slice = Instance.new("ModuleScript")
slice.Name = "Slice"
slice.Source = [[
-- require(legend.Slice)(t): t <= 0 the page is whole and the shears are out of sight; 0 to 0.3 they rise, wide open; 0.3 to 0.5 they bite;
-- from 0.5 the halves fall away to each side and the shears drop out; by 1.7 everything has left the picture.
local legend = script.Parent
local home = CFrame.new(1630, 8, 0)
local ALONG = CFrame.Angles(0, 0, math.atan2(-1.3, 24)) -- the slant of the cut
local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
return function(t, at) -- at: middle of the page, if the Legend model was moved
	local c = at or home
	local rise, bite, fall = smooth(t / 0.3), math.clamp((t - 0.3) / 0.2, 0, 1) ^ 2, math.max(0, t - 0.5)
	local y = -24 + 13.5 * rise + 7 * bite - 34 * math.max(0, fall - 0.12) ^ 2
	local open = math.rad(17 * (1 - bite) + 0.5)
	local shake = fall > 0 and math.exp(-14 * fall) * math.sin(fall * 70) * 0.15 or 0
	for name, s in { BladeA = -1, BladeB = 1 } do
		legend.Shears[name]:PivotTo(c * CFrame.new(0.1 + shake, 0, 1.6) * ALONG * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, -s * open))
	end
	for name, s in { Page3Left = -1, Page3Right = 1 } do
		local gone = fall ^ 2
		legend.Page3[name]:PivotTo(c * CFrame.new(s * (7 + 0.25 * smooth(fall / 0.08) + 9 * gone), -11 - 3 * gone, 0.8 * s * gone)
			* CFrame.Angles(-0.25 * gone, -s * 0.5 * math.min(gone, 1), -s * 0.75 * math.min(gone, 1.6)))
	end
end
]]
slice.Parent = legend
local run = slice:Clone()
run.Parent = legend
require(run)(0)
run:Destroy()

local count = {}
for _, m in legend:GetChildren() do
	local n = 0
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	table.insert(count, `{m.Name} {n}`)
end
return "Legend: " .. table.concat(count, ", ")
