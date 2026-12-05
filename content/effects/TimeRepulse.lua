local BaseEffect = require("content/effects/abstract/BaseEffect")
local constants = require("src/constants")

local base = 100

local function remaining(value, direction)
    return math.floor(value / base ^ direction) % base
end

local TimeRepulse = setmetatable({
    name = "timerepulse",
    subtick = { "timeRepulse" },
    permanent = true,
    directional = true,
    universal = true,
    relays = false
}, { __index = BaseEffect })
TimeRepulse.__index = TimeRepulse

function TimeRepulse:charge(cell, direction, time)
    local value = cell:effect(self) or 0
    local current = remaining(value, direction)
    if current == 0 or current > time then self:apply(cell, value + (time - current) * base ^ direction) end
end

function TimeRepulse:release(cell, direction)
    local facing = constants.directions[direction]
    local dx, dy = facing[1], facing[2]

    cell.simulator.movement:repel(cell.x - dx, cell.y - dy, dx, dy)
end

function TimeRepulse:update(cell, value, _, direction)
    local current = remaining(value, direction)
    if current == 0 then return end

    value = value - base ^ direction
    if value == 0 then self:remove(cell) else self:apply(cell, value) end
    if current == 1 then self:release(cell, direction) end
end

function TimeRepulse:draw(renderer, value, x, y, size, offset)
    for direction = 0, 3 do
        if remaining(value, direction) > 0 then
            renderer:drawSprite(self.name .. "_" .. constants.directionNames[direction], x, y, 0, size, offset, "effects")
        end
    end
end

return TimeRepulse
