local BaseGem = require("content/cells/abstract/BaseGem")

local AdjustableGem = setmetatable({
    name = "adjustablegem",
    k3 = 1095,
    title = "Adjustable Gem",
    description = "Swaps the cells at an adjustable slope away from it on every diagonal every tick.",
    properties = {
        {
            id = "run",
            title = "Run",
            default = 2,
            min = 0,
            max = 99
        },
        {
            id = "rise",
            title = "Rise",
            default = 1,
            min = 0,
            max = 99
        }
    }
}, { __index = BaseGem })
AdjustableGem.__index = AdjustableGem

function AdjustableGem:_slope()
    return self.props.run, self.props.rise
end

function AdjustableGem:draw(renderer, ...)
    BaseGem.draw(self, renderer, ...)
    renderer:drawLabel(self.props.run .. "," .. self.props.rise, ...)
end

return AdjustableGem
