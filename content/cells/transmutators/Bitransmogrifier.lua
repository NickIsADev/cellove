local Transmutator = require("content/cells/transmutators/Transmutator")

local Bitransmogrifier = setmetatable({
    name = "bitransmogrifier",
    k3 = 548,
    title = "Bitransmogrifier",
    description = "Two Transmogrifiers in one, facing both sides.",
    outputs = { 1, 3 },
    rear = true,
    rotates = false
}, { __index = Transmutator })
Bitransmogrifier.__index = Bitransmogrifier

return Bitransmogrifier
