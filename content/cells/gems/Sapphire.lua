local BaseGem = require("content/cells/abstract/BaseGem")

local Sapphire = setmetatable({
    name = "sapphire",
    k3 = 919,
    title = "Sapphire",
    description = "Swaps the cells at a 1/3 slope away from it on every diagonal every tick.",
    run = 3,
    rise = 1
}, { __index = BaseGem })
Sapphire.__index = Sapphire

return Sapphire
