local Generator = require("content/cells/generators/Generator")

local Bigenerator = setmetatable({
    name = "bigenerator",
    k3 = 168,
    title = "Bigenerator",
    description = "Two Generators in one, facing both sides.",
    outputs = { 1, 3 },
    aligns = true
}, { __index = Generator })
Bigenerator.__index = Bigenerator

return Bigenerator
