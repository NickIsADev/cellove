local Emerald = require("content/cells/gems/Emerald")

local Quasiemerald = setmetatable({
    name = "quasiemerald",
    k3 = 949,
    title = "Quasiemerald",
    description = "Emerald that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = Emerald })
Quasiemerald.__index = Quasiemerald

return Quasiemerald
