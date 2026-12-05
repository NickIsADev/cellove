local Amethyst = require("content/cells/gems/Amethyst")

local Hemiamethyst = setmetatable({
    name = "hemiamethyst",
    k3 = 496,
    title = "Hemiamethyst",
    description = "Amethyst that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = Amethyst })
Hemiamethyst.__index = Hemiamethyst

return Hemiamethyst
