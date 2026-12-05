local Repulsor = require("content/cells/repulsors/Repulsor")
local constants = require("src/constants")

local SuperRepulsor = setmetatable({
    name = "superrepulsor",
    k3 = 50,
    title = "Super Repulsor",
    description = "Pushes the whole line of cells in front of it away with unlimited force every tick. Stops at empty tiles and cells that destroy.",
    subtick = { "superRepulsor" },
    skips = false
}, { __index = Repulsor })
SuperRepulsor.__index = SuperRepulsor

function SuperRepulsor:update(_, direction)
    local movement, grid = self.simulator.movement, self.simulator.grid
    local facing = constants.directions[direction]
    local x, y, dx, dy = self.x, self.y, facing[1], facing[2]
    local visits = {}

    while true do
        local front = movement:look(x, y, dx, dy)
        if not front then return end

        local fx, fy, fdx, fdy, target = front.x, front.y, front.dx, front.dy, front.target
        if not (self.skips or target and not target:eats(fdx, fdy)) or not movement:repel(x, y, dx, dy, { force = math.huge }) then return end

        local index = (fy - 1) * grid.width + fx
        visits[index] = (visits[index] or 0) + 1
        if visits[index] > constants.simulator.crossings then return end

        x, y, dx, dy = fx, fy, fdx, fdy
    end
end

return SuperRepulsor
