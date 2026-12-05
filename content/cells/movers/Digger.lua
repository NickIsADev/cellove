local Mover = require("content/cells/movers/Mover")

local Digger = setmetatable({
    name = "digger",
    k3 = 904,
    title = "Digger",
    description = "Mover and Tunneller in one.",
    categories = { "movers", "othermovers" }
}, { __index = Mover })
Digger.__index = Digger

function Digger:update()
    local dx, dy = self:_aim()
    self.simulator.movement:tunnel(self.x, self.y, dx, dy, { strong = true })
end

return Digger
