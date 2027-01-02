-- Installs ReplicatedStorage.Looks: require(it)("day" | "dusk" | "gloom" | "storm" | "night" | "office"). Used in Edit and by the Director in Play.
local rs = game:GetService("ReplicatedStorage")
local old = rs:FindFirstChild("Looks")
if old then old:Destroy() end
local skies = game.ServerStorage:FindFirstChild("Skies")
if skies then
	local keep = rs:FindFirstChild("Skies")
	if keep then keep:Destroy() end
	skies:Clone().Parent = rs
	local stars = Instance.new("Sky") -- Roblox's own night sky; SkyNight's picture is black
	stars.Name, stars.StarCount, stars.SunAngularSize, stars.MoonAngularSize, stars.Parent = "SkyStars", 5000, 0, 0, rs.Skies
end
local m = Instance.new("ModuleScript")
m.Name = "Looks"
m.Source = [[
local L = game:GetService("Lighting")
local rgb = Color3.fromRGB
local LOOKS = {
	day = { sky = "SkyAnime", clock = 10.1, lat = 34, bright = 3.2, exposure = 0, ambient = rgb(100, 92, 98), outdoor = rgb(146, 137, 140),
		top = rgb(255, 228, 185), bottom = rgb(208, 192, 184), env = 0.5, density = 0.22, haze = 0.6, air = rgb(199, 219, 240), decay = rgb(120, 150, 190),
		sat = 0.16, contrast = 0.1, tint = rgb(255, 250, 240), bloom = 0.35, rays = 0.04 },
	dusk = { sky = "SkySunset", clock = 9.3, lat = 34, bright = 3.4, exposure = -0.05, ambient = rgb(74, 52, 82), outdoor = rgb(98, 70, 104),
		top = rgb(255, 150, 78), bottom = rgb(110, 84, 160), env = 0.3, density = 0.4, haze = 2.4, air = rgb(255, 160, 105), decay = rgb(215, 90, 80),
		sat = 0.14, contrast = 0.2, tint = rgb(255, 236, 218), bloom = 0.5, rays = 0.06 },
	seadusk = { sky = "SkySunset", clock = 9.3, lat = 34, bright = 3.4, exposure = -0.05, ambient = rgb(74, 52, 82), outdoor = rgb(98, 70, 104),
		top = rgb(255, 150, 78), bottom = rgb(110, 84, 160), env = 0.3, density = 0.26, haze = 0.6, air = rgb(255, 190, 170), decay = rgb(255, 130, 150),
		sat = 0.14, contrast = 0.2, tint = rgb(255, 236, 218), bloom = 0.5, rays = 0.06 }, -- dusk with a clean pink sky over the sea
	gloom = { sky = "SkySunset", clock = 8.5, lat = 34, bright = 2.8, exposure = 0.1, ambient = rgb(70, 50, 84), outdoor = rgb(86, 62, 104),
		top = rgb(255, 104, 58), bottom = rgb(80, 64, 140), env = 0.2, density = 0.46, haze = 2.8, air = rgb(190, 84, 84), decay = rgb(120, 40, 60),
		sat = 0.05, contrast = 0.2, tint = rgb(255, 222, 214), bloom = 0.6, rays = 0.03 },
	storm = { sky = "SkySunset", clock = 8.5, lat = 34, bright = 1.1, exposure = -0.35, ambient = rgb(56, 34, 62), outdoor = rgb(64, 40, 76),
		top = rgb(255, 70, 50), bottom = rgb(60, 40, 110), env = 0.1, density = 0.5, haze = 2.8, air = rgb(110, 34, 48), decay = rgb(70, 16, 36),
		sat = 0.08, contrast = 0.22, tint = rgb(255, 224, 222), bloom = 0.35, rays = 0 }, -- gloom after the sun is gone, so red threads stay red
	night = { sky = "SkyNight", clock = 22.5, lat = 30, bright = 3, exposure = 1.1, ambient = rgb(134, 104, 132), outdoor = rgb(142, 116, 152),
		top = rgb(190, 205, 255), bottom = rgb(120, 120, 170), env = 0.4, density = 0.28, haze = 0.8, air = rgb(90, 104, 170), decay = rgb(50, 50, 100),
		sat = 0, contrast = 0.16, tint = rgb(255, 232, 236), bloom = 0.9, rays = 0 },
	midnight = { sky = "SkyNight", clock = 22.5, lat = 30, bright = 1.2, exposure = 0.85, ambient = rgb(78, 76, 116), outdoor = rgb(84, 86, 132),
		top = rgb(150, 170, 255), bottom = rgb(60, 60, 120), env = 0.15, density = 0.28, haze = 0.8, air = rgb(60, 70, 130), decay = rgb(30, 30, 70),
		sat = 0.05, contrast = 0.12, tint = rgb(236, 234, 255), bloom = 1, rays = 0 }, -- indoors in the dark: one lamp does the work
	starry = { sky = "SkyStars", clock = 22.5, lat = 30, bright = 3, exposure = 1, ambient = rgb(124, 104, 138), outdoor = rgb(130, 114, 160),
		top = rgb(190, 205, 255), bottom = rgb(120, 120, 170), env = 0.4, density = 0.32, haze = 1.6, air = rgb(96, 92, 190), decay = rgb(70, 50, 130),
		sat = 0.04, contrast = 0.14, tint = rgb(246, 232, 246), bloom = 0.9, rays = 0 },
	rain = { sky = "SkyAnime", clock = 10.1, lat = 34, bright = 1.1, exposure = 0.15, ambient = rgb(112, 118, 134), outdoor = rgb(134, 142, 160),
		top = rgb(206, 220, 244), bottom = rgb(150, 160, 186), env = 0.6, density = 0.46, haze = 2.6, air = rgb(168, 180, 200), decay = rgb(120, 132, 158),
		sat = 0.06, contrast = 0.1, tint = rgb(242, 246, 255), bloom = 0.35, rays = 0 }, -- an overcast day, for episode 101
	cosy = { sky = "SkyStars", clock = 22.5, lat = 30, bright = 1, exposure = 0.55, ambient = rgb(122, 98, 112), outdoor = rgb(112, 104, 150),
		top = rgb(190, 205, 255), bottom = rgb(120, 110, 160), env = 0.3, density = 0.26, haze = 1, air = rgb(96, 92, 170), decay = rgb(60, 50, 110),
		sat = 0.1, contrast = 0.12, tint = rgb(255, 242, 230), bloom = 0.7, rays = 0 }, -- a bedroom at night with the lamp on, for episode 101
	office = { sky = "SkyAnime", clock = 9.4, lat = -35, bright = 2, exposure = -0.05, ambient = rgb(84, 66, 62), outdoor = rgb(96, 80, 84),
		top = rgb(255, 214, 160), bottom = rgb(150, 120, 120), env = 0.3, density = 0.1, haze = 0, air = rgb(199, 219, 240), decay = rgb(120, 150, 190),
		sat = 0.1, contrast = 0.16, tint = rgb(255, 242, 224), bloom = 0.5, rays = 0 },
}
local function effect(class)
	local e = L:FindFirstChildOfClass(class) or Instance.new(class)
	e.Parent = L
	return e
end
return function(name)
	local k = assert(LOOKS[name], "no look called " .. tostring(name))
	local sky = script.Parent.Skies:FindFirstChild(k.sky)
	for _, s in L:GetChildren() do
		if s:IsA("Sky") or s:IsA("DepthOfFieldEffect") then s:Destroy() end
	end
	if sky then
		sky = sky:Clone()
		sky.CelestialBodiesShown = k.sky == "SkyStars"
		sky.Parent = L
	end
	L.ClockTime, L.GeographicLatitude, L.Brightness, L.ExposureCompensation = k.clock, k.lat, k.bright, k.exposure
	L.Ambient, L.OutdoorAmbient, L.ColorShift_Top, L.ColorShift_Bottom = k.ambient, k.outdoor, k.top, k.bottom
	L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale = k.env, k.env
	L.GlobalShadows, L.ShadowSoftness = true, 0.12
	local a = effect("Atmosphere")
	a.Density, a.Haze, a.Color, a.Decay, a.Glare, a.Offset = k.density, k.haze, k.air, k.decay, 0, 0.1
	local c = effect("ColorCorrectionEffect")
	c.Saturation, c.Contrast, c.TintColor, c.Brightness = k.sat, k.contrast, k.tint, 0
	local b = effect("BloomEffect")
	b.Intensity, b.Size, b.Threshold = k.bloom, 24, 2
	effect("SunRaysEffect").Intensity = k.rays
end
]]
m.Parent = rs
pcall(function() game:GetService("Lighting").LightingStyle = Enum.LightingStyle.Realistic end)
local run = m:Clone()
run.Parent = rs
require(run)("day")
run:Destroy()
return "day; style=" .. tostring(game:GetService("Lighting").LightingStyle)
