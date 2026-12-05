local TimeRepulse = require("content/effects/TimeRepulse")
local constants = require("src/constants")

local TimeImpulse = setmetatable({
    name = "timeimpulse",
    subtick = { "timeImpulse" }
}, { __index = TimeRepulse })
TimeImpulse.__index = TimeImpulse

function TimeImpulse:release(cell, direction)
    local facing = constants.directions[direction]

    cell.simulator.movement:attract(cell.x, cell.y, facing[1], facing[2], { force = constants.force.strength })
end

return TimeImpulse
