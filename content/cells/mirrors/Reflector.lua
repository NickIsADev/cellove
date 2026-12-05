local Mirror = require("content/cells/mirrors/Mirror")

local Reflector = setmetatable({
    name = "reflector",
    k3 = 445,
    title = "Reflector",
    description = "Swaps the two cells its arrows point to and flips them. Ignores divergers.",
    reflects = true
}, { __index = Mirror })
Reflector.__index = Reflector

return Reflector
