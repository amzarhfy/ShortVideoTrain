-- test scene, replaced later
local V = Vector3.new
local scene = {}
local function wide(x, z, d, y) return { { 0, V(x, (y or 3) + 0.6, z + d), V(x, y or 3, z), 45 } } end
local function box(folder, size, pos, color) local p = Instance.new("Part") p.Anchored, p.Size, p.Position, p.Color, p.Parent = true, size, pos, color, folder return p end
local function ground(f) box(f, V(60, 1, 40), V(2000, -0.5, 0), Color3.fromRGB(150, 138, 160)) box(f, V(60, 40, 1), V(2000, 20, -8), Color3.fromRGB(150, 170, 200)) end
scene[1] = { look = "day", len = 2, cam = wide(2000, 0, 15), actors = {
	{ who = "Nell", at = { 1994, 0, 0 }, moves = { { 0, 1.2, { 1999, 0, 0 }, gait = "walk" }, { 1.25, 1.7, { 1999, 0, 0, 0 } } }, face = "smile", keys = { { 1.3, pose = "wave", face = "happy", look = "cam" } } },
	{ who = "Tavi", at = { 2006, 0, -2 }, moves = { { 0, 0.9, { 2001, 0, -2 }, gait = "run" } , { 0.95, 1.3, { 2001, 0, -2, 0 } } }, face = "shocked", keys = { { 1.1, pose = "glasses" } } } }, fx = function(f) ground(f) end }
scene[2] = { look = "day", len = 2, cam = wide(2000, 0, 12), actors = {
	{ who = "Nell", at = { 1998.2, 0, 0, 20 }, pose = "sit_phone", face = "shy", keys = { { 1, pose = "sit_knees", face = "happy" } } },
	{ who = "Tavi", at = { 2001.8, 0, 0, -20 }, pose = "crouch", face = "smile", reach = { { "R", 0.5, 9, V(2000.2, 2.2, 1.4) } }, keys = { { 1.1, pose = "scream", face = "shocked" } } } },
	fx = function(f) ground(f) box(f, V(1.8, 1.5, 1.8), V(1998.2, 0.75, 0), Color3.fromRGB(200, 120, 80)) box(f, V(0.2, 0.2, 0.2), V(2000.2, 2.2, 1.4), Color3.new(1, 0, 0)) end }
scene[3] = { look = "day", len = 2, tone = function(t) return { sat = -1 + t / 2 } end, cam = { { 0, V(2000, 5, 12), V(2000, 2, 0), 45 }, { 1, V(2000, 5, 12), V(2000, 2, 0), 45, cut = true } }, actors = {
	{ who = "Nell", at = { 1998, 0, 2, 180 }, pose = "dive", moves = { { 0, 1, { 1998, 1.5, -3, 180 }, hop = 2 } }, face = "shocked" },
	{ who = "Tavi", at = { 2002, 0, 0, 90 }, seat = 0, pose = "sit_floor", face = "smile", keys = { { 1, pose = "lie_phone" } } } }, fx = function(f) ground(f) end }
return scene
