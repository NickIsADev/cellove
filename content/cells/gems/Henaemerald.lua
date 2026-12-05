local Emerald = require("content/cells/gems/Emerald")

local Henaemerald = setmetatable({
    name = "henaemerald",
    k3 = 951,
    title = "Henaemerald",
    description = "Emerald that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = Emerald })
Henaemerald.__index = Henaemerald

return Henaemerald
