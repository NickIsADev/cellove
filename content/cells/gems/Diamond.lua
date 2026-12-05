local BaseGem = require("content/cells/abstract/BaseGem")

local Diamond = setmetatable({
    name = "diamond",
    k3 = 942,
    title = "Diamond",
    description = "Swaps the cells at a 1/4 slope away from it on every diagonal every tick.",
    run = 4,
    rise = 1
}, { __index = BaseGem })
Diamond.__index = Diamond

return Diamond
