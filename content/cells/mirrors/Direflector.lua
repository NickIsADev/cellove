local Dimirror = require("content/cells/mirrors/Dimirror")

local Direflector = setmetatable({
    name = "direflector",
    k3 = 662,
    title = "Direflector",
    description = "Reflector and Diagonal Reflector in one, with the diagonal pointing the other way.",
    reflects = true,
    twin = "bireflector"
}, { __index = Dimirror })
Direflector.__index = Direflector

return Direflector
