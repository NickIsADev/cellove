local CrushRepulsor = require("content/cells/repulsors/CrushRepulsor")

local CrushHemirepulsor = setmetatable({
    name = "crushhemirepulsor",
    k3 = 1178,
    title = "Crush Hemirepulsor",
    description = "Crush Repulsor that only pushes in front of it and to its left.",
    outputs = { 0, 3 }
}, { __index = CrushRepulsor })
CrushHemirepulsor.__index = CrushHemirepulsor

return CrushHemirepulsor
