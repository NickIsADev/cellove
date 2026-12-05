local CrushRepulsor = require("content/cells/repulsors/CrushRepulsor")

local CrushSemirepulsor = setmetatable({
    name = "crushsemirepulsor",
    k3 = 1176,
    title = "Crush Semirepulsor",
    description = "Crush Repulsor that only pushes in front of and behind it.",
    outputs = { 0, 2 }
}, { __index = CrushRepulsor })
CrushSemirepulsor.__index = CrushSemirepulsor

return CrushSemirepulsor
