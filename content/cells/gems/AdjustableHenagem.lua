local AdjustableGem = require("content/cells/gems/AdjustableGem")

local AdjustableHenagem = setmetatable({
    name = "adjustablehenagem",
    k3 = 1099,
    title = "Adjustable Henagem",
    description = "Adjustable Gem that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = AdjustableGem })
AdjustableHenagem.__index = AdjustableHenagem

return AdjustableHenagem
