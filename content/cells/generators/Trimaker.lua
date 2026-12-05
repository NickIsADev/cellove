local Maker = require("content/cells/generators/Maker")

local Trimaker = setmetatable({
    name = "trimaker",
    k3 = 529,
    title = "Trimaker",
    description = "Three Makers in one, facing forward and to both sides.",
    outputs = { 0, 1, 3 }
}, { __index = Maker })
Trimaker.__index = Trimaker

return Trimaker
