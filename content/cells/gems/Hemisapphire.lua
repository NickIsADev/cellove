local Sapphire = require("content/cells/gems/Sapphire")

local Hemisapphire = setmetatable({
    name = "hemisapphire",
    k3 = 922,
    title = "Hemisapphire",
    description = "Sapphire that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = Sapphire })
Hemisapphire.__index = Hemisapphire

return Hemisapphire
