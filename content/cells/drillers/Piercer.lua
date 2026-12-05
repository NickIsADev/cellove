local Cutter = require("content/cells/drillers/Cutter")

local Piercer = setmetatable({
    name = "piercer",
    k3 = 278,
    title = "Piercer",
    description = "Driller, Puller and Slicer in one.",
    categories = { "pullers", "drillers", "slicers" },
    pulls = true
}, { __index = Cutter })
Piercer.__index = Piercer

return Piercer
