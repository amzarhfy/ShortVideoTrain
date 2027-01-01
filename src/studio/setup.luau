-- Portrait 1080x1920 view at top quality. Run once per Studio session.
local sim = game:GetService("StudioDeviceSimulatorService")
local NAME = "ShortVideo 1080x1920"
if not table.find(sim:GetDeviceListAsync(), NAME) then
	sim:CreateDeviceAsync({ Name = NAME, Width = 1080, Height = 1920, PixelDensity = 96, DeviceForm = Enum.DeviceForm.Desktop })
end
sim:SetDeviceAsync(NAME)
task.wait(0.5)
pcall(function() settings().Rendering.EditQualityLevel = Enum.QualityLevel.Level21 end)
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level21 end)
return "device=" .. sim:GetDeviceAsync() .. " viewport=" .. tostring(workspace.CurrentCamera.ViewportSize) .. " edit=" .. tostring(settings().Rendering.EditQualityLevel) .. " play=" .. tostring(settings().Rendering.QualityLevel)
