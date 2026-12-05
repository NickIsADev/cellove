local Topaz = require("content/cells/gems/Topaz")

local Hemitopaz = setmetatable({
    name = "hemitopaz",
    k3 = 955,
    title = "Hemitopaz",
    description = "Topaz that only swaps along two adjacent diagonals.",
    sides = { 0, 3 }
}, { __index = Topaz })
Hemitopaz.__index = Hemitopaz

return Hemitopaz
