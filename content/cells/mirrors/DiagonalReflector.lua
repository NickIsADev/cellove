local DiagonalMirror = require("content/cells/mirrors/DiagonalMirror")

local DiagonalReflector = setmetatable({
    name = "diagonalreflector",
    k3 = 658,
    title = "Diagonal Reflector",
    description = "Reflector that swaps and flips the diagonal neighbors.",
    reflects = true
}, { __index = DiagonalMirror })
DiagonalReflector.__index = DiagonalReflector

return DiagonalReflector
