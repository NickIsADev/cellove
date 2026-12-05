local Intaker = require("content/cells/intakers/Intaker")

local CrossIntaker = setmetatable({
    name = "crossintaker",
    k3 = 155,
    title = "Cross Intaker",
    description = "Two Intakers in one, facing forward and left.",
    outputs = { 0, 3 }
}, { __index = Intaker })
CrossIntaker.__index = CrossIntaker

return CrossIntaker
