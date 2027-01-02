-- test scene, replaced later
local V = Vector3.new
local scene = {}
local function box(folder, size, pos, color) local p = Instance.new("Part") p.Anchored, p.Size, p.Position, p.Color, p.Parent = true, size, pos, color, folder return p end
local function ground(f) box(f, V(60, 1, 40), V(2000, -0.5, 0), Color3.fromRGB(150, 138, 160)) box(f, V(60, 40, 1), V(2000, 20, -8), Color3.fromRGB(150, 170, 200)) end
scene[1] = { look = "cosy", len = 3.1, cam = { { 0, V(1999, 5, 6), V(2000, 4.3, 0), 45 } }, actors = {
	{ who = "Nell", at = { 2000, 0, 0, 30 }, pose = "phone", face = "smile", hold = { R = "PhoneN101" }, keys = { { 1.2, pose = "show", face = "happy" } } } },
	fx = function(f, m, api) ground(f) local g = api.fx("glow", { at = function() return api.held(1, "R").Screen.Position end, power = 0.35 }) local s = api.screen(api.held(1, "R").Screen, "call", { who = "Tavi", faces = { { 0, "shy" }, { 1.4, "happy" } } }) return function(t) s(t) g(t) end end }
scene[2] = { look = "cosy", len = 2.8, sets = { "101_Phone" }, cam = { { 0, V(2650, 9, 25), V(2650, 9, 0), 40 }, { 2.8, V(2650, 9, 22), V(2650, 9, 0), 40 } },
	fx = function(f, m, api) return api.screen(api.set("101_Phone").Screen, "call", { who = "Tavi", faces = { { 0, "shy" }, { 1.4, "happy" } }, talk = { { 0.5, 1.2 } } }) end }
scene[3] = { look = "cosy", len = 2.2, sets = { "101_Phone" }, cam = { { 0, V(2650, 9, 22), V(2650, 9, 0), 40 } },
	fx = function(f, m, api) return api.screen(api.set("101_Phone").Screen, "swipe", { stop = 1 }) end }
scene[4] = { look = "cosy", len = 1.4, cam = { { 0, V(1998.2, 6.4, -2.6), V(1999.3, 4.9, 1.5), 40 } }, actors = {
	{ who = "Nell", at = { 2000, 0, 0 }, pose = "phone", hold = { R = "PhoneN101", L = "Potato101" } } },
	fx = function(f, m, api) ground(f) return api.screen(api.held(1, "R").Screen, "call", { who = "Tavi", face = "happy" }) end }
return scene
