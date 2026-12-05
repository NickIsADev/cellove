local Transmutator = require("content/cells/transmutators/Transmutator")

local Tritransmutator = setmetatable({
    name = "tritransmutator",
    k3 = 545,
    title = "Tritransmutator",
    description = "Three Transmutators in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    rear = true
}, { __index = Transmutator })
Tritransmutator.__index = Tritransmutator

return Tritransmutator
