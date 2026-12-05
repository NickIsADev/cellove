local Intaker = require("content/cells/intakers/Intaker")

local Triintaker = setmetatable({
    name = "triintaker",
    k3 = 317,
    title = "Triintaker",
    description = "Three Intakers in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 }
}, { __index = Intaker })
Triintaker.__index = Triintaker

return Triintaker
