local TimeRepulsor = require("content/cells/repulsors/TimeRepulsor")

local TimeQuasirepulsor = setmetatable({
    name = "timequasirepulsor",
    k3 = 1101,
    title = "Time Quasirepulsor",
    description = "Time Repulsor that only pushes in front of it.",
    outputs = { 0 }
}, { __index = TimeRepulsor })
TimeQuasirepulsor.__index = TimeQuasirepulsor

return TimeQuasirepulsor
