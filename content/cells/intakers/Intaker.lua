local BaseCell = require("content/cells/abstract/BaseCell")
local constants = require("src/constants")

local sides = {
    front = 0,
    right = 1,
    back = 2,
    left = 3
}

local Intaker = setmetatable({
    name = "intaker",
    k3 = 44,
    title = "Intaker",
    description = "Pulls the cell in front of it into itself every tick. Its front acts like a Trash.",
    categories = { "intakers", "destroyers" },
    subtick = { "intaker" },
    sweep = { intaker = constants.simulator.sweeps.straight },
    directional = true
}, { __index = BaseCell })
Intaker.__index = Intaker

function Intaker:eats(dx, dy, action, _, kind)
    return action ~= "swap" and kind ~= "grab" and self.lookup.outputs[sides[self:_face(dx, dy)]]
end

function Intaker:update(_, direction)
    local front = self:look(direction)
    if not front then return end

    self.simulator.movement:attract(front.x, front.y, -front.dx, -front.dy, { force = constants.force.strength })
end

return Intaker
