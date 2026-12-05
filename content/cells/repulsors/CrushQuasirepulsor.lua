local CrushRepulsor = require("content/cells/repulsors/CrushRepulsor")

local CrushQuasirepulsor = setmetatable({
    name = "crushquasirepulsor",
    k3 = 1177,
    title = "Crush Quasirepulsor",
    description = "Crush Repulsor that only pushes in front of it.",
    outputs = { 0 }
}, { __index = CrushRepulsor })
CrushQuasirepulsor.__index = CrushQuasirepulsor

return CrushQuasirepulsor
