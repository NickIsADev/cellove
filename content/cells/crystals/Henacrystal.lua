local Crystal = require("content/cells/crystals/Crystal")

local Henacrystal = setmetatable({
    name = "henacrystal",
    k3 = 407,
    title = "Henacrystal",
    description = "Crystal that only swaps in front of it and to both its sides.",
    outputs = { 0, 1, 3 }
}, { __index = Crystal })
Henacrystal.__index = Henacrystal

return Henacrystal
