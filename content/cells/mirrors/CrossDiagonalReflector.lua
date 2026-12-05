local CrossDiagonalMirror = require("content/cells/mirrors/CrossDiagonalMirror")

local CrossDiagonalReflector = setmetatable({
    name = "crossdiagonalreflector",
    k3 = 659,
    title = "Cross Diagonal Reflector",
    description = "Two Diagonal Reflectors in one.",
    reflects = true
}, { __index = CrossDiagonalMirror })
CrossDiagonalReflector.__index = CrossDiagonalReflector

return CrossDiagonalReflector
