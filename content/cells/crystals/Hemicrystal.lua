local Crystal = require("content/cells/crystals/Crystal")

local Hemicrystal = setmetatable({
    name = "hemicrystal",
    k3 = 406,
    title = "Hemicrystal",
    description = "Crystal that only swaps in front of it and to its left.",
    outputs = { 0, 3 }
}, { __index = Crystal })
Hemicrystal.__index = Hemicrystal

return Hemicrystal
