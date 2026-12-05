local Trimirror = require("content/cells/mirrors/Trimirror")

local Trireflector = setmetatable({
    name = "trireflector",
    k3 = 663,
    title = "Trireflector",
    description = "Reflector and two Diagonal Reflectors in one.",
    reflects = true
}, { __index = Trimirror })
Trireflector.__index = Trireflector

return Trireflector
