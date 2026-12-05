local Slicer = require("content/cells/slicers/Slicer")

local Lifter = setmetatable({
    name = "lifter",
    k3 = 272,
    title = "Lifter",
    description = "Grabber and Slicer in one.",
    categories = {
        "grabbers",
        "slicers"
    },
    subtick = { "grabber" },
    grabs = true
}, { __index = Slicer })
Lifter.__index = Lifter

return Lifter
