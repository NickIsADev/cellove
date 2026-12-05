local Diamond = require("content/cells/gems/Diamond")

local Semidiamond = setmetatable({
    name = "semidiamond",
    k3 = 943,
    title = "Semidiamond",
    description = "Diamond that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = Diamond })
Semidiamond.__index = Semidiamond

return Semidiamond
