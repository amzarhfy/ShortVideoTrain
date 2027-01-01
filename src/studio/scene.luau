-- What happens in each shot of script 004. Actor at/to = {x, z, yaw}; yaw 0 faces +Z (the camera side), positive turns to their own left.
-- cam: from/to = eye, look/lookTo = target, fov (vertical). Other actor fields are read in stage.luau.
local V = Vector3.new
local scene = {}

scene[1] = { look = "day", cam = { from = V(3, 30, 30), to = V(1, 9, 20), look = V(-2, 17, -40), lookTo = V(-1, 6, -14), fov = 48 }, actors = {
	{ who = "TownA", at = { -4, -12, 20 }, to = { -2, -2 }, walk = 4, balloons = 3, face = "happy" },
	{ who = "TownB", at = { 4.5, -2, 160 }, to = { 5, -14 }, walk = 4, balloons = 5, face = "neutral" },
	{ who = "TownC", at = { 0.5, -22, 0 }, to = { 1.5, -12 }, walk = 4, balloons = 2, face = "neutral" },
	{ who = "TownD", at = { -6, -24, 60 }, balloons = 7, pose = "hips", face = "happy" },
	{ who = "Fishmonger", at = { 9, -21, -60 }, balloons = 14, pose = "present", face = "happy" },
	{ who = "Barber", at = { -9, -11, 60 }, balloons = 9, pose = "proud", face = "happy" },
} }
scene[2] = { look = "day", cam = { from = V(-3, 4.2, 12), to = V(-1.5, 4.2, 11), look = V(0.5, 4.6, -4), lookTo = V(0.8, 4.8, -4), fov = 40 }, actors = {
	{ who = "TownB", at = { 3.5, -8, 30 }, to = { 0.8, 0 }, walk = 3, balloons = 4, face = "happy" },
	{ who = "TownA", at = { -1.4, -3, -20 }, to = { -0.5, -9 }, turn = 170, turnAt = -1, walk = 3, balloons = 3, face = "neutral" },
	{ who = "TownC", at = { 5.5, -18, 0 }, to = { 4, -10 }, walk = 3, balloons = 2, face = "neutral" },
} }
scene[3] = { look = "day", cam = { from = V(0.6, 4.6, 11.5), to = V(0.4, 4.8, 9), look = V(0.2, 5.1, 0), fov = 48 }, actors = {
	{ who = "TownD", at = { 0, 0, 8 }, pose = "shrug", pose2 = "gasp", when = 0.75, face = "happy", face2 = "shocked", faceAt = 0.6, balloons = 1, balloonAt = 0.45, height = 2.3, look = 0 },
	{ who = "TownA", at = { -4.5, -12, -30 }, balloons = 3, face = "neutral" },
	{ who = "TownC", at = { 4.8, -14, 40 }, balloons = 2, face = "neutral" },
} }
scene[4] = { look = "day", cam = { from = V(1.5, 4.6, 3), to = V(0.4, 4.8, 1.4), look = V(-6.2, 4.4, -11), fov = 46 }, actors = {
	{ who = "Barber", at = { -6.6, -11.5, 28 }, pose = "proud", pose2 = "snip", when = 0.2, act = "snip", prop = "Scissors", face = "happy", balloons = 9, height = 2.8 },
	{ who = "TownA", at = { -4.4, -10.6, 30 }, y = -0.9, pose = "sulk", face = "neutral" },
} }
scene[5] = { look = "day", cam = { from = V(-0.4, 4.8, -1.6), to = V(-0.8, 4.8, -2.4), look = V(-5.4, 3.7, -11), fov = 44 }, actors = {
	{ who = "TownB", at = { -4.5, -10.2, 25 }, y = -0.9, pose = "sulk", pose2 = "lookup", when = 0.9, face = "neutral", face2 = "shocked" },
	{ who = "Barber", at = { -6.6, -11.8, 28 }, pose = "snip", act = "snip", prop = "Scissors", face = "happy", balloons = 10, balloonAt = 0.8, height = 2.4 },
} }
scene[6] = { look = "day", cam = { from = V(-3, 5, -6), to = V(-2, 5.4, -7.5), look = V(7.6, 5.7, -21), fov = 48 }, actors = {
	{ who = "Fishmonger", at = { 7.6, -20.5, -32 }, pose = "open", face = "happy", balloons = 40, height = 2.6, spread = 0.85 },
} }
scene[7] = { look = "day", cam = { from = V(2.4, 5.2, -10.8), to = V(2.8, 5.3, -11.8), look = V(6.5, 4.9, -20.8), fov = 44 }, actors = {
	{ who = "Fishmonger", at = { 7.6, -20.5, -30 }, pose = "present", pose2 = "holdup", when = 0.9, prop = "Fish", grip = CFrame.Angles(math.rad(-90), 0, math.rad(90)), face = "happy", balloons = 12, height = 2.8 },
} }
scene[8] = { look = "day", cam = { from = V(-2.2, 4.2, 9.5), to = V(-2.2, 4.2, 14.5), look = V(0.9, 4.1, -1), lookTo = V(0.9, 4.1, 4), fov = 40 }, actors = {
	{ who = "Juno", at = { 1.4, -2, 8 }, to = { 1.4, 3 }, walk = 2.6, pace = 8, face = "flat" },
	{ who = "TownD", at = { 0.9, -14, 10 }, balloons = 6, pose = "hips", face = "neutral" }, -- off to the side: no balloons over Juno
} }
scene[9] = { look = "day", cam = { from = V(6, 7, -23), to = V(5, 7.4, -23.6), look = V(-9, 14, -26.3), fov = 30 }, actors = {
	{ who = "Mayor", at = { -9, -26.8, 82 }, y = 10, pose = "wave", act = "wave", face = "sly" },
} }

