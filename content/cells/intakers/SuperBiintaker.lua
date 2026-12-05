local SuperIntaker = require("content/cells/intakers/SuperIntaker")

local SuperBiintaker = setmetatable({
    name = "superbiintaker",
    k3 = 519,
    title = "Super Biintaker",
    description = "Two Super Intakers in one, facing forward and backward.",
    outputs = { 0, 2 }
}, { __index = SuperIntaker })
SuperBiintaker.__index = SuperBiintaker

return SuperBiintaker
