local BaseSided = require("content/cells/abstract/BaseSided")
local utils = require("src/utils")

local function turn(cell, _, _, dx, dy, self)
    if cell and self:_reaches(dx, dy) then cell:rotate(self:_spin(dx, dy), {
        wide = self.sides.diagonal,
        dx = dx,
        dy = dy
    }) end
end

local BaseRotator = setmetatable({
    faces = {},
    categories = { "rotators" },
    subtick = { "rotator" },
    spin = 1,
    rigid = true
}, { __index = BaseSided })
BaseRotator.__index = BaseRotator

function BaseRotator:_spin(dx, dy)
    if self.random then return utils.randomSign() end

    return self.spins and self.spins[(utils.direction(dx, dy) - self.rotation) % 4] or self.spin
end

function BaseRotator:update()
    self:surrounding(1, turn)
end

return BaseRotator
