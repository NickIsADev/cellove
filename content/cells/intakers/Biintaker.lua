local Intaker = require("content/cells/intakers/Intaker")

local Biintaker = setmetatable({
    name = "biintaker",
    k3 = 250,
    title = "Biintaker",
    description = "Two Intakers in one, facing forward and backward.",
    outputs = { 0, 2 }
}, { __index = Intaker })
Biintaker.__index = Biintaker

return Biintaker
