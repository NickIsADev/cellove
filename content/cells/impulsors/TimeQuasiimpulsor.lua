local TimeImpulsor = require("content/cells/impulsors/TimeImpulsor")

local TimeQuasiimpulsor = setmetatable({
    name = "timequasiimpulsor",
    k3 = 1106,
    title = "Time Quasiimpulsor",
    description = "Time Impulsor that only pulls in front of it.",
    inputs = { 0 }
}, { __index = TimeImpulsor })
TimeQuasiimpulsor.__index = TimeQuasiimpulsor

return TimeQuasiimpulsor
