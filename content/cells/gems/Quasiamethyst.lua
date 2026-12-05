local Amethyst = require("content/cells/gems/Amethyst")

local Quasiamethyst = setmetatable({
    name = "quasiamethyst",
    k3 = 495,
    title = "Quasiamethyst",
    description = "Amethyst that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = Amethyst })
Quasiamethyst.__index = Quasiamethyst

return Quasiamethyst
