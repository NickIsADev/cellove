local Diamond = require("content/cells/gems/Diamond")

local Hemidiamond = setmetatable({
    name = "hemidiamond",
    k3 = 945,
    title = "Hemidiamond",
    description = "Diamond that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = Diamond })
Hemidiamond.__index = Hemidiamond

return Hemidiamond
