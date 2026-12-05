local Screwdriver = require("content/cells/drillers/Screwdriver")

local Lacerator = setmetatable({
    name = "lacerator",
    k3 = 281,
    title = "Lacerator",
    description = "Driller, Grabber, Mover and Slicer in one.",
    categories = { "movers", "grabbers", "drillers", "slicers" },
    grabs = true
}, { __index = Screwdriver })
Lacerator.__index = Lacerator

return Lacerator
