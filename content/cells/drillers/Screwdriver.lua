local Cutter = require("content/cells/drillers/Cutter")

local Screwdriver = setmetatable({
    name = "screwdriver",
    k3 = 277,
    title = "Screwdriver",
    description = "Driller, Mover and Slicer in one. Attempts to push, then slice, then drill.",
    categories = { "movers", "drillers", "slicers" },
    pushes = true
}, { __index = Cutter })
Screwdriver.__index = Screwdriver

return Screwdriver
