local Topaz = require("content/cells/gems/Topaz")

local Semitopaz = setmetatable({
    name = "semitopaz",
    k3 = 953,
    title = "Semitopaz",
    description = "Topaz that only swaps along two opposite diagonals.",
    sides = { 0, 2 }
}, { __index = Topaz })
Semitopaz.__index = Semitopaz

return Semitopaz
