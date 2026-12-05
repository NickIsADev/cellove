local Tourmaline = require("content/cells/gems/Tourmaline")

local Quasitourmaline = setmetatable({
    name = "quasitourmaline",
    k3 = 926,
    title = "Quasitourmaline",
    description = "Tourmaline that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = Tourmaline })
Quasitourmaline.__index = Quasitourmaline

return Quasitourmaline
