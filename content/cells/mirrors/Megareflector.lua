local Megamirror = require("content/cells/mirrors/Megamirror")

local Megareflector = setmetatable({
    name = "megareflector",
    k3 = 479,
    title = "Megareflector",
    description = "Reflector that swaps and flips three rows at once.",
    reflects = true
}, { __index = Megamirror })
Megareflector.__index = Megareflector

return Megareflector
