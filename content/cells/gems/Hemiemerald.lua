local Emerald = require("content/cells/gems/Emerald")

local Hemiemerald = setmetatable({
    name = "hemiemerald",
    k3 = 950,
    title = "Hemiemerald",
    description = "Emerald that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = Emerald })
Hemiemerald.__index = Hemiemerald

return Hemiemerald
