local BaseGem = require("content/cells/abstract/BaseGem")

local Emerald = setmetatable({
    name = "emerald",
    k3 = 947,
    title = "Emerald",
    description = "Swaps the cells at a 2/4 slope away from it on every diagonal every tick.",
    run = 4,
    rise = 2
}, { __index = BaseGem })
Emerald.__index = Emerald

return Emerald
