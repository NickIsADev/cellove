local TimeImpulsor = require("content/cells/impulsors/TimeImpulsor")

local TimeHemiimpulsor = setmetatable({
    name = "timehemiimpulsor",
    k3 = 1107,
    title = "Time Hemiimpulsor",
    description = "Time Impulsor that only pulls in front of it and to its left.",
    inputs = { 0, 3 }
}, { __index = TimeImpulsor })
TimeHemiimpulsor.__index = TimeHemiimpulsor

return TimeHemiimpulsor
