local TimeImpulsor = require("content/cells/impulsors/TimeImpulsor")

local TimeSemiimpulsor = setmetatable({
    name = "timesemiimpulsor",
    k3 = 1105,
    title = "Time Semiimpulsor",
    description = "Time Impulsor that only pulls in front of and behind it.",
    inputs = { 0, 2 }
}, { __index = TimeImpulsor })
TimeSemiimpulsor.__index = TimeSemiimpulsor

return TimeSemiimpulsor
