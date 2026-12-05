local SuperMirror = require("content/cells/mirrors/SuperMirror")

local SuperReflector = setmetatable({
    name = "superreflector",
    k3 = 480,
    title = "Super Reflector",
    description = "Swaps and flips an entire row of cells.",
    reflects = true
}, { __index = SuperMirror })
SuperReflector.__index = SuperReflector

return SuperReflector
