local Lacerator = require("content/cells/drillers/Lacerator")

local Apeiropower = setmetatable({
    name = "apeiropower",
    k3 = 283,
    title = "Apeiropower",
    description = "Driller, Puller, Grabber, Mover and Slicer in one.",
    categories = { "movers", "pullers", "grabbers", "drillers", "slicers" },
    pulls = true
}, { __index = Lacerator })
Apeiropower.__index = Apeiropower

return Apeiropower
