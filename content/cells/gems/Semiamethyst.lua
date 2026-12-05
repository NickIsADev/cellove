local Amethyst = require("content/cells/gems/Amethyst")

local Semiamethyst = setmetatable({
    name = "semiamethyst",
    k3 = 494,
    title = "Semiamethyst",
    description = "Amethyst that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = Amethyst })
Semiamethyst.__index = Semiamethyst

return Semiamethyst
