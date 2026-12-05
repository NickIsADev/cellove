local Repulsor = require("content/cells/repulsors/Repulsor")
local Audio = require("src/engine/audio/Audio")

local CrushRepulsor = setmetatable({
    name = "crushrepulsor",
    k3 = 1175,
    title = "Crush Repulsor",
    description = "Repulsor that destroys the cell in front of it when the push is blocked by an immovable cell.",
    damage = 1
}, { __index = Repulsor })
CrushRepulsor.__index = CrushRepulsor

function CrushRepulsor:update(_, direction)
    if self:repel(direction) or self.simulator.movement.depth < 1 then return end

    local front = self:look(direction)
    local target = front and front.target
    if not (target and target:breakable(front.dx, front.dy)) then return end

    target:hit(self.damage)
    Audio.play("destroy")
end

return CrushRepulsor
