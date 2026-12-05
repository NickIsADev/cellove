local Tourmaline = require("content/cells/gems/Tourmaline")

local Henatourmaline = setmetatable({
    name = "henatourmaline",
    k3 = 928,
    title = "Henatourmaline",
    description = "Tourmaline that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = Tourmaline })
Henatourmaline.__index = Henatourmaline

return Henatourmaline
