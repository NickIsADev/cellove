local Diamond = require("content/cells/gems/Diamond")

local Quasidiamond = setmetatable({
    name = "quasidiamond",
    k3 = 944,
    title = "Quasidiamond",
    description = "Diamond that only swaps along one diagonal.",
    sides = { 0 }
}, { __index = Diamond })
Quasidiamond.__index = Quasidiamond

return Quasidiamond
