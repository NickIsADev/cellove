local SuperIntaker = require("content/cells/intakers/SuperIntaker")

local SuperTriintaker = setmetatable({
    name = "supertriintaker",
    k3 = 520,
    title = "Super Triintaker",
    description = "Three Super Intakers in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 }
}, { __index = SuperIntaker })
SuperTriintaker.__index = SuperTriintaker

return SuperTriintaker
