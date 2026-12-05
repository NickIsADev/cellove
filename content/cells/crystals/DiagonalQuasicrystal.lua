local DiagonalCrystal = require("content/cells/crystals/DiagonalCrystal")

local DiagonalQuasicrystal = setmetatable({
    name = "diagonalquasicrystal",
    k3 = 501,
    title = "Diagonal Quasicrystal",
    description = "Diagonal Crystal that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = DiagonalCrystal })
DiagonalQuasicrystal.__index = DiagonalQuasicrystal

return DiagonalQuasicrystal
