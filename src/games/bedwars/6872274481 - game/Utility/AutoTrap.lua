local AutoTrap
local running = false

local function getBed()
	local team = lplr:GetAttribute('Team')
	local closest, distance = nil, math.huge
	if not entitylib.isAlive then return end
	for _, bed in collectionService:GetTagged('bed') do
		local bedTeam = bed:GetAttribute('Team') or bed:GetAttribute('TeamId')
		local owner = bed:GetAttribute('PlacedByUserId') or bed:GetAttribute('OwnerUserId')
		if (bedTeam and bedTeam == team) or owner == lplr.UserId or (bed.Name:lower():find(team and tostring(team):lower() or '\0', 1, true) ~= nil) then
			local part = bed:IsA('BasePart') and bed or bed.PrimaryPart or bed:FindFirstChildWhichIsA('BasePart')
			if part then
				local newDistance = (part.Position - entitylib.character.RootPart.Position).Magnitude
				if newDistance < distance then
					closest, distance = part, newDistance
				end
			end
		end
	end
	return closest
end

local function getTrap()
	for _, item in store.inventory.inventory.items do
		if item.itemType and (item.itemType:lower():find('trap') or item.itemType:lower():find('mine')) then
			return item
		end
	end
end

AutoTrap = vape.Categories.Utility:CreateModule({
	Name = 'AutoTrap',
	Function = function(callback)
		if not callback then
			running = false
			return
		end
		running = true
		task.spawn(function()
			while running and AutoTrap.Enabled do
				local bed = getBed()
				local trap = getTrap()
				if bed and trap then
					for _, offset in {
						Vector3.new(3, 0, 0),
						Vector3.new(-3, 0, 0),
						Vector3.new(0, 0, 3),
						Vector3.new(0, 0, -3)
					} do
						if not running or not AutoTrap.Enabled then break end
						local position = bed.Position + offset
						if not getPlacedBlock(position) then
							pcall(bedwars.placeBlock, position, trap.itemType, false)
							task.wait(0.12)
						end
					end
				end
				task.wait(0.5)
			end
		end)
	end,
	Tooltip = 'Places purchased traps around your bed'
})