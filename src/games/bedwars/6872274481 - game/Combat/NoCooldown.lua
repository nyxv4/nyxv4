local NoCooldown
local originals = {}

local function patch(controller, method, result)
	if type(controller) ~= 'table' or type(controller[method]) ~= 'function' then return end
	for _, entry in originals do
		if entry[1] == controller and entry[2] == method then return end
	end
	table.insert(originals, {controller, method, controller[method]})
	controller[method] = function()
		return result
	end
end

NoCooldown = vape.Categories.Combat:CreateModule({
	Name = 'NoCooldown',
	Function = function(callback)
		if callback then
			patch(bedwars.SwordController, 'isClickingTooFast', false)
			patch(bedwars.BlockBreakController and bedwars.BlockBreakController.blockBreaker, 'getCooldown', 0)
			patch(bedwars.BlockBreakController and bedwars.BlockBreakController.blockBreaker, 'isOnCooldown', false)
			patch(bedwars.ProjectileController, 'isOnCooldown', false)
			patch(bedwars.ConsumeController, 'isOnCooldown', false)
			patch(bedwars.CannonController, 'isOnCooldown', false)
			patch(bedwars.CooldownController, 'isOnCooldown', false)
		else
			for _, entry in originals do
				entry[1][entry[2]] = entry[3]
			end
			table.clear(originals)
		end
	end,
	Tooltip = 'Removes supported BedWars item and action cooldown checks'
})