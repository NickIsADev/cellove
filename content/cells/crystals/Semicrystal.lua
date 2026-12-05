local Crystal = require("content/cells/crystals/Crystal")

local Semicrystal = setmetatable({
    name = "semicrystal",
    k3 = 404,
    title = "Semicrystal",
    description = "Crystal that only swaps in front of and behind it.",
    outputs = { 0, 2 }
}, { __index = Crystal })
Semicrystal.__index = Semicrystal

return Semicrystal
