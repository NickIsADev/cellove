local Diamond = require("content/cells/gems/Diamond")

local Henadiamond = setmetatable({
    name = "henadiamond",
    k3 = 946,
    title = "Henadiamond",
    description = "Diamond that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = Diamond })
Henadiamond.__index = Henadiamond

return Henadiamond
