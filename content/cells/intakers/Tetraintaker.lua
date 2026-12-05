local Intaker = require("content/cells/intakers/Intaker")

local Tetraintaker = setmetatable({
    name = "tetraintaker",
    k3 = 251,
    title = "Tetraintaker",
    description = "Four Intakers in one, facing every direction.",
    outputs = { 0, 1, 2, 3 }
}, { __index = Intaker })
Tetraintaker.__index = Tetraintaker

return Tetraintaker
