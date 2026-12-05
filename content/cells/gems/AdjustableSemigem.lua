local AdjustableGem = require("content/cells/gems/AdjustableGem")

local AdjustableSemigem = setmetatable({
    name = "adjustablesemigem",
    k3 = 1096,
    title = "Adjustable Semigem",
    description = "Adjustable Gem that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = AdjustableGem })
AdjustableSemigem.__index = AdjustableSemigem

return AdjustableSemigem
