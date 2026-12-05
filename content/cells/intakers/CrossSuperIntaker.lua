local SuperIntaker = require("content/cells/intakers/SuperIntaker")

local CrossSuperIntaker = setmetatable({
    name = "crosssuperintaker",
    k3 = 518,
    title = "Cross Super Intaker",
    description = "Two Super Intakers in one, facing forward and left.",
    outputs = { 0, 3 }
}, { __index = SuperIntaker })
CrossSuperIntaker.__index = CrossSuperIntaker

return CrossSuperIntaker
