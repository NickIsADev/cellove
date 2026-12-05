local Tourmaline = require("content/cells/gems/Tourmaline")

local Semitourmaline = setmetatable({
    name = "semitourmaline",
    k3 = 925,
    title = "Semitourmaline",
    description = "Tourmaline that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = Tourmaline })
Semitourmaline.__index = Semitourmaline

return Semitourmaline
