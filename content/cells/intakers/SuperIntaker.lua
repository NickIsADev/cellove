local Intaker = require("content/cells/intakers/Intaker")
local constants = require("src/constants")

local SuperIntaker = setmetatable({
    name = "superintaker",
    k3 = 517,
    title = "Super Intaker",
    description = "Intaker that sucks in an entire row.",
    subtick = { "superIntaker" },
    sweep = { superIntaker = constants.simulator.sweeps.straight }
}, { __index = Intaker })
SuperIntaker.__index = SuperIntaker

function SuperIntaker:update(_, direction)
    local front = self:look(direction)
    if not front then return end

    local x, y, dx, dy = front.x, front.y, -front.dx, -front.dy
    local movement = self.simulator.movement

    for _ = 1, constants.grid.limits.max do
        if not movement:attract(x, y, dx, dy, { force = constants.force.strength }) then return end
    end
end

return SuperIntaker
