local TimeRepulsor = require("content/cells/repulsors/TimeRepulsor")

local TimeHemirepulsor = setmetatable({
    name = "timehemirepulsor",
    k3 = 1102,
    title = "Time Hemirepulsor",
    description = "Time Repulsor that only pushes in front of it and to its left.",
    outputs = { 0, 3 }
}, { __index = TimeRepulsor })
TimeHemirepulsor.__index = TimeHemirepulsor

return TimeHemirepulsor
