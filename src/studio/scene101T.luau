local V = Vector3.new
local scene = {}
scene[1] = { look = "cosy", len = 1, sets = { "101_NellRoom", "101_Wall", "101_Porch" }, cam = { { 0, V(2900, 5, 24), V(2900, 4.5, 0), 45 } },
	actors = { { who = "Nell", at = { 2897.3, 0, -0.4, 10 }, seat = 0.05, pose = "sit_floor", face = "happy", hold = { R = "PhoneN101" } }, { who = "Tavi", at = { 2901.5, 0, 0, 70 }, seat = 0.05, pose = "sit_floor", face = "smile", hold = { R = "PhoneT101" } } },
	fx = function(f, models, api)
		local m = require(api.set("101_Porch").Moves)
		return function(t)
			m.show("SeaLeft", false) m.show("Gulls", false) m.show("Night", true) m.light("Lanterns", true) m.waves(t)
			local b = api.set("101_NellRoom").SkyDay
			api.move(b, api.home(b))
		end
	end }
scene[2] = { look = "day", len = 1, sets = { "101_Porch", "101_Wall" }, cam = { { 0, V(2907.8, 5.8, 13), V(2908.2, 3.5, 0), 45 } },
	actors = { { who = "Tavi", at = { 2908.3, 0, -1.2, 0 }, pose = "sit_desk", face = "smile" } }, fx = function(f, models, api)
		local m = require(api.set("101_Porch").Moves)
		return function(t) m.waves(t) end end }
scene[3] = scene[1]
return scene
