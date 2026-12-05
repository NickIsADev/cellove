local BaseGem = require("content/cells/abstract/BaseGem")

local Amethyst = setmetatable({
    name = "amethyst",
    k3 = 493,
    title = "Amethyst",
    description = "Swaps the cells at a 1/2 slope away from it on every diagonal every tick.",
    run = 2,
    rise = 1
}, { __index = BaseGem })
Amethyst.__index = Amethyst

return Amethyst
