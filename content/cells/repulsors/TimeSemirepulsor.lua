local TimeRepulsor = require("content/cells/repulsors/TimeRepulsor")

local TimeSemirepulsor = setmetatable({
    name = "timesemirepulsor",
    k3 = 1100,
    title = "Time Semirepulsor",
    description = "Time Repulsor that only pushes in front of and behind it.",
    outputs = { 0, 2 }
}, { __index = TimeRepulsor })
TimeSemirepulsor.__index = TimeSemirepulsor

return TimeSemirepulsor
