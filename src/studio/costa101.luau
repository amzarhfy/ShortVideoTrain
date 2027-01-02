-- Builds Tavi's side of episode 101 in ServerStorage.Sets: 101_Porch (with steps, beach, bench and sea), 101_Exam, 101_Kitchen.
-- World coordinates everywhere. In the lists "-> name" means: hidden at first. Feet = where the feet stand; turn 0 faces +Z, 90 faces +X.
--
-- HOW TO MOVE THINGS. Clone the set into the world, then once, before anything is moved:  local m = require(set.Moves)
--   Nothing moves by itself: every call below gives the same picture for the same numbers.
--   m.show(name, on)     hide or show a part of the set by name, with its lights and drawings. Cheap to call every frame.
--   m.light(name, on)    "Lanterns" or "DeskLamp": the light and its glowing bulbs. Both are off as built.
--   m.clock(hours)       porch and exam: 21.5 = half past nine; counts on smoothly, so the hands can spin (shot 27).
--   m.waves(t)           porch: foam lines, swash on the sand, glints, moon path, boat and gulls, t seconds in. CALL IT IN EVERY SHOT that shows
--                        the sea, or the foam lies still and the glints stay invisible.
--   m.books(t)           porch: the row falls like dominoes from left (x 2904.6) to right, t seconds after the first book is pushed.
--                        Returns the second at which the last one starts to fall. t = 0: all stand.
--   m.door(u)            porch: 0 shut, 1 open into the porch.
--   m.darkSea(width, t)  porch: shot 33, a band of dark sea of that width (0 to 6) in front of the shared wall, from above the roofs to below the floors.
--                        With width 3, the most that fits, people sit at x 2903.4 and 2896.6.
--   m.home[thing]        the pivot of a Model or part as built; move it with thing:PivotTo(m.home[thing] * CFrame...).
--
-- DRAWINGS (photos, calendar, signs, MATH) need a moment the first time the camera sees them: their lowest layers come last. Let the camera look at
--   them for a second before filming. For shot 30 that means the whole photo wall: from 2542.5,5,12 = 2542.5,5,-7 = 70.
-- DUSK: the haze of the look "dusk" turns the sky over the sea brown. After setting it, set the Atmosphere to Density 0.26, Haze 0.6,
--   Color 255,190,170, Decay 255,130,150.
--
-- 101_Porch: floor y 0, x 2900.3 to 2914, z -7 to 8. Look: day, dusk; starry or cosy at night. Night = show("Night", true), show("Gulls", false), light("Lanterns", true).
--   Night -> moon, moon path, stars, lit windows, lanterns on the beach.
--   SeaLeft              sea, land and bushes left of x 2900.3. HIDE IT WHEN 101_NellRoom IS ALSO THERE; show it in all other shots.
--   101_Wall (greywick101.luau) belongs in every shot that looks at the left part of the porch; without it there is open sea at x 2900.
--   Village              the hill behind the front cameras (z 45 and more); only the beach shots see it.
--   Chair                seat centre (2908.3, 1.5, -1.2); pivot on the floor behind its back legs, so CFrame.Angles(-rad(a), 0, 0) tips it backwards; 80 = lying.
--   Desk                 top y 2.7, x 2905.9 to 2910.7, z -0.1 to 2.1.
--   DeskLamp             stands at (2910.4, 2.7, 0.3); pivot at its foot.
--   Books                Pile1 (5 books, left end of the desk) and Pile2 (4, right end); each Book1, Book2 ... is a Model with its pivot in its middle.
--   TextbookOpen         stands on the desk at (2908.3, 2.7, 1.1), cover MATH to the camera, room for a phone behind it at z 0.9.
--   TextbookClosed ->    lies flat on the same spot; pivot underneath, so it can be put on the chair to sit on.
--   BookRow              Book1 to Book14 on the low shelf along the rail, x 2904.6 to 2910.4, z -6.1, top of the shelf y 1.29.
--   Clock                (2901.7, 7.1, -6.5) with HourHand, MinuteHand.   Calendar  (2901.1, 5.05, -6.5); texts Calendar.Page.SurfaceGui.Month and .Day.
--   Jar                  (2902.45, 4, -6.3) with Coins1 -> to Coins6 ->; show as many as have been saved.
--   Cushion              (2901.5, 0.4, 0) on the free floor beside the shared wall (x 2900.5 to 2905.5, z -3 to 4); Rug under it.
--   LowTable ->          for noodles: top y 1.2, centre (2902.7, 1.5).
--   Futon ->             with Pillow: mattress y 0.34 to 0.48, x 2900.5 to 2906.1, z -4 to -1.2, pillow (2901.5, 0.5, -2.6). Hide Cushion with it.
--   HouseDoor            in the right wall, x 2914.1, z -1.5 to 2.5, 7 high; the hall behind it is lit.
--   WallGlow ->          a soft pink light on his side of the wall (shot 20).     DarkSea ->  use m.darkSea.
--   Lanterns             6 hanging lanterns.     Steps  x 2916, from z -7 (y 0) to z -13.5 (y -3).
--   Bench                seat centre (2912, -1.5, -24), x 2909.5 to 2914.5, faces -Z.   Waterline about z -31; sand y -3.
--   Sea                  Waves, Glints, Breaker1 to 3, Swash, Boat, Islands: all moved by m.waves.
--
-- 101_Exam: floor y 0, x 2438 to 2462, z -26 to 19, front row at z 2. Look: office (also good without colour).
--   Clock                (2450, 11, -25.8) on the back wall, 4 wide.
--   Desk1_1 to Desk6_4   row_column; row 1 is the front (z 2), rows 4.6 apart; columns x 2442.5, 2447.5, 2452.5, 2457.5. Top y 2.7; seat y 1.5, 1.9 behind the desk.
--                        Tavi's is Desk1_2, without paper on it: put the paper at (2447.5, 2.72, 2.05).
--   Prize ->             podium (top y 0.98, centre (2450, 4.9)), red carpet and a sign STUDENT OF THE YEAR once again (shot 7).
--   RoomLight            soft lights, always on.     Blackboard on the front wall, seen from the desks only.
--
-- 101_Kitchen: floor y 0, x 2535 to 2560, z -7 to 7. Look: office.
--   Photos               Photo1 to Photo14, x 2536.1 to 2547.5, in two rows (y 6.15 and 4.05): always the same two hats. Photo14 = his parents.
--   Nail, EmptyPlace     (2549.35, 6.1, -6.8): the nail, the pale patch under it and a shelf on which the two hats lie waiting.
--   Table                round, top y 2.73, centre (2555.6, 0.4).   SoupPot on it.
--   Soup1, Soup2, Soup3  bowls in front of the back, left and right seat; rim y 3.1.
--   Stool1, 2, 3         seat y 1.5: back (2555.6, -2.2), left (2552.9, 0.6), right (2558.3, 0.6).
--
-- SITTING: bend hips 90, knees -90 and put the feet 0.2 above the floor of the set (a seat 1.5 high); the feet then hang free, as the legs are short.
--   On the floor with straight legs: feet height -1.3. On the bench: feet (2913, -2.73, -24.2), turn 180.
--
-- CAMERAS THAT WORK (upright picture): position = look-at = field of view; where people are
--    6  2448.5,5,8.4 = 2447.5,4.2,0 = 45 (slide in x from 2442)   Tavi sits 2447.5, z 0.1, turn 0
--    7  2450,5.2,17 = 2450,5,4 = 45                 on the podium 2450, 0.98, 4.9; clapping people at x 2447 and 2453, z 7, turned inwards
--    8  book: 2908.3,5.2,13 = 2908.3,3.8,-1 = 45    sits at the desk 2908.3, z -1.2, turn 0
--       pillow: 2902.8,3.2,7 = 2902.8,1.6,-3 = 45   lies on his side, face to the camera: pivot CFrame.new(2903.6, 1.1, -2.6) * Angles(0, 0, rad(90)) * Angles(0, rad(160), 0)
--   11, 12  2908.3,4.9,8 = 2908.3,4.1,-1 = 42       at the desk, TextbookOpen hidden
--   17  2907.8,5.8,13 = 2908.2,3.5,0 = 45           at the desk, TextbookOpen hidden
--   18  2449.2,5.4,14 = 2449.5,4.6,0 = 48           teacher 2451.2, z 4.6, turn -10; Tavi behind on the left
--   19, 20, 27, 39, 41  2900,5,24 = 2900,4.5,0 = 45   against the wall 2901.5, z 0, turn 70 (39: behind LowTable 2902.6, z -0.3, turn 0)
--   25  2905.6,5.4,12.5 = 2906.9,3.7,-2 = 45        stands 2908.3, z -1.6; the fallen chair needs 0.6 more towards -Z, or it cuts into his legs.
--       Then the row alone: 2911.6,3.6,-3.4 = 2907,1.9,-6.2 = 50
--   26, 34, 35, 37, 40  2903,4.6,9 = 2902.6,3.6,0 = 42             on the floor 2902.2, z 0, turn 22 (more than 30 hides his face)
--   28, 29, 42, 43  2904,5.8,15 = 2910,3.4,0 = 50   at the desk; a parent at 2912.9, z 1, turn -70, or in the doorway 2913.6, z 0.5, turn -90
--   44  like 42, then 11 for his face
--   30  2537.5,5.1,-1 = 2537.5,5.1,-7 = 45, pan to 2548.7,5,1.6 = 2548.7,4.9,-7 = 45 (his parents, the nail and both hats)
--   31  2555.6,6.2,15 = 2555.6,4,-1 = 45            Tavi on Stool1 turn 0, father on Stool2 turn 50, mother on Stool3 turn -50
--   32  2556.4,4.9,6.4 = 2553.2,4,0.6 = 45          the father
--   33  2900,5,24 = 2900,4.5,0 = 45                 2903.4, z 0, turn 30; Nell 2896.6, turn -30; m.darkSea(0 to 3, t)
--   38  2900,5,24 = 2900,5.3,-6.5 = 25              both calendars and both clocks; nobody in front of them
--   47  2916.3,7.5,-4.4 = 2913,-1.5,-26 = 60        runs down the steps to the bench; then from behind 2912.4,1,-14 = 2912.4,2,-40 = 55
--   50  2911.6,1.6,-30.5 = 2913,1.2,-20 = 42        on the bench 2913, z -24.2, turn 180
local ONLY = nil -- { Porch = true } builds only those: Porch, Exam, Kitchen
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local V, C = Vector3.new, CFrame.new
local SS = game:GetService("ServerStorage")
local sets = SS:FindFirstChild("Sets") or Instance.new("Folder")
sets.Name, sets.Parent = "Sets", SS
local rng, O, root = Random.new(1), C(), nil
local function rnd(a, b) return rng:NextNumber(a, b) end
local function pick(list) return list[rng:NextInteger(1, #list)] end
local WHITE, INK = rgb(255, 255, 255), rgb(52, 40, 48)

---------------------------------------------------------------- parts
local function P(par, size, x, y, z, col, mat, rx, ry, rz, class, shape)
	local p = Instance.new(class or "Part")
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.Color, p.Material = size, col, mat or M.SmoothPlastic
	p.CFrame = O * C(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
	if size.X * size.Y * size.Z < 0.05 then p.CastShadow = false end
	p.Parent = par
	return p
end
local function can(par, d, h, x, y, z, col, mat) -- upright cylinder, y = its bottom
	return P(par, V(h, d, d), x, y + h / 2, z, col, mat, 0, 0, 90, "Part", Enum.PartType.Cylinder)
end
local function disk(par, d, t, x, y, z, col, mat) -- round face towards +Z
	return P(par, V(t, d, d), x, y, z, col, mat, 0, 90, 0, "Part", Enum.PartType.Cylinder)
end
local function blob(par, size, x, y, z, col, mat, rx, ry, rz)
	local p = P(par, size, x, y, z, col, mat, rx, ry, rz)
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.Parent = Enum.MeshType.Sphere, p
	return p
end
local function bar(par, a, b, d, col, mat, d2) -- straight bar from a to b
	local wa, wb = O * a, O * b
	local p = P(par, V(d, d2 or d, (wb - wa).Magnitude), 0, 0, 0, col, mat)
	p.CFrame = CFrame.lookAt((wa + wb) / 2, wb)
	return p
end
local function at(x, y, z, ry, fn)
	local old = O
	O = O * C(x, y, z) * CFrame.Angles(0, rad(ry or 0), 0)
	fn()
	O = old
end
local function section(name, fn, par) -- pivot: where the model is held or hinged, set with m.WorldPivot
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = par or root
	task.wait()
	return m
end
local function light(par, class, x, y, z, props)
	local p = P(par, V(0.2, 0.2, 0.2), x, y, z, WHITE)
	p.Transparency, p.CastShadow, p.Name = 1, false, "LightHolder"
	local l = Instance.new(class)
	for k, v in props do l[k] = v end
	l.Parent = p
	return l
end
local function hide(m) -- the same as Moves.show(name, false)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d:SetAttribute("Clear", d.Transparency)
			d.Transparency = 1
		elseif d:IsA("SurfaceGui") or d:IsA("Light") then
			d.Enabled = false
		end
	end
	return m
end
local LEAF = { rgb(98, 164, 92), rgb(122, 184, 98), rgb(78, 146, 96) }
local function bush(par, w, h, d, x, y, z, col, ry) -- the town's leafy mesh; y = its bottom
	for _, src in SS.TownKit.Bush:GetDescendants() do
		if src:IsA("MeshPart") and src.Name ~= "Trunk" then
			local p = src:Clone()
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
			p.Size, p.Color = V(w, h, d), col or pick(LEAF)
			p.CFrame = O * C(x, y + h / 2, z) * CFrame.Angles(0, rad(ry or rnd(0, 360)), 0)
			p.Parent = par
		end
	end
end

---------------------------------------------------------------- drawing on parts
local zi = 0
local function gui(p, face, px) -- px = pixels for each stud
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence = face or Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, px or 100, 1
	g.ZIndexBehavior, g.ClipsDescendants, g.Parent = Enum.ZIndexBehavior.Global, true, p
	return g
end
local function box(g, x, y, w, h, col, round, rot) -- x, y = middle
	zi += 1
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BorderSizePixel, f.ZIndex, f.Rotation = col, 0, zi, rot or 0
	if round then
		local c = Instance.new("UICorner")
		c.CornerRadius, c.Parent = round == 1 and UDim.new(0.5, 0) or UDim.new(0, round), f
	end
	f.Parent = g
	return f
end
local function text(g, x, y, w, h, s, col, font, rot)
	zi += 1
	local t = Instance.new("TextLabel")
	t.AnchorPoint, t.Position, t.Size, t.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 1
	t.Text, t.TextColor3, t.Font, t.TextScaled, t.ZIndex, t.Rotation = s, col or INK, font or Enum.Font.FredokaOne, true, zi, rot or 0
	t.Parent = g
	return t
end
local function curve(g, pts, thick, col) -- smooth line through the points { {x, y}, ... }
	zi += 1
	local p, list = Instance.new("Path2D"), {}
	for i, q in pts do
		local a, b = pts[math.max(1, i - 1)], pts[math.min(#pts, i + 1)]
		local tx, ty = (b[1] - a[1]) / 6, (b[2] - a[2]) / 6
		list[i] = Path2DControlPoint.new(UDim2.fromOffset(q[1], q[2]), UDim2.fromOffset(-tx, -ty), UDim2.fromOffset(tx, ty))
	end
	p.Thickness, p.Color3, p.ZIndex = thick, col, zi
	p:SetControlPoints(list)
	p.Parent = g
	return p
end

---------------------------------------------------------------- the module inside every set
local MOVES = [==[
-- Everything is a pure function of its arguments. Require it once for each clone of the set, before anything in it is moved.
local set, home, Moves = script.Parent, {}, {}
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
for _, d in set:GetDescendants() do
	if d:IsA("PVInstance") then home[d] = d:GetPivot() end
end
Moves.home = home -- [thing] = its pivot as built
local shown = {}
function Moves.forget() table.clear(shown) end -- the stage calls it when it has put the set back as built
function Moves.show(name, on)
	if shown[name] == on then return end
	shown[name] = on
	for _, d in assert(set:FindFirstChild(name, true), name):GetDescendants() do
		if d:IsA("BasePart") then
			if not d:GetAttribute("Clear") then d:SetAttribute("Clear", d.Transparency) end
			d.Transparency = if on then d:GetAttribute("Clear") else 1
		elseif d:IsA("SurfaceGui") or d:IsA("Light") then
			d.Enabled = on
		end
	end
end
function Moves.light(name, on)
	for _, d in set[name]:GetDescendants() do
		if d:IsA("Light") then d.Enabled = on end
		if d.Name == "Bulb" then
			d.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			d.Color = if on then Color3.fromRGB(186, 88, 40) else Color3.fromRGB(246, 232, 208)
		end
	end
end
function Moves.clock(hours)
	local c = set.Clock
	c.HourHand:PivotTo(home[c.HourHand] * CFrame.Angles(0, 0, -rad(hours * 30)))
	c.MinuteHand:PivotTo(home[c.MinuteHand] * CFrame.Angles(0, 0, -rad(hours % 1 * 360)))
end
function Moves.door(u)
	set.HouseDoor:PivotTo(home[set.HouseDoor] * CFrame.Angles(0, rad(-100 * u), 0))
end

-- Dominoes. Each book turns round its bottom edge; a book only falls once the one before it touches it.
local function crossed(a, b, ta, tb) -- do two leaning books overlap? ta, tb = their angles
	local sa, ca, sb, cb = sin(ta), cos(ta), sin(tb), cos(tb)
	local gap = b.x - b.w - a.x -- between their facing sides at the foot
	local qx, qy = gap + b.w - b.w * cb + b.h * sb, b.w * sb + b.h * cb -- top left corner of b, seen from the edge of a
	if qx * ca - qy * sa < 0 and qx * sa + qy * ca < a.h then return true end
	local px, py = a.h * sa - (gap + b.w - b.w * cb), a.h * ca - b.w * sb -- top right corner of a, seen from the left foot of b
	return px * cb - py * sb > 0 and px * sb + py * cb < b.h
end
local function free(s) return if s <= 0 then 0 else math.min(pi / 2, 0.06 * (math.exp(7.5 * s) - 1)) end
local books
function Moves.books(t)
	if not books then
		books = {}
		for i = 1, 99 do
			local m = set.BookRow:FindFirstChild("Book" .. i)
			if not m then break end
			books[i] = { m = m, x = home[m].X, w = m:GetAttribute("W"), h = m:GetAttribute("H"), from = 0 }
		end
		for i = 2, #books do
			local a, s = books[i - 1], 0
			while s < 1 and not crossed(a, books[i], free(s), 0) do s += 1 / 240 end
			books[i].from = a.from + s
		end
	end
	local after
	for i = #books, 1, -1 do
		local b = books[i]
		local turn = free(t - b.from)
		if not after then
			turn = math.min(turn, rad(50)) -- the last one comes to rest on the bookend
		else
			for step = 1, 90 do -- the first angle at which it would run into the next book
				local hi = turn * step / 90
				if crossed(b, after, hi, after.turn) then
					local lo = turn * (step - 1) / 90
					for _ = 1, 8 do
						local mid = (lo + hi) / 2
						if crossed(b, after, mid, after.turn) then hi = mid else lo = mid end
					end
					turn = lo
					break
				end
			end
		end
		b.turn, after = turn, b
		b.m:PivotTo(home[b.m] * CFrame.Angles(0, 0, -turn))
	end
	return books[#books].from -- seconds until the last one starts to fall
end

-- The sea. Strokes swell, drift towards the shore and shrink again; the foam slides up the sand and back.
function Moves.waves(t)
	for _, name in { "Waves", "WavesLeft", "MoonPath" } do
		for _, p in set:FindFirstChild(name, true):GetChildren() do
			local k = p:GetAttribute("K") -- width, seconds for one life, phase
			local u = (t / k.Y + k.Z) % 1
			p.Size = Vector3.new(math.max(0.05, k.X * sin(pi * u) ^ 0.6), p.Size.Y, p.Size.Z)
			p.CFrame = home[p] * CFrame.new(0, 0, p:GetAttribute("Drift") * (u - 0.5))
		end
	end
	for _, p in set:FindFirstChild("Glints", true):GetChildren() do
		local k = p:GetAttribute("K")
		local s = k.X * math.max(0, sin(2 * pi * (t / k.Y + k.Z))) ^ 3
		p.Size = Vector3.new(math.max(0.05, s), math.max(0.05, s), 0.05)
	end
	for _, n in { 1, 2, 3 } do -- three lines of foam, each 9 s long, 3 s apart
		local b, u = set.Sea["Breaker" .. n], (t / 9 + n / 3) % 1
		b:PivotTo(home[b] * CFrame.new(sin(t * 0.3 + n) * 0.6, 0, 24 * u ^ 1.25))
		local thick = math.clamp(math.min(u * 5, (1 - u) * 4), 0, 1)
		for _, p in b:GetChildren() do p.Size = Vector3.new(p.Size.X, p.Size.Y, math.max(0.05, p:GetAttribute("Wide") * thick)) end
	end
	local swash = set.Sea.Swash
	swash:PivotTo(home[swash] * CFrame.new(0, 0, 1.5 * sin(t * 0.7) + 0.35 * sin(t * 1.63 + 1)))
	local boat = set.Sea.Boat
	boat:PivotTo(home[boat] * CFrame.new(0.5 * t, 0.25 * sin(t * 1.1), 0) * CFrame.Angles(0, 0, rad(2.5) * sin(t * 0.9)))
	for i, g in set.Gulls:GetChildren() do
		local a = t * 0.22 + i * 2.1
		local place = home[g] * CFrame.new(16 * sin(a), 1.4 * sin(t * 0.8 + i), 0) * CFrame.Angles(0, 0, -0.25 * cos(a))
		g:PivotTo(place)
		for s, wing in { [-1] = g.WingL, [1] = g.WingR } do
			wing:PivotTo(place * CFrame.Angles(0, 0, s * (0.25 + 0.5 * sin(t * 5 + i))))
		end
	end
end
-- Shot 33: a band of dark sea, `width` studs wide (0 to 6), stands where the wall was.
function Moves.darkSea(width, t)
	Moves.show("DarkSea", width > 0.05)
	for i, p in set.DarkSea:GetChildren() do
		local k = p:GetAttribute("K")
		if p.Name == "Water" then
			p.Size = Vector3.new(math.max(0.05, width), p.Size.Y, p.Size.Z)
		elseif p.Name == "Foam" then -- both edges of the band, bulging in and out
			p.CFrame = home[p] * CFrame.new(k.X * (width / 2 + 0.14 * sin(t * 1.3 + k.Y)), 0, 0)
		else -- small waves inside it
			p.Size = Vector3.new(math.max(0.05, math.min(k.X, width * 0.5) * (0.6 + 0.4 * sin(t * 1.7 + k.Y))), p.Size.Y, p.Size.Z)
			p.CFrame = home[p] * CFrame.new(k.Z * width * 0.2 + 0.15 * sin(t + k.Y), 0.12 * sin(t * 1.2 + k.Y), 0)
		end
	end
end
return Moves
]==]

local function clock(par, x, y, z, d, rim, face, hand) -- faces +Z
	return section("Clock", function(m)
		disk(m, d, 0.24, x, y, z, rim, M.Wood)
		disk(m, d * 0.84, 0.06, x, y, z + 0.13, face)
		for i = 1, 12 do
			local a = rad(i * 30)
			P(m, V(d * (i % 3 == 0 and 0.05 or 0.025), d * 0.08, 0.02), x + math.sin(a) * d * 0.345, y + math.cos(a) * d * 0.345, z + 0.17, hand, nil, 0, 0, -i * 30)
		end
		for name, k in { HourHand = { 0.24, 0.055 }, MinuteHand = { 0.35, 0.035 } } do
			local h = P(m, V(d * k[2], d * k[1], 0.03), x, y + d * k[1] * 0.42, z + (name == "HourHand" and 0.2 or 0.24), hand)
			h.Name = name
			h.PivotOffset = C(0, -d * k[1] * 0.42, 0)
		end
		disk(m, d * 0.09, 0.05, x, y, z + 0.27, rgb(238, 120, 92))
	end, par)
end
local function book(par, w, h, d, x, y, z, col) -- spine towards +Z; x = its right side, y = its bottom
	local m = Instance.new("Model")
	P(m, V(w, h, d), x - w / 2, y + h / 2, z, col)
	P(m, V(w * 0.7, 0.02, d - 0.08), x - w / 2, y + h + 0.005, z - 0.03, rgb(250, 244, 226))
	P(m, V(w + 0.02, h * 0.07, 0.02), x - w / 2, y + h * 0.78, z + d / 2, rgb(255, 236, 190))
	P(m, V(w * 0.56, h * 0.26, 0.02), x - w / 2, y + h * 0.42, z + d / 2, rgb(255, 248, 232))
	m.WorldPivot = O * C(x, y, z)
	m:SetAttribute("W", w)
	m:SetAttribute("H", h)
	m.Parent = par
	return m
end
local BOOKS = { rgb(238, 112, 92), rgb(88, 178, 190), rgb(250, 196, 92), rgb(120, 136, 206), rgb(238, 150, 168), rgb(124, 186, 128), rgb(244, 146, 84), rgb(78, 120, 168) }
local function pot(par, d, x, y, z, col, plant, pcol) -- y = the floor it stands on
	can(par, d * 0.82, d * 0.72, x, y, z, col, M.Plaster)
	can(par, d, d * 0.2, x, y + d * 0.7, z, col:Lerp(WHITE, 0.12), M.Plaster)
	can(par, d * 0.84, 0.05, x, y + d * 0.87, z, rgb(92, 66, 54))
	if plant == "bush" then
		bush(par, d * 1.7, d * 1.5, d * 1.7, x, y + d * 0.7, z, pcol)
	elseif plant then -- long leaves
		for i = 1, 9 do
			local a, h = i * 40 + rnd(-12, 12), plant * rnd(0.7, 1.05)
			local lean = rnd(10, 38)
			at(x, y + d * 0.85, z, a, function() blob(par, V(d * 0.2, h, d * 0.07), 0, h / 2 * math.cos(rad(lean)), h / 2 * math.sin(rad(lean)), pick(LEAF), nil, lean) end)
		end
	end
end
local function finish(name, moves) -- put the built set in its place
	local m = Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = "Moves", MOVES, root
	local old = sets:FindFirstChild(name)
	if old then old:Destroy() end
	root.Name, root.Parent = name, sets
	local n = 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	for _, want in moves do assert(root:FindFirstChild(want, true), name .. " has no " .. want) end
	assert(n <= 2500, name .. " is too heavy: " .. n)
	return name .. " " .. n
end

---------------------------------------------------------------- 101_Porch: x = studs right of the shared wall
local function porch()
	rng, O, root = Random.new(21), C(2900, 0, 0), Instance.new("Model")
	local WOOD, WOOD2, PALE, BEAM = rgb(226, 178, 126), rgb(212, 158, 108), rgb(250, 240, 222), rgb(178, 118, 80)
	local TEAL, CORAL, SAND, CLAY = rgb(92, 184, 190), rgb(244, 132, 106), rgb(252, 230, 188), rgb(226, 128, 90)
	local EDGE = 0.32 -- left of this is Nell's home

	section("Deck", function(m)
		for i = 0, 22 do -- planks along the porch
			P(m, V(13.66, 0.3, 0.64), 7.15, -0.15, 7.6 - i * 0.66, WOOD:Lerp(WOOD2, rnd(0, 1)), M.Wood)
		end
		P(m, V(13.6, 0.1, 15), 7.15, -0.32, 0.4, rgb(120, 78, 58))
		P(m, V(13.9, 0.7, 0.3), 7.2, -0.4, 8.05, PALE, nil)
		for i = 0, 6 do
			for _, z in { 7.6, -6.6 } do P(m, V(0.4, 2.8, 0.4), 0.7 + i * 2.1, -1.8, z, BEAM, M.Wood) end
		end
		P(m, V(0.62, 3.2, 0.3), 0.1, -1.7, 8.02, PALE) -- these two close the gap in front of the shared wall
		P(m, V(0.62, 0.3, 2.3), 0.02, -0.16, 6.78, WOOD, M.Wood)
		for i = 1, 25 do -- lattice under the front edge
			P(m, V(0.1, 2.5, 0.08), 0.6 + i * 0.5, -1.9, 7.75, PALE, nil, 0, 0, 28)
			P(m, V(0.1, 2.5, 0.08), 0.6 + i * 0.5, -1.9, 7.68, PALE, nil, 0, 0, -28)
		end
		P(m, V(13.6, 2.8, 0.1), 7.15, -1.8, 7.2, rgb(110, 88, 92))
		P(m, V(13.6, 2.8, 0.1), 7.15, -1.8, -6.3, rgb(110, 88, 92))
	end)
	section("Rail", function(m)
		for _, x in { 0.5, 4.9, 9.4, 13.8 } do
			P(m, V(0.34, 3, 0.34), x, 1.5, -7, PALE, nil)
			blob(m, V(0.44, 0.44, 0.44), x, 3.14, -7, TEAL)
		end
		P(m, V(13.4, 0.16, 0.3), 7.15, 2.78, -7, PALE, nil)
		P(m, V(13.4, 0.1, 0.12), 7.15, 0.4, -7, PALE, nil)
		for i = 0, 29 do if i % 10 ~= 0 then P(m, V(0.09, 2.3, 0.09), 0.5 + i * 0.443, 1.6, -7, PALE, nil) end end
	end)
	section("Roof", function(m) -- open beams with flowers, so that the sun comes in
		P(m, V(0.4, 9.6, 0.4), 13.72, 4.8, 5.6, PALE) -- no post on the left: it would hide him in the shots with both homes
		for _, x in { 0.62, 13.72 } do P(m, V(0.36, 6.6, 0.36), x, 6.3, -7, PALE, nil) end
		for _, z in { 5.6, -7 } do P(m, V(14.2, 0.5, 0.4), 7.4, 9.7, z, PALE, nil) end
		for i = 0, 10 do
			local s = P(m, V(0.2, 0.34, 14.6), 0.8 + i * 1.3, 10.05, -0.7, PALE, nil)
			s.CastShadow = false
		end
		for i = 0, 15 do P(m, V(13.8, 0.06, 0.34), 7.4, 10.26, -7 + i * 0.5, rgb(240, 208, 150), M.Fabric).CastShadow = false end -- reed mat over the back half
		local PINK = { rgb(248, 122, 168), rgb(255, 152, 186), rgb(236, 96, 150) }
		for i = 0, 15 do -- bougainvillea along the back and front beams
			local front = i % 2 == 0
			local x = 3.6 + i * 0.68
			bush(m, rnd(1.8, 2.8), rnd(0.8, 1.5), 1.1, x, front and 9.7 or 9.3, front and 5.6 or -7, i % 3 == 0 and pick(LEAF) or pick(PINK))
		end
		for i = 0, 21 do -- hanging trails: leaves, then flowers
			local x, z, l = rnd(3.4, 13.8), i % 2 == 0 and 5.7 or -6.9, rnd(0.7, 2)
			bar(m, V(x, 9.6, z), V(x, 9.6 - l, z), 0.04, LEAF[3])
			for k = 1, math.floor(l * 5) do
				local pink, side = k > l * 2.6, k % 2 * 2 - 1
				blob(m, V(pink and 0.2 or 0.15, pink and 0.24 or 0.32, 0.08), x + side * 0.09, 9.6 - k / 5, z + rnd(-0.06, 0.06), pink and pick(PINK) or pick(LEAF), nil, rnd(-30, 30), 0, side * (pink and 30 or 48))
			end
		end
	end)
	section("Panel", function(m) -- a bit of white wall for the clock, the calendar and the jar
		for i = 0, 3 do P(m, V(0.68, 8.9, 0.2), 0.68 + i * 0.7, 4.75, -6.7, rgb(255, 248, 236):Lerp(rgb(238, 226, 206), rnd(0, 1)), nil) end
		P(m, V(2.9, 0.16, 0.3), 1.73, 9.1, -6.66, TEAL, nil)
		P(m, V(1.1, 0.1, 0.62), 2.45, 3.9, -6.3, BEAM, M.Wood) -- shelf for the jar
		for _, x in { 2.1, 2.8 } do P(m, V(0.08, 0.3, 0.3), x, 3.7, -6.45, BEAM, M.Wood) end
		for i = 0, 2 do -- shells on a string
			bar(m, V(0.5 + i * 0.32, 3.9, -6.5), V(0.5 + i * 0.32, 3.2 - i % 2 * 0.3, -6.5), 0.03, PALE)
			blob(m, V(0.26, 0.24, 0.12), 0.5 + i * 0.32, 3.15 - i % 2 * 0.3, -6.48, ({ rgb(255, 196, 180), rgb(255, 236, 214), rgb(250, 170, 160) })[i + 1])
		end
	end)
	clock(root, 1.72, 7.1, -6.5, 1.9, CORAL, rgb(255, 252, 242), INK)
	section("Calendar", function(m)
		local p = P(m, V(1.3, 1.7, 0.06), 1.1, 5.05, -6.56, WHITE)
		p.Name = "Page"
		local g = gui(p)
		box(g, 65, 20, 130, 40, CORAL)
		text(g, 65, 21, 120, 32, "MARCH", WHITE).Name = "Month"
		text(g, 65, 82, 110, 80, "12").Name = "Day"
		for i = 0, 20 do box(g, 17 + i % 7 * 16, 132 + i // 7 * 13, 9, 7, i < 9 and rgb(250, 190, 170) or rgb(206, 214, 220), 2) end
		for _, x in { 0.75, 1.45 } do P(m, V(0.05, 0.16, 0.12), x, 5.92, -6.54, INK) end
	end)
	section("Jar", function(m)
		local glass = can(m, 0.72, 0.8, 2.45, 3.96, -6.28, rgb(206, 240, 244), M.Glass)
		glass.Transparency = 0.62
		can(m, 0.56, 0.1, 2.45, 4.76, -6.28, CORAL)
		P(m, V(0.5, 0.26, 0.02), 2.45, 4.34, -5.9, PALE)
		for k = 1, 6 do
			hide(section("Coins" .. k, function(c)
				for i = 1, 5 do
					local a = i * 72 + k * 31
					local p = P(c, V(0.05, 0.24, 0.24), 2.45 + math.cos(rad(a)) * 0.17, 3.93 + k * 0.1, -6.28 + math.sin(rad(a)) * 0.17, rgb(255, 200, 84), M.SmoothPlastic, 0, rnd(0, 90), 90 + rnd(-14, 14), "Part", Enum.PartType.Cylinder)
					p.Reflectance = 0.1
				end
			end, m))
		end
	end)

	section("Shelf", function(m) -- the long low shelf the row of books stands on
		P(m, V(7.5, 0.14, 1), 7.35, 1.22, -6.1, TEAL, nil)
		P(m, V(7.3, 0.1, 0.9), 7.35, 0.3, -6.1, TEAL, nil)
		for _, x in { 3.7, 7.35, 11 } do P(m, V(0.14, 1.2, 0.9), x, 0.6, -6.1, TEAL:Lerp(WHITE, 0.15), nil) end
		P(m, V(0.14, 0.9, 0.8), 10.95, 1.74, -6.1, CLAY, nil) -- bookend
		blob(m, V(0.6, 0.5, 0.5), 4.6, 0.6, -6, rgb(255, 214, 196)) -- shells, a conch, a starfish and a boat below
		blob(m, V(0.34, 0.3, 0.3), 5.05, 0.5, -5.9, rgb(255, 240, 220))
		P(m, V(1.3, 0.5, 0.7), 6.2, 0.62, -6.1, rgb(236, 200, 140), M.Fabric)
		P(m, V(1.1, 0.16, 0.7), 8.6, 0.44, -6.1, BOOKS[4])
		P(m, V(1, 0.16, 0.66), 8.65, 0.6, -6.1, BOOKS[3], nil, 0, 6)
		can(m, 0.5, 0.5, 9.9, 0.36, -6.1, CORAL)
		bush(m, 0.8, 0.5, 0.8, 9.9, 0.84, -6.1)
	end)
	section("BookRow", function(m)
		for i = 1, 14 do
			local w, h = rnd(0.2, 0.3), rnd(0.98, 1.3)
			book(m, w, h, 0.8, 4.2 + i * 0.44, 1.29, -6.1, BOOKS[(i * 3) % #BOOKS + 1]).Name = "Book" .. i
		end
	end)

	section("Desk", function(m)
		P(m, V(4.8, 0.16, 2.2), 8.3, 2.62, 1, rgb(244, 200, 144), M.Wood)
		P(m, V(4.5, 0.36, 1.9), 8.3, 2.36, 1, WOOD2, M.Wood)
		for _, x in { 6.15, 10.45 } do for _, z in { 0.15, 1.85 } do P(m, V(0.22, 2.3, 0.22), x, 1.15, z, WOOD2, M.Wood) end end
		P(m, V(4.2, 0.12, 0.12), 8.3, 0.6, 1.85, WOOD2, M.Wood)
		can(m, 0.34, 0.5, 6.35, 2.7, 1.5, TEAL) -- pencils
		for i = 0, 3 do P(m, V(0.06, 0.7, 0.06), 6.27 + i * 0.06, 3.3, 1.45 + i % 2 * 0.1, BOOKS[i + 1], nil, rnd(-10, 10), 0, rnd(-12, 12)) end
		P(m, V(0.8, 0.02, 1), 8.9, 2.72, 0.9, WHITE, nil, 0, 8)
		P(m, V(0.8, 0.02, 1), 8.1, 2.71, 0.7, rgb(255, 250, 236), nil, 0, -6)
	end)
	section("Chair", function(m)
		P(m, V(1.7, 0.16, 1.6), 8.3, 1.42, -1.2, CORAL, nil)
		P(m, V(1.5, 0.1, 1.4), 8.3, 1.52, -1.2, rgb(255, 236, 200), M.Fabric)
		for _, x in { 7.58, 9.02 } do
			P(m, V(0.18, 1.4, 0.18), x, 0.7, -0.5, CORAL, nil)
			P(m, V(0.18, 3.1, 0.18), x, 1.55, -1.92, CORAL, nil)
		end
		for i = 0, 2 do P(m, V(1.3, 0.24, 0.1), 8.3, 2.1 + i * 0.42, -1.92, CORAL, nil) end
		m.WorldPivot = O * C(8.3, 0, -2.01)
	end)
	section("DeskLamp", function(m)
		can(m, 0.8, 0.12, 10.4, 2.7, 0.3, TEAL)
		bar(m, V(10.4, 2.8, 0.3), V(10.65, 3.9, 0.1), 0.1, TEAL)
		bar(m, V(10.65, 3.9, 0.1), V(10.15, 4.6, 0.4), 0.1, TEAL)
		P(m, V(0.5, 0.66, 0.66), 10.05, 4.5, 0.46, TEAL, nil, 0, -20, 60, "Part", Enum.PartType.Cylinder)
		P(m, V(0.2, 0.46, 0.46), 9.93, 4.34, 0.5, rgb(246, 232, 208), nil, 0, -20, 60, "Part", Enum.PartType.Cylinder).Name = "Bulb"
		light(m, "PointLight", 9.4, 4.1, 0.9, { Color = rgb(255, 196, 126), Brightness = 0.35, Range = 11, Enabled = false })
		m.WorldPivot = O * C(10.4, 2.7, 0.3)
	end)
	section("Books", function(m)
		for s, k in { { 6.9, 0.45, 5 }, { 9.85, 1.5, 4 }, { 6.75, 1.45, 0 } } do
			if k[3] > 0 then
				section("Pile" .. s, function(p)
					for i = 0, k[3] - 1 do
						local b = book(p, 0.24, rnd(1, 1.2), 0.8, 0, 0, 0, BOOKS[(i * 3 + s * 2) % #BOOKS + 1])
						b.Name = "Book" .. i + 1
						b.WorldPivot = b:GetBoundingBox()
						b:PivotTo(O * C(k[1] + rnd(-0.08, 0.08), 2.83 + i * 0.25, k[2]) * CFrame.Angles(0, rad(rnd(-14, 14)), rad(90)))
					end
				end, m)
			end
		end
	end)
	section("TextbookOpen", function(m) -- stands like a tent with its cover to the camera and room for a phone behind it
		for s = -1, 1, 2 do
			at(8.3, 2.7, 1.25, s * 24, function()
				P(m, V(0.86, 1.3, 0.05), s * 0.44, 0.65, 0, rgb(78, 128, 204))
				P(m, V(0.8, 1.22, 0.07), s * 0.42, 0.65, -0.05, rgb(255, 250, 236))
				if s == 1 then
					local g = gui(P(m, V(0.84, 1.28, 0.02), s * 0.44, 0.65, 0.03, rgb(78, 128, 204)), nil, 150)
					text(g, 63, 48, 112, 50, "MATH", WHITE)
					text(g, 63, 96, 90, 40, "a\u{00B2}+b\u{00B2}", rgb(255, 222, 120))
					box(g, 63, 148, 80, 8, WHITE, 1)
				end
			end)
		end
		P(m, V(0.1, 1.3, 0.1), 8.3, 3.35, 1.24, rgb(60, 104, 176))
		m.WorldPivot = O * C(8.3, 2.7, 1.1)
	end)
	hide(section("TextbookClosed", function(m)
		P(m, V(0.9, 0.2, 1.3), 8.3, 2.8, 1, rgb(255, 250, 236))
		P(m, V(0.94, 0.05, 1.34), 8.3, 2.725, 1, rgb(78, 128, 204))
		local p = P(m, V(0.94, 0.05, 1.34), 8.3, 2.915, 1, rgb(78, 128, 204))
		P(m, V(0.06, 0.24, 1.34), 7.83, 2.82, 1, rgb(60, 104, 176))
		text(gui(p, Enum.NormalId.Top, 150), 70, 60, 120, 54, "MATH", WHITE)
		m.WorldPivot = O * C(8.3, 2.7, 1)
	end))
	section("Cushion", function(m)
		blob(m, V(2.1, 0.44, 2.1), 1.5, 0.16, 0, CORAL, M.Fabric)
		blob(m, V(0.24, 0.1, 0.24), 1.5, 0.38, 0, rgb(255, 224, 190))
	end)
	hide(section("LowTable", function(m)
		P(m, V(2.5, 0.14, 1.5), 2.7, 1.13, 1.5, rgb(244, 200, 144), M.Wood)
		for _, x in { 1.65, 3.75 } do for _, z in { 0.95, 2.05 } do P(m, V(0.16, 1.1, 0.16), x, 0.55, z, WOOD2, M.Wood) end end
	end))
	hide(section("Futon", function(m)
		P(m, V(5.6, 0.34, 2.9), 3.3, 0.17, -2.6, rgb(255, 250, 240), M.Fabric)
		P(m, V(3.4, 0.14, 3), 4.5, 0.41, -2.6, TEAL:Lerp(WHITE, 0.25), M.Fabric)
		for i = 0, 2 do P(m, V(0.24, 0.15, 3.02), 3.4 + i * 0.9, 0.412, -2.6, WHITE, M.Fabric) end
		section("Pillow", function(p) blob(p, V(1.7, 0.7, 2.2), 1.5, 0.52, -2.6, WHITE, M.Fabric) end, m)
	end))
	section("Rug", function(m)
		for i = 0, 8 do P(m, V(0.5, 0.04, 4), 2.9 + (i - 4) * 0.5, 0.02, 0.2, i % 2 == 0 and rgb(255, 238, 208) or i % 4 == 1 and TEAL:Lerp(WHITE, 0.3) or rgb(250, 168, 144), M.Fabric) end
	end)
	section("Lanterns", function(m)
		for i, k in { { 3.9, -5.4, 8 }, { 6.2, -6.2, 7.2 }, { 8.6, -6.2, 8 }, { 11.6, -5.6, 7.2 }, { 4.2, 4.6, 8.6 }, { 10.4, 4.6, 8.7 } } do
			local x, z, y = k[1], k[2], k[3]
			bar(m, V(x, 10, z), V(x, y + 0.5, z), 0.04, INK)
			blob(m, V(0.9, 1, 0.9), x, y, z, rgb(246, 232, 208)).Name = "Bulb"
			can(m, 0.5, 0.1, x, y + 0.44, z, BEAM)
			can(m, 0.5, 0.1, x, y - 0.54, z, BEAM)
			if i ~= 6 then light(m, "PointLight", x, y - 0.8, z, { Color = rgb(255, 190, 118), Brightness = 0.14, Range = 12, Enabled = false }) end
		end
		light(m, "PointLight", 2.2, 3.4, 2.4, { Color = rgb(255, 200, 140), Brightness = 0.16, Range = 9, Enabled = false }).Parent.Name = "NearWall"
	end)
	hide(section("WallGlow", function(m) -- her message: a soft light on his side of the wall
		light(m, "PointLight", 1.6, 2.6, 1.6, { Color = rgb(255, 170, 196), Brightness = 0.7, Range = 9 })
	end))
	section("Dressing", function(m)
		pot(m, 1.3, 12.7, 0, -5.7, CLAY, 3.2)
		pot(m, 0.9, 11.9, 0, -4.7, rgb(250, 240, 224), "bush", rgb(255, 160, 184))
		pot(m, 1, 12.9, 0, 4.9, TEAL, "bush", rgb(250, 200, 96))
		for i = 0, 7 do -- a net drying over the right part of the rail, with floats
			bar(m, V(11.3 + i * 0.32, 2.9, -6.8), V(11.1 + i * 0.36, 1 + i % 2 * 0.3, -6.72), 0.035, rgb(120, 168, 172))
			if i < 6 then bar(m, V(11.3, 2.7 - i * 0.3, -6.78), V(13.5, 2.6 - i * 0.28, -6.78), 0.035, rgb(120, 168, 172)) end
		end
		for i, k in { { 11.5, 2.2 }, { 12.3, 1.5 }, { 13.2, 2.3 } } do blob(m, V(0.42, 0.42, 0.42), k[1], k[2], -6.66, i == 2 and WHITE or CORAL) end
		for i = 0, 4 do P(m, V(0.5, 0.13, 0.1), 12.55 + math.cos(rad(i * 72 + 18)) * 0.2, 2.5 + math.sin(rad(i * 72 + 18)) * 0.2, -6.62, rgb(250, 150, 96), nil, 0, 0, i * 72 + 18) end -- starfish
	end)

	---------------- the house on the right
	section("House", function(m)
		local WALL = rgb(255, 230, 198)
		P(m, V(0.4, 10.2, 1.2), 14.1, 5.1, -2.2, WALL)
		P(m, V(0.4, 10.2, 5.4), 14.1, 5.1, 5.3, WALL)
		P(m, V(0.4, 3.2, 4.2), 14.1, 8.6, 0.5, WALL)
		for _, z in { -1.72, 2.72 } do P(m, V(0.56, 7.3, 0.3), 14.05, 3.65, z, TEAL, nil) end
		P(m, V(0.56, 0.34, 4.74), 14.05, 7.2, 0.5, TEAL, nil)
		P(m, V(12, 13.2, 0.4), 20.1, 3.5, -2.8, WALL) -- towards the sea
		P(m, V(0.4, 13.2, 10.8), 26, 3.5, 2.6, WALL)
		P(m, V(12, 13.2, 0.4), 20.1, 3.5, 8, WALL)
		P(m, V(6, 0.3, 10.4), 17, -0.15, 2.6, rgb(232, 176, 128), M.WoodPlanks) -- the hall behind the door
		P(m, V(0.3, 10, 10.4), 19.6, 5, 2.6, rgb(255, 214, 160), M.Plaster)
		P(m, V(0.1, 1.4, 1.1), 19.4, 5.2, 0.3, CORAL)
		P(m, V(0.1, 1.1, 0.8), 19.34, 5.2, 0.3, rgb(150, 214, 220))
		P(m, V(1, 2.6, 1.8), 18.9, 1.3, 1.9, WOOD2, M.Wood)
		pot(m, 0.7, 18.8, 2.6, 1.9, TEAL, "bush", rgb(255, 160, 184))
		light(m, "PointLight", 17, 6.4, 1, { Color = rgb(255, 200, 134), Brightness = 0.5, Range = 13 })
		for i = 0, 7 do -- roof
			P(m, V(12.5, 0.4, 1.1), 20.4, 10.3 + i * 0.5, -3.2 + i * 0.86, CLAY:Lerp(rgb(206, 104, 74), i % 2 * 0.6), M.Plaster, 30)
			P(m, V(12.5, 0.4, 1.1), 20.4, 10.3 + i * 0.5, 8.6 - i * 0.86, CLAY:Lerp(rgb(206, 104, 74), i % 2 * 0.6), M.Plaster, -30)
		end
		for _, x in { 17.4, 22.6 } do -- windows with shutters, seen from the beach
			P(m, V(2, 2.6, 0.1), x, 5.6, -3.02, rgb(146, 206, 222), M.SmoothPlastic)
			P(m, V(0.12, 2.6, 0.14), x, 5.6, -3.06, WHITE)
			P(m, V(2, 0.12, 0.14), x, 5.6, -3.06, WHITE)
			for s = -1, 1, 2 do P(m, V(0.9, 2.8, 0.14), x + s * 1.5, 5.6, -3.08, TEAL, nil) end
			P(m, V(2.6, 0.5, 0.6), x, 4, -3.2, CLAY)
			bush(m, 2.8, 1, 1, x, 4.1, -3.2, pick({ rgb(255, 152, 186), rgb(250, 200, 96) }))
		end
		bush(m, 4, 3.4, 1.6, 24.4, 6.8, -3, rgb(248, 122, 168))
	end)
	section("HouseDoor", function(m)
		P(m, V(0.2, 6.96, 4.1), 14.1, 3.52, 0.5, TEAL:Lerp(WHITE, 0.1), nil)
		for _, y in { 1.7, 5 } do P(m, V(0.26, y < 2 and 2.2 or 3, 3), 14.1, y, 0.5, TEAL:Lerp(WHITE, 0.28)) end
		for i = -2, 2 do P(m, V(0.28, 2.9, 0.05), 14.1, 5, 0.5 + i * 0.5, TEAL) end
		for s = -1, 1, 2 do blob(m, V(0.26, 0.26, 0.26), 14.1 + s * 0.24, 3.3, 2.1, rgb(250, 200, 96)) end
		m.WorldPivot = O * C(14.1, 0, -1.55)
	end)
	section("Steps", function(m)
		P(m, V(4.1, 0.3, 4.2), 16, -0.15, -5.1, WOOD, M.WoodPlanks)
		for i = 1, 6 do
			P(m, V(3.8, 0.2, 1.16), 16, -i * 0.5 - 0.1, -6.7 - i * 1.05, WOOD:Lerp(WOOD2, rnd(0, 1)), M.Wood)
			P(m, V(3.7, 0.36, 0.1), 16, -i * 0.5 + 0.2, -6.3 - i * 1.05, PALE, nil)
		end
		for s = -1, 1, 2 do
			bar(m, V(16 + s * 1.95, -0.3, -7), V(16 + s * 1.95, -3.4, -13.4), 0.24, PALE, nil, 0.5)
			local last
			for i = 0, 3 do
				local y, z = -i * 1.02, -7.2 - i * 2.1
				P(m, V(0.24, 3, 0.24), 16 + s * 2.06, y + 0.9, z, PALE, nil)
				blob(m, V(0.34, 0.34, 0.34), 16 + s * 2.06, y + 2.5, z, TEAL)
				local top = V(16 + s * 2.06, y + 2.1, z)
				if last then
					local mid = (last + top) / 2 - V(0, 0.28, 0)
					bar(m, last, mid, 0.13, rgb(240, 214, 160), M.Fabric)
					bar(m, mid, top, 0.13, rgb(240, 214, 160), M.Fabric)
				end
				last = top
			end
		end
		P(m, V(0.24, 3, 0.24), 18, 1.5, -3.3, PALE, nil)
		P(m, V(0.12, 0.14, 4), 18, 2.8, -5.2, PALE, nil)
		pot(m, 0.9, 17.3, 0, -3.5, CLAY, "bush", rgb(255, 152, 186))
	end)

	---------------- the beach
	local function ground(m, x0, x1)
		P(m, V(x1 - x0, 1, 86), (x0 + x1) / 2, -3.5, 17.5, SAND, M.Sand)
		P(m, V(x1 - x0, 1, 22), (x0 + x1) / 2, -4.797, -36.34, SAND, M.Sand, -6.8) -- slopes under the water
	end
	local STOPS = { { 24, rgb(164, 226, 208) }, { 38, rgb(112, 208, 198) }, { 62, rgb(62, 180, 192) }, { 120, rgb(38, 148, 192) }, { 300, rgb(40, 118, 186) }, { 900, rgb(66, 138, 212) }, { 2100, rgb(120, 180, 226) } }
	local function water(m, x0, x1) -- bands of colour that get longer with the distance, so that they look equally thin
		local d = 27
		while d < 2050 do
			local far, c = d * 1.085, STOPS[#STOPS][2]
			for i = 2, #STOPS do
				if d < STOPS[i][1] then
					c = STOPS[i - 1][2]:Lerp(STOPS[i][2], math.clamp((d - STOPS[i - 1][1]) / (STOPS[i][1] - STOPS[i - 1][1]), 0, 1))
					break
				end
			end
			local p = P(m, V(x1 - x0, 1, far - d), (x0 + x1) / 2, -4.1, -(d + far) / 2, c)
			p.CastShadow, p.Reflectance = false, 0.03
			d = far
		end
	end
	local function strokes(m, n, x0, x1, neon) -- long flat strokes of foam, each swelling and fading in Moves.waves
		for i = 1, n do
			local d = 60 * (neon and 14 or 9) ^ ((i - 0.5) / n)
			local wide = d * rnd(0.05, 0.16)
			local s = rng:NextNumber()
			local col = neon and rgb(255, 240, 196) or s < 0.5 and rgb(244, 254, 252) or s < 0.8 and rgb(132, 222, 226) or rgb(34, 116, 190)
			local x = neon and 8 + d * 0.064 + rnd(-1, 1) * (3 + d * 0.03) or rnd(x0, math.min(x1, d * 0.9))
			local p = blob(m, V(neon and wide * 0.6 or wide, 0.12, d * d * 0.00013 * rnd(0.7, 1.3) + 0.2), x, -3.58, -d, col, neon and M.Neon or nil)
			p.CastShadow = false
			p:SetAttribute("K", V(p.Size.X, rnd(5, 9), rng:NextNumber()))
			p:SetAttribute("Drift", d * 0.06)
		end
	end
	section("Sand", function(m)
		ground(m, EDGE, 110)
		for i = 1, 70 do -- shells, pebbles, tufts
			local x, z = rnd(2, 34), rnd(-27, -9)
			blob(m, V(rnd(0.12, 0.3), 0.12, rnd(0.12, 0.26)), x, -2.98, z, pick({ WHITE, rgb(255, 206, 190), rgb(232, 204, 160), rgb(200, 180, 160) }), nil, 0, rnd(0, 180))
		end
		for i = 1, 16 do blob(m, V(rnd(3, 7), rnd(0.3, 0.7), rnd(2, 4)), rnd(3, 44), -3.04, rnd(-22, -9), SAND:Lerp(WHITE, 0.2), M.Sand) end
		for i = 1, 22 do -- beach grass along the porch and the steps
			local x, z = i < 13 and rnd(1, 13) or rnd(18.6, 34), i < 13 and rnd(-9, -7.6) or rnd(-13, -5)
			for k = -2, 2 do blob(m, V(0.12, rnd(1.2, 2.2), 0.06), x + k * 0.12, -2.4, z, pick({ rgb(170, 200, 112), rgb(146, 186, 108) }), nil, rnd(-14, 14), 0, k * -12) end
		end
		for i = 1, 6 do bush(m, 3, 1.9, 2, 1.6 + i * 2.1, -3.1, 9, i % 2 == 0 and rgb(140, 178, 232) or nil) end
	end)
	section("Bench", function(m)
		for i = 0, 3 do P(m, V(5, 0.14, 0.38), 12, -1.57, -23.35 - i * 0.43, rgb(244, 236, 220), nil) end
		for i = 0, 2 do P(m, V(5, 0.34, 0.12), 12, -0.9 + i * 0.46, -23.06 + i * 0.07, rgb(244, 236, 220), nil) end
		for s = -1, 1, 2 do
			P(m, V(0.24, 1.4, 1.7), 12 + s * 2.1, -2.34, -23.95, TEAL, nil)
			P(m, V(0.24, 1.9, 0.2), 12 + s * 2.1, -0.8, -22.98, TEAL, nil, 6)
			P(m, V(0.3, 0.14, 1.6), 12 + s * 2.3, -0.7, -23.95, TEAL, nil)
			P(m, V(0.2, 0.8, 0.2), 12 + s * 2.3, -1.1, -24.6, TEAL, nil)
		end
	end)
	section("Sea", function(m)
		water(m, EDGE, 1020)
		section("Waves", function(w) strokes(w, 120, 2, 260) end, m)
		section("Glints", function(w)
			for i = 1, 70 do
				local d = 50 * 8 ^ rng:NextNumber()
				local p = P(w, V(0.05, 0.05, 0.05), rnd(-0.5, 0.6) * d + 8, -3.5 + d * 0.001, -d, WHITE, M.Neon, 0, 0, 45)
				p:SetAttribute("K", V(d * rnd(0.003, 0.0065), rnd(1.6, 4), rng:NextNumber()))
			end
		end, m)
		for n = 1, 3 do -- a line of foam rolling in
			section("Breaker" .. n, function(b)
				for i = 0, 35 do
					local x = -24 + i * 3
					local z = -58 + math.noise(i * 0.31, n * 3.3) * 5 + math.sin(i * 0.9 + n) * 0.5
					for k, c in { rgb(140, 226, 222), rgb(252, 255, 253) } do -- a pale edge and the white line on it
						local p = blob(b, V(4.4, 0.1, k == 1 and 1.9 or rnd(0.5, 0.95)), x, -3.6 + k * 0.03, z - (k == 1 and 0.7 or 0), c, nil, 0, rnd(-9, 9))
						p.CastShadow = false
						p:SetAttribute("Wide", p.Size.Z)
					end
				end
				b.WorldPivot = O * C(30, -3.55, -58)
			end, m)
		end
		section("Swash", function(w) -- a scalloped edge of thin water on the sand
			for i = 0, 26 do
				local x, d = 1 + i * 2.9 + rnd(-0.5, 0.5), rnd(4, 6.4)
				can(w, d + 0.7, 0.03, x, -3.64, -33 + rnd(-0.5, 0.5), rgb(252, 255, 253)).CastShadow = false
				can(w, d, 0.03, x, -3.61 + i % 3 * 0.004, -33.35, rgb(176, 240, 224)).CastShadow = false
			end
			local old = w:GetChildren()
			w.WorldPivot = O * C(30, -3.6, -30.5) * CFrame.Angles(rad(-6.8), 0, 0)
			for _, p in old do p.CFrame = w.WorldPivot * (O * C(30, -3.64, -30.5)):ToObjectSpace(p.CFrame) * C(0.03, 0, 0) end
		end, m)
		section("Islands", function(w)
			for _, k in { { 210, -640, 190, 62, rgb(132, 190, 200) }, { 330, -720, 260, 96, rgb(150, 196, 216) }, { 96, -420, 46, 15, rgb(116, 182, 168) }, { 118, -424, 30, 24, rgb(104, 172, 158) }, { 470, -600, 200, 70, rgb(132, 190, 200) } } do
				blob(w, V(k[3], k[4] * 2, 60), k[1], -6, k[2], k[5])
			end
			can(w, 5, 17, 100, 8, -416, WHITE) -- the lighthouse
			for i = 0, 1 do can(w, 5.1, 3, 100, 12 + i * 6, -416, CORAL) end
			can(w, 3.6, 3, 100, 25, -416, rgb(255, 232, 160))
			blob(w, V(5, 4, 5), 100, 28.4, -416, CORAL)
			for _, k in { { 46, -62, 5 }, { 51, -66, 3.4 }, { 43, -58, 2.4 } } do -- rocks by the shore
				blob(w, V(k[3] * 1.3, k[3] * 1.2, k[3]), k[1], -3.9, k[2], rgb(176, 158, 158), M.Slate, 0, k[3] * 20)
				blob(w, V(k[3] * 1.5, 0.14, k[3] * 1.25), k[1], -3.56, k[2], WHITE)
			end
		end, m)
		section("Boat", function(b)
			local x, z = 26, -170
			blob(b, V(13, 5, 4.6), x, -2.6, z, WHITE)
			P(b, V(11.4, 0.5, 3.6), x, -0.9, z, WOOD2)
			P(b, V(12.6, 0.6, 4.4), x, -2.3, z, CORAL).Transparency = 1
			can(b, 0.5, 18, x + 0.6, -1, z, WOOD2)
			P(b, V(0.3, 14, 6.6), x - 3, 8.5, z, rgb(255, 250, 240), nil, 0, 90, 0, "WedgePart")
			P(b, V(0.3, 11, 4.4), x + 3.1, 7, z, CORAL, nil, 0, -90, 0, "WedgePart")
			b.WorldPivot = O * C(x, -3, z)
		end, m)
	end)
	section("Gulls", function(m)
		for i = 1, 3 do
			section("Gull" .. i, function(g)
				local x, y, z = ({ 20, 4, 34 })[i], ({ 22, 30, 26 })[i], ({ -70, -95, -90 })[i]
				blob(g, V(0.7, 0.7, 2), x, y, z, WHITE)
				for s, name in { [-1] = "WingL", [1] = "WingR" } do
					local w = blob(g, V(2.8, 0.14, 0.8), x + s * 1.3, y, z, WHITE)
					w.Name, w.PivotOffset = name, C(-s * 1.3, 0, 0)
				end
				g.WorldPivot = O * C(x, y, z)
			end, m)
		end
	end)
	section("SeaLeft", function(m) -- everything behind and beside Nell's home
		ground(m, -110, EDGE)
		water(m, -1020, EDGE)
		section("WavesLeft", function(w) strokes(w, 70, -260, 0) end, m)
		for _, k in { { -150, -560, 190, 50, rgb(140, 194, 210) }, { -60, -700, 150, 30, rgb(156, 202, 220) }, { -330, -600, 260, 90, rgb(132, 190, 200) } } do blob(m, V(k[3], k[4] * 2, 60), k[1], -6, k[2], k[5]) end
		for i = 1, 9 do bush(m, rnd(5, 9), rnd(3, 6), 5, -3 - i * 3.2, -3.4, rnd(-10, -4), i % 3 == 0 and rgb(255, 160, 190) or nil) end
		for i = 1, 20 do for k = -1, 1 do blob(m, V(0.14, rnd(1.2, 2.2), 0.06), -i * 1.4 + k * 0.16, -2.4, -13 + rnd(-2, 2), rgb(160, 194, 112), nil, 0, 0, k * -14) end end
	end)
	section("Village", function(m) -- Costa Lume on its hill, far behind the camera: only the beach shots see it
		for _, k in { { -40, 84, 130, 20 }, { 40, 96, 150, 34 }, { 110, 84, 120, 22 }, { -100, 96, 120, 30 } } do blob(m, V(k[3], k[4] * 2, 60), k[1], -4, k[2], rgb(140, 190, 120)) end
		for i = 0, 20 do
			local x, row = -52 + i * 7 + rnd(-1, 1), i % 3
			local y, z, w, h = row * 7 - 2, 56 + row * 7, rnd(5.4, 7), rnd(7, 10)
			P(m, V(w, h + 6, 6), x, y + h / 2 - 3, z, pick({ rgb(255, 246, 232), rgb(255, 214, 190), rgb(255, 232, 176), rgb(190, 226, 226), rgb(255, 196, 190) }), M.Plaster)
			for s = -1, 1, 2 do P(m, V(w + 0.6, 1.9, 3.4), x, y + h + 0.95, z + s * 1.7, CLAY, M.Plaster, 0, s * 90 - 90, 0, "WedgePart") end
			for k = 0, 3 do
				local p = P(m, V(0.9, 1.4, 0.1), x + (k % 2 - 0.5) * w * 0.5, y + h - 2 - k // 2 * 3, z - 3.02, rgb(110, 160, 182))
				p.Name = "Window"
			end
			if i % 2 == 0 then bush(m, 5, 4, 4, x + 3.4, y - 1, z - 4) end
		end
	end)
	hide(section("Night", function(m)
		local moon = disk(m, 54, 1, 90, 290, -900, rgb(255, 246, 214), M.Neon)
		moon.Name = "Moon"
		section("MoonPath", function(w) strokes(w, 60, 0, 1, true) end, m)
		for _, w in root.Village:GetChildren() do -- lit windows
			if w.Name == "Window" and rng:NextNumber() < 0.7 then
				local p = P(m, V(0.92, 1.42, 0.06), 0, 0, 0, pick({ rgb(170, 100, 44), rgb(150, 80, 34), rgb(176, 120, 64) }), M.Neon)
				p.CFrame = w.CFrame * C(0, 0, -0.06)
			end
		end
		for i = 1, 230 do -- stars, most of them over the sea
			local sea = i > 110
			local a, up, s = sea and math.pi + rnd(-0.6, 0.6) or rnd(0, 2 * math.pi), sea and rnd(0.06, 0.62) or rnd(0.12, 1.2), rnd(2, 5.5) * (i % 9 == 0 and 1.7 or 1)
			local star = P(m, V(s, s, s * 0.2), 0, 0, 0, pick({ WHITE, rgb(255, 236, 200), rgb(200, 220, 255) }), M.Neon)
			star.CFrame = CFrame.lookAt(O * V(math.sin(a) * math.cos(up) * 1250, math.sin(up) * 1250, math.cos(a) * math.cos(up) * 1250), O.Position) * CFrame.Angles(0, 0, math.pi / 4)
		end
		blob(m, V(4, 4, 4), 100, 26.5, -414, rgb(255, 232, 160), M.Neon)
		for _, x in { 17.4, 22.6 } do for s = -1, 1, 2 do for k = -1, 1, 2 do P(m, V(0.86, 1.16, 0.04), x + s * 0.5, 5.6 + k * 0.66, -3.09, rgb(160, 92, 40), M.Neon) end end end
		for _, x in { 13.9, 18.1 } do -- lanterns at the foot of the steps
			can(m, 0.5, 0.7, x, -3, -14.2, rgb(170, 84, 36), M.Neon)
			light(m, "PointLight", x, -1.9, -14.4, { Color = rgb(255, 190, 118), Brightness = 0.45, Range = 12 })
		end
		can(m, 0.5, 0.7, 15.4, -3, -23.4, rgb(170, 84, 36), M.Neon)
		light(m, "PointLight", 15.2, -1.6, -24.6, { Color = rgb(255, 190, 118), Brightness = 0.45, Range = 11 })
	end))
	hide(section("DarkSea", function(m) -- stands in front of both homes, z 8.6
		P(m, V(0.05, 22, 0.1), 0, 4, 8.6, rgb(40, 92, 146)).Name = "Water"
		for s = -1, 1, 2 do for i = 0, 54 do
			local p = blob(m, V(rnd(0.16, 0.3), 0.66, 0.1), 0, -6.8 + i * 0.4, 8.64, rgb(92, 116, 138), M.Neon)
			p.Name = "Foam"
			p:SetAttribute("K", V(s, i * 0.5 + math.sin(i * 1.7) * 0.5, 0))
		end end
		for i = 0, 43 do
			local p = blob(m, V(0.05, 0.1, 0.06), 0, -6.6 + i * 0.5, 8.68, i % 3 == 0 and rgb(170, 214, 236) or rgb(62, 116, 172))
			p.Name = "Wavelet"
			p:SetAttribute("K", V(rnd(0.7, 1.8), i * 2.4, rnd(-1, 1)))
		end
	end))
	return finish("101_Porch", { "Clock", "HourHand", "MinuteHand", "Calendar", "Jar", "Coins1", "Coins6", "BookRow", "Book14", "Chair", "DeskLamp", "Books", "Pile2", "TextbookOpen", "TextbookClosed",
		"Cushion", "LowTable", "Futon", "Pillow", "Lanterns", "WallGlow", "HouseDoor", "Bench", "Sea", "SeaLeft", "Village", "Night", "DarkSea", "Gulls" })
end

---------------------------------------------------------------- 101_Exam: the front row stands at z 2, the camera at z 8
local function exam()
	rng, O, root = Random.new(33), C(2450, 0, 0), Instance.new("Model")
	local WALL, GREEN, TRIM, WOOD = rgb(250, 244, 230), rgb(116, 176, 160), rgb(250, 250, 240), rgb(214, 154, 100)
	local BACK, FRONT = -26, 19
	section("Hall", function(m)
		for i = 0, 29 do P(m, V(24, 0.3, 1.48), 0, -0.15, BACK + 0.75 + i * 1.5, WOOD:Lerp(rgb(196, 134, 84), rnd(0, 1)), M.Wood) end
		P(m, V(24, 16, 0.5), 0, 8, BACK - 0.25, WALL)
		P(m, V(24, 4, 0.14), 0, 2, BACK + 0.07, GREEN)
		P(m, V(24, 0.24, 0.3), 0, 4.1, BACK + 0.15, TRIM)
		P(m, V(24, 0.5, 0.2), 0, 0.25, BACK + 0.16, TRIM)
		P(m, V(24, 16, 0.5), 0, 8, FRONT + 0.25, WALL).CastShadow = false
		P(m, V(25, 0.4, 46), 0, 16.2, -3.5, rgb(255, 250, 236)).CastShadow = false
		for s = -1, 1, 2 do
			local x = s * 12.25
			P(m, V(0.5, 3.6, 45), x, 1.8, -3.5, WALL)
			P(m, V(0.5, 3, 45), x, 14.5, -3.5, WALL)
			P(m, V(0.14, 3.4, 45), x - s * 0.3, 1.7, -3.5, GREEN)
			P(m, V(0.9, 0.24, 45), x - s * 0.2, 3.6, -3.5, TRIM)
			for i = 0, 6 do -- piers, and tall windows between them
				local z = BACK + 1.3 + i * 7
				P(m, V(0.5, 9.6, 2.6), x, 8.3, z, WALL)
				P(m, V(0.36, 12, 0.6), x - s * 0.36, 9.6, z, TRIM)
				if i < 6 then
					local c = z + 3.5
					for k = -1, 1, 2 do P(m, V(0.3, 9.6, 0.22), x, 8.3, c + k * 2.1, TRIM) end
					P(m, V(0.2, 9.4, 0.14), x, 8.3, c, TRIM)
					for k = 0, 3 do P(m, V(0.2, 0.14, 4.3), x, 5.6 + k * 2.2, c, TRIM) end
					for k = -1, 1, 2 do -- arch corners
						P(m, V(0.4, 1.5, 1.2), x, 12.3, c + k * 1.6, WALL, nil, k > 0 and 180 or 180, k > 0 and 180 or 0, 0, "WedgePart")
					end
					bush(m, 5, 5, 4, s * 16, 1.5 + i % 2, c, pick(LEAF))
				end
			end
		end
		for i = 0, 5 do -- roof beams with lamps
			local z = BACK + 4.8 + i * 7
			P(m, V(24, 0.6, 0.5), 0, 14.4, z, WOOD, M.Wood).CastShadow = false
			for s = -1, 1, 2 do
				P(m, V(5, 0.4, 0.4), s * 9.8, 13, z, WOOD, M.Wood, 0, 0, s * -38).CastShadow = false
				P(m, V(0.05, 2.2, 0.05), s * 4.5, 13.2, z, INK)
				blob(m, V(1.2, 1.2, 1.2), s * 4.5, 11.8, z, rgb(255, 250, 232))
				can(m, 0.7, 0.16, s * 4.5, 12.3, z, GREEN)
			end
		end
		-- back wall: notice, boards with names, portraits, doors
		local g = gui(P(m, V(6.4, 1.3, 0.1), 0, 7.4, BACK + 0.1, GREEN), nil, 60)
		text(g, 192, 40, 360, 62, "SILENCE, PLEASE", WHITE)
		for s = -1, 1, 2 do
			P(m, V(3.3, 4.9, 0.12), s * 8.6, 7.9, BACK + 0.08, WOOD, M.Wood)
			local b = gui(P(m, V(2.9, 4.5, 0.1), s * 8.6, 7.9, BACK + 0.14, rgb(92, 62, 50)), nil, 60)
			text(b, 87, 26, 150, 32, "TOP STUDENT", rgb(255, 212, 120))
			for i = 0, 8 do -- the last names are all the same one
				if s == 1 and i > 4 then text(b, 87, 62 + i * 23, 120, 20, "TAVI", rgb(255, 226, 160)) else box(b, 87, 62 + i * 23, rnd(70, 120), 7, rgb(214, 172, 110), 1) end
			end
			P(m, V(3.5, 6.9, 0.14), s * 3.4 + 0, 3.45, BACK + 0.16, TRIM)
			for k = -1, 1, 2 do
				P(m, V(1.5, 6.5, 0.14), s * 3.4 + k * 0.78, 3.25, BACK + 0.22, WOOD, M.Wood)
				P(m, V(1, 2.2, 0.1), s * 3.4 + k * 0.78, 4.8, BACK + 0.28, rgb(214, 240, 244))
				blob(m, V(0.2, 0.2, 0.2), s * 3.4 + k * 0.2, 3.2, BACK + 0.4, rgb(250, 200, 96))
			end
			pot(m, 1.5, s * 10.6, 0, BACK + 1.4, rgb(226, 128, 90), 3.4)
		end
		-- front wall, behind the camera
		P(m, V(13, 6, 0.2), 0, 6, FRONT - 0.1, WOOD, M.Wood)
		local b = gui(P(m, V(12.4, 5.4, 0.1), 0, 6, FRONT - 0.24, rgb(62, 112, 96)), Enum.NormalId.Front, 50)
		text(b, 310, 66, 420, 74, "MATH EXAM", WHITE, Enum.Font.PatrickHand)
		text(b, 200, 160, 300, 50, "x\u{00B2} + y\u{00B2} = z\u{00B2}", rgb(255, 232, 150), Enum.Font.PatrickHand)
		text(b, 430, 200, 220, 46, "3 hours", WHITE, Enum.Font.PatrickHand)
	end)
	clock(root, 0, 11, BACK + 0.2, 4, rgb(226, 128, 90), rgb(255, 252, 242), INK)
	section("Desks", function(m)
		for r = 0, 5 do for c = 0, 3 do
			section("Desk" .. r + 1 .. "_" .. c + 1, function(d)
				local x, z = -7.5 + c * 5, 2 - r * 4.6
				P(d, V(3, 0.16, 1.7), x, 2.62, z, rgb(238, 190, 132), M.Wood)
				P(d, V(2.7, 0.5, 0.1), x, 2.3, z + 0.7, WOOD, M.Wood)
				P(d, V(2.8, 0.1, 1.4), x, 2.05, z, WOOD, M.Wood)
				for k = -1, 1, 2 do
					for j = -1, 1, 2 do P(d, V(0.16, 2.6, 0.16), x + k * 1.34, 1.3, z + j * 0.66, GREEN) end
					P(d, V(0.12, 0.12, 1.3), x + k * 1.34, 0.3, z, GREEN)
				end
				P(d, V(1.6, 0.16, 1.5), x, 1.42, z - 1.9, WOOD, M.Wood) -- seat
				for k = -1, 1, 2 do for j = -1, 1, 2 do P(d, V(0.14, 1.36, 0.14), x + k * 0.66, 0.68, z - 1.9 + j * 0.6, GREEN) end end
				if not (r == 0 and c == 1) then
					local p = P(d, V(0.8, 0.02, 1.05), x + rnd(-0.15, 0.15), 2.72, z + 0.05, WHITE, nil, 0, rnd(-10, 10))
					local g = gui(p, Enum.NormalId.Top, 60)
					for i = 0, 5 do box(g, 24, 8 + i * 9, rnd(20, 36), 2, rgb(150, 160, 190)) end
					P(d, V(0.06, 0.06, 0.6), x + 0.7, 2.74, z + rnd(-0.2, 0.2), rgb(250, 196, 92), nil, 0, rnd(-40, 40))
				end
				P(d, V(0.3, 0.16, 0.5), x - 1.1, 2.78, z + 0.45, pick(BOOKS), nil, 0, rnd(-20, 20))
			end, m)
		end end
	end)
	section("RoomLight", function(m) -- soft daylight from the windows and from the front, without shadows
		for i = 0, 3 do for s = -1, 1, 2 do
			light(m, "PointLight", s * 9, 8.5, 9 - i * 10, { Color = rgb(255, 244, 220), Brightness = 0.25, Range = 26 })
		end end
		light(m, "PointLight", 0, 7.5, 11, { Color = rgb(255, 238, 214), Brightness = 0.45, Range = 24 })
	end)
	hide(section("Prize", function(m) -- the medals of shot 7
		P(m, V(3.6, 0.9, 2.2), 0, 0.45, 4.9, rgb(214, 74, 78), M.Fabric)
		P(m, V(3.7, 0.12, 2.3), 0, 0.92, 4.9, rgb(255, 206, 104))
		local one = gui(P(m, V(1, 0.7, 0.04), 0, 0.45, 6.02, rgb(214, 74, 78)), nil, 80)
		text(one, 40, 28, 60, 56, "1", rgb(255, 232, 160))
		P(m, V(2.2, 0.05, 8), 0, 0.03, 10, rgb(214, 74, 78), M.Fabric)
		local b = gui(P(m, V(5, 1.7, 0.08), 0, 8.4, 2.6, rgb(255, 250, 236)), nil, 60)
		box(b, 150, 51, 300, 102, rgb(244, 132, 106))
		box(b, 150, 51, 284, 86, rgb(255, 250, 236), 6)
		text(b, 150, 36, 262, 40, "STUDENT OF THE YEAR", rgb(206, 84, 72))
		text(b, 150, 72, 200, 24, "once again", INK)
		for s = -1, 1, 2 do bar(m, V(s * 2.4, 9.2, 2.6), V(s * 3.4, 14.2, 2.6), 0.05, TRIM) end
	end))
	return finish("101_Exam", { "Clock", "HourHand", "MinuteHand", "Desk1_2", "Desk6_4", "Prize", "RoomLight" })
end

---------------------------------------------------------------- 101_Kitchen: photos on the left of the back wall, table and cooker on the right
-- A wedding photo, 250 x 300. Every couple wears the same two hats: these two functions are the only ones that draw them.
local function groomHat(g, x, y, t) -- y = the brim
	box(g, x + 27, y - 42, 9, 46, t(rgb(255, 206, 70)), 1, 24)
	box(g, x, y - 29, 56, 54, t(rgb(52, 46, 66)), 6)
	box(g, x, y - 11, 56, 13, t(rgb(222, 64, 72)))
	box(g, x, y, 90, 12, t(rgb(52, 46, 66)), 1)
end
local function brideHat(g, x, y, t)
	box(g, x, y - 14, 62, 44, t(rgb(250, 212, 130)), 22)
	box(g, x, y - 5, 64, 11, t(rgb(246, 120, 160)))
	box(g, x, y + 2, 122, 17, t(rgb(250, 212, 130)), 1)
	for i = -1, 1 do box(g, x - 26 + i * 15, y - 9 - (i == 0 and 7 or 0), 21, 21, t(i == 0 and rgb(255, 250, 244) or rgb(246, 120, 160)), 1) end
	box(g, x - 26, y - 15, 7, 7, t(rgb(255, 206, 70)), 1)
end
local function person(g, x, tall, o, bride, t)
	local top = 300 - tall -- top of the head
	local cloth = bride and rgb(255, 252, 248) or o.suit or rgb(78, 92, 140)
	if o.long then box(g, x, top + 44, 74, 78, t(o.hair), 14) end
	box(g, x, top + 52 + tall / 2, 64, tall, t(cloth), 8)
	for s = -1, 1, 2 do box(g, x + s * 41, top + 90, 19, 74, t(cloth:Lerp(INK, 0.08)), 7) end
	if bride then
		for i = 0, 2 do box(g, x, top + 70 + i * 16, 9, 9, t(rgb(246, 176, 196)), 1) end
	else
		box(g, x, top + 84, 22, 62, t(WHITE), 3)
		box(g, x, top + 62, 26, 12, t(rgb(222, 64, 72)), 4)
	end
	box(g, x, top + 27, 60, 56, t(o.skin), 11)
	box(g, x, top + 5, 66, 20, t(o.hair), 8)
	for s = -1, 1, 2 do
		box(g, x + s * 30, top + 20, 9, 32, t(o.hair), 4)
		if o.face == "shut" then curve(g, { { x + s * 14 - 6, top + 28 }, { x + s * 14, top + 31 }, { x + s * 14 + 6, top + 28 } }, 3, t(INK))
		elseif o.face == "cool" then box(g, x + s * 14, top + 27, 24, 15, t(INK), 5)
		else box(g, x + s * 14, top + 27, 8, 12, t(INK), 1) end
		if o.glasses then
			local ring = box(g, x + s * 14, top + 27, 20, 20, WHITE, 1)
			ring.BackgroundTransparency = 1
			local line = Instance.new("UIStroke")
			line.Thickness, line.Color, line.Parent = 2, t(INK), ring
		end
		box(g, x + s * 21, top + 38, 11, 6, t(rgb(246, 150, 140)), 1)
		if o.face == "tears" then box(g, x + s * 17, top + 43, 7, 16, t(rgb(120, 196, 236)), 1) end
	end
	if o.face == "cool" then box(g, x, top + 23, 14, 4, t(INK)) end
	local dip = o.face == "stern" and -3 or o.face == "tears" and 9 or 6
	curve(g, { { x - 9, top + 42 }, { x, top + 42 + dip }, { x + 9, top + 42 } }, 3, t(rgb(130, 50, 56)))
	if o.beard then box(g, x, top + 54, 50, 26, t(o.hair), 10) end
	if o.tache then
		for s = -1, 1, 2 do box(g, x + s * 10, top + 39, 25, 11, t(o.tache), 1, s * 14) end
	end
	return top + 2
end
local LIGHT, TAN, BROWN, DEEP = rgb(255, 222, 190), rgb(240, 192, 148), rgb(190, 132, 96), rgb(134, 90, 70)
local BLACK, CHEST, GREY, RED = rgb(48, 40, 46), rgb(122, 76, 52), rgb(176, 172, 176), rgb(206, 96, 58)
local COUPLES = { -- groom, bride; h = height in the picture, drop = how far the hat slips down
	{ { skin = TAN, hair = BLACK, h = 176, face = "stern", tache = BLACK }, { skin = TAN, hair = BLACK, h = 164, face = "stern" } },
	{ { skin = BROWN, hair = BLACK, h = 202 }, { skin = BROWN, hair = BLACK, h = 112, long = true } },
	{ { skin = LIGHT, hair = CHEST, h = 116, drop = 26 }, { skin = TAN, hair = CHEST, h = 196, long = true } },
	{ { skin = DEEP, hair = BLACK, h = 180, beard = true }, { skin = BROWN, hair = BLACK, h = 160, face = "shut" } },
	{ { skin = TAN, hair = BLACK, h = 176 }, { skin = TAN, hair = CHEST, h = 168, long = true }, swap = true },
	{ { skin = LIGHT, hair = RED, h = 184, glasses = true }, { skin = LIGHT, hair = RED, h = 170, glasses = true, long = true } },
	{ { skin = TAN, hair = BLACK, h = 186, suit = rgb(120, 156, 120) }, { skin = BROWN, hair = BLACK, h = 168 }, dog = true },
	{ { skin = BROWN, hair = GREY, h = 168, beard = true, suit = rgb(140, 104, 140) }, { skin = TAN, hair = GREY, h = 158 } },
	{ { skin = TAN, hair = CHEST, h = 180, face = "cool", suit = rgb(240, 170, 80) }, { skin = TAN, hair = BLACK, h = 168, face = "cool", long = true } },
	{ { skin = DEEP, hair = BLACK, h = 174, face = "tears" }, { skin = DEEP, hair = BLACK, h = 172 } },
	{ { skin = LIGHT, hair = BLACK, h = 130, suit = rgb(90, 160, 170) }, { skin = LIGHT, hair = BLACK, h = 126, long = true }, sheep = true },
	{ { skin = BROWN, hair = CHEST, h = 196, face = "shut", suit = rgb(206, 96, 96) }, { skin = TAN, hair = RED, h = 160, face = "shut", long = true } },
	{ { skin = TAN, hair = BLACK, h = 178, beard = true, glasses = true }, { skin = BROWN, hair = BLACK, h = 174, long = true } },
	{ { skin = TAN, hair = rgb(120, 116, 122), h = 184, tache = rgb(150, 146, 152), suit = rgb(70, 120, 140) }, { skin = TAN, hair = CHEST, h = 164, long = true }, spoon = true }, -- his parents
}
local function photo(g, i)
	local k, age = COUPLES[i], math.clamp(1.15 - i * 0.13, 0, 1) -- old ones are brown, then the colour comes
	local function t(c)
		local l = c.R * 0.3 + c.G * 0.59 + c.B * 0.11
		return c:Lerp(rgb(74, 48, 36):Lerp(rgb(255, 238, 206), l), age)
	end
	box(g, 125, 150, 250, 300, t(({ rgb(150, 214, 236), rgb(255, 214, 180), rgb(190, 226, 200), rgb(252, 200, 206) })[i % 4 + 1]))
	box(g, 125, 250, 250, 100, t(i % 2 == 0 and rgb(70, 174, 196) or rgb(240, 212, 160)))
	if i % 2 == 0 then box(g, 125, 290, 250, 40, t(rgb(246, 222, 170))) end
	for _ = 1, 12 do box(g, rnd(10, 240), rnd(8, 90), 7, 7, t(pick({ WHITE, rgb(250, 160, 180), rgb(255, 222, 130) })), 1) end
	local a, b = k[1], k[2]
	local ya, yb = person(g, 78, a.h, a, false, t), person(g, 172, b.h, b, true, t)
	local one, two = k.swap and brideHat or groomHat, k.swap and groomHat or brideHat
	one(g, 78, ya + 2 + (a.drop or 0), t)
	two(g, 172, yb + 2 + (b.drop or 0), t)
	box(g, 125, 300 - math.min(a.h, b.h) + 128, 30, 16, t(a.skin), 1) -- holding hands
	if k.dog or k.sheep then
		local c = t(k.dog and rgb(190, 126, 80) or WHITE)
		box(g, 125, 284, k.dog and 40 or 62, 40, c, 16)
		box(g, 125, 258, 34, 30, k.dog and c or t(rgb(70, 60, 66)), 10)
		for s = -1, 1, 2 do
			box(g, 125 + s * 18, 256, 10, 22, k.dog and t(CHEST) or t(rgb(70, 60, 66)), 1, s * 16)
			box(g, 125 + s * 7, 255, 5, 7, t(k.dog and INK or WHITE), 1)
		end
		if k.dog then box(g, 125, 264, 10, 7, t(INK), 1) end
	end
	if k.spoon then
		box(g, 29, 196, 7, 70, t(rgb(214, 220, 230)), 1)
		box(g, 29, 158, 22, 30, t(rgb(214, 220, 230)), 1)
	end
end

local function kitchen()
	rng, O, root = Random.new(44), C(2550, 0, 0), Instance.new("Model")
	local WALL, TEAL, CORAL, WOOD, CREAM = rgb(252, 204, 158), rgb(92, 184, 190), rgb(244, 132, 106), rgb(214, 154, 100), rgb(255, 246, 226)
	local L, R, BACK = -15, 10.4, -7
	local wx, wy, ww, wh = 5.6, 6.7, 4.4, 3.8 -- the window
	section("Room", function(m)
		local function wall(x0, x1, y0, y1) P(m, V(x1 - x0, y1 - y0, 0.5), (x0 + x1) / 2, (y0 + y1) / 2, BACK - 0.25, WALL) end
		wall(L, wx - ww / 2, 0, 11)
		wall(wx + ww / 2, R, 0, 11)
		wall(wx - ww / 2, wx + ww / 2, 0, wy - wh / 2)
		wall(wx - ww / 2, wx + ww / 2, wy + wh / 2, 11)
		P(m, V(0.5, 11, 15), R + 0.25, 5.5, 0.25, WALL)
		P(m, V(0.5, 11, 15), L - 0.25, 5.5, 0.25, WALL)
		P(m, V(R - L + 1, 0.3, 15), (L + R) / 2, 11.1, 0.25, CREAM).CastShadow = false
		for i = 0, 6 do P(m, V(0.5, 0.5, 14.6), L + 2 + i * 3.7, 10.7, 0.2, WOOD, M.Wood).CastShadow = false end
		for ix = 0, 16 do for iz = 0, 9 do -- floor tiles
			P(m, V(1.47, 0.3, 1.47), L + 0.75 + ix * 1.5, -0.15, BACK + 0.75 + iz * 1.5, (ix + iz) % 2 == 0 and rgb(236, 148, 108) or rgb(255, 224, 184))
		end end
		P(m, V(R - L, 0.2, 15), (L + R) / 2, -0.28, 0.2, rgb(214, 180, 150))
		local function tiles(x0, x1, y0, rows, face)
			local w = x1 - x0
			local p = P(m, V(w, rows, 0.08), (x0 + x1) / 2, y0 + rows / 2, BACK + 0.05, CREAM)
			local g = gui(p, nil, 40)
			for c = 0, math.ceil(w) - 1 do for r = 0, rows - 1 do
				local x, y = c * 40 + 20, r * 40 + 20
				box(g, x, y, 37, 37, (c + r) % 2 == 0 and rgb(255, 252, 244) or rgb(206, 236, 238), 3)
				box(g, x, y, 13, 13, (c + r) % 2 == 0 and TEAL or CORAL, 2, 45)
			end end
		end
		tiles(L, 1.4, 0, 2)
		tiles(1.4, R, 0, 4)
		P(m, V(16.4, 0.16, 0.24), L + 8.2, 2.06, BACK + 0.1, TEAL)
		tiles(8, R, 4, 2)
	end)
	section("Photos", function(m)
		for i = 1, 14 do
			section("Photo" .. i, function(f)
				local low = i % 2 == 0
				local x, y = -13.9 + (i - 1) * 0.88, low and 4.05 or 6.15
				local tilt = ({ 0, 1.5, -1, 0, 2, 0, -2, 1, 0, -1.5, 0, 1, 0, 0 })[i]
				P(f, V(1.5, 1.75, 0.14), x, y, BACK + 0.07, pick({ rgb(222, 168, 82), rgb(150, 94, 62), rgb(196, 128, 76), TEAL }), nil, 0, 0, tilt)
				P(f, V(1.34, 1.59, 0.02), x, y, BACK + 0.15, CREAM, nil, 0, 0, tilt)
				local p = P(f, V(1.25, 1.5, 0.02), x, y, BACK + 0.17, WHITE, nil, 0, 0, tilt)
				local g = gui(p, nil, 200)
				g.LightInfluence = 0.8
				photo(g, i)
				P(f, V(0.6, 0.14, 0.04), x, y - 1, BACK + 0.03, rgb(236, 190, 96))
			end, m)
		end
	end)
	section("EmptyPlace", function(m) -- where the next photo should hang, and the two hats that wait for it
		local x, y = -0.65, 5.5
		P(m, V(1.62, 1.87, 0.02), x, y, BACK + 0.01, rgb(204, 142, 100))
		P(m, V(1.5, 1.75, 0.02), x, y, BACK + 0.02, rgb(255, 234, 208))
		P(m, V(0.6, 0.14, 0.04), x, y - 1.1, BACK + 0.03, rgb(236, 190, 96))
		P(m, V(2.1, 0.12, 0.8), x, 3.2, BACK + 0.42, WOOD, M.Wood)
		for s = -1, 1, 2 do P(m, V(0.1, 0.34, 0.5), x + s * 0.8, 3, BACK + 0.27, WOOD, M.Wood) end
		local a, b, z = x - 0.52, x + 0.48, BACK + 0.5
		can(m, 0.84, 0.06, a, 3.26, z, rgb(52, 46, 66))
		can(m, 0.54, 0.56, a, 3.3, z, rgb(52, 46, 66))
		can(m, 0.56, 0.13, a, 3.34, z, rgb(222, 64, 72))
		blob(m, V(0.09, 0.5, 0.05), a + 0.27, 3.76, z + 0.12, rgb(255, 206, 70), nil, 0, 0, -24)
		can(m, 1.06, 0.06, b, 3.26, z, rgb(250, 212, 130))
		blob(m, V(0.62, 0.68, 0.62), b, 3.5, z, rgb(250, 212, 130))
		can(m, 0.66, 0.1, b, 3.31, z, rgb(246, 120, 160))
		for i = -1, 1 do blob(m, V(0.2, 0.2, 0.14), b - 0.16 + i * 0.15, 3.42 + (i == 0 and 0.07 or 0), z + 0.32, i == 0 and WHITE or rgb(246, 120, 160)) end
	end)
	section("Nail", function(m)
		P(m, V(0.34, 0.08, 0.08), -0.65, 6.12, BACK + 0.17, rgb(96, 88, 100), M.Metal, 0, 90, 0, "Part", Enum.PartType.Cylinder)
		disk(m, 0.16, 0.05, -0.65, 6.12, BACK + 0.35, rgb(126, 118, 130), M.Metal)
	end)
	section("Window", function(m)
		local function bars(z, d)
			for s = -1, 1, 2 do P(m, V(0.24, wh + 0.3, d), wx + s * ww / 2, wy, z, TEAL) P(m, V(ww + 0.4, 0.24, d), wx, wy + s * wh / 2, z, TEAL) end
		end
		bars(BACK - 0.1, 0.7)
		P(m, V(0.12, wh, 0.14), wx, wy, BACK - 0.2, TEAL)
		P(m, V(ww, 0.12, 0.14), wx, wy + 0.5, BACK - 0.2, TEAL)
		P(m, V(ww + 0.9, 0.16, 0.8), wx, wy - wh / 2 - 0.1, BACK + 0.25, CREAM)
		for s = -1, 1, 2 do for i = 0, 4 do -- curtains
			P(m, V(0.24, wh + 0.5 - i * 0.05, 0.16), wx + s * (ww / 2 + 0.25 - i * 0.2), wy + 0.05, BACK + 0.24 + i % 2 * 0.07, i % 2 == 0 and WHITE or rgb(255, 226, 206), M.Fabric)
		end end
		for i = 0, 11 do P(m, V(0.42, 0.7 + i % 2 * 0.12, 0.1), wx - 2.4 + i * 0.436, wy + wh / 2 - 0.1, BACK + 0.42, i % 2 == 0 and CORAL or WHITE, M.Fabric) end
		pot(m, 0.56, wx - 1.5, wy - wh / 2, BACK + 0.35, CORAL, "bush", rgb(122, 184, 98))
		pot(m, 0.5, wx + 1.5, wy - wh / 2, BACK + 0.35, CREAM, 1)
		P(m, V(240, 0.5, 200), wx, 1.5, -170, rgb(64, 172, 204)).CastShadow = false -- the sea outside
		blob(m, V(90, 30, 30), wx - 40, 1, -250, rgb(146, 200, 204))
		blob(m, V(60, 18, 30), wx + 34, 1, -240, rgb(166, 210, 216))
		for i = 1, 14 do blob(m, V(rnd(6, 16), 0.1, 1.4), wx + rnd(-40, 40), 1.8, -rnd(80, 200), WHITE).CastShadow = false end
	end)
	section("Counter", function(m)
		P(m, V(6, 2.5, 1.9), 4.9, 1.25, BACK + 1, TEAL)
		P(m, V(6.2, 0.2, 2.1), 4.9, 2.6, BACK + 1.05, CREAM)
		for i = 0, 3 do
			P(m, V(1.3, 1.9, 0.08), 2.75 + i * 1.45, 1.3, BACK + 1.97, TEAL:Lerp(WHITE, 0.3))
			blob(m, V(0.16, 0.16, 0.16), 3.2 + i * 1.45, 1.9, BACK + 2.05, rgb(250, 200, 96))
		end
		for i, k in { { 2.5, 0.5, 0.7, CORAL }, { 3.1, 0.44, 0.5, CREAM }, { 3.6, 0.36, 0.36, rgb(250, 200, 96) } } do -- tins
			can(m, k[2], k[3], k[1], 2.7, BACK + 0.6, k[4])
			can(m, k[2] + 0.06, 0.08, k[1], 2.7 + k[3], BACK + 0.6, WOOD)
		end
		blob(m, V(1.5, 0.5, 1.1), 6.6, 2.9, BACK + 1, rgb(120, 176, 190)) -- bowl of lemons
		for i = 0, 4 do blob(m, V(0.4, 0.34, 0.34), 6.3 + i * 0.16, 3.1 + i % 2 * 0.1, BACK + 0.85 + i % 3 * 0.16, rgb(255, 216, 84), nil, 0, i * 50) end
		-- cooker
		P(m, V(2.3, 2.6, 2), 9.15, 1.3, BACK + 1.05, CREAM)
		P(m, V(2.4, 0.14, 2.1), 9.15, 2.66, BACK + 1.08, rgb(96, 92, 108))
		P(m, V(1.7, 1.2, 0.08), 9.15, 1.1, BACK + 2.08, rgb(88, 82, 98))
		P(m, V(1.8, 0.1, 0.12), 9.15, 1.9, BACK + 2.14, CORAL)
		for i = 0, 3 do disk(m, 0.22, 0.1, 8.4 + i * 0.5, 2.3, BACK + 2.1, CORAL) end
		can(m, 0.9, 0.6, 8.7, 2.74, BACK + 0.8, CORAL)
		can(m, 0.96, 0.08, 8.7, 3.34, BACK + 0.8, CORAL:Lerp(WHITE, 0.2))
		can(m, 0.8, 0.14, 9.7, 2.74, BACK + 1.3, rgb(80, 74, 88))
		-- shelves above it
		for k = 0, 1 do
			P(m, V(2.1, 0.12, 0.8), 9.3, 6.4 + k * 1.7, BACK + 0.45, WOOD, M.Wood)
			for i = 0, 3 do
				local c = pick({ CORAL, TEAL, CREAM, rgb(250, 200, 96), rgb(255, 170, 190) })
				if k == 0 then can(m, 0.38, rnd(0.5, 0.9), 8.5 + i * 0.52, 6.46, BACK + 0.45, c) else disk(m, 0.9, 0.06, 8.6 + i * 0.42, 8.6, BACK + 0.3 + i * 0.06, c) end
			end
		end
		P(m, V(2, 0.08, 0.08), 9.3, 6.2, BACK + 0.8, rgb(250, 200, 96))
		for i = 0, 2 do
			P(m, V(0.06, 0.9, 0.06), 8.7 + i * 0.6, 5.75, BACK + 0.8, rgb(96, 92, 108))
			disk(m, 0.46 - i * 0.06, 0.1, 8.7 + i * 0.6, 5.2, BACK + 0.8, i == 1 and CORAL or rgb(236, 170, 110))
		end
		for i = 0, 7 do blob(m, V(0.2, 0.32, 0.2), 1.9, 7.9 - i * 0.2, BACK + 0.2, i % 2 == 0 and rgb(255, 246, 232) or rgb(222, 64, 72), nil, 0, 0, i * 40) end -- garlic and peppers
		P(m, V(0.05, 1.9, 0.05), 1.9, 7.4, BACK + 0.12, WOOD)
	end)
	section("Table", function(m)
		can(m, 3.7, 0.16, 5.6, 2.54, 0.4, rgb(238, 190, 132), M.Wood)
		can(m, 2.5, 0.03, 5.6, 2.7, 0.4, rgb(255, 250, 240), M.Fabric)
		can(m, 2.2, 0.03, 5.6, 2.71, 0.4, rgb(250, 168, 144), M.Fabric)
		can(m, 0.5, 2.4, 5.6, 0.1, 0.4, WOOD, M.Wood)
		can(m, 1.8, 0.2, 5.6, 0, 0.4, WOOD, M.Wood)
	end)
	for i, k in { { 5.6, -2.2 }, { 2.9, 0.6 }, { 8.3, 0.6 } } do
		section("Stool" .. i, function(m)
			can(m, 1.6, 0.18, k[1], 1.32, k[2], ({ TEAL, CORAL, rgb(250, 200, 96) })[i])
			for a = 45, 315, 90 do bar(m, V(k[1] + math.cos(rad(a)) * 0.4, 1.34, k[2] + math.sin(rad(a)) * 0.4), V(k[1] + math.cos(rad(a)) * 0.72, 0, k[2] + math.sin(rad(a)) * 0.72), 0.15, WOOD, M.Wood) end
			m.WorldPivot = O * C(k[1], 0, k[2])
		end)
	end
	section("SoupPot", function(m)
		can(m, 1.1, 0.66, 5.6, 2.74, 0.4, CORAL)
		can(m, 1.2, 0.1, 5.6, 3.36, 0.4, CORAL:Lerp(WHITE, 0.25))
		can(m, 1, 0.04, 5.6, 3.43, 0.4, rgb(255, 186, 92))
		for s = -1, 1, 2 do P(m, V(0.3, 0.1, 0.4), 5.6 + s * 0.68, 3.2, 0.4, CORAL:Lerp(WHITE, 0.25)) end
		bar(m, V(5.7, 3.3, 0.5), V(6.15, 4.1, 0.1), 0.07, WOOD, M.Wood)
		for i = 0, 3 do blob(m, V(0.2, 0.06, 0.16), 5.35 + i * 0.17, 3.47, 0.3 + i % 2 * 0.25, i % 2 == 0 and rgb(122, 184, 98) or rgb(246, 120, 84)) end
	end)
	for i, k in { { 5.6, -0.95 }, { 4.35, 0.7 }, { 6.85, 0.7 } } do
		section("Soup" .. i, function(m)
			can(m, 0.5, 0.1, k[1], 2.74, k[2], CREAM)
			can(m, 0.84, 0.16, k[1], 2.82, k[2], CREAM)
			can(m, 0.98, 0.14, k[1], 2.96, k[2], TEAL)
			can(m, 0.84, 0.03, k[1], 3.085, k[2], rgb(255, 186, 92))
			for j = 0, 2 do blob(m, V(0.14, 0.05, 0.12), k[1] - 0.18 + j * 0.17, 3.12, k[2] + (j % 2 - 0.5) * 0.24, j == 1 and rgb(246, 120, 84) or rgb(122, 184, 98)) end
			m.WorldPivot = O * C(k[1], 2.74, k[2])
		end)
	end
	section("Lamp", function(m)
		P(m, V(0.06, 1.8, 0.06), 5.6, 10, 0.4, INK)
		blob(m, V(2, 1.5, 2), 5.6, 8.9, 0.4, CORAL)
		can(m, 2.06, 0.14, 5.6, 8.66, 0.4, CREAM)
		blob(m, V(0.9, 0.8, 0.9), 5.6, 8.5, 0.4, rgb(255, 236, 190), M.Neon)
		light(m, "PointLight", 5.6, 7.4, 1, { Color = rgb(255, 214, 160), Brightness = 0.5, Range = 12 })
	end)
	section("RoomLight", function(m)
		for i = 0, 3 do light(m, "PointLight", -12.6 + i * 4, 6.4, -0.6, { Color = rgb(255, 236, 206), Brightness = 0.26, Range = 13 }) end
		light(m, "PointLight", 5.6, 6.5, 6, { Color = rgb(255, 232, 200), Brightness = 0.46, Range = 17 })
	end)
	return finish("101_Kitchen", { "RoomLight", "Photos", "Photo14", "Nail", "EmptyPlace", "Soup1", "Soup3", "SoupPot", "Stool1", "Stool3", "Lamp" })
end

---------------------------------------------------------------- run
local out = {}
for name, fn in { Porch = porch, Exam = exam, Kitchen = kitchen } do
	if not ONLY or ONLY[name] then table.insert(out, fn()) end
end
assert(not workspace:FindFirstChild("101_Porch"))
return table.concat(out, "\n")
