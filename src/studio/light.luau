-- Installs ReplicatedStorage.Looks: require(it)("day" | "dusk" | "night" | "office"). Used in Edit and by the Director in Play.
local rs = game:GetService("ReplicatedStorage")
local old = rs:FindFirstChild("Looks")
if old then old:Destroy() end
local skies = game.ServerStorage:FindFirstChild("Skies")
if skies then
	local keep = rs:FindFirstChild("Skies")
	if keep then keep:Destroy() end
	skies:Clone().Parent = rs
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
	dusk = { sky = "SkySunset", clock = 7.1, lat = 30, bright = 3.4, exposure = 0.25, ambient = rgb(112, 84, 96), outdoor = rgb(150, 112, 120),
		top = rgb(255, 176, 110), bottom = rgb(150, 130, 190), env = 0.4, density = 0.36, haze = 2.4, air = rgb(255, 178, 128), decay = rgb(226, 110, 100),
		sat = 0.18, contrast = 0.12, tint = rgb(255, 238, 222), bloom = 0.6, rays = 0.08 },
	night = { sky = "SkyNight", clock = 22.5, lat = 30, bright = 3, exposure = 1.1, ambient = rgb(104, 104, 140), outdoor = rgb(112, 116, 160),
		top = rgb(190, 205, 255), bottom = rgb(120, 120, 170), env = 0.4, density = 0.28, haze = 0.8, air = rgb(90, 104, 170), decay = rgb(50, 50, 100),
		sat = 0, contrast = 0.16, tint = rgb(225, 230, 255), bloom = 0.9, rays = 0 },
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
		sky.CelestialBodiesShown = false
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
	b.Intensity, b.Size, b.Threshold = k.bloom, 30, 1.6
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
