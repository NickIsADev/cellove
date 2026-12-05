local Termirror = require("content/cells/mirrors/Termirror")

local Terreflector = setmetatable({
    name = "terreflector",
    k3 = 664,
    title = "Terreflector",
    description = "Two Reflectors and a Diagonal Reflector in one.",
    reflects = true
}, { __index = Termirror })
Terreflector.__index = Terreflector

return Terreflector
