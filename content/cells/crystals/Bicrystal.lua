local DiagonalCrystal = require("content/cells/crystals/DiagonalCrystal")
local Crystal = require("content/cells/crystals/Crystal")
local constants = require("src/constants")

local sweeps = constants.simulator.sweeps

local Bicrystal = setmetatable({
    name = "bicrystal",
    k3 = 504,
    title = "Bicrystal",
    description = "Crystal and Diagonal Crystal in one.",
    subtick = { "crystalX", "crystalDiagonal", "crystalY" },
    sweep = {
        crystalX = sweeps.straight,
        crystalDiagonal = sweeps.diagonal,
        crystalY = sweeps.straight
    }
}, { __index = DiagonalCrystal })
Bicrystal.__index = Bicrystal

function Bicrystal:update(subtick, direction)
    if subtick == self.subtick[2] then
        DiagonalCrystal.update(self, subtick, direction)
    else
        Crystal.update(self, subtick, direction)
    end
end

return Bicrystal
