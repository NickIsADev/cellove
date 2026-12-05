local Sapphire = require("content/cells/gems/Sapphire")

local Henasapphire = setmetatable({
    name = "henasapphire",
    k3 = 923,
    title = "Henasapphire",
    description = "Sapphire that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = Sapphire })
Henasapphire.__index = Henasapphire

return Henasapphire
