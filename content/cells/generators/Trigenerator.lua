local Generator = require("content/cells/generators/Generator")

local Trigenerator = setmetatable({
    name = "trigenerator",
    k3 = 167,
    title = "Trigenerator",
    description = "Three Generators in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 },
    aligns = true
}, { __index = Generator })
Trigenerator.__index = Trigenerator

return Trigenerator
