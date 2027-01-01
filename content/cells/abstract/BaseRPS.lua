local BaseCell = require("content/cells/abstract/BaseCell")
local utils = require("src/utils")

local function spread(cell, x, y, _, _, self)
    if not cell or cell.name == self.beats and cell:transformable(utils.sign(x - self.x), utils.sign(y - self.y)) then self:_spawn(x, y) end
end

local BaseRPS = setmetatable({
    categories = { "infectious" },
    subtick = { "spread" }
}, { __index = BaseCell })
BaseRPS.__index = BaseRPS

function BaseRPS:_spawn(x, y)
    local class, props = self:template()
    local clone = class:new({ rotation = self.rotation, props = props })

    clone.updated = self.simulator.time.tick
    self.simulator.movement:place(x, y, clone)
end

function BaseRPS:update()
    self:neighbors(1, spread)
end

return BaseRPS
