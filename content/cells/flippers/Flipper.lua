local BaseSided = require("content/cells/abstract/BaseSided")
local utils = require("src/utils")

local function flip(cell, _, _, dx, dy, source)
    local self = source.cell
    if cell and self:_reaches(dx, dy) then cell:flip(source.key, {
        wide = self.sides.diagonal,
        dx = dx,
        dy = dy
    }) end
end

local Flipper = setmetatable({
    name = "flipper",
    k3 = 30,
    title = "Flipper",
    description = "Flips adjacent cells every tick.",
    faces = { 0, 2 },
    categories = { "flippers" },
    subtick = { "flipper" },
    axis = "straight"
}, { __index = BaseSided })
Flipper.__index = Flipper

function Flipper:update()
    self.simulator.grid:surrounding(self.x, self.y, 1, flip, nil, {
        cell = self,
        key = utils.flip(self.rotation, self.axis)
    })
end

return Flipper
