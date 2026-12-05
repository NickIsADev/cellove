local Midas = require("content/cells/storage/Midas")

local CrossMidas = setmetatable({
    name = "crossmidas",
    k3 = 738,
    title = "Cross Midas",
    description = "Two Midases in one, facing forward and left.",
    outputs = { 0, 3 }
}, { __index = Midas })
CrossMidas.__index = CrossMidas

return CrossMidas
