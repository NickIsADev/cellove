local BaseGem = require("content/cells/abstract/BaseGem")

local Tourmaline = setmetatable({
    name = "tourmaline",
    k3 = 924,
    title = "Tourmaline",
    description = "Swaps the cells at a 2/3 slope away from it on every diagonal every tick.",
    run = 3,
    rise = 2
}, { __index = BaseGem })
Tourmaline.__index = Tourmaline

return Tourmaline
