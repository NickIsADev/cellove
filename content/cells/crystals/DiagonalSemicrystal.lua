local DiagonalCrystal = require("content/cells/crystals/DiagonalCrystal")

local DiagonalSemicrystal = setmetatable({
    name = "diagonalsemicrystal",
    k3 = 499,
    title = "Diagonal Semicrystal",
    description = "Diagonal Crystal that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = DiagonalCrystal })
DiagonalSemicrystal.__index = DiagonalSemicrystal

return DiagonalSemicrystal
