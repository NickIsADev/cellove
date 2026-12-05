local Repulsor = require("content/cells/repulsors/Repulsor")
local TimeRepulse = require("content/effects/TimeRepulse")
local constants = require("src/constants")

local TimeRepulsor = setmetatable({
    name = "timerepulsor",
    k3 = 222,
    title = "Time Repulsor",
    description = "Pushes the cell in front of it away after a delay. Does not stack in the same direction.",
    subtick = { "timeRepulsor" },
    properties = { constants.adjustable.delay }
}, { __index = Repulsor })
TimeRepulsor.__index = TimeRepulsor

function TimeRepulsor:update(_, direction)
    local front = self:look(direction)
    local target = front and self.grid:get(front.x, front.y, constants.grid.layer)

    if target then TimeRepulse:charge(target, direction, self.props.delay) end
end

function TimeRepulsor:draw(renderer, ...)
    Repulsor.draw(self, renderer, ...)
    renderer:drawTag(self.props.delay, ...)
end

return TimeRepulsor
