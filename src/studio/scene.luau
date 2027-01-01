-- What happens in each shot of script 004. Actor at/to = {x, z, yaw}; yaw 0 faces +Z (the camera side), positive turns to their own left.
-- cam: from/to = eye, look/lookTo = target, fov (vertical). Other actor fields are read in stage.luau.
local V = Vector3.new
local scene = {}

scene[1] = { look = "day", cam = { from = V(3, 30, 30), to = V(1, 9, 20), look = V(-2, 17, -40), lookTo = V(-1, 6, -14), fov = 48 }, actors = {
	{ who = "TownA", at = { -4, -12, 20 }, to = { -2, -2 }, walk = 4, balloons = 3, face = "happy" },
	{ who = "TownB", at = { 4.5, -2, 160 }, to = { 5, -14 }, walk = 4, balloons = 5, face = "neutral" },
	{ who = "TownC", at = { 0.5, -22, 0 }, to = { 1.5, -12 }, walk = 4, balloons = 2, face = "neutral" },
	{ who = "TownD", at = { -6, -24, 60 }, balloons = 7, pose = "hips", face = "happy" },
	{ who = "Fishmonger", at = { 9, -21, 70 }, balloons = 14, pose = "present", face = "happy" },
	{ who = "Barber", at = { -9, -11, -70 }, balloons = 9, pose = "proud", face = "happy" },
} }
scene[2] = { look = "day", cam = { from = V(-3, 4.2, 12), to = V(-1.5, 4.2, 11), look = V(0.5, 4.6, -4), lookTo = V(0.8, 4.8, -4), fov = 40 }, actors = {
	{ who = "TownB", at = { 3.5, -8, 30 }, to = { 0.8, 0 }, walk = 3, balloons = 4, face = "happy" },
	{ who = "TownA", at = { -3, -3, -20 }, to = { -1.4, -9 }, turn = 170, turnAt = -1, walk = 3, balloons = 3, face = "neutral" },
	{ who = "TownC", at = { 5.5, -18, 0 }, to = { 4, -10 }, walk = 3, balloons = 2, face = "neutral" },
} }
scene[3] = { look = "day", cam = { from = V(0.6, 4.6, 11), to = V(0.4, 5.2, 8.2), look = V(0.2, 5.6, 0), lookTo = V(0.1, 6.4, 0), fov = 40 }, actors = {
	{ who = "TownD", at = { 0, 0, 8 }, pose = "shrug", pose2 = "gasp", when = 0.75, face = "happy", face2 = "shocked", faceAt = 0.6, balloons = 1, balloonAt = 0.45, height = 2.3, look = 0 },
	{ who = "TownA", at = { -4.5, -12, -30 }, balloons = 3, face = "neutral" },
	{ who = "TownC", at = { 4.8, -14, 40 }, balloons = 2, face = "neutral" },
} }
scene[4] = { look = "day", cam = { from = V(1.5, 4.6, 3), to = V(0.4, 4.8, 1.4), look = V(-6.5, 5.6, -11), fov = 40 }, actors = {
	{ who = "Barber", at = { -6.6, -11.5, -28 }, pose = "proud", pose2 = "snip", when = 0.35, act = "snip", face = "happy", balloons = 9, height = 2.8 },
	{ who = "TownA", at = { -4.4, -10.6, -35 }, y = -0.9, pose = "sulk", face = "neutral" },
} }
scene[5] = { look = "day", cam = { from = V(-1.6, 4.6, -4.5), to = V(-2, 4.7, -5.2), look = V(-5.2, 4.9, -11), fov = 40 }, actors = {
	{ who = "TownB", at = { -4.5, -10.2, -30 }, y = -0.9, pose = "sulk", pose2 = "lookup", when = 0.9, face = "neutral", face2 = "shocked" },
	{ who = "Barber", at = { -6.6, -11.8, -28 }, pose = "snip", act = "snip", face = "happy", balloons = 10, balloonAt = 0.8, height = 2.4 },
} }
scene[6] = { look = "day", cam = { from = V(-3, 5, -6), to = V(-2, 5.4, -7.5), look = V(7.6, 6.6, -21), fov = 44 }, actors = {
	{ who = "Fishmonger", at = { 7.6, -20.5, 38 }, pose = "open", face = "happy", balloons = 40, height = 2.6, spread = 0.85 },
} }
scene[7] = { look = "day", cam = { from = V(2.6, 4.8, -13.6), to = V(3, 4.9, -14.4), look = V(7.4, 5, -20.5), fov = 40 }, actors = {
	{ who = "Fishmonger", at = { 7.6, -20.5, 36 }, pose = "present", pose2 = "holdup", when = 0.5, prop = "Fish", face = "happy", balloons = 12, height = 2.8 },
} }
scene[8] = { look = "day", cam = { from = V(-2.2, 4.2, 9.5), to = V(-2.2, 4.2, 14.5), look = V(0.9, 4.1, -1), lookTo = V(0.9, 4.1, 4), fov = 40 }, actors = {
	{ who = "Juno", at = { 1.4, -2, 8 }, to = { 1.4, 3 }, walk = 2.6, pace = 8, face = "flat" },
	{ who = "TownC", at = { -4.5, -12, 170 }, to = { -4, -18 }, walk = 4, balloons = 4, face = "neutral" },
	{ who = "TownD", at = { 5.5, -13, 30 }, balloons = 6, pose = "hips", face = "neutral" },
} }
scene[9] = { look = "day", cam = { from = V(2, 2.2, -14), to = V(1.4, 2.4, -15), look = V(-9, 12, -26), fov = 42 }, actors = {
	{ who = "Mayor", at = { -9.4, -26, -35 }, y = 10, pose = "wave", act = "wave", face = "sly" },
} }

return scene
