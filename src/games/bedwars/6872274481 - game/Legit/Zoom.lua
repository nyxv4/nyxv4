local Zoom
local FOV
local ZoomKey
local held = false
local normalFOV

local function updateFOV()
	if not Zoom.Enabled then return end
	local target = held and FOV.Value or normalFOV
	pcall(function()
		bedwars.FovController:setFOV(target)
	end)
end

Zoom = vape.Categories.Legit:CreateModule({
	Name = 'Zoom',
	Function = function(callback)
		if callback then
			normalFOV = bedwars.FovController:getFOV()
			Zoom:Clean(runService.RenderStepped:Connect(updateFOV))
		else
			held = false
			if normalFOV then
				pcall(function()
					bedwars.FovController:setFOV(normalFOV)
				end)
			end
		end
	end,
	Tooltip = 'Hold a key to zoom your camera like a scope'
})

FOV = Zoom:CreateSlider({
	Name = 'Zoom FOV',
	Min = 10,
	Max = 80,
	Default = 35
})

ZoomKey = Zoom:CreateBind({
	Name = 'Zoom Key',
	Default = {'LeftAlt'},
	Hold = true
})

ZoomKey.Triggered:Connect(function(isDown)
	held = isDown
	updateFOV()
end)