local SuperIntaker = require("content/cells/intakers/SuperIntaker")

local SuperTetraintaker = setmetatable({
    name = "supertetraintaker",
    k3 = 521,
    title = "Super Tetraintaker",
    description = "Four Super Intakers in one, facing every direction.",
    outputs = { 0, 1, 2, 3 }
}, { __index = SuperIntaker })
SuperTetraintaker.__index = SuperTetraintaker

return SuperTetraintaker
