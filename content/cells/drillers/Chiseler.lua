local Cutter = require("content/cells/drillers/Cutter")

local Chiseler = setmetatable({
    name = "chiseler",
    k3 = 280,
    title = "Chiseler",
    description = "Driller, Grabber and Slicer in one.",
    categories = { "grabbers", "drillers", "slicers" },
    grabs = true
}, { __index = Cutter })
Chiseler.__index = Chiseler

return Chiseler
