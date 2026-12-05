local Bimirror = require("content/cells/mirrors/Bimirror")

local Bireflector = setmetatable({
    name = "bireflector",
    k3 = 661,
    title = "Bireflector",
    description = "Reflector and Diagonal Reflector in one.",
    reflects = true,
    twin = "direflector"
}, { __index = Bimirror })
Bireflector.__index = Bireflector

return Bireflector
