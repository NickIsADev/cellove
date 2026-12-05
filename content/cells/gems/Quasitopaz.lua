local Topaz = require("content/cells/gems/Topaz")

local Quasitopaz = setmetatable({
    name = "quasitopaz",
    k3 = 954,
    title = "Quasitopaz",
    description = "Topaz that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = Topaz })
Quasitopaz.__index = Quasitopaz

return Quasitopaz
