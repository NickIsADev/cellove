local BaseGem = require("content/cells/abstract/BaseGem")

local Topaz = setmetatable({
    name = "topaz",
    k3 = 952,
    title = "Topaz",
    description = "Swaps the cells at a 3/4 slope away from it on every diagonal every tick.",
    run = 4,
    rise = 3
}, { __index = BaseGem })
Topaz.__index = Topaz

return Topaz
