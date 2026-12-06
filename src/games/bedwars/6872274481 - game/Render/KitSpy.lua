local KitSpy
local Folder = Instance.new('Folder')
Folder.Parent = vape.holder
local Reference = {}
local Connections = {}

local function clearBillboard(plr)
	if Reference[plr] then
		Reference[plr]:Destroy()
		Reference[plr] = nil
	end
end

local function clearPlayer(plr)
	clearBillboard(plr)
	if Connections[plr] then
		for _, connection in Connections[plr] do
			connection:Disconnect()
		end
		Connections[plr] = nil
	end
end

local function attach(plr, char)
	clearBillboard(plr)
	local head = char and char:FindFirstChild('Head')
	if not head then return end
	local billboard = Instance.new('BillboardGui')
	billboard.Name = 'VainKitSpy'
	billboard.Size = UDim2.fromOffset(150, 24)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0)
	billboard.AlwaysOnTop = true
	billboard.Adornee = head
	billboard.Parent = Folder
	local label = Instance.new('TextLabel')
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(180, 220, 255)
	label.TextStrokeTransparency = 0.35
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard
	local function update()
		local kit = plr:GetAttribute('PlayingAsKit')
		label.Text = plr.DisplayName..' ['..(kit and kit ~= 'none' and kit or 'Unknown')..']'
	end
	update()
	Connections[plr] = Connections[plr] or {}
	table.insert(Connections[plr], plr:GetAttributeChangedSignal('PlayingAsKit'):Connect(update))
	table.insert(Connections[plr], char.AncestryChanged:Connect(function(_, parent)
		if not parent then clearBillboard(plr) end
	end))
	Reference[plr] = billboard
end

local function watch(plr)
	if plr == lplr then return end
	clearPlayer(plr)
	Connections[plr] = {plr.CharacterAdded:Connect(function(char)
		task.wait(0.5)
		if KitSpy.Enabled then attach(plr, char) end
	end)}
	if plr.Character then attach(plr, plr.Character) end
end

KitSpy = vape.Categories.Render:CreateModule({
	Name = 'KitSpy',
	Function = function(callback)
		if callback then
			for _, plr in playersService:GetPlayers() do
				watch(plr)
			end
			KitSpy:Clean(playersService.PlayerAdded:Connect(watch))
			KitSpy:Clean(playersService.PlayerRemoving:Connect(clearPlayer))
		else
			for _, plr in playersService:GetPlayers() do
				clearPlayer(plr)
			end
		end
	end,
	Tooltip = 'Shows the kit selected by each BedWars player'
})