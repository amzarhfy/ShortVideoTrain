-- Episode 101: the phones and everything on their screens. Run this file before props101.luau (that one borrows the drawn potato).
-- Makes: ServerStorage.Props.PhoneN101 (Nell, lilac) and PhoneT101 (Tavi, coral), ServerStorage.Sets["101_Phone"] (the giant phone),
-- ModuleScript ReplicatedStorage.Screen101. Running it again gives the same result; it checks every screen at the end.
--
-- HAND PHONES  0.6 x 1.1 x 0.08, with a part `Screen` (0.54 x 0.96). Weld it into a hand with an empty turn, the phone is already turned in it:
--     weld.Part0, weld.Part1, weld.C0 = model.RightHand, phone.Grip, CFrame.new(0, -0.16, 0)
--     Forearm level and pointing forward: the phone stands upright, its screen faces the holder. The hand covers only its foot.
--
-- GIANT PHONE  `101_Phone`, middle of the screen at (2650, 9, 0), 9 x 16 studs, looking towards +Z.
--     Screen fills an upright picture: camera (2650, 9, 22) looking at (2650, 9, 0), fov 40. With the case round it: z = 25.
--     Part `Screen` = where the screen is drawn. Model `Case` = its parts; lilac (Nell's) as built, for Tavi's set their Color to (255, 122, 100).
--     Part `Backdrop` = the plain wall behind it, recolour it freely.
--
-- SCREENS
--   local step = require(Screen101)(phone.Screen, NAME, OPTIONS)   draws on any phone; a new call on the same part replaces the old picture
--   if step then step(t) end                                       t = seconds since the shot began, any order; always call it once after drawing
--   (in Edit, require a fresh Clone of the module: Edit keeps the old version of a module it has required before)
--   Call it after the phone stands in the workspace. Screens that show a person live in PlayerGui (StarterGui in Edit), because pictures of
--   3D people are not drawn inside the workspace; they go away with the phone.
--   Options of every screen: clock = "21:41" (top left), wake = seconds (black until then, then lights up), bright = 1 (the screen fits itself to the Look
--   that is on when it is drawn, so set the Look first)
--
--   off        black glass. No step.
--   home       the gull flies in (0 to 0.9 s), lands, "Gullmail" appears (0.8 to 1.3 s), then it blinks and bobs.
--   swipe      up to four show-offs fly past (arm, sports car, big fish, bigger fish), then it stops dead on the potato. stop = 1.6.
--              At stop + 0.35 a star of light runs over the sunglasses. stop = 0.2 gives the last fish and then the potato.
--   potato     exactly the picture swipe stops on, at once.
--   chat       messages = { { from = "me" or "them", text = "...", at = 0.5 }, ... }; picture = "potato", "cloud1" to "cloud3", "cloudpotato",
--              "Nell" or "Tavi" in place of text; typed = 1.2 types it letter by letter in the field during the 1.2 s before `at` (shows a keyboard).
--              typing = { { from = "them", at = 1, till = 2.5 } } shows dots. with = "Tavi" (who the other one is; "Nell" on his phone).
--              size = 70 (letters). It scrolls by itself once it is full.
--   clouds     a cloud. another cloud. big cloud. me. every = 0.45 (seconds for each; the last one stays).
--   voice      a voice message: at = 0.2 (pops up), play = 0.6 (starts to play), length = 2.4. with, as in chat.
--   photo      who = "Tavi" or "Nell", face = "shy", loads from the top: at = 0.3, load = 1.4. caption = "...", place as in call.
--   call       who, face = "smile" or faces = { { 0, "shy" }, { 2, "happy" } }, talk = { { 0.5, 1.8 }, ... } moves the mouth, self = the small picture
--              (the other one unless given; false = none), selfFace, start = seconds on the timer, place = "room", "porch", "roof" or "beach",
--              day = true for daylight. They blink and breathe by themselves. who can be any model in Cast that has faces.
--   ringing    label = "MATH HOMEWORK". Rings and shakes for ever.
--   deleting   texts = { ... } typed and deleted again and again, messages = what stands above. Each text takes (letters / 14 + 0.6 + letters / 32 + 0.35) s.
--   Also: Screen101.potato(guiObject, x, y, halfHeight) draws the potato anywhere (used for the exam paper).
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local old = RS:FindFirstChild("Screen101")
if old then old:Destroy() end
local module = Instance.new("ModuleScript")
module.Name = "Screen101"
module.Source = [==[
local RS, SS, Text, Run = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("TextService"), game:GetService("RunService")
local rgb, V2, V3, off = Color3.fromRGB, Vector2.new, Vector3.new, UDim2.fromOffset
local sin, cos, rad, floor, clamp, max, min, noise = math.sin, math.cos, math.rad, math.floor, math.clamp, math.max, math.min, math.noise
local W, H = 1080, 1920
local CREAM, SEA, CORAL, NAVY, FOAM, WHITE, INK = rgb(255, 246, 230), rgb(66, 156, 198), rgb(255, 122, 100), rgb(42, 62, 92), rgb(216, 238, 246), rgb(255, 255, 255), rgb(58, 36, 36)
local SOFT = rgb(128, 146, 166)
local TITLE, BODY = Font.fromEnum(Enum.Font.FredokaOne), Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)

local function smooth(u) u = clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function out(u) u = clamp(u, 0, 1) return 1 - (1 - u) ^ 3 end
local function pop(u) -- arrives with a small overshoot
	if u <= 0 then return 0 elseif u >= 1 then return 1 end
	return 1 - math.exp(-6 * u) * cos(u * 7.5) * (1 - u)
end
local function mix(a, b, u) return a + (b - a) * u end

---------------------------------------------------------------- drawing
-- pen(parent, x, y, k, turn): draws in its own units, k pixels each, from (x, y), turned by `turn` degrees. Later things lie on top.
local z = 0
local function pen(parent, ox, oy, k, turn)
	k, turn = k or 1, turn or 0
	local c, s, P = cos(rad(turn)), sin(rad(turn)), {}
	local function at(x, y) return ox + (x * c - y * s) * k, oy + (x * s + y * c) * k end
	local function put(class, x, y, w, h, color, clear)
		z += 1
		local f, px, py = Instance.new(class), at(x, y)
		f.AnchorPoint, f.Position, f.Size, f.Rotation = V2(0.5, 0.5), off(px, py), off(max(1, w * k), max(1, h * k)), turn
		f.BorderSizePixel, f.BackgroundTransparency, f.ZIndex = 0, clear or 0, z
		if color then f.BackgroundColor3 = color else f.BackgroundTransparency = 1 end
		f.Parent = parent
		return f
	end
	local function round(f, r)
		local u = Instance.new("UICorner")
		u.CornerRadius, u.Parent = r, f
		return f
	end
	function P.sub(x, y, kk, tt) local px, py = at(x, y) return pen(parent, px, py, k * (kk or 1), turn + (tt or 0)) end
	function P.oval(x, y, w, h, color, clear) return round(put("Frame", x, y, w, h, color, clear), UDim.new(1, 0)) end
	function P.rect(x, y, w, h, color, r, clear) -- x, y = its middle
		local f = put("Frame", x, y, w, h, color, clear)
		return if r then round(f, UDim.new(0, r * k)) else f
	end
	function P.fade(x, y, w, h, top, bottom, r, angle)
		local f, g = P.rect(x, y, w, h, WHITE, r), Instance.new("UIGradient")
		g.Color, g.Rotation, g.Parent = ColorSequence.new(top, bottom), angle or 90, f
		return f
	end
	function P.ring(x, y, w, h, r, thick, color, clear) -- a frame round a box; also hides the corners of what is inside
		local f, u = P.rect(x, y, w, h, nil, r), Instance.new("UIStroke")
		u.Thickness, u.Color, u.Transparency, u.ApplyStrokeMode, u.Parent = thick * k, color, clear or 0, Enum.ApplyStrokeMode.Border, f
		return f, u
	end
	function P.text(str, x, y, w, h, size, color, font, align)
		local f = put("TextLabel", x, y, w, h)
		f.Text, f.TextSize, f.TextColor3, f.FontFace, f.TextWrapped = str, size * k, color or NAVY, font or BODY, true
		if size * k > 100 then -- letters stop growing at 100, so blow the label up
			local big, u = size * k / 100, Instance.new("UIScale")
			f.Size, u.Scale, u.Parent = off(w * k / big, h * k / big), big, f
		end
		f.TextXAlignment = align or Enum.TextXAlignment.Center
		return f
	end
	function P.group(x, y, w, h, clip) -- a frame to move about, and a pen whose origin is its top left corner (or its middle when it has no size)
		z += 1
		local f, px, py = Instance.new("Frame"), at(x, y)
		f.BackgroundTransparency, f.Position, f.Size, f.ClipsDescendants, f.ZIndex, f.Parent = 1, off(px, py), off((w or 0) * k, (h or 0) * k), clip or false, z, parent
		return f, pen(f, 0, 0, k)
	end
	function P.path(points, thick, color, closed) -- points: { x, y, leftX, leftY, rightX, rightY } with handles as offsets
		z += 1
		local p, list = Instance.new("Path2D"), {}
		local function turned(x, y) return off((x * c - y * s) * k, (x * s + y * c) * k) end
		for i, q in points do
			local px, py = at(q[1], q[2])
			list[i] = Path2DControlPoint.new(off(px, py), turned(q[3] or 0, q[4] or 0), turned(q[5] or 0, q[6] or 0))
		end
		p.Thickness, p.Color3, p.Closed, p.ZIndex = max(1, thick * k), color, closed or false, z
		p.Parent = parent
		p:SetControlPoints(list)
		return p
	end
	function P.curve(x0, y0, cx, cy, x1, y1, thick, color, flat) -- bends towards (cx, cy); round ends unless flat
		local a = 2 / 3
		P.path({ { x0, y0, 0, 0, (cx - x0) * a, (cy - y0) * a }, { x1, y1, (cx - x1) * a, (cy - y1) * a, 0, 0 } }, thick, color)
		if not flat then P.oval(x0, y0, thick, thick, color) P.oval(x1, y1, thick, thick, color) end
	end
	function P.line(x0, y0, x1, y1, thick, color, flat) P.curve(x0, y0, (x0 + x1) / 2, (y0 + y1) / 2, x1, y1, thick, color, flat) end
	-- A filled shape through the points: thin rows of colour under a smooth outline that hides their steps.
	-- o = { top, bottom, shade = { color, from, soft }, light = { color, till }, line = color, thick }
	function P.blob(points, o)
		local n, poly, lo, hi = #points, {}, math.huge, -math.huge
		local function p(i) return points[(i - 1) % n + 1] end
		for i = 1, n do
			local a, b, d, e = p(i - 1), p(i), p(i + 1), p(i + 2)
			for j = 0, 9 do
				local u = j / 10
				local function f(q) return 0.5 * (2 * b[q] + (d[q] - a[q]) * u + (2 * a[q] - 5 * b[q] + 4 * d[q] - e[q]) * u * u + (3 * b[q] - a[q] - 3 * d[q] + e[q]) * u ^ 3) end
				local x, y = at(f(1), f(2))
				table.insert(poly, { x, y })
				lo, hi = min(lo, y), max(hi, y)
			end
		end
		local thick = max(2, (o.thick or 5) * k)
		local row = clamp(floor(thick * 0.5), 2, 6)
		for y = floor(lo), hi, row do
			local cuts, m = {}, y + row / 2
			for i, a in poly do
				local b = poly[i % #poly + 1]
				if (a[2] <= m) ~= (b[2] <= m) then table.insert(cuts, a[1] + (m - a[2]) / (b[2] - a[2]) * (b[1] - a[1])) end
			end
			table.sort(cuts)
			for i = 1, #cuts - 1, 2 do
				z += 1
				local f, color = Instance.new("Frame"), (o.top):Lerp(o.bottom or o.top, clamp((m - lo) / (hi - lo), 0, 1))
				f.BorderSizePixel, f.Position, f.Size, f.BackgroundColor3, f.ZIndex = 0, off(cuts[i], y), off(max(1, cuts[i + 1] - cuts[i]), row + 1), color, z
				if o.shade or o.light then
					local g, keys, soft = Instance.new("UIGradient"), {}, 0.07
					local function key(u, q) table.insert(keys, ColorSequenceKeypoint.new(u, q)) end
					if o.light then key(0, o.light[1]) key(o.light[2] - soft, o.light[1]) key(o.light[2] + soft, color) else key(0, color) end
					if o.shade then
						local dark = color:Lerp(o.shade[1], 0.85)
						key(o.shade[2] - soft, color) key(o.shade[2] + soft, dark) key(1, dark)
					else key(1, color) end
					g.Color, g.Parent = ColorSequence.new(keys), f
					f.BackgroundColor3 = WHITE
				end
				f.Parent = parent
			end
		end
		if o.line then
			local list = {}
			for i = 1, n do
				local a, b, d = p(i - 1), p(i), p(i + 1)
				local tx, ty = (d[1] - a[1]) / 6, (d[2] - a[2]) / 6
				list[i] = { b[1], b[2], -tx, -ty, tx, ty }
			end
			P.path(list, o.thick or 5, o.line, true)
		end
	end
	return P
end

---------------------------------------------------------------- the potato, 200 units tall from its middle
local SPUD = { { -12, -100 }, { 26, -97 }, { 54, -72 }, { 64, -28 }, { 73, 18 }, { 72, 60 }, { 46, 92 }, { 0, 101 }, { -48, 93 }, { -76, 58 }, { -75, 14 }, { -62, -26 }, { -54, -72 } }
local LENS = { { 5, -19 }, { 34, -25 }, { 69, -23 }, { 76, -14 }, { 68, 12 }, { 48, 24 }, { 24, 21 }, { 9, 4 } }
local function potato(P)
	local line = rgb(92, 54, 34)
	for _, s in { -1, 1 } do -- two leaves on a sprout
		P.blob({ { 9, -112 }, { 9 + s * 14, -131 }, { 9 + s * 37, -136 }, { 9 + s * 30, -117 } }, { top = rgb(150, 206, 92), bottom = rgb(92, 162, 66), line = rgb(52, 98, 50), thick = 4 })
	end
	P.curve(6, -96, 11, -104, 9, -115, 7, rgb(92, 150, 66))
	P.blob(SPUD, { top = rgb(236, 190, 122), bottom = rgb(206, 146, 80), shade = { rgb(168, 108, 60), 0.8 }, light = { rgb(246, 212, 152), 0.14 }, line = line, thick = 5 })
	for _, d in { { -46, 50, 9, 6 }, { 36, 74, 10, 6 }, { -14, 82, 7, 5 }, { 52, 36, 6, 5 }, { -62, 20, 5, 6 }, { 14, 54, 5, 4 }, { -34, -76, 6, 4 }, { 34, -80, 7, 5 } } do
		P.oval(d[1], d[2], d[3], d[4], rgb(160, 100, 56))
	end
	for _, d in { { -40, 70 }, { 46, 56 }, { -6, -84 } } do P.curve(d[1] - 7, d[2], d[1], d[2] + 7, d[1] + 7, d[2], 3, rgb(140, 86, 48)) end
	for _, x in { -46, 50 } do P.oval(x, 10, 24, 13, rgb(244, 120, 90), 0.55) end
	P.curve(-16, 20, 10, 40, 34, 15, 5.5, line) -- a very small, very pleased smile
	P.curve(30, 9, 38, 12, 39, 20, 4, line)
	P.curve(28, -72, 46, -88, 64, -74, 7, line) -- one eyebrow goes up
	local G = P.sub(0, -32, 1.02, -5)
	for _, s in { -1, 1 } do
		local pts = {}
		for i, q in LENS do pts[i] = { q[1] * s, q[2] } end
		G.blob(pts, { top = rgb(20, 20, 32), bottom = rgb(74, 66, 120), line = rgb(14, 12, 20), thick = 7 })
		G.line(s * 40 - 14, 8, s * 40 + 2, -14, 7, rgb(150, 166, 216)) -- two bars of sky in each lens
		G.line(s * 40 - 1, 9, s * 40 + 11, -8, 3.5, rgb(150, 166, 216))
	end
	G.line(-72, -20, 72, -20, 8, rgb(14, 12, 20))
	G.line(-52, -21, -22, -22, 2.5, rgb(120, 122, 150))
	G.line(24, -22, 54, -21, 2.5, rgb(120, 122, 150))
end

---------------------------------------------------------------- pictures. Each is drawn round (0, 0) in a box w x h.
local function puff(P, list, white, dark) -- a cloud out of circles, darker below
	for _, q in list do P.oval(q[1], q[2] + q[3] * 0.16, q[3] * 2 + 6, q[3] * 2, dark) end
	for _, q in list do P.oval(q[1], q[2], q[3] * 2, q[3] * 1.9, white) end
end
local PICTURES = {}
function PICTURES.potato(P, w, h)
	local sea = h * 0.02
	P.fade(0, 0, w, h, rgb(96, 196, 236), rgb(214, 242, 246))
	P.oval(w * 0.3, -h * 0.36, 210, 210, rgb(255, 250, 214), 0.5)
	P.oval(w * 0.3, -h * 0.36, 150, 150, rgb(255, 244, 176))
	puff(P, { { -w * 0.33, -h * 0.3, 56 }, { -w * 0.25, -h * 0.32, 74 }, { -w * 0.16, -h * 0.3, 50 } }, WHITE, rgb(206, 232, 244))
	P.fade(0, sea + h * 0.12, w, h * 0.24, rgb(40, 150, 196), rgb(110, 212, 214))
	for i, q in { { -0.3, 0.05 }, { 0.12, 0.08 }, { 0.36, 0.13 }, { -0.14, 0.14 } } do P.rect(w * q[1], sea + h * q[2], 120 + i * 20, 7, rgb(224, 248, 248), 3) end
	P.fade(0, h * 0.38, w, h * 0.26, rgb(255, 232, 180), rgb(244, 206, 142))
	P.rect(0, h * 0.25, w, 16, WHITE)
	for i = -4, 4 do P.rect(i * w * 0.088, h * 0.395, w * 0.09, h * 0.13, if i % 2 == 0 then CORAL else CREAM) end -- its own towel
	for i = -7, 7 do P.rect(i * w * 0.056, h * 0.469, 10, 26, CREAM, 5) end
	P.oval(0, h * 0.385, w * 0.5, 54, rgb(150, 70, 60), 0.5)
	local glass = P.sub(w * 0.37, h * 0.3, 1.5) -- and its own drink
	glass.line(-6, 10, 20, -76, 7, CORAL)
	glass.blob({ { -34, -40 }, { 34, -40 }, { 20, 50 }, { -20, 50 } }, { top = rgb(255, 206, 110), bottom = rgb(255, 130, 110), line = rgb(120, 70, 70), thick = 4 })
	glass.blob({ { -62, -66 }, { -24, -96 }, { 14, -70 }, { -24, -66 } }, { top = SEA, bottom = SEA, line = rgb(40, 90, 120), thick = 4 })
	glass.line(-24, -70, -12, -36, 4, rgb(140, 90, 60))
	potato(P.sub(-26, h * 0.035, h * 0.0034, 4))
end
function PICTURES.arm(P, w, h)
	P.fade(0, 0, w, h, rgb(255, 196, 92), rgb(246, 110, 84))
	for i = -3, 3 do P.sub(0, h * 0.1, 1, i * 26).rect(0, -h * 0.5, 54, h, rgb(255, 220, 140), nil, 0.65) end
	local A, skin = P.sub(-20, h * 0.1, w * 0.0049), { top = rgb(246, 186, 142), bottom = rgb(226, 148, 108), shade = { rgb(190, 104, 80), 0.84 }, line = INK, thick = 4.5 }
	A.blob({ { 32, 30 }, { 30, -30 }, { 38, -74 }, { 78, -76 }, { 88, -30 }, { 90, 30 }, { 62, 56 } }, skin)
	A.blob({ { -130, 6 }, { -84, 0 }, { -46, -34 }, { -6, -56 }, { 28, -36 }, { 42, 6 }, { 82, 20 }, { 88, 52 }, { 50, 70 }, { -20, 62 }, { -70, 78 }, { -130, 86 } }, skin)
	A.blob({ { 24, -92 }, { 32, -118 }, { 62, -126 }, { 92, -112 }, { 94, -82 }, { 74, -66 }, { 38, -66 } }, skin)
	for i = 0, 3 do A.curve(34 + i * 15, -116 + math.abs(i - 1) * 2, 30 + i * 15, -104, 36 + i * 15, -94, 3.5, INK) end
	A.curve(28, -84, 52, -76, 70, -86, 4, INK)
	A.curve(-46, -22, -4, -44, 24, -18, 3.5, rgb(190, 104, 80))
	A.curve(-30, 2, 0, 10, 34, 2, 3.5, rgb(190, 104, 80))
	A.curve(50, -50, 62, -30, 54, -8, 3, rgb(150, 120, 190))
	A.blob({ { -130, -6 }, { -92, -10 }, { -84, 40 }, { -96, 94 }, { -130, 96 } }, { top = rgb(54, 74, 132), line = INK, thick = 4.5 })
	local T = A.sub(-34, 32, 0.9) -- his tattoo is about himself
	T.blob({ { 0, -12 }, { 12, -20 }, { 24, -10 }, { 18, 6 }, { 0, 22 }, { -18, 6 }, { -24, -10 }, { -12, -20 } }, { top = CORAL, bottom = rgb(226, 74, 80), line = rgb(130, 40, 56), thick = 3 })
	T.text("ME", 0, 0, 60, 24, 17, WHITE, TITLE)
	for _, d in { { 104, -60, 16 }, { 112, -20, 12 }, { -2, -84, 14 } } do A.sub(d[1], d[2], d[3] / 20, 20).blob({ { 0, -16 }, { 8, 4 }, { 0, 12 }, { -8, 4 } }, { top = rgb(170, 226, 250), line = rgb(60, 120, 170), thick = 3 }) end
end
function PICTURES.car(P, w, h)
	P.fade(0, -h * 0.14, w, h * 0.72, rgb(122, 92, 196), rgb(255, 176, 130))
	P.oval(w * 0.12, h * 0.02, 380, 380, rgb(255, 226, 150))
	for i, q in { { -0.4, 0.3 }, { -0.26, 0.2 }, { -0.1, 0.34 }, { 0.3, 0.26 }, { 0.43, 0.38 } } do P.rect(w * q[1], h * (0.22 - q[2] / 2), w * 0.13, h * q[2], rgb(86, 62, 140):Lerp(rgb(120, 80, 150), i % 2)) end
	P.rect(0, h * 0.36, w, h * 0.28, rgb(70, 62, 92))
	P.rect(0, h * 0.225, w, 14, rgb(250, 214, 170))
	for i = -2, 2 do P.rect(i * w * 0.24, h * 0.42, w * 0.13, 16, CREAM, 8) end
	local C = P.sub(0, h * 0.19, w * 0.0046)
	C.oval(0, 42, 212, 18, rgb(36, 30, 54), 0.4)
	C.line(-88, -26, -84, -6, 5, INK) C.rect(-88, -28, 34, 7, rgb(190, 26, 48), 3)
	C.blob({ { -48, -8 }, { -28, -40 }, { 12, -42 }, { 46, -8 } }, { top = rgb(190, 232, 250), bottom = rgb(90, 130, 180), line = INK, thick = 4.5 })
	C.line(-6, -41, -4, -8, 5, INK)
	C.blob({ { -98, -10 }, { -50, -14 }, { 40, -14 }, { 84, 0 }, { 102, 18 }, { 98, 36 }, { 0, 38 }, { -94, 36 }, { -102, 12 } }, { top = rgb(255, 84, 84), bottom = rgb(206, 26, 52), line = INK, thick = 4.5 })
	C.curve(-88, 6, 0, -2, 78, 10, 3, rgb(255, 190, 180))
	C.oval(88, 14, 18, 10, rgb(255, 250, 200)) C.rect(-97, 8, 7, 12, rgb(255, 210, 90), 3)
	C.rect(4, 12, 12, 3, INK, 1) C.rect(-58, 16, 26, 12, INK, 4)
	for _, x in { -60, 58 } do C.oval(x, 34, 42, 42, INK) C.oval(x, 34, 25, 25, rgb(226, 226, 236)) for i = 0, 2 do C.sub(x, 34, 1, i * 60).rect(0, 0, 4, 24, rgb(120, 120, 140)) end C.oval(x, 34, 8, 8, INK) end
	for i, y in { -30, -6, 18 } do C.rect(-130 - i * 4, y, 34, 4, WHITE, 2, 0.3) end
end
local function fisher(P, w, h, big)
	P.fade(0, -h * 0.1, w, h * 0.8, rgb(150, 214, 230), rgb(236, 246, 226))
	for i = -3, 3 do P.oval(i * w * 0.18, h * 0.1, w * 0.26, h * 0.24, rgb(112, 172, 128):Lerp(rgb(86, 148, 116), i % 2)) end
	P.fade(0, h * 0.33, w, h * 0.36, rgb(70, 160, 186), rgb(40, 110, 150))
	for i, q in { { -0.34, 0.24 }, { 0.3, 0.21 }, { 0.1, 0.44 }, { -0.28, 0.42 } } do P.rect(w * q[1], h * q[2], 130 + i * 22, 8, rgb(190, 232, 236), 4) end
	local M = P.sub(0, h * (if big then 0.02 else -0.02), w * 0.0052)
	local skin, vest, cap = { top = rgb(244, 190, 150), bottom = rgb(228, 160, 122), shade = { rgb(200, 126, 96), 0.84 }, line = INK, thick = 4 }, if big then rgb(226, 120, 70) else rgb(110, 138, 84), if big then rgb(60, 110, 170) else rgb(206, 64, 62)
	M.blob({ { -52, -2 }, { -20, -10 }, { 20, -10 }, { 52, -2 }, { 58, 50 }, { 54, 130 }, { -54, 130 }, { -58, 50 } }, { top = vest, bottom = vest:Lerp(INK, 0.25), line = INK, thick = 4 })
	M.blob({ { -32, -60 }, { 0, -66 }, { 32, -60 }, { 36, -30 }, { 28, -4 }, { 0, 2 }, { -28, -4 }, { -36, -30 } }, skin)
	M.blob({ { -36, -52 }, { -32, -76 }, { 0, -88 }, { 32, -76 }, { 36, -52 }, { 0, -58 } }, { top = cap, bottom = cap:Lerp(INK, 0.2), line = INK, thick = 4 })
	M.blob({ { -46, -50 }, { 0, -60 }, { 46, -50 }, { 0, -47 } }, { top = cap:Lerp(INK, 0.25), line = INK, thick = 4 })
	for _, s in { -1, 1 } do
		if big then M.curve(s * 21, -34, s * 14, -42, s * 7, -34, 4.5, INK) else M.oval(s * 14, -34, 9, 11, INK) M.oval(s * 14 - 2, -36, 3, 4, WHITE) end
		M.oval(s * 24, -20, 13, 7, CORAL, 0.5)
	end
	M.blob({ { -15, -20 }, { 0, -17 }, { 15, -20 }, { 9, -7 }, { -9, -7 } }, { top = WHITE, line = INK, thick = 3.5 })
	if not big then M.curve(-18, -24, -6, -30, 0, -24, 6, rgb(120, 78, 50)) M.curve(18, -24, 6, -30, 0, -24, 6, rgb(120, 78, 50)) end
	local F = M.sub(0, if big then 50 else 34, if big then 1.28 else 0.74, if big then -6 else 4)
	local body = if big then { top = rgb(120, 150, 196), bottom = rgb(232, 236, 244), line = INK, thick = 4 } else { top = rgb(110, 176, 150), bottom = rgb(238, 240, 206), line = INK, thick = 5 }
	F.blob({ { 74, 0 }, { 108, -34 }, { 100, 0 }, { 108, 34 } }, body)
	F.blob({ { -20, -30 }, { 8, -58 }, { 34, -28 } }, body)
	F.blob({ { -98, 2 }, { -62, -28 }, { -6, -38 }, { 48, -24 }, { 86, -4 }, { 86, 6 }, { 48, 26 }, { -6, 38 }, { -62, 30 } }, body)
	F.curve(-54, -24, -38, 2, -54, 26, 3.5, INK)
	for i = 0, 2 do F.curve(-20 + i * 26, -12, -10 + i * 26, 0, -20 + i * 26, 12, 3, rgb(90, 120, 150)) end
	F.oval(-72, -6, 17, 17, WHITE) F.oval(-73, -5, 9, 9, INK) -- it did not see this coming
	F.curve(-92, 14, -82, 8, -76, 14, 3.5, INK)
	for _, s in { -1, 1 } do
		local H = M.sub(s * (if big then 58 else 40), if big then 88 else 54, 1)
		H.blob({ { -14, -10 }, { 0, -15 }, { 14, -10 }, { 15, 8 }, { 0, 14 }, { -15, 8 } }, skin)
		for i = -1, 1 do H.line(i * 7, -10, i * 7, -3, 2.5, INK) end
	end
	if big then for _, d in { { -88, -44, 1 }, { 86, -52, 0.8 }, { -70, 112, 0.7 } } do M.sub(d[1], d[2], d[3], 16).blob({ { 0, -15 }, { 8, 3 }, { 0, 11 }, { -8, 3 } }, { top = rgb(200, 238, 252), line = rgb(60, 120, 170), thick = 3 }) end end
end
function PICTURES.fish(P, w, h) fisher(P, w, h, false) end
function PICTURES.fish2(P, w, h) fisher(P, w, h, true) end

local function birds(P, w, h) for _, q in { { 0.26, -0.36, 1 }, { 0.36, -0.31, 0.7 } } do local B = P.sub(w * q[1], h * q[2], q[3]) B.curve(-34, 0, -16, -22, 0, 2, 6, NAVY) B.curve(0, 2, 16, -22, 34, 0, 6, NAVY) end end
function PICTURES.cloud1(P, w, h)
	P.fade(0, 0, w, h, rgb(70, 168, 228), rgb(196, 232, 244))
	local C = P.sub(0, 0, w * 0.0044)
	puff(C, { { -66, 16, 26 }, { -38, -4, 38 }, { 0, -20, 46 }, { 40, -2, 36 }, { 70, 18, 24 }, { 0, 16, 40 }, { 30, 22, 28 }, { -34, 22, 28 } }, WHITE, rgb(184, 214, 236))
	puff(C, { { -60, -96, 12 }, { -46, -100, 15 }, { -30, -96, 11 } }, rgb(240, 250, 255), rgb(190, 222, 240))
	birds(P, w, h)
end
function PICTURES.cloud2(P, w, h)
	P.fade(0, 0, w, h, rgb(255, 150, 130), rgb(255, 226, 170))
	P.oval(-w * 0.2, h * 0.28, 260, 260, rgb(255, 246, 200))
	for i, q in { { -20, -70, 1 }, { 24, -14, 1.3 }, { -30, 44, 0.9 }, { 50, 76, 0.7 } } do
		puff(P.sub(q[1] * w * 0.006, q[2] * w * 0.006, w * 0.0036 * q[3]), { { -60, 4, 14 }, { -34, -4, 22 }, { 0, -2, 26 }, { 34, 2, 20 }, { 62, 8, 12 } }, rgb(255, 236, 226), rgb(240, 150, 150))
	end
end
function PICTURES.cloud3(P, w, h)
	P.fade(0, 0, w, h, rgb(54, 128, 200), rgb(170, 220, 240))
	puff(P.sub(0, h * 0.02, min(w * 0.0052, h * 0.0042)), { { -62, 62, 34 }, { -72, 20, 30 }, { -36, 30, 40 }, { -44, -24, 36 }, { -8, -54, 40 }, { 30, -36, 38 }, { 20, 10, 48 }, { 62, 12, 32 }, { 56, 58, 36 }, { 0, 62, 40 }, { -14, -2, 44 } }, WHITE, rgb(178, 204, 232))
	P.rect(0, h * 0.47, w, h * 0.06, rgb(40, 110, 150))
end
function PICTURES.cloudpotato(P, w, h)
	P.fade(0, 0, w, h, rgb(64, 166, 230), rgb(206, 238, 246))
	local C, list = P.sub(0, h * 0.05, min(w * 0.0043, h * 0.0035)), {}
	for i, q in SPUD do
		local n = SPUD[i % #SPUD + 1]
		table.insert(list, { q[1] * 0.84, q[2] * 0.84, 19 + (i * 7) % 5 })
		table.insert(list, { (q[1] + n[1]) * 0.43, (q[2] + n[2]) * 0.43, 17 + (i * 5) % 6 })
	end
	for _, q in { { 0, -50, 46 }, { 4, 0, 52 }, { -10, 44, 52 }, { 24, 44, 46 } } do table.insert(list, q) end
	puff(C, { { -4, -128, 9 }, { -18, -134, 11 }, { 22, -130, 9 }, { 36, -136, 11 }, { 9, -118, 8 } }, WHITE, rgb(196, 224, 242))
	puff(C, list, WHITE, rgb(186, 214, 236))
	for _, s in { -1, 1 } do puff(C, { { s * 20, -32, 14 }, { s * 36, -36, 17 }, { s * 52, -32, 14 }, { s * 36, -24, 15 } }, rgb(112, 146, 190), rgb(90, 122, 168)) end
	C.rect(0, -38, 110, 9, rgb(112, 146, 190), 4)
	C.curve(-16, 24, 10, 42, 32, 20, 7, rgb(150, 184, 216))
	birds(P, w, h)
end

---------------------------------------------------------------- the gull: a round white bird with a coral letter
-- Returns flap(up, blink): up = 1 wings high to -1 wings low; nil = folded.
local WINGS = {
	up = { { 26, -12 }, { 20, -60 }, { -16, -112 }, { -72, -138 }, { -58, -96 }, { -44, -48 }, { -22, -6 }, { 6, 4 } },
	down = { { 26, -12 }, { 22, 40 }, { -8, 86 }, { -52, 112 }, { -46, 72 }, { -38, 32 }, { -24, 0 }, { 0, -12 } },
	folded = { { 26, -14 }, { -8, -24 }, { -52, -4 }, { -104, 22 }, { -60, 30 }, { -8, 26 }, { 22, 8 } },
}
local function gull(P, letter)
	local line = rgb(54, 86, 116)
	local sets = { up = {}, down = {}, folded = {} }
	local function wing(name, dx, tone)
		local f, Q = P.group(0, 0)
		Q.sub(dx, 0).blob(WINGS[name], { top = tone, bottom = tone:Lerp(SEA, 0.16), line = line, thick = 5 })
		table.insert(sets[name], f)
	end
	wing("up", 24, rgb(190, 214, 230)) wing("down", 24, rgb(190, 214, 230))
	P.blob({ { -92, 20 }, { -58, 2 }, { -52, 22 } }, { top = rgb(150, 190, 214), line = line, thick = 5 })
	P.blob({ { -72, 14 }, { -40, -14 }, { 0, -40 }, { 24, -74 }, { 62, -76 }, { 82, -44 }, { 66, 0 }, { 30, 42 }, { -20, 48 }, { -58, 34 } }, { top = WHITE, bottom = rgb(238, 246, 250), line = line, thick = 5 })
	P.oval(68, -27, 16, 12, CORAL, 0.5)
	local eye, shut = P.oval(58, -48, 12, 15, NAVY), P.rect(58, -47, 15, 4, NAVY, 2)
	P.blob({ { 80, -46 }, { 100, -42 }, { 114, -34 }, { 100, -28 }, { 79, -30 } }, { top = rgb(255, 176, 84), bottom = CORAL, line = line, thick = 4 })
	for _, x in { -10, 12 } do P.line(x, 48, x + 2, 62, 5, CORAL) P.line(x - 2, 63, x + 11, 63, 5, CORAL) end
	if letter then
		local L = P.sub(104, -4, 1, 8)
		L.rect(0, 0, 62, 44, line, 8) L.rect(0, 0, 54, 36, CREAM, 5)
		L.line(-24, -15, 0, 5, 4, CORAL) L.line(24, -15, 0, 5, 4, CORAL)
	end
	for _, n in { "up", "down", "folded" } do wing(n, 0, rgb(206, 226, 238)) end
	local function flap(up, blink)
		eye.Visible, shut.Visible = not blink, blink == true
		local now = if not up then "folded" elseif up > 0 then "up" else "down"
		for n, list in sets do for _, f in list do f.Visible = n == now end end
	end
	flap()
	return flap
end

---------------------------------------------------------------- people
-- Three layers: the model without its drawn face, the drawn face, then only what hangs over it (fringe, glasses, moustache).
local FRONT = { "MeshPartAccessory", "Accessory (bg)", "Accessory (Short Chop Bangs)", "Accessory (Meshes/glasses", "Accessory (Father Jean Moustache" } -- the starts of their names
local function inFront(a)
	for _, n in FRONT do if a:IsA("Accessory") and a.Name:sub(1, #n) == n then return true end end
	return false
end
local function scaled(x, k)
	local function u(v) return UDim2.new(v.X.Scale, v.X.Offset * k, v.Y.Scale, v.Y.Offset * k) end
	for _, d in x:GetDescendants() do
		if d:IsA("GuiObject") then
			d.Position, d.Size = u(d.Position), u(d.Size)
		elseif d:IsA("Path2D") then
			local pts = d:GetControlPoints()
			for i, p in pts do pts[i] = Path2DControlPoint.new(u(p.Position), u(p.LeftTangent), u(p.RightTangent)) end
			d.Thickness *= k
			d:SetControlPoints(pts)
		end
	end
end
local function cast(who)
	local folder = if Run:IsRunning() then RS:FindFirstChild("Cast") else SS:FindFirstChild("Cast")
	return assert(folder and folder:FindFirstChild(who), "Screen101: nobody called " .. tostring(who) .. " in Cast")
end
-- x, y = middle of the head, S = pixels per stud, box = size of the picture. Returns show(expression) and the frame to move.
local function person(P, who, x, y, S, box, names, night)
	local model = cast(who)
	local holder, Q = P.group(0, 0, box.X, box.Y)
	local function layer(front)
		z += 1
		model.Faces.Archivable = false -- thousands of pieces that this copy does not need
		local v, m, c = Instance.new("ViewportFrame"), model:Clone(), Instance.new("Camera")
		v.Size, v.BackgroundTransparency, v.ZIndex, v.Parent = off(box.X, box.Y), 1, z, holder
		v.Ambient, v.LightColor, v.LightDirection = if night then rgb(206, 190, 196) else rgb(222, 218, 220), if night then rgb(190, 160, 140) else rgb(190, 184, 172), V3(-0.5, -0.9, 0.9)
		model.Faces.Archivable = true
		for _, d in m:GetDescendants() do
			if front and d:IsA("BasePart") and not inFront(d.Parent) then d.Transparency = 1 end
		end
		m:PivotTo(CFrame.new())
		local world = Instance.new("WorldModel")
		m.Parent, world.Parent = world, v
		local head = m.Head.Position -- only right now: the joints settle when the model enters the game
		local far = 9
		c.FieldOfView = math.deg(2 * math.atan(box.Y / S / 2 / (far - 0.6)))
		local eye = head + V3((x - box.X / 2) / S, (y - box.Y / 2) / S, -far)
		c.CFrame = CFrame.lookAt(eye, eye + V3(0, 0, 1))
		c.Parent, v.CurrentCamera = v, c
	end
	layer(false)
	local plate, k, faces = model.FacePlate.Size.X * S, 0, {}
	for name in names do
		for _, n in { name, name .. "_talk", name .. "_blink" } do
			local src = model.Faces:FindFirstChild(n)
			if not src then error(`Screen101: {who} has no face "{n}"`) end
			k = plate / src.CanvasSize.X
			z += 1
			local f = Instance.new("Frame")
			f.BackgroundTransparency, f.Position, f.Size, f.ZIndex, f.Visible = 1, off(x - plate / 2, y - plate / 2), off(plate, plate), z, false
			for _, d in src:GetChildren() do d:Clone().Parent = f end
			scaled(f, k)
			f.Parent, faces[n] = holder, f
		end
	end
	for _, d in model:GetChildren() do
		if inFront(d) then layer(true) break end
	end
	return function(name) for n, f in faces do f.Visible = n == name end end, holder
end
local CLOSED = { happy = true, proud = true, sleepy = true }
local function alive(name, t, talk, seed) -- blinking and talking
	for _, q in talk or {} do
		if t >= q[1] and t < q[2] and floor((t - q[1]) * 9) % 2 == 0 and noise(t * 3, seed) > -0.35 then return name .. "_talk" end
	end
	local u = t + seed * 1.37
	local n = floor(u / 2.6)
	local when = 0.5 + 1.6 * (0.5 + noise(n * 1.7 + 0.3, seed))
	if not CLOSED[name] and u % 2.6 > when and u % 2.6 < when + 0.13 then return name .. "_blink" end
	return name
end

-- Where they are, drawn behind them.
local PLACES = {}
function PLACES.room(P, w, h, day) -- Nell's attic
	P.fade(w / 2, h / 2, w, h, if day then rgb(250, 226, 214) else rgb(226, 172, 156), if day then rgb(244, 206, 196) else rgb(164, 106, 128))
	local glass = P.sub(w * 0.23, h * 0.24, w / 1080)
	glass.rect(0, 0, 380, 460, rgb(252, 240, 224), 26)
	glass.fade(0, 0, 330, 410, if day then rgb(176, 200, 220) else rgb(48, 62, 112), if day then rgb(214, 228, 236) else rgb(98, 104, 158), 12)
	for i = 0, 15 do glass.line(-145 + (i * 83) % 290, -180 + (i * 131) % 330, -151 + (i * 83) % 290, -150 + (i * 131) % 330, 5, rgb(190, 214, 236)) end
	glass.rect(0, 0, 16, 410, rgb(252, 240, 224)) glass.rect(0, 0, 330, 16, rgb(252, 240, 224))
	local S = P.sub(w * 0.8, h * 0.25, w / 1080)
	S.rect(0, 0, 340, 22, rgb(150, 92, 70), 6)
	for i, c in { CORAL, SEA, rgb(250, 206, 110), rgb(156, 128, 200), rgb(120, 180, 140) } do S.rect(-150 + i * 42, -66 - (i % 3) * 8, 36, 110 + (i % 3) * 16, c, 5) end
	S.oval(118, -34, 66, 50, rgb(255, 214, 80)) S.oval(136, -66, 40, 38, rgb(255, 214, 80)) S.oval(160, -62, 20, 12, CORAL) S.oval(142, -70, 7, 7, INK)
	P.curve(-10, h * 0.045, w * 0.3, h * 0.125, w * 0.55, h * 0.05, 5, rgb(120, 80, 84)) P.curve(w * 0.55, h * 0.05, w * 0.8, h * 0.12, w + 10, h * 0.03, 5, rgb(120, 80, 84))
	for i = 0, 8 do
		local u = i / 8
		local y = h * (0.055 + 0.032 * math.abs(sin(u * 6.28)))
		P.oval(u * w, y + 12, 66, 66, rgb(255, 224, 150), 0.7) P.oval(u * w, y + 12, 28, 34, rgb(255, 240, 190))
	end
end
local function sky(P, w, h, day, horizon)
	P.fade(w / 2, h * horizon / 2, w, h * horizon, if day then rgb(92, 190, 236) else rgb(30, 36, 92), if day then rgb(214, 242, 246) else rgb(110, 98, 168))
	if day then
		puff(P.sub(w * 0.2, h * 0.16, w / 1080), { { -60, 6, 30 }, { -20, -14, 48 }, { 34, -4, 40 }, { 74, 12, 24 } }, WHITE, rgb(200, 228, 242))
	else
		local r = Random.new(7)
		for i = 1, 46 do local s = r:NextNumber(4, 11) P.oval(r:NextNumber(0, w), r:NextNumber(0, h * horizon * 0.9), s, s, rgb(255, 246, 220), r:NextNumber(0, 0.5)) end
		P.oval(w * 0.83, h * 0.13, w * 0.13, w * 0.13, rgb(255, 246, 214)) P.oval(w * 0.8, h * 0.122, w * 0.11, w * 0.11, rgb(48, 50, 112))
	end
end
local function water(P, w, h, day, horizon)
	P.fade(w / 2, h * (1 + horizon) / 2, w, h * (1 - horizon), if day then rgb(38, 150, 196) else rgb(40, 62, 124), if day then rgb(120, 214, 214) else rgb(28, 40, 88))
	for i = 0, 11 do P.rect((i * 397) % 1000 / 1000 * w, h * (horizon + 0.015 + i * 0.022), w * (0.1 + (i % 4) * 0.03), 7, if day then rgb(224, 248, 248) else rgb(150, 160, 214), 3) end
end
function PLACES.porch(P, w, h, day) -- Tavi's place
	sky(P, w, h, day, 0.45) water(P, w, h, day, 0.45)
	local wood, dark = if day then rgb(190, 132, 92) else rgb(136, 88, 88), if day then rgb(150, 98, 70) else rgb(98, 62, 76)
	P.rect(w / 2, h * 0.02, w, h * 0.05, dark)
	for _, x in { 0.05, 0.95 } do P.rect(w * x, h / 2, w * 0.07, h, wood) P.rect(w * (x + 0.022), h / 2, w * 0.02, h, dark) end
	for i = 1, 8 do P.rect(w * (0.05 + i * 0.1), h * 0.62, w * 0.02, h * 0.2, wood) end
	P.rect(w / 2, h * 0.53, w, h * 0.018, wood, 6)
	for _, q in { { 0.24, 0.11 }, { 0.7, 0.085 } } do
		P.line(w * q[1], h * 0.04, w * q[1], h * q[2], 5, dark)
		if not day then P.oval(w * q[1], h * (q[2] + 0.02), w * 0.24, w * 0.24, rgb(255, 196, 110), 0.75) end
		P.oval(w * q[1], h * (q[2] + 0.02), w * 0.1, w * 0.12, rgb(255, 214, 130)) P.rect(w * q[1], h * (q[2] - 0.012), w * 0.05, 12, dark, 4)
	end
end
function PLACES.beach(P, w, h, day)
	sky(P, w, h, day, 0.45) water(P, w, h, day, 0.45)
	P.fade(w / 2, h * 0.9, w, h * 0.24, if day then rgb(255, 232, 180) else rgb(140, 118, 146), if day then rgb(244, 206, 142) else rgb(104, 86, 124))
	P.rect(w / 2, h * 0.78, w, 12, if day then WHITE else rgb(206, 208, 240))
end
function PLACES.roof(P, w, h, day)
	sky(P, w, h, day, 0.62)
	local r = Random.new(3)
	for row = 1, 2 do for i = 0, 6 do
		local x, top = (i + (row % 2) * 0.5) * w / 6, h * (0.36 + row * 0.09 + r:NextNumber(0, 0.07))
		local c = if day then rgb(140, 152, 182) else rgb(74 - row * 14, 70 - row * 12, 122 - row * 16)
		P.rect(x, (top + h) / 2, w / 6.4, h - top, c)
		P.rect(x + 20, top - 22, w * 0.03, 50, c)
		for a = 0, 1 do for b = 0, 5 do if r:NextNumber() < 0.62 then P.rect(x + (a - 0.5) * w * 0.07, top + 50 + b * 66, w * 0.035, 34, rgb(255, 214, 130), 5) end end end
	end end
end
local HOME = { Nell = "room", Tavi = "porch" }
local function placeOf(who, place) return PLACES[place or HOME[who:match("^Nell") or "Tavi"]] end

---------------------------------------------------------------- pieces of the app
local function avatar(P, who, x, y, r, back) -- a round picture: the potato for him, her first letter for her
	local clip, A = P.group(x - r, y - r, r * 2, r * 2, true)
	if who == "Tavi" then
		A.fade(r, r, r * 2, r * 2, rgb(130, 208, 236), rgb(255, 226, 170))
		potato(A.sub(r, r * 1.14, r * 0.0078))
	else
		A.fade(r, r, r * 2, r * 2, rgb(206, 178, 240), rgb(164, 136, 214))
		A.text(who:sub(1, 1), r, r, r * 2, r * 2, r * 1.25, WHITE, TITLE)
	end
	P.ring(x, y, r * 2, r * 2, r, r * 0.45, back)
	return clip
end
local function wordmark(P, y, size)
	local w = size * 4.1
	gull(P.sub(W / 2 - w / 2 - size * 0.35, y + 2, size / 130))
	P.text("Gullmail", W / 2 + size * 0.45, y, w * 1.3, size * 1.4, size, SEA, TITLE)
end
local function header(P, who, under)
	P.rect(W / 2, 130, W, 260, WHITE)
	P.rect(W / 2, 261, W, 4, FOAM)
	P.line(74, 166, 48, 190, 12, SEA) P.line(48, 190, 74, 214, 12, SEA)
	avatar(P, who, 180, 188, 58, WHITE)
	P.text(who:upper(), 620, 166, 700, 80, 64, NAVY, TITLE, Enum.TextXAlignment.Left)
	P.oval(282, 221, 20, 20, rgb(96, 200, 140))
	P.text(under or "online", 660, 220, 700, 50, 40, SOFT, BODY, Enum.TextXAlignment.Left)
end
local KEYS = { "qwertyuiop", "asdfghjkl", "zxcvbnm" }
local function keyboard(P, y) -- returns press(letter)
	local keys = {}
	P.rect(W / 2, y + 260, W, 530, rgb(206, 226, 236))
	for r, row in KEYS do
		for i = 1, #row do
			local x = W / 2 + (i - (#row + 1) / 2) * 104
			P.rect(x, y + 6 + r * 122 - 54, 90, 104, rgb(160, 190, 206), 18)
			keys[row:sub(i, i)] = { P.rect(x, y + r * 122 - 54, 90, 104, WHITE, 18), P.text(row:sub(i, i), x, y + r * 122 - 56, 90, 104, 54, NAVY) }
		end
	end
	P.rect(W / 2, y + 440, 560, 104, rgb(160, 190, 206), 18)
	keys[" "] = { P.rect(W / 2, y + 434, 560, 104, WHITE, 18) }
	return function(letter)
		for k, f in keys do
			f[1].BackgroundColor3 = if k == letter then CORAL else WHITE
			if f[2] then f[2].TextColor3 = if k == letter then WHITE else NAVY end
		end
	end
end
local function field(P, y, hint) -- the line you write in; returns write(text, cursor)
	P.rect(W / 2, y, W, 170, WHITE)
	P.rect(W / 2 - 64, y, 850, 124, FOAM, 62)
	P.oval(W - 88, y, 124, 124, CORAL)
	P.blob({ { W - 116, y - 28 }, { W - 50, y }, { W - 116, y + 28 }, { W - 104, y } }, { top = WHITE, line = WHITE, thick = 6 })
	local clip, Q = P.group(90, y - 60, 760, 120, true)
	local label = Q.text("", 380, 60, 760, 120, 58, NAVY, BODY, Enum.TextXAlignment.Left)
	label.TextWrapped = false
	return function(text, cursor)
		local empty = text == ""
		label.Text = if empty and not cursor then hint or "Write something" else text .. (if cursor then "|" else "")
		label.TextColor3 = if empty and not cursor then SOFT else NAVY
		label.TextXAlignment = if #text > 24 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left -- a long text runs out on the left
	end
end
local function last(text) return text:sub(-1):lower() end

---------------------------------------------------------------- screens: each gets a pen on the whole screen and the options, returns step(t)
local SCREENS = {}
function SCREENS.off(P)
	P.fade(W / 2, H / 2, W, H, rgb(30, 32, 42), rgb(8, 8, 14), nil, 60)
end

function SCREENS.home(P)
	P.fade(W / 2, H / 2, W, H, rgb(255, 250, 238), rgb(206, 236, 246))
	P.oval(W / 2, 800, 760, 760, WHITE, 0.45)
	local waves = {}
	for i = 1, 3 do
		local f, Q = P.group(0, 1500 + i * 110, W, 400)
		local c = ({ rgb(150, 210, 230), rgb(100, 184, 214), SEA })[i]
		for j = -2, 8 do Q.oval(j * 190, 120, 260, 190, c) end
		Q.rect(W / 2, 260, W * 1.6, 300, c)
		waves[i] = f
	end
	local bird, B = P.group(0, 0)
	local flap = gull(B.sub(0, 0, 3.1), true)
	local letters, word = {}, "Gullmail"
	local x = W / 2 - 338
	for i = 1, #word do
		local w = Text:GetTextSize(word:sub(i, i), 100, Enum.Font.FredokaOne, V2(999, 999)).X * 1.7
		letters[i] = { P.text(word:sub(i, i), x + w / 2, 1180, w + 40, 220, 170, SEA, TITLE), x + w / 2 }
		x += w
	end
	local shift = (W / 2 + 338 - x) / 2
	local line = P.text("hello, far away", W / 2, 1330, W, 90, 62, SOFT)
	return function(t)
		local u = out(t / 0.9)
		local hop = if t > 0.9 then math.abs(sin((t - 0.9) * 9)) * math.exp(-(t - 0.9) * 5) * 46 else 0
		bird.Position = off(mix(-420, W / 2 - 20, u), 800 - sin(u * math.pi) * 330 - mix(300, 0, u) - hop + sin(t * 2.2) * 6)
		bird.Visible = t > 0.03 -- lines drawn off the glass would stay behind
		flap(if t < 0.95 then sin(t * 30 + 1) else nil, t % 2.3 > 1.7 and t % 2.3 < 1.83)
		for i, l in letters do
			local v = (t - 0.8 - i * 0.04) / 0.3
			l[1].Position = off(l[2] + shift, 1180 + (1 - pop(v)) * 90)
			l[1].TextTransparency = 1 - clamp(v * 3, 0, 1)
		end
		line.TextTransparency = 1 - smooth((t - 1.3) / 0.3)
		for i, f in waves do f.Position = off(sin(t * (0.9 + i * 0.2) + i) * 60, 1500 + i * 110 + sin(t * 1.3 + i * 2) * 10) end
	end
end

local PROFILES = {
	{ "arm", "BRAD, 26", "gym. gym. gym." }, { "car", "RICO, 29", "yes, it's mine" }, { "fish", "HANK, 34", "I caught this" }, { "fish2", "FRANK, 35", "I caught a bigger one" },
	{ "potato", "TAVI, 23", "Good listener. Mostly starch." },
}
local function profile(P, p) -- one card; returns its frame
	local f, C = P.group(0, 0, W, H)
	C.rect(W / 2, 935, 1010, 1410, rgb(196, 222, 234), 70)
	C.rect(W / 2, 925, 1000, 1400, WHITE, 66)
	local clip, Q = C.group(40, 225, 1000, 1130, true)
	PICTURES[p[1]](Q.sub(500, 565), 1000, 1130)
	C.ring(W / 2, 790, 1000, 1130, 66, 30, CREAM)
	C.rect(W / 2, 1490, 1000, 270, WHITE, 66) C.rect(W / 2, 1390, 1000, 90, WHITE)
	C.text(p[2], W / 2 + 10, 1424, 900, 110, 100, NAVY, TITLE, Enum.TextXAlignment.Left)
	C.text(p[3], W / 2 + 10, 1535, 900, 90, 62, SOFT, BODY, Enum.TextXAlignment.Left)
	return f, C
end
local function cards(P, stop)
	P.rect(W / 2, H / 2, W, H, CREAM)
	local n = clamp(math.round(stop / 0.42), stop > 0 and 1 or 0, 4)
	local frames, star = {}, nil
	for i = 5 - n, 5 do
		local f, C = profile(P, PROFILES[i])
		table.insert(frames, f)
		if i == 5 then
			local function ray(c) local r = C.oval(W / 2, 600, 1, 1, c) return r end
			star = { ray(rgb(255, 250, 220)), ray(WHITE), ray(WHITE) }
		end
	end
	P.rect(W / 2, 100, W, 220, CREAM)
	wordmark(P, 142, 84)
	local button = P.rect(W / 2, 1765, 760, 160, CORAL, 80)
	P.text("Say hello", W / 2, 1763, 760, 160, 82, WHITE, TITLE)
	return function(t)
		for i, f in frames do -- card 1 is there from the start; card i lands at stop - (last - i) * every
			local function landed(j) return if j == 1 then 1 elseif j > #frames then 0 else (function() local u = clamp((t - (stop - (#frames - j) * stop / n)) / 0.15 + 1, 0, 1) return u * u * (2 - u) end)() end
			local x = (1 - landed(i)) * (W + 60) - landed(i + 1) * (W + 60)
			f.Position, f.Visible = off(x, 0), math.abs(x) < W -- lines drawn off the glass would stay behind
		end
		local u = (t - stop - 0.35) / 0.55
		local s = if u > 0 and u < 1 then sin(u * math.pi) else 0
		local x, y = 245 + 500 * smooth(u), 560 - 40 * smooth(u)
		for i, r in star do
			r.Visible = s > 0.02
			r.Position = off(x, y)
			r.Size = if i == 1 then off(96 * s, 96 * s) elseif i == 2 then off(330 * s, 20 * s) else off(20 * s, 330 * s)
			r.BackgroundTransparency = if i == 1 then 0.4 else 0
		end
		local b = 1 + 0.03 * math.abs(sin(t * 4)) * (if t > stop + 0.5 then 1 else 0)
		button.Size = off(760 * b, 160 * b)
	end
end
function SCREENS.swipe(P, o) return cards(P, o.stop or 1.6) end
function SCREENS.potato(P) return cards(P, 0) end

-- A list of bubbles that grows upwards from the bottom. Used by chat, voice and deleting.
local function talk(P, o, list, area)
	local size, gap = o.size or 70, 26
	for i = 0, 13 do -- faint birds on the wallpaper
		local B = P.sub(110 + (i * 397) % 900, 360 + i * 108, 0.8 + (i % 3) * 0.25, (i % 5) * 8 - 16)
		B.curve(-34, 0, -16, -22, 0, 2, 6, rgb(245, 231, 209)) B.curve(0, 2, 16, -22, 34, 0, 6, rgb(245, 231, 209))
	end
	local clip, C = P.group(0, 266, W, area, true)
	local items = {}
	for i, m in list do
		local me, w, h, text = m.from == "me", 0, 0, m.text
		if m.picture then
			w, h = 620, 520
		elseif m.wave then
			w, h = 880, 300
		elseif m.dots then
			w, h = 210, 120
		else
			local b = Text:GetTextSize(text, size, Enum.Font.Nunito, V2(690, 9999))
			w, h = min(790, b.X * 1.07 + 92), b.Y + 56
		end
		local f, Q = C.group(if me then W - 40 - w else 150, 0, w, h)
		local tone = if me then SEA else WHITE
		Q.rect(w / 2, h / 2 + 7, w, h, rgb(206, 220, 224), 54)
		Q.rect(w / 2, h / 2, w, h, tone, 54)
		Q.rect(if me then w - 30 else 30, h - 30, 60, 60, tone, 14)
		local item = { f = f, x = f.Position.X.Offset, h = h + gap, at = m.at or 0, till = m.till, n = i }
		if m.picture then
			local inner, I = Q.group(16, 16, w - 32, h - 32, true)
			if PICTURES[m.picture] then PICTURES[m.picture](I.sub(w / 2 - 16, h / 2 - 16, 0.55), (w - 32) / 0.55, (h - 32) / 0.55)
			else
				placeOf(m.picture)(I, w - 32, h - 32, true)
				person(I, m.picture, w / 2 - 16, 250, 230, V2(w - 32, h - 32), { smile = true })("smile")
			end
			Q.ring(w / 2, h / 2, w - 32, h - 32, 40, 16, tone)
		elseif m.dots then
			item.dots = {}
			for j = 1, 3 do item.dots[j] = Q.oval(w / 2 + (j - 2) * 46, h / 2, 26, 26, SOFT) end
		elseif m.wave then
			item.inside = m.wave(Q, w, h)
		else
			Q.text(text, w / 2, h / 2 - 2, w - 70, h, size, if me then WHITE else NAVY, BODY, Enum.TextXAlignment.Left)
		end
		local after = i + 1
		while list[after] and list[after].dots do after += 1 end
		if not me and (m.dots or not list[after] or list[after].from ~= m.from) then avatar(pen(f, 0, 0, 1), o.with or "Tavi", -72, h - 46, 46, CREAM) end
		items[i] = item
	end
	table.sort(items, function(a, b) return if a.at == b.at then a.n < b.n else a.at < b.at end)
	return function(t)
		local total = 34
		for _, m in items do
			m.e = out((t - m.at) / 0.22)
			if m.till then m.e = min(m.e, 1 - smooth((t - m.till + 0.01) / 0.14)) end
			total += m.h * m.e
		end
		local y = 34 + min(0, area - total)
		for _, m in items do
			m.f.Visible = m.e > 0 and y + m.h > 0 -- lines drawn off the glass would stay behind
			m.f.Position = off(m.x, y + (1 - m.e) * 60)
			y += m.h * m.e
			if m.dots then for j, d in m.dots do d.Position = off(105 + (j - 2) * 46, 60 - max(0, sin(t * 7 - j * 0.9)) * 18) end end
			if m.inside then m.inside(t) end
		end
	end
end

function SCREENS.chat(P, o)
	P.rect(W / 2, H / 2, W, H, CREAM)
	local list, typed = {}, {}
	for i, m in o.messages or {} do
		table.insert(list, m)
		if m.typed then table.insert(typed, m) end
	end
	for _, m in o.typing or {} do table.insert(list, { from = m.from, at = m.at, till = m.till, dots = true }) end
	local board = #typed > 0 or o.keyboard
	local low = if board then H - 520 else H - 30
	local move = talk(P, o, list, low - 170 - 266)
	header(P, o.with or "Tavi")
	local write = field(P, low - 85)
	local press = if board then keyboard(P, low) else nil
	return function(t)
		move(t)
		local text, now = "", false
		for _, m in typed do
			if t < m.at and t >= m.at - m.typed then
				local n = clamp(floor((t - m.at + m.typed) / (m.typed * 0.86) * #m.text), 0, #m.text)
				text, now = m.text:sub(1, n), true
			end
		end
		write(text, now and t % 0.8 < 0.5)
		if press then press(if now and floor(t * 20) % 2 == 0 then last(text) else nil) end
	end
end

function SCREENS.deleting(P, o)
	P.rect(W / 2, H / 2, W, H, CREAM)
	local texts = o.texts or { "They said no.", "I don't know what to do", "Maybe we should", "I'm sorry" }
	o.with = o.with or "Nell"
	local move = talk(P, o, o.messages or { { from = "them", text = "How did it go?" }, { from = "them", text = "Tavi?" } }, H - 520 - 170 - 266)
	header(P, o.with)
	local write, press = field(P, H - 520 - 85), keyboard(P, H - 520)
	local slots, round = {}, 0
	for i, s in texts do
		local a, b = #s / 14, #s / 32
		slots[i] = { s, round, a, b }
		round += a + 0.6 + b + 0.35
	end
	return function(t)
		move(t)
		local u, text, key = max(0, t) % round, "", nil
		for _, q in slots do
			local v = u - q[2]
			if v >= 0 and v < q[3] + 0.6 + q[4] + 0.35 then
				local n = if v < q[3] then v / q[3] elseif v < q[3] + 0.6 then 1 else 1 - (v - q[3] - 0.6) / q[4]
				text = q[1]:sub(1, clamp(math.ceil(n * #q[1]), 0, #q[1]))
				if v < q[3] and floor(v * 28) % 2 == 0 then key = last(text) end
			end
		end
		write(text, t % 0.8 < 0.5)
		press(key)
	end
end

function SCREENS.voice(P, o)
	P.rect(W / 2, H / 2, W, H, CREAM)
	local play, length = o.play or 0.6, o.length or 2.4
	local N = 26
	local function wave(Q, w, h)
		Q.oval(122, h / 2, 176, 176, CORAL)
		local a, A = Q.group(0, 0, w, h) A.blob({ { 100, h / 2 - 42 }, { 166, h / 2 }, { 100, h / 2 + 42 }, { 98, h / 2 } }, { top = WHITE, line = WHITE, thick = 8 })
		local b, B = Q.group(0, 0, w, h) B.rect(101, h / 2, 23, 76, WHITE, 8) B.rect(143, h / 2, 23, 76, WHITE, 8)
		local bars = {}
		for i = 1, N do bars[i] = Q.rect(0, 0, 13, 20, SEA, 7) end
		local time = Q.text("0:03", w - 92, h - 34, 130, 50, 38, SOFT)
		return function(t)
			local u = (t - play) / length
			a.Visible, b.Visible = u < 0 or u >= 1, u >= 0 and u < 1
			for i, f in bars do
				local s = (i - 0.5) / N
				-- three short bursts of speech: "Um." "Hi." "It's me."
				local speech = max(0.1, math.exp(-((s - 0.13) / 0.07) ^ 2) * 0.7, math.exp(-((s - 0.42) / 0.07) ^ 2) * 0.8, math.exp(-((s - 0.78) / 0.14) ^ 2))
				local tall = 196 * speech * (0.62 + 0.38 * sin(i * 2.4)) + 16
				if u >= 0 and u < 1 then tall *= 1 + 0.55 * math.exp(-((s - u) / 0.07) ^ 2) * (0.6 + 0.4 * sin(t * 26 + i)) end
				f.Position, f.Size = off(236 + i * 22.5, h / 2 - 14), off(14, clamp(tall, 14, 236))
				f.BackgroundColor3 = if u > s then SEA else rgb(184, 208, 220)
			end
			time.Text = `0:0{clamp(math.ceil(length * (1 - clamp(u, 0, 1))), 0, 9)}`
		end
	end
	local move = talk(P, o, { { from = "me", text = "See you tomorrow.", at = -1 }, { from = "them", text = "I made you something", at = -1 }, { from = "them", wave = wave, at = o.at or 0.2 } }, H - 30 - 170 - 266)
	header(P, o.with or "Tavi")
	field(P, H - 115)("", false)
	return move
end

function SCREENS.clouds(P, o)
	local every = o.every or 0.45
	P.rect(W / 2, H / 2, W, H, CREAM)
	local frames = {}
	for i, q in { { "cloud1", "a cloud." }, { "cloud2", "another cloud." }, { "cloud3", "big cloud." }, { "cloudpotato", "me." } } do
		local f, C = P.group(0, 0, W, H)
		local clip, Q = C.group(40, 300, 1000, 1250, true)
		PICTURES[q[1]](Q.sub(500, 625), 1000, 1250)
		C.ring(W / 2, 925, 1000, 1250, 66, 30, CREAM)
		C.rect(W / 2, 1720, if i == 4 then 380 else 760, 200, WHITE, 80)
		C.text(q[2], W / 2, 1716, 900, 180, 104, NAVY, TITLE)
		frames[i] = f
	end
	header(P, o.with or "Tavi", "sends a photo")
	return function(t)
		for i, f in frames do
			local function landed(j) return if j == 1 then 1 elseif j > #frames then 0 else out((t - (j - 1) * every) / 0.16 + 1) end
			local x = (1 - landed(i)) * (W + 60) - landed(i + 1) * (W + 60)
			f.Position, f.Visible = off(x, 0), math.abs(x) < W
		end
	end
end

function SCREENS.photo(P, o)
	local who, face = o.who or "Tavi", o.face or "shy"
	local at, load = o.at or 0.3, o.load or 1.4
	P.rect(W / 2, H / 2, W, H, CREAM)
	P.fade(W / 2, 950, 1000, 1290, FOAM, rgb(236, 226, 224))
	gull(P.sub(W / 2 - 20, 950, 1.6))
	local clip, Q = P.group(40, 305, 1000, 10, true)
	placeOf(who, o.place)(Q, 1000, 1290, not o.night)
	person(Q, who, 500, 640, 470, V2(1000, 1290), { [face] = true }, o.night)(face)
	local edge = P.rect(W / 2, 305, 1000, 10, WHITE)
	P.ring(W / 2, 950, 1000, 1290, 66, 30, CREAM)
	local bar = P.rect(W / 2, 1640, 700, 22, FOAM, 11)
	local done = P.rect(W / 2, 1640, 10, 22, CORAL, 11)
	local text = o.caption or (if who == "Tavi" then "hi. not a potato." else "hi. this is me.")
	local box = P.rect(W / 2, 1740, 60 + #text * 44, 170, WHITE, 80)
	local say = P.text(text, W / 2, 1737, 1000, 160, 80, NAVY, TITLE)
	header(P, if who:match("^Nell") then "Nell" else "Tavi", "sends a photo")
	return function(t)
		local u = clamp((t - at) / load, 0, 1)
		local part = clamp(u + 0.035 * sin(u * 6 * math.pi), 0, 1) -- a slow line: it hurries and waits
		clip.Size = off(1000, 1290 * part)
		edge.Position, edge.Visible = off(W / 2, 305 + 1290 * part), part > 0 and part < 1
		bar.Visible, done.Visible = u < 1, u > 0 and u < 1
		done.Position, done.Size = off(W / 2 - 350 + 350 * part, 1640), off(700 * part, 22)
		local v = clamp((t - at - load - 0.15) / 0.2, 0, 1)
		box.BackgroundTransparency, say.TextTransparency = 1 - v, 1 - v
	end
end

local function handset(P, x, y, turn, color)
	local Q = P.sub(x, y, 1, turn)
	Q.curve(-40, 8, 0, -34, 40, 8, 20, color)
	Q.rect(-41, 14, 34, 30, color, 9) Q.rect(41, 14, 34, 30, color, 9)
end
function SCREENS.call(P, o)
	local who = o.who or "Tavi"
	local small = if o.self == nil then (if who:match("^Nell") then "Tavi" else "Nell") else o.self
	local faces = o.faces or { { 0, o.face or "smile" } }
	local names = {}
	for _, q in faces do names[q[2]] = true end
	placeOf(who, o.place)(P, W, H, o.day)
	local show, holder = person(P, who, W / 2, 910, 480, V2(W, H), names, not o.day)
	P.fade(W / 2, 110, W, 220, rgb(20, 20, 50), rgb(20, 20, 50)).UIGradient.Transparency = NumberSequence.new(0.45, 1)
	P.fade(W / 2, H - 190, W, 380, rgb(20, 20, 50), rgb(20, 20, 50)).UIGradient.Transparency = NumberSequence.new(1, 0.35)
	P.text(who:match("^Nell") and "Nell" or who:match("^Tavi") and "Tavi" or who, W / 2, 150, 700, 100, 84, WHITE, TITLE)
	local timer = P.text("", W / 2, 232, 400, 60, 50, WHITE)
	P.oval(W / 2, 1750, 190, 190, CORAL)
	handset(P, W / 2, 1754, 0, WHITE)
	for s, icon in { [-1] = "mic", [1] = "cam" } do
		local x = W / 2 + s * 250
		P.oval(x, 1750, 140, 140, WHITE, 0.72)
		if icon == "mic" then P.rect(x, 1736, 34, 62, WHITE, 17) P.curve(x - 32, 1744, x, 1796, x + 32, 1744, 8, WHITE) P.line(x, 1772, x, 1790, 8, WHITE)
		else P.rect(x - 10, 1750, 62, 50, WHITE, 12) P.blob({ { x + 28, 1750 }, { x + 48, 1732 }, { x + 48, 1768 } }, { top = WHITE, line = WHITE, thick = 6 }) end
	end
	local mini, inner
	if small then
		local clip, Q = P.group(W - 320, 330, 270, 380, true)
		placeOf(small, o.selfPlace)(Q, 270, 380, o.day)
		mini, inner = person(Q, small, 135, 190, 126, V2(270, 380), { [o.selfFace or "smile"] = true }, not o.day)
		P.ring(W - 185, 520, 270, 380, 44, 14, WHITE)
	end
	return function(t)
		local face = faces[1][2]
		for _, q in faces do if t >= q[1] then face = q[2] end end
		show(alive(face, t, o.talk, 1))
		holder.Position = off(noise(t * 0.5, 3) * 34, sin(t * 1.9) * 7 + noise(t * 0.6, 8) * 24)
		if mini then
			mini(alive(o.selfFace or "smile", t, nil, 2))
			inner.Position = off(noise(t * 0.5, 13) * 10, sin(t * 1.7 + 1) * 2)
		end
		local s = floor(max(0, t) + (o.start or 0))
		timer.Text = if s >= 3600 then string.format("%d:%02d:%02d", s // 3600, s // 60 % 60, s % 60) else string.format("%d:%02d", s // 60, s % 60)
	end
end

function SCREENS.ringing(P, o)
	P.fade(W / 2, H / 2, W, H, rgb(92, 178, 212), rgb(40, 96, 156))
	local rings = {}
	for i = 1, 3 do rings[i] = { P.ring(W / 2, 720, 10, 10, 2000, 10, WHITE) } end
	local all, Q = P.group(0, 0, W, H)
	Q.oval(W / 2, 720, 440, 440, CREAM)
	local B = Q.sub(W / 2, 720, 1.5) -- a very serious calculator
	B.rect(0, 4, 176, 226, rgb(36, 64, 104), 22) B.rect(0, -2, 176, 222, rgb(70, 104, 156), 22)
	B.rect(0, -74, 142, 46, rgb(206, 236, 214), 8)
	B.text("2+2=?", 0, -75, 138, 46, 38, NAVY, TITLE)
	for i, s in { "+", "-", "x", "=" } do
		local x, y = if i % 2 == 1 then -37 else 37, if i < 3 then 0 else 64
		B.rect(x, y, 62, 54, if s == "=" then CORAL else CREAM, 12)
		B.text(s, x, y - 2, 62, 54, 46, if s == "=" then WHITE else NAVY, TITLE)
	end
	local label = o.label or "MATH HOMEWORK"
	Q.text(label, W / 2, 1180, 1040, 330, if #label > 10 and not label:find(" ") then 120 else 158, WHITE, TITLE)
	Q.text("is calling", W / 2, 1390, 900, 90, 70, FOAM)
	local yes = {}
	for s, c in { [-1] = CORAL, [1] = rgb(86, 200, 140) } do
		local f, R = P.group(W / 2 + s * 250, 1660)
		R.oval(0, 0, 210, 210, c)
		handset(R, 0, 4, if s == 1 then -135 else 0, WHITE)
		yes[s] = f
	end
	return function(t)
		for i, r in rings do
			local u = (max(0, t) * 0.8 + i / 3) % 1
			r[1].Size, r[2] = off(440 + 560 * u, 440 + 560 * u), r[2]
			r[2].Transparency = 0.25 + 0.75 * u
		end
		local shake = if t % 1.1 < 0.6 then 1 else 0
		all.Position = off(sin(t * 70) * 11 * shake, cos(t * 57) * 5 * shake)
		yes[1].Position = off(W / 2 + 250, 1660 - math.abs(sin(t * 5)) * 26 * shake)
	end
end

---------------------------------------------------------------- putting a screen on a part
local NAME = "Screen101Gui"
local function home() return if Run:IsRunning() then game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") else game:GetService("StarterGui") end
local function draw(part, name, o)
	local make = assert(SCREENS[name], "Screen101: no screen called " .. tostring(name))
	o = o or {}
	local people = name == "call" or name == "photo"
	for _, m in o.messages or {} do if m.picture and not PICTURES[m.picture] then people = true end end
	for _, g in home():GetChildren() do -- what an earlier still left behind; while filming, other shots keep theirs
		if g.Name == NAME and (g.Adornee == nil or g.Adornee == part or not Run:IsRunning() and not g.Adornee:IsDescendantOf(workspace)) then g:Destroy() end
	end
	if part:FindFirstChild(NAME) then part[NAME]:Destroy() end
	z = 0
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.ZIndexBehavior = NAME, Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.FixedSize, V2(W, H), 0, Enum.ZIndexBehavior.Sibling
	g.ClipsDescendants = true
	g.Brightness = 1.35 * 2 ^ (-0.79 * game:GetService("Lighting").ExposureCompensation) * (o.bright or 1) -- the same white by day and by night
	if people then
		g.Archivable, g.ResetOnSpawn, g.Adornee, g.Parent = false, false, part, home()
		part.Destroying:Connect(function() g:Destroy() end)
	else
		g.Parent = part
	end
	local P = pen(g, 0, 0, 1)
	local move = make(P, o)
	local cover
	if name ~= "off" then
		local tone = if name == "call" or name == "ringing" then WHITE else NAVY
		P.text(o.clock or "21:41", 130, 50, 200, 50, 42, tone, TITLE)
		P.ring(W - 104, 50, 64, 28, 9, 5, tone) P.rect(W - 112, 50, 40, 20, tone, 5) P.rect(W - 62, 50, 7, 14, tone, 3)
		if o.wake then cover = P.rect(W / 2, H / 2, W, H, rgb(10, 10, 16)) end
	end
	P.ring(W / 2, H / 2, W - 4, H - 4, 84, 80, rgb(16, 15, 22)) -- the rounded corners of the glass
	if not move then return nil end
	return function(t)
		move(t)
		if cover then cover.BackgroundTransparency = smooth((t - o.wake) / 0.14) end
	end
end
return setmetatable({ potato = function(gui, x, y, half) z = 50 potato(pen(gui, x, y, half / 100)) end, names = SCREENS }, { __call = function(_, ...) return draw(...) end })
]==]
module.Parent = RS

---------------------------------------------------------------- the phones themselves
local rgb, V3, CF, ang, rad = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles, math.rad
local LILAC, CORAL, GLASS = rgb(190, 164, 236), rgb(255, 122, 100), rgb(16, 15, 22)
local function part(parent, name, size, cf, color, cylinder)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, color, Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, false, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if cylinder then p.Shape = Enum.PartType.Cylinder end
	p.Parent = parent
	return p
end
local function slab(parent, name, w, h, d, r, cf, color) -- a box with four round corners
	part(parent, name, V3(w - 2 * r, h, d), cf, color)
	for _, x in { -1, 1 } do
		part(parent, name, V3(r, h - 2 * r, d), cf * CF(x * (w - r) / 2, 0, 0), color)
		for _, y in { -1, 1 } do part(parent, name, V3(d, r * 2, r * 2), cf * CF(x * (w / 2 - r), y * (h / 2 - r), 0) * ang(0, rad(90), 0), color, true) end
	end
end
-- u = studs for one hundredth of the phone's height; the screen looks towards +Z of cf
local function phone(model, cf, u, color)
	local case = Instance.new("Model")
	case.Name, case.Parent = "Case", model
	slab(case, "Case", 54.5 * u, 100 * u, 6 * u, 6.5 * u, cf * CF(0, 0, -1.2 * u), color)
	slab(model, "Glass", 51 * u, 96.5 * u, 2.4 * u, 5 * u, cf * CF(0, 0, 1.4 * u), GLASS)
	part(case, "Case", V3(1.4, 12, 2.4) * u, cf * CF(27.6 * u, 18 * u, -1.2 * u), color)
	slab(model, "Camera", 15 * u, 24 * u, 1.2 * u, 5 * u, cf * CF(14 * u, 32 * u, -4.5 * u), rgb(250, 244, 240))
	for _, y in { 38, 26 } do part(model, "Lens", V3(1 * u, 8 * u, 8 * u), cf * CF(14 * u, y * u, -5.1 * u) * ang(0, rad(90), 0), GLASS, true) end
	return part(model, "Screen", V3(49.2 * u, 87.4 * u, 0.3 * u), cf * CF(0, 0, 2.7 * u), GLASS)
end

local props = SS:FindFirstChild("Props") or Instance.new("Folder")
props.Name, props.Parent = "Props", SS
for name, color in { PhoneN101 = LILAC, PhoneT101 = CORAL } do
	while props:FindFirstChild(name) do props[name]:Destroy() end
	local m = Instance.new("Model")
	m.Name = name
	local grip = part(m, "Grip", V3(0.2, 0.2, 0.2), CF(), rgb(255, 255, 255))
	grip.Transparency, m.PrimaryPart = 1, grip
	-- upright when the forearm points forward: its top towards the grip's -Z, its screen towards the grip's +Y; its foot in the hand
	phone(m, CF(0, 0.02, -0.9) * ang(rad(-90), 0, 0), 0.011, color)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.Massless = false, true
			if p ~= grip then
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.C0, w.Parent = grip, p, p.CFrame, p
			end
		end
	end
	m.Parent = props
end

local sets = SS:FindFirstChild("Sets") or Instance.new("Folder")
sets.Name, sets.Parent = "Sets", SS
while sets:FindFirstChild("101_Phone") do sets["101_Phone"]:Destroy() end
local giant = Instance.new("Model")
giant.Name = "101_Phone"
local screen = phone(giant, CF(2650, 9, -0.5), 0.183, LILAC)
screen.Size, screen.CFrame = V3(9, 16, 0.06), CF(2650, 9, 0)
part(giant, "Backdrop", V3(120, 120, 1), CF(2650, 9, -14), rgb(246, 224, 214))
giant.Parent = sets

---------------------------------------------------------------- check: every screen, several times in mixed order, always the same picture for the same t
local CHECK = {
	off = {}, home = {}, swipe = { stop = 1.6 }, potato = {}, clouds = {}, voice = {}, ringing = {}, deleting = {},
	chat = { messages = { { from = "me", text = "Hello. Why are you a potato?", at = 1.2, typed = 1 }, { from = "them", text = "It's my best angle.", at = 3 }, { from = "them", picture = "cloud1", at = 4 } }, typing = { { from = "them", at = 2, till = 2.9 } } },
	photo = { who = "Nell", face = "smile" }, call = { who = "Tavi", faces = { { 0, "shy" }, { 2, "happy" } }, talk = { { 0.5, 1.5 } } },
}
local function picture(g)
	local all = {}
	for _, d in g:GetDescendants() do
		if d:IsA("GuiObject") then
			table.insert(all, tostring(d.Position) .. tostring(d.Size) .. tostring(d.Visible) .. tostring(d.BackgroundColor3) .. string.format("%.3f", d.BackgroundTransparency) .. (if d:IsA("TextLabel") then d.Text .. string.format("%.3f", d.TextTransparency) else ""))
		end
	end
	return table.concat(all, ";"), #all
end
local fresh, report = module:Clone(), {}
fresh.Parent = RS
local stand = giant:Clone()
stand.Name, stand.Parent = "Screen101Check", workspace
local ok, err = pcall(function()
	local draw = require(fresh)
	for name, options in CHECK do
		local step = draw(stand.Screen, name, options)
		local g = stand.Screen:FindFirstChild("Screen101Gui") or game:GetService("StarterGui"):FindFirstChild("Screen101Gui")
		local _, size = picture(g)
		table.insert(report, `{name} {size}`)
		if step then
			local seen = {}
			for _, t in { 0, 0.3, 1, 1.7, 2.6, 5 } do step(t) seen[t] = picture(g) end
			for _, t in { 2.6, 0, 1.7, 5, 0.3, 1 } do step(t) assert(picture(g) == seen[t], `{name} depends on what was shown before, t = {t}`) end
		end
		g:Destroy()
		task.wait()
	end
end)
stand:Destroy()
fresh:Destroy()
for _, g in game:GetService("StarterGui"):GetChildren() do if g.Name == "Screen101Gui" then g:Destroy() end end
assert(ok, err)
return "phones ok; pieces on each screen: " .. table.concat(report, ", ")
