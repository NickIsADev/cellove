local CrushRepulsor = require("content/cells/repulsors/CrushRepulsor")

local CrushHenarepulsor = setmetatable({
    name = "crushhenarepulsor",
    k3 = 1179,
    title = "Crush Henarepulsor",
    description = "Crush Repulsor that only pushes in front of it and to both its sides.",
    outputs = { 0, 1, 3 }
}, { __index = CrushRepulsor })
CrushHenarepulsor.__index = CrushHenarepulsor

return CrushHenarepulsor
