local CrossSuperMirror = require("content/cells/mirrors/CrossSuperMirror")

local CrossSuperReflector = setmetatable({
    name = "crosssuperreflector",
    k3 = 481,
    title = "Cross Super Reflector",
    description = "Two Super Reflectors in one.",
    reflects = true
}, { __index = CrossSuperMirror })
CrossSuperReflector.__index = CrossSuperReflector

return CrossSuperReflector
