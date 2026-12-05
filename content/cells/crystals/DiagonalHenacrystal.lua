local DiagonalCrystal = require("content/cells/crystals/DiagonalCrystal")

local DiagonalHenacrystal = setmetatable({
    name = "diagonalhenacrystal",
    k3 = 503,
    title = "Diagonal Henacrystal",
    description = "Diagonal Crystal that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = DiagonalCrystal })
DiagonalHenacrystal.__index = DiagonalHenacrystal

return DiagonalHenacrystal
