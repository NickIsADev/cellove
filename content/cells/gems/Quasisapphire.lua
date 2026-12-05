local Sapphire = require("content/cells/gems/Sapphire")

local Quasisapphire = setmetatable({
    name = "quasisapphire",
    k3 = 921,
    title = "Quasisapphire",
    description = "Sapphire that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = Sapphire })
Quasisapphire.__index = Quasisapphire

return Quasisapphire
