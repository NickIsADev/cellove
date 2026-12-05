local DiagonalCrystal = require("content/cells/crystals/DiagonalCrystal")

local DiagonalHemicrystal = setmetatable({
    name = "diagonalhemicrystal",
    k3 = 502,
    title = "Diagonal Hemicrystal",
    description = "Diagonal Crystal that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = DiagonalCrystal })
DiagonalHemicrystal.__index = DiagonalHemicrystal

return DiagonalHemicrystal
