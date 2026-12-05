local TimeImpulsor = require("content/cells/impulsors/TimeImpulsor")

local TimeHenaimpulsor = setmetatable({
    name = "timehenaimpulsor",
    k3 = 1108,
    title = "Time Henaimpulsor",
    description = "Time Impulsor that only pulls in front of it and to both its sides.",
    inputs = { 0, 1, 3 }
}, { __index = TimeImpulsor })
TimeHenaimpulsor.__index = TimeHenaimpulsor

return TimeHenaimpulsor
