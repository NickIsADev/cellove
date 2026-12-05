local Tourmaline = require("content/cells/gems/Tourmaline")

local Hemitourmaline = setmetatable({
    name = "hemitourmaline",
    k3 = 927,
    title = "Hemitourmaline",
    description = "Tourmaline that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = Tourmaline })
Hemitourmaline.__index = Hemitourmaline

return Hemitourmaline
