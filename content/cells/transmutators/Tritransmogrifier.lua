local Transmutator = require("content/cells/transmutators/Transmutator")

local Tritransmogrifier = setmetatable({
    name = "tritransmogrifier",
    k3 = 549,
    title = "Tritransmogrifier",
    description = "Three Transmogrifiers in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    rear = true,
    rotates = false
}, { __index = Transmutator })
Tritransmogrifier.__index = Tritransmogrifier

return Tritransmogrifier
