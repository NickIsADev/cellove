local BaseCrystal = require("content/cells/abstract/BaseCrystal")
local constants = require("src/constants")

local straight = constants.simulator.sweeps.straight

local Crystal = setmetatable({
    name = "crystal",
    k3 = 403,
    title = "Crystal",
    description = "Swaps the cells one and two tiles away from it on every side every tick.",
    subtick = { "crystalX", "crystalY" },
    sweep = { crystalX = straight, crystalY = straight }
}, { __index = BaseCrystal })
Crystal.__index = Crystal

function Crystal:update(subtick, direction)
    if (direction % 2 == 0) ~= (subtick == self.subtick[1]) then return end

    local facing = constants.directions[direction]

    self:_swap(facing[1], facing[2])
end

return Crystal
