local Shifter = require("content/cells/shifters/Shifter")

local Bishifter = setmetatable({
    name = "bishifter",
    k3 = 256,
    title = "Bishifter",
    description = "Two Shifters in one, facing both sides.",
    outputs = { 1, 3 },
    rear = true
}, { __index = Shifter })
Bishifter.__index = Bishifter

return Bishifter
