local AutoVote
local Choice
local voted = false

local function activate(button)
	if firesignal then
		pcall(firesignal, button.MouseButton1Click)
	elseif button.Activate then
		pcall(button.Activate, button)
	end
end

local function vote()
	if voted then return end
	local buttons = {}
	for _, obj in lplr.PlayerGui:GetDescendants() do
		if (obj:IsA('TextButton') or obj:IsA('ImageButton')) and obj.Visible then
			local name = (obj.Name..' '..(obj:IsA('TextButton') and obj.Text or '')..' '..obj.Parent.Name):lower()
			if name:find('vote') or name:find('map') then
				table.insert(buttons, obj)
			end
		end
	end
	table.sort(buttons, function(a, b)
		return a.AbsolutePosition.X < b.AbsolutePosition.X
	end)
	if #buttons == 0 then return end
	local button = buttons[math.clamp(Choice.Value, 1, #buttons)]
	if button then
		activate(button)
		voted = true
	end
end

AutoVote = vape.Categories.Utility:CreateModule({
	Name = 'AutoVote',
	Function = function(callback)
		voted = false
		if callback then
			AutoVote:Clean(lplr.PlayerGui.DescendantAdded:Connect(function()
				task.delay(0.1, vote)
			end))
			task.spawn(function()
				repeat
					vote()
					task.wait(0.25)
				until voted or not AutoVote.Enabled
			end)
		end
	end,
	Tooltip = 'Votes for the selected visible map as soon as voting opens'
})

Choice = AutoVote:CreateSlider({
	Name = 'Map slot',
	Min = 1,
	Max = 3,
	Default = 1
})