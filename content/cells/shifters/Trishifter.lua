local Shifter = require("content/cells/shifters/Shifter")

local Trishifter = setmetatable({
    name = "trishifter",
    k3 = 257,
    title = "Trishifter",
    description = "Three Shifters in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    rear = true
}, { __index = Shifter })
Trishifter.__index = Trishifter

return Trishifter
