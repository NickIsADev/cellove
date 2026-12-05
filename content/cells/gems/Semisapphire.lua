local Sapphire = require("content/cells/gems/Sapphire")

local Semisapphire = setmetatable({
    name = "semisapphire",
    k3 = 920,
    title = "Semisapphire",
    description = "Sapphire that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = Sapphire })
Semisapphire.__index = Semisapphire

return Semisapphire
