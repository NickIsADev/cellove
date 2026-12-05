local AdjustableGem = require("content/cells/gems/AdjustableGem")

local AdjustableHemigem = setmetatable({
    name = "adjustablehemigem",
    k3 = 1098,
    title = "Adjustable Hemigem",
    description = "Adjustable Gem that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = AdjustableGem })
AdjustableHemigem.__index = AdjustableHemigem

return AdjustableHemigem
