-- ModuleScript source. setFace(model, name) shows one expression from model.Faces and hides the rest.
-- Names are listed in cast.luau. Every expression X also has X_talk (same eyes, open mouth) and X_blink (eyes shut).
-- Talk: alternate setFace(m, "angry") and setFace(m, "angry_talk") about 8 times a second while a line plays.
return function(model, name)
	local faces = model:FindFirstChild("Faces")
	assert(faces and faces:FindFirstChild(name), `setFace: {model.Name} has no face "{name}"`)
	for _, f in faces:GetChildren() do
		if f:IsA("SurfaceGui") then
			f.Enabled = f.Name == name
		elseif f:IsA("Decal") then
			f.Transparency = if f.Name == name then 0 else 0.995 -- at 1 the picture unloads, and the face goes blank when it is next shown
		end
	end
end
