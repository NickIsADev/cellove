local Crystal = require("content/cells/crystals/Crystal")

local Quasicrystal = setmetatable({
    name = "quasicrystal",
    k3 = 405,
    title = "Quasicrystal",
    description = "Crystal that only swaps in front of it.",
    outputs = { 0 }
}, { __index = Crystal })
Quasicrystal.__index = Quasicrystal

return Quasicrystal
