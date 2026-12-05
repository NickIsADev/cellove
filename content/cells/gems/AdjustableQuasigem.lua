local AdjustableGem = require("content/cells/gems/AdjustableGem")

local AdjustableQuasigem = setmetatable({
    name = "adjustablequasigem",
    k3 = 1097,
    title = "Adjustable Quasigem",
    description = "Adjustable Gem that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = AdjustableGem })
AdjustableQuasigem.__index = AdjustableQuasigem

return AdjustableQuasigem