-- The mayor's office, centred on x = 900. Mayor stands behind the desk, Juno in front of it.
local function office(cam, actors, dressing)
	return { look = "office", cam = cam, actors = actors, dressing = dressing }
end
local glassNear, glassFar = CFrame.new(898.6, 3.58, -2.2), CFrame.new(899.6, 3.58, -3.8)
scene[10] = office({ from = V(899, 5.4, 9), to = V(899.4, 5.2, 6.5), look = V(900, 5.2, -5), fov = 42 }, {
	{ who = "Mayor", at = { 900, -6.2 }, pose = "proud", pose2 = "open", when = 0.3, face = "grin", talk = true },
	{ who = "Juno", at = { 897, 2, 165 }, face = "flat" } }, { { "Glass", glassFar } })
scene[11] = office({ from = V(898, 5.4, 2.4), to = V(898.1, 5.1, 1.6), look = V(899.4, 4.5, -4), fov = 40 }, {
	{ who = "Mayor", at = { 900, -5.6, -8 }, pose = "lean", pose2 = "present", when = 1.6, face = "grin", talk = true } }, { { "Glass", glassFar * CFrame.new(-1.25, 0, 0), glassNear, 1.8 } })
scene[12] = office({ from = V(902.4, 4.7, -0.3), to = V(901.9, 4.7, -0.1), look = V(897, 4.4, 2), fov = 42 }, {
	{ who = "Juno", at = { 897, 2, 128 }, pose = "sulk", pose2 = "idle", when = 0.25, face = "flat", talk = true } })
scene[13] = office({ from = V(898.6, 4.8, 1.6), to = V(898.8, 4.9, 0.8), look = V(900.2, 4.9, -6), fov = 48 }, {
	{ who = "Mayor", at = { 900, -6, -8 }, pose = "proud", face = "grin", talk = true, balloons = 1, balloonAt = 0.35, height = 1.3, offset = 1.4 } })
scene[14] = office({ from = V(899, 5.2, 2), to = V(899.3, 6, 3), look = V(899.2, 5.3, -6), lookTo = V(899.8, 6.4, -8), fov = 52 }, {
	{ who = "Mayor", at = { 900, -6, -8 }, pose = "proud", pose2 = "holdup", when = 0.25, prop = "Scissors", face = "cold", balloons = 1, height = 1.3, offset = 1.4, leave = 0.5 } })
scene[15] = office({ from = V(903, 4.7, -0.5), to = V(901.1, 4.8, 0.3), look = V(897, 4.5, 2), fov = 44 }, {
	{ who = "Juno", at = { 897, 2, 120 }, pose = "step_back", face = "shocked" } })
scene[16] = office({ from = V(898.6, 4, 1.4), to = V(898.8, 4.1, 0.4), look = V(899.2, 5, -6), fov = 54 }, {
	{ who = "Mayor", at = { 900, -5.6, -8 }, pose = "holdup", prop = "Scissors", act = "snip", face = "cold", talk = true } })

