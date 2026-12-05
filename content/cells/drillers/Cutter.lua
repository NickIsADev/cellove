local Driller = require("content/cells/drillers/Driller")

local Cutter = setmetatable({
    name = "cutter",
    k3 = 276,
    title = "Cutter",
    description = "Driller and Slicer in one. Attempts to slice before drilling.",
    categories = { "drillers", "slicers" },
    slices = true
}, { __index = Driller })
Cutter.__index = Cutter

return Cutter
