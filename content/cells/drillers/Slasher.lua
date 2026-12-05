local Screwdriver = require("content/cells/drillers/Screwdriver")

local Slasher = setmetatable({
    name = "slasher",
    k3 = 279,
    title = "Slasher",
    description = "Driller, Puller, Mover and Slicer in one.",
    categories = { "movers", "pullers", "drillers", "slicers" },
    pulls = true
}, { __index = Screwdriver })
Slasher.__index = Slasher

return Slasher
