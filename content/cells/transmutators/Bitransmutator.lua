local Transmutator = require("content/cells/transmutators/Transmutator")

local Bitransmutator = setmetatable({
    name = "bitransmutator",
    k3 = 544,
    title = "Bitransmutator",
    description = "Two Transmutators in one, facing both sides.",
    outputs = { 1, 3 },
    rear = true
}, { __index = Transmutator })
Bitransmutator.__index = Bitransmutator

return Bitransmutator
