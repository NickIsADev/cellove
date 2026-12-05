local CrossMirror = require("content/cells/mirrors/CrossMirror")

local CrossReflector = setmetatable({
    name = "crossreflector",
    k3 = 446,
    title = "Cross Reflector",
    description = "Two Reflectors in one, pointing along both axes.",
    reflects = true
}, { __index = CrossMirror })
CrossReflector.__index = CrossReflector

return CrossReflector