-- The bakery, centred on x = 700. Mom is behind the table, Juno to the side.
local function bakery(cam, actors) return { look = "office", cam = cam, actors = actors } end
scene[17] = bakery({ from = V(699, 5.4, 8), to = V(699.3, 5.3, 6.6), look = V(701, 4.6, -4), fov = 42 }, {
	{ who = "Mom", at = { 700, -5 }, pose = "knead", act = "knead", face = "tired", talk = true } })
scene[18] = bakery({ from = V(699.8, 4.5, 4.8), to = V(700.3, 4.5, 4.2), look = V(704, 3.9, 0), fov = 42 }, {
	{ who = "Juno", at = { 704, 0, -35 }, pose = "clutch", prop = "Scarf", face = "sad", talk = true } })
scene[20] = bakery({ from = V(699.4, 4.8, 3.2), to = V(700.1, 4.8, 2.7), look = V(704, 4.3, 0), fov = 40 }, {
	{ who = "Juno", at = { 704, 0, -50 }, pose = "clutch", pose2 = "idle", when = 0.1, prop = "Scarf", face = "worried", talk = true } })
scene[21] = bakery({ from = V(701.6, 4.1, 1.4), to = V(701.2, 4.1, 0.6), look = V(700, 4.1, -5), fov = 42 }, {
	{ who = "Mom", at = { 700, -5, 14 }, pose = "knead", face = "guarded", talk = true } })
scene[22] = bakery({ from = V(701, 5, 2.4), look = V(700, 4.4, -5), lookTo = V(700, 9, -5), fov = 42 }, {
	{ who = "Mom", at = { 700, -5, 14 }, pose = "knead", face = "guarded" } })
scene[19] = { look = "dusk", cam = { from = V(3.4, 3.6, 6), to = V(3.2, 3.6, 5.4), look = V(0.4, 3.5, 0), fov = 42 }, actors = {
	{ who = "Dad", at = { -0.7, 0, 62 }, pose = "kneel", face = "happy", talk = true },
	{ who = "Juno", at = { 1.9, 0.2, -70 }, pose = "idle", prop = "Scarf", face = "flat", y = -0.9 } } }

-- The square at sunset. Juno faces the mayor; the town stands behind and around them.
local function crowd(face, turn, list, skip) -- skip = { TownA = true }: leave out people whose balloons would seem to belong to the speaker
	local out = list
	for i, c in { { "TownA", -6.5, -7, 40, 3 }, { "TownB", -4, -10, 25, 4 }, { "TownC", 5, -10, -25, 2 }, { "TownD", 7.2, -7, -40, 6 }, { "Fishmonger", 2.4, -12.5, -8, 12 }, { "Barber", -1.4, -12, 8, 9 } } do
		if skip and skip[c[1]] then continue end
		table.insert(out, { who = c[1], at = { c[2], c[3], c[4] }, balloons = c[5], face = face, pose = i % 2 == 0 and "idle" or "proud", turn = turn, turnAt = turn and 0.15 * i })
	end
	return out
end
local function dusk(cam, actors, dressing) return { look = "dusk", cam = cam, actors = actors, dressing = dressing } end
local JUNO, MAYOR = { 2.2, -1, -62 }, { -2.2, -1.4, 62 }
local onJuno = { from = V(-1.2, 4.6, 4.2), to = V(-0.7, 4.6, 3.5), look = V(2.2, 4.3, -1), fov = 42 }
local onMayor = { from = V(1.6, 4.6, 4), to = V(1.1, 4.6, 3.3), look = V(-2.1, 4.1, -1.4), fov = 42 }
scene[23] = dusk({ from = V(0.5, 7.5, 17), to = V(0.3, 6.5, 14), look = V(0, 5, -4), fov = 46 }, crowd("neutral", nil, {
	{ who = "Juno", at = JUNO, face = "worried" }, { who = "Mayor", at = MAYOR, pose = "present", prop = "Glass", face = "grin" } }, { Fishmonger = true }))
scene[24] = dusk(onMayor, crowd("neutral", nil, { { who = "Mayor", at = { -2.2, -1.4, 40 }, pose = "lean", prop = "Scissors", face = "grin", talk = true } }, { TownA = true }))
scene[25] = dusk({ from = V(0.4, 4.8, 10), to = V(0.3, 4.8, 8.6), look = V(0.1, 4.2, -1), fov = 46 }, crowd("neutral", nil, {
	{ who = "Juno", at = { 1.5, -1, -40 }, pose = "behind", pose2 = "yank", when = 1.05, prop = "Strings", face = "angry", talk = true },
	{ who = "Mayor", at = { -1.4, -1.4, 40 }, pose = "proud", pose2 = "step_back", when = 1.2, face = "sly", face2 = "talking" } }, { TownB = true, Fishmonger = true }))
