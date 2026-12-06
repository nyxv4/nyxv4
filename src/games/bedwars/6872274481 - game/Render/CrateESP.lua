local CrateESP
local Folder = Instance.new('Folder')
Folder.Parent = vape.holder
local Reference = {}
local Tags = {'crate', 'lucky-block', 'luckyblock', 'resource-crate'}

local function getPart(obj)
	if obj:IsA('BasePart') then return obj end
	if obj:IsA('Model') then
		return obj.PrimaryPart or obj:FindFirstChildWhichIsA('BasePart')
	end
	return obj:FindFirstChildWhichIsA('BasePart', true)
end

local function add(obj)
	if Reference[obj] then return end
	local part = getPart(obj)
	if not part then return end
	local billboard = Instance.new('BillboardGui')
	billboard.Name = 'VainCrateESP'
	billboard.Size = UDim2.fromOffset(120, 24)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Adornee = part
	billboard.Parent = Folder
	local label = Instance.new('TextLabel')
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = obj.Name:gsub('_', ' ')
	label.TextColor3 = Color3.fromRGB(255, 220, 80)
	label.TextStrokeTransparency = 0.35
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard
	Reference[obj] = billboard
end

local function remove(obj)
	if Reference[obj] then
		Reference[obj]:Destroy()
		Reference[obj] = nil
	end
end

CrateESP = vape.Categories.Render:CreateModule({
	Name = 'CrateESP',
	Function = function(callback)
		if callback then
			for _, tag in Tags do
				CrateESP:Clean(collectionService:GetInstanceAddedSignal(tag):Connect(add))
				CrateESP:Clean(collectionService:GetInstanceRemovedSignal(tag):Connect(remove))
				for _, obj in collectionService:GetTagged(tag) do
					add(obj)
				end
			end
		else
			for obj, billboard in Reference do
				billboard:Destroy()
				Reference[obj] = nil
			end
		end
	end,
	Tooltip = 'Renders crates, chests and lucky blocks through walls'
})