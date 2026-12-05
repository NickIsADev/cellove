local Amethyst = require("content/cells/gems/Amethyst")

local Henaamethyst = setmetatable({
    name = "henaamethyst",
    k3 = 497,
    title = "Henaamethyst",
    description = "Amethyst that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = Amethyst })
Henaamethyst.__index = Henaamethyst

return Henaamethyst
