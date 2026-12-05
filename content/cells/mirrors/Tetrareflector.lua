local Tetramirror = require("content/cells/mirrors/Tetramirror")

local Tetrareflector = setmetatable({
    name = "tetrareflector",
    k3 = 660,
    title = "Tetrareflector",
    description = "Four Reflectors in one, along every axis and diagonal.",
    reflects = true
}, { __index = Tetramirror })
Tetrareflector.__index = Tetrareflector

return Tetrareflector
