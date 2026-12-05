local DiagonalCrystal = require("content/cells/crystals/DiagonalCrystal")
local constants = require("src/constants")

local BaseGem = setmetatable({
    categories = { "gems" },
    subtick = { "gem" },
    sweep = { gem = constants.simulator.sweeps.diagonal }
}, { __index = DiagonalCrystal })
BaseGem.__index = BaseGem

function BaseGem:_slope()
    return self.run, self.rise
end

function BaseGem:_targets(dx, dy)
    local run, rise = self:_slope()
    if dx == dy then return dx * run, dy * rise, dx * rise, dy * run end

    return dx * rise, dy * run, dx * run, dy * rise
end

return BaseGem
