local BaseCell = require("content/cells/abstract/BaseCell")

local BaseCrystal = setmetatable({
    categories = { "crystals" },
    directional = true,
    outputs = { 0, 1, 2, 3 }
}, { __index = BaseCell })
BaseCrystal.__index = BaseCrystal

function BaseCrystal:_targets(dx, dy)
    return dx, dy, dx * 2, dy * 2
end

function BaseCrystal:_swap(dx, dy)
    local ax, ay, bx, by = self:_targets(dx, dy)
    if ax ~= bx or ay ~= by then self:swap(ax, ay, bx, by) end
end

return BaseCrystal
