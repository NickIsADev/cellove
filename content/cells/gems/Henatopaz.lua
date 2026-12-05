local Topaz = require("content/cells/gems/Topaz")

local Henatopaz = setmetatable({
    name = "henatopaz",
    k3 = 956,
    title = "Henatopaz",
    description = "Topaz that only swaps along three diagonals.",
    sides = { 0, 1, 3 }
}, { __index = Topaz })
Henatopaz.__index = Henatopaz

return Henatopaz
