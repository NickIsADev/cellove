local TimeRepulsor = require("content/cells/repulsors/TimeRepulsor")

local TimeHenarepulsor = setmetatable({
    name = "timehenarepulsor",
    k3 = 1103,
    title = "Time Henarepulsor",
    description = "Time Repulsor that only pushes in front of it and to both its sides.",
    outputs = { 0, 1, 3 }
}, { __index = TimeRepulsor })
TimeHenarepulsor.__index = TimeHenarepulsor

return TimeHenarepulsor
