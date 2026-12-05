local Emerald = require("content/cells/gems/Emerald")

local Semiemerald = setmetatable({
    name = "semiemerald",
    k3 = 948,
    title = "Semiemerald",
    description = "Emerald that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = Emerald })
Semiemerald.__index = Semiemerald

return Semiemerald
