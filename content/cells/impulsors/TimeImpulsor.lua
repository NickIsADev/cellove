local Impulsor = require("content/cells/impulsors/Impulsor")
local TimeImpulse = require("content/effects/TimeImpulse")
local constants = require("src/constants")

local TimeImpulsor = setmetatable({
    name = "timeimpulsor",
    k3 = 1104,
    title = "Time Impulsor",
    description = "Pulls the cell two tiles away from it one tile closer after a delay. Does not stack in the same direction.",
    subtick = { "timeImpulsor" },
    properties = { constants.adjustable.delay }
}, { __index = Impulsor })
TimeImpulsor.__index = TimeImpulsor

function TimeImpulsor:update(_, direction)
    local near = self:look((direction + 2) % 4, true)
    local target = near and self.grid:get(near.x + near.dx, near.y + near.dy, constants.grid.layer)

    if target then TimeImpulse:charge(target, direction, self.props.delay) end
end

function TimeImpulsor:draw(renderer, ...)
    Impulsor.draw(self, renderer, ...)
    renderer:drawTag(self.props.delay, ...)
end

return TimeImpulsor