scene[26] = dusk({ from = V(-3, 5, 0), to = V(-1, 5, 0), look = V(-6, 5.2, -9), lookTo = V(5, 5.2, -9), fov = 44 }, crowd("shocked", -20, {}))
scene[27] = dusk({ from = onMayor.from, to = onMayor.to, look = onMayor.look, fov = 46, shake = 4 }, crowd("shocked", nil, { { who = "Mayor", at = { -2.2, -1.4, 60 }, look = -22, pose = "step_back", pose2 = "point", when = 0.15, face = "furious", talk = true } }, { TownA = true }))
scene[28] = dusk({ from = V(0.9, 4.5, 2.6), to = V(0.6, 4.5, 2.2), look = V(-2.1, 4, -1.4), fov = 36 }, crowd("neutral", nil, { { who = "Mayor", at = { -2.2, -1.4, 38 }, pose = "lean", face = "sly", talk = true } }, { TownA = true, TownB = true }))
scene[29] = dusk(onJuno, crowd("neutral", nil, { { who = "Juno", at = { 2.2, -1, -35 }, pose = "idle", pose2 = "proud", when = 0.4, face = "angry", talk = true } }, { TownC = true, TownD = true }))
scene[30] = dusk({ from = V(0.2, 4.6, 8.5), to = V(0.7, 4.8, 6.4), look = V(2.1, 5.5, -1), fov = 44 }, crowd("shocked", nil, {
	{ who = "Juno", at = { 2.2, -1, -30 }, face = "angry", face2 = "shocked", faceAt = 1.6, pose = "idle", pose2 = "lookup", when = 2, balloons = 1, balloonAt = 0.4, height = 2 } }, { TownC = true, TownD = true, Fishmonger = true }))
scene[31] = dusk({ from = V(-0.4, 4.6, 3.2), to = V(-0.1, 4.6, 2.7), look = V(2.3, 4.2, -1), fov = 42 }, crowd("shocked", nil, {
	{ who = "Juno", at = { 2.2, -1, -38 }, pose = "sulk", face = "sad", talk = true, turn = -8, turnAt = 0.9, balloons = 1, height = 2 } }, { TownC = true, TownD = true }))
scene[32] = dusk({ from = V(0, 6, 8), to = V(-0.4, 9, 17), look = V(1.4, 5.4, -3), fov = 46 }, crowd("shocked", nil, {
	{ who = "Juno", at = { 1.4, -1 }, pose = "sulk", face = "sad", balloons = 1, height = 3 },
	{ who = "Mom", at = { 4.2, -4, -40 }, pose = "lookaway", face = "guarded" } }, { Fishmonger = true }))
scene[33] = dusk({ from = V(1.5, 4.5, 3.4), to = V(0.9, 4.5, 2.6), look = V(-2, 4.1, -1.4), fov = 38 }, crowd("neutral", nil, {
	{ who = "Mayor", at = { -2.2, -1.4, 38 }, pose = "behind", face = "sly", talk = true } }, { TownA = true }))
-- The Seamstress on a roof above the square; her shears are part of the model.
scene[34] = dusk({ from = V(1.5, 5, 3), to = V(1, 17, -3), look = V(-3, 5.4, -12), lookTo = V(-12.5, 24.6, -23), fov = 38, fovTo = 30 }, crowd("shocked", nil, {
	{ who = "Seamstress", at = { -12.5, -23, 40 }, y = 22.2, pose = "proud", face = "smile" } }))
scene[35] = dusk({ from = V(-6.5, 25.6, -15.5), to = V(-8.3, 26, -17.8), look = V(-12.5, 26.1, -23), fov = 44 }, {
	{ who = "Seamstress", at = { -12.5, -23, 40 }, y = 22.2, pose = "idle", pose2 = "lean", when = 0.3, face = "delighted", face2 = "smile", faceAt = 3.1, talk = true } })

for n = 30, 35 do scene[n].look = "gloom" end -- the light drops when Juno gets a balloon
scene[26].lamp = 0.6 -- the pan starts close to TownA
scene[35].lamp = 0.15 -- the sun already reaches the roof
return scene
